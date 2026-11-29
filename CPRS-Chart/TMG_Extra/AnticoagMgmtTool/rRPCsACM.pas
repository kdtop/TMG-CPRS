unit rRPCsACM;
//kt added this entire unit, moving stuff out of fAnticoagulator
//  to make more modular

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, grids,
  StdCtrls, StrUtils, Math, DateUtils, ComCtrls, ExtCtrls,
  ORCtrls, ORFn, ORNet, Trpcb, uTypesACM, uFlowsheet, uPastINRs, Hash,
  uHTMLTools, TMGHTML2;

//FORWARD DECLARATIONS
//--------------------
  //kt function MakeNote(DFN, Title, Clinic, VisitDate, SvcCat : string; Lines : TStrings) : string;
  function  MakeNote(AppState : TAppState; TitleIEN : String; Lines : TStrings) : string;
  function  CompleteConsultRPC(ConsultNumber, NoteNumber, DUZ : string) : string;
  function  ValidESCode(const ACode: string): Boolean;
  procedure GetConsultList(DFN, ConsultService : string; OutSL : TStrings);
  function SignRecord(NoteNumber, EncSig : string) : boolean;
  function  SignNote(NoteNumber, Clinic, UnencryptedSig : string) : boolean;
  function  GetPatientInfo(DFN : string; var Patient : TPatient) : boolean;
  procedure GetPercentInGoal(var Patient :TPatient; PctInGoalMode: tPctInGoalMode);
  function  PatientCheck(DFN : string) : tPtCheck;
  procedure AddNewPatient(DFN : string);
  function  GetParametersByRPC(DUZ, ClinicLoc: string; Parameters: TParameters) : boolean;
  function  FillIndicationsFromRPC(Parameters : TParameters; cbo : TComboBox) : boolean;
  procedure GetProviderInfo(var Provider : TProvider);
  function  GetClinicsList(cbo : TComboBox; Patient : TPatient) : boolean;
  function  GetHctOrHgbStr(DFN: string; var HgbFlag : boolean) : string;
  procedure GetPastINRValues(DFN : string; AppState : TAppState);
  procedure LockPatient(DFN, DUZ : string);
  function  UnlockPatient(DFN : string) : string;
  procedure FormatINRValues(InputStr : string; OutSL : TStringList);
  function  NoteTitleRequiresCoSignature(ATitle : string; Provider : TProvider) : boolean;
  function  HasKey(KeyName : string) : boolean;
  procedure GetTemplateText(TemplateIEN, DFN, VSTR: string; SL : TStringList);
  function  GetDefaultCosignerForCurrentUser : string;
  procedure GetEligibleCosignersList(FromName : string; OutSL : TStrings);
  function  AddTIUCosigner(TIUIEN, CosignerDUZ : string) : string;
  function  DeleteTIUNote(TIUIEN : string) : string;
  function  OrderIt(AppState : TAppState; code: string): string;
  procedure RPCGetFlowsheetRawData(DFN : string; OutSL : TStringList);
  function  GetClinicPercentActivity(OutSL : TStrings; NumDays, ClinicIEN : string): string;
  procedure GetClinicLoad(OutSL : TStrings; ClinicP : string);
  function  GetClinicNoActivity(OutSL : TStrings; NumDays, ClinicP : string) : boolean;
  procedure GetLockedPatients(OutSL : TStrings);
  procedure FilePCEData(AppState : TAppState);
  procedure SaveTopLevelPatientData(AppState : TAppState);
  procedure SaveExistingFlowsheetEntry(SL : TStrings; ComplicationCode : tComplication);
  function  SaveFlowsheetToServer(Flowsheet : TOneFlowsheet; AppState :TAppState; var ErrStr : string) : boolean;

  function  SaveINRToLabPackage(Flowsheet : TOneFlowsheet; AppState : TAppState; var ErrStr : string) : boolean;
  procedure ManageTeamLists(AppState : TAppState);

implementation

uses
  uUtility
  , fPCE_ACM
  , rTIU //kt //codex 11/27/26
  ;

  {
//function MakeNote(DFN, Title, Clinic, VisitDate, SvcCat : string; Lines : TStrings) : string;
function MakeNote(AppState : TAppState; TitleIEN : String; Lines : TStrings) : string;
//Result is IEN of note
var i : integer;
begin
  with RPCBrokerV do begin
    ClearParameters := True;
    RemoteProcedure := 'TIU CREATE RECORD';
    Param[0].PType := literal;
    Param[0].Value := AppState.Patient.DFN;
    Param[1].PType := literal;
    Param[1].Value := TitleIEN;
    Param[2].PType := literal;
    Param[2].Value := '';    //[VDT]   = Date(/Time) of Visit
    Param[3].PType := literal;
    Param[3].Value := '';    //[VLOC]  = Visit Location (HOSPITAL LOCATION)
    Param[4].PType := literal;
    Param[4].Value := '';    //[VSIT]  = Visit file ien (#9000010)
    Param[5].PType := list;
    for i := 0 to Lines.Count - 1 do begin
      Param[5].Mult['"TEXT",' + IntToStr(i+1) + ',0'] := FilteredString(Lines[i]);
    end;
    Param[6].PType := literal;
    Param[6].Value := AppState.EClinic + ';' + AppState.Patient.VisitDate + ';' + AppState.SvcCat;
  end;
  Result := RPCBrokerV.strCall;
end;         }

//kt //codex original --> procedure InitParams( NoteIEN: Int64; Suppress: Integer );
//kt //codex original --> //This is split out from SetText because it has to be called more than once.
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'TIU SET DOCUMENT TEXT';
//kt //codex original -->     Param[0].PType := literal;
//kt //codex original -->     Param[0].Value := IntToStr(NoteIEN);
//kt //codex original -->     Param[1].PType := list;
//kt //codex original -->     Param[2].PType := literal;
//kt //codex original -->     Param[2].Value := IntToStr(Suppress);
//kt //codex original -->   end;
//kt //codex original --> end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure SetText(var ErrMsg: string; NoteText: TStrings; NoteIEN: Int64; Suppress: Integer);
//kt documentation.  If Suppress=1, then save is put into TEMP node on server, instead of TEXT node.
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> const
//kt //codex original -->   DOCUMENT_PAGE_SIZE = 300;
//kt //codex original -->   TX_SERVER_ERROR = 'An error occurred on the server.' ;
//kt //codex original --> var
//kt //codex original -->   i, j, page, pages: Integer;
//kt //codex original --> begin
//kt //codex original -->   // Compute pages, initialize Params
//kt //codex original -->   pages := ( NoteText.Count div DOCUMENT_PAGE_SIZE );
//kt //codex original -->   if (NoteText.Count mod DOCUMENT_PAGE_SIZE) > 0 then pages := pages + 1;
//kt //codex original -->   page := 1;
//
//kt //codex original -->   InitParams( NoteIEN, Suppress );  //This is called again below if page > 1
//kt //codex original -->   for i := 0 to NoteText.Count - 1 do begin   // Loop through NoteRec.Lines
//kt //codex original -->     j := i + 1;   //Add each successive line to Param[1].Mult...
//kt //codex original -->     RPCBrokerV.Param[1].Mult['"TEXT",' + IntToStr(j) + ',0'] := FilteredString(NoteText[i]);
//kt //codex original -->     // When current page is filled, call broker, increment page, itialize params, and continue...
//kt //codex original -->     if (j mod DOCUMENT_PAGE_SIZE) = 0 then begin
//kt //codex original -->       RPCBrokerV.Param[1].Mult['"HDR"'] := IntToStr(page) + U + IntToStr(pages);
//kt //codex original -->       CallBroker;
//kt //codex original -->       if RPCBrokerV.Results.Count > 0 then begin
//kt //codex original -->         ErrMsg := Piece(RPCBrokerV.Results[0], U, 4)
//kt //codex original -->       end else begin
//kt //codex original -->         ErrMsg := TX_SERVER_ERROR;
//kt //codex original -->       end;
//kt //codex original -->       if ErrMsg <> '' then Exit;
//kt //codex original -->       page := page + 1;
//kt //codex original -->       InitParams( NoteIEN, Suppress );
//kt //codex original -->     end; // if
//kt //codex original -->   end; // for
//kt //codex original -->   // finally, file any remaining partial page
//kt //codex original -->   if ( NoteText.Count mod DOCUMENT_PAGE_SIZE ) <> 0 then begin
//kt //codex original -->     RPCBrokerV.Param[1].Mult['"HDR"'] := IntToStr(page) + U + IntToStr(pages);
//kt //codex original -->     CallBroker;
//kt //codex original -->     if RPCBrokerV.Results.Count > 0 then begin
//kt //codex original -->       ErrMsg := Piece(RPCBrokerV.Results[0], U, 4)
//kt //codex original -->     end else begin
//kt //codex original -->       ErrMsg := TX_SERVER_ERROR;
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original --> end;
//kt //codex original --> const //kt //codex 11/27/26 -- begin mod --
//kt //codex original -->   DOCUMENT_PAGE_SIZE = 300;
//kt //codex original -->   TX_SERVER_ERROR = 'An error occurred on the server.';
//kt //codex original --> var
//kt //codex original -->   LineIndex, LastLine, Page, Pages: Integer;
//kt //codex original -->   PageParam: TParamRecord;
//kt //codex original -->   BrokerResults: TStringList;
//kt //codex original --> begin
//kt //codex original -->   ErrMsg := '';
//kt //codex original -->   if NoteText.Count = 0 then begin
//kt //codex original -->     Exit;
//kt //codex original -->   end;
//kt //codex original -->   Pages := (NoteText.Count - 1) div DOCUMENT_PAGE_SIZE + 1;
//kt //codex original -->   BrokerResults := TStringList.Create;
//kt //codex original -->   try
//kt //codex original -->     for Page := 1 to Pages do begin
//kt //codex original -->       PageParam := TParamRecord.Create(nil);
//kt //codex original -->       try
//kt //codex original -->         PageParam.PType := list;
//kt //codex original -->         PageParam.Mult['"HDR"'] := IntToStr(Page) + U + IntToStr(Pages);
//kt //codex original -->         LastLine := Min(Page * DOCUMENT_PAGE_SIZE, NoteText.Count) - 1;
//kt //codex original -->         for LineIndex := (Page - 1) * DOCUMENT_PAGE_SIZE to LastLine do begin
//kt //codex original -->           PageParam.Mult['"TEXT",' + IntToStr(LineIndex + 1) + ',0'] := FilteredString(NoteText[LineIndex]);
//kt //codex original -->         end;
//kt //codex original -->         tCallV(BrokerResults, 'TIU SET DOCUMENT TEXT', [NoteIEN, PageParam, Suppress]);
//kt //codex original -->       finally
//kt //codex original -->         PageParam.Free;
//kt //codex original -->       end;
//kt //codex original -->       if BrokerResults.Count = 0 then begin
//kt //codex original -->         ErrMsg := TX_SERVER_ERROR;
//kt //codex original -->       end else begin
//kt //codex original -->         ErrMsg := Piece(BrokerResults[0], U, 4);
//kt //codex original -->       end;
//kt //codex original -->       if ErrMsg <> '' then begin
//kt //codex original -->         Exit;
//kt //codex original -->       end;
//kt //codex original -->     end;
//kt //codex original -->   finally
//kt //codex original -->     BrokerResults.Free;
//kt //codex original -->   end;
//kt //codex original --> end; //kt //codex 11/27/26 -- end mod --


function MakeNote(AppState : TAppState; TitleIEN : String; Lines : TStrings) : string;

