unit rLabs;

interface

uses SysUtils, Classes, ORNet, ORFn,
      TRPCB  //kt 2/17
      ,Dialogs   //kt   4/20/17
      ;

type

  TLabPatchInstalled = record
    PatchInstalled: boolean;
    PatchChecked: boolean;
  end;


//kt //codex original --> function AtomicTests(const StartFrom: string; Direction: Integer): TStrings;
procedure AtomicTests(Dest: TStrings; const StartFrom: string; Direction: Integer); //kt //codex 11/27/26
//kt //codex original --> function Specimens(const StartFrom: string; Direction: Integer): TStrings;
procedure Specimens(Dest: TStrings; const StartFrom: string; Direction: Integer); //kt //codex 11/27/26
//kt //codex original --> function AllTests(const StartFrom: string; Direction: Integer): TStrings;
procedure AllTests(Dest: TStrings; const StartFrom: string; Direction: Integer); //kt //codex 11/27/26
//kt //codex original --> function ChemTest(const StartFrom: string; Direction: Integer): TStrings;
procedure ChemTest(Dest: TStrings; const StartFrom: string; Direction: Integer); //kt //codex 11/27/26
//kt //codex original --> function Users(const StartFrom: string; Direction: Integer): TStrings;
procedure Users(Dest: TStrings; const StartFrom: string; Direction: Integer); //kt //codex 11/27/26
//kt //codex original --> function TestGroups(user: int64): TStrings;
procedure TestGroups(Dest: TStrings; user: int64); //kt //codex 11/27/26
//kt //codex original --> function ATest(test: integer): TStrings;
procedure ATest(Dest: TStrings; test: integer); //kt //codex 11/27/26
//kt //codex original --> function ATestGroup(testgroup: Integer; user: int64): TStrings;
procedure ATestGroup(Dest: TStrings; testgroup: Integer; user: int64); //kt //codex 11/27/26
procedure UTGAdd(tests: TStrings);
procedure UTGReplace(tests: TStrings; testgroup: integer);
procedure UTGDelete(testgroup: integer);
procedure SpecimenDefaults(var blood, urine, serum, plasma: string);
procedure Cumulative(Dest: TStrings; const PatientDFN: string;
  daysback: integer; ADate1, ADate2: TFMDateTime; ARpc: string);
procedure RemoteLabCumulative(Dest: TStrings; const PatientDFN: string;
  daysback: integer; ADate1, ADate2: TFMDateTime; ASite, ARemoteRPC: String);
procedure Interim(Dest: TStrings; const PatientDFN: string; ADate1, ADate2: TFMDateTime; ARpc: string);  //*DFN*
procedure RemoteLabInterim(Dest: TStrings; const PatientDFN: string; ADate1,
  ADate2: TFMDateTime; ASite, ARemoteRPC: String);
procedure Micro(Dest: TStrings; const PatientDFN: string; ADate1,
  ADate2: TFMDateTime; ARpc: string);  //*DFN*
procedure RemoteLabMicro(Dest: TStrings; const PatientDFN: string; ADate1,
  ADate2: TFMDateTime; ASite, ARemoteRPC: String);
//kt //codex original --> function InterimSelect(const PatientDFN: string; ADate1, ADate2: TFMDateTime;
//kt //codex original -->   tests: TStrings): TStrings;  //*DFN*
procedure InterimSelect(Dest: TStrings; const PatientDFN: string; ADate1, ADate2: TFMDateTime; tests: TStrings); //kt //codex 11/27/26
//kt //codex original --> function InterimGrid(const PatientDFN: string; ADate1: TFMDateTime;
//kt //codex original -->   direction, format: integer): TStrings;  //*DFN*
procedure InterimGrid(Dest: TStrings; const PatientDFN: string; ADate1: TFMDateTime; direction, format: integer); //kt //codex 11/27/26
//kt //codex original --> function Worksheet(const PatientDFN: string; ADate1, ADate2: TFMDateTime;
//kt //codex original -->   spec: string; tests: TStrings): TStrings;  //*DFN*
procedure Worksheet(Dest: TStrings; const PatientDFN: string; ADate1, ADate2: TFMDateTime; spec: string; tests: TStrings); //kt //codex 11/27/26
procedure Reports(Dest: TStrings; const PatientDFN: string; reportid, hstype,
  ADate, section: string; Adate1, Adate2: TFMDateTime; ARpc: string);  //*DFN*
