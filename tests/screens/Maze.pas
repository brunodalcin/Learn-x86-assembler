unit Maze;
interface
uses Forms;
type
  TformMaze = class(TForm)
  public
    procedure doMaze;
  end;
var
  formMaze: TformMaze;
implementation
uses SysUtils, Assem;

procedure TformMaze.doMaze;
begin
  { What the real screen receives: the value of AL. }
  Event('Maze ' + AnsiString(IntToHex(aaa.regs[AL] and $FF, 2)));
end;

end.
