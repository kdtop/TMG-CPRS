unit uGMV_Engine;

interface

uses
  fGMV_RPCError  //kt //codex 11/29/26
  , Classes
  , Dialogs  //kt added for debug dialogs
  , SysUtils
  , Trpcb
  ;
function getALLPatientData(aPatient,aFrom,aTo:String):TStringList;

// Date and Time
function getCurrentDateTime:String;          // uGMV_DateTime
function getServerWDateTime:TDateTime;

function getUserParameter:String; // uGMV_User
function getUserSignOnInfo:TStringList;
function getUserSettings(aName:String):String;
function setUserSettings(aName,aValue:String):String;
function getUserDUZString:String;

// Qualifiers
function getVitalQualifierList(aVital:String):TStringList;  // fGMV_Qualifiers
function getQualifiers(aVital,aCategory:String):TStringList; // uGMV_QualifyBox

// Files and Fields
function getFileEntries(aFile:String):TStringList;  // uGMV_FileEntry
function getFileField(aFile,aField,anIEN:String): String;

// Vitals
function getVitalsIDList:TStringList;

function getVitalTypeIEN(aVital:String):String; // fGMV_SupO2
function getVitalCategoryIEN(aCategory:String):String;

function addVM(aValue:String):String;

function getPatientInfo(aPatient:String):TStringList;
function getPatientHeader(aPatient:String):TStringList;

function getLookupEntries(aFile,aTarget:String):TStringList;// mGMV_Lookup

procedure setTemplate(anID,aName,aValue:String);
function renameTemplate(anID,aName,aNewName:String):String;
function getTemplateValue(anID,aName:String):String;
function setDefaultTemplate(anID,aName:String):String;
function getDefaultTemplateByID(anID:String):String;
function getDefaultTemplateList:TStringList;
function getTemplateListByID(anID:String):TStringList;
function createUserTemplateByName(aName:String):String;

function EngineReady:Boolean;

function getLatestVitalsByDFN(aDFN:String;aSilent:Boolean):TStringList;
function getHospitalLocationByID(anID:String):String;

function getGMVRecord(aParam:String):TStringList;
function setGMVErrorRecord(aParam:String):TStringList;

function getPatientINQInfo(aINQ,aDFN:String):TStringList;         // ?????
function getPatientAllergies(aDFN:String):TStringList;

function getLocationsByName(aTarget:String):String;
function getLocationsByAppt(aDFN,aFrom,aTo,aFlag:String):String;
function getLocationsByAdmit(aDFN:String):String;

procedure SubSetOfFile(const StartFrom: string; Direction: Integer; Dest: TStrings);  //kt //codex 11/28/26
const
//  RPC_ICN_TO_DFN = 'VAFCTFU CONVERT ICN TO DFN';
//  RPC_DFN_TO_ICN = 'VAFCTFU CONVERT DFN TO ICN';

  RPC_PATIENT_ALLERGIES =       'GMV ALLERGY';
  RPC_CurrentTime =             'GMV GET CURRENT TIME';  // 1
  RPC_PARAMETER =               'GMV PARAMETER';
  RPC_MANAGER =                 'GMV MANAGER';
  RPC_PATIENT_VITALS_ALL =      'GMV V/M ALLDATA';
  RPC_VITALS_QUALIFIERS =       'GMV VITALS/CAT/QUAL';   // 2
  RPC_PATIENT_LATEST_VITALS =   'GMV LATEST VM';         // ?

  RPC_PATIENT_SELECT =          'GMV PTSELECT';

  RPC_VITAL_TYPE_IEN =          'GMV GET VITAL TYPE IEN';   // 3
  RPC_VITAL_CATEGORY_IEN =      'GMV GET CATEGORY IEN';
  RPC_VITAL_ADD_VALUE =         'GMV ADD VM';

  RPC_GMV_RECORD =              'GMV EXTRACT REC';// entered in error
  RPC_GMV_MARK_ERROR =          'GMV MARK ERROR';

  RPC_USER =                    'GMV USER';         // 4

  RPC_LOCATION_SELECT =         'GMV LOCATION SELECT';

implementation

uses uGMV_Common, uGMV_Const, ORNet, System.UITypes;  //kt //codex 11/29/26