procedure RemoteLabReports(Dest: TStrings; const PatientDFN: string; reportid, hstype,
  ADate, section: string; Adate1, Adate2: TFMDateTime; ASite, ARemoteRPC: String);
procedure RemoteLab(Dest: TStrings; const PatientDFN: string; reportid, hstype,
  ADate, section: string; Adate1, Adate2: TFMDateTime; ASite, ARemoteRPC: String);
procedure GetNewestOldest(const PatientDFN: string; var newest, oldest: string);  //*DFN*
//kt //codex original --> function GetChart(const PatientDFN: string; ADate1, ADate2: TFMDateTime;
//kt //codex original -->   spec, test: string): TStrings;  //*DFN*
procedure GetChart(Dest: TStrings; const PatientDFN: string; ADate1, ADate2: TFMDateTime; spec, test: string); //kt //codex 11/27/26
procedure PrintLabsToDevice(AReport: string; ADaysBack: Integer;
  const PatientDFN, ADevice: string; ATests: TStrings;
  var ErrMsg: string; ADate1, ADate2: TFMDateTime; ARemoteSiteID, ARemoteQuery: string);
//kt //codex original --> function GetFormattedLabReport(AReport: string; ADaysBack: Integer; const PatientDFN: string;
//kt //codex original -->   ATests: TStrings; ADate1, ADate2: TFMDateTime; ARemoteSiteID, ARemoteQuery: string): TStrings;
procedure GetFormattedLabReport(AReport: String; ADaysBack: Integer;
  const PatientDFN: string; ATests: TStrings; ADate1, ADate2: TFMDateTime;
  ARemoteSiteID, ARemoteQuery: string; Dest: TObject); //kt //codex 11/27/26
//kt //codex original --> function TestInfo(Test: String): TStrings;
procedure TestInfo(Dest: TStrings; Test: String); //kt //codex 11/27/26
function LabPatchInstalled: boolean;
function GetLabGridColor(DFN,Date,User:string; var DateSeen:string):integer; //kt  added 4/20/17

function TMGSendLabAlert(Recipients : TStringList; Info1 : string; Info2 : string = ''; Level : string = '') : string;  ////kt 2/17
function TMGHasLabReport(DFN,DisplayDate:string):boolean;  //kt 10/23/20
function TMGHasHL7Report(DFN,DisplayDate:string):boolean;  //kt 3/28/22
function TMGHasLinkedOrder(DFN,DisplayDate:string):string;  //kt 3/28/22
///

implementation

uses rCore, uCore, graphics, rMisc
     ,uTMGOptions;    //kt   4/20/17

const
  PSI_05_118 = 'LR*5.2*364';
