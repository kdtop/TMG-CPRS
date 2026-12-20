unit fTableData;
//kt //codex added entire unit 12/20/26

interface

uses
  Winapi.Windows, Winapi.Messages, System.Classes, Vcl.Controls, Vcl.ExtCtrls, Vcl.OleCtrls, SHDocVw, fPage,
  VA508AccessibilityManager, System.UITypes, Vcl.StdCtrls, System.ImageList, Vcl.ImgList, Vcl.Buttons;

const
  UM_TABLE_DATA_EDIT = WM_APP + 272;

type
  TfrmTableData = class(TfrmPage)
    pnlTop: TPanel;
    pnlBottom: TPanel;
    cbShowEmptySections: TCheckBox;
    wbTableData: TWebBrowser;
    btnGrid: TBitBtn;
    btnList: TBitBtn;
    ImageList1: TImageList;
    procedure cbShowEmptySectionsClick(Sender: TObject);
    procedure wbTableDataDocumentComplete(ASender: TObject; const pDisp: IDispatch;
      const URL: OleVariant);
    procedure wbTableDataBeforeNavigate2(ASender: TObject; const pDisp: IDispatch;
      const URL, Flags, TargetFrameName, PostData, Headers: OleVariant; var Cancel: WordBool);
    procedure btnGridClick(Sender: TObject);
    procedure btnListClick(Sender: TObject);
  private
    FPendingHTML: string;
    FLoadGeneration: Integer;
    FDisplayedDFN, FEditSectionIEN, FDisplayMessage: string;
    FDisplayedRows: TArray<string>;
    FEditing: Boolean;
    FListMode: Boolean;
    procedure UMEditSection(var Message: TMessage); message UM_TABLE_DATA_EDIT;
    procedure RefreshTableData;
    procedure RenderTableData;
    procedure EditSection(const SectionIEN: string);
    function LoadSectionRows(const SectionIEN: string; out SectionName: string; Rows: TStrings): string;
    function CollectChanges(Original, Edited, Changes: TStrings): string;
    procedure Push(const DFN, SectionIEN: string; NoteIEN: Int64; Changes: TStrings);
    function BuildTableHTML(const Rows: TArray<string>; const MessageText: string): string;
  protected
    procedure Loaded; override;
  public
    procedure ClearPtData; override;
    procedure DisplayPage; override;
  end;

var
  frmTableData: TfrmTableData;

implementation

uses
  System.SysUtils, System.Variants, Winapi.ActiveX, MSHTML, ORFn, rTableData,
  System.NetEncoding, uCore, VA508AccessibilityRouter, Vcl.Dialogs, Vcl.Forms, fTopicTableEdit, fNotes, uTMGOptions;

{$R *.dfm}

const
  ShowEmptySectionsKey = 'frmTableData.ShowEmptySections';
  ListModeKey = 'frmTableData.ListMode';

function TableSectionCaption(const SectionName: string): string;
begin
  Result := StringReplace(SectionName, '_', ' ', [rfReplaceAll]);
  if Result = '' then begin
    Result := 'UNSECTIONED';
  end;
  Result := Result + ' TABLE DATA SECTION';
end;

procedure TfrmTableData.Loaded;
begin
  inherited;
  if not (csDesigning in ComponentState) then begin
    cbShowEmptySections.Checked := uTMGOptions.ReadBool(ShowEmptySectionsKey, False);
    cbShowEmptySections.OnClick := cbShowEmptySectionsClick;
    FListMode := uTMGOptions.ReadBool(ListModeKey, False);
  end;
end;

procedure TfrmTableData.cbShowEmptySectionsClick(Sender: TObject);
begin
  uTMGOptions.WriteBool(ShowEmptySectionsKey, cbShowEmptySections.Checked);
  if (FDisplayedDFN <> '') and (FDisplayedDFN = Patient.DFN) then begin
    RenderTableData;
  end;
end;

procedure TfrmTableData.ClearPtData;
var
  Document: IHTMLDocument2;