procedure HandleVitalsBrokerError(const RPCName: string; Error: EBrokerError;
  Mode: TRPCMode = []; Replies: TStrings = nil);
//kt //codex added entire procedure 11/29/26
begin
  if not (rpcSilent in Mode) then begin
    MessageDialog('RPC Error', 'Error encountered retrieving VistA data.' + sLineBreak +
      'Remote procedure: ' + RPCName + sLineBreak +
      'Error is: ' + Error.Message, mtError, [mbOK], mrOK, Error.HelpContext);
  end;
  if Assigned(Replies) and (rpcReturnTransportError in Mode) then begin
    Replies.Clear;
    Replies.Add('-1000^1');
    Replies.Add('-1000^' + Error.Message);
  end;
end;

////////////////////////////////////////////////////////////////////////////////

procedure SubSetOfFile(const StartFrom: string; Direction: Integer; Dest: TStrings);  //kt //codex 11/28/26 -- begin mod --

var  //kt //codex 11/29/26 -- begin mod --
  SearchParam: TParamRecord;
begin
  SearchParam := TParamRecord.Create(nil);
  try
    SearchParam.PType := Literal;
    SearchParam.Value := StartFrom;
    ORNet.tCallV(Dest, 'ORWU HOSPLOC', [SearchParam, Direction], True);
  finally
    SearchParam.Free;
  end;
end;  //kt //codex 11/29/26 -- end mod --

function CallRPCRow(const RPCName: string; const Params: array of const;  //kt //codex 11/29/26
  Mode: TRPCMode = []; Row: Integer = 0; RequireSuccess: Boolean = True;
  const Fallback: string = ''): string;
//kt //codex added entire function 11/28/26
var
  Replies: TStringList;
  Succeeded: Boolean;
begin
  Result := Fallback;
  Replies := TStringList.Create;
  try

    try  //kt //codex 11/29/26 -- begin mod --
      ORNet.tCallV(Replies, RPCName, Params, True);
      Succeeded := (rpcNoResChk in Mode) or (CheckRPCError(RPCName, Replies, Mode) = 0);
    except
      on E: EBrokerError do begin
        HandleVitalsBrokerError(RPCName, E, Mode + [rpcReturnTransportError], Replies);
        Succeeded := False;
      end;
    end;  //kt //codex 11/29/26 -- end mod --
    if (Succeeded or not RequireSuccess) and (Replies.Count > Row) then begin
      Result := Replies[Row];
    end;
  finally
    Replies.Free;
  end;
end;

function CallRPCText(const RPCName: string; const Params: array of const;  //kt //codex 11/29/26
  Mode: TRPCMode; OnlyOnFailure: Boolean = False): string;
//kt //codex added entire function 11/28/26
var
  Replies: TStringList;
  Succeeded: Boolean;
begin
  Result := '';
  Replies := TStringList.Create;
  try

    try  //kt //codex 11/29/26 -- begin mod --
      ORNet.tCallV(Replies, RPCName, Params, True);
      Succeeded := (rpcNoResChk in Mode) or (CheckRPCError(RPCName, Replies, Mode) = 0);
    except
      on E: EBrokerError do begin
        HandleVitalsBrokerError(RPCName, E, Mode + [rpcReturnTransportError], Replies);
        Succeeded := False;
      end;
    end;  //kt //codex 11/29/26 -- end mod --
    if not (Succeeded and OnlyOnFailure) then begin
      Result := Replies.Text;
    end;
  finally
    Replies.Free;
  end;
end;

////////////////////////////////////////////////////////////////////////////////
//  The next RPC is used to retrieve Patient information.
//  It is used only once in module fGMV_PtInfo (see line 51).
//  By default aINQ is equal to RPC_PATIENTINFO = 'ORWPT PTINQ';
//  the user settings could overwrite the default value.
////////////////////////////////////////////////////////////////////////////////

function getPatientINQInfo(aINQ,aDFN:String):TStringList;
var
  SL: TStringList;
begin
  SL := TStringList.Create;

  try  //kt //codex 11/29/26 -- begin mod --
    ORNet.tCallV(SL, aINQ, [aDFN], True);
  except
    on E: EBrokerError do begin
      SL.Clear;
    end;
  end;  //kt //codex 11/29/26 -- end mod --
  Result := SL;
end;

