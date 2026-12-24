unit Lift;
interface
uses Forms;
type
  TFormLift = class(TForm)
  public
    procedure lift;
    function getState: Integer;
  end;
var
  FormLift: TFormLift;
implementation
uses SysUtils, Assem;

procedure TFormLift.lift;
begin
  Event('Lift ' + AnsiString(IntToHex(aaa.regs[AL] and $FF, 2)));
end;

function TFormLift.getState: Integer;
begin
  Result := Length(Events) and $FF;
end;

end.
