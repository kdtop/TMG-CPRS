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
    FDisplayedNoteIEN: Int64; //kt //codex 12/21/26
    FListMode: Boolean;
    procedure RefreshMedicationTables; //kt //codex 12/21/26
    procedure UMEditSection(var Message: TMessage); message UM_TABLE_DATA_EDIT;
    procedure RefreshTableData;
    procedure RenderTableData;
    procedure EditSection(const SectionIEN: string);
    //kt //codex original --> function LoadSectionRows(const SectionIEN: string; out SectionName: string; Rows: TStrings): string;
    //kt //codex original --> function CollectChanges(Original, Edited, Changes: TStrings): string;
    function LoadSectionRows(const SectionIEN: string; out SectionName: string; Rows, RowIENS: TStrings): string; //kt //codex 12/23/26
    function CollectChanges(Original, OriginalIENS, Edited, Parsed, Changes: TStrings; //kt //codex 12/23/26
      out Corrections: TArray<Integer>): string; //kt //codex 12/23/26
    //kt //codex original --> procedure Push(const DFN, SectionIEN: string; NoteIEN: Int64; Changes: TStrings);
    procedure Push(const DFN, SectionIEN, SectionName: string; NoteIEN: Int64; //kt //codex 12/23/26
      Changes, KeylessEdits: TStrings); //kt //codex 12/23/26
    function BuildTableHTML(const Rows: TArray<string>; const MessageText: string): string;
  protected
    procedure Loaded; override;
  public
    procedure ClearPtData; override;
    procedure DisplayPage; override;
  end;

var
  frmTableData: TfrmTableData;
  frmNoteMeds: TfrmTableData; //kt //codex 12/21/26

implementation

uses
  System.SysUtils, System.Variants, Winapi.ActiveX, MSHTML, ORFn, rTableData,
  System.NetEncoding, uCore, VA508AccessibilityRouter, Vcl.Dialogs, Vcl.Forms, fTopicTableEdit, fNotes, uTMGOptions, uConst, rCover; //kt //codex 12/21/26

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
  FDisplayedNoteIEN := 0; //kt //codex 12/21/26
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
    if PageID = CT_NOTEMEDS then begin //kt //codex 12/21/26
      cbShowEmptySections.Visible := False; //kt //codex 12/21/26
      RefreshMedicationTables; //kt //codex 12/21/26
    end else begin //kt //codex 12/21/26
      RefreshTableData; //kt //codex 12/21/26
    end; //kt //codex 12/21/26
  end;
end;

procedure TfrmTableData.RefreshMedicationTables;
//kt //codex added entire procedure 12/21/26
var
  Rows, MedicationRows: TStringList;
  Index, Kind, Generation: Integer;
  Line, CaptionText, EditID, DFN: string;
begin
  Inc(FLoadGeneration);
  Generation := FLoadGeneration;
  DFN := Patient.DFN;
  FDisplayedDFN := '';
  FDisplayedNoteIEN := 0;
  FDisplayMessage := '';
  if Assigned(frmNotes) then begin
    FDisplayedNoteIEN := frmNotes.ActiveTableEditIEN;
  end;
  Rows := TStringList.Create;
  MedicationRows := TStringList.Create;
  try
    if FDisplayedNoteIEN = 0 then begin
      Rows.Add('0^Medication list^');
      if DFN = '' then begin
        Rows.Add('2^Select a patient to view medications.'); //kt //codex 12/22/26
      end else begin
        ListCoverSheetMedications(MedicationRows);
        if (Patient.DFN <> DFN) or (Generation <> FLoadGeneration) then begin
          Exit;
        end;
        if MedicationRows.Count = 0 then begin
          Rows.Add('2^No active medications found.'); //kt //codex 12/22/26
        end;
      end;
      for Line in MedicationRows do begin
        Rows.Add('1^' + Line);
      end;
    end else begin
      for Kind := 1 to 2 do begin
        CaptionText := 'Initial medications';
        if Kind = 2 then begin
          CaptionText := 'Final medications';
        end;
        EditID := '';
        MedicationRows.Clear;
        if frmNotes.ReadMedicationTable(Kind = 2, MedicationRows) then begin
          EditID := IntToStr(Kind);
        end else begin
          MedicationRows.Add('One ' + LowerCase(CaptionText) + ' table is required in the note.');
        end;
        Rows.Add('0^' + CaptionText + '^' + EditID);
        for Line in MedicationRows do begin
          Rows.Add('1^' + Line);
        end;
      end;
    end;
    FDisplayedDFN := DFN;
    SetLength(FDisplayedRows, Rows.Count);
    for Index := 0 to Rows.Count - 1 do begin
      FDisplayedRows[Index] := Rows[Index];
    end;
    RenderTableData;
  finally
    MedicationRows.Free;
    Rows.Free;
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
    if PageID = CT_NOTEMEDS then begin //kt //codex 12/21/26
      if Assigned(frmNotes) then begin //kt //codex 12/21/26
        frmNotes.EditMedicationTable(FDisplayedDFN, FDisplayedNoteIEN, SectionIEN = '2'); //kt //codex 12/21/26
      end; //kt //codex 12/21/26
      RefreshMedicationTables; //kt //codex 12/21/26
    end else begin //kt //codex 12/21/26
      EditSection(SectionIEN); //kt //codex 12/21/26
    end; //kt //codex 12/21/26
  finally
    FEditing := False;
  end;
end;

function TfrmTableData.LoadSectionRows(const SectionIEN: string; out SectionName: string;
  //kt //codex original --> Rows: TStrings): string;
  Rows, RowIENS: TStrings): string; //kt //codex 12/23/26