begin
  inherited ClearPtData;
  Inc(FLoadGeneration);
  FPendingHTML := '';
  FDisplayedDFN := '';
  FDisplayedRows := nil;
  FDisplayMessage := '';
  FEditSectionIEN := '';
  if wbTableData.HandleAllocated then begin
    if Supports(wbTableData.Document, IHTMLDocument2, Document) and Assigned(Document.body) then begin
      Document.body.innerHTML := '';
    end;
    wbTableData.Navigate('about:blank');
  end;
end;

procedure TfrmTableData.DisplayPage;
begin
  inherited DisplayPage;
  if not FEditing then begin
    RefreshTableData;
  end;
end;

procedure TfrmTableData.RefreshTableData;
var
  DFN, Status, MessageText: string;
  Rows: TStringList;
  Generation, Index: Integer;
begin
  Inc(FLoadGeneration);
  Generation := FLoadGeneration;
  FPendingHTML := '';
  FDisplayedDFN := '';
  FDisplayedRows := nil;
  FEditSectionIEN := '';
  //kt //codex original --> TWinControl(wbTableData).Visible := False;
  // A hidden WebBrowser may not activate or fire OnDocumentComplete.
  DFN := Patient.DFN;
  Rows := TStringList.Create;
  try
    if DFN = '' then begin
      MessageText := 'Select a patient to view table data.';
    end else begin
      Status := ListAllTableData(Rows, DFN);
      if Status <> '1^OK' then begin
        MessageText := 'Could not load table data. ' + Piece(Status, '^', 2);
      end else if Rows.Count = 0 then begin
        MessageText := 'No table data sections are configured.';
      end;
    end;
    if (Generation <> FLoadGeneration) or (Patient.DFN <> DFN) then begin
      Exit;
    end;
    FDisplayedDFN := DFN;
    SetLength(FDisplayedRows, Rows.Count);
    for Index := 0 to Rows.Count - 1 do begin
      FDisplayedRows[Index] := Rows[Index];
    end;
    FDisplayMessage := MessageText;
    RenderTableData;
  finally
    Rows.Free;
  end;
end;

procedure TfrmTableData.RenderTableData;
begin
  FEditSectionIEN := '';
  FPendingHTML := BuildTableHTML(FDisplayedRows, FDisplayMessage);
  wbTableData.Navigate('about:blank');
end;

procedure TfrmTableData.wbTableDataDocumentComplete(ASender: TObject; const pDisp: IDispatch;
  const URL: OleVariant);
var
  Document: IHTMLDocument2;
  Content: OleVariant;
begin
  if (FPendingHTML = '') or not Supports(wbTableData.Document, IHTMLDocument2, Document) then begin
    Exit;
  end;
  Content := VarArrayCreate([0, 0], varVariant);
  Content[0] := FPendingHTML;
  FPendingHTML := '';
  Document.write(PSafeArray(TVarData(Content).VArray));
  Document.close;
end;

procedure TfrmTableData.wbTableDataBeforeNavigate2(ASender: TObject; const pDisp: IDispatch;
  const URL, Flags, TargetFrameName, PostData, Headers: OleVariant; var Cancel: WordBool);
var
  ActionURL, SectionIEN: string;
begin
  ActionURL := StringReplace(VarToStr(URL), '%5E', '^', [rfReplaceAll, rfIgnoreCase]);
  if not SameText(Piece(ActionURL, '^', 1), 'about:TableDataEdit') then begin
    Exit;
  end;
  Cancel := True;
  SectionIEN := Piece(ActionURL, '^', 2);
  if FEditing or (FPendingHTML <> '') or (FDisplayedDFN = '') or
    (FDisplayedDFN <> Patient.DFN) or (SectionIEN = '') then begin
    Exit;
  end;
  FEditSectionIEN := SectionIEN;
  PostMessage(Handle, UM_TABLE_DATA_EDIT, WPARAM(FLoadGeneration), 0);
end;

procedure TfrmTableData.UMEditSection(var Message: TMessage);
var
  SectionIEN: string;