var
  uLabPatchInstalled: TLabPatchInstalled;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function AtomicTests(const StartFrom: string; Direction: Integer): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWLRR ATOMICS', [StartFrom, Direction]);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure AtomicTests(Dest: TStrings; const StartFrom: string; Direction: Integer); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWLRR ATOMICS', [StartFrom, Direction]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function Specimens(const StartFrom: string; Direction: Integer): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWLRR SPEC', [StartFrom, Direction]);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure Specimens(Dest: TStrings; const StartFrom: string; Direction: Integer); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWLRR SPEC', [StartFrom, Direction]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function AllTests(const StartFrom: string; Direction: Integer): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWLRR ALLTESTS', [StartFrom, Direction]);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure AllTests(Dest: TStrings; const StartFrom: string; Direction: Integer); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWLRR ALLTESTS', [StartFrom, Direction]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ChemTest(const StartFrom: string; Direction: Integer): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWLRR CHEMTEST', [StartFrom, Direction]);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure ChemTest(Dest: TStrings; const StartFrom: string; Direction: Integer); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWLRR CHEMTEST', [StartFrom, Direction]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function Users(const StartFrom: string; Direction: Integer): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWLRR USERS', [StartFrom, Direction]);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure Users(Dest: TStrings; const StartFrom: string; Direction: Integer); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWLRR USERS', [StartFrom, Direction]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function TestGroups(user: int64): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWLRR TG', [user]);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure TestGroups(Dest: TStrings; user: int64); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWLRR TG', [user]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ATest(test: integer): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWLRR ATESTS', [test]);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure ATest(Dest: TStrings; test: integer); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWLRR ATESTS', [test]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ATestGroup(testgroup: Integer; user: int64): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWLRR ATG', [testgroup, user]);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure ATestGroup(Dest: TStrings; testgroup: Integer; user: int64); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWLRR ATG', [testgroup, user]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure UTGAdd(tests: TStrings);
begin
  CallV('ORWLRR UTGA', [tests]);
end;

procedure UTGReplace(tests: TStrings; testgroup: integer);
begin
  CallV('ORWLRR UTGR', [tests, testgroup]);
end;

procedure UTGDelete(testgroup: integer);
begin
  CallV('ORWLRR UTGD', [testgroup]);
end;

procedure SpecimenDefaults(var blood, urine, serum, plasma: string);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWLRR PARAM', [nil]);
  //kt //codex original -->   blood := Piece(RPCBrokerV.Results[0], '^', 1);
  //kt //codex original -->   urine := Piece(RPCBrokerV.Results[0], '^', 2);
  //kt //codex original -->   serum := Piece(RPCBrokerV.Results[0], '^', 3);
  //kt //codex original -->   plasma := Piece(RPCBrokerV.Results[0], '^', 4);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWLRR PARAM', [nil]);
    blood := Piece(BrokerResults[0], '^', 1);
    urine := Piece(BrokerResults[0], '^', 2);
    serum := Piece(BrokerResults[0], '^', 3);
    plasma := Piece(BrokerResults[0], '^', 4);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure Cumulative(Dest: TStrings; const PatientDFN: string; daysback: integer; ADate1, ADate2: TFMDateTime; ARpc: string);  //*DFN*
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  if Length(ARpc) > 0 then
    begin
      //kt //codex original --> CallV(ARpc, [PatientDFN, daysback, ADate1, ADate2]);
      //kt //codex original --> QuickCopy(RPCBrokerV.Results,Dest);
      BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
      try
        tCallV(BrokerResults, ARpc, [PatientDFN, daysback, ADate1, ADate2]);
        QuickCopy(BrokerResults,Dest);
      finally
        BrokerResults.Free;
      end; //kt //codex 11/27/26 -- end mod --
    end
  else
    begin
      Dest.Add('RPC is missing from report definition (file 101.24).');
      Dest.Add('Please contact Technical Support.');
    end;
end;