(*
function getProcedureResultList(aProc,aParam:String):TStringList;
var
  SL: TStringList;
begin
  SL := TStringList.Create;
  CallRPC(aProc, [aParam], nil,[rpcNoResChk,rpcSilent],SL);
  Result := SL;
end;
*)

function getGMVRecord(aParam:String):TStringList;
var
  SL: TStringList;
begin
  SL := TStringList.Create;

  try  //kt //codex 11/29/26 -- begin mod --
    ORNet.tCallV(SL, RPC_GMV_RECORD, [aParam], True);
  except
    on E: EBrokerError do begin
      SL.Clear;
    end;
  end;  //kt //codex 11/29/26 -- end mod --
  Result := SL;
end;

function setGMVErrorRecord(aParam:String):TStringList;
var
  SL: TStringList;
begin
  SL := TStringList.Create;

  try  //kt //codex 11/29/26 -- begin mod --
    ORNet.tCallV(SL, RPC_GMV_MARK_ERROR, [aParam], True);
  except
    on E: EBrokerError do begin
      SL.Clear;
    end;
  end;  //kt //codex 11/29/26 -- end mod --
  Result := SL;
end;

//==============================================================================

function getALLPatientData(aPatient,aFrom,aTo:String):TStringList;

var  //kt //codex 11/28/26 -- begin mod --
  I: Integer;
  Replies: TStringList;
begin

  Replies := TStringList.Create;  //kt //codex 11/29/26 -- begin mod --
  try
    try
      ORNet.tCallV(Replies, RPC_PATIENT_VITALS_ALL, [aPatient + '^' + aFrom + '^' + aTo + '^0'], True);
      CheckRPCError(RPC_PATIENT_VITALS_ALL, Replies);
    except
      on E: EBrokerError do begin
        HandleVitalsBrokerError(RPC_PATIENT_VITALS_ALL, E);
      end;
    end;  //kt //codex 11/29/26 -- end mod --
    Result := TStringList.Create;
    try
      for I := Replies.Count - 1 downto 4 do begin
        Result.Add(Replies[I]);
      end;
    except
      Result.Free;
      raise;
    end;
  finally
    Replies.Free;
  end;
end;  //kt //codex 11/28/26 -- end mod --

function getCurrentDateTime:String;

begin  //kt //codex 11/28/26 -- begin mod --
  Result := CallRPCRow(RPC_CurrentTime, ['1'], [rpcSilent, rpcNoResChk]);
end;  //kt //codex 11/28/26 -- end mod --

function getPatientInfo(aPatient:String):TStringList;
var
  SL: TStringList;
begin
  SL := TStringList.Create;
//  CallRPC('GMV PTSELECT', ['SELECT', aPatient], nil,[],SL);

  try  //kt //codex 11/29/26 -- begin mod --
    ORNet.tCallV(SL, RPC_PATIENT_SELECT, ['SELECT', aPatient], True);
  except
    on E: EBrokerError do begin
      SL.Clear;
    end;
  end;  //kt //codex 11/29/26 -- end mod --
  Result := SL;
end;

function getPatientHeader(aPatient:String):TStringList;
var
  SL: TStringList;
begin
  SL := TStringList.Create;
//  CallRPC('GMV PTSELECT', ['PTHDR', aPatient], nil,[],SL);

  try  //kt //codex 11/29/26 -- begin mod --
    ORNet.tCallV(SL, RPC_PATIENT_SELECT, ['PTHDR', aPatient], True);
  except
    on E: EBrokerError do begin
      SL.Clear;
    end;
  end;  //kt //codex 11/29/26 -- end mod --
  Result := SL;
end;

function getServerWDateTime:TDateTime;
begin
  try
    Result := FMDateTimeToWindowsDateTime(StrToFloat(getCurrentDateTime));
  except
  on E: Exception do
    Result := 0;
  end;
end;

////////////////////////////////////////////////////////////////////////////////
// System Parameters
////////////////////////////////////////////////////////////////////////////////

function getUserParameter:String; // uGMV_User

begin  //kt //codex 11/28/26 -- begin mod --
  Result := CallRPCRow(RPC_PARAMETER, ['GETPAR', 'SYS', 'GMV ALLOW USER TEMPLATES']);
end;  //kt //codex 11/28/26 -- end mod --

