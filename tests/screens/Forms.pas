unit Forms;
{ Stand-ins for the VCL: just enough for the untouched Assem.pas to run without screens. }
interface
type
  TForm = class
  public
    Visible: Boolean;
    procedure Show;
    procedure Close;
  end;
  TApplication = class
    procedure ProcessMessages;
  end;
var
  Application: TApplication;
  Events: AnsiString;
procedure Event(const S: AnsiString);
implementation

procedure Event(const S: AnsiString);
begin
  Events := Events + S + #13#10;
end;

procedure TForm.Show;
begin
  if not Visible then Event('show ' + AnsiString(ClassName));
  Visible := True;
end;

procedure TForm.Close;
begin
  if Visible then Event('close ' + AnsiString(ClassName));
  Visible := False;
end;

procedure TApplication.ProcessMessages;
begin
end;

initialization
  Application := TApplication.Create;
end.
