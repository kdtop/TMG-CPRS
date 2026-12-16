unit fEmbeddedTemplateSearch;
//kt //codex 12/15/26

interface

uses
  Windows, Messages, Types, Classes, Controls, Forms, StdCtrls, ExtCtrls,
  MSHTML, fDrawers, TMGHTML2, uTemplateSearch;

type
  TfrmEmbeddedTemplateSearch = class(TForm)
    edtSearch: TEdit;
    lbMatches: TListBox;
    SearchTimer: TTimer;
    procedure FormShow(Sender: TObject);
    procedure edtSearchChange(Sender: TObject);
    procedure SearchTimerTimer(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    procedure lbMatchesMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer);
  private
    FDrawers: TfrmDrawers;
    FAnchor: TRect;
    FWorkArea: TRect;
    FSourceWindow: HWND;
    FPreferredWidth: Integer;
    FSearching: Boolean;
    FPreviousOnMessage: TMessageEvent;
    FMatches: TTemplateSearchMatches;
    FSelectedMatch: TTemplateSearchMatch;
    procedure PositionPicker;
    procedure RefreshMatches;
    procedure AcceptMatch(Index: Integer);
    procedure RouteInput(var Msg: TMsg; var Handled: Boolean);
    procedure RestoreInputHandler;
  end;

function ShowEmbeddedTemplateSearch(Drawers: TfrmDrawers; Editor: THtmlObj;
  const InitialSearch: string; const PrefixRange: IHTMLTxtRange): Boolean;

implementation

{$R *.dfm}

uses
  System.UITypes, SysUtils, Math, ComObj;

const
  MaxVisibleMatches = 5;

function ShowEmbeddedTemplateSearch(Drawers: TfrmDrawers; Editor: THtmlObj;
  const InitialSearch: string; const PrefixRange: IHTMLTxtRange): Boolean;
//kt //codex added entire function 12/15/26
var
  Picker: TfrmEmbeddedTemplateSearch;
  Anchor: TRect;
  PrefixText, EnteredText, EditorFontName: string;
  SearchResult: Integer;
  SelectedMatch: TTemplateSearchMatch;
  SourceWindow: HWND;
begin
  Result := False;
  if not Assigned(PrefixRange) or not Assigned(Editor) then begin
    Exit;
  end;
  PrefixText := '.' + InitialSearch;
  try
    if not Editor.TryGetTextRangeScreenBounds(PrefixRange, Anchor) then begin
      Exit;
    end;
    EditorFontName := Editor.FontName;
  except
    on E: EOleSysError do begin
      Exit;
    end;
  end;

  SourceWindow := Windows.GetFocus;
  Picker := TfrmEmbeddedTemplateSearch.Create(GetParentForm(Editor));
  try
    Picker.FDrawers := Drawers;
    Picker.FAnchor := Anchor;
    Picker.FWorkArea := Screen.MonitorFromPoint(Anchor.TopLeft).WorkareaRect;
    Picker.FSourceWindow := SourceWindow;
    Picker.FPreferredWidth := Picker.Width;
    if EditorFontName <> '' then begin
      Picker.edtSearch.Font.Name := EditorFontName;
    end;
    Picker.edtSearch.Font.Height := -Max(1, Anchor.Bottom - Anchor.Top - 2);
    Picker.edtSearch.Height := Anchor.Bottom - Anchor.Top;
    Picker.edtSearch.Text := PrefixText;
    Picker.PositionPicker;
    SearchResult := Picker.ShowModal;
    EnteredText := Picker.edtSearch.Text;
    SelectedMatch := Picker.FSelectedMatch;
  finally
    Picker.RestoreInputHandler;
    Picker.Free;
  end;

  Result := True;
  if SearchResult = mrOk then begin
    ApplyTemplateSearchMatch(Drawers, SelectedMatch, PrefixRange, PrefixText);
  end else if EnteredText <> PrefixText then begin
    Editor.ReplaceTextRange(PrefixRange, PrefixText, EnteredText);
  end;
end;

procedure TfrmEmbeddedTemplateSearch.PositionPicker;
//kt //codex added entire procedure 12/15/26
var
  RowHeight, ListBorder, VisibleRows, AvailableHeight: Integer;
  PopupWidth, PopupHeight: Integer;
begin
  RowHeight := Max(1, Integer(lbMatches.Perform(LB_GETITEMHEIGHT, 0, 0)));
  ListBorder := lbMatches.Height - lbMatches.ClientHeight;
  VisibleRows := Min(Length(FMatches), MaxVisibleMatches);
  if VisibleRows > 0 then begin
    AvailableHeight := FWorkArea.Bottom - FAnchor.Top - edtSearch.Height - ListBorder;
    VisibleRows := Min(VisibleRows, Max(1, AvailableHeight div RowHeight));
  end;
  lbMatches.Visible := VisibleRows > 0;
  PopupHeight := edtSearch.Height;
  if lbMatches.Visible then begin
    Inc(PopupHeight, VisibleRows * RowHeight + ListBorder);
  end;
  PopupWidth := Min(FPreferredWidth, Max(FPreferredWidth div 2, FWorkArea.Right - FAnchor.Left));
  PopupWidth := Min(PopupWidth, FWorkArea.Right - FWorkArea.Left);
  SetBounds(
    Max(FWorkArea.Left, Min(FAnchor.Left, FWorkArea.Right - PopupWidth)),
    Max(FWorkArea.Top, Min(FAnchor.Top, FWorkArea.Bottom - PopupHeight)),
    PopupWidth, PopupHeight);
end;

