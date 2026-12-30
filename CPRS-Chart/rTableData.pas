unit rTableData;
//kt //codex 12/18/26 -- Added entire unit

interface

uses
  System.Classes, ORFn;

type
  TTableMedicationItem = record //kt //codex 12/29/26 -- begin mod --
    TableIEN, Heading, DisplayLabel: string;
    Medications: TArray<string>;
    ShowEmpty: Boolean;
  end; //kt //codex 12/29/26 -- end mod --
  TTableDiscreteEntry = record //kt //codex 12/20/26 -- begin mod --
    TableIEN: string;
    TableHeading: string;
    DisplayLabel: string;
    KeySpec: string;
    WholeTable: Boolean; //kt //codex 12/23/26
  end; //kt //codex 12/20/26 -- end mod --

// Returns the RPC status. On success, Dest contains section and key/value rows.
function ListTableData(Dest: TStrings; const DFN: string;
  const SectionName: string = '*'; AsOfDate: TFMDateTime = 0): string;
function ListAllTableData(Dest: TStrings; const DFN: string): string; //kt //codex 12/20/26
// Returns RPC status and, on success, TABLE IEN^TABLE NAME^DISPLAY KEY^KEY[@SECTION] rows.
function ListTableLinks(Dest: TStrings; const DFN: string): string; //kt //codex 12/18/26
function ListTableMedications(const DFN: string; TableIENs, Medications: TStrings; //kt //codex 12/29/26
  out Items: TArray<TTableMedicationItem>): string; //kt //codex 12/29/26
function ListTableLinkUpdates(Dest: TStrings; const DFN, SectionIEN: string; //kt //codex 12/20/26
  SavedKeys: TStrings): string; //kt //codex 12/20/26
//kt //codex original --> function PushNoteTableChanges(const DFN, TableName: string; NoteIEN: Int64;
//kt //codex original -->   Changes: TStrings): string;
//kt //codex original --> function ListTableDiscreteEntries(const DFN: string; out Entries: TArray<TTableDiscreteEntry>): string;
function ListTableDiscreteEntries(const DFN: string; out Entries: TArray<TTableDiscreteEntry>; //kt //codex 12/23/26
  Refresh: Boolean = False): string; //kt //codex 12/23/26
procedure ReloadTableDiscreteEntries(const DFN: string); //kt //codex 12/20/26
//kt //codex original --> function SetNoteTableValues(const DFN: string; Changes, TargetKeys, Matches: TStrings): string;
function SetNoteTableValues(const DFN: string; Changes, TargetKeys, Matches: TStrings; //kt //codex 12/23/26
  const SectionIEN: string = ''): string; //kt //codex 12/23/26
function TryReadTableDataRow(const Line: string; out KeyName, Value: string): Boolean; //kt //codex 12/23/26
function IndexOfTableDataRow(Rows: TStrings; const KeyName, Value: string): Integer; //kt //codex 12/23/26
function TableDataKeyCount(Rows: TStrings; const KeyName: string): Integer; //kt //codex 12/23/26
function MatchTableDataRows(Original, Edited: TStrings; out OriginalRows: TArray<Integer>): Boolean; //kt //codex 12/23/26
function FindTableDataValueIENS(Rows: TStrings; const SectionName, KeyName, Value: string; //kt //codex 12/23/26
  out IENS, SectionIEN: string; out KeyCount: Integer): Boolean; //kt //codex 12/23/26
function EditTableDataValue(const DFN, IENS, Value: string; out NewIENS: string): string; //kt //codex 12/24/26
// Files one changed row under the calling user and returns the RPC status.
// SectionIEN, when supplied, identifies the exact section. 0 means unsectioned. //kt //codex 12/20/26
function SaveTableDataValue(const DFN, SectionName, KeyName, Value: string; //kt //codex 12/20/26
  const SectionIEN: string = ''): string; //kt //codex 12/20/26

implementation

uses
  System.SysUtils, ORNet, Trpcb, uCore;

const
  TableDataRPC = 'TMG CPRS TABLE DATA CMD';
  SuccessStatus = '1^OK';
  MaxParamsLength = 254;

var //kt //codex 12/20/26
  CachedTableDiscreteEntries: TArray<TTableDiscreteEntry>; //kt //codex 12/20/26
  TableDiscreteEntriesLoaded: Boolean; //kt //codex 12/20/26

