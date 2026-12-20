unit rTableData;
//kt //codex 12/18/26 -- Added entire unit

interface

uses
  System.Classes, ORFn;

type
  TTableDiscreteEntry = record //kt //codex 12/20/26 -- begin mod --
    TableIEN: string;
    TableHeading: string;
    DisplayLabel: string;
    KeySpec: string;
  end; //kt //codex 12/20/26 -- end mod --

// Returns the RPC status. On success, Dest contains section and key/value rows.
function ListTableData(Dest: TStrings; const DFN: string;
  const SectionName: string = '*'; AsOfDate: TFMDateTime = 0): string;
function ListAllTableData(Dest: TStrings; const DFN: string): string; //kt //codex 12/20/26
// Returns RPC status and, on success, TABLE IEN^TABLE NAME^DISPLAY KEY^KEY[@SECTION] rows.
function ListTableLinks(Dest: TStrings; const DFN: string): string; //kt //codex 12/18/26
function ListTableLinkUpdates(Dest: TStrings; const DFN, SectionIEN: string; //kt //codex 12/20/26
  SavedKeys: TStrings): string; //kt //codex 12/20/26
//kt //codex original --> function PushNoteTableChanges(const DFN, TableName: string; NoteIEN: Int64;
//kt //codex original -->   Changes: TStrings): string;
function ListTableDiscreteEntries(const DFN: string; out Entries: TArray<TTableDiscreteEntry>): string; //kt //codex 12/20/26
procedure ReloadTableDiscreteEntries(const DFN: string); //kt //codex 12/20/26
function SetNoteTableValues(const DFN: string; Changes, TargetKeys, Matches: TStrings): string; //kt //codex 12/20/26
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

function ListTableDiscreteEntries(const DFN: string; out Entries: TArray<TTableDiscreteEntry>): string;
//kt //codex added entire function 12/20/26
var
  Reply: TStringList;
  Entry: TTableDiscreteEntry;
  Line: string;
  Count: Integer;
begin
  Entries := nil;
  if TableDiscreteEntriesLoaded then begin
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

function SetNoteTableValues(const DFN: string; Changes, TargetKeys, Matches: TStrings): string;
//kt //codex added entire function 12/20/26
var
  Payload: TStringList;
  Index: Integer;
  Key, Value: string;
begin
  Payload := TStringList.Create;
  try
    Payload.Add(IntToStr(Changes.Count));
    for Index := 0 to Changes.Count - 1 do begin
      Key := Changes.Names[Index];
      Value := Changes.ValueFromIndex[Index];
      if (Pos('^', Key) > 0) or (Pos('^', Value) > 0) then begin
        Exit('-1^Table data keys and values cannot contain a caret (^).');
      end;
      Payload.Add(Key);
      Payload.Add(Value);
    end;
    Payload.AddStrings(TargetKeys);
    Result := TableDataCommand(Matches, DFN, 'SET:', 0, Payload);
  finally
    Payload.Free;
  end;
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
