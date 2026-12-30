unit rTopics;
//kt //codex 9/14/26 -- Added entire unit

interface

uses
  ORNet, ORFn, System.Classes, uCore, System.SysUtils, System.Generics.Collections; //kt //codex 9/22/26

type
  TTopicDataString = string[64];  //Limit of 64 chars emposed on server data.
  TTopicEntryChange = class //kt //codex 9/22/26
    HiddenChanged: Boolean; //kt //codex 9/22/26
    Hidden: string; //kt //codex 9/22/26
    UserDataChanged: Boolean; //kt //codex 9/22/26
    UserData: string; //kt //codex 9/22/26
  end;
  TTopicEntryChanges = class(TObjectDictionary<string, TTopicEntryChange>); //kt //codex 9/22/26
  TTopicChange = class //kt //codex 9/21/26
    PropertyID: string; //kt //codex 9/21/26
    HiddenChanged: Boolean; //kt //codex 9/21/26
    Hidden: string; //kt //codex 9/21/26
    UserDataChanged: Boolean; //kt //codex 9/21/26
    UserData: string; //kt //codex 9/21/26
    EntryChanges: TTopicEntryChanges; //kt //codex 9/22/26
    constructor Create; //kt //codex 9/22/26
    destructor Destroy; override; //kt //codex 9/22/26
  end;
  TTopicChanges = TObjectDictionary<string, TTopicChange>; //kt //codex 9/22/26

//kt //codex original --> function TopicList(Dest: TStrings; SDT: TFMDateTime = 0; EDT: TFMDateTime=9999999) : string;
function TopicList(Dest: TStrings; SDT: TFMDateTime = 0; EDT: TFMDateTime=9999999; Individual: Boolean = False) : string; //kt //codex 12/30/26
//kt //codex original --> function Get1Topic(Dest : TStrings; SubIEN : String; SDT: TFMDateTime = 0; EDT: TFMDateTime=9999999) : string;
function Get1Topic(Dest : TStrings; SubIEN : String; SDT: TFMDateTime = 0; EDT: TFMDateTime=9999999; Individual: Boolean = False) : string; //kt //codex 12/30/26
function GetCuratedTopic(Dest: TStrings; SubIEN: string): string; //kt //codex 10/25/26
function UnlinkTopic(const SourceIEN, ExpectedDestination: string): string; //kt //codex 12/30/26
function SaveTopicDiagnostic(Diagnostic: TStrings; out SnapshotID: string): string; //kt //codex 11/19/26
function ListTopicTables(Dest: TStrings): string; //kt //codex 9/28/26
function GetTopicTablesAsData(Dest: TStrings; const TableNames: string): string; //kt //codex 9/28/26
function SetTopicTableData(const TableIEN: string; Text: TStrings): string; //kt //codex 10/11/26
function SetTopicLinkedTables(SubIEN: string; const TableIENs: string): string; //kt //codex 9/29/26
function RenameTopic(SubIEN, TopicName: string): string; //kt //codex 9/24/26
function AddTopic(TopicName: string): string; //kt //codex 9/28/26
function DeleteTopic(SubIEN: string): string; //kt //codex 9/25/26
//kt //codex original --> function Delete1TopicEntry(SubIEN: string; EntryFMDT: TFMDateTime): string; //kt //codex 9/25/26
function Delete1TopicEntry(SubIEN: string; EntryFMDT: TFMDateTime; const EntryIEN: string = ''): string; //kt //codex 9/25/26 //kt //codex 12/30/26
function Add1TopicEntry(SubIEN: string; EntryFMDT: TFMDateTime; Text: TStringList): string; //kt //codex 9/28/26
//kt //codex original --> function Set1TopicEntryText(SubIEN: string; EntryFMDT: TFMDateTime; Text: TStringList): string; //kt //codex 9/25/26
function Set1TopicEntryText(SubIEN: string; EntryFMDT: TFMDateTime; Text: TStringList; const EntryIEN: string = ''): string; //kt //codex 9/25/26 //kt //codex 12/30/26
function SetTopicUserData(SubIEN : String; UserData : TTopicDataString) : string;
//kt //codex original --> function SetTopicFMDTEntryHidenState(SubIEN : String; EntryFMDT : TFMDateTime; ShouldHide : boolean) : string;
//kt //codex original --> function SetTopicFMDTEntryUserData(SubIEN : String; EntryFMDT : TFMDateTime; UserData : TTopicDataString) : string;
function SetTopicFMDTEntryHidenState(SubIEN : String; EntryFMDT : TFMDateTime; ShouldHide : boolean; const EntryIEN: string = '') : string; //kt //codex 12/30/26
function SetTopicFMDTEntryUserData(SubIEN : String; EntryFMDT : TFMDateTime; UserData : TTopicDataString; const EntryIEN: string = '') : string; //kt //codex 12/30/26
function SaveTopicChanges(Changes: TTopicChanges): string; //kt //codex 9/21/26
function MergeTopics(SrcSubIEN, DestSubIEN : string) : string;  overload;
function MergeTopics(SrcSubIENs : TStringList; DestSubIEN : string) : string; overload; //kt //codex 9/23/26


