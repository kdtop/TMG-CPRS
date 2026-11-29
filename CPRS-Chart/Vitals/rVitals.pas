////////////////////////////////////////////////////////////////////////////////
//Modifed: 9/18/98
//By: Robert Bott
//Location: ISL
//Description of Mod:
//  Changed function ValAndStoreVitals to return the string indicating the value
//   that failed.
////////////////////////////////////////////////////////////////////////////////

unit rVitals;

{$OPTIMIZATION OFF}                              // REMOVE AFTER UNIT IS DEBUGGED

interface

uses SysUtils, Classes, ORNet, ORFn;

procedure SaveVitals(VitalList: TStringList);
Procedure GetLastVital(Dest: TStrings; const PatientID: string);  //*DFN*
function VerifyVital(typ,rte,unt: String):boolean;
function ValAndStoreVitals(VitalList: TStringList):string;      //9/18/98
Procedure GetVitalFromNoteIEN(Dest: TStrings; const PatientID: string; NoteIEN: Integer);  //*DFN*
Procedure GetVitalsFromEncDateTime(Dest: TStrings; const PatientID: string; datetime: TFMDateTime);  //*DFN*
procedure LoadUserVitalPreferences;
procedure SaveUserVitalPreferences;
function GetVList(Loc: integer): TStringList;

var
  uVitalsMetric: boolean = FALSE;
  uVitCVPmmHg: boolean = FALSE;

implementation

var
  uOldVitalsMetric: boolean = FALSE;
  uOldVitCVPmmHg: boolean = FALSE;
  uVitalList: TStringList = nil;
  uLastVitalLoc: integer = -1;

procedure SaveVitals(VitalList: TStringList);
begin
  CallV('ORWVITALS SAVE', [VitalList]);
end;

procedure GetLastVital(Dest: TStrings; const PatientID: string);  //*DFN*
var
  IDString: String;
begin
  IDString := patientid;  //*DFN*
  //kt //codex original --> CallV('ORQQVI VITALS', [IDString]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORQQVI VITALS', [IDString]); //kt //codex 11/27/26
end;

function VerifyVital(typ,rte,unt: String):boolean;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original --> result := False;
//kt //codex original --> CallV('ORQQVI2 VITALS RATE CHECK',[typ,rte,unt]);
//kt //codex original --> if RPCBrokerV.results[0] = '1' then
//kt //codex original --> result := True;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORQQVI2 VITALS RATE CHECK', [typ, rte, unt]);
    Result := BrokerResults[0] = '1';
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

////////////////////////////////////////////////////////////////////////////////
//Modifed: 9/18/98
//By: Robert Bott
//Location: ISL
//Description of Mod:
//  Changed function ValAndStoreVitals to return the string indicating the value
//   that failed.
////////////////////////////////////////////////////////////////////////////////
function ValAndStoreVitals(VitalList: TStringList):string;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original --> CallV('ORQQVI2 VITALS VAL & STORE',[VitalList]);
//kt //codex original --> if RPCBrokerV.results[0] >= '0' then
//kt //codex original --> result := 'True'  //stored ok
//kt //codex original --> else
//kt //codex original --> result := Piece(RPCBrokerV.results[1],U,2) + ': '+Piece(RPCBrokerV.results[1],U,3)+' Value: '+
//kt //codex original --> Piece(RPCBrokerV.results[1],U,4);
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORQQVI2 VITALS VAL & STORE', [VitalList]);
    if BrokerResults[0] >= '0' then begin
      Result := 'True';
    end else begin
      Result := Piece(BrokerResults[1], U, 2) + ': ' + Piece(BrokerResults[1], U, 3) + ' Value: ' +
        Piece(BrokerResults[1], U, 4);
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

Procedure GetVitalFromNoteIEN(Dest: TStrings; const PatientID: string; NoteIEN: Integer);  //*DFN*
var
  NoteIENStr,IDString: String;
begin
  IDString := patientid;  //*DFN*
  NoteIENStr := IntToStr(NoteIen);
  //kt //codex original --> CallV('ORQQVI NOTEVIT', [IDString, NoteIENStr]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORQQVI NOTEVIT', [IDString, NoteIENStr]); //kt //codex 11/27/26
end;

Procedure GetVitalsFromEncDateTime(Dest: TStrings; const PatientID: string; DateTime: TFMDateTime);  //*DFN*
var
  EncDate,IDString: String;
begin
  IDString := patientid;  //*DFN*
  EncDate := FloatToStr(DateTime);
  //kt //codex original --> CallV('ORQQVI VITALS', [IDString, EncDate]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORQQVI VITALS', [IDString, EncDate]); //kt //codex 11/27/26
end;

procedure LoadUserVitalPreferences;
var
  Tmp: string;
begin
  Tmp := sCallV('ORQQVI3 GETVPREF', []);
  uVitalsMetric := (Piece(Tmp,U,1) = '1');
  uVitCVPmmHg   := (Piece(Tmp,U,2) = '1');
  uOldVitalsMetric := uVitalsMetric;
  uOldVitCVPmmHg := uVitCVPmmHg;
end;

procedure SaveUserVitalPreferences;
var
  P1, P2: string;

begin
  // Don't same same value loaded, since saving is at user level,
  //                     and loading may be at a different level
  if(uOldVitalsMetric = uVitalsMetric) then P1 := '' else P1 := BOOLCHAR[uVitalsMetric];
  if(uOldVitCVPmmHg   = uVitCVPmmHg)   then P2 := '' else P2 := BOOLCHAR[uVitCVPmmHg];
  CallV('ORQQVI3 SETVPREF', [P1, P2]);
end;

function GetVList(Loc: integer): TStringList;
var
  GetList: boolean;
  BrokerResults: TStringList; //kt //codex 11/27/26

begin
  GetList := TRUE;
  if not assigned(uVitalList) then
    uVitalList := TStringList.Create
  else
  if Loc = uLastVitalLoc then
    GetList := FALSE;
  if(GetList) then
  begin
    uLastVitalLoc := Loc;
    //kt //codex 11/27/26 -- prior code below --
    //kt //codex original --> CallV('ORQQVI3 GETVLIST', [Loc]);
    //kt //codex original --> if(RPCBrokerV.Results.Count > 0) then
    //kt //codex original -->   RPCBrokerV.Results.Delete(0);
    //kt //codex original --> FastAssign(RPCBrokerV.Results, uVitalList);
    BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
    try
      tCallV(BrokerResults, 'ORQQVI3 GETVLIST', [Loc]);
      if BrokerResults.Count > 0 then begin
        BrokerResults.Delete(0);
      end;
      FastAssign(BrokerResults, uVitalList);
    finally
      BrokerResults.Free;
    end; //kt //codex 11/27/26 -- end mod --
  end;
  Result := uVitalList;
end;

initialization

finalization
  KillObj(@uVitalList);

end.
