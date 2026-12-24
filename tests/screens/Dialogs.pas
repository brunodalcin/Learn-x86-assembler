unit Dialogs;
interface
type
  TMsgDlgType = (mtWarning, mtError, mtInformation);
  TMsgDlgBtn = (mbYes, mbNo, mbOK);
  TMsgDlgButtons = set of TMsgDlgBtn;
function MessageDlg(const Msg: string; Kind: TMsgDlgType; Buttons: TMsgDlgButtons; Help: LongInt): Integer;
implementation
uses Forms;

function MessageDlg(const Msg: string; Kind: TMsgDlgType; Buttons: TMsgDlgButtons; Help: LongInt): Integer;
begin
  Event('dialog ' + AnsiString(Msg));
  Result := 1;
end;

end.