{

[03/27/2018 15:04:50] - In the RPC TIU CREATE RECORD, parameter 9 is "NOASF".
   It must be currently set to 0. If you set it to 1, it doesn't set the "ASAVE"...
   which is what causes that message.

PREVIOUS MESSAGE:
Office:[03/27/2018 13:55:11] - TIU WAS THIS SAVED?
Called at: 1:53:57 PM

Params ------------------------------------------------------------------
literal	585631

Results -----------------------------------------------------------------
0^The author appears to have been disconnected...

Elapsed Time: 1 ms

}

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original -->   ErrMsg: string;
//kt //codex original -->   NewNoteIEN : int64;
//kt //codex original --> begin
//kt //codex original -->   //kt AppState.EClinic := '17';   //elh this is temp but value should probably already be filled
//kt //codex original -->   with RPCBrokerV do begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'TIU CREATE RECORD';
//kt //codex original -->     Param[0].PType := literal;
//kt //codex original -->     Param[0].Value := AppState.Patient.DFN;  //*DFN*
//kt //codex original -->     Param[1].PType := literal;
//kt //codex original -->     Param[1].Value := TitleIEN;
//kt //codex original -->     Param[2].PType := literal;
//kt //codex original -->     Param[2].Value := AppState.Patient.VisitDate; //FloatToStr(Encounter.DateTime);
//kt //codex original -->     Param[3].PType := literal;
//kt //codex original -->     Param[3].Value := AppState.EClinic; //IntToStr(Encounter.Location);
//kt //codex original -->     Param[4].PType := literal;
//kt //codex original -->     Param[4].Value := '';
//kt //codex original -->     Param[5].PType := list;
//kt //codex original -->     with Param[5] do begin
//kt //codex original -->       Mult['1202'] := AppState.Provider.DUZ;  //IntToStr(NoteRec.Author);
//kt //codex original -->       Mult['1301'] := AppState.Patient.VisitDate;
//kt //codex original -->       Mult['1205'] := AppState.EClinic;
//kt //codex original -->     end;
//kt //codex original -->     Param[6].PType := literal;
//kt //codex original -->     Param[6].Value := AppState.EClinic + ';' + AppState.Patient.VisitDate + ';' + AppState.SvcCat;
//kt //codex original -->     Param[7].PType := literal;
//kt //codex original -->     Param[7].Value := '1';  // suppress commit logic
//kt //codex original -->     Param[8].PType := literal;
//kt //codex original -->     Param[8].Value := '1';   //NOASF
//kt //codex original -->     CallBroker;
//kt //codex original -->     NewNoteIEN := StrToIntDef(Piece(Results[0], U, 1), 0);
//kt //codex original -->   end;
var //kt //codex 11/27/26 -- begin mod --
  ErrMsg, Reply, VisitString: string;
  NewNoteIEN: Int64;
  NoteFields: TParamRecord;
begin
  NoteFields := TParamRecord.Create(nil);
  try
    NoteFields.PType := list;
    NoteFields.Mult['1202'] := AppState.Provider.DUZ;
    NoteFields.Mult['1301'] := AppState.Patient.VisitDate;
    NoteFields.Mult['1205'] := AppState.EClinic;
    VisitString := AppState.EClinic + ';' + AppState.Patient.VisitDate + ';' + AppState.SvcCat;
    // Suppress commit logic and autosave while creating the record.
    Reply := sCallV('TIU CREATE RECORD', [AppState.Patient.DFN, TitleIEN, AppState.Patient.VisitDate,
      AppState.EClinic, '', NoteFields, VisitString, '1', '1']);
    NewNoteIEN := StrToIntDef(Piece(Reply, U, 1), 0);
  finally
    NoteFields.Free;
  end; //kt //codex 11/27/26 -- end mod --
  if NewNoteIEN <> 0 then begin
    //kt //codex original --> SetText(ErrMsg, Lines, NewNoteIEN, 1);
    rTIU.SetText(ErrMsg, Lines, NewNoteIEN, 1, AppState.Patient.Name, AppState.Patient.DFN); //kt //codex 11/27/26
    if ErrMsg <> '' then begin
      NewNoteIEN := 0;
    end;
  end;
  result := inttostr(NewNoteIEN);
end;


function AddTIUCosigner(TIUIEN, CosignerDUZ : string) : string;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'TIU UPDATE ADDITIONAL SIGNERS';
//kt //codex original -->     Param[0].PType := literal;
//kt //codex original -->     Param[0].Value := TIUIEN;
//kt //codex original -->     Param[1].PType := list;
//kt //codex original -->     with Param[1] do begin
//kt //codex original -->       Mult['(1)'] := CosignerDUZ;
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original -->   Result := RPCBrokerV.strCall;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  Signers: TParamRecord;
begin
  Signers := TParamRecord.Create(nil);
  try
    Signers.PType := list;
    Signers.Mult['(1)'] := CosignerDUZ;
    Result := sCallV('TIU UPDATE ADDITIONAL SIGNERS', [TIUIEN, Signers]);
  finally
    Signers.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function DeleteTIUNote(TIUIEN : string) : string;
begin
  if TIUIEN='' then exit;
  result := sCallV('TIU DELETE RECORD', [TIUIEN]);
end;

function CompleteConsultRPC(ConsultNumber, NoteNumber, DUZ : string) : string;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original -->   RPCBrokerV.Results.Clear;
//kt //codex original -->   RPCBrokerV.ClearParameters := true;
//kt //codex original -->   RPCBrokerV.ClearResults := true;
//kt //codex original -->   RPCBrokerV.RemoteProcedure := 'ORAM CONCOMP';
//kt //codex original -->   RPCBrokerV.Param[0].Value := ConsultNumber;
//kt //codex original -->   RPCBrokerV.Param[0].PType := literal;
//kt //codex original -->   RPCBrokerV.Param[1].Value := NoteNumber;
//kt //codex original -->   RPCBrokerV.Param[1].PType := literal;
//kt //codex original -->   RPCBrokerV.Param[2].Value := DUZ;
//kt //codex original -->   RPCBrokerV.Param[2].PType := literal;
//kt //codex original -->   Result := RPCBrokerV.strCall;
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  Result := sCallV('ORAM CONCOMP', [ConsultNumber, NoteNumber, DUZ]);
end; //kt //codex 11/27/26 -- end mod --

procedure GetConsultList(DFN, ConsultService : string; OutSL : TStrings);
begin
  //kt //codex original --> OutSL.Clear;
  //kt //codex original --> CallV('ORAMX CONSULT',[DFN, ConsultService]);
  //kt //codex original --> OutSL.Assign(RPCBrokerV.Results);
  tCallV(OutSL, 'ORAMX CONSULT',[DFN, ConsultService]); //kt //codex 11/27/26
end;


function SignNote(NoteNumber, Clinic, UnencryptedSig : string) : boolean;
//kt moved from global scope into class and removed frmAnticoagulate
//Returns TRUE for success
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original -->     EncSig :string;
//kt //codex original -->     RPCResult,RPCMessage : string; //kt mod 12/17
//kt //codex original --> begin
//kt //codex original -->   Result := true; //default
//kt //codex original -->   with RPCBrokerV do begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'TIU UPDATE RECORD';
//kt //codex original -->     Param[0].PType := literal;
//kt //codex original -->     Param[0].Value := NoteNumber;
//kt //codex original -->     Param[1].PType := list;
//kt //codex original -->     with Param[1] do begin
//kt //codex original -->       Mult['(1205)'] := Clinic;
//kt //codex original -->       Mult['(1211)'] := Clinic;
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original -->   RPCResult := RPCBrokerV.strCall;
//kt //codex original -->   RPCResult := piece(RPCResult,'^',1);
//kt //codex original -->   RPCMessage := piece(RPCResult,'^',2);
//kt //codex original -->   if StrToInt(RPCResult) < 1 then begin//kt
var //kt //codex 11/27/26 -- begin mod --
  EncSig, RPCResult, RPCMessage: string;
  NoteFields: TParamRecord;
begin
  Result := True;
  NoteFields := TParamRecord.Create(nil);
  try
    NoteFields.PType := list;
    NoteFields.Mult['(1205)'] := Clinic;
    NoteFields.Mult['(1211)'] := Clinic;
    RPCResult := sCallV('TIU UPDATE RECORD', [NoteNumber, NoteFields]);
  finally
    NoteFields.Free;
  end;
  RPCMessage := Piece(RPCResult, U, 2);
  if StrToIntDef(Piece(RPCResult, U, 1), 0) < 1 then begin //kt //codex 11/27/26 -- end mod --
    InfoBox('Problem encountered saving note. Server replied:' + CRLF +
            '"'+RPCMessage+'"',
            'Problem saving note.', MB_OK or MB_ICONEXCLAMATION);
    Result := false;
  end else begin
    EncSig := Encrypt(UnencryptedSig);
    CallV('TIU SIGN RECORD',[Notenumber, EncSig]);
    //kt to do, put elsewhere!! --> if FTitle = IntakeNote then CompleteConsult ();
  end;
end;


function ValidESCode(const ACode: string): Boolean;
{ returns true if the electronic signature code in ACode is valid }
begin
  Result := sCallV('ORWU VALIDSIG', [Encrypt(ACode)]) = '1';
end;


function SignRecord(NoteNumber, EncSig: string) : boolean;
//Result : true if OK, false if problem.
var Temp : string;
begin
  Temp := sCallV('TIU SIGN RECORD',[NoteNumber,EncSig]);
  Result := (StrToIntDef(Temp,-1) = 0);
end;

procedure GetPercentInGoal(var Patient :TPatient; PctInGoalMode: tPctInGoalMode);
var tempS : string;
    NonComplex : string;
begin
  NonComplex := BOOL_0or1[PctInGoalMode = igmNonComplex];   //'1' means only calculate on non-complex patients
  TempS := sCallV('ORAM1 PCGOAL', [Patient.DFN, NonComplex]);
  Patient.PctINRInGoal := Piece(TempS, '^', 1);
  Patient.TotalINRValues := Piece(TempS, '^', 2);
end;


function GetPatientInfo(DFN : string; var Patient : TPatient) : boolean;
//Result: true if OK, or false if fatal problem.

  function InvalidPatient(var Patient : TPatient) : boolean;
  //Result : true = Invalid (problem), false = OK
  var
    PtCheck : tPtCheck;
  begin
    Result := false;
    PtCheck := PatientCheck(Patient.DFN);
    case PtCheck of
      tpcNotPatient: begin
            Patient.NewPatient := true;
            {
            if InfoBox('Patient is NOT in Anticoagulation database.' + CRLF +
                       'Add patient to file and continue?',
                       'New Anticoagulation Patient', MB_YESNO or MB_ICONQUESTION) <> mrYes then begin
              result := true;
            end;
            }
          end;
      tpcConfigNeeded: begin
            InfoBox('Anticoagulation Management parameters must be set' + CRLF +
                    'before patient data can be added', 'Configuration Required',
                    MB_OK or MB_ICONSTOP);
            result := true;
          end;
      tpcInvalid: begin
            InfoBox('Error determining patient registration status' + CRLF +
                    'before patient data can be added', 'Server Configuration Problem',
                    MB_OK or MB_ICONSTOP);
            result := true;
          end;
    end; //case

    if Patient.Locked then begin
      Infobox('Chart for ' + Patient.Name +' not accessible; in use by ' + Patient.LockUserName +
              '.', 'Chart Unavailable', MB_OK or MB_ICONSTOP);
      result := true;
    end;
  end;

