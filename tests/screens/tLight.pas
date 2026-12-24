unit tLight;
interface
uses Forms;
type
  TformTlight = class(TForm)
  public
    procedure doLights;
  end;
var
  formTlight: TformTlight;
implementation
uses SysUtils, Assem;

procedure TformTlight.doLights;
begin
  { What the real screen receives: the value of AL. }
  Event('tLight ' + AnsiString(IntToHex(aaa.regs[AL] and $FF, 2)));
end;

end.