procedure RemoteLabCumulative(Dest: TStrings; const PatientDFN: string;
  daysback: integer; ADate1, ADate2: TFMDateTime; ASite, ARemoteRPC: String);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('XWB REMOTE RPC', [ASite, ARemoteRPC, 0, PatientDFN, daysback, Adate1, Adate2]);
  //kt //codex original --> QuickCopy(RPCBrokerV.Results,Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'XWB REMOTE RPC', [ASite, ARemoteRPC, 0, PatientDFN, daysback, Adate1, Adate2]);
    QuickCopy(BrokerResults,Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure Interim(Dest: TStrings; const PatientDFN: string; ADate1, ADate2: TFMDateTime; ARpc: string);  //*DFN*
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  if Length(ARpc) > 0 then
    begin
      //kt //codex original --> CallV(ARpc, [PatientDFN, ADate1, ADate2]);
      //kt //codex original --> QuickCopy(RPCBrokerV.Results,Dest);
      BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
      try
        tCallV(BrokerResults, ARpc, [PatientDFN, ADate1, ADate2]);
        QuickCopy(BrokerResults,Dest);
      finally
        BrokerResults.Free;
      end; //kt //codex 11/27/26 -- end mod --
    end
  else
    begin
      Dest.Add('RPC is missing from report definition (file 101.24).');
      Dest.Add('Please contact Technical Support.');
    end;
end;

procedure RemoteLabInterim(Dest: TStrings; const PatientDFN: string; ADate1,
  ADate2: TFMDateTime; ASite, ARemoteRPC: String);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('XWB REMOTE RPC',[ASite, ARemoteRPC, 0, PatientDFN, Adate1, Adate2]);
  //kt //codex original --> QuickCopy(RPCBrokerV.Results,Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'XWB REMOTE RPC',[ASite, ARemoteRPC, 0, PatientDFN, Adate1, Adate2]);
    QuickCopy(BrokerResults,Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure Micro(Dest: TStrings; const PatientDFN: string; ADate1, ADate2: TFMDateTime; ARpc: string);  //*DFN*
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  if Length(ARpc) > 0 then
    begin
      //kt //codex original --> CallV(ARpc, [PatientDFN, ADate1, ADate2]);
      //kt //codex original --> QuickCopy(RPCBrokerV.Results,Dest);
      BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
      try
        tCallV(BrokerResults, ARpc, [PatientDFN, ADate1, ADate2]);
        QuickCopy(BrokerResults,Dest);
      finally
        BrokerResults.Free;
      end; //kt //codex 11/27/26 -- end mod --
    end
  else
    begin
      Dest.Add('RPC is missing from report definition (file 101.24).');
      Dest.Add('Please contact Technical Support.');
    end;
end;

procedure RemoteLabMicro(Dest: TStrings; const PatientDFN: string; ADate1,
  ADate2: TFMDateTime; ASite, ARemoteRPC: String);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('XWB REMOTE RPC',[ASite, ARemoteRPC, 0, PatientDFN, Adate1, Adate2]);
  //kt //codex original --> QuickCopy(RPCBrokerV.Results,Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'XWB REMOTE RPC',[ASite, ARemoteRPC, 0, PatientDFN, Adate1, Adate2]);
    QuickCopy(BrokerResults,Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function InterimSelect(const PatientDFN: string; ADate1, ADate2: TFMDateTime; tests: TStrings): TStrings;  //*DFN*
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWLRR INTERIMS', [PatientDFN, ADate1, ADate2, tests]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure InterimSelect(Dest: TStrings; const PatientDFN: string; ADate1, ADate2: TFMDateTime; tests: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWLRR INTERIMS', [PatientDFN, ADate1, ADate2, tests]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function InterimGrid(const PatientDFN: string; ADate1: TFMDateTime; direction, format: integer): TStrings;  //*DFN*
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWLRR INTERIMG', [PatientDFN, ADate1, direction, format]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure InterimGrid(Dest: TStrings; const PatientDFN: string; ADate1: TFMDateTime; direction, format: integer); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWLRR INTERIMG', [PatientDFN, ADate1, direction, format]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function TMGSendLabAlert(Recipients : TStringList; Info1 : string; Info2 : string = ''; Level : string = '') : string;
//kt //codex original --> //kt added 2/17
//kt //codex original --> //Expected format:
//kt //codex original --> //    -- Recipients.Strings[i] = '<IEN200>'
//kt //codex original --> //    -- Info1:  PatientDFN^LabDate^[Node]'   <-- level and node are optional
//kt //codex original --> //                   PatientDFN = IEN2
//kt //codex original --> //                   LabDate is type TFMDateTime, converted to string
//kt //codex original --> //                   Level: Optional.  Default=1.  1->normal 2->abnormal, 3->Critical
//kt //codex original --> //                   Node:  Optional.  Default is "CH".  Should be "CH" or "MI" only.
//kt //codex original --> //    -- Info2:  Not used here.
//kt //codex original --> //Result:  1^OK or -1^Error Message
//kt //codex original --> //Note: this is similar to rLabs.TMGSendImagingAlert
//kt //codex original --> var i : integer;
//kt //codex original -->     Recip : string;
//kt //codex original --> begin
//kt //codex original -->   //RPC NAME -- 'TMG CPRS LAB ALERT' --> RPCALERT^TMGLRWU2(OUT,RECIP,DFN,IDT,LEVEL,NODE)
//kt //codex original -->   with RPCBrokerV do begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'TMG CPRS LAB ALERT';
//kt //codex original -->     Param[0].PType := list;
//kt //codex original -->     Param[0].Value :='';
//kt //codex original -->     for i := 0 to Recipients.Count-1 do begin
//kt //codex original -->       Recip := Recipients.Strings[i];
//kt //codex original -->       Param[0].Mult[Recip] := '';
//kt //codex original -->     end;
//kt //codex original -->     Param[1].PType := literal;
//kt //codex original -->     Param[1].Value := piece(Info1,'^',1);  //PatientDFN;
//kt //codex original -->     Param[2].PType := literal;
//kt //codex original -->     Param[2].Value := piece(Info1,'^',2);  //LabDate;
//kt //codex original -->     Param[3].PType := literal;
//kt //codex original -->     Param[3].Value := Level;               //Level;
//kt //codex original -->     Param[4].PType := literal;
//kt //codex original -->     Param[4].Value := piece(Info1,'^',3);  //Node;
//kt //codex original -->     CallBroker;
//kt //codex original -->     if RPCBrokerV.Results.Count > 0 then begin
//kt //codex original -->       Result := RPCBrokerV.Results.Strings[0];
//kt //codex original -->     end else begin
//kt //codex original -->       Result := '-1^No result returned';
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original --> end;
function TMGSendLabAlert(Recipients : TStringList; Info1 : string; Info2 : string = ''; Level : string = '') : string; //kt //codex 11/27/26 -- begin mod --
//kt added 2/17
//Expected format:
//    -- Recipients.Strings[i] = '<IEN200>'
//    -- Info1:  PatientDFN^LabDate^[Node]'   <-- level and node are optional
//                   PatientDFN = IEN2
//                   LabDate is type TFMDateTime, converted to string
//                   Level: Optional.  Default=1.  1->normal 2->abnormal, 3->Critical
//                   Node:  Optional.  Default is "CH".  Should be "CH" or "MI" only.
//    -- Info2:  Not used here.
//Result:  1^OK or -1^Error Message
//Note: this is similar to rLabs.TMGSendImagingAlert
var
  i: Integer;
  RPCParam: TParamRecord;
  BrokerResults: TStringList;
begin
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    for i := 0 to Recipients.Count - 1 do begin
      RPCParam.Mult[Recipients[i]] := '';
    end;
    BrokerResults := TStringList.Create;
    try
      tCallV(BrokerResults, 'TMG CPRS LAB ALERT', [RPCParam, Piece(Info1, '^', 1), Piece(Info1, '^', 2), Level, Piece(Info1, '^', 3)]);
      if BrokerResults.Count > 0 then begin
        Result := BrokerResults[0];
      end else begin
        Result := '-1^No result returned';
      end;
    finally
      BrokerResults.Free;
    end;
  finally
    RPCParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function TMGHasLabReport(DFN,DisplayDate:string):boolean;  //kt 10/23/20
var Results:TStringList;
    (* SDT:integer; *)
begin
  Results := TStringList.create();
  //SDT := strtoint(piece(DisplayDate,'.',1))-1;  //Back up a day
  tCallV(Results,'TMG CPRS LAB PDF LIST',[DFN,piece(DisplayDate,'.',1)+'.0001',piece(DisplayDate,'.',1)+'.9999']);
  result := (Results.Count>1);  //the [0] is "1^OK" etc.
  Results.Free;
end;

function TMGHasHL7Report(DFN,DisplayDate:string):boolean;  //kt 3/28/22
var Results:TStringList;
    (* SDT:integer; *)
begin
  Results := TStringList.create();
  //SDT := strtoint(piece(DisplayDate,'.',1))-1;  //Back up a day
  tCallV(Results,'TMG CPRS LAB HL7 LIST',[DFN,piece(DisplayDate,'.',1)+'.0001',piece(DisplayDate,'.',1)+'.9999',1]);
  result := (Results.Count>1);  //the [0] is "1^OK" etc.
  Results.Free;
end;

function TMGHasLinkedOrder(DFN,DisplayDate:string):string;  //kt 3/28/22
(* SDT:integer; *)
begin
  //SDT := strtoint(piece(DisplayDate,'.',1))-1;  //Back up a day
  result := sCallV('TMG CPRS LAB ORDER LINK',[DFN,piece(DisplayDate,'.',1)+'.0001',piece(DisplayDate,'.',1)+'.9999']);
end;


//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function Worksheet(const PatientDFN: string; ADate1, ADate2: TFMDateTime; spec: string; tests: TStrings): TStrings;  //*DFN*
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWLRR GRID', [PatientDFN, ADate1, ADate2, spec, tests]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure Worksheet(Dest: TStrings; const PatientDFN: string; ADate1, ADate2: TFMDateTime; spec: string; tests: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWLRR GRID', [PatientDFN, ADate1, ADate2, spec, tests]);
end; //kt //codex 11/27/26 -- end mod --

procedure Reports(Dest: TStrings; const PatientDFN: string; reportid, hstype, ADate, section: string; Adate1, Adate2: TFMDateTime; ARpc: string);  //*DFN*
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  if Length(ARpc) > 0 then
    begin
      //kt //codex original --> CallV(ARpc, [PatientDFN, reportid, hstype, ADate, section, Adate2, Adate1]);
      //kt //codex original --> QuickCopy(RPCBrokerV.Results,Dest);
      BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
      try
        tCallV(BrokerResults, ARpc, [PatientDFN, reportid, hstype, ADate, section, Adate2, Adate1]);
        QuickCopy(BrokerResults,Dest);
      finally
        BrokerResults.Free;
      end; //kt //codex 11/27/26 -- end mod --
    end
  else
    begin
      Dest.Add('RPC is missing from report definition (file 101.24).');
      Dest.Add('Please contact Technical Support.');
    end;
end;

procedure RemoteLabReports(Dest: TStrings; const PatientDFN: string; reportid, hstype,
  ADate, section: string; Adate1, Adate2: TFMDateTime; ASite, ARemoteRPC: String);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('XWB REMOTE RPC',[ASite, ARemoteRPC, 0, PatientDFN,
  //kt //codex original --> reportid + ';1', hstype, ADate, section, Adate2, Adate1]);
  //kt //codex original --> QuickCopy(RPCBrokerV.Results,Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'XWB REMOTE RPC',[ASite, ARemoteRPC, 0, PatientDFN,
        reportid + ';1', hstype, ADate, section, Adate2, Adate1]);
    QuickCopy(BrokerResults,Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure RemoteLab(Dest: TStrings; const PatientDFN: string; reportid, hstype,
  ADate, section: string; Adate1, Adate2: TFMDateTime; ASite, ARemoteRPC: String);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('XWB REMOTE RPC',[ASite, ARemoteRPC, 0, PatientDFN,
  //kt //codex original --> reportid + ';1', hstype, ADate, section, Adate2, Adate1]);
  //kt //codex original --> QuickCopy(RPCBrokerV.Results,Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'XWB REMOTE RPC',[ASite, ARemoteRPC, 0, PatientDFN,
        reportid + ';1', hstype, ADate, section, Adate2, Adate1]);
    QuickCopy(BrokerResults,Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure GetNewestOldest(const PatientDFN: string; var newest, oldest: string);  //*DFN*
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWLRR NEWOLD', [PatientDFN]);
  //kt //codex original -->   newest := Piece(RPCBrokerV.Results[0], '^', 1);
  //kt //codex original -->   oldest := Piece(RPCBrokerV.Results[0], '^', 2);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWLRR NEWOLD', [PatientDFN]);
    newest := Piece(BrokerResults[0], '^', 1);
    oldest := Piece(BrokerResults[0], '^', 2);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function GetChart(const PatientDFN: string; ADate1, ADate2: TFMDateTime; spec, test: string): TStrings;  //*DFN*
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWLRR CHART', [PatientDFN, ADate1, ADate2, spec, test]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure GetChart(Dest: TStrings; const PatientDFN: string; ADate1, ADate2: TFMDateTime; spec, test: string); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWLRR CHART', [PatientDFN, ADate1, ADate2, spec, test]);
end; //kt //codex 11/27/26 -- end mod --

procedure PrintLabsToDevice(AReport: string; ADaysBack: Integer;
 const PatientDFN, ADevice: string; ATests: TStrings; var ErrMsg: string;
 ADate1, ADate2: TFMDateTime; ARemoteSiteID, ARemoteQuery: string);
{ prints a report on the selected device }
var
  j: integer;
  RemoteHandle,Report: string;
  aHandles: TStringlist;
begin
  aHandles := TStringList.Create;
  if Length(ARemoteSiteID) > 0 then
    begin
      RemoteHandle := '';
      for j := 0 to RemoteReports.Count - 1 do
        begin
          Report := TRemoteReport(RemoteReports.ReportList.Items[j]).Report;
          if Report = ARemoteQuery then
            begin
              RemoteHandle := TRemoteReport(RemoteReports.ReportList.Items[j]).Handle
                + '^' + Pieces(Report,'^',9,10);
              break;
            end;
        end;
      if Length(RemoteHandle) > 1 then
        with RemoteSites.SiteList do
            aHandles.Add(ARemoteSiteID + '^' + RemoteHandle);
    end;
  if aHandles.Count > 0 then
    begin
      ErrMsg := sCallV('ORWRP PRINT LAB REMOTE',[ADevice, PatientDFN, AReport, aHandles]);
      if Piece(ErrMsg, U, 1) = '0' then ErrMsg := '' else ErrMsg := Piece(ErrMsg, U, 2);
    end
  else
    begin
      ErrMsg := sCallV('ORWRP PRINT LAB REPORTS',[ADevice, PatientDFN, AReport,
        ADaysBack, ATests, ADate2, ADate1]);
      if Piece(ErrMsg, U, 1) = '0' then ErrMsg := '' else ErrMsg := Piece(ErrMsg, U, 2);
    end;
  aHandles.Clear;
  aHandles.Free;
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function GetFormattedLabReport(AReport: String; ADaysBack: Integer;
//kt //codex original -->   const PatientDFN: string; ATests: TStrings; ADate1, ADate2: TFMDateTime;
//kt //codex original -->   ARemoteSiteID, ARemoteQuery: string): TStrings;
//kt //codex original --> { prints a report on the selected Windows device }
//kt //codex original --> var
//kt //codex original -->   j: integer;
//kt //codex original -->   RemoteHandle,Report: string;
//kt //codex original -->   aHandles: TStringlist;
//kt //codex original --> begin
//kt //codex original -->   aHandles := TStringList.Create;
//kt //codex original -->   if Length(ARemoteSiteID) > 0 then
//kt //codex original -->     begin
//kt //codex original -->       RemoteHandle := '';
//kt //codex original -->       for j := 0 to RemoteReports.Count - 1 do
//kt //codex original -->         begin
//kt //codex original -->           Report := TRemoteReport(RemoteReports.ReportList.Items[j]).Report;
//kt //codex original -->           if Report = ARemoteQuery then
//kt //codex original -->             begin
//kt //codex original -->               RemoteHandle := TRemoteReport(RemoteReports.ReportList.Items[j]).Handle
//kt //codex original -->                 + '^' + Pieces(Report,'^',9,10);
//kt //codex original -->               break;
//kt //codex original -->             end;
//kt //codex original -->         end;
//kt //codex original -->       if Length(RemoteHandle) > 1 then
//kt //codex original -->         with RemoteSites.SiteList do
//kt //codex original -->             aHandles.Add(ARemoteSiteID + '^' + RemoteHandle);
//kt //codex original -->     end;
//kt //codex original -->   if aHandles.Count > 0 then
//kt //codex original -->     begin
//kt //codex original -->       CallV('ORWRP PRINT WINDOWS LAB REMOTE',[PatientDFN, AReport, aHandles]);
//kt //codex original -->       Result := RPCBrokerV.Results;
//kt //codex original -->     end
//kt //codex original -->   else
//kt //codex original -->     begin
//kt //codex original -->       CallV('ORWRP WINPRINT LAB REPORTS',[PatientDFN, AReport, ADaysBack, ATests,
//kt //codex original -->         ADate2, ADate1]);
//kt //codex original -->       Result := RPCBrokerV.Results;
//kt //codex original -->     end;
//kt //codex original -->   aHandles.Clear;
//kt //codex original -->   aHandles.Free;
//kt //codex original --> end;
procedure GetFormattedLabReport(AReport: String; ADaysBack: Integer;
  const PatientDFN: string; ATests: TStrings; ADate1, ADate2: TFMDateTime;
  ARemoteSiteID, ARemoteQuery: string; Dest: TObject); //kt //codex 11/27/26 -- begin mod --
{ prints a report on the selected Windows device }
var
  j: integer;
  RemoteHandle,Report: string;
  aHandles: TStringlist;
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    aHandles := TStringList.Create;
    try
      if Length(ARemoteSiteID) > 0 then begin
          RemoteHandle := '';
          for j := 0 to RemoteReports.Count - 1 do begin
              Report := TRemoteReport(RemoteReports.ReportList.Items[j]).Report;
              if Report = ARemoteQuery then begin
                  RemoteHandle := TRemoteReport(RemoteReports.ReportList.Items[j]).Handle
                    + '^' + Pieces(Report,'^',9,10);
                  break;
                end;
            end;
          if Length(RemoteHandle) > 1 then
            with RemoteSites.SiteList do
                aHandles.Add(ARemoteSiteID + '^' + RemoteHandle);
        end;
      if aHandles.Count > 0 then begin
          tCallV(BrokerResults, 'ORWRP PRINT WINDOWS LAB REMOTE',[PatientDFN, AReport, aHandles]);
        end else begin
          tCallV(BrokerResults, 'ORWRP WINPRINT LAB REPORTS',[PatientDFN, AReport, ADaysBack, ATests,
            ADate2, ADate1]);
        end;
    finally
      aHandles.Free;
    end;
    QuickCopy(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function TestInfo(Test: String): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWLRR INFO',[Test]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure TestInfo(Dest: TStrings; Test: String); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWLRR INFO',[Test]);
end; //kt //codex 11/27/26 -- end mod --

function LabPatchInstalled: boolean;
begin
  with uLabPatchInstalled do
    if not PatchChecked then
      begin
        PatchInstalled := ServerHasPatch(PSI_05_118);
        PatchChecked := True;
      end;
  Result := uLabPatchInstalled.PatchInstalled;
end;

function GetLabGridColor(DFN,Date,User:string; var DateSeen:string):integer; //kt  added 4/20/17
var
  RPCResult:string;
  color:string;
begin
  DateSeen := '';
  RPCResult := sCallV('TMG CPRS LABS SEEN',[DFN,Date,User]);
  if piece(RPCResult,'^',1)='1' then begin
    color := uTMGOptions.ReadString('color for seen lab results','$F0FBFF');   //seen
    DateSeen := piece(RPCResult,'^',2);
  end else begin
    color := uTMGOptions.ReadString('color for unseen lab results','$C0C0C0');   //unseen
    if piece(RPCResult,'^',2)<>'ENTRY CREATED' then showmessage(piece(RPCResult,'^',2))
    else DateSeen := 'Previously unreviewed';
  end;
  result := TColor(StringToColor(color));
end;

end.