var PtStr, TempS : string;
    s0, s1, s2, s3, s4, s5 : string;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  Patient.Clear;
  Result := true;
  PtStr := sCallV('ORAM PATIENT',[DFN]);
  //Result:  ;DFN^NAME^GENDER^ADMISSION^CURRENT DT/TIME (internal)^SSN^CURRENT DT/TIME (external)^CLINIC LOCATION^DTIME^APPTDT^DOB
	Patient.DFN  := piece(PtStr, '^', 1);
  if (Patient.DFN = '0') or (Patient.DFN = '') then begin
    InfoBox('No patient selected in your name.' + CRLF +
            'Please sign into CPRS and then activate this tool.',
            'No Patient Selected', MB_OK or MB_ICONSTOP);
    Result := false;
    exit;
  end;
  Patient.Name                := piece(PtStr, '^', 2);                     //NAME
  Patient.Gender              := piece(PtStr, '^', 3);                     //GENDER
  Patient.Admission           := piece(PtStr, '^', 4);                     //ADMISSION
  Patient.CurrentFMDT         := piece(PtStr, '^', 5);                     //CURRENT DT/TIME (internal)
  Patient.SSN                 := piece(PtStr, '^', 6);                     //SSN
  Patient.CurrentExtDT        := piece(PtStr, '^', 7);                     //CURRENT DT/TIME (external)
  Patient.ClinicIEN           := piece(PtStr, '^', 8);                     //CLINIC LOCATION
  Patient.TimeoutSeconds      := StrToIntDef(piece(PtStr, '^', 9), 300);   //DTIME
  Patient.VisitDate           := piece(PtStr, '^', 10);                    //APPTDT, as returned from $$GETAPPT^ORAM(DFN,+PLOC)
  Patient.DOB                 := FMDTStrToDateTime(piece(PtStr, '^', 10)); //Patient DOB (FM format)
  Patient.NewPatient          := (StrToIntDef(Patient.DFN,0) <= 0);

  //format SSN
  TempS := ReplaceStr(Patient.SSN, '-', ''); //first ensure doesn't already have '-'
  //Insert('-', TempS, 4);
  //Insert('-', TempS, 7);
  Patient.SSN := TempS;

  if Patient.Gender = 'M' then Patient.Greeting := 'Mr. ';
  if Patient.Gender = 'F' then Patient.Greeting := 'Ms. ';

  Patient.NiceName := Piece(Patient.Name, ',', 2) + ' ' + Piece(Patient.Name, ',', 1);
  TempS := Patient.CurrentExtDT;
  while Length(TempS) < 8 do TempS := TempS + ' ';
  Patient.PaddedNowDateStr := TempS;

  //Patient.ClinicIEN := piece(Patient.ClinicLoc, ';', 1);

  //======================================================================

  PtStr := sCallV('ORAM3 PTADR', [DFN]);
  Patient.Addr_Street_Line1   := Trim(piece(PtStr, '^', 1));
  Patient.Addr_Street_Line2   := Trim(piece(PtStr, '^', 2));
  Patient.Addr_Street_Line3   := Trim(piece(PtStr, '^', 3));
  Patient.Addr_City           := piece(PtStr, '^', 4);
  Patient.Addr_State          := piece(PtStr, '^', 5);
  Patient.Addr_ZIP            := piece(PtStr, '^', 6);
  Patient.Addr_Bad_Code       := piece(PtStr, '^', 7);
  Patient.Addr_Is_Temp        := (piece(PtStr, '^', 8) = '.121');
  if (Patient.Addr_Street_Line2 = '') and (Patient.Addr_Street_Line3 <> '') then begin
    Patient.Addr_Street_Line2 := Patient.Addr_Street_Line3;
    Patient.Addr_Street_Line3 := '';
  end;

  //======================================================================

  TempS := sCallV('ORAM3 PTFONE',[Patient.DFN]);
  Patient.HomePhone := Piece(TempS, '^', 1);
  Patient.WorkPhone := Piece(TempS, '^', 2);

  //======================================================================

  if not Patient.NewPatient then begin
    //kt //codex 11/27/26 -- prior code below --
    //kt //codex original -->     CallV('ORAM1 ACDATA', [Patient.DFN]);
    //kt //codex original -->     if RPCBrokerV.Results.Count > 0 then s0 := RPCBrokerV.Results[0] else s0 := '';
    //kt //codex original -->     if RPCBrokerV.Results.Count > 1 then s1 := RPCBrokerV.Results[1] else s1 := '';
    //kt //codex original -->     if RPCBrokerV.Results.Count > 2 then s2 := RPCBrokerV.Results[2] else s2 := '';
    //kt //codex original -->     if RPCBrokerV.Results.Count > 3 then s3 := RPCBrokerV.Results[3] else s3 := '';
    //kt //codex original -->     if RPCBrokerV.Results.Count > 4 then s4 := RPCBrokerV.Results[4] else s4 := '';
    //kt //codex original -->     if RPCBrokerV.Results.Count > 5 then s5 := RPCBrokerV.Results[5] else s5 := '';
    BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
    try
      tCallV(BrokerResults, 'ORAM1 ACDATA', [Patient.DFN]);
      if BrokerResults.Count > 0 then begin
        s0 := BrokerResults[0];
      end;
      if BrokerResults.Count > 1 then begin
        s1 := BrokerResults[1];
      end;
      if BrokerResults.Count > 2 then begin
        s2 := BrokerResults[2];
      end;
      if BrokerResults.Count > 3 then begin
        s3 := BrokerResults[3];
      end;
      if BrokerResults.Count > 4 then begin
        s4 := BrokerResults[4];
      end;
      if BrokerResults.Count > 5 then begin
        s5 := BrokerResults[5];
      end;
    finally
      BrokerResults.Free;
    end; //kt //codex 11/27/26 -- end mod --

    //RESULT(0) = 0 <-- if new patient
    //            line1^line2^line3^...  <-- SPECIAL INSTRUCTIONS text
    if S0 <> '0' then PiecesToList(S0, '^', Patient.SpecialInstructionsSL);

    //RESULT(1) = line1^line2^line3^...  <-- RISK FACTORS text
    PiecesToList(S1, '^', Patient.RiskFactorsSL);

    //RESULT(2) = line1^line2^line3^...  <-- MSG WITH text
    PiecesToList(S2, '^', Patient.PersonsOKForMsgSL);

    //RESULT(3) = <zero node>^<six node>    Pieces 1-20 are ZeroNode
    //                                      Pieces 21-25 map to pieces 1-5 in <Six node>
    //Patient.PatientIEN :=                    piece(s3, '^', 1 );  //<--- not needed. This is just DFN being returned
    Patient.GoalINR :=                         piece(s3, '^', 2 );
    TempS :=                                   piece(s3, '^', 3 );
    Patient.Indication_Text :=                 piece(TempS,'=',1);
    Patient.Indication_ICDCode :=              piece(TempS,'=',2);
    Patient.ScheduledLabDateStr :=             piece(s3, '^', 4 );
    Patient.NextScheduledINRCheckDate :=       StrToDateTimeDef(Patient.ScheduledLabDateStr, 0);
    Patient.StartDate :=                       piece(s3, '^', 5 );
    Patient.StopDate :=                        piece(s3, '^', 6 );
    Patient.ExpectedTreatmentDuration :=       piece(s3, '^', 7 );
    Patient.SignedAgreement :=                (piece(s3, '^', 8 ) = 'Y');
    Patient.Orientation :=                     piece(s3, '^', 9 );
    Patient.Complexity :=                      tPatientComplexity(StrToIntDef(piece(s3, '^', 10), 0));
    Patient.MsgPhone :=                        tMessagePhone(StrToIntDef(piece(s3, '^', 11), 0));
    Patient.AM_Meds :=                         tAMMeds(StrToIntDef(piece(s3, '^', 12), 0));
    Patient.SaveMode :=                        tSaveMode(IfThen(piece(s3, '^', 13) = 'TEMPSAVE', ord(tsmTempSave), ord(tsmSave)));
    Patient.FeeBasis :=                        tFeeBasis(StrToIntDef(piece(s3, '^', 14), 0));
    Patient.FeeBasisExpiration :=              StrToDateDef(piece(s3, '^', 15), 0);
    Patient.FeeBasisEvaluatedBy :=             piece(s3, '^', 16);
    Patient.StandingLabOrderExpirationDate :=  StrToDateDef(piece(s3, '^', 17), 0);   //expiration date for outside lab agreement.
    Patient.ReminderDate :=                    StrToDateDef(piece(s3, '^', 18), 0);
    Patient.Locked :=                         (piece(piece(s3, '^', 19), '|', 1) = '1');
    Patient.LockUserName :=                    piece(piece(s3, '^', 19), '|', 2);
    TempS :=                                   piece(s3, '^', 21);
    Patient.DrawRestrictionsArray[dayMon] :=  (Pos('1', TempS) > 0);
    Patient.DrawRestrictionsArray[dayTue] :=  (Pos('2', TempS) > 0);
    Patient.DrawRestrictionsArray[dayWed] :=  (Pos('3', TempS) > 0);
    Patient.DrawRestrictionsArray[dayThur]:=  (Pos('4', TempS) > 0);
    Patient.DrawRestrictionsArray[dayFri] :=  (Pos('5', TempS) > 0);
    Patient.NextDayCallback :=                 piece(s3, '^', 20);
    //Begining of SixNode pieces
    Patient.RestrictLabDraws :=                piece(s3, '^', 22);        //6;1
    Patient.ClinicIEN :=                       piece(s3, '^', 23);        //6;2   //this is a pointer
    Patient.Complex :=                         piece(s3, '^', 24);        //6;3
    Patient.OutsideHctOrHgb :=                 piece(s3, '^', 25);        //6;4
    Patient.Needs_LMWH_Bridging :=            (piece(s3, '^', 26) = '1'); //6;5

    //RESULT(4) = line1^line2^line3^...  <-- REMINDER
    PiecesToList(S4, '^', Patient.ReminderTextSL);

    //RESULT(5) = <0 or 1>^line1^line2^line3^...  <-- BRIDGING COMMENTS text
    //            0/1 is ELIGIBLE FOR LMWH BRIDGING field  (could also be "")
    s5 := pieces(s5, '^', 2, NumPieces(s5, '^'));
    PiecesToList(S5, '^', Patient.BridgingCommentsSL);

    //======================================================================

    TempS := sCallV('ORAM2 SHOWRATE', [Patient.DFN]);
    Patient.PctNoShow := piece(TempS, '^', 1);
    Patient.TotalVisits := Piece(TempS, '^', 2);

    TempS  := GetHctOrHgbStr(Patient.DFN, Patient.HgbFlag);
    Patient.HctOrHgbValue := Piece(TempS, '^', 1);
    Patient.HctOrHgbDate  := Piece(TempS, '^', 2);

    //To Do TEMP!! RESTORE WHEN DONE DEBUGGING!! --> Patient.Lock(Provider.DUZ);

  end; //not Patient.NewPatient

  Result := not InvalidPatient(Patient);  //Will set Patient.NewPatient if patient not already in database.  Also checks if patient locked.
end;

function PatientCheck(DFN : string) : tPtCheck;
var PtChk : string;
    Num : integer;
begin
  Result := tpcInvalid;
  PtChk := sCallV('ORAM1 PTCHECK', [DFN]);
  Num := StrToIntDef(PtChk, 0);
  case Num of
    0:   Result := tpcIsPatient;
    1:   Result := tpcNotPatient;
    99:  Result := tpcConfigNeeded;
  end;
end;


function GetParametersByRPC(DUZ, ClinicLoc: string; Parameters: TParameters) : boolean;
//Result: true if OK, or false if problem.
//Input: ClinicLoc  e.g. '17;SC('
//kt //codex original --> var   ClinicParams: TStrings;
var   ClinicParams: TStringList; //kt //codex 11/27/26
      s0,s1,s2  : string;
      TMG       : string;
      ResultStr : string;
      temp      : string;
