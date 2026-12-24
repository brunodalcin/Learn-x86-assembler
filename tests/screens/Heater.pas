unit Heater;
interface
uses Forms;
type
  TformHeat = class(TForm)
  public
    procedure hooter;
    function thermostatOn: Boolean;
  end;
var
  formHeat: TformHeat;
implementation
uses SysUtils, Assem;

procedure TformHeat.hooter;
begin
  Event('Heater ' + AnsiString(IntToHex(aaa.regs[AL] and $FF, 2)));
end;

function TformHeat.thermostatOn: Boolean;
begin
  Result := (Length(Events) and 1) = 0;
end;

end.
