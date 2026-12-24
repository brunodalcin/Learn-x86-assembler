unit sevSeg;
interface
uses Forms;
type
  TformSevenSeg = class(TForm)
  public
    procedure sevenseg;
  end;
var
  formSevenSeg: TformSevenSeg;
implementation
uses SysUtils, Assem;

procedure TformSevenSeg.sevenseg;
begin
  { What the real screen receives: the value of AL. }
  Event('sevSeg ' + AnsiString(IntToHex(aaa.regs[AL] and $FF, 2)));
end;

end.