function TableDataCommand(Dest: TStrings; const DFN, Params: string;
  AsOfDate: TFMDateTime; Data: TStrings = nil): string; //kt //codex 12/20/26
//kt //codex added entire function 12/18/26
var
  Reply, EmptyData: TStringList;
  DateFormat: TFormatSettings;
  RPCDate: string;
begin
  if Assigned(Dest) then begin
    Dest.Clear;
  end;
  if Length(Params) > MaxParamsLength then begin
    Exit('-1^Table data command exceeds the 254-character RPC limit.');
  end;

  Reply := TStringList.Create;
  try
    try
      if AsOfDate = 0 then begin
        if Assigned(Data) then begin //kt //codex 12/20/26
          tCallV(Reply, TableDataRPC, [DFN, User.DUZ, Params, Data], True); //kt //codex 12/20/26
        end else begin //kt //codex 12/20/26
          tCallV(Reply, TableDataRPC, [DFN, User.DUZ, Params], True); //kt //codex 12/20/26
        end; //kt //codex 12/20/26
      end else begin
        DateFormat := TFormatSettings.Create;
        DateFormat.DecimalSeparator := '.';
        RPCDate := FloatToStr(AsOfDate, DateFormat);
        // Keep the optional DATA list in slot 4 when sending TMGDT.
        //kt //codex original --> EmptyData := TStringList.Create;
        //kt //codex original --> try
        //kt //codex original -->   tCallV(Reply, TableDataRPC, [DFN, User.DUZ, Params, EmptyData, RPCDate], True);
        //kt //codex original --> finally
        //kt //codex original -->   EmptyData.Free;
        //kt //codex original --> end;
        EmptyData := nil; //kt //codex 12/20/26 -- begin mod --
        try
          if not Assigned(Data) then begin
            EmptyData := TStringList.Create;
            Data := EmptyData;
          end;
          tCallV(Reply, TableDataRPC, [DFN, User.DUZ, Params, Data, RPCDate], True);
        finally
          EmptyData.Free;
        end; //kt //codex 12/20/26 -- end mod --
      end;
    except
      on E: EBrokerError do begin
        Exit('-1^' + E.Message);
      end;
    end;

    if Reply.Count = 0 then begin
      Exit('-1^The table data RPC returned an empty reply.');
    end;
    Result := Reply[0];
    if (Result = SuccessStatus) and Assigned(Dest) then begin
      Reply.Delete(0);
      Dest.Assign(Reply);
    end;
  finally
    Reply.Free;
  end;
end;

function ListTableData(Dest: TStrings; const DFN, SectionName: string;
  AsOfDate: TFMDateTime): string;
//kt //codex added entire function 12/18/26
begin
  if not Assigned(Dest) then begin
    Exit('-1^Table data requires a destination for the returned rows.');
  end;
  Result := TableDataCommand(Dest, DFN, 'LIST:' + SectionName, AsOfDate);
end;

function ListAllTableData(Dest: TStrings; const DFN: string): string;
//kt //codex added entire function 12/20/26
begin
  if not Assigned(Dest) then begin
    Exit('-1^Table data requires a destination for the returned rows.');
  end;
  Result := TableDataCommand(Dest, DFN, 'LIST ALL SECTIONS', 0);
end;

function ListTableLinks(Dest: TStrings; const DFN: string): string;
//kt //codex added entire function 12/18/26
begin
  if not Assigned(Dest) then begin
    Exit('-1^Table data requires a destination for the returned rows.');
  end;
  Result := TableDataCommand(Dest, DFN, 'TABLE LINK REPORT', 0);
end;

function ListTableMedications(const DFN: string; TableIENs, Medications: TStrings;
  out Items: TArray<TTableMedicationItem>): string;
//kt //codex added entire function 12/29/26
var
  Data, Reply, Seen: TStringList;
  Line, TableIEN, Heading, ItemIEN, Prefix, LabelText: string;
  Index, Count: Integer;
