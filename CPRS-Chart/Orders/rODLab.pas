unit rODLab;

interface

uses SysUtils, Classes, ORNet, ORFn, rCore, uCore, TRPCB, dialogs ;

     { Laboratory Ordering Calls }
//kt //codex original --> function  ODForLab(Location: integer; Division: integer = 0): TStrings;
procedure ODForLab(Dest: TStrings; Location: integer; Division: integer = 0); //kt //codex 11/27/26
procedure LoadLabTestData(LoadData: TStringList; LabTestIEN: string) ;
procedure LoadSamples(LoadList: TStringList) ;
procedure LoadSpecimens(SpecimenList: TStringList) ;
//kt //codex original --> function  SubsetOfSpecimens(const StartFrom: string; Direction: Integer): TStrings;
procedure SubsetOfSpecimens(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26
function  CalcStopDate(Text: string): string ;
function  MaxDays(Location, Schedule: integer): integer;
function  IsLabCollectTime(ADateTime: TFMDateTime; Location: integer): boolean;
//kt //codex original --> function  ImmediateCollectTimes: TStrings;
procedure ImmediateCollectTimes(Dest: TStrings); //kt //codex 11/27/26
function  LabCollectFutureDays(Location: integer; Division: integer = 0): integer;
function  GetDefaultImmCollTime: TFMDateTime;
function  ValidImmCollTime(CollTime: TFMDateTime): string;
//kt //codex original --> function  GetOneCollSamp(LRFSAMP: integer): TStrings;
procedure GetOneCollSamp(LRFSAMP: integer; Dest: TStrings); //kt //codex 11/27/26
function  GetOneSpecimen(LRFSPEC: integer): string;
procedure GetLabTimesForDate(Dest: TStrings; LabDate: TFMDateTime; Location: integer);
function  GetLastCollectionTime: string;
procedure GetPatientBBInfo(Dest: TStrings; PatientID: string; Loc: integer);
procedure ListForQuickOrders(var AListIEN, ACount: Integer; const DGrpNm: string);
procedure SubsetOfQuickOrders(Dest: TStringList; AListIEN, First, Last: Integer);
procedure GetPatientBloodResults(Dest: TStrings; PatientID: string; ATests: TStringList);
procedure GetPatientBloodResultsRaw(Dest: TStrings; PatientID: string; ATests: TStringList);
function  StatAllowed(PatientID: string): boolean;
function  RemoveCollTimeDefault: boolean;
function  GetDiagnosticPanelLocation: boolean;
procedure GetBloodComponents(Dest: TStrings);
procedure GetDiagnosticTests(Dest: TStrings);
function  NursAdminSuppress: boolean;
function  GetSubtype(TestName: string): string;
function  TNSDaysBack: integer;
procedure CheckForChangeFromLCtoWCOnAccept(Dest: TStrings; ALocation: integer; AStartDate, ACollType, ASchedule, ADuration: string);
procedure CheckForChangeFromLCtoWCOnRelease(Dest: TStrings; ALocation: integer; OrderList: TStringList);
function  GetLCtoWCInstructions(Alocation: integer): string;
procedure FormatLCtoWCDisplayTextOnAccept(InputList, OutputList: TStrings);
procedure FormatLCtoWCDisplayTextOnRelease(InputList, OutputList: TStrings);

const
  TX0 = 'The following Lab orders will be changed to Ward Collect:';
  TX2 = 'Order Date' + #9 +#9 + 'Reason Changed to Ward Collect';
  TX5 = 'Please contact the ward staff to insure the specimen is collected.';
  TX6 = 'You can print this screen for reference.';
  TX_BLANK = '';

implementation

uses  rODBase;

procedure GetBloodComponents(Dest: TStrings);
begin
  tCallV(Dest, 'ORWDXVB COMPORD', []);
end;

procedure GetDiagnosticTests(Dest: TStrings);
begin
  tCallV(Dest, 'ORWDXVB3 DIAGORD', []);
end;

function NursAdminSuppress: boolean;
begin
  Result := (StrToInt(sCallV('ORWDXVB NURSADMN',[nil])) < 1);
end;

function  StatAllowed(PatientID: string): boolean;
begin
  Result := (StrToInt(sCallV('ORWDXVB STATALOW',[PatientID])) > 0);
end;

function  RemoveCollTimeDefault: boolean;
begin
  Result := (StrToInt(sCallV('ORWDXVB3 COLLTIM',[nil])) > 0);
end;

function  GetDiagnosticPanelLocation: boolean;
begin
  Result := (StrToInt(sCallV('ORWDXVB3 SWPANEL',[nil])) > 0);
end;

procedure GetPatientBloodResultsRaw(Dest: TStrings; PatientID: string; ATests: TStringList);
begin
  tCallV(Dest, 'ORWDXVB RAW', [PatientID, ATests]);
end;

procedure GetPatientBloodResults(Dest: TStrings; PatientID: string; ATests: TStringList);
begin
  tCallV(Dest, 'ORWDXVB RESULTS', [PatientID, ATests]);
end;

procedure GetPatientBBInfo(Dest: TStrings; PatientID: string; Loc: integer);
begin
  tCallV(Dest, 'ORWDXVB GETALL', [PatientID, Loc]);
end;

function GetSubtype(TestName: string): string;
begin
  Result := sCallV('ORWDXVB SUBCHK', [TestName]);
end;

function TNSDaysBack: integer;
begin
  Result := StrToIntDef(sCallV('ORWDXVB VBTNS', [nil]),3);
end;

procedure ListForQuickOrders(var AListIEN, ACount: Integer; const DGrpNm: string);
var
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original --> CallV('ORWUL QV4DG', [DGrpNm]);
  //kt //codex original --> AListIEN := StrToIntDef(Piece(RPCBrokerV.Results[0], U, 1), 0);
  //kt //codex original --> ACount := StrToIntDef(Piece(RPCBrokerV.Results[0], U, 2), 0);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWUL QV4DG', [DGrpNm]);
    AListIEN := StrToIntDef(Piece(BrokerResults[0], U, 1), 0);
    ACount := StrToIntDef(Piece(BrokerResults[0], U, 2), 0);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure SubsetOfQuickOrders(Dest: TStringList; AListIEN, First, Last: Integer);
var
  i: Integer;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
 //kt //codex 11/27/26 -- prior code below --
 //kt //codex original --> CallV('ORWUL QVSUB', [AListIEN,'','']);
 //kt //codex original --> for i := 0 to RPCBrokerV.Results.Count -1 do
 //kt //codex original -->   Dest.Add(RPCBrokerV.Results[i]);
 BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
 try
   tCallV(BrokerResults, 'ORWUL QVSUB', [AListIEN,'','']);
   for i := 0 to BrokerResults.Count - 1 do begin
     Dest.Add(BrokerResults[i]);
   end;
 finally
   BrokerResults.Free;
 end; //kt //codex 11/27/26 -- end mod --
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ODForLab(Location, Division: integer): TStrings;
//kt //codex original --> { Returns init values for laboratory dialog.  The results must be used immediately. }
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDLR32 DEF', [Location,Division]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure ODForLab(Dest: TStrings; Location, Division: integer); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWDLR32 DEF', [Location,Division]);
end; //kt //codex 11/27/26 -- end mod --

