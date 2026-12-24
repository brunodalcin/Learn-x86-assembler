unit KeyBin;
interface
uses Forms;
type
  TFormKeybIn = class(TForm)
  public
    function ShowModal: Integer;
  end;
var
  FormKeybIn: TFormKeybIn;
implementation
uses SysUtils, Assem;

const
  Typed = 'Hi 42'#13;
var
  Next: Integer = 0;

function TFormKeybIn.ShowModal: Integer;
begin
  { Same calls as the real window when a key is pressed. }
  aaa.regAssign(AL, Ord(Typed[Next mod Length(Typed) + 1]), dontSetFlags);
  Inc(Next);
  aaa.continuous := True;
  Result := 1;
end;

end.
