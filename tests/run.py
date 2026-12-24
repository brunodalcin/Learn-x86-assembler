"""Check the assembler and the simulated CPU, without Delphi or screens.

python tests/run.py            compare with the results of the original code
python tests/run.py --legacy   build as Delphi 6 would (one byte per character, Win32)
python tests/run.py --record   save the results of the legacy build (only from the original code)
"""
import argparse
import re
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
EXPECTED = HERE / "expected"
STEPS = "1500"


def compile_program(name, folder, mode, cpu):
    done = subprocess.run(
        ["fpc", f"-P{cpu}", f"-M{mode}", "-Sh", "-Cr", "-l-", "-v0we", f"-Fu{folder}",
         f"-Fu{HERE / 'screens'}", f"-Fi{folder}", f"-FU{folder}", f"-FE{folder}",
         str(HERE / f"{name}.dpr")], cwd=folder, capture_output=True, text=True, errors="replace")
    exe = folder / f"{name}.exe"
    if done.returncode or not exe.exists():
        sys.exit(f"{name} {mode} {cpu} does not build:\n{done.stdout[-3000:]}{done.stderr[-500:]}")
    return exe


def build(folder, mode, cpu):
    folder.mkdir()
    # A copy, so that the compiler finds tests/screens and not the real windows beside Assem.pas.
    source = (ROOT / "Assem.pas").read_bytes()
    form = re.compile(rb"\{\$R \*\.DFM\}", re.I)
    if len(form.findall(source)) != 1:
        sys.exit("Assem.pas: expected one form resource line")
    # Free Pascal keeps CloseFile in another unit than Delphi does.
    source = re.sub(rb"system\.closeFile", b"closeFile", form.sub(b"", source), flags=re.I)
    (folder / "Assem.pas").write_bytes(source)
    if (ROOT / "AnsiText.pas").exists():      # added by the migration
        (folder / "AnsiText.pas").write_bytes((ROOT / "AnsiText.pas").read_bytes())
    main = (ROOT / "Mainform.pas").read_text("cp1252")
    cut = re.search(r"(  case \$FF AND aaa\.ram.*?\n  end;)\s*\n\s*currInstr;", main, re.S)
    if not cut:
        sys.exit("Mainform.pas: the loop that runs one instruction was not found")
    (folder / "Dispatch.inc").write_text(cut.group(1), "cp1252")
    return compile_program("SimTool", folder, mode, cpu)


def run(exe, program):
    try:
        done = subprocess.run([str(exe), str(program), STEPS], capture_output=True, timeout=20)
    except subprocess.TimeoutExpired:
        return b"TIMEOUT\r\n"
    return done.stdout + (b"" if done.returncode == 0 else b"exit %d\r\n" % done.returncode)


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--legacy", action="store_true")
    parser.add_argument("--record", action="store_true")
    args = parser.parse_args()
    programs = sorted({p.name.lower(): p for p in [*ROOT.glob("*.asm"), *ROOT.glob("*.ASM"),
                                                   *(HERE / "programs").glob("*.asm")]}.values(),
                      key=lambda p: p.name.lower())
    legacy = args.legacy or args.record
    targets = [("delphi", "i386")] if legacy else [("delphiunicode", "i386"), ("delphiunicode", "x86_64")]
    failed = 0
    with tempfile.TemporaryDirectory() as temp, ThreadPoolExecutor(6) as pool:
        exes = list(pool.map(lambda t: build(Path(temp) / "-".join(t), *t), targets))
        for target, exe in zip(targets, exes):
            results = list(pool.map(lambda p: run(exe, p), programs))
            bad = []
            for program, result in zip(programs, results):
                saved = EXPECTED / f"{program.stem.lower()}.txt"
                if args.record:
                    EXPECTED.mkdir(exist_ok=True)
                    saved.write_bytes(result)
                elif not saved.exists() or saved.read_bytes() != result:
                    bad.append(program.name)
            print(f"{'-'.join(target)}: {len(programs) - len(bad)} of {len(programs)} as the original"
                  + (f"; different: {', '.join(bad)}" if bad else ""))
            failed += len(bad)
            if not legacy and (ROOT / "AnsiText.pas").exists():
                tool = compile_program("ByteTest", exe.parent, *target)
                code = subprocess.run([str(tool)], timeout=20).returncode
                print(f"{'-'.join(target)}: all 256 bytes survive" if code == 0
                      else f"{'-'.join(target)}: ByteTest failed with {code}")
                failed += code != 0
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