implementation

uses
  uHTMLTools; //kt //codex 9/25/26

function TopicCommand(Dest: TStrings; DFN: String; Cmd : string; Data : string; DataSL : TStringList = nil; SDT: TFMDateTime = 0; EDT: TFMDateTime=9999999) : string; forward;

const BOOL_TO_YN : Array[false..true] of string=('', 'Y');

constructor TTopicChange.Create;
//kt //codex added entire constructor 9/22/26
begin
  inherited Create;
  EntryChanges := TTopicEntryChanges.Create([doOwnsValues]);
end;

destructor TTopicChange.Destroy;
//kt //codex added entire destructor 9/22/26
begin
  EntryChanges.Free;
  inherited;
end;

//kt //codex original --> function TopicList(Dest: TStrings; SDT: TFMDateTime = 0; EDT: TFMDateTime=9999999) : string;
function TopicList(Dest: TStrings; SDT: TFMDateTime = 0; EDT: TFMDateTime=9999999; Individual: Boolean = False) : string; //kt //codex 12/30/26
//Output:  Dest.Strings(#)='<topicSubIEN22719.21>^<LastUsed_FMDT>^<topic name>^<HIDDEN>^<USER DATA>'
//Result: '1^OK' or '-1^Error Message'

begin
//kt //codex original -->   Result := TopicCommand(Dest, Patient.DFN, 'LIST', '', nil, SDT,EDT);
  if Individual then begin //kt //codex 12/30/26
    Result := TopicCommand(Dest, Patient.DFN, 'LIST', 'MEMBERS', nil, SDT, EDT); //kt //codex 12/30/26
  end else begin //kt //codex 12/30/26
    Result := TopicCommand(Dest, Patient.DFN, 'LIST', '', nil, SDT, EDT); //kt //codex 12/30/26
  end; //kt //codex 12/30/26
end;

function ListTopicTables(Dest: TStrings): string;
//kt //codex added entire function 9/28/26
begin
  Result := TopicCommand(Dest, Patient.DFN, 'LIST TABLES', '');
end;

function GetTopicTablesAsData(Dest: TStrings; const TableNames: string): string;
//kt //codex added entire function 9/28/26
begin
  Result := TopicCommand(Dest, Patient.DFN, 'GET TABLES AS DATA', TableNames);
end;

function SetTopicLinkedTables(SubIEN: string; const TableIENs: string): string;
//kt //codex added entire function 9/29/26
var
  ResultSL: TStringList;
  Params: string;
begin
  ResultSL := TStringList.Create;
  Params := SubIEN + '^' + TableIENs;
  try
    Result := TopicCommand(ResultSL, Patient.DFN, 'SET TOPIC LINKED TABLES', Params);
  finally
    ResultSL.Free;
  end;