begin
  Result := false; //default to failure
  Parameters.Clear;

  //kt //codex original --> CallV('ORAMSET GET',[ClinicLoc]);
  {  //BELOW IS LISTING OF THE PXRM PARAMETER NAMES USED TO RETURN EACH DATA POINT.

	S0    piece  1      from param "ORAM CLINIC NAME"
        piece  2      from param "ORAM TEAM LIST (ALL)"
        piece  3      from param "ORAM TEAM LIST (COMPLEX)"
        piece  4      from param "ORAM INITIAL NOTE"
        piece  5      from param "ORAM INTERIM NOTE"
        piece  6      from param "ORAM DISCHARGE NOTE"  (NOTE: see #15 for missed appt note)
        piece  7      from param "ORAM CPT FOR SIMPLE PHONE"
        piece  8      from param "ORAM CPT FOR SUBSEQUENT VISIT"
        piece  9      from param "ORAM CPT FOR COMPLEX PHONE"
        piece 10      from param "ORAM CPT FOR ORIENTATION"
        piece 11      from param "ORAM CPT FOR INITIAL VISIT"
        piece 12      from param "ORAM CONSULT LINK ENABLED"
        piece 13      from param "ORAM PCE LINK ENABLED"
        piece 14      from param "ORAM CPT FOR LETTER TO PT"
        piece 15      from param "ORAM MISSED APPT NOTE"  //kt mod.  Was unused before.
        piece 16      from param "ORAM ADDRESS LINE 1"
        piece 17      from param "ORAM ADDRESS LINE 2"
        piece 18      from param "ORAM ADDRESS LINE 3"

	S1    piece  1      from param "ORAM SIGNATURE BLOCK NAME"
        piece  2      from param "ORAM SIGNATURE BLOCK TITLE"
        piece  3      from param "ORAM POINT OF CONTACT NAME"
        piece  4      from param "ORAM CLINIC PHONE NUMBER" | "ORAM CLINIC FAX NUMBER"
        piece  5      from param "ORAM MEDICAL CENTER NAME"
        piece  6      from param "ORAM DEFAULT PILL STRENGTH"
        piece  7      from param "ORAM INCL TIME W/NEXT INR DATE"
        piece  8      from param "ORAM TOLL FREE PHONE"

	S2    piece  1
          subpiece 1  from param "ORAM VISIT LOCATION"
          subpiece 2  from param "ORAM PHONE CLINIC"
          subpiece 3  from param "ORAM NON-COUNT LOCATION"
        piece  2
          subpiece 1  from param "ORAM INR QUICK ORDER"
          subpiece 2  from param "ORAM CBC QUICK ORDER"
        piece  3      (USER'S INSTITUTION)
        piece  4      from param "ORAM DSS UNIT"
        piece  5      from param "ORAM DSS ID"
        piece  6      from param "ORAM CONSULT REQUEST SERVICE"
        piece  7
          subpiece  1 from param "ORAM HCT/HGB REFERENCE"  <-- piece 1 of this
          subpiece  2 from param "ORAM HCT/HGB REFERENCE"  <-- piece 1 of this
        piece  8      from param "ORAM RAV FILE PATH"
        piece  9      from param "ORAM AUTO PRIMARY INDICATION"   <-- icd code
        piece 10      (ICD description) <-- from piece 9
  }


  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   if RPCBrokerV.Results[0] = '0' then begin
  //kt //codex original -->     InfoBox('Anticoagulation Management Parameters must be set prior to using this program.',
  //kt //codex original -->             'Configuration Required', MB_OK or MB_ICONSTOP);
  //kt //codex original -->     exit;
  //kt //codex original -->   end else with Parameters do begin
  //kt //codex original -->     ClinicParams := RPCBrokerV.Results;
  //kt //codex original -->     if ClinicParams.count > 0 then s0 := ClinicParams[0]; //kt converted to shorter string
  //kt //codex original -->     if ClinicParams.count > 1 then s1 := ClinicParams[1]; //kt converted to shorter string
  //kt //codex original -->     if ClinicParams.count > 2 then s2 := ClinicParams[2]; //kt converted to shorter string
  //kt //codex original -->     if ClinicParams.count > 4 then TMG:= ClinicParams[4]; //kt added. Left [3] for possible future VA expansion
  ClinicParams := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(ClinicParams, 'ORAMSET GET', [ClinicLoc]);
    if (ClinicParams.Count = 0) or (ClinicParams[0] = '0') then begin
      InfoBox('Anticoagulation Management Parameters must be set prior to using this program.',
              'Configuration Required', MB_OK or MB_ICONSTOP);
      Exit;
    end;
    s0 := ClinicParams[0];
    if ClinicParams.Count > 1 then begin
      s1 := ClinicParams[1];
    end;
    if ClinicParams.Count > 2 then begin
      s2 := ClinicParams[2];
    end;
    if ClinicParams.Count > 4 then begin
      TMG := ClinicParams[4];
    end;
  finally
    ClinicParams.Free;
  end;

  with Parameters do begin //kt //codex 11/27/26 -- end mod --
    RawData0                            := s0;
    RawData1                            := s1;
    RawData2                            := s2;
    ConsultCtrl                         := StrToIntDef(Piece(s0, '^', 12),999);
    if ConsultCtrl = 1 then
      ConsultService                    := Piece(s2, '^', 6);
    SiteHead                            := Piece(s1, '^', 5);
    SiteName                            := Piece(s0, '^', 1);
    DefaultPillStrength                 := StrToFloatDef(Piece(s1, '^', 6), 5);
    LetterINRTime                       := Piece(s1, '^', 7);
    if LetterINRTime = '' then
      LetterINRTime                     := '0';
    InclINRTime                         := (LetterINRTime = '1');
    ListName                            := SiteName;  ///in case site name is changed, this is the original site
    SiteAddA                            := Piece(s0, '^', 16);
    SiteAddB                            := Piece(s0, '^', 17);
    SiteAddC                            := Piece(s0, '^', 18);
    ClinicName                          := Piece(s1, '^', 3);
    ClinicPhone                         := Piece(Piece(s1, '^', 4), '|', 1);
    ClinicFAX                           := Piece(Piece(s1, '^', 4), '|', 2);
    TollFreePhone                       := Piece(s1,'^', 8);
    SigName                             := Piece(s1, '^', 1);
    SigTitle                            := Piece(s1, '^', 2);
    IntakeNoteIEN                       := Piece(s0, '^', 4);   //IEN of note TITLE
    InterimNoteIEN                      := Piece(s0, '^', 5);   //IEN of note TITLE
    DischargeNoteIEN                    := Piece(s0, '^', 6);   //IEN of note TITLE
    MissedApptNoteIEN                   := Piece(s0, '^', 15);  //IEN of note TITLE
    SimplePhoneCPT                      := Piece(s0, '^', 7);
    SubsequentVisitCPT                  := Piece(s0, '^', 8);
    ComplexPhoneCPT                     := Piece(s0, '^', 9);
    InitialVisitCPT                     := Piece(s0, '^', 11);
    OrientationClassCPT                 := Piece(s0, '^', 10);
    PatientLetterCPT                    := Piece(s0, '^', 14);
    INRQuickOrder                       := '';
    CBCQuickOrder                       := '';
    VisitClinic                         := Piece(Piece(s2, '^', 1), '|', 1);
    PhoneClinic                         := Piece(Piece(s2, '^', 1), '|', 2);
    NonCountClinic                      := Piece(Piece(s2, '^', 1), '|', 3);
    StationNumber                       := Piece(s2, '^', 3);
    DSSUnit                             := Piece(s2, '^', 4);
    DSSId                               := Piece(s2, '^', 5);
    NetworkPath                         := Piece(s2, '^', 8);
    AutoPrimaryIndicationCode           := Piece(s2, '^', 9);
    AutoPrimaryIndicationText           := Piece(s2, '^', 10);
    Str0Pce13                           := Piece(s0, '^', 13);
    Str2Pce2                            := Piece(s2, '^', 2);

    INRQuickOrder                       := Piece(Piece(s2, '^', 2), '|', 1);
    if INRQuickOrder = '0' then
      INRQuickOrder                     := '';
    CBCQuickOrder                       := Piece(Piece(s2, '^', 2), '|', 2);
    if CBCQuickOrder = '0' then
      CBCQuickOrder                     := '';

    if Piece(TMG,'^',1)='TMG' then begin
      Temp                       := Piece(TMG,'^',2);
      TMGSaveINRIntoLabPackage   := (Temp='1') or (Temp = 'Y') or (Temp = 'YES') or
                                    (Temp = 'T') or (Temp = 'TRUE') ;         //From Param TMG ORAM SAVE INR TO LAB PAK
      TMGSaveINRLabSpecimenIEN61 := Piece(TMG,'^',3);                         //From Param TMG ORAM SAVE INR SPEC IEN61
      TMGSaveINRLabIEN60         := Piece(TMG,'^',4);                         //From Param TMG ORAM SAVE INR LAB IEN60
      TMGSaveHgbLabIEN60         := Piece(TMG,'^',5);                         //From Param TMG ORAM SAVE HGB LAB IEN60
      TMGSaveHctLabIEN60         := Piece(TMG,'^',6);                         //From Param TMG ORAM SAVE HCT LAB IEN60
    end else begin
      TMGSaveINRIntoLabPackage   := False;
      TMGSaveINRLabSpecimenIEN61 := '';
      TMGSaveINRLabIEN60         := '';
      TMGSaveHgbLabIEN60         := '';
      TMGSaveHctLabIEN60         := '';
    end;

  end; //else

  //kt added part below.
  with Parameters do begin
    ResultStr := '-1^Unknown Error';
    //kt //codex original --> CallV('TMG ORAM GET TEMPL ENTRIES',[DUZ]);
    Temp := sCallV('TMG ORAM GET TEMPL ENTRIES', [DUZ]); //kt //codex 11/27/26
    //Result:  1^OK^<IEN>;<TemplateName>^<IEN>;<TemplateName>^<IEN>;<TemplateName>^<IEN>;<TemplateName>^<IEN>;<TemplateName>
    //         or -1^Error message
    //   piece#:    3 -- IEN for Intake Note Template (TIU TEMPLATE #8927);<TemplateName>
    //              4 -- IEN for Interim Note Template (TIU TEMPLATE #8927);<TemplateName>
    //              5 -- IEN for DC Note Template (TIU TEMPLATE #8927);<TemplateName>
    //              6 -- IEN for Missed Appt Template (TIU TEMPLATE #8927);<TemplateName>
    //              7 -- IEN for Note for Patient Template (TIU TEMPLATE #8927);<TemplateName>


    //kt //codex 11/27/26 -- prior code below --
    //kt //codex original -->     if RPCBrokerV.Results.Count >= 1 then ResultStr := RPCBrokerV.Results[0];
    if Temp <> '' then begin //kt //codex 11/27/26 -- begin mod --
      ResultStr := Temp;
    end; //kt //codex 11/27/26 -- end mod --
    if piece(ResultStr,'^',1) <> '1' then begin
      InfoBox('Error getting note templates.' + CRLF +
              'Message:' + piece(ResultStr,'^',2) + CRLF +
              'Application will exit now.',
              'RPC Error', MB_OK or MB_ICONSTOP);
      exit;
    end;
    temp := piece(ResultStr,'^',3);
    IENIntakeNoteTemplate :=          piece(temp,';',1);
    NameIntakeNoteTemplate :=         piece(temp,';',2);
    temp := piece(ResultStr,'^',4);
    IENInterimNoteTemplate :=         piece(temp,';',1);
    NameInterimNoteTemplate :=        piece(temp,';',2);
    temp := piece(ResultStr,'^',5);
    IENDCNoteTemplate :=              piece(temp,';',1);
    NameDCNoteTemplate :=             piece(temp,';',2);
    temp := piece(ResultStr,'^',6);
    IENMissedApptNoteTemplate :=      piece(temp,';',1);
    NameMissedApptNoteTemplate :=     piece(temp,';',2);
    temp := piece(ResultStr,'^',7);
    IENNoteForPatientNoteTemplate :=  piece(temp,';',1);
    NameNoteForPatientNoteTemplate := piece(temp,';',2);
  end;
  result := true; //OK if we got this far
end;


//procedure SetIndicatorsRPC(Parameters : TParameters; OutStrings : TStrings);
function FillIndicationsFromRPC(Parameters : TParameters; cbo : TComboBox) : boolean;
//Result : True = success, False = problem.
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var i: Integer;
//kt //codex original -->     SL : TStringList;
//kt //codex original --> begin
//kt //codex original -->   Result := true;
//kt //codex original -->   //Populate Indicators Combo Box
//kt //codex original -->   CallV('ORAMSET INDICS', []);
//kt //codex original -->   if RPCBrokerV.Results[0] <> '0' then begin
//kt //codex original -->     SL := TStringList(cbo.Tag); if not Assigned(SL) then exit;
//kt //codex original -->     SL.Clear;
//
//kt //codex original -->     for i := 0 to RPCBrokerV.Results.Count - 1 do begin
//kt //codex original -->       if (Parameters.AutoPrimaryIndicationCode = '') or
//kt //codex original -->          (Parameters.AutoPrimaryIndicationCode <> Piece(RPCBrokerV.Results[i], '^', 2)) then begin
//kt //codex original -->         SL.Add(RPCBrokerV.Results[i]);
//kt //codex original -->       end;
//kt //codex original -->     end;
//kt //codex original -->     SL.Add('Other');
//kt //codex original -->     cboLoadFromTagItems(cbo,[1]);
//kt //codex original -->   end else if RPCBrokerV.Results[0] = '0' then begin
//kt //codex original -->     InfoBox('ORAM INDICATIONS FOR CARE Parameter is corrupt.' + CRLF + 'Contact IRM.', 'Configuration Required', MB_OK or MB_ICONSTOP);
//kt //codex original -->     Result := false;
//kt //codex original -->     exit;
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  i: Integer;
  SL, BrokerResults: TStringList;
begin
  Result := True;
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORAMSET INDICS', []);
    if (BrokerResults.Count = 0) or (BrokerResults[0] = '0') then begin
      InfoBox('ORAM INDICATIONS FOR CARE Parameter is corrupt.' + CRLF + 'Contact IRM.',
              'Configuration Required', MB_OK or MB_ICONSTOP);
      Exit(False);
    end;
    SL := TStringList(cbo.Tag);
    if not Assigned(SL) then begin
      Exit;
    end;
    SL.Clear;
    for i := 0 to BrokerResults.Count - 1 do begin
      if (Parameters.AutoPrimaryIndicationCode = '') or
         (Parameters.AutoPrimaryIndicationCode <> Piece(BrokerResults[i], U, 2)) then begin
        SL.Add(BrokerResults[i]);
      end;
    end;
    SL.Add('Other');
    cboLoadFromTagItems(cbo, [1]);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure GetProviderInfo(var Provider : TProvider);
var y : string;
begin
  y := sCallV('ORAM PROVIDER',[]);
  Provider.DUZ := Piece(y, '^', 1);
  Provider.Name := Piece(y, '^', 2);
  Provider.Initials := Piece(y, '^', 3);
  Provider.DefaultCosigner := GetDefaultCosignerForCurrentUser(); //format: IEN^Name

  Provider.HasOrESKey := HasKey('ORES');
  Provider.HaOrElseKey := HasKey('ORELSE');
  Provider.HasOrProviderKey := HasKey('PROVIDER');

  if Provider.HasOrESKey or (Provider.HaOrElseKey and Provider.HasOrProviderKey) then begin
    Provider.CosignNeeded := false;
  end else begin
    Provider.CosignNeeded := true;
  end;
end;

function GetClinicsList(cbo : TComboBox; Patient : TPatient) : boolean;
//Result: true if OK, or false if parameters need to be set up.
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var RPCResult : string;
//kt //codex original -->     SL : TStringList;
//kt //codex original --> begin
//kt //codex original -->   Result := false;    //default to failure
//kt //codex original -->   SL := TStringList(cbo.Tag); if not Assigned(SL) then exit;
//kt //codex original -->   SL.Clear;
//kt //codex original -->   //get list of established AC Clinics
//kt //codex original -->   CallV('ORAMSET GETCLINS',[]);
//kt //codex original -->   //Resulting format:
//kt //codex original -->   //  OUT(0)=1     <--- list count
//kt //codex original -->   //  OUT(1)="Family Physicians^17;SC("
//kt //codex original -->   //  ...
//kt //codex original -->   RPCResult := '0';  //default to RPC error state
//kt //codex original -->   Result := true;    //default to success
//kt //codex original -->   if RPCBrokerV.Results.count > 0 then begin
//kt //codex original -->     RPCResult := RPCBrokerV.Results[0];
//kt //codex original -->     RPCBrokerV.Results.Delete(0);
//kt //codex original -->   end;
//kt //codex original -->   if RPCResult = '0' then exit;
//
//kt //codex original -->   SL.Assign(RPCBrokerV.Results);
var //kt //codex 11/27/26 -- begin mod --
  RPCResult: string;
  SL: TStringList;
begin
  Result := False;
  SL := TStringList(cbo.Tag);
  if not Assigned(SL) then begin
    Exit;
  end;
  SL.Clear;
  tCallV(SL, 'ORAMSET GETCLINS', []);
  // The first row is a count; subsequent rows contain the clinic names and IENs.
  Result := True;
  if SL.Count = 0 then begin
    Exit;
  end;
  RPCResult := SL[0];
  SL.Delete(0);
  if RPCResult = '0' then begin
    SL.Clear;
    Exit;
  end; //kt //codex 11/27/26 -- end mod --
  cboLoadFromTagItems(cbo, [1]);
  if SL.Count > 0 then begin
    Patient.ClinicLoc := Piece(SL[0], '^', 2);
    Patient.ClinicIEN := Piece(Patient.ClinicLoc, ';', 1);
    Patient.ClinicName := Piece(SL[0], '^', 1);
  end else begin
    InfoBox('Anticoagulation Management Parameters must be set' + CRLF +
            'prior to using this program.',
            'Configuration Required', MB_OK or MB_ICONSTOP);
    Result := false;
  end;
end;

procedure GetEligibleCosignersList(FromName : string; OutSL : TStrings);
begin
  //kt //codex original --> CallV('ORWTPP GETCOS',[UpperCase(FromName),1,'']);
  //kt //codex original --> OutSL.Assign(RPCBrokerV.Results);
  tCallV(OutSL, 'ORWTPP GETCOS',[UpperCase(FromName),1,'']); //kt //codex 11/27/26
end;


function GetHctOrHgbStr(DFN: string; var HgbFlag : boolean) : string;
//To Do: check server code to see if it is getting Hgb/Hct data out of flowsheets and/or lab data.
var s : string;
begin
  Result := sCallV('ORAM HCT', [DFN]);
  s := UpperCase(Piece(Result, '^', 3));
  HgbFlag := (Contains(s, 'HGB') or Contains(s, 'HEMOGLOBIN'));
end;


procedure GetPastINRValues(DFN : string; AppState : TAppState);
//NOTE: I think this gets INR values from LAB package, not from prior
//  INR entries from flow sheets.
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORAM INR', [DFN]);
  //kt //codex original --> 	//   RESULT(0)=<INR VALUE>^^<external date>^<$H date>
  //kt //codex original --> 	//   RESULT(1)=<INR VALUE>^^<external date>^<$H date>
  //kt //codex original --> 	//   RESULT(#) ...
  //kt //codex original -->   AppState.PastINRValues.ParseFromRPCData(RPCBrokerV.Results);
  //kt //codex original -->   AppState.PastINRValues.Sort();
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORAM INR', [DFN]);
    //   RESULT(0)=<INR VALUE>^^<external date>^<$H date>
    //   RESULT(1)=<INR VALUE>^^<external date>^<$H date>
    //   RESULT(#) ...
    AppState.PastINRValues.ParseFromRPCData(BrokerResults);
    AppState.PastINRValues.Sort();
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;


procedure FormatINRValues(InputStr : string; OutSL : TStringList);
//Expected format of InputStr: '<INR VALUE>^<DATE>^<INR VALUE>^<DATE>' (may repeat as many times as needed)
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var s : string;
//kt //codex original -->     i : integer;
//kt //codex original -->     INR : string;
//kt //codex original -->     //tempDate: string;
//kt //codex original -->     //DTH : string; //$H format date
//kt //codex original --> begin
//kt //codex original -->   //INRARR := TStringList.Create;
//kt //codex original -->   CallV('ORAM1 OUTINR',[InputStr]);
//kt //codex original -->   //   RESULT(#)= <INR VALUE>^<$H DATE>^<EXTERNAL DATE>
//kt //codex original -->   //   RESULT(#)= <INR VALUE>^<$H DATE>^<EXTERNAL DATE>
//kt //codex original -->   try
//kt //codex original -->     OutSL.Clear;
//kt //codex original -->     for i := 0 to RPCBrokerV.Results.Count - 1 do begin
//kt //codex original -->       s := RPCBrokerV.Results[i];
//kt //codex original -->       INR := Piece(s, '^', 1);
//kt //codex original -->       //DTH := Piece(s, '^', 2);
//kt //codex original -->       //TempDate := Piece(s, '^', 3);
//kt //codex original -->       if Pos('>', INR) > 0 then INR := Piece(INR, '>', 2);
//kt //codex original -->       if Pos('<', INR) > 0 then INR := Piece(INR, '<', 2);
//kt //codex original -->       if StrToFloatDef(INR, -1) = -1 then INR := '-1';
//kt //codex original -->       SetPiece(s, '^', 1, INR);
//kt //codex original -->       OutSL.Add(s);
//kt //codex original -->     end;// end i for
//kt //codex original -->   except
//kt //codex original -->     on EBrokerError do begin
//kt //codex original -->       InfoBox('A problem was encountered communicating with the servers.',
//kt //codex original -->               'Connection Error', MB_OK or MB_ICONERROR);
//kt //codex original -->     end;
//kt //codex original -->   end; {try}
//kt //codex original --> end;
var s : string; //kt //codex 11/27/26 -- begin mod --
    i : integer;
    INR : string;
    BrokerResults: TStringList;
    //tempDate: string;
    //DTH : string; //$H format date
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORAM1 OUTINR', [InputStr]);
    //   RESULT(#)= <INR VALUE>^<$H DATE>^<EXTERNAL DATE>
    //   RESULT(#)= <INR VALUE>^<$H DATE>^<EXTERNAL DATE>
    try
      OutSL.Clear;
      for i := 0 to BrokerResults.Count - 1 do begin
        s := BrokerResults[i];
        INR := Piece(s, '^', 1);
        //DTH := Piece(s, '^', 2);
        //TempDate := Piece(s, '^', 3);
        if Pos('>', INR) > 0 then INR := Piece(INR, '>', 2);
        if Pos('<', INR) > 0 then INR := Piece(INR, '<', 2);
        if StrToFloatDef(INR, -1) = -1 then INR := '-1';
        SetPiece(s, '^', 1, INR);
        OutSL.Add(s);
      end;// end i for
    except
      on EBrokerError do begin
        InfoBox('A problem was encountered communicating with the servers.',
                'Connection Error', MB_OK or MB_ICONERROR);
      end;
    end; {try}
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function NoteTitleRequiresCoSignature(ATitle : string; Provider : TProvider): boolean;
begin
  //RPC retuns '1' or '0'
  Result := (sCallV('TIU REQUIRES COSIGNATURE', [ATitle, 0, Provider.DUZ]) = '1');
end;

function HasKey(KeyName : string) : boolean;
begin
  Result := (sCallV('ORWU HASKEY', [KeyName]) = '1');
end;

procedure LockPatient(DFN, DUZ : string);
begin
  CallV('ORAM1 LOCK',[DFN + '^' + DUZ]);
end;

function UnlockPatient(DFN : string) : string;
begin
  Result := sCallV('ORAM1 UNLOCK',[DFN]); //OK if not previously locked, or if new patient.
end;

procedure GetTemplateText(TemplateIEN, DFN, VSTR: string; SL : TStringList);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //GetUnprocessedTemplateText(TemplateIEN, SL);
  //ProcessTemplateText(SL);
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('TMG ORAM GET TEMPLATE TEXT', [TemplateIEN, DFN, VSTR]);
  //kt //codex original -->   if RPCBrokerV.Results.Count > 0 then RPCBrokerV.Results.Delete(0);
  //kt //codex original -->   SL.Assign(RPCBrokerV.Results);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'TMG ORAM GET TEMPLATE TEXT', [TemplateIEN, DFN, VSTR]);
    if BrokerResults.Count > 0 then begin
      BrokerResults.Delete(0);
    end;
    SL.Assign(BrokerResults);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

function GetDefaultCosignerForCurrentUser : string;
//Result:  IEN^Name
begin
  result := sCallV('ORWTPP GETDCOS',[]);
end;

function OrderIt(AppState : TAppState; code: string): string;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'ORAM ORDER';
//kt //codex original -->     Param[0].PType := literal;
//kt //codex original -->     Param[0].Value := AppState.Patient.DFN;
//kt //codex original -->     Param[1].PType := literal;
//kt //codex original -->     Param[1].Value := AppState.Provider.DUZ;        //Provider ID
//kt //codex original -->     Param[2].PType := literal;
//kt //codex original -->     Param[2].Value := AppState.EClinic;   //Location Anticoag clinic
//kt //codex original -->     Param[3].PType := literal;
//kt //codex original -->     //Quick Order Dialog
//kt //codex original -->     if code = 'INR' then
//kt //codex original -->       Param[3].Value := AppState.Parameters.INRQuickOrder
//kt //codex original -->     else if code = 'CBC' then
//kt //codex original -->       Param[3].Value := AppState.Parameters.CBCQuickOrder;
//kt //codex original -->     Param[4].PType := literal;
//kt //codex original -->     Param[4].Value := AppState.Patient.NextScheduledINRCheckDateTimeStr; //Collection Date/time
//kt //codex original -->     Call;
//kt //codex original -->     if Piece(Result, '^', 1) = '0' then begin
//kt //codex original -->       InfoBox(Piece(Result, '^', 2), 'Order Failed!', MB_OKCANCEL or MB_ICONERROR);
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  QuickOrder: string;
begin
  QuickOrder := '';
  if code = 'INR' then begin
    QuickOrder := AppState.Parameters.INRQuickOrder;
  end else if code = 'CBC' then begin
    QuickOrder := AppState.Parameters.CBCQuickOrder;
  end;
  Result := sCallV('ORAM ORDER', [AppState.Patient.DFN, AppState.Provider.DUZ, AppState.EClinic,
    QuickOrder, AppState.Patient.NextScheduledINRCheckDateTimeStr]);
  if Piece(Result, U, 1) = '0' then begin
    InfoBox(Piece(Result, U, 2), 'Order Failed!', MB_OKCANCEL or MB_ICONERROR);
  end;
end; //kt //codex 11/27/26 -- end mod --


procedure SetPatientCareEncounterInfo(AppState : TAppState; CosignerDUZ : string);
//kt NOTE: doesn't seem to be used....
var ECHzero : string;
    ProvDUZ : string;
begin
  ProvDUZ := IfThenStr(CosignerDUZ <> '', CosignerDUZ + '~', '')
             + AppState.Provider.DUZ;
  ECHzero := ProvDUZ + '|' +
             AppState.Parameters.DSSId + '|' +
             AppState.PCEProcedureStr +'|' +
             Trim(AppState.Patient.Indication_ICDCode) + '|' +
             AppState.PCEData.GetSCString;

  CallV('ORAMX PCESET', [AppState.Patient.DFN,
                         ECHzero,
                         AppState.EClinic,
                         AppState.Patient.VisitDate,
                         AppState.SvcCat,
                         AppState.Patient.Indication_Text,
                         AppState.Parameters.AutoPrimaryIndicationCode + '^'
                           + AppState.Parameters.AutoPrimaryIndicationText]);
end;


function GetClinicPercentActivity(OutSL : TStrings; NumDays, ClinicIEN : string) : string;
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  Result := '0'; //default to none
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORAM2 ALLGOAL',[NumDays, ClinicIEN]);
  //kt //codex original -->   if RPCBrokerV.Results.Count < 1 then exit;
  //kt //codex original -->   Result := RPCBrokerV.Results[0];
  //kt //codex original -->   RPCBrokerV.Results.Delete(0);
  //kt //codex original -->   OutSL.Assign(RPCBrokerV.Results);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORAM2 ALLGOAL',[NumDays, ClinicIEN]);
    if BrokerResults.Count < 1 then begin
      exit;
    end;
    Result := BrokerResults[0];
    BrokerResults.Delete(0);
    OutSL.Assign(BrokerResults);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure GetClinicLoad(OutSL : TStrings; ClinicP : string);
//gets 45 days of info
begin
  //kt //codex original --> CallV('ORAM2 PTAPPT',[ClinicP]);
  //kt //codex original --> OutSL.Assign(RPCBrokerV.Results);
  tCallV(OutSL, 'ORAM2 PTAPPT',[ClinicP]); //kt //codex 11/27/26
end;

procedure GetLockedPatients(OutSL : TStrings);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORAM1 GETPT',['1']);  //'1' means only return locked records
  //kt //codex original -->   OutSL.Assign(RPCBrokerV.Results);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORAM1 GETPT',['1']);  //'1' means only return locked records
    OutSL.Assign(BrokerResults);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;


function GetClinicNoActivity(OutSL : TStrings; NumDays, ClinicP : string) : boolean;
//Result: true if some found, false if none.
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORAM2 NOACT',[NumDays, ClinicP]);
  //kt //codex original -->   Result := (RPCBrokerV.Results.Count > 0);
  //kt //codex original -->   OutSL.Assign(RPCBrokerV.Results);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORAM2 NOACT',[NumDays, ClinicP]);
    Result := (BrokerResults.Count > 0);
    OutSL.Assign(BrokerResults);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;


procedure FilePCEData(AppState : TAppState);
var echzero : string;
begin
  //echzero = duz^dssid^Proced^ICD9new
  with AppState do begin
    ECHzero := Provider.Initials + '|' +
               Parameters.DSSId + '|' +
               PCEProcedureStr +'|' +
               Trim(Patient.Indication_ICDCode) + '|' +
               uPCEData.GetSCString;
    CallV('ORAMX PCESET', [Patient.DFN,
                           ECHzero,
                           EClinic,
                           Patient.VisitDate,
                           SvcCat,
                           Patient.Indication_Text,
                           Parameters.AutoPrimaryIndicationCode + '^' +
                           Parameters.AutoPrimaryIndicationText]);
  end;
end;

procedure SaveTopLevelPatientData(AppState : TAppState);
var
  SpInNew, RiskNew, PeepNew, ReminderStr, Zero  : string;
  FeeDate, Indication, Bridging, BridgeComment: String;
  RemindDate : string;
  ReturnDate : string;
  LabExp: string;
  i: Integer;
  //kt //codex original --> StandArr: TStrings;
  StandArr: TStrings;
  PatientParam: TParamRecord; //kt //codex 11/27/26

begin
  //SpInNew := ''; RiskNew := ''; PeepNew := ''; RemindDate := '';
  with AppState do begin
    SpInNew       := IfThenStr(SpecialInstructionsEdited, ListToPieces(Patient.SpecialInstructionsSL), '');
    RiskNew       := IfThenStr(RisksEdited, ListToPieces(Patient.RiskFactorsSL), '');
    PeepNew       := IfThenStr(PeopleOKForMessageChanged, ListToPieces(Patient.PersonsOKForMsgSL), '');
    ReminderStr   := ListToPieces(Patient.ReminderTextSL);
    RemindDate    := IfThenStr(ReminderStr<>'', DateToStr(Patient.ReminderDate), '');
    Bridging      := BOOL_0or1[Patient.Needs_LMWH_Bridging]; //'0' OR '1'
    BridgeComment := ListToPieces(Patient.BridgingCommentsSL);
    Indication    := Patient.Indication_Text + '=' + Patient.Indication_ICDCode;
    ReturnDate    := IfThenStr(not Patient.DischargedFromClinic, Patient.NextScheduledINRCheckDateTimeStr, '');
    LabExp        := ''; //DateToStr(Patient.StandingLabOrderExpirationDate); 3/13/09 JER
    FeeDate       := ''; //DateToStr(Patient.FEE_BASIS_EXPIRATION); 3/13/09 JER

    Zero :=
      Patient.DFN + '^' +                                            //0;1       .01  PATIENT
      Patient.GoalINR + '^' +                                        //0;2         1  GOAL INR
      Indication + '^'+                                              //0;3         2  INDICATION
      ReturnDate + '^' +                                             //0;4         3  NEXT LAB
      Patient.StartDate + '^' +                                      //0;5         4  START DATE
      Patient.StopDate + '^' +                                       //0;6         5  STOP DATE
      Patient.ExpectedTreatmentDuration + '^' +                      //0;7         6  DURATION
      BOOL_YN[Patient.SignedAgreement]+'^'+                          //0;8         9  SIGNED AGREEMENT  (Y/N)
      Patient.Orientation + '^' +                                    //0;9        10  ORIENTATION
      Patient.ComplexityNumberStr+'^'+                               //0;10       15  COMPLEXITY
      Patient.MsgPhoneNumberStr +'^'+                                //0;11       25  MSG-PHONE
      Patient.AMMedsNumberStr+'^'+                                   //0;12       45  AM MEDS
      SAVE_MODE[Patient.SaveMode] + '^' +                            //0;13       55  SAVE STATUS
      Patient.FeeBasisNumberStr+'^'+                                 //0;14       60  FEE BASIS
      FeeDate + '^' +                                                //0;15       65  FEE BASIS EXPIRATION
      Provider.DUZ + '^' +                                           //0;16       70  FEE BASIS EVALUATED BY
      LabExp + '^' +                                                 //0;17       75  OUTSIDE LAB
      RemindDate + '^' +                                             //0;18       80  Reminder Date
      '0' + '^' +                                                    //0;19       90  LOCK
      BOOL_0or1[AppState.NextDayCallback];                           //0;20       91  NEXT DAY CALLBACK

    //NOTE: SixNode is filed with flowsheet instead of here, where it should be.  But
    //  if I fix it, that would break backwards compatibility

    StandArr := TStringList.Create;
    try
      StandArr.Add(Patient.DFN);
      StandArr.Add(Zero);
      StandArr.Add(SpInNew);      //only send if it has been changed (avoid database churn), else send ''
      StandArr.Add(RiskNew);      //only send if it has been changed (avoid database churn), else send ''
      StandArr.Add(PeepNew);      //only send if it has been changed (avoid database churn), else send ''
      StandArr.Add(ReminderStr);  //only send if it has been changed (avoid database churn), else send ''
      StandArr.Add(Bridging);     // 0 or 1
      StandArr.Add(BridgeComment);//only send if it has been changed (avoid database churn), else send ''
      StandArr.Add(Patient.ClinicIEN); //a pointer.  Only filed if > 0
      //kt //codex 11/27/26 -- prior code below --
      //kt //codex original -->       with RPCBrokerV do begin
      //kt //codex original -->         ClearParameters := True;
      //kt //codex original -->         RemoteProcedure := 'ORAM1 ADDTOP';
      //kt //codex original -->         for i := 0 to StandArr.Count - 1 do
      //kt //codex original -->           Param[0].Mult[IntToStr(i)] := StandArr[i];
      //kt //codex original -->         Param[0].PType := list;
      //kt //codex original -->       end;
      //kt //codex original -->       RPCBrokerV.Call;     //no result returned
      PatientParam := TParamRecord.Create(nil); //kt //codex 11/27/26 -- begin mod --
      try
        PatientParam.PType := list;
        for i := 0 to StandArr.Count - 1 do begin
          PatientParam.Mult[IntToStr(i)] := StandArr[i];
        end;
        CallV('ORAM1 ADDTOP', [PatientParam]);
      finally
        PatientParam.Free;
      end; //kt //codex 11/27/26 -- end mod --
    finally
      StandArr.Free;
    end;

    sCallV('ORAM2 REMIND',[Patient.DFN,
                           DateToStr(Patient.ReminderDate),
                           ListToPieces(Patient.ReminderTextSL)]);
  end;
end;


procedure ManageTeamLists(AppState : TAppState);
var ListIdentified : string;
begin
  with AppState do begin
    if Patient.SaveMode <> tsmSave then exit;
    if Patient.NewPatient then exit;
    if not (IsFutureDate(Patient.NextScheduledINRCheckDate) or Patient.DischargedFromClinic) then exit;

    ListIdentified := sCallV('ORAM1 TERASE', [Patient.DFN, Parameters.ListName]);
    if Piece(ListIdentified, '^', 1) = '0' then begin
      InfoBox(Piece(ListIdentified, '^', 2) + CRLF + 'Please notify your CAC.',
        'Clinic Parameter Undefined', MB_OK or MB_ICONWARNING);
    end;
  end;
end;

procedure AddNewPatient(DFN : string);
begin
  CallV('ORAM1 PTENTER',[DFN]); //result is always '1'
end;

procedure SaveExistingFlowsheetEntry(SL : TStrings; ComplicationCode : tComplication);
//kt DEPRECIATED.  use SaveFlowsheetToServer()
var j : integer;
    //Count : integer;
    CompCodeStr : string;
    //kt //codex original --> Result : string;
    Reply: string;
    FlowsheetParam: TParamRecord; //kt //codex 11/27/26
//Expected input:
//  SL[0] = DFN
//  SL[1] = IEN
//  SL[2] = Date (as string)
//  SL[3] = INR value
//  SL[4] = PatientNotifiedText
//  SL[5] = TWD
//  SL[6] = DUZ   <--- Free text name, not an IEN
//  SL[7] = <count of following comment lines>
//  SL[8...] = <lines of text of comments>
//  SL[#] = <count of following complications lines>
//  SL[#+1...] = <lines of text of complications>
//
// ComplicationCode =  1  <- MAJOR BLEED
//                     2  <- CLOT
//                     3  <- MINOR BLEED

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original -->   RPCBrokerV.Results.Clear;
//kt //codex original -->   RPCBrokerV.ClearParameters := TRUE;
//kt //codex original -->   RPCBrokerV.ClearResults := True;
//kt //codex original -->   RPCBrokerV.RemoteProcedure := 'ORAM1 LOG';
//kt //codex original -->   RPCBrokerV.Param[0].PType := list;
//kt //codex original -->   for j := 0 to SL.Count-1 do RPCBrokerV.Param[0].Mult[IntToStr(j)] := SL[j];
//kt //codex original -->   RPCBrokerV.Param[1].PType := literal;
//kt //codex original -->   CompCodeStr := IfThenStr(ComplicationCode<>tcmpUndefined, IntToStr(Ord(ComplicationCode)), '');
//kt //codex original -->   RPCBrokerV.Param[1].Value := CompCodeStr;
//kt //codex original -->   RPCBrokerV.Call;
//kt //codex original -->   if RPCBrokerV.Results.Count > 0 then begin
//kt //codex original -->     Result := RPCBrokerV.Results[0];
//kt //codex original -->     if piece(Result,'^',1) = '-1' then begin
//kt //codex original -->       InfoBox(Piece(Result, '^', 2), 'Save Failed!', MB_OKCANCEL or MB_ICONERROR);
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  FlowsheetParam := TParamRecord.Create(nil);
  try
    FlowsheetParam.PType := list;
    for j := 0 to SL.Count - 1 do begin
      FlowsheetParam.Mult[IntToStr(j)] := SL[j];
    end;
    CompCodeStr := IfThenStr(ComplicationCode <> tcmpUndefined, IntToStr(Ord(ComplicationCode)), '');
    Reply := sCallV('ORAM1 LOG', [FlowsheetParam, CompCodeStr]);
    if Piece(Reply, U, 1) = '-1' then begin
      InfoBox(Piece(Reply, U, 2), 'Save Failed!', MB_OKCANCEL or MB_ICONERROR);
    end;
  finally
    FlowsheetParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --


function SaveFlowsheetToServer(Flowsheet : TOneFlowsheet; AppState :TAppState; var ErrStr : string) : boolean;
var
  ZeroNode, TempLabDrawLoc, SixNode, TMGNode: String;
  Patient : TPatient;
  //kt //codex original --> i,j : Integer;
  i, j: Integer;
  FlowsheetParam: TParamRecord; //kt //codex 11/27/26

begin
  Result := true; //default to success
  Patient := AppState.Patient;  //for local convenience
  with Flowsheet do begin
    TempLabDrawLoc := IfThenStr(AppState.Historical or AppState.OutsideLabDataEntered, LabInfoStr, 'VAMC');  //stores VAMC in the file for INR values from lab file
    ZeroNode :=
      DateStr + '^' +                                              //1   FlowSheet DATE
      '^' +                                                        //2   COMPLICATION
      INR + '^' +                                                  //3   INR
      TempLabDrawLoc + '^' +                                       //4   LAB DRAW LOC    [Location|PhoneNum|FaxNum]
      PillStrength1 + '^' +                                        //5   PILL STRENGTH
      TotalWeeklyDose + '^' +                                      //6   TOTAL WEEKLY DOSE
      DailyTotalMgsStr + '^' +                                     //7   DAILY DOSING
      PatientNotice + '^' +                                        //8   PATIENT NOTICE
      '^' +                                                        //9   D/T STAMP    <-- server puts NOW in here.
      AppState.Provider.DUZ + '^' +                                //10  PROVIDER
      Patient.Indication_Text  + '^' +                             //11  CURRENT INDICATION
      CurrentINRGoal + '^' +                                       //12  CURRENT GOAL
      AppState.AppointmentShowStatusStr + '^' +                    //13  SHOW VALUE
      '^' +                                                        //14  (unusued)
      '^' +                                                        //15  (unusued)
      '^' +                                                        //16  (unusued)
      '^' +                                                        //17  (unusued)
      '^' +                                                        //18  (unusued)
      '^' +                                                        //19  (unusued)
      DateTimeToFMDTStr(TMGRetractionDate) + '^' +                 //20  TMG retraction date
      IfThenStr(UsingTwoPills, PillStrength2,'')+'^'+              //21  TMG PILL STRENGTH #2
      Flowsheet.DailyNumTabs1Str + '^' +                           //22  TMG DAILY NUM TABS #1
      IfThenStr(UsingTwoPills, DailyNumTabs2Str,'')+'^'+           //23  TMG DAILY NUM TABS #2
      DateTimeToFMDTStr(INRLabDateTime);                           //24  TMG INR/LAB DATE

    //I  could move this to be filed with top level patient information (other RPC call)
    //  but that would break backwards compatibility, so will leave here
    SixNode :=                                                     //NOTE: this is Node 6 of **PARENT** record
      Patient.DrawRestrictionsStr + '^' +                          //6;1     95  RESTRICT LAB DRAWS
      Patient.ClinicIEN + '^' +                                    //6;2    101  CLINIC     (pointer)
      '^' +                                                        //6;3    102  CMPLX   -- "THIS FIELD IS NOT IN USE AT THIS TIME."
      HgbOrHctInfoStr + '^' +                                      //6;4    110  OUTSIDE HCT
      BOOL_0or1[Patient.Needs_LMWH_Bridging];                      //6;5    111  ELIGIBLE FOR LMWH BRIDGING

    //Below are duplicates of data found in TPatient and TAppSate
    //But they are also used for creating documentation for a single flowsheet event, and are
    //  stored in flowsheet.  So copy here.
    Flowsheet.DocsAppointmentNoShowDate := AppState.AppointmentNoShowDate;
    Flowsheet.DocsViolatedAgreement     := Patient.ViolatedAgreement;
    Flowsheet.DocsDischargedReason      := Patient.DischargedReason;
    Flowsheet.DocsDischargedDate        := Patient.DischargedDate;

    TMGNode :=
      BOOL_YN[Flowsheet.DosingEdited] + '^' +                      //TMG;1
      DoseHoldNumOfDays + '^' +                                    //TMG;2
      DoseTakeNumMgToday + '^' +                                   //TMG;3
      DateTimeToFMDTStr(DocsAppointmentNoShowDate) + '^' +         //TMG;4
      BOOL_YN[DocsPtMoved] + '^' +                                 //TMG;5
      DocsPtTransferTo + '^' +                                     //TMG;6
      BOOL_YN[DocsViolatedAgreement] + '^' +                       //TMG;7
      Patient.DischargedReason + '^' +                             //TMG;8
      DateTimeToFMDTStr(DocsDischargedDate) + '^';                 //TMG;9

    if AppState.AppointmentShowStatus = tsvNoShow then Comments.Add('Missed Appt');
    Comments.Add('Next Appt: ' + Patient.NextScheduledINRCheckDateStr);

  end;

  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   RPCBrokerV.Results.Clear;
  //kt //codex original -->   RPCBrokerV.ClearParameters := TRUE;
  //kt //codex original -->   RPCBrokerV.ClearResults := True;
  //kt //codex original -->   RPCBrokerV.ClearParameters := True;
  //kt //codex original -->   RPCBrokerV.RemoteProcedure := 'ORAM1 COMPTEST';
  //
  //kt //codex original -->   //-- 1st parameter ---------------
  //kt //codex original -->   i := -1;
  //kt //codex original -->   inc(i); RPCBrokerV.Param[0].Mult[IntToStr(i)] := Patient.DFN;
  //kt //codex original -->   inc(i); RPCBrokerV.Param[0].Mult[IntToStr(i)] := ZeroNode;
  //kt //codex original -->   inc(i); RPCBrokerV.Param[0].Mult[IntToStr(i)] := SAVE_MODE[PATIENT.SaveMode];
  //kt //codex original -->   inc(i); RPCBrokerV.Param[0].Mult[IntToStr(i)] := SixNode;
  //kt //codex original -->   inc(i); RPCBrokerV.Param[0].Mult[IntToStr(i)] := Flowsheet.ComplicationsEncodedStr;
  //kt //codex original -->   inc(i); RPCBrokerV.Param[0].Mult[IntToStr(i)] := IntToStr(Flowsheet.Comments.Count);
  //kt //codex original -->   for j := 0 to (Flowsheet.Comments.Count - 1) do begin
  //kt //codex original -->     inc(i); RPCBrokerV.Param[0].Mult[IntToStr(i)] := Flowsheet.Comments[j];
  //kt //codex original -->   end;
  //kt //codex original -->   inc(i); RPCBrokerV.Param[0].Mult[IntToStr(i)] := IntToStr(Flowsheet.PatientInstructions.Count);
  //kt //codex original -->   for j := 0 to Flowsheet.PatientInstructions.Count - 1 do begin
  //kt //codex original -->     inc(i); RPCBrokerV.Param[0].Mult[IntToStr(i)] := Flowsheet.PatientInstructions[j];
  //kt //codex original -->   end;
  //kt //codex original -->   inc(i); RPCBrokerV.Param[0].Mult[IntToStr(i)] := TMGNode;
  //
  //kt //codex original -->   RPCBrokerV.Param[0].PType := list;
  //
  //kt //codex original -->   //-- 2nd parameter ---------------
  //kt //codex original -->   RPCBrokerV.Param[1].PType := literal;
  //kt //codex original -->   RPCBrokerV.Param[1].Value := Flowsheet.subIEN;
  //
  //kt //codex original -->   //-- Now call ---------------
  //kt //codex original -->   RPCBrokerV.Call;  //result is always 1 and doesn't reflect any possible error state
  FlowsheetParam := TParamRecord.Create(nil); //kt //codex 11/27/26 -- begin mod --
  try
    FlowsheetParam.PType := list;
    i := -1;
    Inc(i);
    FlowsheetParam.Mult[IntToStr(i)] := Patient.DFN;
    Inc(i);
    FlowsheetParam.Mult[IntToStr(i)] := ZeroNode;
    Inc(i);
    FlowsheetParam.Mult[IntToStr(i)] := SAVE_MODE[PATIENT.SaveMode];
    Inc(i);
    FlowsheetParam.Mult[IntToStr(i)] := SixNode;
    Inc(i);
    FlowsheetParam.Mult[IntToStr(i)] := Flowsheet.ComplicationsEncodedStr;
    Inc(i);
    FlowsheetParam.Mult[IntToStr(i)] := IntToStr(Flowsheet.Comments.Count);
    for j := 0 to (Flowsheet.Comments.Count - 1) do begin
      Inc(i);
      FlowsheetParam.Mult[IntToStr(i)] := Flowsheet.Comments[j];
    end;
    Inc(i);
    FlowsheetParam.Mult[IntToStr(i)] := IntToStr(Flowsheet.PatientInstructions.Count);
    for j := 0 to Flowsheet.PatientInstructions.Count - 1 do begin
      Inc(i);
      FlowsheetParam.Mult[IntToStr(i)] := Flowsheet.PatientInstructions[j];
    end;
    Inc(i);
    FlowsheetParam.Mult[IntToStr(i)] := TMGNode;
    // The server always returns 1 for this RPC.
    CallV('ORAM1 COMPTEST', [FlowsheetParam, Flowsheet.subIEN]);
  finally
    FlowsheetParam.Free;
  end; //kt //codex 11/27/26 -- end mod --

  //next,
  Result := SaveINRToLabPackage(Flowsheet, AppState, ErrStr);
end;

function SaveINRToLabPackage(Flowsheet : TOneFlowsheet; AppState : TAppState; var ErrStr : string) : boolean;
//Result: true if OK, or false if error string set.

var INRValue, HgbValue, HctValue : string;
    INR_IEN60, Hgb_IEN60, Hct_IEN60, IEN61, Flag, INR_Lo, INR_Hi, LabDT : string;
    Temp: string;
    Patient : TPatient;
    Provider: TProvider;
    i : integer;
    CurParam : TParamRecord;

  procedure AddParamLine(S : String);
  begin
    inc(i); CurParam.Mult[IntToStr(i)] := S;
  end;

begin

//      TMGSaveHgbLabIEN60         := Piece(TMG,'^',5);                         //From Param TMG ORAM SAVE HGB LAB IEN60
//      TMGSaveHctRLabIEN60        := Piece(TMG,'^',6);                         //From Param TMG ORAM SAVE HCT LAB IEN60

//    HctOrHgbValue            : string;  //will be 'Hgb: # on <date>'  or 'Hct: # on <date>'
//Patient.HGBFlag

  Result := true; //default to success
  ErrStr := '';
  if not AppState.Parameters.TMGSaveINRIntoLabPackage then exit;
  Patient := AppState.Patient; //kt 8/30/26
  INRValue := Trim(Flowsheet.INR);
  HgbValue := IfThen(Patient.HGBFlag, Trim(Flowsheet.HctOrHgbValue), '');
  HctValue := IfThen(not Patient.HGBFlag, Trim(Flowsheet.HctOrHgbValue), '');
  if (INRValue = '') and (HgbValue = '') and (HctValue = '') then exit;
  INR_IEN60 := AppState.Parameters.TMGSaveINRLabIEN60;
  if (INR_IEN60 = '') and (INRValue <> '') then begin
    ErrStr := 'Parameter [TMG ORAM SAVE INR LAB IEN60] not initialized. Unable to save INR value to lab package.';
    Result := False;
  end;
  Hgb_IEN60 := AppState.Parameters.TMGSaveHgbLabIEN60;
  if (Hgb_IEN60 = '') and (HgbValue <> '') then begin
    ErrStr := 'Parameter [TMG ORAM SAVE HGB LAB IEN60] not initialized. Unable to save Hgb value to lab package.';
    Result := False;
  end;
  Hct_IEN60 := AppState.Parameters.TMGSaveHctLabIEN60;
  if (Hct_IEN60 = '') and (HctValue <> '') then begin
    ErrStr := 'Parameter [TMG ORAM SAVE HCT LAB IEN60] not initialized. Unable to save Hct value to lab package.';
    Result := False;
  end;
  IEN61 := AppState.Parameters.TMGSaveINRLabSpecimenIEN61;
  if IEN61 = '' then begin
    ErrStr := 'Parameter [TMG ORAM SAVE INR SPEC IEN61] not initialized. Unable to save INR value to lab package.';
    Result := False;
  end;
  Flag := Flowsheet.INRGoalStatusLabel;
  INR_Hi := Flowsheet.strINRGoalHigh;
  INR_Lo := Flowsheet.strINRGoalLow;
  LabDT := DateTimeToFMDTStr(Flowsheet.INRLabDateTime); // FMDateTimeStr;

  //========================================================
  Patient := AppState.Patient;
  Provider := AppState.Provider;

  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   RPCBrokerV.Results.Clear;
  //kt //codex original -->   RPCBrokerV.ClearParameters := TRUE;
  //kt //codex original -->   RPCBrokerV.ClearResults := True;
  //kt //codex original -->   RPCBrokerV.ClearParameters := True;
  //kt //codex original -->   RPCBrokerV.RemoteProcedure := 'TMG CPRS POST LAB VALUES';
  //
  //kt //codex original -->   //-- 1st parameter ---------------
  //kt //codex original -->   i := -1;
  //kt //codex original -->   CurParam := RPCBrokerV.Param[0];
  //kt //codex original -->   CurParam.PType := list;
  //
  //kt //codex original -->   AddParamLine('<METADATA>');
  //kt //codex original -->   AddParamLine('PATIENT='+Patient.DFN);
  //kt //codex original -->   AddParamLine('PROVIDER='+Provider.DUZ);
  //kt //codex original -->   AddParamLine('LOCATION='+Patient.ClinicIEN);
  //kt //codex original -->   AddParamLine('SPECIMEN='+IEN61);
  //kt //codex original -->   AddParamLine('<VALUES>');
  //kt //codex original -->   if INRValue <> '' then begin
  //kt //codex original -->     AddParamLine(INR_IEN60+'^'+INRValue+'^'+Flag+'^'+INR_Lo+'^'+INR_Hi+'^'+LabDT);    //IEN60^LabValue^Flag^RefLo^RefHi^[LabDate]^[SpecimenName]^[SpecimenIEN61]^
  //kt //codex original -->   end;
  //kt //codex original -->   if HgbValue <> '' then begin
  //kt //codex original -->     AddParamLine(Hgb_IEN60+'^'+HgbValue+'^^^^'+LabDT);    //IEN60^LabValue^Flag^RefLo^RefHi^[LabDate]^[SpecimenName]^[SpecimenIEN61]^
  //kt //codex original -->   end;
  //kt //codex original -->   if HctValue <> '' then begin
  //kt //codex original -->     AddParamLine(Hct_IEN60+'^'+HctValue+'^^^^'+LabDT);    //IEN60^LabValue^Flag^RefLo^RefHi^[LabDate]^[SpecimenName]^[SpecimenIEN61]^
  //kt //codex original -->   end;
  //kt //codex original -->   AddParamLine('<COMMENTS>');
  //kt //codex original -->   AddParamLine('Labs performed at: ' + IfThen(Patient.ClinicName <> '', Patient.ClinicName, 'Anticoagulation Clinic')+'.');
  //kt //codex original -->   AddParamLine('Lab values entered manually; human error may have occurred.');
  //kt //codex original -->   //AddParamLine('Given INR normal range relates to target INR goal set for patient. ');
  //
  //kt //codex original -->   //-- Now call ---------------
  //kt //codex original -->   RPCBrokerV.Call;
  //
  //kt //codex original -->   if RPCBrokerV.Results.Count > 0 then begin
  //kt //codex original -->     Temp := RPCBrokerV.Results[0];
  //kt //codex original -->     if piece(Temp,'^',1) = '-1' then begin
  //kt //codex original -->       Result := false;
  //kt //codex original -->       ErrStr := Piece(Temp, '^', 2);
  //kt //codex original -->     end;
  //kt //codex original -->   end;
  //
  //kt //codex original --> end;
  CurParam := TParamRecord.Create(nil); //kt //codex 11/27/26 -- begin mod --
  try
    CurParam.PType := list;
    i := -1;
    AddParamLine('<METADATA>');
    AddParamLine('PATIENT='+Patient.DFN);
    AddParamLine('PROVIDER='+Provider.DUZ);
    AddParamLine('LOCATION='+Patient.ClinicIEN);
    AddParamLine('SPECIMEN='+IEN61);
    AddParamLine('<VALUES>');
    if INRValue <> '' then begin
      AddParamLine(INR_IEN60+'^'+INRValue+'^'+Flag+'^'+INR_Lo+'^'+INR_Hi+'^'+LabDT);    //IEN60^LabValue^Flag^RefLo^RefHi^[LabDate]^[SpecimenName]^[SpecimenIEN61]^
    end;
    if HgbValue <> '' then begin
      AddParamLine(Hgb_IEN60+'^'+HgbValue+'^^^^'+LabDT);    //IEN60^LabValue^Flag^RefLo^RefHi^[LabDate]^[SpecimenName]^[SpecimenIEN61]^
    end;
    if HctValue <> '' then begin
      AddParamLine(Hct_IEN60+'^'+HctValue+'^^^^'+LabDT);    //IEN60^LabValue^Flag^RefLo^RefHi^[LabDate]^[SpecimenName]^[SpecimenIEN61]^
    end;
    AddParamLine('<COMMENTS>');
    AddParamLine('Labs performed at: ' + IfThen(Patient.ClinicName <> '', Patient.ClinicName, 'Anticoagulation Clinic')+'.');
    AddParamLine('Lab values entered manually; human error may have occurred.');
    //AddParamLine('Given INR normal range relates to target INR goal set for patient. ');

    Temp := sCallV('TMG CPRS POST LAB VALUES', [CurParam]);
    if Piece(Temp, U, 1) = '-1' then begin
      Result := False;
      ErrStr := Piece(Temp, U, 2);
    end;
  finally
    CurParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure RPCGetFlowsheetRawData(DFN : string; OutSL : TStringList);
  //Each patient has 1 ORAM FLOWSHEET record with common data, then
  //      multiple subfile records for each anticoagulation encounter.
  //      This RPC gets the subfile records.
  //  RESULT(0) = <#A>[,<#B>]|<ZERO NODE>^@^<TMG NODE> <-- first flowsheet entry
  //           #A = number of comments lines
  //           #B = number of complications lines (optional)
  //           <ZERO NODE> is the 0 node, but date is made external, and piece #2 is subIEN
  //               -0;1   =   .01   -FS DATE          <--- made external date
  //               -0;2   =   104   -COMPLICATION     <--- overwritten with subIEN before delivery by RPC
  //               -0;3   =    20   -INR
  //               -0;4   =    30   -LAB DRAW LOC
  //               -0;5   =    40   -PILL STRENGTH
  //               -0;6   =    50   -TOTAL WEEKLY DOSE
  //               -0;7   =    60   -DAILY DOSING
  //               -0;8   =    70   -PATIENT NOTICE
  //               -0;9   =    80   -D/T STAMP
  //               -0;10  =    90   -PROVIDER
  //               -0;11  =    92   -CURRENT INDICATION
  //               -0;12  =    95   -CURRENT GOAL
  //               -0;13  =   100   -SHOW VALUE
  //               -0;21  = 22701   -TMG PILL STRENGTH #2
  //               -0;22  = 22702   -TMG DAILY NUM TABS #1
  //               -0;23  = 22703   -TMG DAILY NUM TABS #2
  //          <TMG NODE> is the "TMG" node
  //               -TMG;1 = 22714   -DOSING EDITED
  //               -TMG;2 = 22715   -HOLD RX NUMBER OF DAYS
  //               -TMG;3 = 22716   -TAKE NUMBER OF TABS TODAY
  //               -TMG;4 = 22717   -APPOINTMENT NOSHOW DATE
  //               -TMG;5 = 22718   -PATIENT MOVED AWAY
  //               -TMG;6 = 22719   -PATIENT CARE TRANSFERRED TO
  //               -TMG;7 = 22720   -PATIENT VIOLATED AGREEMENT
  //               -TMG;8 = 22721   -DISCHARGE REASON
  //               -TMG;9 = 22722   -DISCHARGE DATE

  //  RESULT(1..x1) = <line of comments> <--- only if comments #A > 0
  //  RESULT(x1+1) = "-= PATIENT INSTRUNCTIONS =-"  <-- tagged text marker dividing comments from patient instructions.  Only if instructions present
  //  RESULT(x1+2..y) <line of patient instructions> <-- only if patient instructions present.
  //  RESULT(y+1) = "Complications noted:" <-- only if complications #B > 0
  //  RESULT(y+2..z) = <line of complication) <-- only if complications #B > 0
  //                   NOTE: I think this is a formated group of text, with tags
  //                   'MB:', 'C:', 'Minor bleed', 'Thrombotic Event'
  //  ...
  //  <repeat of above pattern for each flowsheet entry.
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original -->   RPCBrokerV.Results.Clear;
//kt //codex original -->   RPCBrokerV.ClearParameters := true;
//kt //codex original -->   RPCBrokerV.ClearResults := true;
//kt //codex original -->   CallV('ORAM1 FLOWTT', [DFN]);
//kt //codex original -->   //To Do -- change server code so that patient instructions and TMG node are also returned.
//kt //codex original -->   OutSL.Assign(RPCBrokerV.Results);
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  //To Do -- change server code so that patient instructions and TMG node are also returned.
  tCallV(OutSL, 'ORAM1 FLOWTT', [DFN]);
end; //kt //codex 11/27/26 -- end mod --


end.
