# From Delphi 6 to Delphi 13

This is a modified version of
[nbauers/Learn-x86-assembler](https://github.com/nbauers/Learn-x86-assembler) by C N Bauers. The changes
were made in December 2026, with Claude Code. The original is commit `d0c618a`, the last
one before the migration. The licence is still the GPL, version 3 or later.

**Status: builds and runs in Delphi 13, Win32 and Win64.** The assembler and the simulated CPU give the same
results as the original code. The windows were run too, but there was no original program to compare them with.

## What broke

Since Delphi 2009 a character takes two bytes. The simulator assumed one.

| Where | What would happen without the change |
|---|---|
| `Assem.pas`, reading the source file | Every program is scrambled, and even 2 + 2 is refused |
| `Assem.pas`, `DB "text"` | The euro sign is stored as `AC` instead of `80` |
| `KEYBIN.PAS`, keyboard input | The same wrong byte, for typed characters |
| `VDU_FORM.PAS` and the ASCII view in `RAMHEX.PAS` | Bytes from 128 up show the wrong character |
| `Assem.pas`, label names | Letters outside ASCII could pass as valid ones |

The conversions are now in one small unit, `AnsiText.pas`. Other changes: `WinTypes` and `WinProcs` became
`Windows`, the unused `TabNotBk` was dropped, the pound sign on the simulated keyboard is written as a number,
and files compiled by Delphi 6 were removed. No form was changed.

## Tests

29 programs are assembled and run: the 24 examples and 5 written for the tests. Each result (list file,
registers after every step, memory, output to the devices) is compared with what the original code does.

| Code | Same as the original |
|---|---|
| Original, one byte per character, as in Delphi 6 | 29 of 29, the reference |
| Original, Unicode strings, Win32 and Win64 | 0 of 29 |
| Migrated, Free Pascal, Unicode strings, Win32 and Win64 | 29 of 29 |
| Migrated, Delphi 13, Win32 and Win64 | 29 of 29 |

```
python tests/run.py
```

This runs the Free Pascal rows. It needs Python and Free Pascal 3.2.2 with the win32 and win64 targets, with `fpc` in the PATH. The windows
are replaced by stand-ins from `tests/screens`, so the tests say nothing about how they look or behave.
The reference comes from Free Pascal imitating Delphi 6, not from Delphi 6 itself. For the Delphi 13 row,
`tests/SimTool.dpr` was built in the Delphi 13 IDE with the same stand-ins; `run.py` does not do this.

The real program, built in Delphi 13 from `sms32v50.dproj`, was also driven through its windows on both
platforms. These checks are not in the repository:

- All 29 programs were opened and assembled with the button. The list file on screen was the expected one.
- Those that assemble were run for a few seconds. None crashed. Division by zero shows its message, as expected.
- A typed euro sign and `a` with a tilde appear correctly in the VDU and in the ASCII view of the memory.

Not tested: printing, find and replace, help, the Examples menu, the mouse on the simulated keyboard and keypad,
and the drawing of the other devices, which opened but were not compared with anything.

## Build

Open `sms32v50.dproj` in Delphi 13, choose Win32 or Win64, and run. The program is written beside the
examples, as the original was, so building one platform replaces the other.

## Known limits

- Characters follow the Windows code page, as before. One that it does not have becomes `?`.
- A source file saved as UTF-8 with a byte order mark is refused, as before.