procedure TfrmEmbeddedTemplateSearch.FormShow(Sender: TObject);
//kt //codex added entire procedure 12/15/26
begin
  edtSearch.SetFocus;
  edtSearch.SelStart := Length(edtSearch.Text);
  edtSearch.SelLength := 0;
  edtSearch.Perform(EM_SETMARGINS, EC_LEFTMARGIN or EC_RIGHTMARGIN, 0);
  FPreviousOnMessage := Application.OnMessage;
  Application.OnMessage := RouteInput;
  SearchTimer.Enabled := True;
end;

procedure TfrmEmbeddedTemplateSearch.RouteInput(var Msg: TMsg; var Handled: Boolean);
//kt //codex added entire procedure 12/15/26
begin
  // Keystrokes queued before the picker took focus still target the HTML editor.
  if (Msg.hwnd = FSourceWindow) and edtSearch.Focused and
     (Msg.message >= WM_KEYDOWN) and (Msg.message <= WM_DEADCHAR) then begin
    Msg.hwnd := edtSearch.Handle;
  end;
  if Assigned(FPreviousOnMessage) then begin
    FPreviousOnMessage(Msg, Handled);
  end;
end;

procedure TfrmEmbeddedTemplateSearch.RestoreInputHandler;
//kt //codex added entire procedure 12/15/26
var
  Handler: TMessageEvent;
begin
  Handler := Application.OnMessage;
  if TObject(TMethod(Handler).Data) = Self then begin
    Application.OnMessage := FPreviousOnMessage;
  end;
end;

procedure TfrmEmbeddedTemplateSearch.edtSearchChange(Sender: TObject);
//kt //codex added entire procedure 12/15/26
begin
  if not Showing then begin
    Exit;
  end;
  if Copy(edtSearch.Text, 1, 1) <> '.' then begin
    ModalResult := mrCancel;
    Exit;
  end;
  FMatches := nil;
  lbMatches.Clear;
  PositionPicker;
  SearchTimer.Enabled := False;
  SearchTimer.Enabled := Length(edtSearch.Text) > 1;
end;

procedure TfrmEmbeddedTemplateSearch.SearchTimerTimer(Sender: TObject);
//kt //codex added entire procedure 12/15/26
begin
  RefreshMatches;
end;

procedure TfrmEmbeddedTemplateSearch.RefreshMatches;
//kt //codex added entire procedure 12/15/26
var
  SearchText: string;
  Match: TTemplateSearchMatch;
  Matches: TTemplateSearchMatches;
begin
  if FSearching or (ModalResult <> mrNone) then begin
    Exit;
  end;
  SearchTimer.Enabled := False;
  SearchText := edtSearch.Text;
  if Length(SearchText) <= 1 then begin
    Exit;
  end;
  FSearching := True;
  try
    Matches := SearchTemplateMatches(FDrawers, TsmTemplate, Copy(SearchText, 2, MaxInt));
  finally
    FSearching := False;
  end;
  if (ModalResult <> mrNone) or (edtSearch.Text <> SearchText) then begin
    Exit;
  end;
  FMatches := Matches;
  lbMatches.Items.BeginUpdate;
  try
    lbMatches.Clear;
    for Match in FMatches do begin
      lbMatches.Items.Add(Match.DisplayText);
    end;
    if Length(FMatches) = 1 then begin
      lbMatches.ItemIndex := 0;
    end;
  finally
    lbMatches.Items.EndUpdate;
  end;
  PositionPicker;
end;

procedure TfrmEmbeddedTemplateSearch.AcceptMatch(Index: Integer);
//kt //codex added entire procedure 12/15/26
begin
  if (Index >= 0) and (Index < Length(FMatches)) then begin
    FSelectedMatch := FMatches[Index];
    ModalResult := mrOk;
  end;
end;

procedure TfrmEmbeddedTemplateSearch.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
//kt //codex added entire procedure 12/15/26
var
  Index: Integer;
begin
  if Shift <> [] then begin
    Exit;
  end;
  case Key of
    VK_ESCAPE: begin
      Key := 0;
      ModalResult := mrCancel;
    end;
    VK_UP, VK_DOWN: begin
      if SearchTimer.Enabled then begin
        RefreshMatches;
      end;
      if Length(FMatches) > 0 then begin
        Index := lbMatches.ItemIndex;
        if Key = VK_DOWN then begin
          Index := Min(High(FMatches), Index + 1);
        end else if Index > 0 then begin
          Dec(Index);
        end;
        lbMatches.ItemIndex := Index;
      end;
      Key := 0;
    end;
    VK_RETURN: begin
      Key := 0;
      if SearchTimer.Enabled then begin
        RefreshMatches;
      end;
      Index := lbMatches.ItemIndex;
      if Index < 0 then begin
        Index := FindUniqueTemplateMatch(FMatches, Copy(edtSearch.Text, 2, MaxInt));
      end;
      AcceptMatch(Index);
    end;
  end;
end;

procedure TfrmEmbeddedTemplateSearch.FormKeyPress(Sender: TObject; var Key: Char);
//kt //codex added entire procedure 12/15/26
begin
  //kt //codex original --> if Key in [#13, #27] then begin
  if (Key = #13) or (Key = #27) then begin //kt //codex 12/15/26
    Key := #0;
  end;
end;

procedure TfrmEmbeddedTemplateSearch.lbMatchesMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
//kt //codex added entire procedure 12/15/26
begin
  if Button = mbLeft then begin
    AcceptMatch(lbMatches.ItemAtPos(Point(X, Y), True));
    if ModalResult = mrNone then begin
      edtSearch.SetFocus;
    end;
  end;
end;

end.