procedure LoadLabTestData(LoadData: TStringList; LabTestIEN: string) ;
begin
    tCallV(LoadData, 'ORWDLR32 LOAD', [LabTestIEN]);
end ;

procedure LoadSamples(LoadList: TStringList) ;
begin
    tCallV(LoadList, 'ORWDLR32 ALLSAMP', [nil]);
end ;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubsetOfSpecimens(const StartFrom: string; Direction: Integer): TStrings;
//kt //codex original --> begin
//kt //codex original -->   Callv('ORWDLR32 ALLSPEC',[StartFrom, Direction]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end ;
procedure SubsetOfSpecimens(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWDLR32 ALLSPEC',[StartFrom, Direction]);
end; //kt //codex 11/27/26 -- end mod --

procedure LoadSpecimens(SpecimenList: TStringList) ;
begin
  tCallV(SpecimenList, 'ORWDLR32 ABBSPEC', [nil]);
end ;

function CalcStopDate(Text: string): string ;
begin
  Result := sCallV('ORWDLR32 STOP', [Text]);
end ;

function MaxDays(Location, Schedule: integer): integer;
begin
  Result := StrToInt(sCallV('ORWDLR32 MAXDAYS',[Location, Schedule]));
end;

function IsLabCollectTime(ADateTime: TFMDateTime; Location: integer): boolean;
begin
  Result := (StrToInt(sCallV('ORWDLR32 LAB COLL TIME',[ADateTime,Location])) > 0);
end;

function  LabCollectFutureDays(Location: integer; Division: integer): integer;
begin
  Result := StrToInt(sCallV('ORWDLR33 FUTURE LAB COLLECTS',[Location, Division]));
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function  ImmediateCollectTimes: TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDLR32 IMMED COLLECT',[nil]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure ImmediateCollectTimes(Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWDLR32 IMMED COLLECT',[nil]);
end; //kt //codex 11/27/26 -- end mod --

