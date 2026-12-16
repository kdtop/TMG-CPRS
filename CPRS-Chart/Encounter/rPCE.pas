unit rPCE;

{$OPTIMIZATION OFF}                              // REMOVE AFTER UNIT IS DEBUGGED

interface

uses SysUtils, Classes, ORNet, ORFn, uPCE, UBACore, ORClasses, ORCtrls;

const
  LX_ICD = 12;
  LX_CPT = 13;
  LX_SCT = 14;

  LX_Threshold = 15;

  PCE_IMM = 20;
  PCE_SK  = 21;
  PCE_PED = 22;
  PCE_HF  = 23;
  PCE_XAM = 24;
  PCE_TRT = 25;

  SCC_YES =  1;
  SCC_NO  =  0;
  SCC_NA  = -1;

var
  uEncLocation: integer;
//  uEncDateTime: TFMDateTime;

type
  TSCConditions = record
    SCAllow:  Boolean;        // prompt for service connected
    SCDflt:   Boolean;        // default if prompting service connected
    AOAllow:  Boolean;        // prompt for agent orange exposure
    AODflt:   Boolean;        // default if prompting agent orange exposure
    IRAllow:  Boolean;        // prompt for ionizing radiation exposure
    IRDflt:   Boolean;        // default if prompting ionizing radiation
    ECAllow:  Boolean;        // prompt for environmental conditions
    ECDflt:   Boolean;        // default if prompting environmental cond.
    MSTAllow: Boolean;        // prompt for military sexual trauma
    MSTDflt:  Boolean;        // default if prompting military sexual trauma
    HNCAllow: Boolean;        // prompt for Head or Neck Cancer
    HNCDflt:  Boolean;        // default if prompting Head or Neck Cancer
    CVAllow:  Boolean;        // prompt for Combat Veteran Related
    CVDflt:   Boolean;        // default if prompting Comabt Veteran
    SHDAllow: Boolean;        // prompt for Shipboard Hazard and Defense
    SHDDflt:  Boolean;        // default if prompting Shipboard Hazard and Defense
  end;

  TPCEListCodesProc = procedure(Dest: TStrings; SectionIndex: Integer);

  TAskPCE = (apPrimaryNeeded, apPrimaryOutpatient, apPrimaryAlways,
             apNeeded, apOutpatient, apAlways, apNever, apDisable);

function GetVisitCat(InitialCat: char; Location: integer; Inpatient: boolean): char;
function GetDiagnosisText(Narrative: String; Code: String): String;
function GetFreqOfText(SearchStr: String): integer;

{assign and read values from fPCEData}
//function SetRPCEncouterInfo(PCEData: TPCEData): boolean;
function SetRPCEncLocation(Loc: Integer): boolean;
//function SetRPCEncDateTime(DT: TFMDateTime): boolean;

function PCERPCEncLocation: integer;
//function PCERPCEncDateTime: TFMDateTime;
function GetLocSecondaryVisitCode(Loc: integer): char;

{check for active person class on provider}
function CheckActivePerson(provider:string;DateTime:TFMDateTime): boolean;
function ForcePCEEntry(Loc: integer): boolean;

{"Other" form PCE calls}
procedure LoadcboOther(Dest: TStrings; Location, fOtherApp: Integer);

{ Lexicon Lookup Calls }
function  LexiconToCode(IEN, LexApp: Integer; ADate: TFMDateTime = 0): string;
procedure ListLexicon(Dest: TStrings; const x: string; LexApp: Integer; ADate: TFMDateTime = 0; AExtend: Boolean = False; AI10Active: Boolean = False);
//procedure GetI10Alternatives(Dest: TStrings; SCTCode: string);
function  IsActiveICDCode(ACode: string; ADate: TFMDateTime = 0): boolean;
function  IsActiveCPTCode(ACode: string; ADate: TFMDateTime = 0): boolean;
function  IsActiveSCTCode(ACode: string; ADate: TFMDateTime = 0): boolean;
function  IsActiveCode(ACode: string; LexApp: integer; ADate: TFMDateTime = 0): boolean;
function  GetICDVersion(ADate: TFMDateTime = 0): String;

{ Encounter Form Elements }
procedure DeletePCE(const AVisitStr: string);
function EligbleConditions: TSCConditions;

procedure ListVisitTypeSections(Dest: TStrings);
//kt original --> procedure ListVisitTypeCodes(Dest: TStrings; SectionIndex: Integer);
procedure ListVisitTypeCodes(Dest: TStrings; SectionIndex: Integer; VisitTypesList: TPCEProcList); //kt
procedure ListVisitTypeByLoc(Dest: TStrings; Location: Integer; ADateTime: TFMDateTime = 0);
function AutoSelectVisit(Location: integer): boolean;
//kt original --> function UpdateVisitTypeModifierList(Dest: TStrings; Index: integer): string;
//kt function UpdateVisitTypeModifierList(lb : TORListBox; Index: integer): string; //kt

procedure ListDiagnosisSections(Dest: TStrings);
procedure ListDiagnosisCodes(Dest: TStrings; SectionIndex: Integer);

procedure ListExamsSections(Dest: TStrings);
procedure ListExamsCodes(Dest: TStrings; SectionIndex: Integer);

procedure ListHealthSections(Dest: TStrings);
procedure ListHealthCodes(Dest: TStrings; SectionIndex: Integer);

procedure ListImmunizSections(Dest: TStrings);
procedure ListImmunizCodes(Dest: TStrings; SectionIndex: Integer);

procedure ListPatientSections(Dest: TStrings);
procedure ListPatientCodes(Dest: TStrings; SectionIndex: Integer);

procedure ListProcedureSections(Dest: TStrings);
procedure ListProcedureCodes(Dest: TStrings; SectionIndex: Integer);
function ModifierList(CPTCode: string): string;
procedure ListCPTModifiers(Dest: TStrings; CPTCodes, NeededModifiers: string);
function ModifierName(ModIEN: string): string;
function ModifierCode(ModIEN: string): string;
function UpdateModifierList(Dest: TStrings; Index: integer): string;

procedure ListSkinSections(Dest: TStrings);
procedure ListSkinCodes(Dest: TStrings; SectionIndex: Integer);

procedure ListSCDisabilities(Dest: TStrings);
procedure LoadPCEDataForNote(Dest: TStrings; ANoteIEN: Integer; VStr: string);
function GetVisitIEN(NoteIEN: Integer): string;
//kt procedure SavePCEData(PCEList: TStringList; ANoteIEN, ALocation: integer);
procedure SavePCEData(PCEList: TStringList; ANoteIEN, ALocation: integer; ForceForegroundSave : boolean = false);  //kt added ForceForegroundSave


function DataHasCPTCodes(AList: TStrings): boolean;
function GetAskPCE(Loc: integer): TAskPCE;
function HasVisit(const ANoteIEN, ALocation: integer; const AVisitDate: TFMDateTime): Integer;

procedure LoadImmSeriesItems(Dest: TStrings);
procedure LoadImmReactionItems(Dest: TStrings);
procedure LoadSkResultsItems(Dest: TStrings);
procedure LoadPEDLevelItems(Dest: TStrings);
procedure LoadHFLevelItems(Dest: TStrings);
procedure LoadXAMResultsItems(Dest: TStrings);
procedure LoadHistLocations(Dest: TStrings);
procedure AddProbsToDiagnoses;

//GAF
function GAFOK: boolean;
function MHClinic(const Location: integer): boolean;
//kt //codex original --> procedure RecentGAFScores(const Limit: integer);
procedure RecentGAFScores(const Limit: integer; Dest: TStrings); //kt //codex 11/27/26
function SaveGAFScore(const Score: integer; GAFDate: TFMDateTime; Staff: Int64): boolean;
function GAFURL: string;
function MHTestsOK: boolean;
function MHTestAuthorized(Test: string): boolean;

function AnytimeEncounters: boolean;
function AutoCheckout(Loc: integer): boolean;

// Encounter
//function RequireExposures(ANote: Integer): Boolean;      {RAB}
function RequireExposures(ANote, ATitle: Integer): Boolean;
function PromptForWorkload(ANote, ATitle: Integer; VisitCat: Char; StandAlone: boolean): Boolean;
function DefaultProvider(ALocation: integer; AUser: Int64; ADate: TFMDateTime;
                                             ANoteIEN: integer): string;
function IsUserAProvider(AUser: Int64; ADate: TFMDateTime): boolean;
function IsUserAUSRProvider(AUser: Int64; ADate: TFMDateTime): boolean;
function IsCancelOrNoShow(ANote: integer): boolean;
function IsNonCountClinic(ALocation: integer): boolean;

// HNC Flag
//function HNCOK: boolean;

//TMG edit TMG encounter stuff
procedure EditTMGCommon(Data, Result : TStringList);
function Edit1TMGCommon(Str : string) : string;
function AddTMGSection(SectionName: string; Sequence: string='') : string;
function EditTMGSection(OldSectName, NewSectName : string; Sequence: string='') : string;
function DelTMGSection(SectionName : string) : string;
function AddTMGEntry(SectionName, ICDName : string; DisplayName : string = ''; Sequence : string = ''; DisplayMode : string = '') : string;
function EditTMGEntry(SectionName, OldICDName : string; ICDName: string = ''; DisplayName : string = ''; Sequence : string = ''; DisplayMode : string = '') : string;
function DelTMGEntry(SectionName, OldICDName : string) : string;

implementation
 //agp WV INTEGRATE CPRS30.70 CHANGES
uses TRPCB, rCore, uCore, uConst, fEncounterFrame, UBAGlobals, UBAConst
     , rMisc, fDiagnoses, StrUtils, Winapi.WinSock; //kt //codex 12/15/26 //agp //kt

