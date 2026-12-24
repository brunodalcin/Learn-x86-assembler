unit Mainform;
{ Stand-in for the main window. Text positions count characters, with CR LF as two, as in TMemo. }
interface
uses Classes, Graphics, Controls, Forms;
type
  TMemoLines = class
  private
    function LineStart(Index: Integer): Integer;
    function GetLine(Index: Integer): string;
    procedure SetLine(Index: Integer; const S: string);
  public
    Text: string;
    SelStart: Integer;
    function Count: Integer;
    procedure Add(const S: string);
    procedure Delete(Index: Integer);
    procedure Clear;
    property Strings[Index: Integer]: string read GetLine write SetLine; default;
  end;

  TMemo = class(TControl)
  private
    function GetSelStart: Integer;
    procedure SetSelStart(Value: Integer);
    function GetSelText: string;
    procedure SetSelText(const Value: string);
  public
    Lines: TMemoLines;
    SelLength: Integer;
    ReadOnly, Modified: Boolean;
    constructor Create;
    procedure SetFocus;
    procedure Clear;
    function GetTextLen: Integer;
    function Perform(Msg, W, L: LongInt): LongInt;
    property SelStart: Integer read GetSelStart write SetSelStart;
    property SelText: string read GetSelText write SetSelText;
  end;

  TListBox = class(TControl)
  public
    Items: TStringList;
    ItemIndex: Integer;
    constructor Create;
  end;

  TCheckBox = class(TControl)
  public
    Checked: Boolean;
  end;
  TPageControl = class
  public
    ActivePage: TObject;
  end;
  TSaveDialog = class
  public
    FileName: string;
  end;

  TFormMain = class(TForm)
  public
    labelAL, labelBL, labelCL, labelDL, labelIP, labelSP, labelSR: TControl;
    memoSource, memoList, MemoAsmLog, RichEdit1: TMemo;
    ListBoxTokens: TListBox;
    CheckBoxRunLog, CheckBoxAsmLog: TCheckBox;
    PageControl1: TPageControl;
    TabSheetSourceCode: TObject;
    SaveDialog1: TSaveDialog;
    wasContinuous: Boolean;
    constructor Create;
    procedure myShow(aForm: TForm);
    procedure doHalt;
    procedure currInstr;
    procedure Status(aMessage: string; bgColor, textColor: TColor);
  end;

var
  FormMain: TFormMain;

implementation
uses Assem;

function TMemoLines.Count: Integer;
var I: Integer;
begin
  Result := 0;
  for I := 1 to Length(Text) do
    if Text[I] = #10 then Inc(Result);
end;

function TMemoLines.LineStart(Index: Integer): Integer;
begin
  Result := 1;
  while Index > 0 do
  begin
    while Text[Result] <> #10 do Inc(Result);
    Inc(Result);
    Dec(Index);
  end;
end;

function TMemoLines.GetLine(Index: Integer): string;
begin
  Result := Copy(Text, LineStart(Index), Length(Text));
  Result := Copy(Result, 1, Pos(#13, Result + #13) - 1);
end;

procedure TMemoLines.SetLine(Index: Integer; const S: string);
var
  First: Integer;
begin
  First := LineStart(Index);
  System.Delete(Text, First, Length(GetLine(Index)));
  System.Insert(S, Text, First);
  SelStart := First - 1 + Length(S);
end;

procedure TMemoLines.Add(const S: string);
begin
  Text := Text + S + #13#10;
  SelStart := Length(Text);
end;

procedure TMemoLines.Delete(Index: Integer);
begin
  if Index <> 0 then Halt(9);
  System.Delete(Text, 1, Pos(#10, Text));
end;

procedure TMemoLines.Clear;
begin
  Text := '';
  SelStart := 0;
end;

constructor TMemo.Create;
begin
  Lines := TMemoLines.Create;
end;

function TMemo.GetSelStart: Integer;
begin
  Result := Lines.SelStart;
end;

procedure TMemo.SetSelStart(Value: Integer);
begin
  Lines.SelStart := Value;
  SelLength := 0;
end;

function TMemo.GetSelText: string;
begin
  { The real memo would never show the mark past its end, and the caller would never stop. }
  if SelStart >= Length(Lines.Text) then
  begin
    WriteLn('HANG: the jump mark is not in the list file');
    Halt(8);
  end;
  Result := Copy(Lines.Text, SelStart + 1, SelLength);
end;

procedure TMemo.SetSelText(const Value: string);
begin
  System.Delete(Lines.Text, SelStart + 1, SelLength);
  System.Insert(Value, Lines.Text, SelStart + 1);
end;

procedure TMemo.Clear;
begin
  Lines.Clear;
end;

procedure TMemo.SetFocus;
begin
end;

function TMemo.GetTextLen: Integer;
begin
  Result := Length(Lines.Text);
end;

function TMemo.Perform(Msg, W, L: LongInt): LongInt;
begin
  Result := 0;
end;

constructor TListBox.Create;
begin
  Items := TStringList.Create;
end;

constructor TFormMain.Create;
begin
  labelAL := TControl.Create; labelBL := TControl.Create; labelCL := TControl.Create;
  labelDL := TControl.Create; labelIP := TControl.Create; labelSP := TControl.Create;
  labelSR := TControl.Create;
  memoSource := TMemo.Create; memoList := TMemo.Create;
  MemoAsmLog := TMemo.Create; RichEdit1 := TMemo.Create;
  ListBoxTokens := TListBox.Create;
  CheckBoxRunLog := TCheckBox.Create; CheckBoxAsmLog := TCheckBox.Create;
  PageControl1 := TPageControl.Create;
  SaveDialog1 := TSaveDialog.Create;
end;

procedure TFormMain.myShow(aForm: TForm);
begin
  aForm.Show;
end;

procedure TFormMain.doHalt;
begin
  aaa.continuous := False;
  wasContinuous := False;
  memoSource.SelLength := 0;
end;

procedure TFormMain.currInstr;
begin
end;

procedure TFormMain.Status(aMessage: string; bgColor, textColor: TColor);
begin
  Event('status ' + AnsiString(aMessage));
end;

end.