function getUserSignOnInfo:TStringList;
var
  SL: TStringList;
begin
  SL := TStringList.Create;

  try  //kt //codex 11/29/26 -- begin mod --
    ORNet.tCallV(SL, RPC_USER, ['SIGNON', ''], True);
  except
    on E: EBrokerError do begin
      SL.Clear;
    end;
  end;  //kt //codex 11/29/26 -- end mod --
  Result := SL;
end;

function getUserDUZString:String;
var
  SL: TStringList;
begin
  SL := getUserSignOnInfo;
  if SL.Count > 0 then
    Result := SL[0]
  else
    Result := '';
  SL.Free;
end;

function getUserSettings(aName:String):String;

begin  //kt //codex 11/28/26 -- begin mod --
  try
    Result := CallRPCRow(RPC_USER, ['GETPAR', aName], [rpcSilent, rpcNoResChk]);
  except
    Result := '';
  end;
end;  //kt //codex 11/28/26 -- end mod --

function setUserSettings(aName,aValue:String):String;

begin  //kt //codex 11/28/26 -- begin mod --
  Result := CallRPCRow(RPC_USER, ['SETPAR', aName + '^' + aValue], [rpcSilent, rpcNoResChk], 0, True, '-1^Unknown Error');
end;  //kt //codex 11/28/26 -- end mod --

function getVitalQualifierList(aVital:String):TStringList;
var
  SL: TStringList;
begin
  // ?
  SL := TStringList.Create;

  try  //kt //codex 11/29/26 -- begin mod --
    ORNet.tCallV(SL, RPC_VITALS_QUALIFIERS, [aVital], True);
  except
    on E: EBrokerError do begin
      SL.Clear;
    end;
  end;  //kt //codex 11/29/26 -- end mod --
  Result := SL
end;

function getQualifiers(aVital,aCategory:String):TStringList;
var
  SL: TStringList;
begin
  SL := TStringList.Create;

  try  //kt //codex 11/29/26 -- begin mod --
    ORNet.tCallV(SL, RPC_MANAGER, ['GETQUAL', aVital + ';' + aCategory], True);
    CheckRPCError(RPC_MANAGER, SL);
  except
    on E: EBrokerError do begin
      HandleVitalsBrokerError(RPC_MANAGER, E);
    end;
  end;  //kt //codex 11/29/26 -- end mod --
  Result := SL;
end;

function getFileEntries(aFile:String):TStringList;
var
  SL: TStringList;
begin
  SL := TStringList.Create;

  try  //kt //codex 11/29/26 -- begin mod --
    ORNet.tCallV(SL, RPC_MANAGER, ['GETLIST', aFile], True);
    CheckRPCError(RPC_MANAGER, SL);
  except
    on E: EBrokerError do begin
      HandleVitalsBrokerError(RPC_MANAGER, E);
    end;
  end;  //kt //codex 11/29/26 -- end mod --
  Result := SL;
end;

function getFileField(aFile,aField,anIEN:String): String;

begin  //kt //codex 11/28/26 -- begin mod --
  Result := CallRPCRow(RPC_MANAGER, ['GETDATA', aFile + '^' + anIEN + '^' + aField], [rpcSilent, rpcNoResChk]);
end;  //kt //codex 11/28/26 -- end mod --

function getLookupEntries(aFile,aTarget:String):TStringList;
var
  SL: TStringList;
begin
  SL := TStringList.Create;

  try  //kt //codex 11/29/26 -- begin mod --
    ORNet.tCallV(SL, RPC_MANAGER, ['LOOKUP', aFile + '^' + aTarget], True);
  except
    on E: EBrokerError do begin
      SL.Clear;
    end;
  end;  //kt //codex 11/29/26 -- end mod --
  Result := SL;
end;

function getVitalsIDList:TStringList;
var
  SL: TStringList;
  i : integer; //kt