function  GetDefaultImmCollTime: TFMDateTime;
var
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original --> CallV('ORWDLR32 IC DEFAULT',[nil]);
  //kt //codex original --> Result := StrToFloat(Piece(RPCBrokerV.Results[0], U, 1));
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWDLR32 IC DEFAULT', [nil]);
    Result := StrToFloat(Piece(BrokerResults[0], U, 1));
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

function  ValidImmCollTime(CollTime: TFMDateTime): string;
var
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original --> CallV('ORWDLR32 IC VALID',[CollTime]);
  //kt //codex original --> Result := RPCBrokerV.Results[0];
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWDLR32 IC VALID', [CollTime]);
    Result := BrokerResults[0];
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function  GetOneCollSamp(LRFSAMP: integer): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDLR32 ONE SAMPLE', [LRFSAMP]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure GetOneCollSamp(LRFSAMP: integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWDLR32 ONE SAMPLE', [LRFSAMP]);
end; //kt //codex 11/27/26 -- end mod --

function  GetOneSpecimen(LRFSPEC: integer): string;
begin
  Result := sCallV('ORWDLR32 ONE SPECIMEN', [LRFSPEC]);
end;

function  GetLastCollectionTime: string;
begin
  Result := sCallV('ORWDLR33 LASTTIME', [nil]);
end
;
procedure GetLabTimesForDate(Dest: TStrings; LabDate: TFMDateTime; Location: integer);
var
  Prefix: string;
  i: integer;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('ORWDLR32 GET LAB TIMES', [LabDate, Location]);
  //kt //codex original --> Assign(RPCBrokerV.Results);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWDLR32 GET LAB TIMES', [LabDate, Location]);
    Dest.Assign(BrokerResults);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
  with Dest do
    begin
      if (Count > 0) and (Piece(Strings[0], U, 1) <> '-1') then
        for i := 0 to Count - 1 do
          begin
            if Strings[i] > '1159' then Prefix := 'PM Collection:  ' else Prefix := 'AM Collection:  ';
            Strings[i] := Strings[i] + U + Prefix + Copy(Strings[i], 1, 2) + ':' + Copy(Strings[i], 3, 2);
          end;
    end;
end;

procedure CheckForChangeFromLCtoWCOnAccept(Dest: TStrings; ALocation: integer; AStartDate, ACollType, ASchedule, ADuration: string);
var
  AList: TStringList;
begin
  AList := TStringList.Create;
  try
    //kt //codex original --> CallV('ORCDLR2 CHECK ONE LC TO WC', [ALocation, '', AStartDate, ACollType, ASchedule, ADuration]);
    //kt //codex original --> FastAssign(RPCBrokerV.Results, AList);
    tCallV(AList, 'ORCDLR2 CHECK ONE LC TO WC', [ALocation, '', AStartDate, ACollType, ASchedule, ADuration]); //kt //codex 11/27/26
    FormatLCtoWCDisplayTextOnAccept(AList, Dest);
  finally
    AList.Free;
  end;
