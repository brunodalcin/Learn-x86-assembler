unit KeyPadFm;
interface
uses Forms;
type
  TFormKeyPad = class(TForm)
  public
    function getState: Byte;
  end;
var
  FormKeyPad: TFormKeyPad;
implementation
uses SysUtils, Assem;

function TFormKeyPad.getState: Byte;
begin
  Result := 49;
end;

end.