begin
  SL := TStringList.Create;
  //messagedlg('In getVitalsIDList.uGMV_Engine, Calling RPC '+ RPC_MANAGER,mtInformation,[mbOK],0);  //kt

  try  //kt //codex 11/29/26 -- begin mod --
    ORNet.tCallV(SL, RPC_MANAGER, ['VT', ''], True);
  except
    on E: EBrokerError do begin
      HandleVitalsBrokerError(RPC_MANAGER, E);
    end;
  end;  //kt //codex 11/29/26 -- end mod --
  Result := SL;
  //for i := 0 to SL.Count-1 do begin  //kt
    //messagedlg(IntToStr(i)+'/'+InttoStr(SL.Count)+': '+SL.Strings[i],mtInformation,[mbOK],0);  //kt
  //end;
end;

function getVitalTypeIEN(aVital:String):String;

begin  //kt //codex 11/28/26 -- begin mod --
  Result := CallRPCRow(RPC_VITAL_TYPE_IEN, [aVital], [rpcSilent, rpcNoResChk]);
end;  //kt //codex 11/28/26 -- end mod --

function getVitalCategoryIEN(aCategory:String):String;

begin  //kt //codex 11/28/26 -- begin mod --
  Result := CallRPCRow(RPC_VITAL_CATEGORY_IEN, [aCategory], [rpcSilent, rpcNoResChk]);
end;  //kt //codex 11/28/26 -- end mod --

function addVM(aValue:String):String;

begin  //kt //codex 11/28/26 -- begin mod --
  Result := CallRPCText(RPC_VITAL_ADD_VALUE, [aValue], [rpcSilent, rpcNoResChk], True);
end;  //kt //codex 11/28/26 -- end mod --

//==============================================================================

procedure setTemplate(anID,aName,aValue:String);  //kt //codex 11/29/26 -- begin mod --
var
  Replies: TStringList;
begin
  Replies := TStringList.Create;
  try
    try
      ORNet.tCallV(Replies, RPC_MANAGER, ['SETTEMP', anID + '^' + aName + '^' + aValue], True);
      CheckRPCError(RPC_MANAGER, Replies);
    except
      on E: EBrokerError do begin
        HandleVitalsBrokerError(RPC_MANAGER, E);
      end;
    end;
  finally
    Replies.Free;
  end;
end;  //kt //codex 11/29/26 -- end mod --

function renameTemplate(anID,aName,aNewName:String):String;

begin  //kt //codex 11/28/26 -- begin mod --
  Result := CallRPCRow(RPC_MANAGER, ['RENTEMP', anID + '^' + aName + '^' + aNewname], [rpcNoResChk, rpcSilent], 0, False);
end;  //kt //codex 11/28/26 -- end mod --

function getTemplateValue(anID,aName:String):String;

begin  //kt //codex 11/28/26 -- begin mod --
  try
    Result := CallRPCRow(RPC_MANAGER, ['GETTEMP', anID + '^' + aName], [], 1);
  except
    Result := '';
  end;
end;  //kt //codex 11/28/26 -- end mod --

function setDefaultTemplate(anID,aName:String):String;

begin  //kt //codex 11/28/26 -- begin mod --
  Result := CallRPCRow(RPC_MANAGER, ['SETDEF', anID + '^' + aName], [], 0, True, '-1');
end;  //kt //codex 11/28/26 -- end mod --

function getDefaultTemplateByID(anID:String):String;

begin  //kt //codex 11/28/26 -- begin mod --
  try
    Result := CallRPCRow(RPC_MANAGER, ['GETDEF', anID], [], 0, True, '-1');
  except
    Result := '-1';
  end;
end;  //kt //codex 11/28/26 -- end mod --

function getDefaultTemplateList:TStringList;
var
  SL: TStringList;
begin
  SL := TStringList.Create;

  try  //kt //codex 11/29/26 -- begin mod --
    ORNet.tCallV(SL, RPC_MANAGER, ['GETDEF'], True);
  except
    on E: EBrokerError do begin
      SL.Clear;
    end;
  end;  //kt //codex 11/29/26 -- end mod --
  Result := SL;
end;

function getTemplateListByID(anID:String):TStringList;
var
  SL: TStringList;
begin
  SL := TStringList.Create;

  try  //kt //codex 11/29/26 -- begin mod --
    if anID <> '' then begin
      ORNet.tCallV(SL, RPC_MANAGER, ['GETTEMP', anID], True);
    end else begin
      ORNet.tCallV(SL, RPC_MANAGER, ['GETTEMP'], True);
    end;
    CheckRPCError(RPC_MANAGER, SL);
  except
    on E: EBrokerError do begin
      HandleVitalsBrokerError(RPC_MANAGER, E);
    end;
  end;  //kt //codex 11/29/26 -- end mod --
  Result := SL;