end;

procedure CheckForChangeFromLCtoWCOnRelease(Dest: TStrings; ALocation: integer; OrderList: TStringList);
var
  AList: TStringList;
begin
  AList := TStringList.Create;
  try
    //kt //codex original --> CallV('ORCDLR2 CHECK ALL LC TO WC', [ALocation, OrderList]);
    //kt //codex original --> FastAssign(RPCBrokerV.Results, AList);
    tCallV(AList, 'ORCDLR2 CHECK ALL LC TO WC', [ALocation, OrderList]); //kt //codex 11/27/26
    FormatLCtoWCDisplayTextOnRelease(AList, Dest);
  finally
    AList.Free;
  end;
end;

procedure FormatLCtoWCDisplayTextOnAccept(InputList, OutputList: TStrings);
var
  i: integer;
  x: string;
begin
  OutputList.Clear;
  for i := InputList.Count - 1 downto 0 do
    if Piece(InputList[i], U, 2) = '1' then InputList.Delete(i);
  if InputList.Count > 0 then
  begin
    SetListFMDateTime('mmm dd, yyyy@hh:nn', TStringList(InputList), U, 1);
    with OutputList do
    begin
      Add(TX0);
      Add(TX_BLANK);
      Add('Patient :' + #9 + Patient.Name);
      Add('SSN     :' + #9 + Patient.SSN);
      Add('Location:' + #9 + Encounter.LocationName + CRLF);
      for i := 0 to InputList.Count - 1 do
        Add(Piece(InputList[i], U, 1) + #9 + Piece(InputList[i], U, 3));
      Add(TX_BLANK);
      x := GetLCtoWCInstructions(Encounter.Location);
      if x = '' then x := TX5;
      Add(x);
      Add(TX6);
    end;
  end;
end;

procedure FormatLCtoWCDisplayTextOnRelease(InputList, OutputList: TStrings);
var
  i, j, k, Changed: integer;
  AList: TStringlist;
  x: string;
begin
  OutputList.Clear;
  Changed := StrToIntDef(ExtractDefault(InputList, 'COUNT'), 0);
  if Changed > 0 then
  begin
    AList := TStringList.Create;
    try
      with OutputList do
      begin
        Add(TX0);
        Add(TX_BLANK);
        Add('Patient :' + #9 + Patient.Name);
        Add('SSN     :' + #9 + Patient.SSN);
        Add('Location:' + #9 + Encounter.LocationName);
        for i := 1 to Changed do
        begin
          Add(TX_BLANK);
          AList.Clear;
          ExtractText(AList, InputList, 'ORDER_' + IntToStr(i));
          Add('Order   :' + #9 + AList[0]);
          k := Length(OutputList[Count-1]);
          if AList.Count > 1 then
            for j := 1 to AList.Count - 1 do
            begin
              Add(StringOfChar(' ', 9) + #9 + AList[j]);
              k := HigherOf(k, Length(OutputList[Count - 1]));
            end;
          Add(StringOfChar('-', k + 4));
          AList.Clear;
          ExtractItems(AList, InputList, 'ORDER_' + IntToStr(i));
          SetListFMDateTime('mmm dd, yyyy@hh:nn', AList, U, 1);
          for j := 0 to AList.Count - 1 do
            OutputList.Add(Piece(AList[j], U, 1) + #9 + Piece(AList[j], U, 3));
        end;
        Add(TX_BLANK);
        x := GetLCtoWCInstructions(Encounter.Location);
        if x = '' then x := TX5;
        Add(x);
        Add(TX6);
      end;
    finally
      AList.Free;
    end;
  end;
end;

function GetLCtoWCInstructions(Alocation: integer): string;
begin
  Result := sCallV('ORWDLR33 LC TO WC', [Encounter.Location]);
end;

end.