end;

function RenameTopic(SubIEN, TopicName: string): string;
//kt //codex added entire function 9/24/26
var
  TempSL: TStringList;
  Params: string;
begin
  TempSL := TStringList.Create;
  Params := SubIEN + '^' + TopicName;
  try
    Result := TopicCommand(TempSL, Patient.DFN, 'RENAME', Params);
  finally
    TempSL.Free;
  end;
end;

function AddTopic(TopicName: string): string;
//kt //codex added entire function 9/28/26
var
  TempSL: TStringList;
begin
  TempSL := TStringList.Create;
  try
    Result := TopicCommand(TempSL, Patient.DFN, 'ADD TOPIC', TopicName);
  finally
    TempSL.Free;
  end;
end;

function DeleteTopic(SubIEN: string): string;
//kt //codex added entire function 9/25/26
var
  TempSL: TStringList;
begin
  TempSL := TStringList.Create;
  try
    Result := TopicCommand(TempSL, Patient.DFN, 'DEL TOPIC', SubIEN);
  finally
    TempSL.Free;
  end;
end;

//kt //codex original --> function Delete1TopicEntry(SubIEN: string; EntryFMDT: TFMDateTime): string;
function EntrySelector(EntryDate: TFMDateTime; const EntryIEN: string): string;
//kt //codex added entire function 12/30/26
begin
  Result := FloatToStr(EntryDate);
  if EntryIEN <> '' then begin
    Result := Result + '~' + EntryIEN;
  end;
end;

function Delete1TopicEntry(SubIEN: string; EntryFMDT: TFMDateTime; const EntryIEN: string): string;
//kt //codex added entire function 9/25/26
var
  TempSL: TStringList;
  Params: string;
begin
  TempSL := TStringList.Create;
//kt //codex original -->   Params := SubIEN + '^' + FloatToStr(EntryFMDT);
  Params := SubIEN + '^' + EntrySelector(EntryFMDT, EntryIEN); //kt //codex 12/30/26
  try
    Result := TopicCommand(TempSL, Patient.DFN, 'DEL 1 TOPIC ENTRY', Params);
  finally
    TempSL.Free;
  end;
end;

procedure NormalizeTopicEntryTextLines(Lines: TStrings);
//kt //codex added entire procedure 9/27/26
var
  BreakPos: Integer;
  Index: Integer;
  Line: string;
  NormalizedLines: TStringList;
