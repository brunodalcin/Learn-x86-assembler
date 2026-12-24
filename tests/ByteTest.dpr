program ByteTest;

{ The windows show and read characters through AnsiText. Exits with 0 when all 256 bytes survive. }

{$APPTYPE CONSOLE}

uses
  Windows, AnsiText;

var
  I: Integer;
  S: string;
begin
  for I := 0 to 255 do
  begin
    S := ByteToText(I);
    if (Length(S) <> 1) or (CharToByte(S[1]) <> I) then
    begin
      WriteLn('byte ', I, ' is lost');
      Halt(1);
    end;
    { The simulated memory keeps bytes over 127 as negative numbers. }
    if (I > 127) and (ByteToText(I - 256) <> S) then Halt(2);
  end;
  { The euro sign is $80 in the Windows code page of western systems. }
  if (GetACP = 1252) and (Ord(ByteToText($80)[1]) <> $20AC) then Halt(3);
end.