begin
  if not Visible or FEditing or (Message.WParam <> WPARAM(FLoadGeneration)) or
    (FEditSectionIEN = '') or (FDisplayedDFN = '') or (FDisplayedDFN <> Patient.DFN) then begin
    Exit;
  end;
  SectionIEN := FEditSectionIEN;
  FEditSectionIEN := '';
  FEditing := True;
  try
    EditSection(SectionIEN);
  finally
    FEditing := False;
  end;
end;

function TfrmTableData.LoadSectionRows(const SectionIEN: string; out SectionName: string;
  Rows: TStrings): string;
//kt //codex added entire function 12/20/26
var
  Line, RowType, KeyName: string;
  InSection: Boolean;
begin
  InSection := False;
  for Line in FDisplayedRows do begin
    RowType := Piece(Line, '^', 1);
    if RowType = '0' then begin
      if InSection then begin
        Break;
      end;
      InSection := Piece(Line, '^', 3) = SectionIEN;
      if InSection then begin
        SectionName := Piece(Line, '^', 2);
      end;
    end else if InSection and (RowType = '1') then begin
      KeyName := Piece(Line, '^', 2);
      if Rows.IndexOfName(KeyName) >= 0 then begin
        Exit('The section contains more than one row for "' + KeyName + '".');
      end;
      Rows.Add(KeyName + #9 + Piece(Line, '^', 3));
    end;
  end;
  if not InSection then begin
    Exit('The selected table data section is unavailable.');
  end;
  Result := '';
end;

function TryReadTableEditRow(const Line: string; out KeyName, Value: string): Boolean;
//kt //codex added entire function 12/20/26
var
  Delimiter: Integer;
  Cursor: PChar;
begin
  if Copy(Line, 1, 1) = '"' then begin
    Cursor := PChar(Line);
    KeyName := AnsiExtractQuotedStr(Cursor, '"');
    if Cursor^ <> ':' then begin
      Exit(False);
    end;
    Value := Copy(string(Cursor), 2, MaxInt);
  end else begin
    Delimiter := Pos(':', Line);
    if Delimiter = 0 then begin
      Exit(False);
    end;
    KeyName := Trim(Copy(Line, 1, Delimiter - 1));
    Value := Copy(Line, Delimiter + 1, MaxInt);
  end;
  // The editor inserts one space after the colon. Preserve any additional spaces.
  if Copy(Value, 1, 1) = ' ' then begin
    Delete(Value, 1, 1);
  end;
  Result := KeyName <> '';
end;

function TfrmTableData.CollectChanges(Original, Edited, Changes: TStrings): string;
//kt //codex added entire function 12/20/26
var
  Seen: TStringList;
  Line, KeyName, Value: string;
  //kt //codex original --> Delimiter, OriginalIndex, Index: Integer;
  OriginalIndex, Index: Integer;
begin
  Changes.Clear;
  Seen := TStringList.Create;
  try
    Seen.CaseSensitive := False;
    for Index := 0 to Edited.Count - 1 do begin
      Line := Edited[Index];
      //kt //codex original --> if Trim(Line) = '' then begin
      if (Trim(Line) = '') or (Copy(TrimLeft(Line), 1, 1) = '#') then begin
        Continue;
      end;
      //kt //codex original --> Delimiter := Pos(#9, Line);
      //kt //codex original --> if Delimiter <= 1 then begin
      //kt //codex original -->   Exit(Format('Line %d needs a key followed by Tab and the value.', [Index + 1]));
      //kt //codex original --> end;
      //kt //codex original --> KeyName := Copy(Line, 1, Delimiter - 1);
      //kt //codex original --> Value := Copy(Line, Delimiter + 1, MaxInt);
      if not TryReadTableEditRow(Line, KeyName, Value) then begin
        Exit(Format('Line %d needs a name followed by a colon and the value.', [Index + 1]));
      end;
      if Seen.IndexOf(KeyName) >= 0 then begin
        Exit('Enter "' + KeyName + '" only once.');
      end;
      Seen.Add(KeyName);
      OriginalIndex := Original.IndexOfName(KeyName);
      if OriginalIndex >= 0 then begin
        if Original.ValueFromIndex[OriginalIndex] = Value then begin
          Continue;
        end;
        KeyName := Original.Names[OriginalIndex];
      end;
      if (Length(KeyName) < 3) or (Length(KeyName) > 80) or
        (KeyName[1] = '@') or (Pos('^', KeyName) <> 0) then begin
        Exit(Format('Line %d needs a key of 3 to 80 characters. Keys cannot begin with @ or contain ^.', [Index + 1]));
      end;
      if (Trim(Value) = '') or (Length(Value) > 160) or (Value = '@') or
        (Pos('^', Value) <> 0) or (Pos(#9, Value) <> 0) then begin
        Exit(Format('Line %d needs a value of 1 to 160 characters. Values cannot be @ or contain ^ or Tab.', [Index + 1]));
      end;
      Changes.Add(KeyName + #9 + Value);
    end;
    for Index := 0 to Original.Count - 1 do begin
      KeyName := Original.Names[Index];
      if Seen.IndexOf(KeyName) < 0 then begin
        Exit('Restore the row for "' + KeyName + '" before saving. This editor saves additions and value changes.');
      end;
    end;
  finally
    Seen.Free;
  end;
  Result := '';
end;

procedure TfrmTableData.EditSection(const SectionIEN: string);
//kt //codex added entire procedure 12/20/26
var
  Editor: TfrmTopicTableEdit;
  Original, Edited, Changes, Saved: TStringList;
  DFN, SectionName, Title, ErrorText, Status, KeyName, Line: string;
  Generation, Index, RowIndex: Integer;
  NoteIEN: Int64;
begin
  DFN := FDisplayedDFN;
  Generation := FLoadGeneration;
  NoteIEN := 0;
  if Assigned(frmNotes) then begin
    NoteIEN := frmNotes.ActiveTableEditIEN;
  end;
  Original := TStringList.Create;
  Edited := TStringList.Create;
  Changes := TStringList.Create;
  Saved := TStringList.Create;
  try
    Original.NameValueSeparator := #9;
    Changes.NameValueSeparator := #9;
    Saved.NameValueSeparator := #9;
    ErrorText := LoadSectionRows(SectionIEN, SectionName, Original);
    if ErrorText <> '' then begin
      MessageDlg(ErrorText, mtError, [mbOK], 0);
      Exit;
    end;
    Title := TableSectionCaption(SectionName);
    //kt //codex original --> Editor := TfrmTopicTableEdit.Create(Self, Title, Original, True);
    Edited.Add('#NOTE: Use '':'' to separate name and value.');
    Edited.Add('');
    for Index := 0 to Original.Count - 1 do begin
      KeyName := Original.Names[Index];
      if (Pos(':', KeyName) <> 0) or (Trim(KeyName) <> KeyName) or
        (Copy(KeyName, 1, 1) = '#') or (Copy(KeyName, 1, 1) = '"') then begin
        KeyName := AnsiQuotedStr(KeyName, '"');
      end;
      Edited.Add(KeyName + ': ' + Original.ValueFromIndex[Index]);
    end;
    Editor := TfrmTopicTableEdit.Create(Self, Title, Edited, True);
    try
      while Editor.ShowModal = mrOK do begin
        if (Generation <> FLoadGeneration) or (DFN <> Patient.DFN) then begin
          MessageDlg('The patient context changed. The remaining edits were not saved.', mtError, [mbOK], 0);
          Break;
        end;
        Editor.CopyEditedLines(Edited);
        ErrorText := CollectChanges(Original, Edited, Changes);
        if ErrorText = '' then begin
          for Index := 0 to Changes.Count - 1 do begin
            if (Generation <> FLoadGeneration) or (DFN <> Patient.DFN) then begin
              ErrorText := 'The patient context changed. The remaining edits were not saved.';
              Break;
            end;
            KeyName := Changes.Names[Index];
            Line := Changes[Index];
            Status := SaveTableDataValue(DFN, SectionName, KeyName, Changes.ValueFromIndex[Index], SectionIEN);
            if Status <> '1^OK' then begin
              ErrorText := 'Could not save "' + KeyName + '". ' + Copy(Status, Pos('^', Status) + 1, MaxInt);
              Break;
            end;
            RowIndex := Original.IndexOfName(KeyName);
            if RowIndex < 0 then begin
              Original.Add(Line);
            end else begin
              Original[RowIndex] := Line;
            end;
            RowIndex := Saved.IndexOfName(KeyName);
            if RowIndex < 0 then begin
              Saved.Add(Line);
            end else begin
              Saved[RowIndex] := Line;
            end;
          end;
        end;
        if ErrorText = '' then begin
          Break;
        end;
        MessageDlg(ErrorText, mtError, [mbOK], 0);
        if (Generation <> FLoadGeneration) or (DFN <> Patient.DFN) then begin
          Break;
        end;
      end;
    finally
      Editor.Free;
    end;
    if Saved.Count > 0 then begin
      Push(DFN, SectionIEN, NoteIEN, Saved);
      if (Generation = FLoadGeneration) and (DFN = Patient.DFN) and Visible then begin
        RefreshTableData;
      end;
    end;
  finally
    Saved.Free;
    Changes.Free;
    Edited.Free;
    Original.Free;
  end;
end;

procedure TfrmTableData.Push(const DFN, SectionIEN: string; NoteIEN: Int64; Changes: TStrings);
var
  SavedKeys, Links: TStringList;
  Status, ErrorText: string;
  Index: Integer;
begin
  if (NoteIEN <= 0) or (DFN <> Patient.DFN) or not Assigned(frmNotes) or
    (frmNotes.ActiveTableEditIEN <> NoteIEN) then begin
    Exit;
  end;
  SavedKeys := TStringList.Create;
  Links := TStringList.Create;
  try
    for Index := 0 to Changes.Count - 1 do begin
      SavedKeys.Add(Changes.Names[Index]);
    end;
    Status := ListTableLinkUpdates(Links, DFN, SectionIEN, SavedKeys);
    if Status <> '1^OK' then begin
      ErrorText := Copy(Status, Pos('^', Status) + 1, MaxInt);
    end else begin
      frmNotes.ApplyTableDataLinks(DFN, NoteIEN, Links, ErrorText);
    end;
    if ErrorText <> '' then begin
      MessageDlg('The shared data was saved. Some note rows could not be refreshed.' +
        sLineBreak + ErrorText, mtWarning, [mbOK], 0);
    end;
  finally
    Links.Free;
    SavedKeys.Free;
  end;
end;

function TableSectionColor(const SectionIEN: string): string;
const
  Palette: array[0..11] of string = (
    '#4B5563', '#315B86', '#39634C', '#664D83', '#306A70', '#8A5632',
    '#85465F', '#47677E', '#665F32', '#6F506C', '#366A5D', '#79524A');
var
  IEN: Int64;
begin
  IEN := StrToInt64Def(SectionIEN, 0);
  if IEN < 0 then begin
    IEN := 0;
  end;
  Result := Palette[IEN mod Length(Palette)];
end;

procedure TfrmTableData.btnGridClick(Sender: TObject);
begin
  inherited;
  if not FListMode then begin
    Exit;
  end;
  FListMode := False;
  uTMGOptions.WriteBool(ListModeKey, FListMode);
  if FDisplayedDFN = Patient.DFN then begin
    RenderTableData;
  end;
end;

procedure TfrmTableData.btnListClick(Sender: TObject);
begin
  inherited;
  if FListMode then begin
    Exit;
  end;
  FListMode := True;
  uTMGOptions.WriteBool(ListModeKey, FListMode);
  if FDisplayedDFN = Patient.DFN then begin
    RenderTableData;
  end;
end;

function TfrmTableData.BuildTableHTML(const Rows: TArray<string>; const MessageText: string): string;
//kt //codex added entire function 12/20/26
const
  EmptySection = '<tr><td colspan="2" class="empty">No values recorded.</td></tr>';
  EndSection = '<tr class="spacer"><td colspan="2">&nbsp;</td></tr></tbody></table></div>';
var
  HTML, SectionRows: TStringList;
  Line, RowType, SectionName, SectionIEN, KeyName, Value: string;
  SectionOpen, HasValues, DisplayedSection: Boolean;

  procedure DisplaySection;
  begin
    if not SectionOpen or (not HasValues and not cbShowEmptySections.Checked) then begin
      Exit;
    end;
    HTML.Add('<div class="section"><table class="data">' +
      '<colgroup><col style="width: 40%"><col></colgroup><thead><tr>' +
      '<th colspan="2" scope="colgroup" style="background-color:' + TableSectionColor(SectionIEN) +
      '">' + TNetEncoding.HTML.Encode(TableSectionCaption(SectionName)));
    if SectionIEN <> '' then begin
      HTML.Add('<a class="edit" href="about:TableDataEdit^' +
        TNetEncoding.HTML.Encode(SectionIEN) + '">Edit</a>');
    end;
    HTML.Add('</th></tr></thead><tbody>');
    if SectionRows.Count = 0 then begin
      HTML.Add(EmptySection);
    end else begin
      HTML.AddStrings(SectionRows);
    end;
    HTML.Add(EndSection);
    DisplayedSection := True;
  end;

begin
  HTML := TStringList.Create;
  SectionRows := TStringList.Create;
  try
    HTML.Add('<!DOCTYPE html><html><head><meta http-equiv="X-UA-Compatible" content="IE=edge"><style>');
    HTML.Add('body { color: #202020; font-family: Segoe UI, Tahoma, Arial, sans-serif; margin: 0; padding: 8px; }');
    if FListMode then begin
      HTML.Add('.section { display: block; width: 100%; max-width: 100%; margin: 0 0 8px 0; }');
    end else begin
      HTML.Add('.section { display: inline-block; vertical-align: top; width: 340px; max-width: 100%; margin: 0 8px 8px 0; }');
    end;
    HTML.Add('.data { width: 100%; table-layout: fixed; border: 1px solid #9fbad0; border-collapse: separate; border-radius: 4px; border-spacing: 0; }');
    HTML.Add('.data th { background: #2f75b5; color: #fff; font-size: 12px; padding: 5px 8px; text-align: left; word-wrap: break-word; }');
    HTML.Add('.data td { font: 12px Consolas, Courier New, monospace; padding: 3px 8px; vertical-align: top; white-space: pre-wrap; word-wrap: break-word; }');
    HTML.Add('.data .edit { color: #fff; font-size: 11px; font-weight: normal; margin-left: 12px; text-decoration: underline; }');
    HTML.Add('.data .spacer td { height: 14px; padding: 0; }');
    HTML.Add('.empty, .data .empty { color: #666; font: italic 12px Segoe UI, Tahoma, Arial, sans-serif; }');
    HTML.Add('</style></head><body>');
    if MessageText <> '' then begin
      HTML.Add('<p class="empty">' + TNetEncoding.HTML.Encode(MessageText) + '</p>');
    end;
    SectionOpen := False;
    HasValues := False;
    DisplayedSection := False;
    for Line in Rows do begin
      RowType := Piece(Line, '^', 1);
      if RowType = '0' then begin
        DisplaySection;
        SectionRows.Clear;
        SectionName := Piece(Line, '^', 2);
        SectionIEN := Piece(Line, '^', 3);
        SectionOpen := True;
        HasValues := False;
      end else if (RowType = '1') and SectionOpen then begin
        KeyName := TNetEncoding.HTML.Encode(Piece(Line, '^', 2));
        Value := Piece(Line, '^', 3);
        HasValues := HasValues or (Trim(Value) <> '');
        SectionRows.Add('<tr><td>' + KeyName + '</td><td>' +
          TNetEncoding.HTML.Encode(Value) + '</td></tr>');
      end;
    end;
    DisplaySection;
    if not DisplayedSection and (MessageText = '') then begin
      HTML.Add('<p class="empty">No sections have recorded values.</p>');
    end;
    HTML.Add('</body></html>');
    Result := HTML.Text;
  finally
    SectionRows.Free;
    HTML.Free;
  end;
end;

initialization
  SpecifyFormIsNotADialog(TfrmTableData);

end.