//kt //codex added entire function 12/20/26
var
  //kt //codex original --> Line, RowType, KeyName: string;
  Line, RowType, KeyName, Value: string; //kt //codex 12/23/26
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
      //kt //codex original --> if Rows.IndexOfName(KeyName) >= 0 then begin
        //kt //codex original --> Exit('The section contains more than one row for "' + KeyName + '".');
      if KeyName = '' then begin //kt //codex 12/23/26
        KeyName := '!'; //kt //codex 12/23/26
      end;
      //kt //codex original --> Rows.Add(KeyName + #9 + Piece(Line, '^', 3));
      Value := Piece(Line, '^', 3); //kt //codex 12/23/26
      if IndexOfTableDataRow(Rows, KeyName, Value) < 0 then begin //kt //codex 12/23/26
        Rows.Add(KeyName + #9 + Value); //kt //codex 12/23/26
        RowIENS.Add(Piece(Line, '^', 4)); //kt //codex 12/23/26
      end; //kt //codex 12/23/26
    end;
  end;
  if not InSection then begin
    Exit('The selected table data section is unavailable.');
  end;
  Result := '';
end;

//kt //codex original --> function TryReadTableEditRow(const Line: string; out KeyName, Value: string): Boolean;
//kt //codex original --> //kt //codex added entire function 12/20/26
//kt //codex original --> var
  //kt //codex original --> Delimiter: Integer;
  //kt //codex original --> Cursor: PChar;
//kt //codex original --> begin
  //kt //codex original --> if Copy(Line, 1, 1) = '"' then begin
    //kt //codex original --> Cursor := PChar(Line);
    //kt //codex original --> KeyName := AnsiExtractQuotedStr(Cursor, '"');
    //kt //codex original --> if Cursor^ <> ':' then begin
      //kt //codex original --> Exit(False);
    //kt //codex original --> end;
    //kt //codex original --> Value := Copy(string(Cursor), 2, MaxInt);
  //kt //codex original --> end else begin
    //kt //codex original --> Delimiter := Pos(':', Line);
    //kt //codex original --> if Delimiter = 0 then begin
      //kt //codex original --> Exit(False);
    //kt //codex original --> end;
    //kt //codex original --> KeyName := Trim(Copy(Line, 1, Delimiter - 1));
    //kt //codex original --> Value := Copy(Line, Delimiter + 1, MaxInt);
  //kt //codex original --> end;
  //kt //codex original --> // The editor inserts one space after the colon. Preserve any additional spaces.
  //kt //codex original --> if Copy(Value, 1, 1) = ' ' then begin
    //kt //codex original --> Delete(Value, 1, 1);
  //kt //codex original --> end;
  //kt //codex original --> Result := KeyName <> '';
//kt //codex original --> end;
//kt //codex original --> function TfrmTableData.CollectChanges(Original, Edited, Changes: TStrings): string;
function TfrmTableData.CollectChanges(Original, OriginalIENS, Edited, Parsed, Changes: TStrings; //kt //codex 12/23/26
  out Corrections: TArray<Integer>): string; //kt //codex 12/23/26
//kt //codex added entire function 12/20/26
var
  //kt //codex original --> //kt //codex original --> Seen: TStringList;
  //kt //codex original --> Parsed, ChangedKeys: TStringList; //kt //codex 12/23/26
  AddedKeys: TStringList; //kt //codex 12/23/26
  Line, KeyName, Value: string;
  //kt //codex original --> //kt //codex original --> //kt //codex original --> Delimiter, OriginalIndex, Index: Integer;
  OriginalRows: TArray<Integer>; //kt //codex 12/23/26
  Retained: TArray<Boolean>; //kt //codex 12/23/26
  OriginalIndex, Index: Integer;
begin
  Changes.Clear;
  //kt //codex original --> //kt //codex original --> Seen := TStringList.Create;
  //kt //codex original --> Parsed := TStringList.Create; //kt //codex 12/23/26
  //kt //codex original --> ChangedKeys := TStringList.Create; //kt //codex 12/23/26
  Parsed.Clear; //kt //codex 12/23/26
  for Index := 0 to Edited.Count - 1 do begin //kt //codex 12/23/26
    Line := Edited[Index]; //kt //codex 12/23/26
    if (Trim(Line) = '') or (Copy(TrimLeft(Line), 1, 1) = '#') then begin //kt //codex 12/23/26
      Continue; //kt //codex 12/23/26
    end; //kt //codex 12/23/26
    if not TryReadTableDataRow(Line, KeyName, Value) then begin //kt //codex 12/23/26
      Continue; //kt //codex 12/23/26
    end; //kt //codex 12/23/26
    if IndexOfTableDataRow(Parsed, KeyName, Value) >= 0 then begin //kt //codex 12/23/26
      Continue; //kt //codex 12/23/26
    end; //kt //codex 12/23/26
    if IndexOfTableDataRow(Original, KeyName, Value) < 0 then begin //kt //codex 12/23/26
      OriginalIndex := Original.IndexOfName(KeyName); //kt //codex 12/23/26
      if OriginalIndex >= 0 then begin //kt //codex 12/23/26
        KeyName := Original.Names[OriginalIndex]; //kt //codex 12/23/26
      end; //kt //codex 12/23/26
      if (KeyName <> '!') and ((Length(KeyName) < 2) or (Length(KeyName) > 80) or //kt //codex 12/23/26
        (Copy(KeyName, 1, 1) = '@') or (Pos('^', KeyName) <> 0) or (Pos(#9, KeyName) <> 0)) then begin //kt //codex 12/23/26
        Exit(Format('Line %d needs a key of 2 to 80 characters. Keys cannot begin with @ or contain ^ or Tab.', [Index + 1])); //kt //codex 12/23/26
      end; //kt //codex 12/23/26
      if (Trim(Value) = '') or (Length(Value) > 160) or (Value = '@') or //kt //codex 12/23/26
        (Pos('^', Value) <> 0) or (Pos(#9, Value) <> 0) then begin //kt //codex 12/23/26
        Exit(Format('Line %d needs a value of 1 to 160 characters. Values cannot be @ or contain ^ or Tab.', [Index + 1])); //kt //codex 12/23/26
      end; //kt //codex 12/23/26
    end; //kt //codex 12/23/26
    Parsed.Add(KeyName + #9 + Value); //kt //codex 12/23/26
  end; //kt //codex 12/23/26
  if not MatchTableDataRows(Original, Parsed, OriginalRows) then begin //kt //codex 12/23/26
    Exit('Save the corrections first, then add or rearrange rows in a separate edit.'); //kt //codex 12/23/26
  end; //kt //codex 12/23/26
  Corrections := nil; //kt //codex 12/23/26
  SetLength(Corrections, Parsed.Count); //kt //codex 12/23/26
  SetLength(Retained, Original.Count); //kt //codex 12/23/26
  AddedKeys := TStringList.Create; //kt //codex 12/23/26
  try
    //kt //codex original --> //kt //codex original --> Seen.CaseSensitive := False;
    //kt //codex original --> Parsed.NameValueSeparator := #9; //kt //codex 12/23/26
    //kt //codex original --> for Index := 0 to Edited.Count - 1 do begin
      //kt //codex original --> Line := Edited[Index];
      //kt //codex original --> //kt //codex original --> //kt //codex original --> if Trim(Line) = '' then begin
      //kt //codex original --> if (Trim(Line) = '') or (Copy(TrimLeft(Line), 1, 1) = '#') then begin
        //kt //codex original --> Continue;
    for Index := 0 to Parsed.Count - 1 do begin //kt //codex 12/23/26
      OriginalIndex := OriginalRows[Index]; //kt //codex 12/23/26
      Corrections[Index] := -1; //kt //codex 12/23/26
      if OriginalIndex >= 0 then begin //kt //codex 12/23/26
        Retained[OriginalIndex] := True; //kt //codex 12/23/26
        if Parsed.ValueFromIndex[Index] = Original.ValueFromIndex[OriginalIndex] then begin //kt //codex 12/23/26
          Continue; //kt //codex 12/23/26
        end; //kt //codex 12/23/26
        if Original.ValueFromIndex[OriginalIndex] <> '' then begin //kt //codex 12/23/26
          if OriginalIENS[OriginalIndex] = '' then begin //kt //codex 12/23/26
            Exit('The original row has no IENS. Refresh the Data tab and try again.'); //kt //codex 12/23/26
          end; //kt //codex 12/23/26
          Corrections[Index] := OriginalIndex; //kt //codex 12/23/26
          Continue; //kt //codex 12/23/26
        end; //kt //codex 12/23/26
      end;
      //kt //codex original --> //kt //codex original --> //kt //codex original --> Delimiter := Pos(#9, Line);
      //kt //codex original --> //kt //codex original --> //kt //codex original --> if Delimiter <= 1 then begin
      //kt //codex original --> //kt //codex original --> //kt //codex original -->   Exit(Format('Line %d needs a key followed by Tab and the value.', [Index + 1]));
      //kt //codex original --> //kt //codex original --> //kt //codex original --> end;
      //kt //codex original --> //kt //codex original --> //kt //codex original --> KeyName := Copy(Line, 1, Delimiter - 1);
      //kt //codex original --> //kt //codex original --> //kt //codex original --> Value := Copy(Line, Delimiter + 1, MaxInt);
      //kt //codex original --> //kt //codex original --> if not TryReadTableEditRow(Line, KeyName, Value) then begin
        //kt //codex original --> //kt //codex original --> Exit(Format('Line %d needs a name followed by a colon and the value.', [Index + 1]));
      //kt //codex original --> if not TryReadTableDataRow(Line, KeyName, Value) then begin //kt //codex 12/23/26
        //kt //codex original --> Continue; //kt //codex 12/23/26
      //kt //codex original --> end;
      //kt //codex original --> //kt //codex original --> if Seen.IndexOf(KeyName) >= 0 then begin
        //kt //codex original --> //kt //codex original --> Exit('Enter "' + KeyName + '" only once.');
      //kt //codex original --> if IndexOfTableDataRow(Parsed, KeyName, Value) >= 0 then begin //kt //codex 12/23/26
        //kt //codex original --> Continue; //kt //codex 12/23/26
      //kt //codex original --> end;
      //kt //codex original --> //kt //codex original --> Seen.Add(KeyName);
      //kt //codex original --> //kt //codex original --> OriginalIndex := Original.IndexOfName(KeyName);
      //kt //codex original --> //kt //codex original --> if OriginalIndex >= 0 then begin
        //kt //codex original --> //kt //codex original --> if Original.ValueFromIndex[OriginalIndex] = Value then begin
          //kt //codex original --> //kt //codex original --> Continue;
      //kt //codex original --> if IndexOfTableDataRow(Original, KeyName, Value) < 0 then begin //kt //codex 12/23/26
        //kt //codex original --> OriginalIndex := Original.IndexOfName(KeyName); //kt //codex 12/23/26
        //kt //codex original --> if OriginalIndex >= 0 then begin //kt //codex 12/23/26
          //kt //codex original --> KeyName := Original.Names[OriginalIndex]; //kt //codex 12/23/26
        //kt //codex original --> end;
        //kt //codex original --> //kt //codex original --> KeyName := Original.Names[OriginalIndex];
        //kt //codex original --> //kt //codex original --> if (KeyName <> '!') and ((Length(KeyName) < 3) or (Length(KeyName) > 80) or //kt //codex 12/23/26
        //kt //codex original --> if (KeyName <> '!') and ((Length(KeyName) < 2) or (Length(KeyName) > 80) or //kt //codex 12/23/26
          //kt //codex original --> (Copy(KeyName, 1, 1) = '@') or (Pos('^', KeyName) <> 0) or (Pos(#9, KeyName) <> 0)) then begin //kt //codex 12/23/26
          //kt //codex original --> //kt //codex original --> Exit(Format('Line %d needs a key of 3 to 80 characters. Keys cannot begin with @ or contain ^ or Tab.', [Index + 1])); //kt //codex 12/23/26
          //kt //codex original --> Exit(Format('Line %d needs a key of 2 to 80 characters. Keys cannot begin with @ or contain ^ or Tab.', [Index + 1])); //kt //codex 12/23/26
        //kt //codex original --> end; //kt //codex 12/23/26
        //kt //codex original --> if (Trim(Value) = '') or (Length(Value) > 160) or (Value = '@') or //kt //codex 12/23/26
          //kt //codex original --> (Pos('^', Value) <> 0) or (Pos(#9, Value) <> 0) then begin //kt //codex 12/23/26
          //kt //codex original --> Exit(Format('Line %d needs a value of 1 to 160 characters. Values cannot be @ or contain ^ or Tab.', [Index + 1])); //kt //codex 12/23/26
        //kt //codex original --> end; //kt //codex 12/23/26
        //kt //codex original --> ChangedKeys.Add(KeyName); //kt //codex 12/23/26
      //kt //codex original --> end;
      //kt //codex original --> //kt //codex original --> if (Length(KeyName) < 3) or (Length(KeyName) > 80) or
        //kt //codex original --> //kt //codex original --> (KeyName[1] = '@') or (Pos('^', KeyName) <> 0) then begin
        //kt //codex original --> //kt //codex original --> Exit(Format('Line %d needs a key of 3 to 80 characters. Keys cannot begin with @ or contain ^.', [Index + 1]));
      //kt //codex original --> //kt //codex original --> end;
      //kt //codex original --> //kt //codex original --> if (Trim(Value) = '') or (Length(Value) > 160) or (Value = '@') or
        //kt //codex original --> //kt //codex original --> (Pos('^', Value) <> 0) or (Pos(#9, Value) <> 0) then begin
        //kt //codex original --> //kt //codex original --> Exit(Format('Line %d needs a value of 1 to 160 characters. Values cannot be @ or contain ^ or Tab.', [Index + 1]));
      //kt //codex original --> //kt //codex original --> end;
      //kt //codex original --> //kt //codex original --> Changes.Add(KeyName + #9 + Value);
      //kt //codex original --> Parsed.Add(KeyName + #9 + Value); //kt //codex 12/23/26
      AddedKeys.Add(Parsed.Names[Index]); //kt //codex 12/23/26
    end;
    for Index := 0 to Original.Count - 1 do begin
      //kt //codex original --> KeyName := Original.Names[Index];
      //kt //codex original --> //kt //codex original --> if Seen.IndexOf(KeyName) < 0 then begin
        //kt //codex original --> //kt //codex original --> Exit('Restore the row for "' + KeyName + '" before saving. This editor saves additions and value changes.');
      //kt //codex original --> Value := Original.ValueFromIndex[Index]; //kt //codex 12/23/26
      //kt //codex original --> if (KeyName = '!') and (IndexOfTableDataRow(Parsed, KeyName, Value) < 0) then begin //kt //codex 12/23/26
        //kt //codex original --> Exit('Restore the keyless line "' + Value + '" before saving. This editor saves additions.'); //kt //codex 12/23/26
      //kt //codex original --> end; //kt //codex 12/23/26
      //kt //codex original --> if (KeyName <> '!') and (TableDataKeyCount(Parsed, KeyName) < TableDataKeyCount(Original, KeyName)) then begin //kt //codex 12/23/26
        //kt //codex original --> Exit('Restore the rows for "' + KeyName + '" before saving. This editor saves additions and value changes.'); //kt //codex 12/23/26
      //kt //codex original --> end; //kt //codex 12/23/26
    //kt //codex original --> end; //kt //codex 12/23/26
    //kt //codex original --> for Index := 0 to Parsed.Count - 1 do begin //kt //codex 12/23/26
      //kt //codex original --> if (Parsed.ValueFromIndex[Index] <> '') and (ChangedKeys.IndexOf(Parsed.Names[Index]) >= 0) then begin //kt //codex 12/23/26
        //kt //codex original --> Changes.Add(Parsed[Index]); //kt //codex 12/23/26
      if not Retained[Index] then begin //kt //codex 12/23/26
        Exit('Restore removed rows before saving. This editor saves additions and corrections.'); //kt //codex 12/23/26
      end; //kt //codex 12/23/26
    end; //kt //codex 12/23/26
    for Index := 0 to Parsed.Count - 1 do begin //kt //codex 12/23/26
      if (Parsed.ValueFromIndex[Index] <> '') and (AddedKeys.IndexOf(Parsed.Names[Index]) >= 0) then begin //kt //codex 12/23/26
        Changes.Add(Parsed[Index]); //kt //codex 12/23/26
      end;
    end;
  finally
    //kt //codex original --> //kt //codex original --> Seen.Free;
    //kt //codex original --> ChangedKeys.Free; //kt //codex 12/23/26
    //kt //codex original --> Parsed.Free; //kt //codex 12/23/26
    AddedKeys.Free; //kt //codex 12/23/26
  end;
  Result := '';
end;

procedure TfrmTableData.EditSection(const SectionIEN: string);
//kt //codex added entire procedure 12/20/26
var
  Editor: TfrmTopicTableEdit;
  //kt //codex original --> Original, Edited, Changes, Saved: TStringList;
  //kt //codex original --> DFN, SectionName, Title, ErrorText, Status, KeyName, Line: string;
  //kt //codex original --> Generation, Index, RowIndex: Integer;
  //kt //codex original --> Original, Edited, Changes: TStringList; //kt //codex 12/23/26
  //kt //codex original --> Original, OriginalIENS, Edited, Parsed, Changes, SavedChanges: TStringList;
  Original, OriginalIENS, Edited, Parsed, Changes, SavedChanges, KeylessEdits: TStringList; //kt //codex 12/23/26
  Corrections: TArray<Integer>; //kt //codex 12/23/26
  DFN, SectionName, Title, ErrorText, Status, KeyName, Value, NewIENS: string; //kt //codex 12/24/26
  //kt //codex original --> Generation, Index: Integer; //kt //codex 12/23/26
  Generation, Index, OriginalIndex: Integer; //kt //codex 12/23/26
  Saved: Boolean; //kt //codex 12/23/26
  NoteIEN: Int64;
begin
  DFN := FDisplayedDFN;
  Generation := FLoadGeneration;
  NoteIEN := 0;
  if Assigned(frmNotes) then begin
    NoteIEN := frmNotes.ActiveTableEditIEN;
  end;
  Original := TStringList.Create;
  OriginalIENS := TStringList.Create; //kt //codex 12/23/26
  Edited := TStringList.Create;
  Parsed := TStringList.Create; //kt //codex 12/23/26
  Changes := TStringList.Create;
  SavedChanges := TStringList.Create; //kt //codex 12/23/26
  KeylessEdits := TStringList.Create; //kt //codex 12/23/26
  //kt //codex original --> Saved := TStringList.Create;
  Saved := False; //kt //codex 12/23/26
  try
    Original.NameValueSeparator := #9;
    Parsed.NameValueSeparator := #9; //kt //codex 12/23/26
    Changes.NameValueSeparator := #9;
    SavedChanges.NameValueSeparator := #9; //kt //codex 12/23/26
    KeylessEdits.NameValueSeparator := #9; //kt //codex 12/23/26
    //kt //codex original --> Saved.NameValueSeparator := #9;
    //kt //codex original --> ErrorText := LoadSectionRows(SectionIEN, SectionName, Original);
    ErrorText := LoadSectionRows(SectionIEN, SectionName, Original, OriginalIENS); //kt //codex 12/23/26
    if ErrorText <> '' then begin
      MessageDlg(ErrorText, mtError, [mbOK], 0);
      Exit;
    end;
    Title := TableSectionCaption(SectionName);
    //kt //codex original --> Editor := TfrmTopicTableEdit.Create(Self, Title, Original, True);
    //kt //codex original --> Edited.Add('#NOTE: Use '':'' to separate name and value.');
    Edited.Add('#NOTE: Enter Name: Value, or enter a plain line for a value without a name.'); //kt //codex 12/23/26
    Edited.Add('#Start a plain line with ": " if the value contains a colon or starts with #.'); //kt //codex 12/23/26
    Edited.Add('');
    for Index := 0 to Original.Count - 1 do begin
      KeyName := Original.Names[Index];
      Value := Original.ValueFromIndex[Index]; //kt //codex 12/23/26
      if KeyName = '!' then begin //kt //codex 12/23/26
        if (Pos(':', Value) <> 0) or (Copy(TrimLeft(Value), 1, 1) = '#') then begin //kt //codex 12/23/26
          Value := ': ' + Value; //kt //codex 12/23/26
        end; //kt //codex 12/23/26
        Edited.Add(Value); //kt //codex 12/23/26
        Continue; //kt //codex 12/23/26
      end; //kt //codex 12/23/26
      if (Pos(':', KeyName) <> 0) or (Trim(KeyName) <> KeyName) or
        (Copy(KeyName, 1, 1) = '#') or (Copy(KeyName, 1, 1) = '"') then begin
        KeyName := AnsiQuotedStr(KeyName, '"');
      end;
      //kt //codex original --> Edited.Add(KeyName + ': ' + Original.ValueFromIndex[Index]);
      Edited.Add(KeyName + ': ' + Value); //kt //codex 12/23/26
    end;
    Editor := TfrmTopicTableEdit.Create(Self, Title, Edited, True, True); //kt //codex 12/24/26
    try
      while Editor.ShowModal = mrOK do begin
        if (Generation <> FLoadGeneration) or (DFN <> Patient.DFN) then begin
          MessageDlg('The patient context changed. The remaining edits were not saved.', mtError, [mbOK], 0);
          Break;
        end;
        Editor.CopyEditedLines(Edited);
        //kt //codex original --> ErrorText := CollectChanges(Original, Edited, Changes);
        ErrorText := CollectChanges(Original, OriginalIENS, Edited, Parsed, Changes, Corrections); //kt //codex 12/23/26
        if ErrorText = '' then begin //kt //codex 12/23/26
          for Index := 0 to High(Corrections) do begin //kt //codex 12/23/26
            OriginalIndex := Corrections[Index]; //kt //codex 12/23/26
            if OriginalIndex < 0 then begin //kt //codex 12/23/26
              Continue; //kt //codex 12/23/26
            end; //kt //codex 12/23/26
            if (Generation <> FLoadGeneration) or (DFN <> Patient.DFN) then begin //kt //codex 12/23/26
              ErrorText := 'The patient context changed.'; //kt //codex 12/23/26
              Break; //kt //codex 12/23/26
            end; //kt //codex 12/23/26
            Value := Parsed.ValueFromIndex[Index]; //kt //codex 12/23/26
            Status := EditTableDataValue(DFN, OriginalIENS[OriginalIndex], Value, NewIENS); //kt //codex 12/24/26
            if Status <> '1^OK' then begin //kt //codex 12/23/26
              ErrorText := 'Could not correct the row. ' + Copy(Status, Pos('^', Status) + 1, MaxInt); //kt //codex 12/23/26
              Break; //kt //codex 12/23/26
            end; //kt //codex 12/23/26
            OriginalIENS[OriginalIndex] := NewIENS; //kt //codex 12/24/26
            KeyName := Original.Names[OriginalIndex]; //kt //codex 12/23/26
            if KeyName = '!' then begin //kt //codex 12/23/26
              KeylessEdits.Add(Original.ValueFromIndex[OriginalIndex] + #9 + Value); //kt //codex 12/23/26
            end; //kt //codex 12/23/26
            Original[OriginalIndex] := KeyName + #9 + Value; //kt //codex 12/23/26
            Saved := True; //kt //codex 12/23/26
            if (KeyName <> '!') and (TableDataKeyCount(Parsed, KeyName) = 1) then begin //kt //codex 12/23/26
              SavedChanges.Add(Original[OriginalIndex]); //kt //codex 12/23/26
            end; //kt //codex 12/23/26
          end; //kt //codex 12/23/26
        end; //kt //codex 12/23/26
        //kt //codex original --> if ErrorText = '' then begin
          //kt //codex original --> for Index := 0 to Changes.Count - 1 do begin
            //kt //codex original --> if (Generation <> FLoadGeneration) or (DFN <> Patient.DFN) then begin
              //kt //codex original --> ErrorText := 'The patient context changed. The remaining edits were not saved.';
              //kt //codex original --> Break;
            //kt //codex original --> end;
            //kt //codex original --> KeyName := Changes.Names[Index];
            //kt //codex original --> Line := Changes[Index];
            //kt //codex original --> Status := SaveTableDataValue(DFN, SectionName, KeyName, Changes.ValueFromIndex[Index], SectionIEN);
            //kt //codex original --> if Status <> '1^OK' then begin
              //kt //codex original --> ErrorText := 'Could not save "' + KeyName + '". ' + Copy(Status, Pos('^', Status) + 1, MaxInt);
              //kt //codex original --> Break;
            //kt //codex original --> end;
            //kt //codex original --> RowIndex := Original.IndexOfName(KeyName);
            //kt //codex original --> if RowIndex < 0 then begin
              //kt //codex original --> Original.Add(Line);
            //kt //codex original --> end else begin
              //kt //codex original --> Original[RowIndex] := Line;
            //kt //codex original --> end;
            //kt //codex original --> RowIndex := Saved.IndexOfName(KeyName);
            //kt //codex original --> if RowIndex < 0 then begin
              //kt //codex original --> Saved.Add(Line);
            //kt //codex original --> end else begin
              //kt //codex original --> Saved[RowIndex] := Line;
            //kt //codex original --> end;
        if (ErrorText = '') and (Changes.Count > 0) then begin //kt //codex 12/23/26
          if (Generation <> FLoadGeneration) or (DFN <> Patient.DFN) then begin //kt //codex 12/23/26
            Break; //kt //codex 12/23/26
          end; //kt //codex 12/23/26
          Status := SetNoteTableValues(DFN, Changes, nil, nil, SectionIEN); //kt //codex 12/23/26
          if Status = '1^OK' then begin //kt //codex 12/23/26
            Saved := True; //kt //codex 12/23/26
            SavedChanges.AddStrings(Changes); //kt //codex 12/23/26
          end else begin //kt //codex 12/23/26
            ErrorText := 'Could not save the section. ' + Copy(Status, Pos('^', Status) + 1, MaxInt); //kt //codex 12/23/26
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
    //kt //codex original --> if Saved.Count > 0 then begin
      //kt //codex original --> Push(DFN, SectionIEN, NoteIEN, Saved);
    if Saved then begin //kt //codex 12/23/26
      //kt //codex original --> Push(DFN, SectionIEN, NoteIEN, Changes); //kt //codex 12/23/26
      //kt //codex original --> Push(DFN, SectionIEN, NoteIEN, SavedChanges);
      Push(DFN, SectionIEN, SectionName, NoteIEN, SavedChanges, KeylessEdits); //kt //codex 12/23/26
      if (Generation = FLoadGeneration) and (DFN = Patient.DFN) and Visible then begin
        RefreshTableData;
      end;
    end;
  finally
    //kt //codex original --> Saved.Free;
    KeylessEdits.Free; //kt //codex 12/23/26
    SavedChanges.Free; //kt //codex 12/23/26
    Changes.Free;
    Parsed.Free; //kt //codex 12/23/26
    Edited.Free;
    OriginalIENS.Free; //kt //codex 12/23/26
    Original.Free;
  end;
end;

//kt //codex original --> procedure TfrmTableData.Push(const DFN, SectionIEN: string; NoteIEN: Int64; Changes: TStrings);
procedure TfrmTableData.Push(const DFN, SectionIEN, SectionName: string; NoteIEN: Int64; //kt //codex 12/23/26
  Changes, KeylessEdits: TStrings); //kt //codex 12/23/26
var
  SavedKeys, Links: TStringList;
  //kt //codex original --> Status, ErrorText: string;
  Entries: TArray<TTableDiscreteEntry>; //kt //codex 12/23/26
  Entry: TTableDiscreteEntry; //kt //codex 12/23/26
  Status, ErrorText, ApplyError: string; //kt //codex 12/23/26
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
      //kt //codex original --> SavedKeys.Add(Changes.Names[Index]);
      if (Changes.Names[Index] <> '!') and (TableDataKeyCount(Changes, Changes.Names[Index]) = 1) then begin //kt //codex 12/23/26
        SavedKeys.Add(Changes.Names[Index]); //kt //codex 12/23/26
      end; //kt //codex 12/23/26
    end; //kt //codex 12/23/26
    //kt //codex original --> if SavedKeys.Count = 0 then begin //kt //codex 12/23/26
      //kt //codex original --> Exit; //kt //codex 12/23/26
    //kt //codex original --> end;
    //kt //codex original --> Status := ListTableLinkUpdates(Links, DFN, SectionIEN, SavedKeys);
    //kt //codex original --> if Status <> '1^OK' then begin
      //kt //codex original --> ErrorText := Copy(Status, Pos('^', Status) + 1, MaxInt);
    //kt //codex original --> end else begin
      //kt //codex original --> frmNotes.ApplyTableDataLinks(DFN, NoteIEN, Links, ErrorText);
    //kt //codex original --> end;
    ErrorText := ''; //kt //codex 12/23/26
    if SavedKeys.Count > 0 then begin //kt //codex 12/23/26
      Status := ListTableLinkUpdates(Links, DFN, SectionIEN, SavedKeys); //kt //codex 12/23/26
      if Status <> '1^OK' then begin //kt //codex 12/23/26
        ErrorText := Copy(Status, Pos('^', Status) + 1, MaxInt) + sLineBreak; //kt //codex 12/23/26
      end; //kt //codex 12/23/26
    end; //kt //codex 12/23/26
    if KeylessEdits.Count > 0 then begin //kt //codex 12/23/26
      Status := ListTableDiscreteEntries(DFN, Entries, True); //kt //codex 12/23/26
      if Status = '1^OK' then begin //kt //codex 12/23/26
        for Entry in Entries do begin //kt //codex 12/23/26
          if Entry.WholeTable and SameText(Entry.KeySpec, '*@' + SectionName) then begin //kt //codex 12/23/26
            for Index := 0 to KeylessEdits.Count - 1 do begin //kt //codex 12/23/26
              // The sixth field identifies the old text of a keyless row. //kt //codex 12/23/26
              Links.Add(Entry.TableIEN + '^' + Entry.TableHeading + '^!^!@' + SectionName + '^' + //kt //codex 12/23/26
                KeylessEdits.ValueFromIndex[Index] + '^' + KeylessEdits.Names[Index]); //kt //codex 12/23/26
            end; //kt //codex 12/23/26
          end; //kt //codex 12/23/26
        end; //kt //codex 12/23/26
      end else begin //kt //codex 12/23/26
        ErrorText := ErrorText + Copy(Status, Pos('^', Status) + 1, MaxInt) + sLineBreak; //kt //codex 12/23/26
      end; //kt //codex 12/23/26
    end; //kt //codex 12/23/26
    if Links.Count > 0 then begin //kt //codex 12/23/26
      frmNotes.ApplyTableDataLinks(DFN, NoteIEN, Links, ApplyError); //kt //codex 12/23/26
      ErrorText := ErrorText + ApplyError; //kt //codex 12/23/26
    end; //kt //codex 12/23/26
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

procedure AddMedicationRowSelectionScript(HTML: TStrings);
//kt //codex added entire procedure 12/21/26
begin
  HTML.Add('<script type="text/javascript">');
  HTML.Add('function selectMedicationRow(selected) {');
  HTML.Add('  var rows = document.querySelectorAll("tr.med-row");');
  HTML.Add('  var list = selected.getAttribute("data-med-list");');
  HTML.Add('  var key = selected.getAttribute("data-med-key"), occurrence = 0, match = null, row, i;');
  HTML.Add('  for (i = 0; i < rows.length; i++) {');
  HTML.Add('    row = rows[i];');
  HTML.Add('    if (row === selected) { break; }');
  HTML.Add('    if (row.getAttribute("data-med-list") === list && row.getAttribute("data-med-key") === key) { occurrence++; }');
  HTML.Add('  }');
  HTML.Add('  for (i = 0; i < rows.length; i++) {');
  HTML.Add('    row = rows[i];');
  HTML.Add('    row.className = "med-row";');
  HTML.Add('    if (row.getAttribute("data-med-list") !== list && row.getAttribute("data-med-key") === key && !match) {');
  HTML.Add('      if (occurrence === 0) { match = row; } else { occurrence--; }');
  HTML.Add('    }');
  HTML.Add('  }');
  HTML.Add('  selected.className = "med-row med-selected";');
  HTML.Add('  if (match) {');
  HTML.Add('    match.className = "med-row med-match";');
  HTML.Add('    var bounds = match.getBoundingClientRect();');
  HTML.Add('    if (bounds.top < 0 || bounds.bottom > document.documentElement.clientHeight) {');
  HTML.Add('      match.scrollIntoView(bounds.top < 0);');
  HTML.Add('    }');
  HTML.Add('  }');
  HTML.Add('}');
  HTML.Add('function selectMedicationRowFromKey(event, row) {');
  HTML.Add('  if (event.keyCode !== 13 && event.keyCode !== 32) { return true; }');
  HTML.Add('  selectMedicationRow(row);');
  HTML.Add('  return false;');
  HTML.Add('}');
  HTML.Add('</script>');
end;

procedure AddColumnResizeScript(HTML: TStrings);
//kt //codex added entire procedure 12/23/26
begin
  HTML.Add('<script type="text/javascript">');
  HTML.Add('var keyColumnPercent = 25;');
  HTML.Add('function setKeyColumnPercent(percent) {');
  HTML.Add('  keyColumnPercent = Math.max(10, Math.min(70, Math.round(percent)));');
  HTML.Add('  var cols = document.getElementsByTagName("col"), grips = document.getElementsByTagName("span"), i;');
  HTML.Add('  for (i = 0; i < cols.length; i++) {');
  HTML.Add('    if (cols[i].className === "key-width") { cols[i].style.width = keyColumnPercent + "%"; }');
  HTML.Add('  }');
  HTML.Add('  for (i = 0; i < grips.length; i++) {');
  HTML.Add('    if (grips[i].className === "column-grip") { grips[i].setAttribute("aria-valuenow", keyColumnPercent); }');
  HTML.Add('  }');
  HTML.Add('}');
  HTML.Add('function resizeColumnsWithKey(event) {');
  HTML.Add('  event = event || window.event;');
  HTML.Add('  if (event.keyCode !== 37 && event.keyCode !== 39) { return true; }');
  HTML.Add('  setKeyColumnPercent(keyColumnPercent + (event.keyCode === 37 ? -5 : 5));');
  HTML.Add('  return false;');
  HTML.Add('}');
  HTML.Add('function startColumnResize(event, grip) {');
  HTML.Add('  event = event || window.event;');
  HTML.Add('  if (event.which ? event.which !== 1 : event.button > 1) { return true; }');
  HTML.Add('  var table = grip.parentNode;');
  HTML.Add('  while (table && table.tagName !== "TABLE") { table = table.parentNode; }');
  HTML.Add('  if (!table || !table.offsetWidth) { return true; }');
  HTML.Add('  var startX = event.clientX, startPercent = keyColumnPercent, width = table.offsetWidth;');
  HTML.Add('  function endResize() {');
  HTML.Add('    document.onmousemove = null;');
  HTML.Add('    document.onmouseup = null;');
  HTML.Add('    window.onblur = null;');
  HTML.Add('    grip.onlosecapture = null;');
  HTML.Add('    if (grip.releaseCapture) { grip.releaseCapture(); }');
  HTML.Add('  }');
  HTML.Add('  document.onmousemove = function(move) {');
  HTML.Add('    move = move || window.event;');
  HTML.Add('    setKeyColumnPercent(startPercent + 100 * (move.clientX - startX) / width);');
  HTML.Add('    return false;');
  HTML.Add('  };');
  HTML.Add('  document.onmouseup = endResize;');
  HTML.Add('  window.onblur = endResize;');
  HTML.Add('  if (grip.setCapture) {');
  HTML.Add('    grip.onlosecapture = endResize;');
  HTML.Add('    grip.setCapture();');
  HTML.Add('  }');
  HTML.Add('  return false;');
  HTML.Add('}');
  HTML.Add('</script>');
end;

function TfrmTableData.BuildTableHTML(const Rows: TArray<string>; const MessageText: string): string;
//kt //codex added entire function 12/20/26
const
  EmptySection = '<tr><td colspan="2" class="empty">No values recorded.</td></tr>';
  EndSection = '<tr class="spacer"><td colspan="2">&nbsp;</td></tr></tbody></table></div>';
  ColumnGrip = '<span class="column-grip" role="separator" aria-orientation="vertical" tabindex="0"' + //kt //codex 12/23/26
    ' aria-label="Resize key and value columns" aria-valuemin="10" aria-valuemax="70" aria-valuenow="25"' + //kt //codex 12/23/26
    ' title="Drag to resize columns" onmousedown="return startColumnResize(event, this)"' + //kt //codex 12/23/26
    ' onkeydown="return resizeColumnsWithKey(event)">&#x22EE;</span>'; //kt //codex 12/23/26
var
  HTML, SectionRows, MedicationKeys: TStringList; //kt //codex 12/21/26
  //kt //codex original --> Line, RowType, SectionName, SectionIEN, KeyName, Value: string;
  Line, RowType, SectionName, SectionIEN, KeyName, Value, KeyCell: string; //kt //codex 12/23/26
  MedicationKey: Integer; //kt //codex 12/21/26
  SectionOpen, HasValues, DisplayedSection: Boolean;
  ResizableColumns, HasKeyRow: Boolean; //kt //codex 12/23/26

  procedure DisplaySection;
  begin
    if not SectionOpen or ((PageID <> CT_NOTEMEDS) and not HasValues and
      not cbShowEmptySections.Checked) then begin //kt //codex 12/21/26
      Exit;
    end;
    //kt //codex original --> HTML.Add('<div class="section"><table class="data">' +
    //kt //codex original --> '<colgroup><col style="width: 40%"><col></colgroup><thead><tr>' +
    //kt //codex original --> '<th colspan="2" scope="colgroup" style="background-color:' + TableSectionColor(SectionIEN) +
    //kt //codex original --> '">'); //kt //codex 12/21/26
    HTML.Add('<div class="section"><table class="data">'); //kt //codex 12/23/26
    if ResizableColumns then begin //kt //codex 12/23/26
      HTML.Add('<colgroup><col class="key-width" style="width: 25%"><col></colgroup>'); //kt //codex 12/23/26
    end else begin //kt //codex 12/23/26
      HTML.Add('<colgroup><col style="width: 40%"><col></colgroup>'); //kt //codex 12/23/26
    end; //kt //codex 12/23/26
    HTML.Add('<thead><tr><th colspan="2" scope="colgroup" style="background-color:' + //kt //codex 12/23/26
      TableSectionColor(SectionIEN) + '">'); //kt //codex 12/23/26
    if PageID = CT_NOTEMEDS then begin //kt //codex 12/21/26
      HTML.Add(TNetEncoding.HTML.Encode(SectionName)); //kt //codex 12/21/26
    end else begin //kt //codex 12/21/26
      HTML.Add(TNetEncoding.HTML.Encode(TableSectionCaption(SectionName))); //kt //codex 12/21/26
    end; //kt //codex 12/21/26
    if SectionIEN <> '' then begin
      HTML.Add('<a class="edit" href="about:TableDataEdit^' +
        TNetEncoding.HTML.Encode(SectionIEN) + '">Edit</a>');
    end;
    HTML.Add('</th></tr></thead><tbody>');
    if SectionRows.Count = 0 then begin
      if PageID = CT_NOTEMEDS then begin //kt //codex 12/21/26
        HTML.Add('<tr><td colspan="2" class="empty">No rows available.</td></tr>'); //kt //codex 12/21/26
      end else begin //kt //codex 12/21/26
        HTML.Add(EmptySection); //kt //codex 12/21/26
      end; //kt //codex 12/21/26
    end else begin
      HTML.AddStrings(SectionRows);
    end;
    HTML.Add(EndSection);
    DisplayedSection := True;
  end;

begin
  HTML := TStringList.Create;
  SectionRows := TStringList.Create;
  MedicationKeys := TStringList.Create; //kt //codex 12/21/26
  try
    ResizableColumns := FListMode and (PageID <> CT_NOTEMEDS); //kt //codex 12/23/26
    HasKeyRow := False; //kt //codex 12/23/26
    MedicationKeys.CaseSensitive := True; //kt //codex 12/21/26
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
    if ResizableColumns then begin //kt //codex 12/23/26
      HTML.Add('.data .key-cell { border-right: 1px solid #d8e3ed; }'); //kt //codex 12/23/26
      HTML.Add('.column-grip { float: right; width: 12px; height: 16px; margin-right: -6px;' + //kt //codex 12/23/26
        ' cursor: col-resize; text-align: center; color: #496680; }'); //kt //codex 12/23/26
      HTML.Add('.column-grip:hover, .column-grip:focus { background: #d7eaff; }'); //kt //codex 12/23/26
    end; //kt //codex 12/23/26
    HTML.Add('.data .spacer td { height: 14px; padding: 0; }');
    HTML.Add('.empty, .data .empty { color: #666; font: italic 12px Segoe UI, Tahoma, Arial, sans-serif; }');
    if PageID = CT_NOTEMEDS then begin //kt //codex 12/21/26
      HTML.Add('.data td { line-height: 14px; padding-top: 0; padding-bottom: 0; }'); //kt //codex 12/21/26
      HTML.Add('.data .spacer td { height: 4px; line-height: 4px; }'); //kt //codex 12/21/26
      if not FListMode then begin //kt //codex 12/21/26 -- begin mod --
        HTML.Add('.section { width: 680px; overflow-x: auto; overflow-y: hidden; }');
        HTML.Add('.data { table-layout: auto; }');
        HTML.Add('.data td { white-space: pre; word-wrap: normal; }');
      end; //kt //codex 12/21/26 -- end mod --
    end; //kt //codex 12/21/26
    if PageID = CT_NOTEMEDS then begin //kt //codex 12/22/26
      HTML.Add('.med-row { cursor: pointer; }'); //kt //codex 12/21/26
      HTML.Add('.med-selected td { background-color: #ffe18a; }'); //kt //codex 12/21/26
      HTML.Add('.med-match td { background-color: #d7eaff; }'); //kt //codex 12/21/26
      HTML.Add('</style>'); //kt //codex 12/21/26
      AddMedicationRowSelectionScript(HTML); //kt //codex 12/21/26
      HTML.Add('</head><body>'); //kt //codex 12/21/26
    end else begin //kt //codex 12/21/26
      //kt //codex original --> HTML.Add('</style></head><body>');
      HTML.Add('</style>'); //kt //codex 12/23/26
      if ResizableColumns then begin //kt //codex 12/23/26
        AddColumnResizeScript(HTML); //kt //codex 12/23/26
      end; //kt //codex 12/23/26
      HTML.Add('</head><body>'); //kt //codex 12/23/26
    end; //kt //codex 12/21/26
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
        HasKeyRow := False; //kt //codex 12/23/26
      end else if (PageID = CT_NOTEMEDS) and SectionOpen and ((RowType = '1') or (RowType = '2')) then begin //kt //codex 12/22/26
        Value := TNetEncoding.HTML.Encode(Copy(Line, 3, MaxInt)); //kt //codex 12/21/26
        if (RowType = '1') and (Value <> '') and //kt //codex 12/22/26
          ((FDisplayedNoteIEN = 0) or (SectionIEN = '1') or (SectionIEN = '2')) then begin //kt //codex 12/22/26
          KeyName := Copy(Line, 3, MaxInt); //kt //codex 12/21/26
          MedicationKey := MedicationKeys.IndexOf(KeyName); //kt //codex 12/21/26
          if MedicationKey < 0 then begin //kt //codex 12/21/26
            MedicationKey := MedicationKeys.Add(KeyName); //kt //codex 12/21/26
          end; //kt //codex 12/21/26
          SectionRows.Add('<tr class="med-row" data-med-list="' + SectionIEN + //kt //codex 12/21/26
            '" data-med-key="' + IntToStr(MedicationKey) + '" tabindex="0" onclick="selectMedicationRow(this)"' + //kt //codex 12/21/26
            ' onkeydown="return selectMedicationRowFromKey(event, this)"><td colspan="2">' + Value + '</td></tr>'); //kt //codex 12/21/26
        end else begin //kt //codex 12/21/26
          SectionRows.Add('<tr><td colspan="2">' + Value + '</td></tr>'); //kt //codex 12/21/26
        end; //kt //codex 12/21/26
      end else if (RowType = '1') and SectionOpen then begin
        //kt //codex original --> KeyName := TNetEncoding.HTML.Encode(Piece(Line, '^', 2));
        KeyName := Piece(Line, '^', 2); //kt //codex 12/23/26
        Value := Piece(Line, '^', 3);
        HasValues := HasValues or (Trim(Value) <> '');
        //kt //codex original --> SectionRows.Add('<tr><td>' + KeyName + '</td><td>' +
          //kt //codex original --> TNetEncoding.HTML.Encode(Value) + '</td></tr>');
        if (KeyName = '!') or (KeyName = '') then begin //kt //codex 12/23/26
          SectionRows.Add('<tr><td colspan="2">' + TNetEncoding.HTML.Encode(Value) + '</td></tr>'); //kt //codex 12/23/26
        end else begin //kt //codex 12/23/26
          //kt //codex original --> SectionRows.Add('<tr><td>' + TNetEncoding.HTML.Encode(KeyName) + '</td><td>' +
          //kt //codex original --> TNetEncoding.HTML.Encode(Value) + '</td></tr>');
          KeyCell := '<td>'; //kt //codex 12/23/26
          if ResizableColumns then begin //kt //codex 12/23/26
            KeyCell := '<td class="key-cell">'; //kt //codex 12/23/26
            if not HasKeyRow then begin //kt //codex 12/23/26
              KeyCell := KeyCell + ColumnGrip; //kt //codex 12/23/26
              HasKeyRow := True; //kt //codex 12/23/26
            end; //kt //codex 12/23/26
          end; //kt //codex 12/23/26
          SectionRows.Add('<tr>' + KeyCell + TNetEncoding.HTML.Encode(KeyName) + '</td><td>' + //kt //codex 12/23/26
            TNetEncoding.HTML.Encode(Value) + '</td></tr>'); //kt //codex 12/23/26
        end; //kt //codex 12/23/26
      end;
    end;
    DisplaySection;
    if not DisplayedSection and (MessageText = '') then begin
      HTML.Add('<p class="empty">No sections have recorded values.</p>');
    end;
    HTML.Add('</body></html>');
    Result := HTML.Text;
  finally
    MedicationKeys.Free; //kt //codex 12/21/26
    SectionRows.Free;
    HTML.Free;
  end;
end;

initialization
  SpecifyFormIsNotADialog(TfrmTableData);

end.