var
  //kt  NOTE: I wish the data below was held in an object.  But apparently only one
  //          set is needed at a time.  To ensure that the data is the correct set,
  //          the vars uVTypeLastLoc and uVTypeLastDate are used.  If they don't
  //          match desired data, then everything is reloaded.

  uLastLocation:  Integer;
  uLastDFN:       String;
  uLastEncDt:     TFMDateTime;  //agp //kt
  uVTypeLastLoc:  Integer;
  uVTypeLastDate: double = 0;
  uDiagnoses:     TStringList;  //fmt: ICD code ^ Problem Text ^ Code Status ^ ProblemIEN ^ ICD Coding system   //kt doc added
  uExams:         TStringList;
  uHealthFactors: TStringList;
  uImmunizations: TStringList;
  uPatientEds:    TStringList;
  uProcedures:    TStringList;  //e.g. format.  Either (for header)  --> "^MISCELLANEOUS     //kt documentation"
                                //                              or   --> "17000^Destruction of facial lesion^^^^^^^"
                                //            P1 := cpt or icd code / ien of other items
                                //            P2 := user defined text
                                //            p6 := user defined expanded text to send to PCE
                                //            p7 := second code or item defined for line item
                                //            p8 := third code or item defined for line item
                                //            p9 := associated clinical lexicon term
  uSkinTests:     TStringList;
  uVisitTypes:    TStringList;
  uVTypeForLoc:   TPieceStringList;  //kt  was TStringList;
  uProblems:      TStringList;
  uModifiers:     TORStringList = nil;
  uGAFOK:         boolean;
  uGAFOKCalled:   boolean = FALSE;
  uLastForceLoc:  integer = -1;
  uLastForce:     boolean;
  uHasCPT:        TStringList = nil;
  uGAFURL:        string;
  uGAFURLChecked: boolean = FALSE;
  uMHOK:          boolean;
  uMHOKChecked:   boolean = FALSE;
  uVCInitialCat:  char = #0;
  uVCLocation:    integer = -2;
  uVCInpatient:   boolean = FALSE;
  uVCResult:      char;
  uAPUser:        Int64 = -1;
  uAPLoc:         integer = -2;
  uAPAsk:         TAskPCE;
  uAnytimeEnc:    integer = -1;
  UAutoSelLoc:    integer = -1;
  UAutoSelVal:    boolean;
  uLastChkOut:    boolean;
  uLastChkOutLoc: integer = -2;
  uLastIsClinicLoc: integer = 0;
  uLastIsClinic: boolean = FALSE;
//  uHNCOK:         integer = -1;

function GetVisitCat(InitialCat: char; Location: integer; Inpatient: boolean): char;
var
  tmp: string;

begin
  if(InitialCat <> uVCInitialCat) or (Location <> uVCLocation) or
    (Inpatient <> uVCInpatient) then
  begin
    uVCInitialCat := InitialCat;
    uVCLocation := Location;
    uVCInpatient := Inpatient;
    tmp := sCallV('ORWPCE GETSVC', [InitialCat, Location, BOOLCHAR[Inpatient]]);
    if(tmp <> '') then
      uVCResult := tmp[1]
    else
      uVCResult := InitialCat;
  end;
  Result := uVCResult
end;

function GetDiagnosisText(Narrative: String; Code: String): String;
begin
  Result := sCallV('ORWPCE GET DX TEXT', [Narrative, Code]);
end;

function GetFreqOfText(SearchStr: String): integer;
begin
  Result := StrToInt(sCallV('ORWLEX GETFREQ', [SearchStr]));
end;

{ Lexicon Lookup Calls }

function LexiconToCode(IEN, LexApp: Integer; ADate: TFMDateTime = 0): string;
var
  CodeSys: string;
begin
  case LexApp of
  LX_ICD: CodeSys := 'ICD';
  LX_CPT: CodeSys := 'CHP';
  LX_SCT: CodeSys := 'GMPX';
  end;
  Result := Piece(sCallV('ORWPCE LEXCODE', [IEN, CodeSys, ADate]), U, 1);
end;

procedure ListLexicon(Dest: TStrings; const x: string; LexApp: Integer; ADate: TFMDateTime = 0; AExtend: Boolean = False; AI10Active: Boolean = False);
var
  CodeSys: string;
  ExtInt: integer;
begin
  case LexApp of
    LX_ICD: CodeSys := 'ICD';
    LX_CPT: CodeSys := 'CHP';
    LX_SCT: CodeSys := 'GMPX';
  end;
  if AExtend then
    ExtInt := 1
  else
    ExtInt := 0;
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original --> if (LexApp = LX_ICD) and AExtend and AI10Active then
  //kt //codex original --> CallV('TMG ORWLEX GETI10DX', [x, ADate])    //TMG 4/11/2024 THIS WAS ORWLEX GETI10DX
  //kt //codex original --> //kt TO DO, INSERT WEDGE FOR CPT LOOKUP
  //kt //codex original --> else if (LexApp = LX_CPT) then   //kt added this block
  //kt //codex original --> CallV('TMG CPRS GET CPT', [x, ADate])
  //kt //codex original --> else
  //kt //codex original --> CallV('ORWPCE4 LEX', [x, CodeSys, ADate, ExtInt, True]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  if (LexApp = LX_ICD) and AExtend and AI10Active then begin //kt //codex 11/27/26 -- begin mod --
    tCallV(Dest, 'TMG ORWLEX GETI10DX', [x, ADate]);
  end else if LexApp = LX_CPT then begin
    tCallV(Dest, 'TMG CPRS GET CPT', [x, ADate]);
  end else begin
    tCallV(Dest, 'ORWPCE4 LEX', [x, CodeSys, ADate, ExtInt, True]);
  end; //kt //codex 11/27/26 -- end mod --
end;

//TODO: Code for I10 mapped alternatives - remove if not reinstated as requirement
{procedure GetI10Alternatives(Dest: TStrings; SCTCode: string);
begin
  CallV('ORWLEX GETALTS', [SCTCode, 'SCT']);
  FastAssign(RPCBrokerV.Results, Dest);
end;}

function  IsActiveICDCode(ACode: string; ADate: TFMDateTime = 0): boolean;
begin
  Result := IsActiveCode(ACode, LX_ICD, ADate);
end;

function  IsActiveCPTCode(ACode: string; ADate: TFMDateTime = 0): boolean;
begin
  Result := IsActiveCode(ACode, LX_CPT, ADate);
end;

function  IsActiveSCTCode(ACode: string; ADate: TFMDateTime = 0): boolean;
begin
  Result := IsActiveCode(ACode, LX_SCT, ADate);
end;

function  IsActiveCode(ACode: string; LexApp: integer; ADate: TFMDateTime = 0): boolean;
var
  CodeSys: string;
begin
  case LexApp of
  LX_ICD: CodeSys := 'ICD';
  LX_CPT: CodeSys := 'CHP';
  LX_SCT: CodeSys := 'GMPX';
  end;
  Result := (sCallV('ORWPCE ACTIVE CODE',[ACode, CodeSys, ADate]) = '1');
end;

function  GetICDVersion(ADate: TFMDateTime = 0): String;
begin
  Result := sCallV('ORWPCE ICDVER', [ADate]);
end;

{ Encounter Form Elements ------------------------------------------------------------------ }

procedure DeletePCE(const AVisitStr: string);
begin
  sCallV('ORWPCE DELETE', [AVisitStr, Patient.DFN]);
end;

procedure LoadEncounterForm;
{ load the major coding lists that are used by the encounter form for a given location }
var
  i: integer;
  uTempList: TStringList;
  EncDt: TFMDateTime;

begin
  uLastLocation := uEncLocation;
  EncDt := Trunc(uEncPCEData.VisitDateTime);
  if uEncPCEData.VisitCategory = 'E' then EncDt := Trunc(FMNow);
  uLastEncDt := EncDt;  //agp WV INTEGRATE CPRS30.70 CHANGES

  //add problems to the top of diagnoses.
  uTempList := TstringList.Create;

  if UBAGlobals.BILLING_AWARE then begin  //BAPHII 1.3.10
    UBACore.BADxList := TStringList.Create;
  end;

  try
    uDiagnoses.clear;

    if BILLING_AWARE then begin
      UBACore.BADxList.Clear; //BAPHII 1.3.10
     end;

    tCallV(uTempList,     'ORWPCE DIAG',  [uEncLocation, EncDt]);  //BAPHII 1.3.10
    uDiagnoses.add(uTempList.strings[0]);  //BAPHII 1.3.10
    AddProbsToDiagnoses;  //BAPHII 1.3.10
   // BA 25  AddProviderPatientDaysDx(uDxLst, IntToStr(Encounter.Provider), Patient.DFN);
    for i := 1 to (uTempList.Count-1) do begin  //BAPHII 1.3.10
      uDiagnoses.add(uTemplist.strings[i]);  //BAPHII 1.3.10
    end;

  finally
    uTempList.free;
  end;

  tCallV(uVisitTypes,    'ORWPCE VISIT', [uEncLocation, EncDt]);
  tCallV(uProcedures,    'ORWPCE PROC',  [uEncLocation, EncDt]);
  tCallV(uImmunizations, 'ORWPCE IMM',   [uEncLocation]);
  tCallV(uSkinTests,     'ORWPCE SK',    [uEncLocation]);
  tCallV(uPatientEds,    'ORWPCE PED',   [uEncLocation]);
  tCallV(uHealthFactors, 'ORWPCE HF',    [uEncLocation]);
  tCallV(uExams,         'ORWPCE XAM',   [uEncLocation]);

  if uVisitTypes.Count > 0    then uVisitTypes.Delete(0);             // discard counts
  if uDiagnoses.Count  > 0    then uDiagnoses.Delete(0);
  if uProcedures.Count > 0    then uProcedures.Delete(0);
  if uImmunizations.Count > 0 then uImmunizations.Delete(0);
  if uSkinTests.Count > 0     then uSkinTests.Delete(0);
  if uPatientEds.Count > 0    then uPatientEds.Delete(0);
  if uHealthFactors.Count > 0 then uHealthFactors.Delete(0);
  if uExams.Count > 0         then uExams.Delete(0);

  if (uVisitTypes.Count > 0)    and (CharAt(uVisitTypes[0], 1) <> U)    then uVisitTypes.Insert(0, U);
  if (uDiagnoses.Count > 0)     and (CharAt(uDiagnoses[0], 1)  <> U)    then uDiagnoses.Insert(0,  U);
  if (uProcedures.Count > 0)    and (CharAt(uProcedures[0], 1) <> U)    then uProcedures.Insert(0, U);
  if (uImmunizations.Count > 0) and (CharAt(uImmunizations[0], 1) <> U) then uImmunizations.Insert(0, U);
  if (uSkinTests.Count > 0)     and (CharAt(uSkinTests[0], 1) <> U)     then uSkinTests.Insert(0, U);
  if (uPatientEds.Count > 0)    and (CharAt(uPatientEds[0], 1) <> U)    then uPatientEds.Insert(0, U);
  if (uHealthFactors.Count > 0) and (CharAt(uHealthFactors[0], 1) <> U) then uHealthFactors.Insert(0, U);
  if (uExams.Count > 0)         and (CharAt(uExams[0], 1) <> U)         then uExams.Insert(0, U);

end;

{Visit Types-------------------------------------------------------------------}
procedure ListVisitTypeSections(Dest: TStrings);
{ return section names in format: ListIndex^SectionName (sections begin with '^') }
var
  i: Integer;
  x: string;