begin
  Items := nil;
  if TableIENs.Count = 0 then begin
    Exit(SuccessStatus);
  end;
  Data := TStringList.Create;
  Reply := TStringList.Create;
  Seen := TStringList.Create;
  try
    Data.Add(IntToStr(TableIENs.Count));
    Data.AddStrings(TableIENs);
    Data.AddStrings(Medications);
    Result := TableDataCommand(Reply, DFN, 'TABLE MEDS', 0, Data);
    if Result <> SuccessStatus then begin
      Exit;
    end;
    Result := '-1^Incomplete or invalid TABLE MEDS response.';
    TableIEN := '';
    ItemIEN := '';
    for Line in Reply do begin
      if Piece(Line, '^', 1) = 'TABLE' then begin
        TableIEN := Piece(Line, '^', 2);
        Heading := Piece(Line, '^', 3);
        if (Heading = '') or (TableIENs.IndexOf(TableIEN) < 0) or (Seen.IndexOf(TableIEN) >= 0) then begin
          Exit;
        end;
        Seen.Add(TableIEN);
        ItemIEN := '';
        Continue;
      end;
      if (TableIEN = '') or (Piece(Line, '^', 2) <> TableIEN) then begin
        Exit;
      end;
      if Piece(Line, '^', 1) = 'ITEM' then begin
        ItemIEN := Piece(Line, '^', 3);
        LabelText := Piece(Line, '^', 4);
        if (ItemIEN = '') or (LabelText = '') or
          ((Piece(Line, '^', 5) <> '0') and (Piece(Line, '^', 5) <> '1')) then begin
          Exit;
        end;
        Index := Length(Items);
        SetLength(Items, Index + 1);
        Items[Index].TableIEN := TableIEN;
        Items[Index].Heading := Heading;
        Items[Index].DisplayLabel := LabelText;
        Items[Index].ShowEmpty := Piece(Line, '^', 5) = '1';
      end else begin
        Prefix := 'MED^' + TableIEN + '^' + ItemIEN + '^';
        if (ItemIEN = '') or (Copy(Line, 1, Length(Prefix)) <> Prefix) then begin
          Exit;
        end;
        Index := High(Items);
        Count := Length(Items[Index].Medications);
        SetLength(Items[Index].Medications, Count + 1);
        Items[Index].Medications[Count] := Copy(Line, Length(Prefix) + 1, MaxInt);
      end;
    end;
    if Seen.Count = TableIENs.Count then begin
      Result := SuccessStatus;
    end;
  finally
    if Result <> SuccessStatus then begin
      Items := nil;
    end;
    Seen.Free;
    Reply.Free;
    Data.Free;
  end;
end;

function ListTableLinkUpdates(Dest: TStrings; const DFN, SectionIEN: string;
  SavedKeys: TStrings): string;
//kt //codex added entire function 12/20/26
begin
  Result := TableDataCommand(Dest, DFN, 'TABLE LINK UPDATES:' + SectionIEN, 0, SavedKeys);
end;

//kt //codex 12/20/26 -- prior code below --
//kt //codex original --> function PushNoteTableChanges(const DFN, TableName: string; NoteIEN: Int64; Changes: TStrings): string;
//kt //codex original --> //kt //codex added entire function 12/20/26
//kt //codex original --> var
//kt //codex original -->   Payload: TStringList;
//kt //codex original -->   Index: Integer;
//kt //codex original --> begin
//kt //codex original -->   Payload := TStringList.Create;
//kt //codex original -->   try
//kt //codex original -->     Payload.Add(TableName);
//kt //codex original -->     for Index := 0 to Changes.Count - 1 do begin
//kt //codex original -->       Payload.Add(Changes.Names[Index]);
//kt //codex original -->       Payload.Add(Changes.ValueFromIndex[Index]);
//kt //codex original -->     end;
//kt //codex original -->     Result := TableDataCommand(nil, DFN, 'PUSH NOTE TABLE:' + IntToStr(NoteIEN), 0, Payload);
//kt //codex original -->   finally
//kt //codex original -->     Payload.Free;
//kt //codex original -->   end;
//kt //codex original --> end;

//kt //codex original --> function ListTableDiscreteEntries(const DFN: string; out Entries: TArray<TTableDiscreteEntry>): string;
function ListTableDiscreteEntries(const DFN: string; out Entries: TArray<TTableDiscreteEntry>; //kt //codex 12/23/26
  Refresh: Boolean): string; //kt //codex 12/23/26