begin
  NormalizedLines := TStringList.Create;
  try
    for Index := 0 to Lines.Count - 1 do begin
      Line := StringReplace(Lines[Index], #13#10, #10, [rfReplaceAll]);
      Line := StringReplace(Line, #10#13, #10, [rfReplaceAll]);
      Line := StringReplace(Line, #13, #10, [rfReplaceAll]);
      BreakPos := Pos(#10, Line);
      while BreakPos > 0 do begin
        NormalizedLines.Add(Copy(Line, 1, BreakPos - 1));
        Delete(Line, 1, BreakPos);
        BreakPos := Pos(#10, Line);
      end;
      NormalizedLines.Add(Line);
    end;
    Lines.Assign(NormalizedLines);
  finally
    NormalizedLines.Free;
  end;
end;

function TopicEntryTextLinesAreClean(Lines: TStrings): Boolean;
//kt //codex added entire function 9/27/26
var
  Index: Integer;
begin
  Result := True;
  for Index := 0 to Lines.Count - 1 do begin
    if (Pos(#13, Lines[Index]) > 0) or (Pos(#10, Lines[Index]) > 0) then begin
      Result := False;
      Exit;
    end;
  end;
end;

function SetTopicTableData(const TableIEN: string; Text: TStrings): string;
//kt //codex added entire function 10/11/26
var
  ResultSL: TStringList;
  TableText: TStringList;
begin
  if not Assigned(Text) then begin
    Result := '-1^Table text was not supplied.';
    Exit;
  end;
  ResultSL := TStringList.Create;
  TableText := TStringList.Create;
  try
    TableText.Assign(Text);
    NormalizeTopicEntryTextLines(TableText);
    if not TopicEntryTextLinesAreClean(TableText) then begin
      Result := '-1^Table text contains an embedded line break.';
      Exit;
    end;
    Result := TopicCommand(ResultSL, Patient.DFN, 'SET TABLE DATA', TableIEN, TableText);
  finally
    TableText.Free;
    ResultSL.Free;
  end;
end;

function Add1TopicEntry(SubIEN: string; EntryFMDT: TFMDateTime; Text: TStringList): string;
//kt //codex added entire function 9/28/26
var
  Params: string;
  ResultSL: TStringList;
  WrappedText: TStringList;
begin
  if not Assigned(Text) then begin
    Result := '-1^Topic entry text was not supplied.';
    Exit;
  end;
  ResultSL := TStringList.Create;
  WrappedText := TStringList.Create;
  try
    if Text.Count > 0 then begin
      SplitHTMLToArray(Text.Text, WrappedText);
    end;
    NormalizeTopicEntryTextLines(WrappedText);
    if not TopicEntryTextLinesAreClean(WrappedText) then begin
      Result := '-1^Topic entry text contains an embedded line break.';
      Exit;
    end;
    Params := SubIEN + '^' + FloatToStr(EntryFMDT);
    Result := TopicCommand(ResultSL, Patient.DFN, 'ADD 1 TOPIC ENTRY', Params, WrappedText);
    if (Result = '1^OK') and (ResultSL.Count > 0) then begin //kt //codex 12/30/26
      if Piece(ResultSL[0], '^', 1) = 'ENTRY' then begin //kt //codex 12/30/26
        Result := Result + '^' + Piece(ResultSL[0], '^', 2); //kt //codex 12/30/26
      end; //kt //codex 12/30/26
    end; //kt //codex 12/30/26
  finally
    WrappedText.Free;
    ResultSL.Free;
  end;
end;

//kt //codex original --> function Set1TopicEntryText(SubIEN: string; EntryFMDT: TFMDateTime; Text: TStringList): string;
function Set1TopicEntryText(SubIEN: string; EntryFMDT: TFMDateTime; Text: TStringList; const EntryIEN: string): string; //kt //codex 12/30/26
//kt //codex added entire function 9/25/26
var
  Params: string;
  ResultSL: TStringList;
  WrappedText: TStringList;
begin
  if not Assigned(Text) then begin
    Result := '-1^Topic entry text was not supplied.';
    Exit;
  end;
  ResultSL := TStringList.Create;
  WrappedText := TStringList.Create;
  try
    if Text.Count > 0 then begin
      SplitHTMLToArray(Text.Text, WrappedText);
    end;
    NormalizeTopicEntryTextLines(WrappedText); //kt //codex 9/27/26
    if not TopicEntryTextLinesAreClean(WrappedText) then begin //kt //codex 9/27/26
      Result := '-1^Topic entry text contains an embedded line break.'; //kt //codex 9/27/26
      Exit; //kt //codex 9/27/26
    end; //kt //codex 9/27/26
//kt //codex original -->     Params := SubIEN + '^' + FloatToStr(EntryFMDT);
    Params := SubIEN + '^' + EntrySelector(EntryFMDT, EntryIEN); //kt //codex 12/30/26
    Result := TopicCommand(ResultSL, Patient.DFN, 'SET 1 TOPIC ENTRY TEXT', Params, WrappedText);
  finally
    WrappedText.Free;
    ResultSL.Free;
  end;
end;

function MergeTopics(SrcSubIEN, DestSubIEN : string) : string; overload;
//note: SrcSubIEN and DESTSubIEN are really IEN22719.21
//Result: '1^OK' or '-1^Error Message'
var SrcSubIENs : TStringList;
begin
  SrcSubIENs := TStringList.Create;
  SrcSubIENs.Add(SrcSubIEN);
  try
    Result := MergeTopics(SrcSubIENs, DestSubIEN);
  finally
    SrcSubIENs.Free;
  end;
end;

function MergeTopics(SrcSubIENs : TStringList; DestSubIEN : String) : string;  overload;
//note: SrcSubIENs.Strings[i] and DESTSubIEN are really IEN22719.21
//Result: '1^OK' or '-1^Error Message'
var tempSL : TStringList;
    Params : string;
    i : integer;
begin
  tempSL := TStringList.Create;
  Params := DestSubIEN;
  for i := 0 to SrcSubIENs.count-1 do begin
    Params := Params + '^' + SrcSubIENs.Strings[i];
  end;
  try
//kt //codex original -->     Result := TopicCommand(tempSL, Patient.DFN, 'MERGE TOPICS', Params);
    Result := TopicCommand(tempSL, Patient.DFN, 'LINK TOPICS', Params); //kt //codex 12/30/26
    if (Result = '1^OK') and (tempSL.IndexOf('LINKS UPDATED') < 0) then begin //kt //codex 12/30/26
      Result := '-1^The server did not confirm the topic links.'; //kt //codex 12/30/26
    end; //kt //codex 12/30/26
  finally
    tempSL.free;
  end;
end;


function SetTopicHiddenState(Dest : TStrings; SubIEN : String; ShouldHide : boolean) : string;
//note: SubIEN is really IEN22719.21
//Result: '1^OK' or '-1^Error Message'
var tempSL : TStringList;
    Params : string;
begin
  tempSL := TStringList.Create;
  Params := SubIEN+'^'+BOOL_TO_YN[ShouldHide];
  try
    Result := TopicCommand(tempSL, Patient.DFN, 'SET TOPIC HIDDEN', Params);
  finally
    tempSL.free;
  end;

end;

//kt //codex original --> function Get1Topic(Dest : TStrings; SubIEN : String; SDT: TFMDateTime = 0; EDT: TFMDateTime=9999999) : string;
function Get1Topic(Dest : TStrings; SubIEN : String; SDT: TFMDateTime = 0; EDT: TFMDateTime=9999999; Individual: Boolean = False) : string; //kt //codex 12/30/26
//note: SubIEN is really IEN22719.21
//Output:  TMGRESULT(#)=0^<TOPIC NAME>^<HIDDEN>^<USER DATA>
//         TMGRESULT(#)=1^<FMDT>^<IEN8925>^<HIDDEN>^<USER DATA>    <-- '1' indicates start of document text
//         TMGRESULT(#)=2^<line of text>    <-- '2' (may be multiple) gives lines of text until next '1' node
//Result: '1^OK' or '-1^Error Message'
begin
//kt //codex original -->   Result := TopicCommand(Dest, Patient.DFN, 'GET1', SubIEN, nil, SDT,EDT);
//kt //codex original -->   Result := TopicCommand(Dest, Patient.DFN, 'GET1', SubIEN + '^GROUP', nil, SDT,EDT); //kt //codex 12/30/26
  if Individual then begin //kt //codex 12/30/26
    Result := TopicCommand(Dest, Patient.DFN, 'GET1', SubIEN + '^SINGLE', nil, SDT, EDT); //kt //codex 12/30/26
  end else begin //kt //codex 12/30/26
    Result := TopicCommand(Dest, Patient.DFN, 'GET1', SubIEN + '^GROUP', nil, SDT, EDT); //kt //codex 12/30/26
  end; //kt //codex 12/30/26
end;

function GetCuratedTopic(Dest: TStrings; SubIEN: string): string;
//kt //codex added entire function 10/25/26
begin
  Result := TopicCommand(Dest, Patient.DFN, 'GET CURATED', SubIEN);
end;

function UnlinkTopic(const SourceIEN, ExpectedDestination: string): string;
//kt //codex added entire function 12/30/26
var
  Reply: TStringList;
begin
  Reply := TStringList.Create;
  try
    Result := TopicCommand(Reply, Patient.DFN, 'UNLINK TOPIC', SourceIEN + '^' + ExpectedDestination);
    if (Result = '1^OK') and (Reply.IndexOf('LINKS UPDATED') < 0) then begin
      Result := '-1^The server did not confirm the unlink.';
    end;
  finally
    Reply.Free;
  end;
end;

function SaveTopicDiagnostic(Diagnostic: TStrings; out SnapshotID: string): string;
//kt //codex added entire function 11/19/26
// DATA is an ordered list of labeled sections with single-byte text lines.
// The server must return 1^OK and the snapshot identifier in its first data node.
var
  Reply, Payload: TStringList;
begin
  SnapshotID := '';
  if not Assigned(Diagnostic) or (Diagnostic.Count = 0) then begin
    Result := '-1^No diagnostic information was supplied.';
    Exit;
  end;
  Reply := TStringList.Create;
  Payload := TStringList.Create;
  try
    Payload.Assign(Diagnostic);
    Result := TopicCommand(Reply, Patient.DFN, 'SAVE DIAGNOSTIC', 'TEXT-SECTIONS-V1', Payload);
    if Result = '1^OK' then begin
      if Reply.Count > 0 then begin
        SnapshotID := Trim(Reply[0]);
      end;
      if SnapshotID = '' then begin
        Result := '-1^The server did not return a diagnostic snapshot identifier.';
      end;
    end;
  finally
    Payload.Free;
    Reply.Free;
  end;
end;

function SetTopicUserData(SubIEN : String; UserData : TTopicDataString) : string;
//note: SubIEN is really IEN22719.21
//Result: '1^OK' or '-1^Error Message'
var tempSL : TStringList;
    Params : string;
begin
  tempSL := TStringList.Create;
  Params := SubIEN +'^'+ String(UserData);
  try
    Result := TopicCommand(tempSL, Patient.DFN, 'SET TOPIC USER DATA', Params);
  finally
    tempSL.free;
  end;

end;

function SetTopicMult(Changes: TTopicChanges): string; //kt //codex 9/22/26
var
  DataSL: TStringList; //kt //codex 9/22/26
  ResultSL: TStringList; //kt //codex 9/22/26
  Pair: TPair<string, TTopicChange>; //kt //codex 9/22/26
  TopicChange: TTopicChange; //kt //codex 9/22/26
  EntryPair: TPair<string, TTopicEntryChange>; //kt //codex 9/22/26
  EntryChange: TTopicEntryChange; //kt //codex 9/22/26
  HasTopicChanges: Boolean; //kt //codex 9/22/26
begin
  Result := '1^OK'; //kt //codex 9/22/26
  if (not Assigned(Changes)) or (Changes.Count = 0) then Exit; //kt //codex 9/22/26
  DataSL := TStringList.Create; //kt //codex 9/22/26
  ResultSL := TStringList.Create; //kt //codex 9/22/26
  try
    for Pair in Changes do begin //kt //codex 9/22/26
      TopicChange := Pair.Value; //kt //codex 9/22/26
      if not Assigned(TopicChange) then Continue; //kt //codex 9/22/26
      HasTopicChanges := TopicChange.HiddenChanged or TopicChange.UserDataChanged; //kt //codex 9/22/26
      if not HasTopicChanges then begin //kt //codex 9/22/26
        for EntryPair in TopicChange.EntryChanges do begin //kt //codex 9/22/26
          EntryChange := EntryPair.Value; //kt //codex 9/22/26
          if Assigned(EntryChange) and (EntryChange.HiddenChanged or EntryChange.UserDataChanged) then begin //kt //codex 9/22/26
            HasTopicChanges := True; //kt //codex 9/22/26
            Break;
          end;
        end;
      end;
      if not HasTopicChanges then Continue; //kt //codex 9/22/26
      DataSL.Add('IEN=' + Pair.Key); //kt //codex 9/22/26
      if TopicChange.HiddenChanged then DataSL.Add('HIDDEN=' + TopicChange.Hidden); //kt //codex 9/22/26
      if TopicChange.UserDataChanged then DataSL.Add('USER DATA=' + TopicChange.UserData); //kt //codex 9/22/26
      for EntryPair in TopicChange.EntryChanges do begin //kt //codex 9/22/26
        EntryChange := EntryPair.Value; //kt //codex 9/22/26
        if (not Assigned(EntryChange)) or ((not EntryChange.HiddenChanged) and (not EntryChange.UserDataChanged)) then Continue; //kt //codex 9/22/26
        DataSL.Add('FMDT=' + EntryPair.Key); //kt //codex 9/22/26
        if EntryChange.HiddenChanged then DataSL.Add('HIDDEN=' + EntryChange.Hidden); //kt //codex 9/22/26
        if EntryChange.UserDataChanged then DataSL.Add('USER DATA=' + EntryChange.UserData); //kt //codex 9/22/26
      end;
    end;
    if DataSL.Count > 0 then Result := TopicCommand(ResultSL, Patient.DFN, 'SET TOPIC MULTI', '', DataSL); //kt //codex 9/22/26
  finally
    ResultSL.Free; //kt //codex 9/22/26
    DataSL.Free; //kt //codex 9/22/26
  end;
end;

//kt //codex original --> function SetTopicFMDTEntryHidenState(SubIEN : String; EntryFMDT : TFMDateTime; ShouldHide : boolean) : string;
function SetTopicFMDTEntryHidenState(SubIEN : String; EntryFMDT : TFMDateTime; ShouldHide : boolean; const EntryIEN: string) : string; //kt //codex 12/30/26
//note: SubIEN is really IEN22719.21
var tempSL : TStringList;
    Params : string;
begin
  tempSL := TStringList.Create;
//kt //codex original -->   Params := SubIEN +'^'+ FloatToStr(EntryFMDT) + '^' + BOOL_TO_YN[ShouldHide];
  Params := SubIEN +'^'+ EntrySelector(EntryFMDT, EntryIEN) + '^' + BOOL_TO_YN[ShouldHide]; //kt //codex 12/30/26
  try
    Result := TopicCommand(tempSL, Patient.DFN, 'SET TOPIC FMDT ENTRY HIDDEN', Params);
  finally
    tempSL.free;
  end;

end;

//kt //codex original --> function SetTopicFMDTEntryUserData(SubIEN : String; EntryFMDT : TFMDateTime; UserData : TTopicDataString) : string;
function SetTopicFMDTEntryUserData(SubIEN : String; EntryFMDT : TFMDateTime; UserData : TTopicDataString; const EntryIEN: string) : string; //kt //codex 12/30/26
//note: SubIEN is really IEN22719.21
//Result: '1^OK' or '-1^Error Message'
var tempSL : TStringList;
    Params : string;
begin
  tempSL := TStringList.Create;
//kt //codex original -->   Params := SubIEN +'^'+ FloatToStr(EntryFMDT) + '^' + String(UserData);
  Params := SubIEN +'^'+ EntrySelector(EntryFMDT, EntryIEN) + '^' + String(UserData); //kt //codex 12/30/26
  try
//kt //codex original -->     Result := TopicCommand(tempSL, Patient.DFN, 'SET TOPIC FMDT ENTRY HIDDEN', Params);
    Result := TopicCommand(tempSL, Patient.DFN, 'SET TOPIC FMDT ENTRY USER DATA', Params); //kt //codex 12/30/26
  finally
    tempSL.free;
  end;

end;

function SaveTopicChanges(Changes: TTopicChanges): string;
//kt //codex added entire function 9/21/26
begin
  if not Assigned(Changes) then
    Result := '1^OK'
  else
    //kt //codex original --> Result := '-1^Topic change RPC saving is not implemented.';
    Result := SetTopicMult(Changes); //kt //codex 9/22/26
end;


function TopicCommand(Dest: TStrings;   //Output object
                      DFN: String;      //Patient IEN
                      Cmd : string;     //A valid command, as defined in TOPICCMD^TMGTOPIC
                      Data : string;    //Data (^ delimited) to accompany Cmd, as defined in TOPICCMD^TMGTOPIC
                      DataSL : TStringList = nil; //Additional data in TStringList (optional)
                      SDT: TFMDateTime = 0;       //Start and end dates, for command.
                      EDT: TFMDateTime = 9999999  //Start and end dates, for command.
                     ) : string;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var Params : string;
//kt //codex original --> //kt //codex original --> EmptyDataSL: TStringList;
//kt //codex original --> begin
//kt //codex original --> Result := '-1^Unknown Error';
//kt //codex original --> if not Assigned(Dest) then exit;
//kt //codex original --> Params := Cmd + ':' + Data;
//kt //codex original --> if assigned(DataSL) then begin
//kt //codex original --> //kt //codex original --> Result := sCallV('TMG RPC THREAD/TOPIC CMD', [DFN, Params, SDT, EDT, DataSL]);
//kt //codex original --> //kt //codex original --> Result := sCallV('TMG RPC THREAD/TOPIC CMD', [DFN, Params, SDT, EDT, DataSL, User.DUZ]);
//kt //codex original --> Result := sCallV('TMG RPC THREAD/TOPIC CMD', [DFN, User.DUZ, Params, SDT, EDT, DataSL]); //kt //codex 10/25/26
//kt //codex original --> end else begin
//kt //codex original --> //kt //codex original --> EmptyDataSL := TStringList.Create;
//kt //codex original --> //kt //codex original --> try
//kt //codex original --> //kt //codex original --> Result := sCallV('TMG RPC THREAD/TOPIC CMD', [DFN, Params, SDT, EDT, EmptyDataSL, User.DUZ]);
//kt //codex original --> //kt //codex original --> finally
//kt //codex original --> //kt //codex original --> EmptyDataSL.Free;
//kt //codex original --> //kt //codex original --> end;
//kt //codex original --> //kt //codex original --> Result := sCallV('TMG RPC THREAD/TOPIC CMD', [DFN, Params, SDT, EDT]);
//kt //codex original --> Result := sCallV('TMG RPC THREAD/TOPIC CMD', [DFN, User.DUZ, Params, SDT, EDT]); //kt //codex 10/25/26
//kt //codex original --> end;
//kt //codex original --> if Result = '1^OK' then begin
//kt //codex original --> if RPCBrokerV.Results.Count > 0 then RPCBrokerV.Results.Delete(0);
//kt //codex original --> end;
//kt //codex original --> Dest.Assign(RPCBrokerV.Results);
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  Params: string;
  BrokerResults: TStringList;
begin
  Result := '-1^Unknown Error';
  if not Assigned(Dest) then begin
    Exit;
  end;
  Params := Cmd + ':' + Data;
  BrokerResults := TStringList.Create;
  try
    if Assigned(DataSL) then begin
      tCallV(BrokerResults, 'TMG RPC THREAD/TOPIC CMD', [DFN, User.DUZ, Params, SDT, EDT, DataSL]);
    end else begin
      tCallV(BrokerResults, 'TMG RPC THREAD/TOPIC CMD', [DFN, User.DUZ, Params, SDT, EDT]);
    end;
    if BrokerResults.Count > 0 then begin
      Result := BrokerResults[0];
    end else begin
      Result := '';
    end;
    if (Result = '1^OK') and (BrokerResults.Count > 0) then begin
      BrokerResults.Delete(0);
    end;
    Dest.Assign(BrokerResults);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --


end.