begin
  if (uLastLocation <> uEncLocation) then LoadEncounterForm;
  for i := 0 to uVisitTypes.Count - 1 do if CharAt(uVisitTypes[i], 1) = U then
  begin
    x := Piece(uVisitTypes[i], U, 2);
    if Length(x) = 0 then x := '<No Section Name>';
    Dest.Add(IntToStr(i) + U + Piece(uVisitTypes[i], U, 2) + U + x);
  end;
end;

procedure ListVisitTypeCodes(Dest: TStrings; SectionIndex: Integer; VisitTypesList: TPCEProcList);
//kt added VisitTypesList: TPCEProcList
{ return visit types in format: visit type <TAB> amount of time <TAB> CPT code <TAB> CPT code }
var
  i: Integer;
  s: string;
  Code, Narr : string; //kt
  AVisit : TPCEProc;  //kt

  function InsertTab(x: string): string;
  { turn the white space between the name and the number of minutes into a single tab }
  begin
    if CharAt(x, 20) = ' '
      then Result := Trim(Copy(x, 1, 20)) + U + Trim(Copy(x, 21, Length(x)))
      else Result := Trim(x) + U;
  end;

begin {ListVisitTypeCodes}
  Dest.Clear;
  i := SectionIndex + 1;           // first line after the section name
  while (i < uVisitTypes.Count) and (CharAt(uVisitTypes[i], 1) <> U) do begin
    Code := Piece(uVisitTypes[i], U, 1); //kt added
    Narr := Piece(uVisitTypes[i], U, 2); //kt added
    s := Code + U + Narr + U + InsertTab(Narr) + U + Code + U + IntToStr(i);  //kt mod
    {s := Pieces(uVisitTypes[i], U, 1, 2) + U +
         InsertTab(Piece(uVisitTypes[i], U, 2)) + U +
         Piece(uVisitTypes[i], U, 1) +
         U + IntToStr(i);  } //kt original
    AVisit := VisitTypesList.ProcForCodeUNarr(Code + U +Narr); //kt added.  Likely returns nil.
    Dest.AddObject(s, AVisit);
    //kt Dest.Add(s);
    Inc(i);
  end;
end;

procedure ListVisitTypeByLoc(Dest: TStrings; Location: Integer; ADateTime: TFMDateTime = 0);
var
  i: Integer;
  x, SectionName: string;
  EncDt: TFMDateTime;
  SL: TStringList; //kt
  Value, CPT, CMD : string; //kt
  index : integer; //kt

begin
  EncDt := Trunc(ADateTime);
  if (uVTypeLastLoc <> Location) or (uVTypeLastDate <> EncDt) then begin
    uVTypeForLoc.Clear;
    if Location = 0 then Exit;
    SectionName := '';
    //kt //codex 11/27/26 -- prior code below --
    //kt //codex original --> CallV('ORWPCE VISIT', [Location, EncDt]);
    //kt //codex original --> with RPCBrokerV do for i := 0 to Results.Count - 1 do
    //kt //codex original --> begin
    //kt //codex original --> x := Results[i];
    //kt //codex original --> if CharAt(x, 1) = U then begin
    //kt //codex original --> SectionName := Piece(x, U, 2)
    //kt //codex original --> //kt end else uVTypeForLoc.Add(Piece(x, U, 1) + U + SectionName + U + Piece(x, U, 2));
    //kt //codex original --> end else begin
    //kt //codex original --> Value := Piece(x, U, 1) + U + SectionName + U + Piece(x, U, 2);  //kt done for debugging to see Value at runtime.
    //kt //codex original --> uVTypeForLoc.Add(Value);   //Fmt:  <CPT Code>^<Section Name>^<Narrative>  //kt
    //kt //codex original --> end;
    //kt //codex original --> end;
    SL := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
    try
      tCallV(SL, 'ORWPCE VISIT', [Location, EncDt]);
      for i := 0 to SL.Count - 1 do begin
        x := SL[i];
        if CharAt(x, 1) = U then begin
          SectionName := Piece(x, U, 2);
        end else begin
          Value := Piece(x, U, 1) + U + SectionName + U + Piece(x, U, 2);
          uVTypeForLoc.Add(Value);
        end;
      end;
    finally
      SL.Free;
    end; //kt //codex 11/27/26 -- end mod --
    uVTypeLastLoc := Location;
    uVTypeLastDate := EncDt;

    //kt added block below --------------
    //Purpose: In addition to visits listed in RPC call above, we also have visits define in RPC below
    //         So need both added to list, as there may be differences in display name etc.
    //         HOWEVER, any new entries below that match CPT from above, will cause prior values
    //         to be DELETED (i.e. overwriten)
    SL := TStringList.Create;
    SectionName := '';
    CMD := 'LIST FOR USER,LOC^'+IntToStr(User.DUZ)+'^'+IntToStr(Location);
    try
      tCallV(SL, 'TMG CPRS ENCOUNTER GET VST LST', [Patient.DFN, CMD, ADateTime]);
      for i := 1 to SL.Count - 1 do begin
        x := SL.Strings[i];
        if Piece(x,'^',1) <> '1' then continue;
        if Piece(x,'^',2) = 'HEADER' then begin
          //fmt of x: 1^HEADER^<Section Name>"
          SectionName := Piece(x,'^',3);
        end else begin
          //fmt of x: 1^ENTRY^<CPT CODE>^<DISPLAY NAME>^<CPT NAME>"
          CPT := Piece(x, U, 3);
          index := uVTypeForLoc.IndexOfPiece(1, CPT);
          if index >= 0 then begin  //remove any prior entries (i.e. from traditional VA call), so no duplicate CPT entries.
            uVTypeForLoc.Delete(index);
          end;
          Value := CPT + U + SectionName + U + Piece(x, U, 4);
          uVTypeForLoc.Add(Value); //Fmt:  <CPT Code>^<Section Name>^<Narrative/DisplayName>
        end;
      end;
    finally
      SL.Free;
    end;
    //kt END of block --------------
  end;

  FastAssign(uVTypeForLoc, Dest);
end;

function AutoSelectVisit(Location: integer): boolean;
begin
  if UAutoSelLoc <> Location then
  begin
    UAutoSelVal := (sCallV('ORWPCE AUTO VISIT TYPE SELECT', [Location]) = '1');
    UAutoSelLoc := Location;
  end;
  Result := UAutoSelVal;
end;

{Diagnosis---------------------------------------------------------------------}
procedure ListDiagnosisSections(Dest: TStrings);
{ return section names in format: ListIndex^SectionName (sections begin with '^') }
var
  i: Integer;
  x: string;
begin
  //agp //kt prior --> if (uLastLocation <> uEncLocation) or (uLastDFN <> patient.DFN) then LoadEncounterForm; // reinstated, since CIDC is gone.

  //AGP WV INTEGRATE CPRS30.70 CHANGES begin
  if assigned(uEncPCEData) then begin  //kt <-- added 12/27/23
    if (uLastLocation <> uEncLocation) or (uLastDFN <> patient.DFN) or
      (uLastEncDt <> Trunc(uEncPCEData.VisitDateTime)) or PLUpdated then begin
      LoadEncounterForm; // reinstated, since CIDC is gone.
    end;
  end;  //kt <-- added
  if PLUpdated  then PLUpdated := False;
  //agp end
  for i := 0 to uDiagnoses.Count - 1 do if CharAt(uDiagnoses[i], 1) = U then begin
    x := Piece(uDiagnoses[i], U, 2);
    if Length(x) = 0 then x := '<No Section Name>';
    Dest.Add(IntToStr(i) + U + Piece(uDiagnoses[i], U, 2) + U + x);
  end;
end;

procedure ListDiagnosisCodes(Dest: TStrings; SectionIndex: Integer);
{ return diagnoses within section in format:
    diagnosis <TAB> ICDInteger <TAB> .ICDDecimal <TAB> ICD Code }  //kt <---- this format doesn't seem to match code below.
//Source of data is globally scoped uDiagnoses from here in rPCE
var
  i: Integer;
  t, c, f, p, ICDCSYS: string;
begin
  Dest.Clear;
  i := SectionIndex + 1;           // first line after the section name
  while (i < uDiagnoses.Count) and (CharAt(uDiagnoses[i], 1) <> U) do begin
    c := Piece(uDiagnoses[i], U, 1);        //kt ICD Code
    t := Piece(uDiagnoses[i], U, 2);        //kt Problem Text
    f := Piece(uDiagnoses[i], U, 3);        //kt Code Status
    p := Piece(uDiagnoses[i], U, 4);        //kt ProblemIEN
    ICDCSYS := Piece(uDiagnoses[i], U, 5);  //kt ICD Coding system
    //identify inactive codes.
    if (Pos('#', f) > 0) or (Pos('$', f) > 0) then begin
      t := '#  ' + t;    //kt this is signal that code is inactive.  See doc in AddProbsToDiagnoses()
    end;
    Dest.Add(c + U + t + U + c + U + f + U + p + U + ICDCSYS); //kt doc: ICDCode^ProblemText^ICDCode^CodeStatus^ProblemIEN^ICDCodingSystem
    Inc(i);
  end;
end;

procedure AddProbsToDiagnoses;
var
  i: integer;                 //loop index
  s : string; //kt
  EncDT: TFMDateTime;
  ICDVersion: String;