//kt //codex added entire function 12/20/26
var
  Reply: TStringList;
  Entry: TTableDiscreteEntry;
  Line: string;
  Count: Integer;
begin
  Entries := nil;
  //kt //codex original --> if TableDiscreteEntriesLoaded then begin
  if TableDiscreteEntriesLoaded and not Refresh then begin //kt //codex 12/23/26
    Entries := CachedTableDiscreteEntries;
    Exit(SuccessStatus);
  end;
  Reply := TStringList.Create;
  try
    Result := TableDataCommand(Reply, DFN, 'LIST TABLE DISCRETE ENTRIES', 0);
    if Result <> SuccessStatus then begin
      Exit;
    end;
    SetLength(Entries, Reply.Count);
    Count := 0;
    for Line in Reply do begin
      if Piece(Line, '^', 1) = '0' then begin
        Entry.TableIEN := Piece(Line, '^', 2);
        Entry.TableHeading := Piece(Line, '^', 3);
        if (Entry.TableIEN = '') or (Entry.TableHeading = '') then begin
          Entries := nil;
          Exit('-1^A table heading was missing from the link metadata.');
        end;
      end else if Piece(Line, '^', 1) = '1' then begin
        Entry.DisplayLabel := Piece(Line, '^', 2);
        Entry.KeySpec := Piece(Line, '^', 3);
        Entry.WholeTable := Piece(Line, '^', 4) = '1'; //kt //codex 12/23/26
        if (Entry.TableIEN = '') or (Entry.DisplayLabel = '') or (Entry.KeySpec = '') then begin
          Entries := nil;
          Exit('-1^A row was missing its table heading, display name or stored key.');
        end;
        Entries[Count] := Entry;
        Inc(Count);
      end else begin
        Entries := nil;
        Exit('-1^The discrete table metadata reply was invalid.');
      end;
    end;
    SetLength(Entries, Count);
    CachedTableDiscreteEntries := Entries;
    TableDiscreteEntriesLoaded := True;
  finally
    Reply.Free;
  end;
end;

procedure ReloadTableDiscreteEntries(const DFN: string);
//kt //codex added entire procedure 12/20/26
var
  Entries: TArray<TTableDiscreteEntry>;
begin
  CachedTableDiscreteEntries := nil;
  TableDiscreteEntriesLoaded := False;
  ListTableDiscreteEntries(DFN, Entries);
end;

//kt //codex original --> function SetNoteTableValues(const DFN: string; Changes, TargetKeys, Matches: TStrings): string;
function SetNoteTableValues(const DFN: string; Changes, TargetKeys, Matches: TStrings; //kt //codex 12/23/26
  const SectionIEN: string): string; //kt //codex 12/23/26
//kt //codex added entire function 12/20/26
var
  Payload: TStringList;
  Index: Integer;
  //kt //codex original --> Key, Value: string;
  Key, Value, Header: string; //kt //codex 12/23/26
begin
  Payload := TStringList.Create;
  try
    //kt //codex original --> Payload.Add(IntToStr(Changes.Count));
    Header := IntToStr(Changes.Count); //kt //codex 12/23/26
    if SectionIEN <> '' then begin //kt //codex 12/23/26
      Header := Header + '^' + SectionIEN; //kt //codex 12/23/26
    end; //kt //codex 12/23/26
    Payload.Add(Header); //kt //codex 12/23/26
    for Index := 0 to Changes.Count - 1 do begin
      Key := Changes.Names[Index];
      Value := Changes.ValueFromIndex[Index];
      if (Pos('^', Key) > 0) or (Pos('^', Value) > 0) then begin
        Exit('-1^Table data keys and values cannot contain a caret (^).');
      end;
      Payload.Add(Key);
      Payload.Add(Value);
    end;
    //kt //codex original --> Payload.AddStrings(TargetKeys);
    if Assigned(TargetKeys) then begin //kt //codex 12/23/26
      Payload.AddStrings(TargetKeys); //kt //codex 12/23/26
    end; //kt //codex 12/23/26
    Result := TableDataCommand(Matches, DFN, 'SET:', 0, Payload);
  finally
    Payload.Free;
  end;
end;

function TryReadTableDataRow(const Line: string; out KeyName, Value: string): Boolean;
//kt //codex added entire function 12/23/26
var
  Delimiter: Integer;
  Cursor: PChar;