end;

function createUserTemplateByName(aName:String):String;

begin  //kt //codex 11/28/26 -- begin mod --
  try
    Result := CallRPCRow(RPC_MANAGER, ['NEWTEMP', 'USR^' + aName + '^No Description'], [], 0, True, '-1');
  except
    Result := '-1';
  end;
end;  //kt //codex 11/28/26 -- end mod --

////////////////////////////////////////////////////////////////////////////////

function EngineReady:Boolean;
begin

  Result := ORNet.BrokerConnected;  //kt //codex 11/29/26
end;

function getLatestVitalsByDFN(aDFN:String;aSilent:Boolean):TStringList;
var
  SL: TStringList;
begin
  SL := TStringList.Create;

  try  //kt //codex 11/29/26 -- begin mod --
    try
      ORNet.tCallV(SL, RPC_PATIENT_LATEST_VITALS, [aDFN], True);
      if not aSilent then begin
        CheckRPCError(RPC_PATIENT_LATEST_VITALS, SL);
      end;
    except
      on E: EBrokerError do begin
        if not aSilent then begin
          HandleVitalsBrokerError(RPC_PATIENT_LATEST_VITALS, E);
        end;
      end;
    end;
  except
    // Keep the reply list available to the refresh caller.
  end;  //kt //codex 11/29/26 -- end mod --
  Result := SL;
end;

function getHospitalLocationByID(anID:String):String;

begin  //kt //codex 11/28/26 -- begin mod --
  try
    Result := CallRPCRow(RPC_PATIENT_SELECT, ['HOSPLOC', anID], [rpcSilent, rpcNoResChk]);
  except
    Result := '';
  end;
end;  //kt //codex 11/28/26 -- end mod --

function getPatientAllergies(aDFN:String):TStringList;
var
  SL: TStringList;
begin
  SL := TStringList.Create;
//  CallRPC('GMV ALLERGY', [aDFN], nil, [], SL);

  try  //kt //codex 11/29/26 -- begin mod --
    ORNet.tCallV(SL, RPC_PATIENT_ALLERGIES, [aDFN], True);
    CheckRPCError(RPC_PATIENT_ALLERGIES, SL);
  except
    on E: EBrokerError do begin
      HandleVitalsBrokerError(RPC_PATIENT_ALLERGIES, E);
    end;
  end;  //kt //codex 11/29/26 -- end mod --
  Result := SL;
end;

////////////////////////////////////////////////////////////////////////////////

//      CallRemoteProc(RPCBroker, 'GMV QUALIFIER TABLE', ['^^^^' + x + '^^' + FloatToStr(y)], nil);

function getLocationsByName(aTarget:String):String;
{
var
  SL: TStringList;
begin
  SL := TStringList.Create;
  CallRPC(RPC_MANAGER, ['LOOKUP', aFile + '^' + aTarget], nil,[rpcSilent,rpcNoResChk], SL);
  Result := SL;
}
var
  SL: TStringList;
begin
  SL := TStringList.Create;

  try  //kt //codex 11/29/26 -- begin mod --
    ORNet.tCallV(SL, RPC_LOCATION_SELECT, ['NAME',aTarget], True);
  except
    on E: EBrokerError do begin
      SL.Clear;
    end;
  end;  //kt //codex 11/29/26 -- end mod --
  Result := SL.Text;
  SL.Free;
end;

function getLocationsByAppt(aDFN,aFrom,aTo,aFlag:String):String;

begin  //kt //codex 11/28/26 -- begin mod --
  Result := CallRPCText(RPC_LOCATION_SELECT, ['APPT', aDFN + '^' + aFrom + '^' + aTo + '^' + aFlag], [rpcSilent, rpcNoResChk]);
end;  //kt //codex 11/28/26 -- end mod --

function getLocationsByAdmit(aDFN:String):String;

begin  //kt //codex 11/28/26 -- begin mod --
  Result := CallRPCText(RPC_LOCATION_SELECT, ['ADMIT', aDFN], [rpcSilent, rpcNoResChk]);
end;  //kt //codex 11/28/26 -- end mod --

end.