begin
  //get problem list
  EncDT := Trunc(uEncPCEData.VisitDateTime);
  uLastDFN := patient.DFN;
  ICDVersion := piece(Encounter.GetICDVersion, U, 1);
  tCallV(uProblems, 'ORWPCE ACTPROB', [Patient.DFN, EncDT]);
  {//kt documentation.  Each uProblem.Strings[i] should have following format.  From  DSELECT^GMPLENFM
	;   Piece 1:  Problem IEN
	;         2:  Problem Text
	;         3:  ICD code
	;         4:  Date of Onset     00/00/00 format
	;         5:  SC/NSC/""         serv-conn/not sc/unknown
	;         6:  Y/N/""            serv-conn/not sc/unknown
	;         7:  A/I/E/H/M/C/S/""  If problem is flagged as:
	;                               A - Agent Orange
	;                               I - Ionizing Radiation
	;                               E - Environmental Contaminants
	;                               H - Head/Neck Cancer
	;                               M - Mil Sexual Trauma
	;                               C - Combat Vet
	;                               S - SHAD
	;                                 - None
	;         8:  Special Exposure  Full text of piece 6
	;         9:  SNOMED-CT Concept Code
	;        10:  SNOMED-CT Designation Code
	;        11:  VHAT Concept VUID
	;        12:  VHAT Designation VUID
	;        13:  Code Status (#  -> ICD code inactive, $ -> SNOMED CT inactive,
	;                          #$ -> Both ICD & SNOMED CT inactive, else "")
	;        14:  ICD coding system ("ICD": ICD-9-CM, "10D": ICD-10-CM)
  }
  if uProblems.count > 0 then begin
    //add category to udiagnoses
    uDiagnoses.add(U + DX_PROBLEM_LIST_TXT);
    for i := 1 to (uProblems.count-1) do begin//start with 1 because strings[0] is the count of elements.
      //filter out 799.9 and inactive codes when ICD-9 is active
      if (ICDVersion = 'ICD') and (piece(uProblems.Strings[i],U,3) = '799.9') then continue;
      // otherwise add all active problems (including 799.9, R69, and inactive codes) to udiagnosis

      //kt ------ -mod for easier debugging, no logic change ---------------
      s := uProblems.Strings[i];
      //kt doc:      ICD code         Problem Text     Code Status       ProblemIEN       ICD Coding system
      uDiagnoses.add(piece(s,U,3) +U+ piece(s,U,2) +U+ piece(s,U,13) +U+ piece(s,U,1) +U+ piece(s, U, 14));
      //kt original --> uDiagnoses.add(piece(uProblems.Strings[i], U, 3) + U + piece(uProblems.Strings[i], U, 2) + U +
      //kt original -->                  piece(uProblems.Strings[i], U, 13) + U + piece(uProblems.Strings[i], U, 1) + U +
      //kt original -->                  piece(uProblems.Strings[i], U, 14));
      //kt ------------ end mod ----------------
    end;

    //1.3.10
    if BILLING_AWARE then begin
      //  add New Section and dx codes to Encounter Diagnosis Section and Code List.
      //  Diagnoses  ->  Provider/Patient/24 hrs
      uDiagnoses.add(UBAConst.ENCOUNTER_TODAYS_DX); //BAPHII 1.3.10
      //BADxList := AddProviderPatientDaysDx(UBACore.uDxLst, IntToStr(Encounter.Provider), Patient.DFN); //BAPHII 1.3.10
      rpcGetProviderPatientDaysDx(IntToStr(Encounter.Provider), Patient.DFN); //BAPHII 1.3.10

      for i := 0 to (UBACore.uDxLst.Count-1) do begin //BAPHII 1.3.10
         uDiagnoses.add(UBACore.uDxLst[i]); //BAPHII 1.3.10
       end;
      //  Code added after presentation.....
      //  Add Personal Diagnoses Section and Codes to Encounter Diagnosis Section and Code List.
      UBACore.uDxLst.Clear;
      uDiagnoses.Add(UBAConst.ENCOUNTER_PERSONAL_DX);
      UBACore.uDxLst := rpcGetPersonalDxList(User.DUZ);
      for i := 0 to (UBACore.uDxLst.Count -1) do begin
        uDiagnoses.Add(UBACore.uDxLst.Strings[i]);
      end;
    end;

  end;
end;
{Immunizations-----------------------------------------------------------------}
procedure LoadImmReactionItems(Dest: TStrings);
begin
  tCallV(Dest,'ORWPCE GET SET OF CODES',['9000010.11','.06','1']);
end;

procedure LoadImmSeriesItems(Dest: TStrings);
{loads items into combo box on Immunixation screen}
begin
  tCallV(Dest,'ORWPCE GET SET OF CODES',['9000010.11','.04','1']);
end;

procedure ListImmunizSections(Dest: TStrings);
{ return section names in format: ListIndex^SectionName (sections begin with '^') }
var
  i: Integer;
  x: string;
begin
  if (uLastLocation <> uEncLocation) then LoadEncounterForm;
  for i := 0 to uImmunizations.Count - 1 do if CharAt(uImmunizations[i], 1) = U then
  begin
    x := Piece(uImmunizations[i], U, 2);
    if Length(x) = 0 then x := '<No Section Name>';
    Dest.Add(IntToStr(i) + U + Piece(uImmunizations[i], U, 2) + U + x);
  end;
end;

procedure ListImmunizCodes(Dest: TStrings; SectionIndex: Integer);
{ return procedures within section in format: procedure <TAB> CPT code <TAB><TAB> CPT code}
var
  i: Integer;
begin
  Dest.Clear;
  i := SectionIndex + 1;           // first line after the section name
  while (i < uImmunizations.Count) and (CharAt(uImmunizations[i], 1) <> U) do
  begin
    Dest.Add(Pieces(uImmunizations[i], U, 1, 2));
    Inc(i);
  end;
end;


{Procedures--------------------------------------------------------------------}
procedure ListProcedureSections(Dest: TStrings);
{ return section names in format: ListIndex^SectionName (sections begin with '^') }
var
  i: Integer;
  x: string;
begin
  if (uLastLocation <> uEncLocation) then LoadEncounterForm;
  for i := 0 to uProcedures.Count - 1 do if CharAt(uProcedures[i], 1) = U then
  begin
    x := Piece(uProcedures[i], U, 2);
    if Length(x) = 0 then x := '<No Section Name>';
    Dest.Add(IntToStr(i) + U + Piece(uProcedures[i], U, 2) + U + x);
  end;
end;

procedure ListProcedureCodes(Dest: TStrings; SectionIndex: Integer);
{ return procedures within section in format: procedure <TAB> CPT code <TAB><TAB> CPT code}
//Piece 12 are CPT Modifiers, Piece 13 is a flag indicating conversion of Piece 12 from
//modifier code to modifier IEN (updated in UpdateModifierList routine)
var
  i: Integer;
begin
  Dest.Clear;
  i := SectionIndex + 1;           // first line after the section name
  while (i < uProcedures.Count) and (CharAt(uProcedures[i], 1) <> U) do
  begin
    Dest.Add(Pieces(uProcedures[i], U, 1, 2) + U + Piece(uProcedures[i], U, 1) + U +
             Piece(uProcedures[i], U, 12) + U + Piece(uProcedures[i], U, 13) + U +
             IntToStr(i));
    Inc(i);
  end;
end;

function MixedCaseModifier(const inStr: string): string;
begin
  Result := inStr;
  SetPiece(Result, U, 2, MixedCase(Trim(Piece(Result, U, 2))));
end;

function ModifierIdx(ModIEN: string): integer;
var
  EncDt: TFMDateTime;
begin
  Result := uModifiers.IndexOfPiece(ModIEN);
  if(Result < 0) then
    begin
      if Assigned(uEncPCEData) then         // may not exist yet on display of note and PCE data
        EncDT := Trunc(uEncPCEData.VisitDateTime)
      else if Encounter.DateTime > 0 then   // really need note date/time next, but can't get to it
        EncDT := Trunc(Encounter.DateTime)
      else
        EncDT := FMToday;
      Result := uModifiers.Add(MixedCaseModifier(sCallV('ORWPCE GETMOD', [ModIEN, EncDt])));
    end;
end;

function ModifierList(CPTCode: string): string;
// uModifiers list contains <@>CPTCode;ModCount;^Mod1Index^Mod2Index^...^ModNIndex
//    or                    MODIEN^MODDescription^ModCode
const  CPTCodeHeader = '<@>';
var
  i, idx: integer;
  s, ModIEN: string;
  EncDt: TFMDateTime;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  if not Assigned(uModifiers) then exit;
  EncDT := Trunc(uEncPCEData.VisitDateTime);
  idx := uModifiers.IndexOfPiece(CPTCodeHeader + CPTCode, ';', 1);
  if idx < 0 then begin
    //kt //codex 11/27/26 -- prior code below --
    //kt //codex original --> //kt CallV('ORWPCE CPTMODS', [CPTCode, EncDt]);
    //kt //codex original --> CallV('TMG ORWPCE CPTMODS', [CPTCode, EncDt]);   //kt
    //kt //codex original --> s := CPTCodeHeader + CPTCode + ';' + IntToStr(RPCBrokerV.Results.Count) + ';' + U;
    //kt //codex original --> for i := 0 to RPCBrokerV.Results.Count - 1 do begin
    //kt //codex original --> ModIEN := piece(RPCBrokerV.Results[i], U, 1);
    //kt //codex original --> idx := uModifiers.IndexOfPiece(ModIEN);
    //kt //codex original --> if idx < 0 then begin
    //kt //codex original --> idx := uModifiers.Add(MixedCaseModifier(RPCBrokerV.Results[i]));
    //kt //codex original --> end;
    //kt //codex original --> s := s + IntToStr(idx) + U;
    //kt //codex original --> end;
    //kt //codex original --> idx := uModifiers.Add(s);
    BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
    try
      tCallV(BrokerResults, 'TMG ORWPCE CPTMODS', [CPTCode, EncDt]);
      s := CPTCodeHeader + CPTCode + ';' + IntToStr(BrokerResults.Count) + ';' + U;
      for i := 0 to BrokerResults.Count - 1 do begin
        ModIEN := Piece(BrokerResults[i], U, 1);
        idx := uModifiers.IndexOfPiece(ModIEN);
        if idx < 0 then begin
          idx := uModifiers.Add(MixedCaseModifier(BrokerResults[i]));
        end;
        s := s + IntToStr(idx) + U;
      end;
      idx := uModifiers.Add(s);
    finally
      BrokerResults.Free;
    end; //kt //codex 11/27/26 -- end mod --
  end;
  Result := uModifiers[idx]; //e.g. '<@>99214;42;^0^1^2^3^4^5^6^7^8^9^10^11^12^13^14^15^16^17^18^19^20^21^22^23^24^25^26^27^28^29^30^31^32^33^34^35^36^37^38^39^40^41^'
end;

procedure ListCPTModifiers(Dest: TStrings; CPTCodes, NeededModifiers: string);
//CPTCodes expected in the format of code^code^code
//NeededModifiers in format of ModIEN1;ModIEN2;ModIEN3
var
  TmpSL: TStringList;
  i, j, idx, cnt, found: integer;
  s, Code: string;

begin
  if (not assigned(uModifiers)) then uModifiers := TORStringList.Create;
  if (copy(CPTCodes, length(CPTCodes), 1) <> U) then
    CPTCodes := CPTCodes + U;
  if (copy(NeededModifiers, length(NeededModifiers), 1) <> ';') then
    NeededModifiers := NeededModifiers + ';';

  TmpSL := TStringList.Create;
  try
    repeat  //Cycle through pieces of CPTCodes.  Expected format: code^code^code^
      i := pos(U, CPTCodes);
      if(i > 0) then begin
        Code := copy(CPTCodes, 1, i-1);
        delete(CPTCodes,1,i);
        if(Code <> '') then begin
          TmpSL.Add(ModifierList(Code)); //calls RPC if needed
        end;
        i := pos(U, CPTCodes);
      end;
    until(i = 0);
    if(TmpSL.Count = 0) then begin
      s := ';0;'
    end else if(TmpSL.Count = 1) then begin
      s := TmpSL[0]
    end else begin
      s := '';
      found := 0;
      cnt := StrToIntDef(piece(TmpSL[0], ';', 2), 0);
      for i := 1 to cnt do begin
        Code := U + Piece(TmpSL[0], U, i+1);
        for j := 1 to TmpSL.Count-1 do begin
          if(pos(Code + U, TmpSL[j]) = 0) then begin
            Code := '';
            break;
          end;
        end;
        if(Code <> '') then begin
          s := s + Code;
          inc(found);
        end;
      end;
      s := s + U;
      SetPiece(s , U, 1, ';' + IntToStr(Found) + ';');
    end;
  finally
    TmpSL.Free;
  end;
  //example s: '<@>99214;42;^0^1^2^3^4^5^6^7^8^9^10^11^12^13^14^15^16^17^18^19^20^21^22^23^24^25^26^27^28^29^30^31^32^33^34^35^36^37^38^39^40^41^'
  //            <@>code;count;^refIdx^...  refIdx is index in uModifiers[]
  Dest.Clear;
  cnt := StrToIntDef(piece(s, ';', 2), 0);
  if(NeededModifiers <> '') then begin
    found := cnt;
    repeat
      i := pos(';',NeededModifiers);
      if(i > 0) then begin
        idx := StrToIntDef(copy(NeededModifiers,1,i-1),0);
        if(idx > 0) then begin
          Code := IntToStr(ModifierIdx(IntToStr(idx))) + U;
          if(pos(U+Code, s) = 0) then begin
            s := s + Code;
            inc(cnt);
          end;
        end;
        delete(NeededModifiers,1,i);
      end;
    until(i = 0);
    if(found <> cnt) then begin
      SetPiece(s , ';', 2, IntToStr(cnt));
    end;
  end;
  for i := 1 to cnt do begin
    idx := StrToIntDef(piece(s, U, i + 1), -1);
    if(idx >= 0) then begin
      Dest.Add(uModifiers[idx]);  //Format: Ref#^Description^Code. e.g. '390^Actual Item/Service Ordered^GK'
    end;
  end;
end;

function ModifierName(ModIEN: string): string;
begin
  if(not assigned(uModifiers)) then uModifiers := TORStringList.Create;
  Result := piece(uModifiers[ModifierIdx(ModIEN)], U, 2);
end;

function ModifierCode(ModIEN: string): string;
begin
  if(not assigned(uModifiers)) then uModifiers := TORStringList.Create;
  Result := piece(uModifiers[ModifierIdx(ModIEN)], U, 3);
end;

function UpdateModifierList(Dest: TStrings; Index: integer): string;
var
  i, idx, LastIdx: integer;
  Tmp, OKMods, Code: string;
  OK: boolean;

begin
  if(Piece(Dest[Index], U, 5) = '1') then
    Result := Piece(Dest[Index],U,4)
  else
  begin
    Tmp := Piece(Dest[Index], U, 4);
    Result := '';
    OKMods := ModifierList(Piece(Dest[Index], U, 1))+U;
    i := 1;
    repeat
      Code := Piece(Tmp,';',i);
      if(Code <> '') then
      begin
        LastIdx := -1;
        OK := FALSE;
        repeat
          idx := uModifiers.IndexOfPiece(Code, U, 3, LastIdx);
          if(idx > 0) then
          begin
            if(pos(U + IntToStr(idx) + U, OKMods)>0) then
            begin
              Result := Result + piece(uModifiers[idx],U,1) + ';';
              OK := TRUE;
            end
            else
              LastIdx := Idx;
          end;
        until(idx < 0) or OK;
        inc(i);
      end
    until(Code = '');
    Tmp := Dest[Index];
    SetPiece(Tmp,U,4,Result);
    SetPiece(Tmp,U,5,'1');
    Dest[Index] := Tmp;
    idx := StrToIntDef(piece(Tmp,U,6),-1);
    // 7/17/23 -> PRIOR LINE if (idx >= 0) then
    if(idx >= 0)and(idx<uProcedures.count) then   //Added the AND as a sanity check because some indexes were beyond the count   ELH  7/17/23
    begin
      Tmp := uProcedures[idx];
      SetPiece(Tmp,U,12,Result);
      SetPiece(Tmp,U,13,'1');
      uProcedures[idx] := Tmp;
    end;
  end;
end;

{//kt moving to fTMGVisitType

//TORListBox
//kt original --> function UpdateVisitTypeModifierList(Dest: TStrings; Index: integer): string;
function UpdateVisitTypeModifierList(lb : TORListBox; Index: integer): string;
//called from TfrmVisitType
//Dest is always frmVisitType.lbxVisits.Items
var
  i, idx, LastIdx: integer;
  Tmp, OKMods, Code: string;
  OK: boolean;
  Data : string; //kt added
  Dest: TStrings; //kt added
  Checked : boolean; //kt
  ClickCheckEvent :  TORItemNotifyEvent; //kt
  ClickEvent : TNotifyEvent; //kt
begin
  Dest := lb.Items; //kt added
  if (Index < 0) or (Index >= Dest.Count) then exit; //kt added
  if not Assigned(uModifiers) then exit; //kt added
  Data := Dest[Index]; //kt mod for easier debugging.  All instances of 'Data' below used to be Dest[Index]
  if(Piece(Data, U, 7) = '1') then begin //kt: I think this is a 'Already Checked' flag.
    Result := Piece(Data,U,6)
  end else begin
    Tmp := Piece(Data, U, 6);  //This is modifier code.  e.g. '10', from '99214^Extended Exam       20-30 Min^Extended Exam^20-30 Min^99214^10'
    Result := '';
    OKMods := ModifierList(Piece(Data, U, 1))+U; //e.g. '<@>99214;42;^0^1^2^3^4^5^6^7^8^9^10^11^12^13^14^15^16^17^18^19^20^21^22^23^24^25^26^27^28^29^30^31^32^33^34^35^36^37^38^39^40^41^^'
    i := 1;
    repeat
      Code := Piece(Tmp,';',i);  //e.g. '10'  //Modier code.  may be Alphanumeric, e.g. 'GT'
      if(Code <> '') then begin
        LastIdx := -1;
        OK := FALSE;
        repeat
          idx := uModifiers.IndexOfPiece(Code, U, 3, LastIdx);
          if(idx > 0) then begin
            if(pos(U + IntToStr(idx) + U, OKMods)>0) then begin
              Result := Result + piece(uModifiers[idx],U,1) + ';';
              OK := TRUE;
            end else begin
              LastIdx := Idx;
            end;
          end;
        until(idx < 0) or OK;
        inc(i);
      end
    until(Code = '');
    Tmp := Data;
    SetPiece(Tmp,U,6,Result);
    SetPiece(Tmp,U,7,'1');  //kt: Set Flag.  I think this is a 'Already Checked' flag.
    Checked := lb.Checked[Index]; //kt
    //turn off click event handlers
    ClickCheckEvent := lb.OnClickCheck; lb.OnClickCheck := nil; //kt
    ClickEvent      := lb.OnClick;      lb.OnClick := nil;      //kt
    Dest[Index] := Tmp;  //kt NOTE: For some reason, this changes the Checked property of the Dest list
    lb.Checked[Index] := Checked; //kt  restore checked value
    //restore click event handlers
    lb.OnClickCheck := ClickCheckEvent;  //kt
    lb.OnClick := ClickEvent;            //kt
    idx := StrToIntDef(piece(Tmp,U,8),-1);
    if(idx >= 0) then begin
      Tmp := uProcedures[idx];
      SetPiece(Tmp,U,12,Result);
      SetPiece(Tmp,U,13,'1');
      uProcedures[idx] := Tmp;
    end;
  end;
end;
}

{SkinTests---------------------------------------------------------------------}
procedure LoadSkResultsItems(Dest: TStrings);  
begin
  tCallV(Dest,'ORWPCE GET SET OF CODES',['9000010.12','.04','1']);
end;

procedure ListSkinSections(Dest: TStrings);                    
{ return section names in format: ListIndex^SectionName (sections begin with '^') }
var
  i: Integer;
  x: string;
begin
  if (uLastLocation <> uEncLocation) then LoadEncounterForm;
  for i := 0 to uSkinTests.Count - 1 do if CharAt(uSkinTests[i], 1) = U then
  begin
    x := Piece(uSkinTests[i], U, 2);
    if Length(x) = 0 then x := '<No Section Name>';
    Dest.Add(IntToStr(i) + U + Piece(uSkinTests[i], U, 2) + U + x);
  end;
end;


procedure ListSkinCodes(Dest: TStrings; SectionIndex: Integer);
{ return procedures within section in format: procedure <TAB> CPT code <TAB><TAB> CPT code}
var
  i: Integer;
begin
  Dest.Clear;
  i := SectionIndex + 1;           // first line after the section name
  while (i < uSkinTests.Count) and (CharAt(uSkinTests[i], 1) <> U) do
  begin
    Dest.Add(Pieces(uSkinTests[i], U, 1, 2));
    Inc(i);
  end;
end;


{Patient Education-------------------------------------------------------------}
procedure LoadPEDLevelItems(Dest: TStrings);  
begin
  tCallV(Dest,'ORWPCE GET SET OF CODES',['9000010.16','.06','1']);
end;

procedure ListPatientSections(Dest: TStrings);                    
{ return Sections in format: ListIndex^SectionName (sections begin with '^') }
var
  i: Integer;
  x: string;
begin
  if (uLastLocation <> uEncLocation) then LoadEncounterForm;
  for i := 0 to uPatientEds.Count - 1 do if CharAt(uPatientEds[i], 1) = U then
  begin
    x := Piece(uPatientEds[i], U, 2);
    if Length(x) = 0 then x := '<No Section Name>';
    Dest.Add(IntToStr(i) + U + Piece(uPatientEds[i], U, 2) + U + x);
  end;
end;


procedure ListPatientCodes(Dest: TStrings; SectionIndex: Integer);
{ return PatientEds within section in format: procedure <TAB> CPT code <TAB><TAB> CPT code}
var
  i: Integer;
begin
  Dest.Clear;
  i := SectionIndex + 1;           // first line after the section name
  while (i < uPatientEds.Count) and (CharAt(uPatientEds[i], 1) <> U) do
  begin
    Dest.Add(Pieces(uPatientEds[i], U, 1, 2));
    Inc(i);
  end;
end;



{HealthFactors-------------------------------------------------------------}
procedure LoadHFLevelItems(Dest: TStrings);  
begin
  tCallV(Dest,'ORWPCE GET SET OF CODES',['9000010.23','.04','1']);
end;

procedure ListHealthSections(Dest: TStrings);                    
{ return Sections in format: ListIndex^SectionName (sections begin with '^') }
var
  i: Integer;
  x: string;
begin
  if (uLastLocation <> uEncLocation) then LoadEncounterForm;
  for i := 0 to uHealthFactors.Count - 1 do if CharAt(uHealthFactors[i], 1) = U then
  begin
    x := Piece(uHealthFactors[i], U, 2);
    if Length(x) = 0 then x := '<No Section Name>';
    Dest.Add(IntToStr(i) + U + Piece(uHealthFactors[i], U, 2) + U + x);
  end;
end;


procedure ListHealthCodes(Dest: TStrings; SectionIndex: Integer);
{ return PatientEds within section in format: procedure <TAB> CPT code <TAB><TAB> CPT code}
var
  i: Integer;
begin
  Dest.Clear;
  i := SectionIndex + 1;           // first line after the section name
  while (i < uHealthFactors.Count) and (CharAt(uHealthFactors[i], 1) <> U) do
  begin
    Dest.Add(Pieces(uHealthFactors[i], U, 1, 2));
    Inc(i);
  end;
end;



{Exams-------------------------------------------------------------------------}
procedure LoadXAMResultsItems(Dest: TStrings);  
begin
  tCallV(Dest,'ORWPCE GET SET OF CODES',['9000010.13','.04','1']);
end;

procedure LoadHistLocations(Dest: TStrings);
var
  i, j, tlen: integer;
  tmp: string;

begin
  tCallV(Dest,'ORQQPX GET HIST LOCATIONS',[]);
  for i := 0 to (Dest.Count - 1) do
  begin
    tmp := MixedCase(dest[i]);
    j := pos(', ',tmp);
    tlen := length(tmp);
    if(j > 0) and (j < (tlen - 2)) and (pos(tmp[j+2],UpperCaseLetters) > 0) and
      (pos(tmp[j+3],LowerCaseLetters)>0) and ((j = (tlen-3)) or (pos(tmp[j+4],LowerCaseLetters)=0)) then
      tmp[j+3] := UpCase(tmp[j+3]);
    if(tlen > 1) then
    begin
      if(pos(tmp[tlen],Digits) > 0) and (pos(tmp[tlen-1],Digits)=0) then
        insert(' ',tmp, tlen);
    end;
    dest[i] := tmp;
  end;
end;

procedure ListExamsSections(Dest: TStrings);                    
{ return Sections in format: ListIndex^SectionName (sections begin with '^') }
var
  i: Integer;
  x: string;
begin
  if (uLastLocation <> uEncLocation) then LoadEncounterForm;
  for i := 0 to uExams.Count - 1 do if CharAt(uExams[i], 1) = U then
  begin
    x := Piece(uExams[i], U, 2);
    if Length(x) = 0 then x := '<No Section Name>';
    Dest.Add(IntToStr(i) + U + Piece(uExams[i], U, 2) + U + x);
  end;
end;


procedure ListExamsCodes(Dest: TStrings; SectionIndex: Integer);
{ return PatientEds within section in format: procedure <TAB> CPT code <TAB><TAB> CPT code}
var
  i: Integer;
begin
  Dest.Clear;
  i := SectionIndex + 1;           // first line after the section name
  while (i < uExams.Count) and (CharAt(uExams[i], 1) <> U) do
  begin
    Dest.Add(Pieces(uExams[i], U, 1, 2));
    Inc(i);
  end;
end;





{------------------------------------------------------------------------------}
function EligbleConditions: TSCConditions;
{ return a record listing the conditions for which a patient is eligible }
var
  x: string;
begin
  x := sCallV('ORWPCE SCSEL', [Patient.DFN, Encounter.DateTime, uEncLocation]);
  with Result do
  begin
    SCAllow  := Piece(Piece(x, ';', 1), U, 1) = '1';
    SCDflt   := Piece(Piece(x, ';', 1), U, 2) = '1';
    AOAllow  := Piece(Piece(x, ';', 2), U, 1) = '1';
    AODflt   := Piece(Piece(x, ';', 2), U, 2) = '1';
    IRAllow  := Piece(Piece(x, ';', 3), U, 1) = '1';
    IRDflt   := Piece(Piece(x, ';', 3), U, 2) = '1';
    ECAllow  := Piece(Piece(x, ';', 4), U, 1) = '1';
    ECDflt   := Piece(Piece(x, ';', 4), U, 2) = '1';
    MSTAllow := Piece(Piece(x, ';', 5), U, 1) = '1';
    MSTDflt  := Piece(Piece(x, ';', 5), U, 2) = '1';
    HNCAllow := Piece(Piece(x, ';', 6), U, 1) = '1';
    HNCDflt  := Piece(Piece(x, ';', 6), U, 2) = '1';
    CVAllow  := Piece(Piece(x, ';', 7), U, 1) = '1';
    CVDflt   := Piece(Piece(x, ';', 7), U, 2) = '1';
    SHDAllow := Piece(Piece(x, ';', 8), U, 1) = '1';
    SHDDflt  := Piece(Piece(x, ';', 8), U, 2) = '1';
  end;
end;

procedure ListSCDisabilities(Dest: TStrings);
{ return text listing a patient's rated disabilities and % service connected }
begin
  //kt //codex original --> CallV('ORWPCE SCDIS', [Patient.DFN]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORWPCE SCDIS', [Patient.DFN]); //kt //codex 11/27/26
end;

procedure LoadPCEDataForNote(Dest: TStrings; ANoteIEN: Integer; VStr: string);
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original --> if(ANoteIEN < 1) then
  //kt //codex original -->   CallV('ORWPCE PCE4NOTE', [ANoteIEN, Patient.DFN, VStr])
  //kt //codex original --> else
  //kt //codex original -->   CallV('ORWPCE PCE4NOTE', [ANoteIEN]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  if ANoteIEN < 1 then begin //kt //codex 11/27/26 -- begin mod --
    tCallV(Dest, 'ORWPCE PCE4NOTE', [ANoteIEN, Patient.DFN, VStr]);
  end else begin
    tCallV(Dest, 'ORWPCE PCE4NOTE', [ANoteIEN]);
  end; //kt //codex 11/27/26 -- end mod --
end;

function GetVisitIEN(NoteIEN: Integer): string;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original --> if(NoteIEN < 1) then
//kt //codex original --> CallV('ORWPCE GET VISIT', [NoteIEN, Patient.DFN, Encounter.VisitStr])
//kt //codex original --> else
//kt //codex original --> CallV('ORWPCE GET VISIT', [NoteIEN]);
//kt //codex original --> if(RPCBrokerV.Results.Count > 0) then
//kt //codex original --> Result := RPCBrokerV.Results[0]
//kt //codex original --> else
//kt //codex original --> Result := '0';
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    if NoteIEN < 1 then begin
      tCallV(BrokerResults, 'ORWPCE GET VISIT', [NoteIEN, Patient.DFN, Encounter.VisitStr]);
    end else begin
      tCallV(BrokerResults, 'ORWPCE GET VISIT', [NoteIEN]);
    end;
    if BrokerResults.Count > 0 then begin
      Result := BrokerResults[0];
    end else begin
      Result := '0';
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt procedure SavePCEData(PCEList: TStringList; ANoteIEN, ALocation: integer);
procedure SavePCEData(PCEList: TStringList; ANoteIEN, ALocation: integer; ForceForegroundSave : boolean = false);  //kt added ForceForegroundSave
const //kt //codex 12/15/26 -- begin mod --
  // Bound the client reply wait for foreground saves. VistA can still
  // complete the save after this deadline, so the outcome is unknown.
  ForegroundReplyTimeoutMS = 5000;
begin
  if not ForceForegroundSave then begin
    CallV('ORWPCE SAVE', [PCEList, ANoteIEN, ALocation, ForceForegroundSave]);
    Exit;
  end;
  try
    CallV('ORWPCE SAVE', [PCEList, ANoteIEN, ALocation, ForceForegroundSave], ForegroundReplyTimeoutMS);
  except
    on E: EBrokerError do begin
      if E.Code = WSAETIMEDOUT then begin
        // The frame treats an unhandled EBrokerError as a reason to close CPRS.
        //kt //codex original --> raise Exception.Create('VistA did not confirm the foreground encounter save within five seconds. ' +
        //kt //codex original -->   'The save may still complete on the server.');
        raise Exception.Create('VistA did not reply to ORWPCE SAVE within five seconds. ' +
          'The save may still complete on the server.' + sLineBreak + sLineBreak +
          Format('Broker error %d (%s) while %s.', [E.Code, E.Mnemonic, E.Action]));
      end;
      raise;
    end;
  end; //kt //codex 12/15/26 -- end mod --
end;

{-----------------------------------------------------------------------------}

function DataHasCPTCodes(AList: TStrings): boolean;
var
  i: integer;
  vl: string;
  BrokerResults: TStringList; //kt //codex 11/27/26

begin
  if(not assigned(uHasCPT)) then
    uHasCPT := TStringList.Create;
  Result := FALSE;
  i := 0;
  while(i < AList.Count) do
  begin
    vl := uHasCPT.Values[AList[i]];
    if(vl = '1') then
    begin
      Result := TRUE;
      exit;
    end
    else
    if(vl = '0') then
      AList.Delete(i)
    else
      inc(i);
  end;
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original --> if(AList.Count > 0) then
  //kt //codex original --> begin
  //kt //codex original --> with RPCBrokerV do
  //kt //codex original --> begin
  //kt //codex original --> ClearParameters := True;
  //kt //codex original --> RemoteProcedure := 'ORWPCE HASCPT';
  //kt //codex original --> Param[0].PType := list;
  //kt //codex original --> with Param[0] do
  //kt //codex original --> begin
  //kt //codex original --> for i := 0 to AList.Count-1 do
  //kt //codex original --> Mult[inttostr(i+1)] := AList[i];
  //kt //codex original --> end;
  //kt //codex original --> CallBroker;
  //kt //codex original --> for i := 0 to RPCBrokerV.Results.Count-1 do
  //kt //codex original --> begin
  //kt //codex original --> if(Piece(RPCBrokerV.Results[i],'=',2) = '1') then
  //kt //codex original --> begin
  //kt //codex original --> Result := TRUE;
  //kt //codex original --> break;
  //kt //codex original --> end;
  //kt //codex original --> end;
  //kt //codex original --> FastAddStrings(RPCBrokerV.Results, uHasCPT);
  //kt //codex original --> end;
  //kt //codex original --> end;
  if AList.Count > 0 then begin //kt //codex 11/27/26 -- begin mod --
    BrokerResults := TStringList.Create;
    try
      tCallV(BrokerResults, 'ORWPCE HASCPT', [AList]);
      for i := 0 to BrokerResults.Count - 1 do begin
        if Piece(BrokerResults[i], '=', 2) = '1' then begin
          Result := True;
          Break;
        end;
      end;
      FastAddStrings(BrokerResults, uHasCPT);
    finally
      BrokerResults.Free;
    end;
  end; //kt //codex 11/27/26 -- end mod --
end;

function GetAskPCE(Loc: integer): TAskPCE;
begin
  if(uAPUser <> User.DUZ) or (uAPLoc <> Loc) then
  begin
    uAPUser := User.DUZ;
    uAPLoc := Loc;
    uAPAsk := TAskPCE(StrToIntDef(sCallV('ORWPCE ASKPCE', [User.DUZ, Loc]), 0));
  end;
  Result := uAPAsk;
end;

function HasVisit(const ANoteIEN, ALocation: integer; const AVisitDate: TFMDateTime): Integer;
begin
  Result := StrToIntDef(sCallV('ORWPCE HASVISIT', [ANoteIEN, Patient.DFN, ALocation, AVisitDate]), -1);
end;

{-----------------------------------------------------------------------------}
function CheckActivePerson(provider:String;DateTime:TFMDateTime): boolean;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original --> RetVal: String;
//kt //codex original --> begin
//kt //codex original --> Callv('ORWPCE ACTIVE PROV',[provider,FloatToStr(DateTime)]);
//kt //codex original --> retval := RPCBrokerV.Results[0];
//kt //codex original --> if StrToInt(RetVal) = 1 then result := true
//kt //codex original --> else result := false;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  RetVal: string;
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWPCE ACTIVE PROV', [provider, FloatToStr(DateTime)]);
    RetVal := BrokerResults[0];
    Result := StrToInt(RetVal) = 1;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function ForcePCEEntry(Loc: integer): boolean;
begin
  if(Loc <> uLastForceLoc) then
  begin
    uLastForce := (sCallV('ORWPCE FORCE', [User.DUZ, Loc]) = '1');
    uLastForceLoc := Loc;
  end;
  Result := uLastForce;
end;

procedure LoadcboOther(Dest: TStrings; Location, fOtherApp: Integer);
{loads items into combo box on Immunization screen}
var
  IEN, RPC: string;
  TmpSL: TORStringList;
  BrokerResults: TStringList; //kt //codex 11/27/26
  i, j, idx, typ: integer;

begin
  TmpSL := TORStringList.Create;
  try
    Idx := 0;
    case fOtherApp of
      PCE_IMM: begin typ := 1; RPC := 'ORWPCE GET IMMUNIZATION TYPE';           end;
      PCE_SK:  begin typ := 2; RPC := 'ORWPCE GET SKIN TEST TYPE';              end;
      PCE_PED: begin typ := 3; RPC := 'ORWPCE GET EDUCATION TOPICS';            end;
      PCE_HF:  begin typ := 4; RPC := 'ORWPCE GET HEALTH FACTORS TY'; Idx := 1; end;
      PCE_XAM: begin typ := 5; RPC := 'ORWPCE GET EXAM TYPE';                   end;
      else     begin typ := 0; RPC := '';                                       end;
    end;
    if typ > 0 then
    begin
      if idx = 0 then
      begin
        if (typ = 1) or (typ = 2) then
          tCallV(TmpSL,RPC,[uEncPCEData.VisitDateTime])
        else
          tCallV(TmpSL,RPC,[nil]);
      end
      else
        tCallV(TmpSL,RPC,[idx]);
      //kt //codex 11/27/26 -- prior code below --
      //kt //codex original --> CallV('ORWPCE GET EXCLUDED', [Location, Typ]);
      //kt //codex original --> for i := 0 to RPCBrokerV.Results.Count-1 do
      //kt //codex original --> begin
      //kt //codex original --> IEN := piece(RPCBrokerV.Results[i],U,2);
      //kt //codex original --> idx := TmpSL.IndexOfPiece(IEN);
      //kt //codex original --> if idx >= 0 then
      //kt //codex original --> begin
      //kt //codex original --> TmpSL.Delete(idx);
      //kt //codex original --> if fOtherApp = PCE_HF then
      //kt //codex original --> begin
      //kt //codex original --> j := 0;
      //kt //codex original --> while (j < TmpSL.Count) do
      //kt //codex original --> begin
      //kt //codex original --> if IEN = Piece(TmpSL[J],U,4) then
      //kt //codex original --> TmpSL.Delete(j)
      //kt //codex original --> else
      //kt //codex original --> inc(j);
      //kt //codex original --> end;
      //kt //codex original --> end;
      //kt //codex original --> end;
      //kt //codex original --> end;
      BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
      try
        tCallV(BrokerResults, 'ORWPCE GET EXCLUDED', [Location, Typ]);
        for i := 0 to BrokerResults.Count - 1 do begin
          IEN := Piece(BrokerResults[i], U, 2);
          idx := TmpSL.IndexOfPiece(IEN);
          if idx >= 0 then begin
            TmpSL.Delete(idx);
            if fOtherApp = PCE_HF then begin
              j := 0;
              while j < TmpSL.Count do begin
                if IEN = Piece(TmpSL[j], U, 4) then begin
                  TmpSL.Delete(j);
                end else begin
                  Inc(j);
                end;
              end;
            end;
          end;
        end;
      finally
        BrokerResults.Free;
      end; //kt //codex 11/27/26 -- end mod --
    end;
    FastAssign(TmpSL, Dest);
  finally
    TmpSL.Free;
  end;
end;

{
function SetRPCEncouterInfo(PCEData: TPCEData): boolean;
begin
  if (SetRPCEncLocation(PCEData.location) = False) or (SetRPCEncDateTime(PCEData.DateTime) = False) then
    result := False
  else result := True;
end;
}

function SetRPCEncLocation(Loc: Integer): boolean;
begin
  uEncLocation := Loc;
  Result := (uEncLocation <> 0);
end;

{
function SetRPCEncDateTime(DT: TFMDateTime): boolean;
begin
  uEncDateTime := 0.0;
  result := False;
  uEncDateTime := DT;
  if uEncDateTime > 0.0 then result := true;
end;
}

function PCERPCEncLocation: integer;
begin
  result := uEncLocation;
end;

{
function PCERPCEncDateTime: TFMDateTime;
begin
  result := uEncDateTime;
end;
}

function GetLocSecondaryVisitCode(Loc: integer): char;
begin
  if (Loc <> uLastIsClinicLoc) then
  begin
    uLastIsClinicLoc := Loc;
    uLastIsClinic := (sCallV('ORWPCE ISCLINIC', [Loc]) = '1');
  end;
  if uLastIsClinic then
    Result := 'I'
  else
    Result := 'D';
end;

function GAFOK: boolean;
begin
  if(not uGAFOKCalled) then
  begin
    uGAFOK := (sCallV('ORWPCE GAFOK', []) = '1');
    uGAFOKCalled := TRUE;
  end;
  Result := uGAFOK;
end;

function MHClinic(const Location: integer): boolean;
begin
  if GAFOK then
    Result := (sCallV('ORWPCE MHCLINIC', [Location]) = '1')
  else
    Result := FALSE;
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure RecentGAFScores(const Limit: integer);
//kt //codex original --> begin
//kt //codex original -->   if(GAFOK) then
//kt //codex original -->   begin
//kt //codex original -->     with RPCBrokerV do
//kt //codex original -->     begin
//kt //codex original -->       ClearParameters := True;
//kt //codex original -->       RemoteProcedure := 'ORWPCE LOADGAF';
//kt //codex original -->       Param[0].PType := list;
//kt //codex original -->       with Param[0] do
//kt //codex original -->       begin
//kt //codex original -->         Mult['"DFN"'] := Patient.DFN;
//kt //codex original -->         Mult['"LIMIT"'] := IntToStr(Limit);
//kt //codex original -->       end;
//kt //codex original -->       CallBroker;
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original --> end;
procedure RecentGAFScores(const Limit: integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  GAFParam: TParamRecord;
begin
  if not GAFOK then begin
    Dest.Clear;
    Exit;
  end;
  GAFParam := TParamRecord.Create(nil);
  try
    GAFParam.PType := list;
    GAFParam.Mult['"DFN"'] := Patient.DFN;
    GAFParam.Mult['"LIMIT"'] := IntToStr(Limit);
    tCallV(Dest, 'ORWPCE LOADGAF', [GAFParam]);
  finally
    GAFParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function SaveGAFScore(const Score: integer; GAFDate: TFMDateTime; Staff: Int64): boolean;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original --> Result := FALSE;
//kt //codex original --> if(GAFOK) then
//kt //codex original --> begin
//kt //codex original --> with RPCBrokerV do
//kt //codex original --> begin
//kt //codex original --> ClearParameters := True;
//kt //codex original --> RemoteProcedure := 'ORWPCE SAVEGAF';
//kt //codex original --> Param[0].PType := list;
//kt //codex original --> with Param[0] do
//kt //codex original --> begin
//kt //codex original --> Mult['"DFN"'] := Patient.DFN;
//kt //codex original --> Mult['"GAF"'] := IntToStr(Score);
//kt //codex original --> Mult['"DATE"'] := FloatToStr(GAFDate);
//kt //codex original --> Mult['"STAFF"'] := IntToStr(Staff);
//kt //codex original --> end;
//kt //codex original --> CallBroker;
//kt //codex original --> end;
//kt //codex original --> if(RPCBrokerV.Results.Count > 0) and
//kt //codex original --> (RPCBrokerV.Results[0] = '1') then
//kt //codex original --> Result := TRUE;
//kt //codex original --> end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  GAFParam: TParamRecord;
  BrokerResults: TStringList;
begin
  Result := False;
  if GAFOK then begin
    GAFParam := TParamRecord.Create(nil);
    try
      GAFParam.PType := list;
      GAFParam.Mult['"DFN"'] := Patient.DFN;
      GAFParam.Mult['"GAF"'] := IntToStr(Score);
      GAFParam.Mult['"DATE"'] := FloatToStr(GAFDate);
      GAFParam.Mult['"STAFF"'] := IntToStr(Staff);
      BrokerResults := TStringList.Create;
      try
        tCallV(BrokerResults, 'ORWPCE SAVEGAF', [GAFParam]);
        if (BrokerResults.Count > 0) and (BrokerResults[0] = '1') then begin
          Result := True;
        end;
      finally
        BrokerResults.Free;
      end;
    finally
      GAFParam.Free;
    end;
  end;
end; //kt //codex 11/27/26 -- end mod --

function GAFURL: string;
begin
  if(not uGAFURLChecked) then
  begin
    uGAFURL := sCallV('ORWPCE GAFURL', []);
    uGAFURLChecked  := TRUE;
  end;
  Result := uGAFURL;
end;

function MHTestsOK: boolean;
begin
  if(not uMHOKChecked) then
  begin
    uMHOK := (sCallV('ORWPCE MHTESTOK', []) = '1');
    uMHOKChecked := TRUE;
  end;
  Result := uMHOK;
end;

function MHTestAuthorized(Test: string): boolean;
begin
  Result := (sCallV('ORWPCE MH TEST AUTHORIZED', [Test, User.DUZ]) = '1');
end;

function AnytimeEncounters: boolean;
begin
  if uAnytimeEnc < 0 then
    uAnytimeEnc := ord(sCallV('ORWPCE ANYTIME', []) = '1');
  Result := BOOLEAN(uAnytimeEnc);
end;

function AutoCheckout(Loc: integer): boolean;
begin
  if(uLastChkOutLoc <> Loc) then
  begin
    uLastChkOutLoc := Loc;
    uLastChkOut := (sCallV('ORWPCE ALWAYS CHECKOUT', [Loc]) = '1');
  end;
  Result := uLastChkOut;
end;

{ encounter capture functions ------------------------------------------------ }

function RequireExposures(ANote, ATitle: Integer): Boolean;   {*RAB 3/22/99*}
{ returns true if a progress note should require the expossure questions to be answered }
begin
  if ANote <= 0
    then Result := Piece(sCallV('TIU GET DOCUMENT PARAMETERS', ['0', ATitle]), U, 15) = '1'
    else Result := Piece(sCallV('TIU GET DOCUMENT PARAMETERS', [ANote]), U, 15) = '1';
end;

function PromptForWorkload(ANote, ATitle: Integer; VisitCat: Char; StandAlone: boolean): Boolean;
{ returns true if a progress note should prompt for capture of encounter }
var
  X: string;

begin
  Result := FALSE;
  if (VisitCat <> 'A') and (VisitCat <> 'I') and (VisitCat <> 'T') then exit;
  if ANote <= 0 then
    X := sCallV('TIU GET DOCUMENT PARAMETERS', ['0', ATitle])
  else
    X := sCallV('TIU GET DOCUMENT PARAMETERS', [ANote]);
  if(Piece(X, U, 14) = '1') then exit; // Suppress DX/CPT  param is TRUE - don't ask
  if StandAlone then
    Result := TRUE
  else
    Result := (Piece(X, U, 16) = '1'); // Check  Ask DX/CPT  param
end;

function IsCancelOrNoShow(ANote: integer): boolean;
begin
  Result := (sCallV('ORWPCE CXNOSHOW', [ANote]) = '0');
end;

function IsNonCountClinic(ALocation: integer): boolean;
begin
  Result := (sCallV('ORWPCE1 NONCOUNT', [ALocation]) = '1');
end;

function DefaultProvider(ALocation: integer; AUser: Int64; ADate: TFMDateTime;
                                             ANoteIEN: integer): string;
begin
  Result := sCallV('TIU GET DEFAULT PROVIDER', [ALocation, AUser, ADate, ANoteIEN]);
end;

function IsUserAProvider(AUser: Int64; ADate: TFMDateTime): boolean;
begin
  Result := (sCallV('TIU IS USER A PROVIDER?', [AUser, ADate]) = '1');
end;

function IsUserAUSRProvider(AUser: Int64; ADate: TFMDateTime): boolean;
begin
  Result := (sCallV('TIU IS USER A USR PROVIDER', [AUser, ADate]) = '1');
end;


procedure EditTMGCommon(Data, Result : TStringList); //kt added
//Data Format.
//        Data[#]=CMD^CATEGORY^IENINFO^DATA(FLD=VALUE)^DATA^DATA...
//             CMD: DEL, ADD, or EDIT
//            Category: ENTRY or SECTION
//             IEN: IEN22753 value, OR '.01=<value>'  <-- this is value to match when searching for record to edit
//             DATA: Will be FLD=VALUE  <-- this is data to be filed.
//                NOTE: If dealing with EDIT^ENTRY (subfile entry), then first FLD=VALUE must be .01=<value> to search for subrecord to edit.
//             Examples of expected input
//               Data[#]="ADD^SECTION^0^.01=Misc^.02=12"                        ; <-- ADD new section named Misc with sequence of 12.  NOTE: don't include any child entries here.
//               Data[#]="EDIT^SECTION^.01=Misc^.01=Misc-Stuff"                 ; <-- rename .01 field
//               Data[#]="ADD^ENTRY^.01=Misc-Stuff^.01=`572555^.03=Pes Planus"  ; <-- add 'Pes Planus', for ICD (IEN80) 667788, into section `4567
//               Data[#]="EDIT^ENTRY^.01=Misc-Stuff^.01=`572555^.03=Planus,Pes" ; <-- edit ICD (IEN80) 667788, in section `4567, to have new .03 value
//               Data[#]="DEL^ENTRY^.01=Misc-Stuff^.01=`572555"                 ; <-- delete entry for ICD (IEN80) 667788, in section `4567
//               Data[#]="DEL^SECTION^.01=Misc-Stuff"                           ; <-- DELETE entry NOTE: this will kill all contained child entries!

(* i : integer; *)
begin
  {
  RPCBrokerV.ClearParameters := True;
  RPCBrokerV.RemoteProcedure := 'TMG CPRS ENCOUNTER EDIT';
  RPCBrokerV.Param[1].PType := list;
  for i := 0 to Data.Count-1 do begin
    RPCBrokerV.Param[1].Mult[IntToStr(i+1)] := Data[i];
  end;
  CallBroker;
  FastAssign(RPCBrokerV.Results, Result);
  }
  //kt //codex original --> CallV('TMG CPRS ENCOUNTER EDIT',[Data]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Result);
  tCallV(Result, 'TMG CPRS ENCOUNTER EDIT',[Data]); //kt //codex 11/27/26
end;

function Edit1TMGCommon(Str : string) : string;
//kt added
var DataSL, ResultSL : TStringList;
begin
  Result := '';
  DataSL := TStringList.Create;
  ResultSL := TStringList.Create;
  try
    DataSL.Add(Str);
    EditTMGCommon(DataSL, ResultSL);
    if ResultSL.Count>0 then begin
      Result := ResultSL.Strings[0];
    end;
  finally
    DataSL.Free;
    ResultSL.Free;
  end;
end;

function AddTMGSection(SectionName: string; Sequence: string='') : string;
//kt added
var Str : string;
begin
  Str := 'ADD^SECTION^0^.01=' + SectionName + IfThen(Sequence<>'', '^.02='+Sequence, '');
  Result := Edit1TMGCommon(Str);
end;

function EditTMGSection(OldSectName, NewSectName : string; Sequence: string='') : string;
//kt added
var Str : string;
begin
  Str := 'EDIT^SECTION^.01='+OldSectName+'^.01='+NewSectName + IfThen(Sequence<>'', '^.02='+Sequence, '');
  Result := Edit1TMGCommon(Str);
end;

function DelTMGSection(SectionName : string) : string;
//kt added
begin
  Result := Edit1TMGCommon('DEL^SECTION^0^.01=' + SectionName);
end;

function AddTMGEntry(SectionName, ICDName : string; DisplayName : string = ''; Sequence : string = ''; DisplayMode : string = '') : string;
//kt added
var Str : string;
begin
  Str := 'ADD^ENTRY^.01='+SectionName+'^.01='+ICDName
    + IfThen(Sequence<>'',    '^.02='+Sequence, '')
    + IfThen(DisplayName<>'', '^.03='+DisplayName, '')
    + IfThen(DisplayMode<>'', '^.04='+DisplayMode, '');
  Result := Edit1TMGCommon(Str);
end;

function EditTMGEntry(SectionName, OldICDName : string; ICDName: string = ''; DisplayName : string = ''; Sequence : string = ''; DisplayMode : string = '') : string;
//kt added
var Str : string;
begin
  Str := 'EDIT^ENTRY^.01='+SectionName+'^.01='+OldICDName
    + IfThen(ICDName<>'',     '^.01='+ICDName, '')
    + IfThen(Sequence<>'',    '^.02='+Sequence, '')
    + IfThen(DisplayName<>'', '^.03='+DisplayName, '')
    + IfThen(DisplayMode<>'', '^.04='+DisplayMode, '');
  Result := Edit1TMGCommon(Str);
end;

function DelTMGEntry(SectionName, OldICDName : string) : string;
//kt added
var Str : string;
begin
  Str := 'DEL^ENTRY^.01='+SectionName+'^.01='+OldICDName;
  Result := Edit1TMGCommon(Str);
end;


//function HNCOK: boolean;
//begin
//  if uHNCOK < 0 then
//    uHNCOK := ord(sCallV('ORWPCE HNCOK', []) = '1');
//  Result := boolean(uHNCOK);
//end;

initialization
  uLastLocation := 0;
  uLastEncDt  := 0;  //agp //kt
  uVTypeLastLoc := 0;
  uVTypeLastDate := 0;
  uDiagnoses     := TStringList.Create;
  uExams         := TStringList.Create;
  uHealthFactors := TStringList.Create;
  uImmunizations := TStringList.Create;
  uPatientEds    := TStringList.Create;
  uProcedures    := TStringList.Create;
  uSkinTests     := TStringList.Create;
  uVisitTypes    := TStringList.Create;
  uVTypeForLoc   := TPieceStringList.Create;   //kt was TStringList.Create;
  uProblems      := TStringList.Create;

finalization
  uDiagnoses.Free;
  uExams.Free;
  uHealthFactors.Free;
  uImmunizations.Free;
  uPatientEds.Free;
  uProcedures.Free;
  uSkinTests.free;
  uVisitTypes.Free;
  uVTypeForLoc.Free;
  uProblems.Free;
  KillObj(@uModifiers);
  KillObj(@uHasCPT);

end.