begin
  KeyName := '';
  Value := Line;
  if Copy(Line, 1, 1) = '"' then begin
    Cursor := PChar(Line);
    KeyName := AnsiExtractQuotedStr(Cursor, '"');
    if Cursor^ = ':' then begin
      Value := Copy(string(Cursor), 2, MaxInt);
    end else begin
      KeyName := '!';
      Exit(Trim(Value) <> '');
    end;
  end else begin
    Delimiter := Pos(':', Line);
    if Delimiter = 0 then begin
      KeyName := '!';
      Exit(Trim(Value) <> '');
    end;
    KeyName := Trim(Copy(Line, 1, Delimiter - 1));
    Value := Copy(Line, Delimiter + 1, MaxInt);
  end;
  if Copy(Value, 1, 1) = ' ' then begin
    Delete(Value, 1, 1);
  end;
  if KeyName = '' then begin
    KeyName := '!';
  end;
  Result := True;
end;

function IndexOfTableDataRow(Rows: TStrings; const KeyName, Value: string): Integer;
//kt //codex added entire function 12/23/26
var
  Index: Integer;
begin
  for Index := 0 to Rows.Count - 1 do begin
    if SameText(Rows.Names[Index], KeyName) and (Rows.ValueFromIndex[Index] = Value) then begin
      Exit(Index);
    end;
  end;
  Result := -1;
end;

function TableDataKeyCount(Rows: TStrings; const KeyName: string): Integer;
//kt //codex added entire function 12/23/26
var
  Index: Integer;
begin
  Result := 0;
  for Index := 0 to Rows.Count - 1 do begin
    if SameText(Rows.Names[Index], KeyName) then begin
      Inc(Result);
    end;
  end;
end;

function MatchTableDataRows(Original, Edited: TStrings; out OriginalRows: TArray<Integer>): Boolean;
//kt //codex added entire function 12/23/26
var
  Seen: TArray<Boolean>;
  Removed, Added: Boolean;
  Index, PriorIndex, Matched, PriorAnchor, EditedAnchor, PriorGap, EditedGap, Offset: Integer;
begin
  SetLength(OriginalRows, Edited.Count);
  SetLength(Seen, Original.Count);
  Matched := 0;
  for Index := 0 to Edited.Count - 1 do begin
    PriorIndex := IndexOfTableDataRow(Original, Edited.Names[Index], Edited.ValueFromIndex[Index]);
    OriginalRows[Index] := PriorIndex;
    if PriorIndex >= 0 then begin
      if not Seen[PriorIndex] then begin
        Seen[PriorIndex] := True;
        Inc(Matched);
      end;
    end;
  end;
  if (Matched = Original.Count) or (Matched = Edited.Count) then begin
    Exit(True);
  end;

  // Unchanged rows anchor the remaining edits. Equal-sized gaps can be paired in order.
  PriorAnchor := -1;
  EditedAnchor := -1;
  Removed := False;
  Added := False;
  for Index := 0 to Edited.Count do begin
    if Index = Edited.Count then begin
      PriorIndex := Original.Count;
    end else begin
      PriorIndex := OriginalRows[Index];
      if PriorIndex < 0 then begin
        Continue;
      end;
    end;
    if PriorIndex <= PriorAnchor then begin
      Exit(False);
    end;
    PriorGap := PriorIndex - PriorAnchor - 1;
    EditedGap := Index - EditedAnchor - 1;
    if (PriorGap > 0) and (EditedGap > 0) then begin
      if PriorGap <> EditedGap then begin
        Exit(False);
      end;
      for Offset := 1 to EditedGap do begin
        if not SameText(Original.Names[PriorAnchor + Offset], Edited.Names[EditedAnchor + Offset]) then begin
          Exit(False);
        end;
        OriginalRows[EditedAnchor + Offset] := PriorAnchor + Offset;
      end;
    end else begin
      Removed := Removed or (PriorGap > 0);
      Added := Added or (EditedGap > 0);
    end;
    PriorAnchor := PriorIndex;
    EditedAnchor := Index;
  end;
  Result := not (Removed and Added);
end;

