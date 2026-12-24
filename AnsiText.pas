unit AnsiText;

{ The simulated machine stores one byte per character. Delphi strings have held
  two bytes per character since Delphi 2009. Everything that goes from one to
  the other passes through here, with the Windows code page, as Delphi 6 did. }

interface

function CharToByte(c : Char) : Byte;          { the euro sign -> $80 }
function ByteToText(value : Integer) : String; { $80 -> the euro sign }

implementation

function CharToByte(c : Char) : Byte;
var s : String;
    a : AnsiString;
begin
  s := c;
  a := AnsiString(s);

  if length(a) = 0 then
    result := ord('?')
  else
    result := ord(a[1])
end;

function ByteToText(value : Integer) : String;
var a : AnsiString;
begin
  setLength(a, 1);
  a[1]   := AnsiChar(value AND $FF);   { ram holds signed values }
  result := String(a)
end;

end.
