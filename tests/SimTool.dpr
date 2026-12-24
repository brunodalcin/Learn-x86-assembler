program SimTool;

{ Assembles and runs one program with the real Assem.pas, then prints everything it produced.
  Usage: SimTool program.asm steps.  Dispatch.inc is cut out of Mainform.pas by run.py. }

{$APPTYPE CONSOLE}

uses
  SysUtils, Classes, Forms, Mainform, Assem, ramHex, Stepper, Maze, Heater, Vdu_form,
  KeyBin, tLight, sevSeg, Lift, KeybForm, KeyPadFm;

procedure ExecuteOne;
begin
{$I Dispatch.inc}
end;

function ReadBytes(const Name: string): AnsiString;
var
  S: TFileStream;
begin
  Result := '';
  S := TFileStream.Create(Name, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Result, S.Size);
    if S.Size > 0 then S.ReadBuffer(Result[1], S.Size);
  finally
    S.Free;
  end;
end;

procedure Registers;
var
  I: Integer;
  S: AnsiString;
begin
  S := '';
  for I := 0 to 6 do S := S + ' ' + AnsiString(IntToHex(aaa.regs[I] and $FF, 2));
  WriteLn(Copy(S, 2, 100));
end;

var
  I, Row, LastIP: Integer;
  Line: AnsiString;
begin
  SetTextCodePage(Output, 1252);  { the bytes as they are, not converted for the console }
  try
    FormMain := TFormMain.Create;
    FormRamHex := TFormRamHex.Create; formStep := TformStep.Create; formMaze := TformMaze.Create;
    formHeat := TformHeat.Create; formVDU := TformVdu.Create; FormKeybIn := TFormKeybIn.Create;
    formTlight := TformTlight.Create; formSevenSeg := TformSevenSeg.Create;
    FormLift := TFormLift.Create; FormKeyb := TFormKeyb.Create; FormKeyPad := TFormKeyPad.Create;
    aaa := Taaa.Create;
    aaa.FormCreate(nil);

    { The steps of ButtonAssembleClick. The memo holds the text that is in the file. }
    FormMain.SaveDialog1.FileName := ParamStr(1);
    FormMain.memoSource.Lines.Text := string(ReadBytes(ParamStr(1)));
    aaa.freeAllTokNodes;
    aaa.CPUReset;
    aaa.TokeniseSource;
    aaa.Parse;
    if aaa.ok then aaa.calcJumps;

    WriteLn('ok ', aaa.ok);
    WriteLn('--- list file');
    Write(AnsiString(FormMain.memoList.Lines.Text));
    if aaa.ok then
    begin
      WriteLn('--- registers: AL BL CL DL IP SP SR');
      aaa.continuous := True;
      LastIP := -1;
      for I := 1 to StrToInt(ParamStr(2)) do
      begin
        if not aaa.ok or (LastIP = aaa.regs[IP]) and (aaa.ram[aaa.regs[IP] and $FF].opHex = 0) then
          Break;
        LastIP := aaa.regs[IP];
        ExecuteOne;
        Registers;
        if aaa.ok and (I mod 40 = 0) then aaa.TimerHWTimer(nil);
      end;
    end;
    WriteLn('--- memory');
    for Row := 0 to 15 do
    begin
      Line := '';
      for I := 0 to 15 do
        if aaa.ram[Row * 16 + I] = nil then Line := Line + ' --'
        else Line := Line + ' ' + AnsiString(aaa.ram[Row * 16 + I].opAscii);
      WriteLn(Copy(Line, 2, 100));
    end;
    WriteLn('--- events');
    Write(Events);
  except
    on E: Exception do
    begin
      WriteLn('EXCEPTION ', AnsiString(E.ClassName), ': ', AnsiString(E.Message));
      Halt(7);
    end;
  end;
end.