function FindTableDataValueIENS(Rows: TStrings; const SectionName, KeyName, Value: string;
  out IENS, SectionIEN: string; out KeyCount: Integer): Boolean;
//kt //codex added entire function 12/23/26
var
  Line, RowType, RowSectionIEN, RowKey: string;
  InSection: Boolean;
  Matches: Integer;
begin
  IENS := '';
  SectionIEN := '';
  InSection := False;
  KeyCount := 0;
  Matches := 0;
  for Line in Rows do begin
    RowType := Piece(Line, '^', 1);
    if RowType = '0' then begin
      InSection := Piece(Line, '^', 2) = SectionName;
      RowSectionIEN := Piece(Line, '^', 3);
    end else if InSection and (RowType = '1') then begin
      RowKey := Piece(Line, '^', 2);
      if RowKey = '' then begin
        RowKey := '!';
      end;
      if SameText(RowKey, KeyName) then begin
        Inc(KeyCount);
        if Piece(Line, '^', 3) = Value then begin
          Inc(Matches);
          IENS := Piece(Line, '^', 4);
          SectionIEN := RowSectionIEN;
        end;
      end;
    end;
  end;
  Result := (Matches = 1) and (IENS <> '') and (SectionIEN <> '');
end;

function EditTableDataValue(const DFN, IENS, Value: string; out NewIENS: string): string; //kt //codex 12/24/26
//kt //codex added entire function 12/23/26
var
  Index: Integer;
  Reply: TStringList; //kt //codex 12/24/26
begin
  NewIENS := ''; //kt //codex 12/24/26
  if (IENS = '') or (Pos('^', IENS) > 0) then begin
    Exit('-1^The original table row needs a valid IENS.');
  end;
  if (Trim(Value) = '') or (Value = '@') or (Length(Value) > 160) or (Pos('^', Value) > 0) then begin
    Exit('-1^Enter a value of 1 to 160 characters without a caret or a lone @.');
  end;
  for Index := 1 to Length(Value) do begin
    if (Value[Index] < #32) or (Value[Index] = #127) then begin
      Exit('-1^Table data values cannot contain control characters.');
    end;
  end;
  //kt //codex 12/24/26 -- prior code below --
  //kt //codex original --> Result := TableDataCommand(nil, DFN, 'EDIT:' + IENS + '^' + Value, 0);
  Reply := TStringList.Create; //kt //codex 12/24/26 -- begin mod --
  try
    Result := TableDataCommand(Reply, DFN, 'EDIT:' + IENS + '^' + Value, 0);
    if Result = SuccessStatus then begin
      NewIENS := IENS;
      if Reply.Count > 0 then begin
        NewIENS := Reply[0];
      end;
    end;
  finally
    Reply.Free;
  end; //kt //codex 12/24/26 -- end mod --
end;

function SaveTableDataValue(const DFN, SectionName, KeyName, Value: string; //kt //codex 12/20/26
  const SectionIEN: string): string; //kt //codex 12/20/26
//kt //codex added entire function 12/18/26
var
  Command, KeySpec: string;
  Data: TStringList; //kt //codex 12/20/26
begin
  if (Pos('^', KeyName) > 0) or (Pos('^', SectionName) > 0) or (Pos('^', Value) > 0) then begin
    Exit('-1^Table data keys, sections, and values cannot contain a caret (^).');
  end;
  if SectionIEN <> '' then begin //kt //codex 12/20/26 -- begin mod --
    Data := TStringList.Create;
    try
      Data.Add(KeyName);
      Data.Add(Value);
      Exit(TableDataCommand(nil, DFN, 'ENSURE IN SECTION:' + SectionIEN, 0, Data));
    finally
      Data.Free;
    end;
  end; //kt //codex 12/20/26 -- end mod --
  if Pos('@', SectionName) > 0 then begin
    Exit('-1^A table data section cannot contain @ when saving a value.');
  end;

  Command := 'ENSURE:';
  KeySpec := KeyName;
  if SectionName <> '' then begin
    KeySpec := KeyName + '@' + SectionName;
  end else if Pos('@', KeyName) > 0 then begin
    // SET treats an unqualified key containing @ as a literal key name.
    Command := 'SET:';
  end;
  Result := TableDataCommand(nil, DFN, Command + '^' + KeySpec + '^' + Value, 0);
end;

end.
