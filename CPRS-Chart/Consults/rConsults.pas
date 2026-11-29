unit rConsults;

interface

uses SysUtils, Classes, ORNet, ORFn, rCore, uCore, TRPCB, dialogs, uConsults, rTIU, uTIU;

type

  TUnresolvedConsults = record
    UnresolvedConsultsExist: boolean;
    ShowNagScreen: boolean;
  end;

{Consult Titles }
function  DfltConsultTitle: integer;
function  DfltConsultTitleName: string;
function  DfltClinProcTitle: integer;
function  DfltClinProcTitleName: string;
function  IdentifyConsultsClass: integer;
function  IdentifyClinProcClass: integer;
procedure ListConsultTitlesShort(Dest: TStrings);
procedure ListClinProcTitlesShort(Dest: TStrings);
//kt //codex original --> function SubSetOfConsultTitles(const StartFrom: string; Direction: Integer; IDNoteTitlesOnly: boolean): TStrings;
procedure SubSetOfConsultTitles(const StartFrom: string; Direction: Integer; IDNoteTitlesOnly: boolean; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function SubSetOfClinProcTitles(const StartFrom: string; Direction: Integer; IDNoteTitlesOnly: boolean): TStrings;
procedure SubSetOfClinProcTitles(const StartFrom: string; Direction: Integer; IDNoteTitlesOnly: boolean; Dest: TStrings); //kt //codex 11/27/26
procedure ResetConsultTitles;
procedure ResetClinProcTitles;

{ Data Retrieval }
procedure GetConsultsList(Dest: TStrings; Early, Late: double;
  Service, Status: string; SortAscending: Boolean);
procedure LoadConsultDetail(Dest: TStrings; IEN: integer) ;
function  GetCurrentContext: TSelectContext;
procedure SaveCurrentContext(AContext: TSelectContext) ;
procedure DisplayResults(Dest: TStrings; IEN: integer) ;
procedure GetConsultRec(IEN: integer) ;
//kt //codex original --> function  ShowSF513(ConsultIEN: integer): TStrings ;
procedure ShowSF513(ConsultIEN: integer; Dest: TStrings); //kt //codex 11/27/26
procedure PrintSF513ToDevice(AConsult: Integer; const ADevice: string; ChartCopy: string;
  var ErrMsg: string);
//kt //codex original --> function GetFormattedSF513(AConsult: Integer; ChartCopy: string): TStrings;
procedure GetFormattedSF513(AConsult: Integer; ChartCopy: string; Dest: TStrings); //kt //codex 11/27/26
function UnresolvedConsultsExist: boolean;
procedure GetUnresolvedConsultsInfo;

{list box fillers}
//kt //codex original --> function  SubSetOfStatus: TStrings;
procedure SubSetOfStatus(Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function  SubSetOfUrgencies(ConsultIEN: integer): TStrings;
procedure SubSetOfUrgencies(ConsultIEN: integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function  LoadServiceList(Purpose: integer): TStrings ;
procedure LoadServiceList(Purpose: integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function  LoadServiceListWithSynonyms(Purpose: integer): TStrings ; overload;
procedure LoadServiceListWithSynonyms(Purpose: integer; Dest: TStrings); overload; //kt //codex 11/27/26
//kt //codex original --> function  LoadServiceListWithSynonyms(Purpose, ConsultIEN: integer): TStrings ; overload;
procedure LoadServiceListWithSynonyms(Purpose, ConsultIEN: integer; Dest: TStrings); overload; //kt //codex 11/27/26
//kt //codex original --> function  SubSetOfServices(const StartFrom: string; Direction: Integer): TStrings;
procedure SubSetOfServices(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26
function  FindConsult(ConsultIEN: integer): string ;

{user access level functions}
function  ConsultServiceUser(ServiceIEN: integer; DUZ: int64): boolean ;
function GetActionMenuLevel(ConsultIEN: integer): TMenuAccessRec ;

{consult result functions}
//kt //codex original --> function  GetAssignableMedResults(ConsultIEN: integer): TStrings;
procedure GetAssignableMedResults(ConsultIEN: integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function  GetRemovableMedResults(ConsultIEN: integer): TStrings;
procedure GetRemovableMedResults(ConsultIEN: integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function  GetDetailedMedicineResults(ResultID: string): TStrings;
procedure GetDetailedMedicineResults(ResultID: string; Dest: TStrings); //kt //codex 11/27/26
procedure AttachMedicineResult(ConsultIEN: integer; ResultID: string; DateTime: TFMDateTime; ResponsiblePerson: int64; AlertTo: string);
procedure RemoveMedicineResult(ConsultIEN: integer; ResultID: string; DateTime: TFMDateTime; ResponsiblePerson: int64);

{Consult Request Actions}
procedure ReceiveConsult(Dest: TStrings; IEN: integer; ReceivedBy: int64; RcptDate: TFMDateTime; Comments: TStrings);
procedure ScheduleConsult(Dest: TStrings; IEN: integer; ScheduledBy: Int64; SchdDate: TFMDateTime; Alert: integer;
     AlertTo: string; Comments: TStrings);
procedure DiscontinueConsult(Dest: TStrings; IEN: integer; DiscontinuedBy: int64;
     DiscontinueDate: TFMDateTime; Comments: TStrings);
procedure DenyConsult(Dest: TStrings; IEN: integer; DeniedBy: int64;
     DenialDate: TFMDateTime; Comments: TStrings);
procedure ForwardConsult(Dest: TStrings; IEN, ToService: integer; Forwarder, AttentionOf: int64;
     Urgency: integer; ActionDate: TFMDateTime; Comments: TStrings);
procedure AddComment(Dest: TStrings; IEN: integer; Comments: TStrings; ActionDate: TFMDateTime; Alert: integer;
     AlertTo: string) ;
procedure SigFindings(Dest: TStrings; IEN: integer; SigFindingsFlag: string; Comments: TStrings;  ActionDate: TFMDateTime;Alert: integer;
     AlertTo: string) ;
procedure AdminComplete(Dest: TStrings; IEN: integer; SigFindingsFlag: string; Comments: TStrings;
          RespProv: Int64; ActionDate: TFMDateTime; Alert: integer; AlertTo: string) ;

     { Consults Ordering Calls }
//kt //codex original --> function ODForConsults: TStrings;
procedure ODForConsults(Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function ODForProcedures: TStrings;
procedure ODForProcedures(Dest: TStrings); //kt //codex 11/27/26
function ConsultMessage(AnIEN: Integer): string;
//kt //codex original --> function LoadConsultsQuickList: TStrings ;
procedure LoadConsultsQuickList(Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function GetProcedureServices(ProcIEN: integer): TStrings;
procedure GetProcedureServices(ProcIEN: integer; Dest: TStrings); //kt //codex 11/27/26
function ConsultCanBeResubmitted(ConsultIEN: integer): string;
function LoadConsultForEdit(ConsultIEN: integer): TEditResubmitRec;
function ResubmitConsult(EditResubmitRec: TEditResubmitRec): string;
//kt //codex original --> function SubSetOfProcedures(const StartFrom: string; Direction: Integer): TStrings;
procedure SubSetOfProcedures(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function GetDefaultReasonForRequest(Service: string; Resolve: Boolean): TStrings;
procedure GetDefaultReasonForRequest(Service: string; Resolve: Boolean; Dest: TStrings); //kt //codex 11/27/26
function ReasonForRequestEditable(Service: string): string;
function GetNewDialog(OrderType: string): string;
function GetServiceIEN(ORIEN: string): string;
function GetProcedureIEN(ORIEN: string): string;
function GetConsultOrderIEN(ConsultIEN: integer): string;
//kt //codex original --> function GetServicePrerequisites(Service: string): TStrings;
procedure GetServicePrerequisites(Service: string; Dest: TStrings); //kt //codex 11/27/26
procedure GetProvDxMode(var ProvDx: TProvisionalDiagnosis; SvcIEN: string);
function IsProstheticsService(SvcIen: int64) : string;

{ Clinical Procedures Specific}
function GetSavedCPFields(NoteIEN: integer): TEditNoteRec;

var
  uConsultsClass: integer;
  uConsultTitles: TConsultTitles;
  uClinProcClass: integer;
  uClinProcTitles: TClinProcTitles;
  uUnresolvedConsults: TUnresolvedConsults;

implementation

uses  rODBase;

var
  uLastOrderedIEN: Integer;
  uLastOrderMsg: string;

{ -------------------------- Consult Titles --------------------------------- }

function IdentifyConsultsClass: integer;
begin
  if uConsultsClass = 0 then
    uConsultsClass := StrToIntDef(sCallV('TIU IDENTIFY CONSULTS CLASS',[nil]), 0)  ;
  Result := uConsultsClass;
end;

procedure LoadConsultTitles;
{ private - called one time to set up the uConsultTitles object }
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original --> x: string;
//kt //codex original --> begin
//kt //codex original --> if uConsultTitles <> nil then Exit;
//kt //codex original --> CallV('TIU PERSONAL TITLE LIST', [User.DUZ, IdentifyConsultsClass]);
//kt //codex original --> RPCBrokerV.Results.Insert(0, '~SHORT LIST');  // insert so can call ExtractItems
//kt //codex original --> uConsultTitles := TConsultTitles.Create;
//kt //codex original --> ExtractItems(uConsultTitles.ShortList, RPCBrokerV.Results, 'SHORT LIST');
//kt //codex original --> x := ExtractDefault(RPCBrokerV.Results, 'SHORT LIST');
//kt //codex original --> uConsultTitles.DfltTitle := StrToIntDef(Piece(x, U, 1), 0);
//kt //codex original --> uConsultTitles.DfltTitleName := Piece(x, U, 2);
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  x: string;
  BrokerResults: TStringList;
begin
  if uConsultTitles <> nil then begin
    Exit;
  end;
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'TIU PERSONAL TITLE LIST', [User.DUZ, IdentifyConsultsClass]);
    BrokerResults.Insert(0, '~SHORT LIST');
    uConsultTitles := TConsultTitles.Create;
    ExtractItems(uConsultTitles.ShortList, BrokerResults, 'SHORT LIST');
    x := ExtractDefault(BrokerResults, 'SHORT LIST');
    uConsultTitles.DfltTitle := StrToIntDef(Piece(x, U, 1), 0);
    uConsultTitles.DfltTitleName := Piece(x, U, 2);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure ResetConsultTitles;
begin
  if uConsultTitles <> nil then
    begin
      uConsultTitles.Free;
      uConsultTitles := nil;
      LoadConsultTitles;
    end;
end;

function DfltConsultTitle: integer;
{ returns the user defined default Consult title (if any) }
begin
  if uConsultTitles = nil then LoadConsultTitles;
  Result := uConsultTitles.DfltTitle;
end;

function DfltConsultTitleName: string;
{ returns the name of the user defined default progress note title (if any) }
begin
  if uConsultTitles = nil then LoadConsultTitles;
  Result := uConsultTitles.DfltTitleName;
end;

procedure ListConsultTitlesShort(Dest: TStrings);
{ returns the user defined list (short list) of Consult titles }
begin
  if uConsultTitles = nil then LoadConsultTitles;
  Dest.AddStrings(uConsultTitles.ShortList);
  if uConsultTitles.ShortList.Count > 0 then
  begin
    Dest.Add('0^________________________________________________________________________');
    Dest.Add('0^ ');
  end;
end;

//kt //codex original --> function SubSetOfConsultTitles(const StartFrom: string; Direction: Integer; IDNoteTitlesOnly: boolean): TStrings;
procedure SubSetOfConsultTitles(const StartFrom: string; Direction: Integer; IDNoteTitlesOnly: boolean; Dest: TStrings); //kt //codex 11/27/26
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> { returns a pointer to a list of consults progress note titles (for use in a long list box) -
//kt //codex original -->   The return value is a pointer to RPCBrokerV.Results, so the data must be used BEFORE
//kt //codex original -->   the next broker call! }
// Fills Dest with consults progress note titles for a long list box. //kt //codex 11/27/26
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original --> (*  if IDNoteTitlesOnly then        //  This RPC not changed for initial ID Notes release
//kt //codex original --> CallV('TIU LONG LIST CONSULT TITLES', [StartFrom, Direction, IDNoteTitlesOnly])
//kt //codex original --> else*)
//kt //codex original --> CallV('TIU LONG LIST CONSULT TITLES', [StartFrom, Direction]);
//kt //codex original --> //MixedCaseList(RPCBrokerV.Results);
//kt //codex original --> Result := RPCBrokerV.Results;
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  tCallV(Dest, 'TIU LONG LIST CONSULT TITLES', [StartFrom, Direction]);
end; //kt //codex 11/27/26 -- end mod --


{ -------------------------- Clinical Procedures Titles --------------------------------- }
function IdentifyClinProcClass: integer;
begin
  if uClinProcClass = 0 then
    uClinProcClass := StrToIntDef(sCallV('TIU IDENTIFY CLINPROC CLASS',[nil]), 0)  ;
  Result := uClinProcClass;
end;

procedure LoadClinProcTitles;
{ private - called one time to set up the uConsultTitles object }
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original --> x: string;
//kt //codex original --> begin
//kt //codex original --> if uClinProcTitles <> nil then Exit;
//kt //codex original --> CallV('TIU PERSONAL TITLE LIST', [User.DUZ, IdentifyClinProcClass]);
//kt //codex original --> RPCBrokerV.Results.Insert(0, '~SHORT LIST');  // insert so can call ExtractItems
//kt //codex original --> uClinProcTitles := TClinProcTitles.Create;
//kt //codex original --> ExtractItems(uClinProcTitles.ShortList, RPCBrokerV.Results, 'SHORT LIST');
//kt //codex original --> x := ExtractDefault(RPCBrokerV.Results, 'SHORT LIST');
//kt //codex original --> uClinProcTitles.DfltTitle := StrToIntDef(Piece(x, U, 1), 0);
//kt //codex original --> uClinProcTitles.DfltTitleName := Piece(x, U, 2);
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  x: string;
  BrokerResults: TStringList;
begin
  if uClinProcTitles <> nil then begin
    Exit;
  end;
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'TIU PERSONAL TITLE LIST', [User.DUZ, IdentifyClinProcClass]);
    BrokerResults.Insert(0, '~SHORT LIST');
    uClinProcTitles := TClinProcTitles.Create;
    ExtractItems(uClinProcTitles.ShortList, BrokerResults, 'SHORT LIST');
    x := ExtractDefault(BrokerResults, 'SHORT LIST');
    uClinProcTitles.DfltTitle := StrToIntDef(Piece(x, U, 1), 0);
    uClinProcTitles.DfltTitleName := Piece(x, U, 2);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure ResetClinProcTitles;
begin
  if uClinProcTitles <> nil then
    begin
      uClinProcTitles.Free;
      uClinProcTitles := nil;
      LoadClinProcTitles;
    end;
end;

function DfltClinProcTitle: integer;
{ returns the user defined default ClinProc title (if any) }
begin
  if uClinProcTitles = nil then LoadClinProcTitles;
  Result := uClinProcTitles.DfltTitle;
end;

function DfltClinProcTitleName: string;
{ returns the name of the user defined default progress note title (if any) }
begin
  if uClinProcTitles = nil then LoadClinProcTitles;
  Result := uClinProcTitles.DfltTitleName;
end;

procedure ListClinProcTitlesShort(Dest: TStrings);
{ returns the user defined list (short list) of ClinProc titles }
begin
  if uClinProcTitles = nil then LoadClinProcTitles;
  Dest.AddStrings(uClinProcTitles.ShortList);
  if uClinProcTitles.ShortList.Count > 0 then
  begin
    Dest.Add('0^________________________________________________________________________');
    Dest.Add('0^ ');
  end;
end;

//kt //codex original --> function SubSetOfClinProcTitles(const StartFrom: string; Direction: Integer; IDNoteTitlesOnly: boolean): TStrings;
procedure SubSetOfClinProcTitles(const StartFrom: string; Direction: Integer; IDNoteTitlesOnly: boolean; Dest: TStrings); //kt //codex 11/27/26
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> { returns a pointer to a list of clinical procedures titles (for use in a long list box) -
//kt //codex original -->   The return value is a pointer to RPCBrokerV.Results, so the data must be used BEFORE
//kt //codex original -->   the next broker call! }
// Fills Dest with clinical procedures titles for a long list box. //kt //codex 11/27/26
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original --> (*  if IDNoteTitlesOnly then        //  This RPC not changed for initial ID Notes release
//kt //codex original --> CallV('TIU LONG LIST CLINPROC TITLES', [StartFrom, Direction, IDNoteTitlesOnly])
//kt //codex original --> else*)
//kt //codex original --> CallV('TIU LONG LIST CLINPROC TITLES', [StartFrom, Direction]);
//kt //codex original --> //MixedCaseList(RPCBrokerV.Results);
//kt //codex original --> Result := RPCBrokerV.Results;
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  tCallV(Dest, 'TIU LONG LIST CLINPROC TITLES', [StartFrom, Direction]);
end; //kt //codex 11/27/26 -- end mod --

{--------------- data retrieval ------------------------------------------}

procedure GetConsultsList(Dest: TStrings; Early, Late: double;
  Service, Status: string; SortAscending: Boolean);
{ returns a list of consults for a patient, based on selected dates, service, status, or ALL}
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original --> i: Integer;
//kt //codex original --> x, date1, date2: string;
//kt //codex original --> begin
//kt //codex original --> if Early <= 0 then date1 := '' else date1 := FloatToStr(Early) ;
//kt //codex original --> if Late  <= 0 then date2 := '' else date2 := FloatToStr(Late)  ;
//kt //codex original --> CallV('ORQQCN LIST', [Patient.DFN, date1, date2, Service, Status]);
//kt //codex original --> with RPCBrokerV do
//kt //codex original --> begin
//kt //codex original --> if Copy(Results[0],1,1) <> '<' then
//kt //codex original --> begin
//kt //codex original --> SortByPiece(TStringList(Results), U, 2);
//kt //codex original --> if not SortAscending then InvertStringList(TStringList(Results));
//kt //codex original --> //SetListFMDateTime('mmm dd,yy', TStringList(Results), U, 2);
//kt //codex original --> for i := 0 to Results.Count - 1 do
//kt //codex original --> begin
//kt //codex original --> x := MakeConsultListItem(Results[i]);
//kt //codex original --> Results[i] := x;
//kt //codex original --> end;
//kt //codex original --> FastAssign(Results, Dest);
//kt //codex original --> end
//kt //codex original --> else
//kt //codex original --> begin
//kt //codex original --> Dest.Clear ;
//kt //codex original --> Dest.Add('-1^No Matches') ;
//kt //codex original --> end ;
//kt //codex original --> end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  i: Integer;
  x, date1, date2: string;
  BrokerResults: TStringList;
begin
  if Early <= 0 then begin
    date1 := '';
  end else begin
    date1 := FloatToStr(Early);
  end;
  if Late <= 0 then begin
    date2 := '';
  end else begin
    date2 := FloatToStr(Late);
  end;
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORQQCN LIST', [Patient.DFN, date1, date2, Service, Status]);
    if Copy(BrokerResults[0], 1, 1) <> '<' then begin
      SortByPiece(BrokerResults, U, 2);
      if not SortAscending then begin
        InvertStringList(BrokerResults);
      end;
      for i := 0 to BrokerResults.Count - 1 do begin
        x := MakeConsultListItem(BrokerResults[i]);
        BrokerResults[i] := x;
      end;
      FastAssign(BrokerResults, Dest);
    end else begin
      Dest.Clear;
      Dest.Add('-1^No Matches');
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure LoadConsultDetail(Dest: TStrings; IEN: integer) ;
{ returns the detail of a consult }
begin
  //kt //codex original --> CallV('ORQQCN DETAIL', [IEN]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORQQCN DETAIL', [IEN]); //kt //codex 11/27/26
end;

procedure DisplayResults(Dest: TStrings; IEN: integer) ;
{ returns the results for a consult }
begin
  //kt //codex original --> CallV('ORQQCN MED RESULTS', [IEN]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORQQCN MED RESULTS', [IEN]); //kt //codex 11/27/26
end;

procedure GetConsultRec(IEN: integer);
{returns zero node from file 123, plus a list of all related TIU documents, if any}
const
  SHOW_ADDENDA = True;
var
   alist: TStrings;
   x: string ;
   i: integer;
{           1    2    3     4     5     6    7    8   9    10   11  12   13     14    15
{ Pieces: EntDt^Pat^OrIFN^PtLoc^ToSvc^From^ReqDt^Typ^Urg^Place^Attn^Sts^LstAct^SndPrv^Rslt^
    16      17     18    19     20     21      22
 ^EntMode^ReqTyp^InOut^SigFnd^TIUPtr^OrdFac^FrgnCslt}
begin
  FillChar(ConsultRec, SizeOf(ConsultRec), 0);
  //kt //codex original --> CallV('ORQQCN GET CONSULT', [IEN, SHOW_ADDENDA]);
  //kt //codex original --> ConsultRec.IEN := IEN ;
  alist := TStringList.Create ;
 try
  //kt //codex original --> FastAssign(RPCBrokerV.Results, aList);
  tCallV(aList, 'ORQQCN GET CONSULT', [IEN, SHOW_ADDENDA]); //kt //codex 11/27/26
  ConsultRec.IEN := IEN; //kt //codex 11/27/26
  x := alist[0] ;
  if Piece(x,u,1) <> '-1' then
    with ConsultRec do
     begin
      EntryDate             := MakeFMDateTime(Piece(x, U, 1));
      ORFileNumber          := StrToIntDef(Piece(x, U, 3),0);
      PatientLocation       := StrToIntDef(Piece(x, U, 4),0);
      OrderingFacility      := StrToIntDef(Piece(x, U, 21),0);
      ForeignConsultFileNum := StrToIntDef(Piece(x, U, 22),0);
      ToService             := StrToIntDef(Piece(x, U, 5),0);
      From                  := StrToIntDef(Piece(x, U, 6),0);
      RequestDate           := MakeFMDateTime(Piece(x, U, 7));
      ConsultProcedure      := Piece(x, U, 8)  ;
      Urgency               := StrToIntDef(Piece(x, U, 9),0);
      PlaceOfConsult        := StrToIntDef(Piece(x, U, 10),0);
      Attention             := StrToInt64Def(Piece(x, U, 11),0);
      ORStatus              := StrToIntDef(Piece(x, U, 12),0);
      LastAction            := StrToIntDef(Piece(x, U, 13),0);
      SendingProvider       := StrToInt64Def(Piece(Piece(x, U, 14),';',1),0);
      SendingProviderName   := Piece(Piece(x, U, 14),';',2)   ;
      Result                := Piece(x, U, 15)  ;
      ModeOfEntry           := Piece(x, U, 16)  ;
      RequestType           := StrToIntDef(Piece(x, U, 17),0);
      InOut                 := Piece(x, U, 18)  ;
      Findings              := Piece(x, U, 19)  ;
      TIUResultNarrative    := StrToIntDef(Piece(x, U, 20),0);
      EarliestDate          := StrToFloatDef(Piece(x, U, 98), 0);
      //LatestDate            := StrToFloatDef(Piece(x, U, 99), 0); //dropped requirement WAT
      //ProvDiagnosis         := Piece(x, U, 23);  NO!!!!! Up to 180 Characters!!!!
      alist.delete(0) ;
      TIUDocuments := TStringList.Create ;
      MedResults := TStringList.Create;
      if alist.count > 0 then
        begin
          SortByPiece(TStringList(alist), U, 3);
          for i := 0 to alist.Count - 1 do
            if Copy(Piece(Piece(alist[i], U, 1), ';', 2), 1, 4) = 'MCAR' then
              MedResults.Add(alist[i])
            else
              TIUDocuments.Add(alist[i]);
        end;
     end  {ConsultRec}
  else
   ConsultRec.EntryDate := -1 ;
 finally
   alist.free ;
 end ;
end ;

{---------------- list box fillers -----------------------------------}

//kt //codex original --> function SubSetOfStatus: TStrings;
procedure SubSetOfStatus(Dest: TStrings); //kt //codex 11/27/26
{ returns a pointer to a list of stati (for use in a list box) }
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original --> CallV('ORQQCN STATUS', [nil]);
//kt //codex original --> MixedCaseList(RPCBrokerV.Results);
//kt //codex original --> Result := RPCBrokerV.Results;
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  tCallV(Dest, 'ORQQCN STATUS', [nil]);
  MixedCaseList(Dest);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex original --> function SubSetOfUrgencies(ConsultIEN: integer): TStrings;
procedure SubSetOfUrgencies(ConsultIEN: integer; Dest: TStrings); //kt //codex 11/27/26
{ returns a pointer to a list of urgencies  }
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original --> CallV('ORQQCN URGENCIES',[ConsultIEN]) ;
//kt //codex original --> MixedCaseList(RPCBrokerV.Results);
//kt //codex original --> Result := RPCBrokerV.Results;
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  tCallV(Dest, 'ORQQCN URGENCIES',[ConsultIEN]);
  MixedCaseList(Dest);
end; //kt //codex 11/27/26 -- end mod --

function FindConsult(ConsultIEN: integer): string ;
var
  x: string;
begin
  x := sCallV('ORQQCN FIND CONSULT',[ConsultIEN]);
  Result := MakeConsultListItem(x);
end;

{-----------------consult result functions-----------------------------------}
//kt //codex original --> function GetAssignableMedResults(ConsultIEN: integer): TStrings;
procedure GetAssignableMedResults(ConsultIEN: integer; Dest: TStrings); //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('ORQQCN ASSIGNABLE MED RESULTS', [ConsultIEN]);
  //kt //codex original --> Result := RPCBrokerV.Results;
  tCallV(Dest, 'ORQQCN ASSIGNABLE MED RESULTS', [ConsultIEN]); //kt //codex 11/27/26
end;

//kt //codex original --> function GetRemovableMedResults(ConsultIEN: integer): TStrings;
procedure GetRemovableMedResults(ConsultIEN: integer; Dest: TStrings); //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('ORQQCN REMOVABLE MED RESULTS', [ConsultIEN]);
  //kt //codex original --> Result := RPCBrokerV.Results;
  tCallV(Dest, 'ORQQCN REMOVABLE MED RESULTS', [ConsultIEN]); //kt //codex 11/27/26
end;

//kt //codex original --> function GetDetailedMedicineResults(ResultID: string): TStrings;
procedure GetDetailedMedicineResults(ResultID: string; Dest: TStrings); //kt //codex 11/27/26
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original --> CallV('ORQQCN GET MED RESULT DETAILS', [ResultID]);
//kt //codex original --> Result := RPCBrokerV.Results;
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  tCallV(Dest, 'ORQQCN GET MED RESULT DETAILS', [ResultID]);
end; //kt //codex 11/27/26 -- end mod --

procedure AttachMedicineResult(ConsultIEN: integer; ResultID: string; DateTime: TFMDateTime; ResponsiblePerson: int64; AlertTo: string);
begin
  CallV('ORQQCN ATTACH MED RESULTS', [ConsultIEN, ResultID, DateTime, ResponsiblePerson, AlertTo]);
end;

procedure RemoveMedicineResult(ConsultIEN: integer; ResultID: string; DateTime: TFMDateTime; ResponsiblePerson: int64);
begin
  CallV('ORQQCN REMOVE MED RESULTS', [ConsultIEN, ResultID, DateTime, ResponsiblePerson]);
end;
{-------------- user access level functions ---------------------------------}

function ConsultServiceUser(ServiceIEN: integer; DUZ: int64): boolean ;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original --> i: integer ;
//kt //codex original --> begin
//kt //codex original --> Result := False ;
//kt //codex original --> CallV('ORWU GENERIC', ['',1,'^GMR(123.5,'+IntToStr(ServiceIEN)+',123.3,"B")']) ;
//kt //codex original --> for i:=0 to RPCBrokerV.Results.Count-1 do
//kt //codex original --> if StrToInt64(Piece(RPCBrokerV.Results[i],u,2))=DUZ then result := True  ;
//kt //codex original --> end ;
var //kt //codex 11/27/26 -- begin mod --
  i: Integer;
  BrokerResults: TStringList;
begin
  Result := False;
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWU GENERIC', ['', 1, '^GMR(123.5,' + IntToStr(ServiceIEN) + ',123.3,"B")']);
    for i := 0 to BrokerResults.Count - 1 do begin
      if StrToInt64(Piece(BrokerResults[i], U, 2)) = DUZ then begin
        Result := True;
      end;
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function GetActionMenuLevel(ConsultIEN: integer): TMenuAccessRec ;
var
  x: string;
begin
  x := sCallV('ORQQCN SET ACT MENUS', [ConsultIEN]) ;
  Result.UserLevel := StrToIntDef(Piece(x, U, 1), 1);
  Result.AllowMedResulting := (Piece(x, U, 4) = '1');
  Result.AllowMedDissociate := (Piece(x, U, 5) = '1');
  Result.AllowResubmit := (Piece(x, U, 6) = '1') and (Piece(ConsultCanBeResubmitted(ConsultIEN), U, 1) <> '0');
  Result.ClinProcFlag := StrToIntDef(Piece(x, U, 7), CP_NOT_CLINPROC);
  Result.IsClinicalProcedure := (Result.ClinProcFlag > CP_NOT_CLINPROC);
end ;

{------------------- Consult request actions -------------------------------}

procedure ReceiveConsult(Dest: TStrings; IEN: integer; ReceivedBy: int64; RcptDate: TFMDateTime; Comments: TStrings);
begin
  //kt //codex original --> CallV('ORQQCN RECEIVE', [IEN, ReceivedBy, RcptDate, Comments]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest); {1^Error message' or '0'}
  tCallV(Dest, 'ORQQCN RECEIVE', [IEN, ReceivedBy, RcptDate, Comments]); {1^Error message' or '0'} //kt //codex 11/27/26
end;

procedure ScheduleConsult(Dest: TStrings; IEN: integer; ScheduledBy: Int64; SchdDate: TFMDateTime; Alert: integer;
     AlertTo: string; Comments: TStrings);
begin
  //kt //codex original --> CallV('ORQQCN2 SCHEDULE CONSULT', [IEN, ScheduledBy, SchdDate, Alert, AlertTo, Comments]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest); {1^Error message' or '0'}
  tCallV(Dest, 'ORQQCN2 SCHEDULE CONSULT', [IEN, ScheduledBy, SchdDate, Alert, AlertTo, Comments]); {1^Error message' or '0'} //kt //codex 11/27/26
end;

procedure DenyConsult(Dest: TStrings; IEN: integer; DeniedBy: int64;
            DenialDate: TFMDateTime; Comments: TStrings);
begin
  //kt //codex original --> CallV('ORQQCN DISCONTINUE', [IEN, DeniedBy, DenialDate,'DY',Comments]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest); {1^Error message' or '0'}
  tCallV(Dest, 'ORQQCN DISCONTINUE', [IEN, DeniedBy, DenialDate,'DY',Comments]); {1^Error message' or '0'} //kt //codex 11/27/26
end;

procedure DiscontinueConsult(Dest: TStrings; IEN: integer; DiscontinuedBy: int64;
            DiscontinueDate: TFMDateTime; Comments: TStrings);
begin
  //kt //codex original --> CallV('ORQQCN DISCONTINUE', [IEN, DiscontinuedBy, DiscontinueDate,'DC',Comments]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest); {1^Error message' or '0'}
  tCallV(Dest, 'ORQQCN DISCONTINUE', [IEN, DiscontinuedBy, DiscontinueDate,'DC',Comments]); {1^Error message' or '0'} //kt //codex 11/27/26
end;

procedure ForwardConsult(Dest: TStrings; IEN, ToService: integer; Forwarder, AttentionOf: int64; Urgency: integer;
     ActionDate: TFMDateTime; Comments: TStrings);
begin
  //kt //codex original --> CallV('ORQQCN FORWARD', [IEN, ToService, Forwarder, AttentionOf, Urgency, ActionDate, Comments]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest); {1^Error message' or '0'}
  tCallV(Dest, 'ORQQCN FORWARD', [IEN, ToService, Forwarder, AttentionOf, Urgency, ActionDate, Comments]); {1^Error message' or '0'} //kt //codex 11/27/26
end ;

procedure AddComment(Dest: TStrings; IEN: integer; Comments: TStrings; ActionDate: TFMDateTime; Alert: integer;
AlertTo: string) ;
begin
  //kt //codex original --> CallV('ORQQCN ADDCMT', [IEN, Comments, Alert, AlertTo, ActionDate]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest); {1^Error message' or '0'}
  tCallV(Dest, 'ORQQCN ADDCMT', [IEN, Comments, Alert, AlertTo, ActionDate]); {1^Error message' or '0'} //kt //codex 11/27/26
end ;

procedure AdminComplete(Dest: TStrings; IEN: integer; SigFindingsFlag: string; Comments: TStrings;
          RespProv: Int64; ActionDate: TFMDateTime; Alert: integer; AlertTo: string) ;
begin
  //kt //codex original --> CallV('ORQQCN ADMIN COMPLETE', [IEN, SigFindingsFlag, Comments, RespProv, Alert, AlertTo, ActionDate]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest); {1^Error message' or '0'}
  tCallV(Dest, 'ORQQCN ADMIN COMPLETE', [IEN, SigFindingsFlag, Comments, RespProv, Alert, AlertTo, ActionDate]); {1^Error message' or '0'} //kt //codex 11/27/26
end ;

procedure SigFindings(Dest: TStrings; IEN: integer; SigFindingsFlag: string; Comments: TStrings; ActionDate: TFMDateTime; Alert: integer;
AlertTo: string) ;
begin
  //kt //codex original --> CallV('ORQQCN SIGFIND', [IEN, SigFindingsFlag, Comments, Alert, AlertTo, ActionDate]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest); {1^Error message' or '0'}
  tCallV(Dest, 'ORQQCN SIGFIND', [IEN, SigFindingsFlag, Comments, Alert, AlertTo, ActionDate]); {1^Error message' or '0'} //kt //codex 11/27/26
end ;

//==================  Ordering functions   ===================================
//kt //codex original --> function ODForConsults: TStrings;
procedure ODForConsults(Dest: TStrings); //kt //codex 11/27/26
{ Returns init values for consults dialog.  The results must be used immediately. }
begin
  //kt //codex original --> CallV('ORWDCN32 DEF', ['C']);
  //kt //codex original --> Result := RPCBrokerV.Results;
  tCallV(Dest, 'ORWDCN32 DEF', ['C']); //kt //codex 11/27/26
end;

//kt //codex original --> function ODForProcedures: TStrings;
procedure ODForProcedures(Dest: TStrings); //kt //codex 11/27/26
{ Returns init values for procedures dialog.  The results must be used immediately. }
begin
  //kt //codex original --> CallV('ORWDCN32 DEF', ['P']);
  //kt //codex original --> Result := RPCBrokerV.Results;
  tCallV(Dest, 'ORWDCN32 DEF', ['P']); //kt //codex 11/27/26
end;

//kt //codex original --> function SubSetOfProcedures(const StartFrom: string; Direction: Integer): TStrings;
procedure SubSetOfProcedures(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26
begin
begin
  //kt //codex original --> CallV('ORWDCN32 PROCEDURES', [StartFrom, Direction]);
  //kt //codex original --> Result := RPCBrokerV.Results;
  tCallV(Dest, 'ORWDCN32 PROCEDURES', [StartFrom, Direction]); //kt //codex 11/27/26
end;
end;

//kt //codex original --> function LoadServiceList(Purpose: integer): TStrings ;
procedure LoadServiceList(Purpose: integer; Dest: TStrings); //kt //codex 11/27/26
// Purpose:  0=display all services, 1=forward or order from possible services
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original --> Callv('ORQQCN SVCTREE',[Purpose]) ;
//kt //codex original --> MixedCaseList(RPCBrokerV.Results) ;
//kt //codex original --> Result := RPCBrokerV.Results;
//kt //codex original --> end ;
begin //kt //codex 11/27/26 -- begin mod --
  tCallV(Dest, 'ORQQCN SVCTREE', [Purpose]);
  MixedCaseList(Dest);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex original --> function LoadServiceListWithSynonyms(Purpose: integer): TStrings ;
procedure LoadServiceListWithSynonyms(Purpose: integer; Dest: TStrings); //kt //codex 11/27/26
// Param 1 = Starting service (1=All Services)
// Param 2 = Purpose:  0=display all services, 1=forward or order from possible services
// Param 3 = Show synonyms
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original --> Callv('ORQQCN SVC W/SYNONYMS',[1, Purpose, True]) ;
//kt //codex original --> MixedCaseList(RPCBrokerV.Results) ;
//kt //codex original --> Result := RPCBrokerV.Results;
//kt //codex original --> end ;
begin //kt //codex 11/27/26 -- begin mod --
  tCallV(Dest, 'ORQQCN SVC W/SYNONYMS', [1, Purpose, True]);
  MixedCaseList(Dest);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex original --> function LoadServiceListWithSynonyms(Purpose, ConsultIEN: integer): TStrings ;
procedure LoadServiceListWithSynonyms(Purpose, ConsultIEN: integer; Dest: TStrings); //kt //codex 11/27/26
// Param 1 = Starting service (1=All Services)
// Param 2 = Purpose:  0=display all services, 1=forward or order from possible services
// Param 3 = Show synonyms
// Param 4 = Consult IEN
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original --> Callv('ORQQCN SVC W/SYNONYMS',[1, Purpose, True, ConsultIEN]) ;
//kt //codex original --> MixedCaseList(RPCBrokerV.Results) ;
//kt //codex original --> Result := RPCBrokerV.Results;
//kt //codex original --> end ;
begin //kt //codex 11/27/26 -- begin mod --
  tCallV(Dest, 'ORQQCN SVC W/SYNONYMS', [1, Purpose, True, ConsultIEN]);
  MixedCaseList(Dest);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex original --> function SubSetOfServices(const StartFrom: string; Direction: Integer): TStrings;
procedure SubSetOfServices(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26
//  used only on consults order dialog for service long combo box, which needs to include quick orders
begin
  //kt //codex original --> CallV('ORQQCN SVCLIST', [StartFrom, Direction]);
  //kt //codex original --> Result := RPCBrokerV.Results;
  tCallV(Dest, 'ORQQCN SVCLIST', [StartFrom, Direction]); //kt //codex 11/27/26
end;

//kt //codex original --> function LoadConsultsQuickList: TStrings ;
procedure LoadConsultsQuickList(Dest: TStrings); //kt //codex 11/27/26
begin
  //kt //codex original --> Callv('ORWDXQ GETQLST',['CSLT', 'Q']) ;
  //kt //codex original --> Result := RPCBrokerV.Results;
  tCallV(Dest, 'ORWDXQ GETQLST', ['CSLT', 'Q']); //kt //codex 11/27/26
end ;

//kt //codex original --> function ShowSF513(ConsultIEN: integer): TStrings ;
procedure ShowSF513(ConsultIEN: integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original --> x: string;
//kt //codex original --> i: integer;
//kt //codex original --> begin
//kt //codex original --> CallV('ORQQCN SHOW SF513',[ConsultIEN]) ;
//kt //codex original --> if RPCBrokerV.Results.Count > 0 then
//kt //codex original --> begin
//kt //codex original --> x := RPCBrokerV.Results[0];
//kt //codex original --> i := Pos('-', x);
//kt //codex original --> x := Copy(x, i, 999);
//kt //codex original --> RPCBrokerV.Results[0] := x;
//kt //codex original --> end;
//kt //codex original --> Result := RPCBrokerV.Results;
//kt //codex original --> end ;
var //kt //codex 11/27/26 -- begin mod --
  x: string;
  i: Integer;
begin
  tCallV(Dest, 'ORQQCN SHOW SF513', [ConsultIEN]);
  if Dest.Count > 0 then begin
    x := Dest[0];
    i := Pos('-', x);
    x := Copy(x, i, 999);
    Dest[0] := x;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure PrintSF513ToDevice(AConsult: Integer; const ADevice: string; ChartCopy: string;
  var ErrMsg: string);
{ prints a SF 513 on the selected device }
begin
  ErrMsg := sCallV('ORQQCN PRINT SF513', [AConsult, ChartCopy, ADevice]);
//  if Piece(ErrMsg, U, 1) = '0' then ErrMsg := '' else ErrMsg := Piece(ErrMsg, U, 2);
end;

//kt //codex original --> function GetFormattedSF513(AConsult: Integer; ChartCopy: string): TStrings;
procedure GetFormattedSF513(AConsult: Integer; ChartCopy: string; Dest: TStrings); //kt //codex 11/27/26
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original --> CallV('ORQQCN SF513 WINDOWS PRINT',[AConsult, ChartCopy]);
//kt //codex original --> Result := RPCBrokerV.Results;
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  tCallV(Dest, 'ORQQCN SF513 WINDOWS PRINT', [AConsult, ChartCopy]);
end; //kt //codex 11/27/26 -- end mod --

function UnresolvedConsultsExist: boolean;
begin
  Result := (sCallV('ORQQCN UNRESOLVED', [Patient.DFN]) = '1');
end;

procedure GetUnresolvedConsultsInfo;
var
  x: string;
begin
  x := sCallV('ORQQCN UNRESOLVED', [Patient.DFN]);
  with uUnresolvedConsults do
  begin
    UnresolvedConsultsExist := (Piece(x, U, 1) = '1');
    ShowNagScreen := (Piece(x, U, 2) = '1');
  end;
end;

function ConsultMessage(AnIEN: Integer): string;
begin
  if AnIEN = uLastOrderedIEN then Result := uLastOrderMsg else
  begin
    Result := sCallV('ORWDCN32 ORDRMSG', [AnIEN]);
    uLastOrderedIEN := AnIEN;
    uLastOrderMsg := Result;
  end;
end;

function GetProcedureIEN(ORIEN: string): string;
begin
  Result := sCallV('ORQQCN GET PROC IEN', [ORIEN]);
end;

//kt //codex original --> function GetProcedureServices(ProcIEN: integer): TStrings;
procedure GetProcedureServices(ProcIEN: integer; Dest: TStrings); //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('ORQQCN GET PROC SVCS',[ProcIEN]) ;
  //kt //codex original --> Result := RPCBrokerV.Results;
  tCallV(Dest, 'ORQQCN GET PROC SVCS', [ProcIEN]); //kt //codex 11/27/26
end;

function ConsultCanBeResubmitted(ConsultIEN: integer): string;
begin
  Result := sCallV('ORQQCN CANEDIT', [ConsultIEN]);
end;

function LoadConsultForEdit(ConsultIEN: integer): TEditResubmitRec;
var
  Dest: TStringList;
  EditRec: TEditResubmitRec;
begin
  Dest := TStringList.Create;
  try
    tCallV(Dest, 'ORQQCN LOAD FOR EDIT',[ConsultIEN]) ;
    with EditRec do
      begin
         Changed         := False;
         IEN             := ConsultIEN;
         ToService       := StrToIntDef(Piece(ExtractDefault(Dest, 'SERVICE'), U, 2), 0);
         RequestType     := Piece(ExtractDefault(Dest, 'TYPE'), U, 3);
         OrderableItem   := StrToIntDef(Piece(ExtractDefault(Dest, 'PROCEDURE'), U, 1), 0);
         ConsultProc     := Piece(ExtractDefault(Dest, 'PROCEDURE'), U, 3);
         ConsultProcName := Piece(ExtractDefault(Dest, 'PROCEDURE'), U, 2);
         Urgency         := StrToIntDef(Piece(ExtractDefault(Dest, 'URGENCY'), U, 3), 0);
         UrgencyName     := Piece(ExtractDefault(Dest, 'URGENCY'), U, 2);
         EarliestDate    := StrToFloatDef(Piece(ExtractDefault(Dest, 'EARLIEST'), U, 2), 0);
         //LatestDate      := StrToFloatDef(Piece(ExtractDefault(Dest, 'LATEST'), U, 2), 0); //dropped requirement WAT
         Place           := Piece(ExtractDefault(Dest, 'PLACE'), U, 1);
         PlaceName       := Piece(ExtractDefault(Dest, 'PLACE'), U, 2);
         Attention       := StrToInt64Def(Piece(ExtractDefault(Dest, 'ATTENTION'), U, 1), 0);
         AttnName        := Piece(ExtractDefault(Dest, 'ATTENTION'), U, 2);
         InpOutp         := Piece(ExtractDefault(Dest, 'CATEGORY'), U, 1);
         ProvDiagnosis      := Piece(ExtractDefault(Dest, 'DIAGNOSIS'), U, 1);
         ProvDxCode         := Piece(ExtractDefault(Dest, 'DIAGNOSIS'), U, 2);
         ProvDxCodeInactive := (Piece(ExtractDefault(Dest, 'DIAGNOSIS'), U, 3) = '1');
         RequestReason   := TStringList.Create;
         ExtractText(RequestReason, Dest, 'REASON');
         LimitStringLength(RequestReason, 74);
         DenyComments    := TStringList.Create;
         ExtractText(DenyComments, Dest, 'DENY COMMENT');
         OtherComments   := TStringList.Create;
         ExtractText(OtherComments, Dest, 'ADDED COMMENT');
         NewComments     := TStringList.Create;
      end;
    Result := EditRec;
  finally
    Dest.Free;
  end;
end;

function ResubmitConsult(EditResubmitRec: TEditResubmitRec): string;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original --> i: integer;
//kt //codex original --> begin
//kt //codex original --> with RPCBrokerV, EditResubmitRec do
//kt //codex original --> begin
//kt //codex original --> ClearParameters := True;
//kt //codex original --> RemoteProcedure := 'ORQQCN RESUBMIT';
//kt //codex original --> Param[0].PType := literal;
//kt //codex original --> Param[0].Value := IntToStr(IEN);
//kt //codex original --> Param[1].PType := list;
//kt //codex original --> with Param[1] do
//kt //codex original --> begin
//kt //codex original --> if ToService > 0 then
//kt //codex original --> Mult['1']  := 'GMRCSS^'   + IntToStr(ToService);
//kt //codex original --> if ConsultProc <> '' then
//kt //codex original --> Mult['2']  := 'GMRCPROC^' + ConsultProc ;
//kt //codex original --> if Urgency > 0 then
//kt //codex original --> Mult['3']  := 'GMRCURG^'  + IntToStr(Urgency);
//kt //codex original --> if Length(Place) > 0 then
//kt //codex original --> Mult['4']  := 'GMRCPL^'   + Place;
//kt //codex original --> if Attention > 0 then
//kt //codex original --> Mult['5']  := 'GMRCATN^'  + IntToStr(Attention)
//kt //codex original --> else if Attention = -1 then
//kt //codex original --> Mult['5']  := 'GMRCATN^'  + '@';
//kt //codex original --> if RequestType <> '' then
//kt //codex original --> Mult['6']  := 'GMRCRQT^'  + RequestType;
//kt //codex original --> if Length(InpOutP) > 0 then
//kt //codex original --> Mult['7']  := 'GMRCION^'  + InpOutp;
//kt //codex original --> if Length(ProvDiagnosis) > 0 then
//kt //codex original --> Mult['8']  := 'GMRCDIAG^' + ProvDiagnosis + U + ProvDxCode;
//kt //codex original --> if RequestReason.Count > 0 then
//kt //codex original --> begin
//kt //codex original --> Mult['9']  := 'GMRCRFQ^20';
//kt //codex original --> for i := 0 to RequestReason.Count - 1 do
//kt //codex original --> Mult['9,' + IntToStr(i+1)]  := RequestReason.Strings[i];
//kt //codex original --> end;
//kt //codex original --> if NewComments.Count > 0 then
//kt //codex original --> begin
//kt //codex original --> Mult['10'] := 'COMMENT^';
//kt //codex original --> for i := 0 to NewComments.Count - 1 do
//kt //codex original --> Mult['10,' + IntToStr(i+1)] := NewComments.Strings[i];
//kt //codex original --> end;
//kt //codex original --> if EarliestDate > 0 then
//kt //codex original --> Mult['11']  := 'GMRCERDT^'  + FloatToStr(EarliestDate);  //wat renamed v28
//kt //codex original --> {if LatestDate > 0 then
//kt //codex original --> Mult['12']  := 'GMRCLATE^'  + FloatToStr(LatestDate);} //dropped requirement WAT
//kt //codex original --> end;
//kt //codex original --> CallBroker;
//kt //codex original --> Result := '0';
//kt //codex original --> //Result := Results[0];
//kt //codex original --> end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  i: Integer;
  RPCParam: TParamRecord;
begin
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    with EditResubmitRec do begin
      if ToService > 0 then begin
        RPCParam.Mult['1'] := 'GMRCSS^' + IntToStr(ToService);
      end;
      if ConsultProc <> '' then begin
        RPCParam.Mult['2'] := 'GMRCPROC^' + ConsultProc;
      end;
      if Urgency > 0 then begin
        RPCParam.Mult['3'] := 'GMRCURG^' + IntToStr(Urgency);
      end;
      if Length(Place) > 0 then begin
        RPCParam.Mult['4'] := 'GMRCPL^' + Place;
      end;
      if Attention > 0 then begin
        RPCParam.Mult['5'] := 'GMRCATN^' + IntToStr(Attention);
      end else if Attention = -1 then begin
        RPCParam.Mult['5'] := 'GMRCATN^@';
      end;
      if RequestType <> '' then begin
        RPCParam.Mult['6'] := 'GMRCRQT^' + RequestType;
      end;
      if Length(InpOutP) > 0 then begin
        RPCParam.Mult['7'] := 'GMRCION^' + InpOutp;
      end;
      if Length(ProvDiagnosis) > 0 then begin
        RPCParam.Mult['8'] := 'GMRCDIAG^' + ProvDiagnosis + U + ProvDxCode;
      end;
      if RequestReason.Count > 0 then begin
        RPCParam.Mult['9'] := 'GMRCRFQ^20';
        for i := 0 to RequestReason.Count - 1 do begin
          RPCParam.Mult['9,' + IntToStr(i + 1)] := RequestReason.Strings[i];
        end;
      end;
      if NewComments.Count > 0 then begin
        RPCParam.Mult['10'] := 'COMMENT^';
        for i := 0 to NewComments.Count - 1 do begin
          RPCParam.Mult['10,' + IntToStr(i + 1)] := NewComments.Strings[i];
        end;
      end;
      if EarliestDate > 0 then begin
        RPCParam.Mult['11'] := 'GMRCERDT^' + FloatToStr(EarliestDate);
      end;
      CallV('ORQQCN RESUBMIT', [IntToStr(IEN), RPCParam]);
    end;
    Result := '0';
  finally
    RPCParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function  GetCurrentContext: TSelectContext;
var
  x: string;
  AContext: TSelectContext;
begin
  x := sCallV('ORQQCN2 GET CONTEXT', [User.DUZ]) ;
  with AContext do
    begin
      Changed       := True;
      BeginDate     := Piece(x, ';', 1);
      EndDate       := Piece(x, ';', 2);
      Status        := Piece(x, ';', 3);
      Service       := Piece(x, ';', 4);
      GroupBy       := Piece(x, ';', 5);
      Ascending     := (Piece(x, ';', 6) = '1');
    end;
  Result := AContext;
end;

procedure SaveCurrentContext(AContext: TSelectContext) ;
var
  x: string;
begin
  with AContext do
    begin
      SetPiece(x, ';', 1, BeginDate);
      SetPiece(x, ';', 2, EndDate);
      SetPiece(x, ';', 3, Status);
      SetPiece(x, ';', 4, Service);
      SetPiece(x, ';', 5, GroupBy);
      SetPiece(x, ';', 6, BOOLCHAR[Ascending]);
    end;
  CallV('ORQQCN2 SAVE CONTEXT', [x]);
end;

//kt //codex original --> function GetDefaultReasonForRequest(Service: string; Resolve: Boolean): TStrings;
procedure GetDefaultReasonForRequest(Service: string; Resolve: Boolean; Dest: TStrings); //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('ORQQCN DEFAULT REQUEST REASON',[Service, Patient.DFN, Resolve]);
  //kt //codex original --> Result := RPCBrokerV.Results;
  tCallV(Dest, 'ORQQCN DEFAULT REQUEST REASON', [Service, Patient.DFN, Resolve]); //kt //codex 11/27/26
end;

function ReasonForRequestEditable(Service: string): string;
begin
  Result := sCallV('ORQQCN EDIT DEFAULT REASON', [Service]);
end;

//kt //codex original --> function GetServicePrerequisites(Service: string): TStrings;
procedure GetServicePrerequisites(Service: string; Dest: TStrings); //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('ORQQCN2 GET PREREQUISITE',[Service, Patient.DFN]) ;
  //kt //codex original --> Result := RPCBrokerV.Results;
  tCallV(Dest, 'ORQQCN2 GET PREREQUISITE', [Service, Patient.DFN]); //kt //codex 11/27/26
end;

function GetNewDialog(OrderType: string): string;
{ get dialog for new consults}
begin
  Result := sCallV('ORWDCN32 NEWDLG', [OrderType, Encounter.Location]);
end;

function GetServiceIEN(ORIEN: string): string;
begin
  Result := sCallV('ORQQCN GET SERVICE IEN', [ORIEN]);
end;

procedure GetProvDxMode(var ProvDx: TProvisionalDiagnosis; SvcIEN: string);
var
  x: string;
begin
  x := sCallV('ORQQCN PROVDX', [SvcIEN]);
  ProvDx.Reqd := Piece(x, U, 1);
  ProvDx.PromptMode := Piece(x, U, 2);
end;

function GetConsultOrderIEN(ConsultIEN: integer): string;
begin
  Result := sCallV('ORQQCN GET ORDER NUMBER', [ConsultIEN]); 
end;

function GetSavedCPFields(NoteIEN: integer): TEditNoteRec;
var
  x: string;
  AnEditRec: TEditNoteRec;
begin
  x := sCallV('ORWTIU GET SAVED CP FIELDS', [NoteIEN]);
  with AnEditRec do
    begin
      Author := StrToInt64Def(Piece(x, U, 1), 0);
      Cosigner := StrToInt64Def(Piece(x, U, 2), 0);
      ClinProcSummCode := StrToIntDef(Piece(x, U, 3), 0);
      ClinProcDateTime := StrToFMDateTime(Piece(x, U, 4));
      Title := StrToIntDef(Piece(x, U, 5), 0);
      DateTime := StrToFloatDef(Piece(x, U, 6), 0);
    end;
  Result := AnEditRec;
end;

function IsProstheticsService(SvcIen : int64) : string;  //wat v28
 begin
   Result := sCallV('ORQQCN ISPROSVC', [SvcIen]);
 end;

initialization
  uLastOrderedIEN := 0;
  uLastOrderMsg := '';
  uConsultsClass := 0;
  uClinProcClass := 0;

finalization
  if uConsultTitles <> nil then uConsultTitles.Free;
  if uClinProcTitles <> nil then uClinProcTitles.Free;

end.
