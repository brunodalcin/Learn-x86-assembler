unit Stepper;
interface
uses Forms;
type
  TformStep = class(TForm)
  public
    procedure step;
  end;
var
  formStep: TformStep;
implementation
uses SysUtils, Assem;

procedure TformStep.step;
begin
  { What the real screen receives: the value of AL. }
  Event('Stepper ' + AnsiString(IntToHex(aaa.regs[AL] and $FF, 2)));
end;

end.
