unit KeybForm;
interface
uses Forms;
type
  TFormKeyb = class(TForm)
  public
    function getState: Byte;
  end;
var
  FormKeyb: TFormKeyb;
implementation
uses SysUtils, Assem;

function TFormKeyb.getState: Byte;
begin
  Result := 65;
end;

end.
