unit rReminders;

interface
uses
  Windows,Classes, SysUtils, TRPCB, ORNet, ORFn, fMHTest, StrUtils;

type
  TMHdllFound = record
  DllCheck: boolean;
  DllFound: boolean;
end;

//kt //codex original --> procedure GetCurrentReminders;
procedure GetCurrentReminders(Dest: TStrings); //kt //codex 11/28/26
procedure GetOtherReminders(Dest: TStrings);
//kt //codex original --> procedure EvaluateReminders(RemList: TStringList);
procedure EvaluateReminders(RemList, Dest: TStrings); //kt //codex 11/27/26
function EvaluateReminder(IEN: string): string;
//kt //codex original --> procedure GetEducationTopicsForReminder(ReminderID: integer);
procedure GetEducationTopicsForReminder(ReminderID: integer; Dest: TStrings); //kt //codex 11/28/26
//kt //codex original --> procedure GetEducationSubtopics(TopicID: integer);
procedure GetEducationSubtopics(TopicID: integer; Dest: TStrings); //kt //codex 11/28/26
//kt //codex original --> procedure GetReminderWebPages(ReminderID: string);
procedure GetReminderWebPages(ReminderID: string; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function DetailReminder(IEN: Integer): TStrings;
procedure DetailReminder(IEN: Integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function ReminderInquiry(IEN: Integer): TStrings;
procedure ReminderInquiry(IEN: Integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function EducationTopicDetail(IEN: Integer): TStrings;
procedure EducationTopicDetail(IEN: Integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function GetDialogInfo(IEN: string; RemIEN: boolean): TStrings;
procedure GetDialogInfo(IEN: string; RemIEN: boolean; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function GetDialogPrompts(IEN: string; Historical: boolean; FindingType: string): TStrings;
procedure GetDialogPrompts(IEN: string; Historical: boolean; FindingType: string; Dest: TStrings); //kt //codex 11/27/26
procedure GetDialogStatus(AList: TStringList);
function GetRemindersActive: boolean;
function GetProgressNoteHeader: string;
//kt //codex original --> function LoadMentalHealthTest(TestName: string): TStrings;
procedure LoadMentalHealthTest(TestName: string; Dest: TStrings); //kt //codex 11/27/26
procedure MentalHealthTestResults(var AText: string; const DlgIEN: string; const TestName:
                                  string; const AProvider: Int64; const Answers: string);
procedure SaveMentalHealthTest(const TestName: string; ADate: TFMDateTime;
                               const AProvider: Int64; const Answers: string);
procedure SaveWomenHealthData(var WHData: TStringlist);
function CheckGECValue(const RemIEN: string; NoteIEN: integer): String;
procedure SaveMSTDataFromReminder(VDate, Sts, Prov, FType, FIEN, Res: string);

function GetReminderFolders: string;
procedure SetReminderFolders(const Value: string);
function GetDefLocations: TStrings;
function InsertRemTextAtCursor: boolean;

function NewRemCoverSheetListActive: boolean;
function CanEditAllRemCoverSheetLists: boolean;
//kt //codex original --> function GetCoverSheetLevelData(ALevel, AClass: string): TStrings;
procedure GetCoverSheetLevelData(ALevel, AClass: string; Dest: TStrings); //kt //codex 11/27/26
procedure SetCoverSheetLevelData(ALevel, AClass: string; Data: TStrings);
//kt //codex original --> function GetCategoryItems(CatIEN: integer): TStrings;
procedure GetCategoryItems(CatIEN: integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function GetAllRemindersAndCategories: TStrings;
procedure GetAllRemindersAndCategories(Dest: TStrings); //kt //codex 11/27/26
function VerifyMentalHealthTestComplete(TestName, Answers: string): String;
function MHDLLFound: boolean;
function UsedMHDllRPC: boolean;
procedure PopulateMHdll;
procedure GetMHResultText(var AText: string; ResultsGroups, Scores: TStringList);


implementation

uses
  uCore, uReminders, rCore;

var
  uLastDefLocUser: int64 = -1;
  uDefLocs: TStringList = nil;
  uRemInsertAtCursor: integer = -1;
  uNewCoverSheetListActive: integer = -1;
  uCanEditAllCoverSheetLists: integer = -1;
  MHDLL: TMHDllFound;

//kt //codex original --> procedure GetCurrentReminders;
procedure GetCurrentReminders(Dest: TStrings); //kt //codex 11/28/26
begin
  //kt //codex original --> CallV('ORQQPXRM REMINDERS UNEVALUATED', [Patient.DFN, Encounter.Location]);
  tCallV(Dest, 'ORQQPXRM REMINDERS UNEVALUATED', [Patient.DFN, Encounter.Location]); //kt //codex 11/28/26
end;

procedure GetOtherReminders(Dest: TStrings);
begin
  //kt //codex original --> CallV('ORQQPXRM REMINDER CATEGORIES', [Patient.DFN, Encounter.Location]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORQQPXRM REMINDER CATEGORIES', [Patient.DFN, Encounter.Location]); //kt //codex 11/27/26
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure EvaluateReminders(RemList: TStringList);
//kt //codex original --> var
//kt //codex original -->   i: integer;
//kt //codex original -->
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'ORQQPXRM REMINDER EVALUATION';
//kt //codex original -->     Param[0].PType := literal;
//kt //codex original -->     Param[0].Value := Patient.DFN;
//kt //codex original -->     Param[1].PType := list;
//kt //codex original -->     for i := 0 to RemList.Count-1 do
//kt //codex original -->       Param[1].Mult[IntToStr(i+1)] := Piece(RemList[i],U,1);
//kt //codex original -->     CallBroker;
//kt //codex original -->   end;
//kt //codex original --> end;
procedure EvaluateReminders(RemList, Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  RPCParam: TParamRecord;
  i: Integer;
begin
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    for i := 0 to RemList.Count - 1 do begin
      RPCParam.Mult[IntToStr(i + 1)] := Piece(RemList[i], U, 1);
    end;
    tCallV(Dest, 'ORQQPXRM REMINDER EVALUATION', [Patient.DFN, RPCParam]);
  finally
    RPCParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function EvaluateReminder(IEN: string): string;
//kt //codex original --> var
//kt //codex original -->   TmpSL: TStringList;
//kt //codex original -->
//kt //codex original --> begin
//kt //codex original -->   TmpSL := TStringList.Create;
//kt //codex original -->   try
//kt //codex original -->     TmpSL.Add(IEN);
//kt //codex original -->     EvaluateReminders(TmpSL);
//kt //codex original -->     if(RPCBrokerV.Results.Count > 0) then
//kt //codex original -->       Result := RPCBrokerV.Results[0]
//kt //codex original -->     else
//kt //codex original -->       Result := IEN;
//kt //codex original -->   finally
//kt //codex original -->     TmpSL.Free;
//kt //codex original -->   end;
//kt //codex original --> end;
function EvaluateReminder(IEN: string): string; //kt //codex 11/27/26 -- begin mod --
var
  TmpSL: TStringList;
begin
  TmpSL := TStringList.Create;
  try
    TmpSL.Add(IEN);
    EvaluateReminders(TmpSL, TmpSL);
    if TmpSL.Count > 0 then begin
      Result := TmpSL[0];
    end else begin
      Result := IEN;
    end;
  finally
    TmpSL.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex original --> procedure GetEducationTopicsForReminder(ReminderID: integer);
procedure GetEducationTopicsForReminder(ReminderID: integer; Dest: TStrings); //kt //codex 11/28/26
begin
  //kt //codex original --> CallV('ORQQPXRM EDUCATION SUMMARY', [ReminderID]);
  tCallV(Dest, 'ORQQPXRM EDUCATION SUMMARY', [ReminderID]); //kt //codex 11/28/26
end;

//kt //codex original --> procedure GetEducationSubtopics(TopicID: integer);
procedure GetEducationSubtopics(TopicID: integer; Dest: TStrings); //kt //codex 11/28/26
begin
  //kt //codex original --> CallV('ORQQPXRM EDUCATION SUBTOPICS', [TopicID]);
  tCallV(Dest, 'ORQQPXRM EDUCATION SUBTOPICS', [TopicID]); //kt //codex 11/28/26
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure GetReminderWebPages(ReminderID: string);
//kt //codex original --> begin
//kt //codex original -->   if(User.WebAccess) then
//kt //codex original -->     CallV('ORQQPXRM REMINDER WEB', [ReminderID])
//kt //codex original -->   else
//kt //codex original -->     RPCBrokerV.ClearParameters := True;
//kt //codex original --> end;
procedure GetReminderWebPages(ReminderID: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  if User.WebAccess then begin
    tCallV(Dest, 'ORQQPXRM REMINDER WEB', [ReminderID]);
  end else begin
    Dest.Clear;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function DetailReminder(IEN: Integer): TStrings; // Clinical Maintenance
//kt //codex original --> begin
//kt //codex original -->   if InteractiveRemindersActive then
//kt //codex original -->     CallV('ORQQPXRM REMINDER DETAIL', [Patient.DFN, IEN])
//kt //codex original -->   else
//kt //codex original -->     CallV('ORQQPX REMINDER DETAIL', [Patient.DFN, IEN]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure DetailReminder(IEN: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  if InteractiveRemindersActive then begin
    tCallV(Dest, 'ORQQPXRM REMINDER DETAIL', [Patient.DFN, IEN]);
  end else begin
    tCallV(Dest, 'ORQQPX REMINDER DETAIL', [Patient.DFN, IEN]);
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ReminderInquiry(IEN: Integer): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORQQPXRM REMINDER INQUIRY', [IEN]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure ReminderInquiry(IEN: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQPXRM REMINDER INQUIRY', [IEN]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function EducationTopicDetail(IEN: Integer): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORQQPXRM EDUCATION TOPIC', [IEN]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure EducationTopicDetail(IEN: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQPXRM EDUCATION TOPIC', [IEN]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function GetDialogInfo(IEN: string; RemIEN: boolean): TStrings;
//kt //codex original --> begin
//kt //codex original -->      if RemIEN then
//kt //codex original -->         CallV('ORQQPXRM REMINDER DIALOG', [IEN, Patient.DFN])
//kt //codex original -->      else
//kt //codex original -->         CallV('PXRM REMINDER DIALOG (TIU)', [IEN, Patient.DFN]);
//kt //codex original -->      Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure GetDialogInfo(IEN: string; RemIEN: boolean; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  if RemIEN then begin
    tCallV(Dest, 'ORQQPXRM REMINDER DIALOG', [IEN, Patient.DFN]);
  end else begin
    tCallV(Dest, 'PXRM REMINDER DIALOG (TIU)', [IEN, Patient.DFN]);
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function GetDialogPrompts(IEN: string; Historical: boolean; FindingType: string): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORQQPXRM DIALOG PROMPTS', [IEN, Historical, FindingType]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure GetDialogPrompts(IEN: string; Historical: boolean; FindingType: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQPXRM DIALOG PROMPTS', [IEN, Historical, FindingType]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure GetDialogStatus(AList: TStringList);
//kt //codex original --> var
//kt //codex original -->   i: integer;
//kt //codex original -->
//kt //codex original --> begin
//kt //codex original -->   if(Alist.Count = 0) then exit;
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'ORQQPXRM DIALOG ACTIVE';
//kt //codex original -->     Param[0].PType := list;
//kt //codex original -->     for i := 0 to AList.Count-1 do
//kt //codex original -->       Param[0].Mult[AList[i]] := '';
//kt //codex original -->     CallBroker;
//kt //codex original -->     FastAssign(Results, AList);
//kt //codex original -->   end;
//kt //codex original --> end;
procedure GetDialogStatus(AList: TStringList); //kt //codex 11/27/26 -- begin mod --
var
  RPCParam: TParamRecord;
  i: Integer;
begin
  if AList.Count = 0 then begin
    Exit;
  end;
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    for i := 0 to AList.Count - 1 do begin
      RPCParam.Mult[AList[i]] := '';
    end;
    tCallV(AList, 'ORQQPXRM DIALOG ACTIVE', [RPCParam]);
  finally
    RPCParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function GetRemindersActive: boolean;
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORQQPX NEW REMINDERS ACTIVE', []);
  //kt //codex original -->   Result := ((RPCBrokerV.Results.Count = 1) and (RPCBrokerV.Results[0] = '1'));
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORQQPX NEW REMINDERS ACTIVE', []);
    Result := ((BrokerResults.Count = 1) and (BrokerResults[0] = '1'));
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

function GetProgressNoteHeader: string;
begin
  Result := sCallV('ORQQPXRM PROGRESS NOTE HEADER', [Encounter.Location]);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function LoadMentalHealthTest(TestName: string): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORQQPXRM MENTAL HEALTH', [TestName]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure LoadMentalHealthTest(TestName: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQPXRM MENTAL HEALTH', [TestName]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure MentalHealthTestResults(var AText: string; const DlgIEN: string; const TestName:
//kt //codex original -->                                   string; const AProvider: Int64; const Answers: string);
//kt //codex original --> var
//kt //codex original -->   i, R: integer;
//kt //codex original -->   Ans, tmp: string;
//kt //codex original -->
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'ORQQPXRM MENTAL HEALTH RESULTS';
//kt //codex original -->     Param[0].PType := literal;
//kt //codex original -->     Param[0].Value := DlgIEN;
//kt //codex original -->     Param[1].PType := list;
//kt //codex original -->     Param[1].Mult['"DFN"'] := Patient.DFN;
//kt //codex original -->     Param[1].Mult['"CODE"'] := TestName;
//kt //codex original -->     Param[1].Mult['"ADATE"'] := 'T';
//kt //codex original -->     Param[1].Mult['"STAFF"'] := IntToStr(AProvider);
//kt //codex original -->     R := 0;
//kt //codex original -->     tmp := '';
//kt //codex original -->     Ans := Answers;
//kt //codex original -->     repeat
//kt //codex original -->       tmp := copy(Ans,1,200);
//kt //codex original -->       delete(Ans,1,200);
//kt //codex original -->       inc(R);
//kt //codex original -->       Param[1].Mult['"R' + IntToStr(R) + '"'] := tmp;
//kt //codex original -->     until(Ans = '');
//kt //codex original -->     CallBroker;
//kt //codex original -->     AText := '';
//kt //codex original -->     for i := 0 to Results.Count-1 do
//kt //codex original -->     begin
//kt //codex original -->       tmp := Results[i];
//kt //codex original -->       if(Piece(tmp,U,1) = '7') then
//kt //codex original -->       begin
//kt //codex original -->         if(AText <> '') then
//kt //codex original -->         begin
//kt //codex original -->           if(copy(AText, length(AText), 1) = '.') then
//kt //codex original -->             AText := AText + ' ';
//kt //codex original -->           AText := AText + ' ';
//kt //codex original -->         end;
//kt //codex original -->         AText := AText + Trim(Piece(tmp, U, 2));
//kt //codex original -->       end;
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original --> end;
procedure MentalHealthTestResults(var AText: string; const DlgIEN: string; const TestName:
                                  string; const AProvider: Int64; const Answers: string); //kt //codex 11/27/26 -- begin mod --
var
  i, R: integer;
  Ans, tmp: string;
  RPCParam: TParamRecord;
  BrokerResults: TStringList;
begin
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    RPCParam.Mult['"DFN"'] := Patient.DFN;
    RPCParam.Mult['"CODE"'] := TestName;
    RPCParam.Mult['"ADATE"'] := 'T';
    RPCParam.Mult['"STAFF"'] := IntToStr(AProvider);
    R := 0;
    tmp := '';
    Ans := Answers;
    repeat
      tmp := Copy(Ans, 1, 200);
      Delete(Ans, 1, 200);
      Inc(R);
      RPCParam.Mult['"R' + IntToStr(R) + '"'] := tmp;
    until Ans = '';
    BrokerResults := TStringList.Create;
    try
      tCallV(BrokerResults, 'ORQQPXRM MENTAL HEALTH RESULTS', [DlgIEN, RPCParam]);
      AText := '';
      for i := 0 to BrokerResults.Count - 1 do begin
        tmp := BrokerResults[i];
        if Piece(tmp, U, 1) = '7' then begin
          if AText <> '' then begin
            if Copy(AText, Length(AText), 1) = '.' then begin
              AText := AText + ' ';
            end;
            AText := AText + ' ';
          end;
          AText := AText + Trim(Piece(tmp, U, 2));
        end;
      end;
    finally
      BrokerResults.Free;
    end;
  finally
    RPCParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure SaveMentalHealthTest(const TestName: string; ADate: TFMDateTime;
//kt //codex original -->                                const AProvider: Int64; const Answers: string);
//kt //codex original --> var
//kt //codex original -->   R: integer;
//kt //codex original -->   Ans, tmp: string;
//kt //codex original -->
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'ORQQPXRM MENTAL HEALTH SAVE';
//kt //codex original -->     Param[0].PType := list;
//kt //codex original -->     Param[0].Mult['"DFN"'] := Patient.DFN;
//kt //codex original -->     Param[0].Mult['"CODE"'] := TestName;
//kt //codex original -->     Param[0].Mult['"ADATE"'] := FloatToStr(ADate);
//kt //codex original -->     Param[0].Mult['"STAFF"'] := IntToStr(AProvider);
//kt //codex original -->     R := 0;
//kt //codex original -->     tmp := '';
//kt //codex original -->     Ans := Answers;
//kt //codex original -->     repeat
//kt //codex original -->       tmp := copy(Ans,1,200);
//kt //codex original -->       delete(Ans,1,200);
//kt //codex original -->       inc(R);
//kt //codex original -->       Param[0].Mult['"R' + IntToStr(R) + '"'] := tmp;
//kt //codex original -->     until(Ans = '');
//kt //codex original -->     CallBroker;
//kt //codex original -->   end;
//kt //codex original --> end;
procedure SaveMentalHealthTest(const TestName: string; ADate: TFMDateTime;
                               const AProvider: Int64; const Answers: string); //kt //codex 11/27/26 -- begin mod --
var
  R: integer;
  Ans, tmp: string;
  RPCParam: TParamRecord;
begin
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    RPCParam.Mult['"DFN"'] := Patient.DFN;
    RPCParam.Mult['"CODE"'] := TestName;
    RPCParam.Mult['"ADATE"'] := FloatToStr(ADate);
    RPCParam.Mult['"STAFF"'] := IntToStr(AProvider);
    R := 0;
    tmp := '';
    Ans := Answers;
    repeat
      tmp := Copy(Ans, 1, 200);
      Delete(Ans, 1, 200);
      Inc(R);
      RPCParam.Mult['"R' + IntToStr(R) + '"'] := tmp;
    until Ans = '';
    CallV('ORQQPXRM MENTAL HEALTH SAVE', [RPCParam]);
  finally
    RPCParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure SaveWomenHealthData(var WHData: TStringlist);
begin
  if assigned(WHData) then
  begin
  CallV('ORQQPXRM WOMEN HEALTH SAVE', [WHData]);
//  if RPCBrokerV.Results<>nil then
//  infoBox(RPCBrokerV.Results.Text,'Error in Saving WH Data',MB_OK);
  end;
end;

function CheckGECValue(const RemIEN: string; NoteIEN: integer): String;
var
ans,str,str1,title: string;
fin: boolean;
i,cnt: integer;

begin
  Result := sCallV('ORQQPXRM GEC DIALOG', [RemIEN, Patient.DFN, Encounter.VisitStr, NoteIEN]);
  if Piece(Result,U,1) <> '0' then
  begin
    if Piece(Result,U,5)='1' then
        begin
            if pos('~',Piece(Result,U,4))>0 then
               begin
               str:='';
               str1 := Piece(Result,U,4);
               cnt := DelimCount(str1, '~');
               for i:=1 to cnt+1 do
                   begin
                   if i = 1 then str := Piece(str1,'~',i);
                   if i > 1 then str :=str+CRLF+Piece(str1,'~',i);
                   end;
             end
             else str := Piece(Result,U,1);
        title := Piece(Result,U,3);
        fin := (InfoBox(str,title, MB_YESNO)=IDYES);
        if fin = true then ans := '1';
        if fin = false then ans := '0';
        CallV('ORQQPXRM GEC FINISHED?',[Patient.DFN,ans]);
        end;
   Result := Piece(Result, U,2);
   end
  else Result := '';
end;

procedure SaveMSTDataFromReminder(VDate, Sts, Prov, FType, FIEN, Res: string);
begin
  CallV('ORQQPXRM MST UPDATE', [Patient.DFN, VDate, Sts, Prov, FType, FIEN, Res]);
end;

function GetReminderFolders: string;
begin
  Result := sCallV('ORQQPX GET FOLDERS', []);
end;

procedure SetReminderFolders(const Value: string);
begin
  CallV('ORQQPX SET FOLDERS', [Value]);
end;

function GetDefLocations: TStrings;
begin
  if (User.DUZ <> uLastDefLocUser) then
  begin
    if(not assigned(uDefLocs)) then
      uDefLocs := TStringList.Create;
    tCallV(uDefLocs, 'ORQQPX GET DEF LOCATIONS', []);
    uLastDefLocUser := User.DUZ;
  end;
  Result := uDefLocs;
end;

function InsertRemTextAtCursor: boolean;
begin
  if uRemInsertAtCursor < 0 then
  begin
    Result := (sCallV('ORQQPX REM INSERT AT CURSOR', []) = '1');
    uRemInsertAtCursor := ord(Result);
  end
  else
    Result := Boolean(uRemInsertAtCursor);
end;

function NewRemCoverSheetListActive: boolean;
begin
  if uNewCoverSheetListActive < 0 then
  begin
    Result := (sCallV('ORQQPX NEW COVER SHEET ACTIVE', []) = '1');
    uNewCoverSheetListActive := ord(Result);
  end
  else
    Result := Boolean(uNewCoverSheetListActive);
end;

function CanEditAllRemCoverSheetLists: boolean;
begin
  if uCanEditAllCoverSheetLists < 0 then
  begin
    Result := HasMenuOptionAccess('PXRM CPRS CONFIGURATION');
    uCanEditAllCoverSheetLists := ord(Result);
  end
  else
    Result := Boolean(uCanEditAllCoverSheetLists);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function GetCoverSheetLevelData(ALevel, AClass: string): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORQQPX LVREMLST', [ALevel, AClass]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure GetCoverSheetLevelData(ALevel, AClass: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQPX LVREMLST', [ALevel, AClass]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure SetCoverSheetLevelData(ALevel, AClass: string; Data: TStrings);
//kt //codex original --> var
//kt //codex original -->   i: integer;
//kt //codex original -->
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'ORQQPX SAVELVL';
//kt //codex original -->     Param[0].PType := literal;
//kt //codex original -->     Param[0].Value := ALevel;
//kt //codex original -->     Param[1].PType := literal;
//kt //codex original -->     Param[1].Value := AClass;
//kt //codex original -->     Param[2].PType := list;
//kt //codex original -->     for i := 0 to Data.Count-1 do
//kt //codex original -->       Param[2].Mult[IntToStr(i+1)] := Data[i];
//kt //codex original -->     CallBroker;
//kt //codex original -->   end;
//kt //codex original --> end;
procedure SetCoverSheetLevelData(ALevel, AClass: string; Data: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  RPCParam: TParamRecord;
  i: Integer;
begin
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    for i := 0 to Data.Count - 1 do begin
      RPCParam.Mult[IntToStr(i + 1)] := Data[i];
    end;
    CallV('ORQQPX SAVELVL', [ALevel, AClass, RPCParam]);
  finally
    RPCParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function GetCategoryItems(CatIEN: integer): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('PXRM REMINDER CATEGORY', [CatIEN]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure GetCategoryItems(CatIEN: integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'PXRM REMINDER CATEGORY', [CatIEN]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function GetAllRemindersAndCategories: TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('PXRM REMINDERS AND CATEGORIES', []);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure GetAllRemindersAndCategories(Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'PXRM REMINDERS AND CATEGORIES', []);
end; //kt //codex 11/27/26 -- end mod --

function VerifyMentalHealthTestComplete(TestName, Answers: string): String;

var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->     CallV('ORQQPXRM MHV', [Patient.DFN, TestName, Answers]);
  //kt //codex original -->     if RPCBrokerV.Results[0]='2' then
  //kt //codex original -->       begin
  //kt //codex original -->         Result := '2'+ U;
  //kt //codex original -->         EXIT;
  //kt //codex original -->       end;
  //kt //codex original -->     if RPCBrokerV.Results[0] = '1' then
  //kt //codex original -->       begin
  //kt //codex original -->         Result := '1' + U;
  //kt //codex original -->         EXIT;
  //kt //codex original -->       end;
  //kt //codex original -->     if RPCBrokerV.Results[0] = '0' then
  //kt //codex original -->       begin
  //kt //codex original -->         Result := '0' + U + RPCBrokerV.Results[1];
  //kt //codex original -->         EXIT;
  //kt //codex original -->       end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORQQPXRM MHV', [Patient.DFN, TestName, Answers]);
    if BrokerResults[0]='2' then begin
        Result := '2'+ U;
        EXIT;
      end;
    if BrokerResults[0] = '1' then begin
        Result := '1' + U;
        EXIT;
      end;
    if BrokerResults[0] = '0' then begin
        Result := '0' + U + BrokerResults[1];
        EXIT;
      end;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

function MHDLLFound: boolean;
begin
  if MHDll.DllCheck = false then
     begin
       MHDll.DllCheck := True;
       MHDLL.DllFound := CheckforMHDll;
     end;
  Result := MHDLL.DllFound;
end;

function UsedMHDllRPC: boolean;
begin
  Result := sCallV('ORQQPXRM MHDLLDMS',[]) = '1';
end;

procedure PopulateMHdll;
begin
  if MHDll.DllCheck = false then
    begin
      MHDll.DllCheck := True;
      MHDll.DllFound := CheckforMHDll;
    end;
end;

procedure GetMHResultText(var AText: string; ResultsGroups, Scores: TStringList);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original --> i, j: integer;
//kt //codex original --> tmp, info: string;
//kt //codex original --> tempInfo: TStringList;
//kt //codex original --> begin
//kt //codex original -->  //AGP for some reason in some account passing two arrays in the RPC was
//kt //codex original -->  //not working had to convert back to the old method for the RPC for now
//kt //codex original -->  with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'ORQQPXRM MHDLL';
//kt //codex original -->     Param[0].PType := literal;
//kt //codex original -->     Param[0].Value := PATIENT.DFN;  //*DFN*
//kt //codex original -->     Param[1].PType := list;
//kt //codex original -->     j := 0;
//kt //codex original -->     for i := 0 to ResultsGroups.Count-1 do
//kt //codex original -->       begin
//kt //codex original -->         j := j + 1;
//kt //codex original -->         Param[1].Mult['"RESULTS",'+ InttoStr(j)]:=ResultsGroups.Strings[i];
//kt //codex original -->       end;
//kt //codex original -->     j := 0;
//kt //codex original -->     for i := 0 to Scores.Count-1 do
//kt //codex original -->       begin
//kt //codex original -->         j := j + 1;
//kt //codex original -->         Param[1].Mult['"SCORES",'+ InttoStr(j)]:=Scores.Strings[i];
//kt //codex original -->       end;
//kt //codex original -->   end;
//kt //codex original -->   CallBroker;
//kt //codex original -->   //CallV('ORQQPXRM MHDLL',[ResultsGroups, Scores, Patient.DFN]);
//kt //codex original -->   AText := '';
//kt //codex original -->   info := '';
//kt //codex original -->   for i := 0 to RPCBrokerV.Results.Count - 1 do
//kt //codex original -->     begin
//kt //codex original -->       tmp := RPCBrokerV.Results[i];
//kt //codex original -->       if pos('[INFOTEXT]',tmp)>0 then
//kt //codex original -->         begin
//kt //codex original -->            if info <> '' then info := info + ' ' + Copy(tmp,11,(Length(tmp)-1))
//kt //codex original -->            else info := Copy(tmp,11,(Length(tmp)-1));
//kt //codex original -->         end
//kt //codex original -->       else
//kt //codex original -->       begin
//kt //codex original -->         if(AText <> '') then
//kt //codex original -->         begin
//kt //codex original -->           if(copy(AText, length(AText), 1) = '.') then
//kt //codex original -->             AText := AText;
//kt //codex original -->           AText := AText + ' ';
//kt //codex original -->         end;
//kt //codex original -->         AText := AText + Trim(tmp);
//kt //codex original -->       end;
//kt //codex original -->   end;
//kt //codex original -->   if info <> '' then
//kt //codex original -->     begin
//kt //codex original -->       if pos(U, info) > 0 then
//kt //codex original -->         begin
//kt //codex original -->           tempInfo := TStringList.Create;
//kt //codex original -->           PiecestoList(info,'^',tempInfo);
//kt //codex original -->           info := '';
//kt //codex original -->           for i := 0 to tempInfo.Count -1 do
//kt //codex original -->             begin
//kt //codex original -->               if info = '' then info := tempInfo.Strings[i]
//kt //codex original -->               else info := info + CRLF + tempInfo.Strings[i];
//kt //codex original -->             end;
//kt //codex original -->         end;
//kt //codex original -->       InfoBox(info,'Attention Needed',MB_OK);
//kt //codex original -->     end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  i: Integer;
  Line, Info: string;
  InfoLines, BrokerResults: TStringList;
  ResultParam: TParamRecord;
begin
  BrokerResults := TStringList.Create;
  ResultParam := nil;
  try
    ResultParam := TParamRecord.Create(nil);
    // The server expects both groups in a single list.
    ResultParam.PType := list;
    for i := 0 to ResultsGroups.Count - 1 do begin
      ResultParam.Mult['"RESULTS",' + IntToStr(i + 1)] := ResultsGroups[i];
    end;
    for i := 0 to Scores.Count - 1 do begin
      ResultParam.Mult['"SCORES",' + IntToStr(i + 1)] := Scores[i];
    end;
    tCallV(BrokerResults, 'ORQQPXRM MHDLL', [Patient.DFN, ResultParam]);
    AText := '';
    Info := '';
    for i := 0 to BrokerResults.Count - 1 do begin
      Line := BrokerResults[i];
      if Pos('[INFOTEXT]', Line) > 0 then begin
        if Info <> '' then begin
          Info := Info + ' ';
        end;
        Info := Info + Copy(Line, 11, Length(Line) - 1);
      end else begin
        if AText <> '' then begin
          AText := AText + ' ';
        end;
        AText := AText + Trim(Line);
      end;
    end;
  finally
    ResultParam.Free;
    BrokerResults.Free;
  end;

  if Info <> '' then begin
    if Pos(U, Info) > 0 then begin
      InfoLines := TStringList.Create;
      try
        PiecesToList(Info, U, InfoLines);
        Info := '';
        for i := 0 to InfoLines.Count - 1 do begin
          if Info <> '' then begin
            Info := Info + CRLF;
          end;
          Info := Info + InfoLines[i];
        end;
      finally
        InfoLines.Free;
      end;
    end;
    InfoBox(Info, 'Attention Needed', MB_OK);
  end;
end; //kt //codex 11/27/26 -- end mod --
initialization

finalization
  FreeAndNil(uDefLocs);

end.
