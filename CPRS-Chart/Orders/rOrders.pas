unit rOrders;
{$OPTIMIZATION OFF}
interface

uses SysUtils, Classes, ORFn, ORNet, uCore, Dialogs, Controls;

type
  TOrder = class
  public
    ICD9Code:      string;
    ID:           string;
    DGroup:       Integer;
    OrderTime:    TFMDateTime;
    StartTime:    string;
    StopTime:     string;
    Status:       Integer;
    Signature:    Integer;
    VerNurse:     string;
    VerClerk:     string;
    ChartRev:     string;
    Provider:     Int64;
    ProviderName: string;
    ProviderDEA:  string;
    ProviderVa:   string;
    DigSigReq:    string;
    XMLText:      string;
    Text:         string;
    DGroupSeq:    Integer;
    DGroupName:   string;
    Flagged:      Boolean;
    Retrieved:    Boolean;
    EditOf:       string;
    ActionOn:     string;
    EventPtr:     string; //ptr to #100.2
    EventName:    string; //Event name in #100.5
    OrderLocIEN:  string; //imo
    OrderLocName: string; //imo
    ParentID    : string;
    LinkObject:   TObject;
    EnteredInError:     Integer; //AGP Changes 26.12 PSI-04-053
    DCOriginalOrder: boolean;
    IsOrderPendDC: boolean;
    IsDelayOrder: boolean;
    IsControlledSubstance: boolean;
    IsDetox       : boolean;
    procedure Assign(Source: TOrder);
    procedure Clear;
  end;

  TParentEvent = class
  public
    ParentIFN:  integer;
    ParentName: string;
    ParentType: Char;
    ParentDlg:  string;
    constructor Create;
    procedure Assign(AnEvtID: string);
  end;

  TOrderDelayEvent = record
    EventType: Char;             // A=admit, T=transfer, D=discharge, C=current
    TheParent: TParentEvent;     // Parent Event
    EventIFN : Integer;          // Pointer to OE/RR EVENTS file (#100.5)
    EventName: String;           // Event name from OR/RR EVENTS file (#100.5)
    PtEventIFN: Integer;         // Patient event IFN ptr to #100.2
    Specialty: Integer;          // pointer to facility treating specialty file
    Effective: TFMDateTime;      // effective date/time (estimated start time)
    IsNewEvent: Boolean;         // is new event for an patient
  end;

  TOrderDialogResolved = record
    InputID: string;             // can be dialog IEN or '#ORIFN'
    QuickLevel: Integer;         // 0=dialog,1=auto,2=verify,8=reject,9=cancel
    ResponseID: string;          // DialogID + ';' + $H
    DialogIEN: Integer;          // pointer to 101.41 for dialog (may be quick order IEN)
    DialogType: Char;            // type of dialog (Q or D)
    FormID: Integer;             // windows form to display
    DisplayGroup: Integer;       // pointer to 100.98, display group for dialog
    ShowText: string;            // text to show for verify or rejection
    QOKeyVars: string;           // from entry action of quick order
  end;

  TNextMoveRec = record
    NextStep:     Integer;
    LastIndex:    Integer;
  end;

  TOrderMenu = class
    IEN: Integer;
    NumCols: Integer;
    Title: string;
    KeyVars: string;
    MenuItems: TList; {of TOrderMenuItem}
  end;

  TOrderMenuItem = class
    IEN: Integer;
    Row: Integer;
    Col: Integer;
    DlgType: Char;
    FormID: Integer;
    AutoAck: Boolean;
    ItemText: string;
    Mnemonic: string;
    Display: Integer;
    Selected: Boolean;
  end;

  TSelectedOrder = class
  public
    Position: Integer;
    Order: TOrder;
  end;

  TOrderRenewFields = class
  public
    BaseType:  Integer;
    StartTime: string;
    StopTime:  string;
    Refills:   Integer;
    Pickup:    string;
    Comments:  string;
    NewText:   string;
  end;

  TPrintParams = record
    PromptForChartCopy    :  char;
    ChartCopyDevice       :  string;
    PromptForLabels       :  char;
    LabelDevice           :  string;
    PromptForRequisitions :  char;
    RequisitionDevice     :  string;
    PromptForWorkCopy     :  char;
    WorkCopyDevice        :  string;
    AnyPrompts            :  boolean;
//    OrdersToPrint         :  TStringList; {*KCM*}
  end;

  TOrderView = class
    Changed:    Boolean;                         // true when view has been modified
    DGroup:     Integer;                         // display group (pointer value)
    Filter:     Integer;                         // FLGS parameter passed to ORQ
    InvChrono:  Boolean;                         // true for inverse chronological order
    ByService:  Boolean;                         // true for grouping orders by service
    TimeFrom:   TFMDateTime;                     // beginning time for orders in list
    TimeThru:   TFMDateTime;                     // ending time for orders in list
    CtxtTime:   TFMDateTime;                     // set by server, context hours begin time
    TextView:   Integer;                         // set by server, 0 if mult views of same order
    ViewName:   string;                          // display name for the view
    EventDelay: TOrderDelayEvent;                // fields for event delay view
  public
    procedure Assign(Src: TOrderView);

  end;

{ Order List functions }
//kt //codex original --> function DetailOrder(const ID: string): TStrings;
procedure DetailOrder(const ID: string; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function ResultOrder(const ID: string): TStrings;
procedure ResultOrder(const ID: string; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function ResultOrderHistory(const ID: string): TStrings;
procedure ResultOrderHistory(const ID: string; Dest: TStrings); //kt //codex 11/27/26
function NameOfStatus(IEN: Integer): string;
function GetOrderStatus(AnOrderId: string): integer;
function ExpiredOrdersStartDT: TFMDateTime;
procedure ClearOrders(AList: TList);
procedure LoadOrders(Dest: TList; Filter, Groups: Integer);
procedure LoadOrdersAbbr(Dest: TList; AView: TOrderView; APtEvtID: string); overload;
procedure LoadOrdersAbbr(DestDC,DestRL: TList; AView: TOrderView; APtEvtID: string); overload;
procedure LoadOrderSheets(Dest: TStrings);
procedure LoadOrderSheetsED(Dest: TStrings);
procedure LoadOrderViewDefault(AView: TOrderView);
procedure LoadUnsignedOrders(IDList, HaveList: TStrings);
procedure SaveOrderViewDefault(AView: TOrderView);
procedure RetrieveOrderFields(OrderList: TList; ATextView: Integer; ACtxtTime: TFMDateTime);
procedure SetOrderFields(AnOrder: TOrder; const x, y, z: string);
//kt //codex original --> procedure SetOrderFromResults(AnOrder: TOrder);
procedure SetOrderFromResults(AnOrder: TOrder; Results: TStrings); //kt //codex 11/27/26
procedure SortOrders(AList: TList; ByGroup, InvChron: Boolean);

{ Display Group & List functions }
function DGroupAll: Integer;
function DGroupIEN(AName: string): Integer;
procedure ListDGroupAll(Dest: TStrings);
procedure ListSpecialties(Dest: TStrings);
procedure ListSpecialtiesED(AType: Char; Dest: TStrings);
procedure ListOrderFilters(Dest: TStrings);
procedure ListOrderFiltersAll(Dest: TStrings);
function NameOfDGroup(IEN: Integer): string;
function ShortNameOfDGroup(IEN: Integer): string;
function SeqOfDGroup(IEN: Integer): Integer;
function CheckOrderGroup(AOrderID: string): integer;
function CheckQOGroup(AQOId:string): Boolean;

{ Write Orders }
procedure BuildResponses(var ResolvedDialog: TOrderDialogResolved; const KeyVars: string;
  AnEvent: TOrderDelayEvent; ForIMO: boolean = False);
procedure ClearOrderRecall;
function CommonLocationForOrders(OrderList: TStringList): Integer;
function FormIDForDialog(IEN: Integer): Integer;
function DlgIENForName(DlgName: string): Integer;
procedure LoadOrderMenu(AnOrderMenu: TOrderMenu; AMenuIEN: Integer);
procedure LoadOrderSet(SetItems: TStrings; AnIEN: Integer; var KeyVars, ACaption: string);
procedure LoadWriteOrders(Dest: TStrings);
procedure LoadWriteOrdersED(Dest: TStrings; EvtID: string);
function OrderDisabledMessage(DlgIEN: Integer): string;
procedure SendOrders(OrderList: TStringList; const ESCode: string);
procedure SendReleaseOrders(OrderList: TStringList);
procedure SendAndPrintOrders(OrderList, ErrList: TStrings; const ESCode: string; const DeviceInfo: string);
procedure ExecutePrintOrders(SelectedList: TStringList; const DeviceInfo: string; NumToPrint:string);
procedure PrintOrdersOnReview(OrderList: TStringList; const DeviceInfo: string; PrintLoc: Integer = 0);  {*KCM*}
procedure PrintServiceCopies(OrderList: TStringList; PrintLoc: Integer = 0);  {*REV*}
procedure OrderPrintDeviceInfo(OrderList: TStringList; var PrintParams: TPrintParams; Nature: Char; PrintLoc: Integer = 0); {*KCM*}
function UseNewMedDialogs: Boolean;

{ Order Actions }
function DialogForOrder(const ID: string): Integer;
procedure LockPatient(var ErrMsg: string);
procedure UnlockPatient;
procedure LockOrder(OrderID: string; var ErrMsg: string);
procedure UnlockOrder(OrderID: string);
function FormIDForOrder(const ID: string): Integer;
procedure ValidateOrderAction(const ID, Action: string; var ErrMsg: string);
procedure ValidateOrderActionNature(const ID, Action, Nature: string; var ErrMsg: string);
procedure IsLatestAction(const ID: string; var ErrList: TStringList);
procedure ChangeOrder(AnOrder: TOrder; ResponseList: TList);
procedure RenewOrder(AnOrder: TOrder; RenewFields: TOrderRenewFields; IsComplex: integer;
  AnIMOOrderAppt: double; OCList: TStringList);
procedure HoldOrder(AnOrder: TOrder);
procedure ListDCReasons(Dest: TStrings; var DefaultIEN: Integer);
function GetREQReason: Integer;
procedure DCOrder(AnOrder: TOrder; AReason: Integer; NewOrder: boolean; var DCType: Integer);
procedure ReleaseOrderHold(AnOrder: TOrder);
procedure AlertOrder(AnOrder: TOrder; AlertRecip: Int64);
procedure FlagOrder(AnOrder: TOrder; const FlagReason: string; AlertRecip: Int64);
procedure UnflagOrder(AnOrder: TOrder; const AComment: string);
procedure LoadFlagReason(Dest: TStrings; const ID: string);
procedure LoadWardComments(Dest: TStrings; const ID: string);
procedure PutWardComments(Src: TStrings; const ID: string; var ErrMsg: string);
procedure CompleteOrder(AnOrder: TOrder; const ESCode: string);
procedure VerifyOrder(AnOrder: TOrder; const ESCode: string);
procedure VerifyOrderChartReview(AnOrder: TOrder; const ESCode: string);
function GetOrderableIen(AnOrderId:string): integer;
procedure StoreDigitalSig(AID, AHash: string; AProvider: Int64; ASig, ACrlUrl, DFN: string; var AError: string);
procedure UpdateOrderDGIfNeeded(AnID: string);
function CanEditSuchRenewedOrder(AnID: string; IsTxtOrder: integer): boolean;
function IsPSOSupplyDlg(DlgID, QODlg: integer): boolean;
procedure SaveChangesOnRenewOrder(var AnOrder: TOrder; AnID, TheRefills, ThePickup: string; IsTxtOrder: integer);
function DoesOrderStatusMatch(OrderArray: TStringList): boolean;
//function GetPromptandDeviceParameters(Location: integer; OrderList: TStringList; Nature: string): TPrintParams;

{ Order Information }
procedure LoadRenewFields(RenewFields: TOrderRenewFields; const ID: string);
procedure GetChildrenOfComplexOrder(AnParentID,CurrAct: string; var ChildList: TStringList); //PSI-COMPLEX
procedure LESValidationForChangedLabOrder(var RejectedReason: TStringList; AnOrderInfo: string);
procedure ValidateComplexOrderAct(AnOrderID: string; var ErrMsg: string); //PSI-COMPLEX
function IsRenewableComplexOrder(AnParentID: string): boolean; //PSI-COMPLEX
function IsComplexOrder(AnOrderID: string): boolean; //PSI-COMPLEX
function GetDlgData(ADlgID: string): string;
function OrderIsReleased(const ID: string): Boolean;
function TextForOrder(const ID: string): string;
function GetConsultOrderNumber(ConsultIEN: string): string;
function GetOrderByIFN(const ID: string): TOrder;
function GetPackageByOrderID(const OrderID: string): string;
function AnyOrdersRequireSignature(OrderList: TStringList): Boolean;
function OrderRequiresSignature(const ID: string): Boolean;
function OrderRequiresDigitalSignature(const ID: string): Boolean;
function GetDrugSchedule(const ID: string): string;
function GetExternalText(const ID: string): string;
function SetExternalText(const ID: string; ADrugSch: string; AUser: Int64): string;
function GetDEA(const ID: string): string;
function GetDigitalSignature(const ID: string): string;
function GetPKIUse: Boolean;
function GetPKISite: Boolean;
function DoesOIPIInSigForQO(AnQOID: integer): integer;
function GetDispGroupForLES: string;
function GetOrderPtEvtID(AnOrderID: string): string;
function VerbTelPolicyOrder(AnOrderID: string): boolean;
function ForIVandUD(AnOrderID: string): boolean;

{Event Delay Enhancement}
function DeleteEmptyEvt(APtEvntID: string; var APtEvntName: string; Ask: boolean = True): boolean;
function DispOrdersForEvent(AEvtId: string): boolean;
function EventInfo(APtEvtID: string): string; // ptr to #100.2
function EventInfo1(AnEvtID: string): string; // ptr to #100.5
function EventExist(APtDFN:string; AEvt: integer): integer;
function CompleteEvt(APtEvntID: string; APtEvntName: string; Ask: boolean = True): boolean;
function PtEvtEmpty(APtEvtID: string): Boolean;
function GetEventIFN(const AEvntID: string): string;
function GetEventName(const AEvntID: string): string;
function GetEventLoc(const APtEvntID: string): string;
function GetEventLoc1(const AnEvntID: string): string;
function GetEventDiv(const APtEvntID: string): string;
function GetEventDiv1(const AnEvntID: string): string;
function GetCurrentSpec(const APtIFN: string): string;
function GetDefaultEvt(const AProviderIFN: string): string;
function isExistedEvent(const APtDFN: string; const AEvtID: string; var APtEvtID: string): Boolean;
function TypeOfExistedEvent(APtDFN: string; AEvtID: Integer): Integer;
function isMatchedEvent(const APtDFN: string; const AEvtID: string; var ATs: string): Boolean;
function isDCedOrder(const AnOrderID: string): Boolean;
function isOnholdMedOrder(AnOrderID: string): Boolean;
function SetDefaultEvent(var AErrMsg: string; EvtID: string): Boolean;
function GetEventPromptID: integer;
function GetDefaultTSForEvt(AnEvtID: integer): string;
function GetPromptIDs: string;
function GetEventDefaultDlg(AEvtID: integer): string;
function CanManualRelease: boolean;
function TheParentPtEvt(APtEvt: string): string;
function IsCompletedPtEvt(APtEvtID: integer): boolean;
function IsPassEvt(APtEvtID: integer; APtEvtType: char): boolean;
function IsPassEvt1(AnEvtID: integer; AnEvtType: char): boolean;
procedure DeleteDefaultEvt;
procedure TerminatePtEvt(APtEvtID: integer);
procedure ChangeEvent(AnOrderList: TStringList; APtEvtId: string);
procedure DeletePtEvent(APtEvtID: string);
procedure SaveEvtForOrder(APtDFN: string; AEvt: integer; AnOrderID: string);
procedure SetPtEvtList(Dest: TStrings; APtDFN: string; var ATotal: integer);
procedure GetTSListForEvt(Dest: TStrings; AnEvtID:integer);
procedure GetChildEvent(var AChildList: TStringList; APtEvtID: string);

{ Order Checking }
function IsMonograph(): Boolean; 
procedure DeleteMonograph();
procedure GetMonographList(ListOfMonographs: TStringList);
procedure GetMonograph(Monograph: TStringList; x: Integer);
procedure GetXtraTxt(OCText: TStringList; x: String; y: String);
function FillerIDForDialog(IEN: Integer): string;
function OrderChecksEnabled: Boolean;
function OrderChecksOnDisplay(const FillerID: string): string;
procedure OrderChecksOnAccept(ListOfChecks: TStringList; const FillerID, StartDtTm: string;
  OIList: TStringList; DupORIFN: string; Renewal: string);
procedure OrderChecksOnDelay(ListOfChecks: TStringList; const FillerID, StartDtTm: string;
  OIList: TStringList);
procedure OrderChecksForSession(ListOfChecks, OrderList: TStringList);
procedure SaveOrderChecksForSession(const AReason: string; ListOfChecks: TStringList);
function DeleteCheckedOrder(const OrderID: string): Boolean;
function DataForOrderCheck(const OrderID: string): string;

{ Copay }
procedure GetCoPay4Orders;
procedure SaveCoPayStatus(AList: TStrings);

{IMO: inpatient medication for outpatient}
function IsValidIMOLoc(LocID: integer; PatientID: string): boolean;   //IMO
function IsIMOOrder(OrderID: string): boolean;
function IsInptQO(DlgID: integer): boolean;
function IsIVQO(DlgID: integer): boolean;
function IsClinicLoc(ALoc: integer): boolean;

{None-standard Schedule} //nss
function IsValidSchedule(AnOrderID: string): boolean; //NSS
function IsValidQOSch(QOID: string): string; //NSS
function IsValidSchStr(ASchStr: string): boolean;

function IsPendingHold(OrderID: string): boolean;

implementation

uses Windows, rCore, uConst, TRPCB, ORCtrls, UBAGlobals, UBACore, VAUtils
     ,uTMGOptions   //tmg added  9/12/17
     ;

var
  uDGroupMap: TStringList;          // each string is DGroupIEN=Sequence^TopName^Name
  uDGroupAll: Integer;
  uOrderChecksOn: Char;

{ TOrderView methods }

procedure TOrderView.Assign(Src: TOrderView);
begin
  Self.Changed   := Src.Changed;
  Self.DGroup    := Src.DGroup;
  Self.Filter    := Src.Filter;
  Self.InvChrono := Src.InvChrono;
  Self.ByService := Src.ByService;
  Self.TimeFrom  := Src.TimeFrom;
  Self.TimeThru  := Src.TimeThru;
  Self.CtxtTime  := Src.CtxtTime;
  Self.TextView  := Src.TextView;
  Self.ViewName  := Src.ViewName;
  Self.EventDelay.EventIFN   := Src.EventDelay.EventIFN;
  Self.EventDelay.EventName  := Src.EventDelay.EventName;
  Self.EventDelay.EventType  := Src.EventDelay.EventType;
  Self.EventDelay.Specialty  := Src.EventDelay.Specialty;
  Self.EventDelay.Effective  := Src.EventDelay.Effective;
end;

{ TOrder methods }

procedure TOrder.Assign(Source: TOrder);
begin
  ID           := Source.ID;
  DGroup       := Source.DGroup;
  OrderTime    := Source.OrderTime;
  StartTime    := Source.StartTime;
  StopTime     := Source.StopTime;
  Status       := Source.Status;
  Signature    := Source.Signature;
  VerNurse     := Source.VerNurse;
  VerClerk     := Source.VerClerk;
  ChartRev     := Source.ChartRev;
  Provider     := Source.Provider;
  ProviderName := Source.ProviderName;
  ProviderDEA  := Source.ProviderDEA;
  ProviderVA   := Source.ProviderVA;
  DigSigReq    := Source.DigSigReq;
  XMLText      := Source.XMLText;
  Text         := Source.Text;
  DGroupSeq    := Source.DGroupSeq;
  DGroupName   := Source.DGroupName;
  Flagged      := Source.Flagged;
  Retrieved    := Source.Retrieved;
  EditOf       := Source.EditOf;
  ActionOn     := Source.ActionOn;
  EventPtr     := Source.EventPtr;
  EventName    := Source.EventName;
  OrderLocIEN  := Source.OrderLocIEN;
  OrderLocName := Source.OrderLocName;
  ParentID     := Source.ParentID;  
  LinkObject   := Source.LinkObject;
  IsControlledSubstance   := Source.IsControlledSubstance;
  IsDetox   := Source.IsDetox;
end;

procedure TOrder.Clear;
begin
  ID           := '';
  DGroup       := 0;
  OrderTime    := 0;
  StartTime    := '';
  StopTime     := '';
  Status       := 0;
  Signature    := 0;
  VerNurse     := '';
  VerClerk     := '';
  ChartRev     := '';
  Provider     := 0;
  ProviderName := '';
  ProviderDEA  := '';
  ProviderVA   :='';
  DigSigReq    :='';
  XMLText      := '';
  Text         := '';
  DGroupSeq    := 0;
  DGroupName   := '';
  Flagged      := False;
  Retrieved    := False;
  EditOf       := '';
  ActionOn     := '';
  OrderLocIEN  := '';         //imo
  OrderLocName := '';         //imo
  ParentID     := '';
  LinkObject   := nil;
  IsControlledSubstance := False;
  IsDetox := False;
end;

{ Order List functions }

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function DetailOrder(const ID: string): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORQOR DETAIL', [ID, Patient.DFN]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure DetailOrder(const ID: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQOR DETAIL', [ID, Patient.DFN]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ResultOrder(const ID: string): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWOR RESULT', [Patient.DFN,ID,ID]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure ResultOrder(const ID: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWOR RESULT', [Patient.DFN,ID,ID]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ResultOrderHistory(const ID: string): TStrings;
//kt //codex original --> begin
//kt //codex original -->  CallV('ORWOR RESULT HISTORY', [Patient.DFN,ID,ID]);
//kt //codex original -->  Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure ResultOrderHistory(const ID: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWOR RESULT HISTORY', [Patient.DFN,ID,ID]);
end; //kt //codex 11/27/26 -- end mod --

procedure LoadDGroupMap;
begin
  if uDGroupMap = nil then
  begin
    uDGroupMap := TStringList.Create;
    tCallV(uDGroupMap, 'ORWORDG MAPSEQ', [nil]);
  end;
end;

function NameOfStatus(IEN: Integer): string;
begin
  case IEN of
     0: Result := 'error';
     1: Result := 'discontinued';
     2: Result := 'complete';
     3: Result := 'hold';
     4: Result := 'flagged';
     5: Result := 'pending';
     6: Result := 'active';
     7: Result := 'expired';
     8: Result := 'scheduled';
     9: Result := 'partial results';
    10: Result := 'delayed';
    11: Result := 'unreleased';
    12: Result := 'dc/edit';
    13: Result := 'cancelled';
    14: Result := 'lapsed';
    15: Result := 'renewed';
    97: Result := '';                  { null status, used for 'No Orders Found.' }
    98: Result := 'new';
    99: Result := 'no status';
  end;
end;

function GetOrderStatus(AnOrderId: string): integer;
begin
  Result := StrToIntDef(SCallV('OREVNTX1 GETSTS',[AnOrderId]),0);
end;

function ExpiredOrdersStartDT: TFMDateTime;
//Return FM date/time to begin search for expired orders
begin
  Result := MakeFMDateTime(sCallV('ORWOR EXPIRED', [nil]));
end;

function DispOrdersForEvent(AEvtId: string): boolean;
var
  theResult: integer;
begin
  Result := False;
  theResult := StrToIntDef(SCallV('OREVNTX1 CPACT',[AEvtId]),0);
  if theResult > 0 then
    Result := True;
end;

function EventInfo(APtEvtID: string): string;
begin
  Result := SCallV('OREVNTX1 GTEVT', [APtEvtID]);
end;

function EventInfo1(AnEvtID: string): string;
begin
  Result := SCallV('OREVNTX1 GTEVT1', [AnEvtID]);
end;

function NameOfDGroup(IEN: Integer): string;
begin
  if uDGroupMap = nil then LoadDGroupMap;
  Result := uDGroupMap.Values[IntToStr(IEN)];
  Result := Piece(Result, U, 3);
end;

function ShortNameOfDGroup(IEN: Integer): string;
begin
  if uDGroupMap = nil then LoadDGroupMap;
  Result := uDGroupMap.Values[IntToStr(IEN)];
  Result := Piece(Result, U, 4);
end;

function SeqOfDGroup(IEN: Integer): Integer;
var
  x: string;
begin
  if uDGroupMap = nil then LoadDGroupMap;
  x := uDGroupMap.Values[IntToStr(IEN)];
  Result := StrToIntDef(Piece(x, U, 1), 0);
end;

function CheckOrderGroup(AOrderID: string): integer;
begin
  // Result = 1     Inpatient Medication Display Group;
  // Result = 2     OutPatient Medication Display Group;
  // Result = 0     None of In or Out patient display group;
  Result := StrToInt(SCallV('ORWDPS2 CHKGRP',[AOrderID]));
end;

function CheckQOGroup(AQOId:string): Boolean;
var
  rst: integer;
begin
  rst := StrToInt(SCallV('ORWDPS2 QOGRP',[AQOId]));
  Result := False;
  if rst > 0 then
    Result := True;
end;

function TopNameOfDGroup(IEN: Integer): string;
begin
  if uDGroupMap = nil then LoadDGroupMap;
  Result := uDGroupMap.Values[IntToStr(IEN)];
  Result := Piece(Result, U, 2);
end;

procedure ClearOrders(AList: TList);
var
  i: Integer;
begin
  with AList do for i := 0 to Count - 1 do with TOrder(Items[i]) do Free;
  AList.Clear;
end;

procedure SetOrderFields(AnOrder: TOrder; const x, y, z: string);
{           1   2    3     4      5     6   7   8   9    10    11    12    13    14     15     16  17    18    19     20         21          22              23               24
{ Pieces: ~IFN^Grp^ActTm^StrtTm^StopTm^Sts^Sig^Nrs^Clk^PrvID^PrvNam^ActDA^Flag^DCType^ChrtRev^DEA#^VA#^DigSig^IMO^DCOrigOrder^ISDCOrder^IsDelayOrder^IsControlledSubstance^IsDetox}
begin
  with AnOrder do
  begin
    Clear;
    ID := Copy(Piece(x, U, 1), 2, Length(Piece(x, U, 1)));
    DGroup := StrToIntDef(Piece(x, U, 2), 0);
    OrderTime := MakeFMDateTime(Piece(x, U, 3));
    StartTime := Piece(x, U, 4);
    StopTime  := Piece(x, U, 5);
    Status    := StrToIntDef(Piece(x, U, 6), 0);
    Signature := StrToIntDef(Piece(x, U, 7), 0);
    VerNurse  := Piece(x, U, 8);
    VerClerk  := Piece(x, U, 9);
    ChartRev  := Piece(x, U, 15);
    Provider  := StrToInt64Def(Piece(x, U, 10), 0);
    ProviderName := Piece(x, U, 11);
    ProviderDEA  := Piece(x, U, 16);
    ProviderVA   := Piece(x, U, 17);
    DigSigReq    := Piece(x, U, 18);
    Flagged   := Piece(x, U, 13) = '1';
    Retrieved := True;
    OrderLocIEN  := Piece(Piece(x,U,19),':',2);   //imo
    if Piece(Piece(x,U,19),':',1) = '0;SC(' then OrderLocName := 'Unknown'
    else OrderLocName := Piece(Piece(x,U,19),':',1);   //imo
    Text := y;
    XMLText := z;
    DGroupSeq  := SeqOfDGroup(DGroup);
    DGroupName := TopNameOfDGroup(DGroup);
    //AGP Changes 26.15 PSI-04-063
    if (pos('Entered in error',Text)>0) then AnOrder.EnteredInError := 1
    else AnOrder.EnteredInError := 0;
    //if DGroupName = 'Non-VA Meds' then Text := 'Non-VA  ' + Text;
    if Piece(x,U,20) = '1' then DCOriginalOrder := True
    else DCOriginalOrder := False;
    if Piece(X,u,21) = '1' then  IsOrderPendDC := True
    else IsOrderPendDC := False;
    if Piece(x,u,22) = '1' then IsDelayOrder := True
    else IsDelayOrder := False;
    if Piece(x,u,23) = '1' then IsControlledSubstance := True
    else IsControlledSubstance := False;
    if Piece(x,u,24) = '1' then IsDetox := True
    else IsDetox := False;
  end;
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure LoadOrders(Dest: TList; Filter, Groups: Integer);
//kt //codex original --> var
//kt //codex original -->   x, y, z: string;
//kt //codex original -->   AnOrder: TOrder;
//kt //codex original --> begin
//kt //codex original -->   ClearOrders(Dest);
//kt //codex original -->   if uDGroupMap = nil then LoadDGroupMap;  // to make sure broker not called while looping thru Results
//kt //codex original -->   CallV('ORWORR GET', [Patient.DFN, Filter, Groups]);
//kt //codex original -->   with RPCBrokerV do while Results.Count > 0 do
//kt //codex original -->   begin
//kt //codex original -->     x := Results[0];
//kt //codex original -->     Results.Delete(0);
//kt //codex original -->     if CharAt(x, 1) <> '~' then Continue;        // only happens if out of synch
//kt //codex original -->     y := '';
//kt //codex original -->     while (Results.Count > 0) and (CharAt(Results[0], 1) <> '~') and (CharAt(Results[0], 1) <> '|') do
//kt //codex original -->     begin
//kt //codex original -->       y := y + Copy(Results[0], 2, Length(Results[0])) + CRLF;
//kt //codex original -->       Results.Delete(0);
//kt //codex original -->     end;
//kt //codex original -->     if Length(y) > 0 then y := Copy(y, 1, Length(y) - 2);  // take off last CRLF
//kt //codex original -->     z := '';
//kt //codex original -->     if (Results.Count > 0) and (Results[0] = '|') then
//kt //codex original -->       begin
//kt //codex original -->         Results.Delete(0);
//kt //codex original -->         while (Results.Count > 0) and (CharAt(Results[0], 1) <> '~') and (CharAt(Results[0], 1) <> '|') do
//kt //codex original -->           begin
//kt //codex original -->             z := z + Copy(Results[0], 2, Length(Results[0]));
//kt //codex original -->             Results.Delete(0);
//kt //codex original -->           end;
//kt //codex original -->       end;
//kt //codex original -->     AnOrder := TOrder.Create;
//kt //codex original -->     SetOrderFields(AnOrder, x, y, z);
//kt //codex original -->     Dest.Add(AnOrder);
//kt //codex original -->   end;
//kt //codex original --> end;
procedure LoadOrders(Dest: TList; Filter, Groups: Integer); //kt //codex 11/27/26 -- begin mod --
var
  x, y, z: string;
  AnOrder: TOrder;
  BrokerResults: TStringList;
begin
  ClearOrders(Dest);
  if uDGroupMap = nil then begin  // to make sure broker not called while looping thru BrokerResults
    LoadDGroupMap;
  end;
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWORR GET', [Patient.DFN, Filter, Groups]);
    while BrokerResults.Count > 0 do begin
      x := BrokerResults[0];
      BrokerResults.Delete(0);
      if CharAt(x, 1) <> '~' then begin        // only happens if out of synch
        Continue;
      end;
      y := '';
      while (BrokerResults.Count > 0) and (CharAt(BrokerResults[0], 1) <> '~') and (CharAt(BrokerResults[0], 1) <> '|') do begin
        y := y + Copy(BrokerResults[0], 2, Length(BrokerResults[0])) + CRLF;
        BrokerResults.Delete(0);
      end;
      if Length(y) > 0 then begin  // take off last CRLF
        y := Copy(y, 1, Length(y) - 2);
      end;
      z := '';
      if (BrokerResults.Count > 0) and (BrokerResults[0] = '|') then begin
          BrokerResults.Delete(0);
          while (BrokerResults.Count > 0) and (CharAt(BrokerResults[0], 1) <> '~') and (CharAt(BrokerResults[0], 1) <> '|') do begin
              z := z + Copy(BrokerResults[0], 2, Length(BrokerResults[0]));
              BrokerResults.Delete(0);
            end;
        end;
      AnOrder := TOrder.Create;
      SetOrderFields(AnOrder, x, y, z);
      Dest.Add(AnOrder);
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure LoadOrdersAbbr(Dest: TList; AView: TOrderView; APtEvtID: string);
//kt //codex original --> //Filter, Specialty, Groups: Integer; var TextView: Integer;
//kt //codex original --> //  var CtxtTime: TFMDateTime);
//kt //codex original --> var
//kt //codex original -->   i: Integer;
//kt //codex original -->   AnOrder: TOrder;
//kt //codex original -->   FilterTS: string;
//kt //codex original -->   AlertedUserOnly: boolean;
//kt //codex original --> begin
//kt //codex original -->   ClearOrders(Dest);
//kt //codex original -->   if uDGroupMap = nil then LoadDGroupMap;  // to make sure broker not called while looping thru Results
//kt //codex original -->   FilterTS := IntToStr(AView.Filter) + U + IntToStr(AView.EventDelay.Specialty);
//kt //codex original -->   AlertedUserOnly := (Notifications.Active and (AView.Filter = 12));
//kt //codex original -->   CallV('ORWORR AGET', [Patient.DFN, FilterTS, AView.DGroup, AView.TimeFrom, AView.TimeThru, APtEvtID, AlertedUserOnly]);
//kt //codex original -->   if ((Piece(RPCBrokerV.Results[0], U, 1) = '0') or (Piece(RPCBrokerV.Results[0], U, 1) = '')) and (AView.Filter = 5) then      // if no expiring orders found display expired orders)
//kt //codex original -->   begin
//kt //codex original -->     CallV('ORWORR AGET', [Patient.DFN, '27^0', AView.DGroup, ExpiredOrdersStartDT, FMNow, APtEvtID]);
//kt //codex original -->     AView.ViewName := 'Recently Expired Orders (No Expiring Orders Found) -' + Piece(AView.ViewName, '-', 2);
//kt //codex original -->   end;
//kt //codex original -->   {if (Piece(RPCBrokerV.Results[0], U, 1) = '0') or (Piece(RPCBrokerV.Results[0], U, 1) = '') then      // if no orders found (0 element is count)
//kt //codex original -->   begin
//kt //codex original -->     AnOrder := TOrder.Create;
//kt //codex original -->     with AnOrder do
//kt //codex original -->     begin
//kt //codex original -->       ID := '0';
//kt //codex original -->       DGroup := 0;
//kt //codex original -->       OrderTime := FMNow;
//kt //codex original -->       Status := 97;
//kt //codex original -->       Text := 'No orders found.';
//kt //codex original -->       Retrieved := True;
//kt //codex original -->     end;
//kt //codex original -->     Dest.Add(AnOrder);
//kt //codex original -->     Exit;
//kt //codex original -->   end;}
//kt //codex original -->   AView.TextView := StrToIntDef(Piece(RPCBrokerV.Results[0], U, 2), 0);
//kt //codex original -->   AView.CtxtTime := MakeFMDateTime(Piece(RPCBrokerV.Results[0], U, 3));
//kt //codex original -->   with RPCBrokerV do for i := 1 to Results.Count - 1 do   // if orders found (skip 0 element)
//kt //codex original -->   begin
//kt //codex original -->     if (Piece(RPCBrokerV.Results[i], U, 1) = '0') or (Piece(RPCBrokerV.Results[i], U, 1) = '') then Continue;
//kt //codex original -->     if (DelimCount(Results[i],U) = 2) then Continue;
//kt //codex original -->     AnOrder := TOrder.Create;
//kt //codex original -->     with AnOrder do
//kt //codex original -->     begin
//kt //codex original -->       ID := Piece(Results[i], U, 1);
//kt //codex original -->       DGroup := StrToIntDef(Piece(Results[i], U, 2), 0);
//kt //codex original -->       OrderTime := MakeFMDateTime(Piece(Results[i], U, 3));
//kt //codex original -->       EventPtr  := Piece(Results[i],U,4);
//kt //codex original -->       EventName := Piece(Results[i],U,5);
//kt //codex original -->       DGroupSeq  := SeqOfDGroup(DGroup);
//kt //codex original -->     end;
//kt //codex original -->     Dest.Add(AnOrder);
//kt //codex original -->   end;
//kt //codex original --> end;
procedure LoadOrdersAbbr(Dest: TList; AView: TOrderView; APtEvtID: string); //kt //codex 11/27/26 -- begin mod --
//Filter, Specialty, Groups: Integer; var TextView: Integer;
//  var CtxtTime: TFMDateTime);
var
  i: Integer;
  AnOrder: TOrder;
  FilterTS: string;
  AlertedUserOnly: boolean;
  BrokerResults: TStringList;
begin
  ClearOrders(Dest);
  if uDGroupMap = nil then begin  // to make sure broker not called while looping thru BrokerResults
    LoadDGroupMap;
  end;
  FilterTS := IntToStr(AView.Filter) + U + IntToStr(AView.EventDelay.Specialty);
  AlertedUserOnly := (Notifications.Active and (AView.Filter = 12));
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWORR AGET', [Patient.DFN, FilterTS, AView.DGroup, AView.TimeFrom, AView.TimeThru, APtEvtID, AlertedUserOnly]);
    if ((Piece(BrokerResults[0], U, 1) = '0') or (Piece(BrokerResults[0], U, 1) = '')) and (AView.Filter = 5) then begin // if no expiring orders found display expired orders)
      tCallV(BrokerResults, 'ORWORR AGET', [Patient.DFN, '27^0', AView.DGroup, ExpiredOrdersStartDT, FMNow, APtEvtID]);
      AView.ViewName := 'Recently Expired Orders (No Expiring Orders Found) -' + Piece(AView.ViewName, '-', 2);
    end;
    {if (Piece(BrokerResults[0], U, 1) = '0') or (Piece(BrokerResults[0], U, 1) = '') then      // if no orders found (0 element is count)
    begin
      AnOrder := TOrder.Create;
      with AnOrder do
      begin
        ID := '0';
        DGroup := 0;
        OrderTime := FMNow;
        Status := 97;
        Text := 'No orders found.';
        Retrieved := True;
      end;
      Dest.Add(AnOrder);
      Exit;
    end;}
    AView.TextView := StrToIntDef(Piece(BrokerResults[0], U, 2), 0);
    AView.CtxtTime := MakeFMDateTime(Piece(BrokerResults[0], U, 3));
    for i := 1 to BrokerResults.Count - 1 do begin // skip the header
      if (Piece(BrokerResults[i], U, 1) = '0') or (Piece(BrokerResults[i], U, 1) = '') then begin
        Continue;
      end;
      if (DelimCount(BrokerResults[i],U) = 2) then begin
        Continue;
      end;
      AnOrder := TOrder.Create;
      with AnOrder do
      begin
        ID := Piece(BrokerResults[i], U, 1);
        DGroup := StrToIntDef(Piece(BrokerResults[i], U, 2), 0);
        OrderTime := MakeFMDateTime(Piece(BrokerResults[i], U, 3));
        EventPtr  := Piece(BrokerResults[i],U,4);
        EventName := Piece(BrokerResults[i],U,5);
        DGroupSeq  := SeqOfDGroup(DGroup);
      end;
      Dest.Add(AnOrder);
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure LoadOrdersAbbr(DestDC,DestRL: TList; AView: TOrderView; APtEvtID: string);
//kt //codex original --> var
//kt //codex original -->   i: Integer;
//kt //codex original -->   AnOrder: TOrder;
//kt //codex original -->   FilterTS: string;
//kt //codex original -->   DCStart: boolean;
//kt //codex original --> begin
//kt //codex original -->   DCStart := False;
//kt //codex original -->   if uDGroupMap = nil then LoadDGroupMap;
//kt //codex original -->   FilterTS := IntToStr(AView.Filter) + U + IntToStr(AView.EventDelay.Specialty);
//kt //codex original -->   CallV('ORWORR RGET', [Patient.DFN, FilterTS, AView.DGroup, AView.TimeFrom, AView.TimeThru, APtEvtID]);
//kt //codex original -->   if RPCBrokerV.Results[0] = '0' then   // if no orders found (0 element is count)
//kt //codex original -->   begin
//kt //codex original -->     AnOrder := TOrder.Create;
//kt //codex original -->     with AnOrder do
//kt //codex original -->     begin
//kt //codex original -->       ID := '0';
//kt //codex original -->       DGroup := 0;
//kt //codex original -->       OrderTime := FMNow;
//kt //codex original -->       Status := 97;
//kt //codex original -->       Text := 'No orders found.';
//kt //codex original -->       Retrieved := True;
//kt //codex original -->     end;
//kt //codex original -->     DestDC.Add(AnOrder);
//kt //codex original -->     Exit;
//kt //codex original -->   end;
//kt //codex original -->   AView.TextView := StrToIntDef(Piece(RPCBrokerV.Results[0], U, 2), 0);
//kt //codex original -->   AView.CtxtTime := MakeFMDateTime(Piece(RPCBrokerV.Results[0], U, 3));
//kt //codex original -->   with RPCBrokerV do for i := 1 to Results.Count - 1 do   // if orders found (skip 0 element)
//kt //codex original -->   begin
//kt //codex original -->     if AnsiCompareText('DC START', Results[i]) = 0 then
//kt //codex original -->     begin
//kt //codex original -->       DCStart := True;
//kt //codex original -->       Continue;
//kt //codex original -->     end;
//kt //codex original -->     AnOrder := TOrder.Create;
//kt //codex original -->     with AnOrder do
//kt //codex original -->     begin
//kt //codex original -->       ID := Piece(Results[i], U, 1);
//kt //codex original -->       DGroup := StrToIntDef(Piece(Results[i], U, 2), 0);
//kt //codex original -->       OrderTime := MakeFMDateTime(Piece(Results[i], U, 3));
//kt //codex original -->       EventPtr  := Piece(Results[i],U,4);
//kt //codex original -->       EventName := Piece(Results[i],U,5);
//kt //codex original -->       DGroupSeq  := SeqOfDGroup(DGroup);
//kt //codex original -->     end;
//kt //codex original -->     if DCStart then
//kt //codex original -->       DestDC.Add(AnOrder)
//kt //codex original -->     else
//kt //codex original -->       DestRL.Add(AnOrder);
//kt //codex original -->   end;
//kt //codex original --> end;
procedure LoadOrdersAbbr(DestDC,DestRL: TList; AView: TOrderView; APtEvtID: string); //kt //codex 11/27/26 -- begin mod --
var
  i: Integer;
  AnOrder: TOrder;
  FilterTS: string;
  DCStart: boolean;
  BrokerResults: TStringList;
begin
  DCStart := False;
  if uDGroupMap = nil then begin
    LoadDGroupMap;
  end;
  FilterTS := IntToStr(AView.Filter) + U + IntToStr(AView.EventDelay.Specialty);
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWORR RGET', [Patient.DFN, FilterTS, AView.DGroup, AView.TimeFrom, AView.TimeThru, APtEvtID]);
    if BrokerResults[0] = '0' then begin // if no orders found (0 element is count)
      AnOrder := TOrder.Create;
      with AnOrder do
      begin
        ID := '0';
        DGroup := 0;
        OrderTime := FMNow;
        Status := 97;
        Text := 'No orders found.';
        Retrieved := True;
      end;
      DestDC.Add(AnOrder);
      Exit;
    end;
    AView.TextView := StrToIntDef(Piece(BrokerResults[0], U, 2), 0);
    AView.CtxtTime := MakeFMDateTime(Piece(BrokerResults[0], U, 3));
    for i := 1 to BrokerResults.Count - 1 do begin // skip the header
      if AnsiCompareText('DC START', BrokerResults[i]) = 0 then begin
        DCStart := True;
        Continue;
      end;
      AnOrder := TOrder.Create;
      with AnOrder do
      begin
        ID := Piece(BrokerResults[i], U, 1);
        DGroup := StrToIntDef(Piece(BrokerResults[i], U, 2), 0);
        OrderTime := MakeFMDateTime(Piece(BrokerResults[i], U, 3));
        EventPtr  := Piece(BrokerResults[i],U,4);
        EventName := Piece(BrokerResults[i],U,5);
        DGroupSeq  := SeqOfDGroup(DGroup);
      end;
      if DCStart then begin
        DestDC.Add(AnOrder);
      end else begin
        DestRL.Add(AnOrder);
      end;
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure LoadOrderSheets(Dest: TStrings);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('ORWOR SHEETS', [Patient.DFN]);
  //kt //codex original --> MixedCaseByPiece(RPCBrokerV.Results, U, 2);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWOR SHEETS', [Patient.DFN]);
    MixedCaseByPiece(BrokerResults, U, 2);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
 end;

procedure LoadOrderSheetsED(Dest: TStrings);
var
  i: integer;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('OREVNTX PAT', [Patient.DFN]);
  //kt //codex original -->   MixedCaseByPiece(RPCBrokerV.Results, U, 2);
  //kt //codex original -->   Dest.Add('C;O^Current View');
  //kt //codex original -->   if RPCBrokerV.Results.Count > 1 then
  //kt //codex original -->   begin
  //kt //codex original -->     RPCBrokerV.Results.Delete(0);
  //kt //codex original -->     for i := 0 to RPCbrokerV.Results.Count - 1 do
  //kt //codex original -->       RPCBrokerV.Results[i] := RPCBrokerV.Results[i] + ' Orders';
  //kt //codex original -->     FastAddStrings(RPCBrokerV.Results, Dest);
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'OREVNTX PAT', [Patient.DFN]);
    MixedCaseByPiece(BrokerResults, U, 2);
    Dest.Add('C;O^Current View');
    if BrokerResults.Count > 1 then
    begin
      BrokerResults.Delete(0);
      for i := 0 to BrokerResults.Count - 1 do
        BrokerResults[i] := BrokerResults[i] + ' Orders';
      FastAddStrings(BrokerResults, Dest);
    end;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure LoadOrderViewDefault(AView: TOrderView);
var
  x: string;
begin
  x := sCallV('ORWOR VWGET', [nil]);
  with AView do
  begin
    Changed   := False;
    DGroup    := StrToIntDef(Piece(x, ';', 4), 0);
    Filter    := StrToIntDef(Piece(x, ';', 3), 0);
    InvChrono := Piece(x, ';', 6) = 'R';
    ByService := Piece(x, ';', 7) = '1';
    TimeFrom  := StrToFloat(Piece(x, ';', 1));
    TimeThru  := StrToFloat(Piece(x, ';', 2));
    CtxtTime  := 0;
    TextView  := 0;
    ViewName  := Piece(x, ';', 8);
    EventDelay.EventType := 'C';
    EventDelay.Specialty := 0;
    EventDelay.Effective := 0;
  end;
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure LoadUnsignedOrders(IDList, HaveList: TStrings);
//kt //codex original --> var
//kt //codex original -->   i: Integer;
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'ORWOR UNSIGN';
//kt //codex original -->     Param[0].PType := literal;
//kt //codex original -->     Param[0].Value := Patient.DFN;
//kt //codex original -->     Param[1].PType := list;
//kt //codex original -->     Param[1].Mult['0'] := '';  // (to prevent broker from hanging if empty list)
//kt //codex original -->     for i := 0 to Pred(HaveList.Count) do Param[1].Mult['"' + HaveList[i] + '"'] := '';
//kt //codex original -->     CallBroker;
//kt //codex original -->     FastAssign(RPCBrokerV.Results,IDList);
//kt //codex original -->   end;
//kt //codex original --> end;
procedure LoadUnsignedOrders(IDList, HaveList: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  i: Integer;
  RPCParam: TParamRecord;
begin
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    RPCParam.Mult['0'] := ''; // The broker expects a list entry even when HaveList is empty.
    for i := 0 to HaveList.Count - 1 do begin
      RPCParam.Mult['"' + HaveList[i] + '"'] := '';
    end;
    tCallV(IDList, 'ORWOR UNSIGN', [Patient.DFN, RPCParam]);
  finally
    RPCParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure RetrieveOrderFields(OrderList: TList; ATextView: Integer; ACtxtTime: TFMDateTime);
//kt //codex original --> var
//kt //codex original -->   i, OrderIndex: Integer;
//kt //codex original -->   x, y, z: string;
//kt //codex original -->   AnOrder: TOrder;
//kt //codex original -->   IDList: TStringList;
//kt //codex original --> begin
//kt //codex original -->   IDList := TStringList.Create;
//kt //codex original -->   try
//kt //codex original -->     with OrderList do for i := 0 to Count - 1 do IDList.Add(TOrder(Items[i]).ID);
//kt //codex original -->     CallV('ORWORR GET4LST', [ATextView, ACtxtTime, IDList]);
//kt //codex original -->   finally
//kt //codex original -->     IDList.Free;
//kt //codex original -->   end;
//kt //codex original -->   OrderIndex := -1;
//kt //codex original -->   with RPCBrokerV do while Results.Count > 0 do
//kt //codex original -->   begin
//kt //codex original -->     Inc(OrderIndex);
//kt //codex original -->     if (OrderIndex >= OrderList.Count) then
//kt //codex original -->     begin
//kt //codex original -->       Results.Delete(0);
//kt //codex original -->       Continue;
//kt //codex original -->     end;
//kt //codex original -->     AnOrder := TOrder(OrderList.Items[OrderIndex]);
//kt //codex original -->     x := Results[0];
//kt //codex original -->     Results.Delete(0);
//kt //codex original -->     if CharAt(x, 1) <> '~' then Continue;                  // only happens if out of synch
//kt //codex original -->     if Piece(x, U, 1) <> '~' + AnOrder.ID then Continue;   // only happens if out of synch
//kt //codex original -->     y := '';
//kt //codex original -->     while (Results.Count > 0) and (CharAt(Results[0], 1) <> '~') and (CharAt(Results[0], 1) <> '|') do
//kt //codex original -->     begin
//kt //codex original -->       y := y + Copy(Results[0], 2, Length(Results[0])) + CRLF;
//kt //codex original -->       Results.Delete(0);
//kt //codex original -->     end;
//kt //codex original -->     if Length(y) > 0 then y := Copy(y, 1, Length(y) - 2);  // take off last CRLF
//kt //codex original -->     z := '';
//kt //codex original -->     if (Results.Count > 0) and (Results[0] = '|') then
//kt //codex original -->       begin
//kt //codex original -->         Results.Delete(0);
//kt //codex original -->         while (Results.Count > 0) and (CharAt(Results[0], 1) <> '~') and (CharAt(Results[0], 1) <> '|') do
//kt //codex original -->           begin
//kt //codex original -->             z := z + Copy(Results[0], 2, Length(Results[0]));
//kt //codex original -->             Results.Delete(0);
//kt //codex original -->           end;
//kt //codex original -->       end;
//kt //codex original -->     SetOrderFields(AnOrder, x, y, z);
//kt //codex original -->   end;
//kt //codex original --> end;
procedure RetrieveOrderFields(OrderList: TList; ATextView: Integer; ACtxtTime: TFMDateTime); //kt //codex 11/27/26 -- begin mod --
var
  i, OrderIndex: Integer;
  x, y, z: string;
  AnOrder: TOrder;
  IDList: TStringList;
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    IDList := TStringList.Create;
    try
      for i := 0 to OrderList.Count - 1 do begin
        IDList.Add(TOrder(OrderList.Items[i]).ID);
      end;
      tCallV(BrokerResults, 'ORWORR GET4LST', [ATextView, ACtxtTime, IDList]);
    finally
      IDList.Free;
    end;
    OrderIndex := -1;
    while BrokerResults.Count > 0 do begin
      Inc(OrderIndex);
      if (OrderIndex >= OrderList.Count) then begin
        BrokerResults.Delete(0);
        Continue;
      end;
      AnOrder := TOrder(OrderList.Items[OrderIndex]);
      x := BrokerResults[0];
      BrokerResults.Delete(0);
      if CharAt(x, 1) <> '~' then begin                  // only happens if out of synch
        Continue;
      end;
      if Piece(x, U, 1) <> '~' + AnOrder.ID then begin   // only happens if out of synch
        Continue;
      end;
      y := '';
      while (BrokerResults.Count > 0) and (CharAt(BrokerResults[0], 1) <> '~') and (CharAt(BrokerResults[0], 1) <> '|') do begin
        y := y + Copy(BrokerResults[0], 2, Length(BrokerResults[0])) + CRLF;
        BrokerResults.Delete(0);
      end;
      if Length(y) > 0 then begin  // take off last CRLF
        y := Copy(y, 1, Length(y) - 2);
      end;
      z := '';
      if (BrokerResults.Count > 0) and (BrokerResults[0] = '|') then begin
          BrokerResults.Delete(0);
          while (BrokerResults.Count > 0) and (CharAt(BrokerResults[0], 1) <> '~') and (CharAt(BrokerResults[0], 1) <> '|') do begin
              z := z + Copy(BrokerResults[0], 2, Length(BrokerResults[0]));
              BrokerResults.Delete(0);
            end;
        end;
      SetOrderFields(AnOrder, x, y, z);
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure SaveOrderViewDefault(AView: TOrderView);
var
  x: string;
begin
  with AView do
  begin
    x := MakeRelativeDateTime(TimeFrom) + ';' +            // 1
         MakeRelativeDateTime(TimeThru) + ';' +            // 2
         IntToStr(Filter)               + ';' +            // 3
         IntToStr(DGroup)               + ';;';            // 4, skip 5
    if InvChrono then x := x + 'R;' else x := x + 'F;';    // 6
    if ByService then x := x + '1'  else x := x + '0';     // 7
    CallV('ORWOR VWSET', [x]);
  end;
end;

{ MOVE THESE FUNCTIONS INTO UORDERS??? }

{ < 0 if Item1 is less and Item2, 0 if they are equal and > 0 if Item1 is greater than Item2 }
function InverseByGroup(Item1, Item2: Pointer): Integer;
var
  Order1, Order2: TOrder;
  DSeq1, DSeq2, IFN1, IFN2: Integer;
begin
  Order1 := TOrder(Item1);
  Order2 := TOrder(Item2);
  if ( (Piece(Order1.ID, ';', 2) = '1') and (Changes.Exist(CH_ORD, Order1.ID)) )
    and ( StrToIntDef(Order1.EventPtr,0) = 0 ) then
      DSeq1 := 0
    else DSeq1 := Order1.DGroupSeq;
  if ((Piece(Order2.ID, ';', 2) = '1') and (Changes.Exist(CH_ORD, Order2.ID)))
    and ( StrToIntDef(Order1.EventPtr,0) = 0 ) then
      DSeq2 := 0
    else DSeq2 := Order2.DGroupSeq;
  if DSeq1 = DSeq2 then
  begin
    if Order1.OrderTime > Order2.OrderTime then Result := -1
    else if Order1.OrderTime < Order2.OrderTime then Result := 1
    else Result := 0;
    if Result = 0 then
    begin
      IFN1 := StrToIntDef(Piece(Order1.ID, ';', 1), 0);
      IFN2 := StrToIntDef(Piece(Order2.ID, ';', 1), 0);
      if IFN1 < IFN2 then Result := -1;
      if IFN1 > IFN2 then Result := 1;
    end;
  end
  else if DSeq1 < DSeq2 then Result := -1
  else Result := 1;
end;

function ForwardByGroup(Item1, Item2: Pointer): Integer;
var
  Order1, Order2: TOrder;
  DSeq1, DSeq2, IFN1, IFN2: Integer;
begin
  Order1 := TOrder(Item1);
  Order2 := TOrder(Item2);
  if (Piece(Order1.ID, ';', 2) = '1') and (Changes.Exist(CH_ORD, Order1.ID))
    then DSeq1 := 0
    else DSeq1 := Order1.DGroupSeq;
  if (Piece(Order2.ID, ';', 2) = '1') and (Changes.Exist(CH_ORD, Order2.ID))
    then DSeq2 := 0
    else DSeq2 := Order2.DGroupSeq;
  if DSeq1 = DSeq2 then
  begin
    if Order1.OrderTime < Order2.OrderTime then Result := -1
    else if Order1.OrderTime > Order2.OrderTime then Result := 1
    else Result := 0;
    if Result = 0 then
    begin
      IFN1 := StrToIntDef(Piece(Order1.ID, ';', 1), 0);
      IFN2 := StrToIntDef(Piece(Order2.ID, ';', 1), 0);
      if IFN1 < IFN2 then Result := -1;
      if IFN1 > IFN2 then Result := 1;
    end;
  end
  else if DSeq1 < DSeq2 then Result := -1
  else Result := 1;
end;

function InverseChrono(Item1, Item2: Pointer): Integer;
var
  Order1, Order2: TOrder;
  IFN1, IFN2: Integer;
begin
  Order1 := TOrder(Item1);
  Order2 := TOrder(Item2);
  if Order1.OrderTime > Order2.OrderTime then Result := -1
  else if Order1.OrderTime < Order2.OrderTime then Result := 1
  else Result := 0;
  if Result = 0 then
  begin
    IFN1 := StrToIntDef(Piece(Order1.ID, ';', 1), 0);
    IFN2 := StrToIntDef(Piece(Order2.ID, ';', 1), 0);
    if IFN1 < IFN2 then Result := -1;
    if IFN1 > IFN2 then Result := 1;
  end;
end;

function ForwardChrono(Item1, Item2: Pointer): Integer;
var
  Order1, Order2: TOrder;
  IFN1, IFN2: Integer;
begin
  Order1 := TOrder(Item1);
  Order2 := TOrder(Item2);
  if Order1.OrderTime < Order2.OrderTime then Result := -1
  else if Order1.OrderTime > Order2.OrderTime then Result := 1
  else Result := 0;
  if Result = 0 then
  begin
    IFN1 := StrToIntDef(Piece(Order1.ID, ';', 1), 0);
    IFN2 := StrToIntDef(Piece(Order2.ID, ';', 1), 0);
    if IFN1 < IFN2 then Result := -1;
    if IFN1 > IFN2 then Result := 1;
  end;
end;

procedure SortOrders(AList: TList; ByGroup, InvChron: Boolean);
begin
  if ByGroup then
  begin
    if InvChron then AList.Sort(InverseByGroup) else AList.Sort(ForwardByGroup);
  end else
  begin
    if InvChron then AList.Sort(InverseChrono)  else AList.Sort(ForwardChrono);
  end;
end;

function DGroupAll: Integer;
var
  x: string;
begin
  if uDGroupAll = 0 then
  begin
    x := sCallV('ORWORDG IEN', ['ALL']);
    uDGroupAll := StrToIntDef(x, 1);
  end;
  Result := uDGroupAll;
end;

function DGroupIEN(AName: string): Integer;
begin
  Result := StrToIntDef(sCallV('ORWORDG IEN', [AName]), 0);
end;

procedure ListDGroupAll(Dest: TStrings);
begin
  //kt //codex original --> CallV('ORWORDG ALLTREE', [nil]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORWORDG ALLTREE', [nil]); //kt //codex 11/27/26
end;

procedure ListSpecialties(Dest: TStrings);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('ORWOR TSALL', [nil]);
  //kt //codex original --> MixedCaseList(RPCBrokerV.Results);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWOR TSALL', [nil]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListSpecialtiesED(AType: Char; Dest: TStrings);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original -->   i :integer;
//kt //codex original -->   Currloc: integer;
//kt //codex original -->   admitEvts: TStringList;
//kt //codex original -->   otherEvts: TStringList;
//kt //codex original -->   commonList: TStringList;
//kt //codex original -->   IsObservation: boolean;
//kt //codex original --> begin
//kt //codex original -->   if Encounter <> nil then
//kt //codex original -->     Currloc := Encounter.Location
//kt //codex original -->   else
//kt //codex original -->     Currloc := 0;
//kt //codex original -->   IsObservation := (Piece(GetCurrentSpec(Patient.DFN), U, 3) = '1');
//kt //codex original -->   commonList := TStringList.Create;
//kt //codex original -->   CallV('OREVNTX1 CMEVTS',[Currloc]);
//kt //codex original -->   //MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   if RPCBrokerV.Results.Count > 0 then with RPCBrokerV do for i := 0 to Results.Count - 1 do
//kt //codex original -->   begin
//kt //codex original -->     if AType = 'D' then
//kt //codex original -->     begin
//kt //codex original -->       if AType = Piece(Results[i],'^',3) then
//kt //codex original -->         commonList.Add(Results[i]);
//kt //codex original -->     end
//kt //codex original -->     else if AType = 'A' then
//kt //codex original -->     begin
//kt //codex original -->       if (Piece(Results[i],'^',3) = 'T') or (Piece(Results[i],'^',3) = 'D') then
//kt //codex original -->         Continue;
//kt //codex original -->       commonList.Add(Results[i]);
//kt //codex original -->     end
//kt //codex original -->     else if IsObservation then
//kt //codex original -->     begin
//kt //codex original -->       if (Piece(Results[i],'^',3) = 'T') then
//kt //codex original -->         Continue;
//kt //codex original -->       commonList.Add(Results[i]);
//kt //codex original -->     end
//kt //codex original -->     else
//kt //codex original -->     begin
//kt //codex original -->      if Length(Results[i])> 0 then
//kt //codex original -->       commonList.Add(Results[i]);
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original -->   if commonList.Count > 0 then
//kt //codex original -->   begin
//kt //codex original -->     FastAddStrings(TStrings(commonList), Dest);
//kt //codex original -->     Dest.Add('^^^^^^^^___________________________________________________________________________________________');
//kt //codex original -->     Dest.Add(LLS_SPACE);
//kt //codex original -->   end;
//kt //codex original -->   if AType = #0 then
//kt //codex original -->   begin
//kt //codex original -->     admitEvts := TStringList.Create;
//kt //codex original -->     otherEvts := TSTringList.Create;
//kt //codex original -->     CallV('OREVNTX ACTIVE',['A']);
//kt //codex original -->     //MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->     if RPCBrokerV.Results.Count > 0 then
//kt //codex original -->     begin
//kt //codex original -->       RPCBrokerV.Results.Delete(0);
//kt //codex original -->       FastAddStrings(RPCBrokerV.Results, admitEvts);
//kt //codex original -->     end;
//kt //codex original -->     if IsObservation then
//kt //codex original -->       CallV('OREVNTX ACTIVE',['O^M^D'])
//kt //codex original -->     else
//kt //codex original -->       CallV('OREVNTX ACTIVE',['T^O^M^D']);
//kt //codex original -->     //MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->     if RPCBrokerV.Results.Count > 0 then
//kt //codex original -->     begin
//kt //codex original -->       RPCBrokerV.Results.Delete(0);
//kt //codex original -->       FastAddStrings(RPCBrokerV.Results, otherEvts);
//kt //codex original -->     end;
//kt //codex original -->     FastAddStrings(TStrings(otherEvts), Dest);
//kt //codex original -->     Dest.Add('^^^^^^^^_____________________________________________________________________________________________');
//kt //codex original -->     Dest.Add(LLS_SPACE);
//kt //codex original -->     FastAddStrings(TStrings(admitEvts), Dest);
//kt //codex original -->     admitEvts.Free;
//kt //codex original -->     otherEvts.Free;
//kt //codex original -->   end
//kt //codex original -->   else if AType = 'A' then
//kt //codex original -->   begin
//kt //codex original -->     CallV('OREVNTX ACTIVE',['A^O^M']);
//kt //codex original -->     //MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->     if RPCBrokerV.Results.Count > 0 then
//kt //codex original -->       RPCBrokerV.Results.Delete(0);
//kt //codex original -->     FastAddStrings(RPCBrokerV.Results, Dest);
//kt //codex original -->   end
//kt //codex original -->   else
//kt //codex original -->   begin
//kt //codex original -->     CallV('OREVNTX ACTIVE',[AType]);
//kt //codex original -->     //MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->     if RPCBrokerV.Results.Count > 0 then
//kt //codex original -->       RPCBrokerV.Results.Delete(0);
//kt //codex original -->     FastAddStrings(RPCBrokerV.Results, Dest);
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  i, CurrLoc: Integer;
  AdmitEvents, CommonEvents, BrokerResults: TStringList;
  EventType: string;
  IsObservation: Boolean;
begin
  CurrLoc := 0;
  if Encounter <> nil then begin
    CurrLoc := Encounter.Location;
  end;
  IsObservation := Piece(GetCurrentSpec(Patient.DFN), U, 3) = '1';
  BrokerResults := TStringList.Create;
  CommonEvents := nil;
  AdmitEvents := nil;
  try
    CommonEvents := TStringList.Create;
    tCallV(BrokerResults, 'OREVNTX1 CMEVTS', [CurrLoc]);
    for i := 0 to BrokerResults.Count - 1 do begin
      EventType := Piece(BrokerResults[i], U, 3);
      if AType = 'D' then begin
        if EventType <> 'D' then begin
          Continue;
        end;
      end else if AType = 'A' then begin
        if (EventType = 'T') or (EventType = 'D') then begin
          Continue;
        end;
      end else if IsObservation then begin
        if EventType = 'T' then begin
          Continue;
        end;
      end else if BrokerResults[i] = '' then begin
        Continue;
      end;
      CommonEvents.Add(BrokerResults[i]);
    end;
    if CommonEvents.Count > 0 then begin
      FastAddStrings(CommonEvents, Dest);
      Dest.Add('^^^^^^^^___________________________________________________________________________________________');
      Dest.Add(LLS_SPACE);
    end;

    if AType = #0 then begin
      AdmitEvents := TStringList.Create;
      tCallV(AdmitEvents, 'OREVNTX ACTIVE', ['A']);
      if AdmitEvents.Count > 0 then begin
        AdmitEvents.Delete(0);
      end;
      if IsObservation then begin
        tCallV(BrokerResults, 'OREVNTX ACTIVE', ['O^M^D']);
      end else begin
        tCallV(BrokerResults, 'OREVNTX ACTIVE', ['T^O^M^D']);
      end;
    end else if AType = 'A' then begin
      tCallV(BrokerResults, 'OREVNTX ACTIVE', ['A^O^M']);
    end else begin
      tCallV(BrokerResults, 'OREVNTX ACTIVE', [AType]);
    end;
    if BrokerResults.Count > 0 then begin
      BrokerResults.Delete(0);
    end;
    FastAddStrings(BrokerResults, Dest);
    if AType = #0 then begin
      Dest.Add('^^^^^^^^_____________________________________________________________________________________________');
      Dest.Add(LLS_SPACE);
      FastAddStrings(AdmitEvents, Dest);
    end;
  finally
    AdmitEvents.Free;
    CommonEvents.Free;
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure ListOrderFilters(Dest: TStrings);
begin
  //kt //codex original --> CallV('ORWORDG REVSTS', [nil]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORWORDG REVSTS', [nil]); //kt //codex 11/27/26
end;


procedure ListOrderFiltersAll(Dest: TStrings);
begin
  //kt //codex original --> CallV('ORWORDG REVSTS', [nil]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORWORDG REVSTS', [nil]); //kt //codex 11/27/26
end;

{ Write Orders }

procedure BuildResponses(var ResolvedDialog: TOrderDialogResolved; const KeyVars: string;
  AnEvent: TOrderDelayEvent; ForIMO: boolean);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> const
//kt //codex original -->   BoolChars: array[Boolean] of Char = ('0', '1');
//kt //codex original -->   RESERVED_PIECE = '';
//kt //codex original --> var
//kt //codex original -->   DelayEvent, x, TheOrder: string;
//kt //codex original -->   Idx, tmpOrderGroup, PickupIdx, ForIMOResponses: integer;
//kt //codex original -->   IfUDGrp: Boolean;
//kt //codex original -->   IfUDGrpForQO: Boolean;
//kt //codex original -->   temp: string;
//kt //codex original --> begin
//kt //codex original -->   ForIMOResponses := 0;
//kt //codex original -->   tmpOrderGroup := 0;
//kt //codex original -->   temp := '';
//kt //codex original -->   if ForIMO then ForIMOResponses := 1;
//kt //codex original -->   PickupIdx := 0;
//kt //codex original -->   IfUDGrp := False;
//kt //codex original -->   TheOrder := ResolvedDialog.InputID;
//kt //codex original -->   IfUDGrpForQO := CheckQOGroup(TheOrder);
//kt //codex original -->   //kt //codex original --> if (CharAt(TheOrder,1) in ['C','T']) then
//kt //codex original -->   if CharInSet(CharAt(TheOrder,1), ['C','T']) then //kt //codex 8/30/26
//kt //codex original -->   begin
//kt //codex original -->     Delete(TheOrder,1,1);
//kt //codex original -->     tmpOrderGroup := CheckOrderGroup(TheOrder);
//kt //codex original -->     if tmpOrderGroup = 1 then IfUDGrp := True else IfUDGrp := False;
//kt //codex original -->   end;
//kt //codex original -->   //kt //codex original --> if (not IfUDGrp) and (AnEvent.EventType in ['A','T']) then
//kt //codex original -->   if (not IfUDGrp) and CharInSet(AnEvent.EventType, ['A','T']) then //kt //codex 8/30/26
//kt //codex original -->     IfUDGrp := True;
//kt //codex original -->   //FLDS=DFN^LOC^ORNP^INPT^SEX^AGE^EVENT^SC%^^^Key Variables
//kt //codex original -->   if (Patient.Inpatient = true) and (tmpOrderGroup = 2) then temp := '0';
//kt //codex original -->   if temp <> '0' then temp := BoolChars[Patient.Inpatient];
//kt //codex original -->   with AnEvent do
//kt //codex original -->   begin
//kt //codex original -->     if isNewEvent then
//kt //codex original -->       DelayEvent := '0;'+ EventType + ';' + IntToStr(Specialty) + ';' + FloatToStr(Effective)
//kt //codex original -->     else
//kt //codex original -->       DelayEvent := IntToStr(AnEvent.PtEventIFN) + ';' + EventType + ';' + IntToStr(Specialty) + ';' + FloatToStr(Effective);
//kt //codex original -->   end;
//kt //codex original -->   x := Patient.DFN                  + U +   // 1
//kt //codex original -->        IntToStr(Encounter.Location) + U +   // 2
//kt //codex original -->        IntToStr(Encounter.Provider) + U +   // 3
//kt //codex original -->        BoolChars[Patient.Inpatient] + U +   // 4
//kt //codex original -->        Patient.Sex                  + U +   // 5
//kt //codex original -->        IntToStr(Patient.Age)        + U +   // 6
//kt //codex original -->        DelayEvent                   + U +   // 7 (for OREVENT)
//kt //codex original -->        IntToStr(Patient.SCPercent)  + U +   // 8
//kt //codex original -->        RESERVED_PIECE               + U +   // 9
//kt //codex original -->        RESERVED_PIECE               + U +   // 10
//kt //codex original -->        KeyVars;
//kt //codex original -->   CallV('ORWDXM1 BLDQRSP', [ResolvedDialog.InputID, x, ForIMOResponses, Encounter.Location]);
//kt //codex original -->   // LST(0)=QuickLevel^ResponseID(ORIT;$H)^Dialog^Type^FormID^DGrp
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     x := Results[0];
//kt //codex original -->     with ResolvedDialog do
//kt //codex original -->     begin
//kt //codex original -->       QuickLevel   := StrToIntDef(Piece(x, U, 1), 0);
//kt //codex original -->       ResponseID   := Piece(x, U, 2);
//kt //codex original -->       DialogIEN    := StrToIntDef(Piece(x, U, 3), 0);
//kt //codex original -->       DialogType   := CharAt(Piece(x, U, 4), 1);
//kt //codex original -->       FormID       := StrToIntDef(Piece(x, U, 5), 0);
//kt //codex original -->       DisplayGroup := StrToIntDef(Piece(x, U, 6), 0);
//kt //codex original -->       QOKeyVars    := Pieces(x, U, 7, 7 + MAX_KEYVARS);
//kt //codex original -->       Results.Delete(0);
//kt //codex original -->       if Results.Count > 0 then
//kt //codex original -->       begin
//kt //codex original -->         if (IfUDGrp) or (IfUDGrpForQO) then
//kt //codex original -->         begin
//kt //codex original -->           for Idx := 0 to Results.Count - 1 do
//kt //codex original -->           begin
//kt //codex original -->             if(Pos('PICK UP',UpperCase(Results[idx])) > 0) or (Pos('PICK-UP',UpperCase(Results[idx])) > 0) then
//kt //codex original -->             begin
//kt //codex original -->               PickupIdx := Idx;
//kt //codex original -->               Break;
//kt //codex original -->             end;
//kt //codex original -->           end;
//kt //codex original -->         end;
//kt //codex original -->         if PickupIdx > 0 then
//kt //codex original -->           Results.Delete(PickupIdx);
//kt //codex original -->         SetString(ShowText, Results.GetText, StrLen(Results.GetText));
//kt //codex original -->       end;
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original --> end;
const //kt //codex 11/27/26 -- begin mod --
  BoolChars: array[Boolean] of Char = ('0', '1');
  RESERVED_PIECE = '';
var
  DelayEvent, x, TheOrder: string;
  Idx, tmpOrderGroup, PickupIdx, ForIMOResponses: integer;
  IfUDGrp: Boolean;
  IfUDGrpForQO: Boolean;
  temp: string;
  BrokerResults: TStringList;
begin
  ForIMOResponses := 0;
  tmpOrderGroup := 0;
  temp := '';
  if ForIMO then ForIMOResponses := 1;
  PickupIdx := 0;
  IfUDGrp := False;
  TheOrder := ResolvedDialog.InputID;
  IfUDGrpForQO := CheckQOGroup(TheOrder);
  //kt //codex original --> if (CharAt(TheOrder,1) in ['C','T']) then
  if CharInSet(CharAt(TheOrder,1), ['C','T']) then //kt //codex 8/30/26
  begin
    Delete(TheOrder,1,1);
    tmpOrderGroup := CheckOrderGroup(TheOrder);
    if tmpOrderGroup = 1 then IfUDGrp := True else IfUDGrp := False;
  end;
  //kt //codex original --> if (not IfUDGrp) and (AnEvent.EventType in ['A','T']) then
  if (not IfUDGrp) and CharInSet(AnEvent.EventType, ['A','T']) then //kt //codex 8/30/26
    IfUDGrp := True;
  //FLDS=DFN^LOC^ORNP^INPT^SEX^AGE^EVENT^SC%^^^Key Variables
  if (Patient.Inpatient = true) and (tmpOrderGroup = 2) then temp := '0';
  if temp <> '0' then temp := BoolChars[Patient.Inpatient];
  with AnEvent do
  begin
    if isNewEvent then
      DelayEvent := '0;'+ EventType + ';' + IntToStr(Specialty) + ';' + FloatToStr(Effective)
    else
      DelayEvent := IntToStr(AnEvent.PtEventIFN) + ';' + EventType + ';' + IntToStr(Specialty) + ';' + FloatToStr(Effective);
  end;
  x := Patient.DFN                  + U +   // 1
       IntToStr(Encounter.Location) + U +   // 2
       IntToStr(Encounter.Provider) + U +   // 3
       BoolChars[Patient.Inpatient] + U +   // 4
       Patient.Sex                  + U +   // 5
       IntToStr(Patient.Age)        + U +   // 6
       DelayEvent                   + U +   // 7 (for OREVENT)
       IntToStr(Patient.SCPercent)  + U +   // 8
       RESERVED_PIECE               + U +   // 9
       RESERVED_PIECE               + U +   // 10
       KeyVars;
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWDXM1 BLDQRSP', [ResolvedDialog.InputID, x, ForIMOResponses, Encounter.Location]);
    // LST(0)=QuickLevel^ResponseID(ORIT;$H)^Dialog^Type^FormID^DGrp
    x := BrokerResults[0];
    with ResolvedDialog do begin
      QuickLevel   := StrToIntDef(Piece(x, U, 1), 0);
      ResponseID   := Piece(x, U, 2);
      DialogIEN    := StrToIntDef(Piece(x, U, 3), 0);
      DialogType   := CharAt(Piece(x, U, 4), 1);
      FormID       := StrToIntDef(Piece(x, U, 5), 0);
      DisplayGroup := StrToIntDef(Piece(x, U, 6), 0);
      QOKeyVars    := Pieces(x, U, 7, 7 + MAX_KEYVARS);
      BrokerResults.Delete(0);
      if BrokerResults.Count > 0 then begin
        if IfUDGrp or IfUDGrpForQO then begin
          for Idx := 0 to BrokerResults.Count - 1 do begin
            if (Pos('PICK UP', UpperCase(BrokerResults[Idx])) > 0) or
               (Pos('PICK-UP', UpperCase(BrokerResults[Idx])) > 0) then begin
              PickupIdx := Idx;
              Break;
            end;
          end;
        end;
        if PickupIdx > 0 then begin
          BrokerResults.Delete(PickupIdx);
        end;
        ShowText := BrokerResults.Text;
      end;
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure ClearOrderRecall;
begin
  CallV('ORWDXM2 CLRRCL', [nil]);
end;

function CommonLocationForOrders(OrderList: TStringList): Integer;
begin
  Result := StrToIntDef(sCallV('ORWD1 COMLOC', [OrderList]), 0);
end;

function FormIDForDialog(IEN: Integer): Integer;
begin
  Result := StrToIntDef(sCallV('ORWDXM FORMID', [IEN]), 0);
end;

function DlgIENForName(DlgName: string): Integer;
begin
  Result := StrToIntDef(sCallV('OREVNTX1 DLGIEN',[DlgName]),0);
end;

procedure LoadOrderMenu(AnOrderMenu: TOrderMenu; AMenuIEN: Integer);
var
  OrderMenuItem: TOrderMenuItem;
  i: Integer;
  OrderTitle: String;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWDXM MENU', [AMenuIEN]);
  //kt //codex original -->   with RPCBrokerV do if Results.Count > 0 then
  //kt //codex original -->   begin
  //kt //codex original -->     // Results[0] = Name^Cols^PathSwitch^^^LRFZX^LRFSAMP^LRFSPEC^LRFDATE^LRFURG^LRFSCH^PSJNPOC^
  //kt //codex original -->     //              GMRCNOPD^GMRCNOAT^GMRCREAF^^^^^
  //kt //codex original -->    OrderTitle := Piece(Results[0], U, 1);
  //kt //codex original -->    if (Pos('&', OrderTitle) > 0) and
  //kt //codex original -->    (Copy(OrderTitle, Pos('&', OrderTitle) + 1, 1) <> '&') then
  //kt //codex original -->    OrderTitle := Copy(OrderTitle, 1, Pos('&', OrderTitle)) + '&' + Copy(OrderTitle, Pos('&', OrderTitle) + 1, Length(OrderTitle));
  //kt //codex original -->
  //kt //codex original -->     AnOrderMenu.Title   := OrderTitle;
  //kt //codex original -->     AnOrderMenu.NumCols := StrToIntDef(Piece(Results[0], U, 2), 1);
  //kt //codex original -->     AnOrderMenu.KeyVars := Pieces(Results[0], U, 6, 6 + MAX_KEYVARS);
  //kt //codex original -->     for i := 1 to Results.Count - 1 do
  //kt //codex original -->     begin
  //kt //codex original -->       OrderMenuItem := TOrderMenuItem.Create;
  //kt //codex original -->       with OrderMenuItem do
  //kt //codex original -->       begin
  //kt //codex original -->         Col      := StrToIntDef(Piece(Results[i], U, 1), 0) - 1;
  //kt //codex original -->         Row      := StrToIntDef(Piece(Results[i], U, 2), 0) - 1;
  //kt //codex original -->         DlgType  := CharAt(Piece(Results[i], U, 3), 1);
  //kt //codex original -->         IEN      := StrToIntDef(Piece(Results[i], U, 4), 0);
  //kt //codex original -->         FormID   := StrToIntDef(Piece(Results[i], U, 5), 0);
  //kt //codex original -->         AutoAck  := Piece(Results[i], U, 6) = '1';
  //kt //codex original -->         ItemText := Piece(Results[i], U, 7);
  //kt //codex original -->         Mnemonic := Piece(Results[i], U, 8);
  //kt //codex original -->         Display  := StrToIntDef(Piece(Results[i], U, 9), 0);
  //kt //codex original -->       end; {with OrderItem}
  //kt //codex original -->       AnOrderMenu.MenuItems.Add(OrderMenuItem);
  //kt //codex original -->     end; {for i}
  //kt //codex original -->   end; {with RPCBrokerV}
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWDXM MENU', [AMenuIEN]);
    if BrokerResults.Count > 0 then begin
      // BrokerResults[0] = Name^Cols^PathSwitch^^^LRFZX^LRFSAMP^LRFSPEC^LRFDATE^LRFURG^LRFSCH^PSJNPOC^
      //              GMRCNOPD^GMRCNOAT^GMRCREAF^^^^^
     OrderTitle := Piece(BrokerResults[0], U, 1);
     if (Pos('&', OrderTitle) > 0) and
     (Copy(OrderTitle, Pos('&', OrderTitle) + 1, 1) <> '&') then
     OrderTitle := Copy(OrderTitle, 1, Pos('&', OrderTitle)) + '&' + Copy(OrderTitle, Pos('&', OrderTitle) + 1, Length(OrderTitle));

      AnOrderMenu.Title   := OrderTitle;
      AnOrderMenu.NumCols := StrToIntDef(Piece(BrokerResults[0], U, 2), 1);
      AnOrderMenu.KeyVars := Pieces(BrokerResults[0], U, 6, 6 + MAX_KEYVARS);
      for i := 1 to BrokerResults.Count - 1 do begin
        OrderMenuItem := TOrderMenuItem.Create;
        with OrderMenuItem do
        begin
          Col      := StrToIntDef(Piece(BrokerResults[i], U, 1), 0) - 1;
          Row      := StrToIntDef(Piece(BrokerResults[i], U, 2), 0) - 1;
          DlgType  := CharAt(Piece(BrokerResults[i], U, 3), 1);
          IEN      := StrToIntDef(Piece(BrokerResults[i], U, 4), 0);
          FormID   := StrToIntDef(Piece(BrokerResults[i], U, 5), 0);
          AutoAck  := Piece(BrokerResults[i], U, 6) = '1';
          ItemText := Piece(BrokerResults[i], U, 7);
          Mnemonic := Piece(BrokerResults[i], U, 8);
          Display  := StrToIntDef(Piece(BrokerResults[i], U, 9), 0);
        end; {with OrderItem}
        AnOrderMenu.MenuItems.Add(OrderMenuItem);
      end; {for i}
    end; {broker results}
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure LoadOrderSet(SetItems: TStrings; AnIEN: Integer; var KeyVars, ACaption: string);
var
  x: string;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWDXM LOADSET', [AnIEN]);
  //kt //codex original -->   KeyVars := '';
  //kt //codex original -->   ACaption := '';
  //kt //codex original -->   if RPCBrokerV.Results.Count > 0 then
  //kt //codex original -->   begin
  //kt //codex original -->     x := RPCBrokerV.Results[0];
  //kt //codex original -->     ACaption := Piece(x, U, 1);
  //kt //codex original -->     KeyVars  := Copy(x, Pos(U, x) + 1, Length(x));
  //kt //codex original -->     RPCBrokerV.Results.Delete(0);
  //kt //codex original -->   end;
  //kt //codex original -->   FastAssign(RPCBrokerV.Results, SetItems);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWDXM LOADSET', [AnIEN]);
    KeyVars := '';
    ACaption := '';
    if BrokerResults.Count > 0 then begin
      x := BrokerResults[0];
      ACaption := Piece(x, U, 1);
      KeyVars  := Copy(x, Pos(U, x) + 1, Length(x));
      BrokerResults.Delete(0);
    end;
    FastAssign(BrokerResults, SetItems);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure LoadWriteOrders(Dest: TStrings);
begin
  //kt //codex original --> CallV('ORWDX WRLST', [Encounter.Location]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORWDX WRLST', [Encounter.Location]); //kt //codex 11/27/26
end;

procedure LoadWriteOrdersED(Dest: TStrings; EvtID: string);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('OREVNTX1 WRLSTED', [Encounter.Location,EvtID]);
  //kt //codex original -->   if RPCBrokerV.Results.count > 0 then
  //kt //codex original -->   begin
  //kt //codex original -->     Dest.Clear;
  //kt //codex original -->   FastAssign(RPCBrokerV.Results, Dest);
  //kt //codex original -->   end
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'OREVNTX1 WRLSTED', [Encounter.Location,EvtID]);
    if BrokerResults.count > 0 then
    begin
      Dest.Clear;
    FastAssign(BrokerResults, Dest);
    end
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

function OrderDisabledMessage(DlgIEN: Integer): string;
begin
  Result := sCallV('ORWDX DISMSG', [DlgIEN]);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure SendOrders(OrderList: TStringList; const ESCode: string);
//kt //codex original --> var
//kt //codex original -->   i: Integer;
//kt //codex original --> begin
//kt //codex original -->   { prepending the space to ESCode is temporary way to keep broker from crashing }
//kt //codex original -->   CallV('ORWDX SEND', [Patient.DFN, Encounter.Provider, Encounter.Location, ' ' + ESCode, OrderList]);
//kt //codex original -->   { this is a stop gap way to prevent an undesired error message when user chooses not to sign }
//kt //codex original -->   with RPCBrokerV do for i := 0 to Results.Count - 1 do
//kt //codex original -->     if Piece(Results[i], U, 4) = 'This order requires a signature.'
//kt //codex original -->       then Results[i] := Piece(Results[i], U, 1);
//kt //codex original -->   OrderList.Clear;
//kt //codex original -->   FastAssign(RPCBrokerV.Results, OrderList);
//kt //codex original --> end;
procedure SendOrders(OrderList: TStringList; const ESCode: string); //kt //codex 11/27/26 -- begin mod --
var
  i: Integer;
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    { prepending the space to ESCode is temporary way to keep broker from crashing }
    tCallV(BrokerResults, 'ORWDX SEND', [Patient.DFN, Encounter.Provider, Encounter.Location, ' ' + ESCode, OrderList]);
    // Avoid an error message when the user chooses not to sign.
    for i := 0 to BrokerResults.Count - 1 do begin
      if Piece(BrokerResults[i], U, 4) = 'This order requires a signature.' then begin
        BrokerResults[i] := Piece(BrokerResults[i], U, 1);
      end;
    end;
    OrderList.Clear;
    FastAssign(BrokerResults, OrderList);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure SendReleaseOrders(OrderList: TStringList);
var
  loc: string;
  CurrTS: Integer;
  PtTS: string;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  PtTS := Piece(GetCurrentSpec(Patient.DFN),'^',2);
  CurrTS := StrToIntDef(PtTS,0);
  Loc := IntToStr(Encounter.Location);
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWDX SENDED',[OrderList,CurrTS,Loc]);
  //kt //codex original -->   OrderList.Clear;
  //kt //codex original -->   FastAssign(RPCBrokerV.Results, OrderList);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWDX SENDED',[OrderList,CurrTS,Loc]);
    OrderList.Clear;
    FastAssign(BrokerResults, OrderList);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure SendAndPrintOrders(OrderList, ErrList: TStrings; const ESCode: string; const DeviceInfo: string);
//kt //codex original --> var
//kt //codex original -->   i: Integer;
//kt //codex original --> begin
//kt //codex original -->   { prepending the space to ESCode is temporary way to keep broker from crashing }
//kt //codex original -->   CallV('ORWDX SENDP', [Patient.DFN, Encounter.Provider, Encounter.Location, ' ' + ESCode, DeviceInfo, OrderList]);
//kt //codex original -->   { this is a stop gap way to prevent an undesired error message when user chooses not to sign }
//kt //codex original -->   with RPCBrokerV do for i := 0 to Results.Count - 1 do
//kt //codex original -->     if Piece(Results[i], U, 3) <> 'This order requires a signature.'
//kt //codex original -->       then ErrList.Add(Results[i]);
//kt //codex original --> end;
procedure SendAndPrintOrders(OrderList, ErrList: TStrings; const ESCode: string; const DeviceInfo: string); //kt //codex 11/27/26 -- begin mod --
var
  i: Integer;
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    { prepending the space to ESCode is temporary way to keep broker from crashing }
    tCallV(BrokerResults, 'ORWDX SENDP', [Patient.DFN, Encounter.Provider, Encounter.Location, ' ' + ESCode, DeviceInfo, OrderList]);
    // Avoid an error message when the user chooses not to sign.
    for i := 0 to BrokerResults.Count - 1 do begin
      if Piece(BrokerResults[i], U, 3) <> 'This order requires a signature.' then begin
        ErrList.Add(BrokerResults[i]);
      end;
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure PrintOrdersOnReview(OrderList: TStringList; const DeviceInfo: string; PrintLoc: Integer = 0);
var
Loc: Integer;
begin
  if (PrintLoc > 0) and (PrintLoc <> Encounter.Location) then Loc := PrintLoc
  else Loc := Encounter.Location;
  CallV('ORWD1 RVPRINT',  [Loc, DeviceInfo, OrderList]);
end;

procedure PrintServiceCopies(OrderList: TStringList; PrintLoc: Integer = 0);  {*REV*}
var
Loc: Integer;
begin
  if (PrintLoc > 0) and (PrintLoc <> Encounter.Location) then Loc := PrintLoc
  else Loc := Encounter.Location;
  CallV('ORWD1 SVONLY',  [Loc, OrderList]);
end;

procedure ExecutePrintOrders(SelectedList: TStringList; const DeviceInfo: string; NumToPrint:string);
begin
  CallV('ORWD1 PRINTGUI', [Encounter.Location, DeviceInfo, SelectedList, NumToPrint]);
end;

{ Order Actions }

function DialogForOrder(const ID: string): Integer;
begin
  Result := StrToIntDef(sCallV('ORWDX DLGID', [ID]), 0);
end;

function FormIDForOrder(const ID: string): Integer;
begin
  Result := StrToIntDef(sCallV('ORWDX FORMID', [ID]), 0);
end;

//kt //codex original --> procedure SetOrderFromResults(AnOrder: TOrder);
procedure SetOrderFromResults(AnOrder: TOrder; Results: TStrings); //kt //codex 11/27/26
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original -->   x, y, z: string;
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do while Results.Count > 0 do
//kt //codex original -->   begin
//kt //codex original -->     x := Results[0];
//kt //codex original -->     Results.Delete(0);
//kt //codex original -->     if CharAt(x, 1) <> '~' then Continue;        // only happens if out of synch
//kt //codex original -->     y := '';
//kt //codex original -->     while (Results.Count > 0) and (CharAt(Results[0], 1) <> '~') and (CharAt(Results[0], 1) <> '|') do
//kt //codex original -->     begin
//kt //codex original -->       y := y + Copy(Results[0], 2, Length(Results[0])) + CRLF;
//kt //codex original -->       Results.Delete(0);
//kt //codex original -->     end;
//kt //codex original -->     if Length(y) > 0 then y := Copy(y, 1, Length(y) - 2);  // take off last CRLF
//kt //codex original -->     z := '';
//kt //codex original -->     if (Results.Count > 0) and (Results[0] = '|') then
//kt //codex original -->       begin
//kt //codex original -->         Results.Delete(0);
//kt //codex original -->         while (Results.Count > 0) and (CharAt(Results[0], 1) <> '~') and (CharAt(Results[0], 1) <> '|') do
//kt //codex original -->           begin
//kt //codex original -->             z := z + Copy(Results[0], 2, Length(Results[0])); //PKI Change
//kt //codex original -->             Results.Delete(0);
//kt //codex original -->           end;
//kt //codex original -->       end;
//kt //codex original -->     SetOrderFields(AnOrder, x, y, z);
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  x, y, z: string;
begin
  while Results.Count > 0 do begin
    x := Results[0];
    Results.Delete(0);
    if CharAt(x, 1) <> '~' then begin
      Continue;
    end;
    y := '';
    while (Results.Count > 0) and (CharAt(Results[0], 1) <> '~') and (CharAt(Results[0], 1) <> '|') do begin
      y := y + Copy(Results[0], 2, Length(Results[0])) + CRLF;
      Results.Delete(0);
    end;
    if Length(y) > 0 then begin
      SetLength(y, Length(y) - Length(CRLF));
    end;
    z := '';
    if (Results.Count > 0) and (Results[0] = '|') then begin
      Results.Delete(0);
      while (Results.Count > 0) and (CharAt(Results[0], 1) <> '~') and (CharAt(Results[0], 1) <> '|') do begin
        z := z + Copy(Results[0], 2, Length(Results[0]));
        Results.Delete(0);
      end;
    end;
    SetOrderFields(AnOrder, x, y, z);
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure LockPatient(var ErrMsg: string);
begin
  ErrMsg := sCallV('ORWDX LOCK', [Patient.DFN]);
  if Piece(ErrMsg, U, 1) = '1' then ErrMsg := '' else ErrMsg := Piece(ErrMsg, U, 2);
  if uTMGOptions.ReadBool('Bypass order lock',False) then ErrMsg := '';
end;

procedure UnlockPatient;
begin
  sCallV('ORWDX UNLOCK', [Patient.DFN]);
end;

procedure LockOrder(OrderID: string; var ErrMsg: string);
begin
  ErrMsg := sCallV('ORWDX LOCK ORDER', [OrderID]);
  if Piece(ErrMsg, U, 1) = '1' then ErrMsg := '' else ErrMsg := Piece(ErrMsg, U, 2);
end;

procedure UnlockOrder(OrderID: string);
begin
  sCallV('ORWDX UNLOCK ORDER', [OrderID]);
end;

procedure ValidateOrderAction(const ID, Action: string; var ErrMsg: string);
begin
  if Action = OA_SIGN then ErrMsg := sCallV('ORWDXA VALID', [ID, Action, User.DUZ])
  else ErrMsg := sCallV('ORWDXA VALID', [ID, Action, Encounter.Provider]);
end;

procedure ValidateOrderActionNature(const ID, Action, Nature: string; var ErrMsg: string);
begin
  ErrMsg := sCallV('ORWDXA VALID', [ID, Action, Encounter.Provider, Nature]);
end;

procedure IsLatestAction(const ID: string; var ErrList: TStringList);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWOR ACTION TEXT',[ID]);
  //kt //codex original -->   if RPCBrokerV.Results.Count > 0 then
  //kt //codex original -->     FastAssign(RPCBrokerV.Results, Errlist);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWOR ACTION TEXT',[ID]);
    if BrokerResults.Count > 0 then
      FastAssign(BrokerResults, Errlist);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ChangeOrder(AnOrder: TOrder; ResponseList: TList);
begin
end;

procedure RenewOrder(AnOrder: TOrder; RenewFields: TOrderRenewFields; IsComplex: integer; AnIMOOrderAppt: double; OCList: TStringList);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> { put RenewFields into tmplst[0]=BaseType^Start^Stop^Refills^Pickup, tmplst[n]=comments }
//kt //codex original --> var
//kt //codex original -->   tmplst: TStringList;
//kt //codex original -->   i: integer;
//kt //codex original -->   y: string;
//kt //codex original --> begin
//
//kt //codex original -->   tmplst := TStringList.Create;
//
//kt //codex original -->   {Begin Billing Aware}
//kt //codex original -->   UBAGlobals.SourceOrderID := AnOrder.ID;
//kt //codex original -->   {End Billing Aware}
//
//kt //codex original -->   try
//kt //codex original -->     with RenewFields do
//kt //codex original -->        begin
//kt //codex original -->        tmplst.SetText(PChar(Comments));
//kt //codex original -->        tmplst.Insert(0, IntToStr(BaseType) + U + StartTime + U + StopTime + U + IntToStr(Refills) + U + Pickup);
//kt //codex original -->        end;
//
//kt //codex original -->     with RPCBrokerV do
//kt //codex original -->     begin
//kt //codex original -->       ClearParameters := True;
//kt //codex original -->       RemoteProcedure := 'ORWDXR RENEW';
//kt //codex original -->       Param[0].PType := literal;
//kt //codex original -->       Param[0].Value := AnOrder.ID;
//kt //codex original -->       Param[1].PType := literal;
//kt //codex original -->       Param[1].Value := Patient.DFN;
//kt //codex original -->       Param[2].PType := literal;
//kt //codex original -->       Param[2].Value := IntToStr(Encounter.Provider);
//kt //codex original -->       Param[3].PType := literal;
//kt //codex original -->       Param[3].Value := IntToStr(Encounter.Location);
//kt //codex original -->       Param[4].PType := list;
//kt //codex original -->       for i := 0 to tmplst.Count - 1 do
//kt //codex original -->         Param[4].Mult[IntToStr(i+1)] := tmplst[i];
//kt //codex original -->       Param[4].Mult['"ORCHECK"'] := IntToStr(OCList.Count);
//kt //codex original -->       for i := 0 to OCList.Count - 1 do
//kt //codex original -->       begin
//kt //codex original -->       // put quotes around everything to prevent broker from choking
//kt //codex original -->       y := '"ORCHECK","' + Piece(OCList[i], U, 1) + '","' + Piece(OCList[i], U, 3) +
//kt //codex original -->         '","' + IntToStr(i+1) + '"';
//kt //codex original -->       Param[4].Mult[y] := Pieces(OCList[i], U, 2, 4);
//kt //codex original -->     end;
//kt //codex original -->     Param[5].PType := literal;
//kt //codex original -->     Param[5].Value := IntToStr(IsComplex);
//kt //codex original -->     Param[6].PType := literal;
//kt //codex original -->     Param[6].Value := FloatToStr(AnIMOOrderAppt);
//kt //codex original -->     CallBroker;
//kt //codex original -->     SetOrderFromResults(AnOrder);
//
//kt //codex original -->      {Begin Billing Aware}
//kt //codex original -->        UBAGlobals.TargetOrderID := AnOrder.ID; //the ID of the renewed order
//kt //codex original -->        UBAGlobals.CopyTreatmentFactorsDxsToRenewedOrder;
//kt //codex original -->      {End Billing Aware}
//
//kt //codex original -->   end;
//kt //codex original -->   finally
//kt //codex original -->     tmplst.Free;
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  RenewLines, BrokerResults: TStringList;
  RenewParam: TParamRecord;
  i: Integer;
  Subscript: string;
begin
  RenewLines := TStringList.Create;
  BrokerResults := nil;
  RenewParam := nil;
  try
    BrokerResults := TStringList.Create;
    RenewParam := TParamRecord.Create(nil);
    UBAGlobals.SourceOrderID := AnOrder.ID;
    with RenewFields do begin
      RenewLines.SetText(PChar(Comments));
      RenewLines.Insert(0, IntToStr(BaseType) + U + StartTime + U + StopTime + U + IntToStr(Refills) + U + Pickup);
    end;
    RenewParam.PType := list;
    for i := 0 to RenewLines.Count - 1 do begin
      RenewParam.Mult[IntToStr(i + 1)] := RenewLines[i];
    end;
    RenewParam.Mult['"ORCHECK"'] := IntToStr(OCList.Count);
    for i := 0 to OCList.Count - 1 do begin
      Subscript := '"ORCHECK","' + Piece(OCList[i], U, 1) + '","' + Piece(OCList[i], U, 3) +
        '","' + IntToStr(i + 1) + '"';
      RenewParam.Mult[Subscript] := Pieces(OCList[i], U, 2, 4);
    end;
    tCallV(BrokerResults, 'ORWDXR RENEW', [AnOrder.ID, Patient.DFN, Encounter.Provider,
      Encounter.Location, RenewParam, IsComplex, FloatToStr(AnIMOOrderAppt)]);
    SetOrderFromResults(AnOrder, BrokerResults);

    UBAGlobals.TargetOrderID := AnOrder.ID;
    UBAGlobals.CopyTreatmentFactorsDxsToRenewedOrder;
  finally
    RenewParam.Free;
    BrokerResults.Free;
    RenewLines.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure CallOrderAction(AnOrder: TOrder; const RPCName: string; const Args: array of const);
//kt //codex added entire procedure 11/27/26
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, RPCName, Args);
    SetOrderFromResults(AnOrder, BrokerResults);
  finally
    BrokerResults.Free;
  end;
end;

procedure HoldOrder(AnOrder: TOrder);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDXA HOLD', [AnOrder.ID, Encounter.Provider]);
//kt //codex original -->   SetOrderFromResults(AnOrder);
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  CallOrderAction(AnOrder, 'ORWDXA HOLD', [AnOrder.ID, Encounter.Provider]);
end; //kt //codex 11/27/26 -- end mod --

procedure ReleaseOrderHold(AnOrder: TOrder);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDXA UNHOLD', [AnOrder.ID, Encounter.Provider]);
//kt //codex original -->   SetOrderFromResults(AnOrder);
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  CallOrderAction(AnOrder, 'ORWDXA UNHOLD', [AnOrder.ID, Encounter.Provider]);
end; //kt //codex 11/27/26 -- end mod --

procedure ListDCReasons(Dest: TStrings; var DefaultIEN: Integer);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('ORWDX2 DCREASON', [nil]);
  //kt //codex original --> ExtractItems(Dest, RPCBrokerV.Results, 'DCReason');
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWDX2 DCREASON', [nil]);
    ExtractItems(Dest, BrokerResults, 'DCReason');
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
  //AGP Change 26.15 for PSI-04-63
  //DefaultIEN := StrToIntDef(Piece(ExtractDefault(RPCBrokerV.Results, 'DCReason'), U, 1), 0);
end;

function GetREQReason: Integer;
begin
  Result := StrToIntDef(sCallV('ORWDXA DCREQIEN', [nil]), 0);
end;

procedure DCOrder(AnOrder: TOrder; AReason: Integer; NewOrder: boolean; var DCType: Integer);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original -->   AParentID, DCOrigOrder: string;
//kt //codex original --> begin
//kt //codex original -->   AParentID := AnOrder.ParentID;
//kt //codex original -->   if AnOrder.DCOriginalOrder = true then DCOrigOrder := '1'
//kt //codex original -->   else DCOrigOrder := '0';
//kt //codex original -->   CallV('ORWDXA DC', [AnOrder.ID, Encounter.Provider, Encounter.Location, AReason, DCOrigOrder, NewOrder]);
//kt //codex original -->   UBACore.DeleteDCOrdersFromCopiedList(AnOrder.ID);
//kt //codex original -->   DCType := StrToIntDef(Piece(RPCBrokerV.Results[0], U, 14), 0);
//kt //codex original -->   SetOrderFromResults(AnOrder);
//kt //codex original -->   AnOrder.ParentID := AParentID;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  AParentID, DCOrigOrder: string;
  BrokerResults: TStringList;
begin
  AParentID := AnOrder.ParentID;
  if AnOrder.DCOriginalOrder then begin
    DCOrigOrder := '1';
  end else begin
    DCOrigOrder := '0';
  end;
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWDXA DC', [AnOrder.ID, Encounter.Provider, Encounter.Location,
      AReason, DCOrigOrder, NewOrder]);
    UBACore.DeleteDCOrdersFromCopiedList(AnOrder.ID);
    DCType := StrToIntDef(Piece(BrokerResults[0], U, 14), 0);
    SetOrderFromResults(AnOrder, BrokerResults);
    AnOrder.ParentID := AParentID;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure AlertOrder(AnOrder: TOrder; AlertRecip: Int64);
begin
  CallV('ORWDXA ALERT', [AnOrder.ID, AlertRecip]);
  // don't worry about results
end;

procedure FlagOrder(AnOrder: TOrder; const FlagReason: string; AlertRecip: Int64);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDXA FLAG', [AnOrder.ID, FlagReason, AlertRecip]);
//kt //codex original -->   SetOrderFromResults(AnOrder);
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  CallOrderAction(AnOrder, 'ORWDXA FLAG', [AnOrder.ID, FlagReason, AlertRecip]);
end; //kt //codex 11/27/26 -- end mod --

procedure LoadFlagReason(Dest: TStrings; const ID: string);
begin
  //kt //codex original --> CallV('ORWDXA FLAGTXT', [ID]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORWDXA FLAGTXT', [ID]); //kt //codex 11/27/26
end;

procedure UnflagOrder(AnOrder: TOrder; const AComment: string);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDXA UNFLAG', [AnOrder.ID, AComment]);
//kt //codex original -->   SetOrderFromResults(AnOrder);
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  CallOrderAction(AnOrder, 'ORWDXA UNFLAG', [AnOrder.ID, AComment]);
end; //kt //codex 11/27/26 -- end mod --

procedure LoadWardComments(Dest: TStrings; const ID: string);
begin
  //kt //codex original --> CallV('ORWDXA WCGET', [ID]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORWDXA WCGET', [ID]); //kt //codex 11/27/26
end;

procedure PutWardComments(Src: TStrings; const ID: string; var ErrMsg: string);
begin
  ErrMsg := sCallV('ORWDXA WCPUT', [ID, Src]);
end;

procedure CompleteOrder(AnOrder: TOrder; const ESCode: string);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDXA COMPLETE', [AnOrder.ID, ESCode]);
//kt //codex original -->   SetOrderFromResults(AnOrder);
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  CallOrderAction(AnOrder, 'ORWDXA COMPLETE', [AnOrder.ID, ESCode]);
end; //kt //codex 11/27/26 -- end mod --

procedure VerifyOrder(AnOrder: TOrder; const ESCode: string);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDXA VERIFY', [AnOrder.ID, ESCode]);
//kt //codex original -->   SetOrderFromResults(AnOrder);
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  CallOrderAction(AnOrder, 'ORWDXA VERIFY', [AnOrder.ID, ESCode]);
end; //kt //codex 11/27/26 -- end mod --

procedure VerifyOrderChartReview(AnOrder: TOrder; const ESCode: string);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDXA VERIFY', [AnOrder.ID, ESCode, 'R']);
//kt //codex original -->   SetOrderFromResults(AnOrder);
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  CallOrderAction(AnOrder, 'ORWDXA VERIFY', [AnOrder.ID, ESCode, 'R']);
end; //kt //codex 11/27/26 -- end mod --

function GetOrderableIen(AnOrderId:string): integer;
begin
  Result := StrToIntDef(sCallV('ORWDXR GTORITM', [AnOrderId]),0);
end;

procedure StoreDigitalSig(AID, AHash: string; AProvider: Int64; ASig, ACrlUrl, DFN: string; var AError: string);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original -->   len, ix: integer;
//kt //codex original -->   ASigAray: TStringList;
//kt //codex original --> begin
//kt //codex original -->   ASigAray := TStringList.Create;
//kt //codex original -->   ix := 1;
//kt //codex original -->   len := length(ASig);
//kt //codex original -->   while len >= ix do
//kt //codex original -->     begin
//kt //codex original -->         ASigAray.Add(copy(ASig, ix, 240));
//kt //codex original -->         inc(ix, 240);
//kt //codex original -->     end;   //while
//kt //codex original -->   try
//kt //codex original -->     CallV('ORWOR1 SIG', [AID, AHash, len, '100', AProvider, ASigAray, ACrlUrl, DFN]);
//kt //codex original -->     with RPCBrokerV do
//kt //codex original -->       if piece(Results[0],'^',1) = '-1' then
//kt //codex original -->         begin
//kt //codex original -->           ShowMsg('Storage of Digital Signature FAILED: ' + piece(Results[0],'^',2) + CRLF + CRLF +
//kt //codex original -->             'This error will prevent this order from being sent to the service for processing. Please cancel the order and try again.' + CRLF + CRLF +
//kt //codex original -->             'If this problem persists, then there is a problem in the CPRS PKI interface, and it needs to be reported through the proper channels, to the developer Cary Malmrose.');
//kt //codex original -->           AError := '1';
//kt //codex original -->         end;
//kt //codex original -->   finally
//kt //codex original -->     ASigAray.Free;
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  SignatureLength, Offset: Integer;
  SignatureLines: TStringList;
  Reply: string;
begin
  SignatureLines := TStringList.Create;
  try
    Offset := 1;
    SignatureLength := Length(ASig);
    while Offset <= SignatureLength do begin
      SignatureLines.Add(Copy(ASig, Offset, 240));
      Inc(Offset, 240);
    end;
    Reply := sCallV('ORWOR1 SIG', [AID, AHash, SignatureLength, '100', AProvider, SignatureLines, ACrlUrl, DFN]);
    if Reply = '' then begin
      Reply := '-1^The server returned no confirmation.';
    end;
    if Piece(Reply, U, 1) = '-1' then begin
      ShowMsg('Storage of Digital Signature FAILED: ' + Piece(Reply, U, 2) + CRLF + CRLF +
        'This error will prevent this order from being sent to the service for processing. Please cancel the order and try again.' + CRLF + CRLF +
        'If this problem persists, then there is a problem in the CPRS PKI interface, and it needs to be reported through the proper channels, to the developer Cary Malmrose.');
      AError := '1';
    end;
  finally
    SignatureLines.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure UpdateOrderDGIfNeeded(AnID: string);
var
  NeedUpdate: boolean;
  tmpDFN: string;
begin
  tmpDFN := Patient.DFN;
  Patient.Clear;
  Patient.DFN := tmpDFN;
  NeedUpdate := SCallV('ORWDPS4 IPOD4OP', [AnID]) = '1';
  if Patient.Inpatient and needUpdate then
    SCallV('ORWDPS4 UPDTDG',[AnID]);
end;

function CanEditSuchRenewedOrder(AnID: string; IsTxtOrder: integer): boolean;
begin
  Result := SCallV('ORWDXR01 CANCHG',[AnID,IsTxtOrder]) = '1';
end;

function IsPSOSupplyDlg(DlgID, QODlg: integer): boolean;
begin
  Result := SCallV('ORWDXR01 ISSPLY',[DlgID,QODlg])='1';
end;

procedure SaveChangesOnRenewOrder(var AnOrder: TOrder; AnID, TheRefills, ThePickup: string; IsTxtOrder: integer);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original -->   SCallV('ORWDXR01 SAVCHG',[AnID,TheRefills,ThePickup,IsTxtOrder]);
//kt //codex original -->   SetOrderFromResults(AnOrder);
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  CallOrderAction(AnOrder, 'ORWDXR01 SAVCHG',[AnID,TheRefills,ThePickup,IsTxtOrder]);
end; //kt //codex 11/27/26 -- end mod --

function DoesOrderStatusMatch(OrderArray: TStringList): boolean;
begin
 Result := StrtoIntDef(SCallV('ORWDX1 ORDMATCH',[Patient.DFN, OrderArray]),0)=1;
end;

{ Order Information }

function OrderIsReleased(const ID: string): Boolean;
begin
  Result := sCallV('ORWDXR ISREL', [ID]) = '1';
end;

procedure LoadRenewFields(RenewFields: TOrderRenewFields; const ID: string);
var
  i: Integer;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWDXR RNWFLDS', [ID]);
  //kt //codex original -->   with RPCBrokerV, RenewFields do
  //kt //codex original -->   begin
  //kt //codex original -->     BaseType  := StrToIntDef(Piece(Results[0], U, 1), 0);
  //kt //codex original -->     StartTime := Piece(Results[0], U, 2);
  //kt //codex original -->     StopTime  := Piece(Results[0], U, 3);
  //kt //codex original -->     Refills   := StrToIntDef(Piece(Results[0], U, 4), 0);
  //kt //codex original -->     Pickup    := Piece(Results[0], U, 5);
  //kt //codex original -->     Comments  := '';
  //kt //codex original -->     for i := 1 to Results.Count - 1 do Comments := Comments + CRLF + Results[i];
  //kt //codex original -->     if Copy(Comments, 1, 2) = CRLF then Delete(Comments, 1, 2);
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWDXR RNWFLDS', [ID]);
    with RenewFields do
    begin
      BaseType  := StrToIntDef(Piece(BrokerResults[0], U, 1), 0);
      StartTime := Piece(BrokerResults[0], U, 2);
      StopTime  := Piece(BrokerResults[0], U, 3);
      Refills   := StrToIntDef(Piece(BrokerResults[0], U, 4), 0);
      Pickup    := Piece(BrokerResults[0], U, 5);
      Comments  := '';
      for i := 1 to BrokerResults.Count - 1 do begin
        Comments := Comments + CRLF + BrokerResults[i];
      end;
      if Copy(Comments, 1, 2) = CRLF then begin
        Delete(Comments, 1, 2);
      end;
    end;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure GetChildrenOfComplexOrder(AnParentID,CurrAct: string; var ChildList: TStringList); //PSI-COMPLEX
//kt //codex original --> var
//kt //codex original -->   i: integer;
//kt //codex original --> begin
//kt //codex original -->  CallV('ORWDXR ORCPLX',[AnParentID,CurrAct]);
//kt //codex original -->  if RPCBrokerV.Results.Count = 0 then Exit;
//kt //codex original -->  With RPCBrokerV do
//kt //codex original -->  begin
//kt //codex original -->    for i := 0 to Results.Count - 1 do
//kt //codex original -->    begin
//kt //codex original -->      if (Piece(Results[i],'^',1) <> 'E') and (Length(Results[i])>0) then
//kt //codex original -->        ChildList.Add(Results[i]);
//kt //codex original -->    end;
//kt //codex original -->  end;
//kt //codex original --> end;
procedure GetChildrenOfComplexOrder(AnParentID,CurrAct: string; var ChildList: TStringList); //PSI-COMPLEX //kt //codex 11/27/26 -- begin mod --
var
  i: integer;
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWDXR ORCPLX',[AnParentID,CurrAct]);
    for i := 0 to BrokerResults.Count - 1 do begin
      if (Piece(BrokerResults[i], '^', 1) <> 'E') and (Length(BrokerResults[i]) > 0) then begin
        ChildList.Add(BrokerResults[i]);
      end;
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure LESValidationForChangedLabOrder(var RejectedReason: TStringList; AnOrderInfo: string);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWDPS5 LESAPI',[AnOrderInfo]);
  //kt //codex original -->   if RPCBrokerV.Results.Count > 0 then
  //kt //codex original -->     FastAssign(RPCBrokerV.Results, RejectedReason);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWDPS5 LESAPI',[AnOrderInfo]);
    if BrokerResults.Count > 0 then
      FastAssign(BrokerResults, RejectedReason);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ChangeEvent(AnOrderList: TStringList; APtEvtId: string);
begin
  SCallV('OREVNTX1 CHGEVT', [APtEvtId,AnOrderList]);
end;

procedure DeletePtEvent(APtEvtID: string);
begin
  SCallV('OREVNTX1 DELPTEVT',[APtEvtID]);
end;

function IsRenewableComplexOrder(AnParentID: string): boolean; //PSI-COMPLEX
var
  rst: integer;
begin
  Result := False;
  rst := StrToIntDef(SCallV('ORWDXR CANRN',[AnParentID]),0);
  if rst>0 then
    Result := True;
end;

function IsComplexOrder(AnOrderID: string): boolean; //PSI-COMPLEX
var
  rst: integer;
begin
  Result := False;
  rst := StrToIntDef(SCallV('ORWDXR ISCPLX',[AnOrderID]),0);
  if rst > 0 then
    Result := True;
end;

procedure ValidateComplexOrderAct(AnOrderID: string; var ErrMsg: string); //PSI-COMPLEX
begin
  ErrMsg := SCallV('ORWDXA OFCPLX',[AnOrderID]);
end;

function GetDlgData(ADlgID: string): string;
begin
  Result := SCallV('OREVNTX1 GETDLG',[ADlgID]);
end;

function PtEvtEmpty(APtEvtID: string): Boolean;
begin
  Result := False;
  if StrToIntDef(SCallV('OREVNTX1 EMPTY',[APtEvtID]),0)>0 then
    Result := True;
end;


function TextForOrder(const ID: string): string;
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWORR GETTXT', [ID]);
  //kt //codex original -->   Result := RPCBrokerV.Results.Text;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWORR GETTXT', [ID]);
    Result := BrokerResults.Text;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

function GetConsultOrderNumber(ConsultIEN: string): string;
begin
  Result := sCallv('ORQQCN GET ORDER NUMBER',[ConsultIEN]);
end;

function GetOrderByIFN(const ID: string): TOrder;
var
  x, y, z: string;
  AnOrder: TOrder;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  AnOrder := TOrder.Create;
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWORR GETBYIFN', [ID]);
  //kt //codex original -->   with RPCBrokerV do while Results.Count > 0 do
  //kt //codex original -->   begin
  //kt //codex original -->     x := Results[0];
  //kt //codex original -->     Results.Delete(0);
  //kt //codex original -->     if CharAt(x, 1) <> '~' then Continue;        // only happens if out of synch
  //kt //codex original -->     y := '';
  //kt //codex original -->     while (Results.Count > 0) and (CharAt(Results[0], 1) <> '~') and (CharAt(Results[0], 1) <> '|') do
  //kt //codex original -->     begin
  //kt //codex original -->       y := y + Copy(Results[0], 2, Length(Results[0])) + CRLF;
  //kt //codex original -->       Results.Delete(0);
  //kt //codex original -->     end;
  //kt //codex original -->     if Length(y) > 0 then y := Copy(y, 1, Length(y) - 2);  // take off last CRLF
  //kt //codex original -->     z := '';
  //kt //codex original -->     if (Results.Count > 0) and (Results[0] = '|') then
  //kt //codex original -->       begin
  //kt //codex original -->         Results.Delete(0);
  //kt //codex original -->         while (Results.Count > 0) and (CharAt(Results[0], 1) <> '~') and (CharAt(Results[0], 1) <> '|') do
  //kt //codex original -->           begin
  //kt //codex original -->             z := z + Copy(Results[0], 2, Length(Results[0])); //PKI Change
  //kt //codex original -->             Results.Delete(0);
  //kt //codex original -->           end;
  //kt //codex original -->       end;
  //kt //codex original -->     SetOrderFields(AnOrder, x, y, z);
  //kt //codex original -->   end;
  //kt //codex original -->   Result := AnOrder;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWORR GETBYIFN', [ID]);
    while BrokerResults.Count > 0 do begin
      x := BrokerResults[0];
      BrokerResults.Delete(0);
      if CharAt(x, 1) <> '~' then Continue;        // only happens if out of synch
      y := '';
      while (BrokerResults.Count > 0) and (CharAt(BrokerResults[0], 1) <> '~') and (CharAt(BrokerResults[0], 1) <> '|') do begin
        y := y + Copy(BrokerResults[0], 2, Length(BrokerResults[0])) + CRLF;
        BrokerResults.Delete(0);
      end;
      if Length(y) > 0 then y := Copy(y, 1, Length(y) - 2);  // take off last CRLF
      z := '';
      if (BrokerResults.Count > 0) and (BrokerResults[0] = '|') then begin
          BrokerResults.Delete(0);
          while (BrokerResults.Count > 0) and (CharAt(BrokerResults[0], 1) <> '~') and (CharAt(BrokerResults[0], 1) <> '|') do begin
              z := z + Copy(BrokerResults[0], 2, Length(BrokerResults[0])); //PKI Change
              BrokerResults.Delete(0);
            end;
        end;
      SetOrderFields(AnOrder, x, y, z);
    end;
    Result := AnOrder;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

function GetPackageByOrderID(const OrderID: string): string;
begin
  Result := SCallV('ORWDXR GETPKG',[OrderID]);
end;

function AnyOrdersRequireSignature(OrderList: TStringList): Boolean;
begin
  Result := sCallV('ORWD1 SIG4ANY', [OrderList]) = '1';
end;

function OrderRequiresSignature(const ID: string): Boolean;
begin
  Result := sCallV('ORWD1 SIG4ONE', [ID]) = '1';
end;

function OrderRequiresDigitalSignature(const ID: string): Boolean;
begin
  Result := sCallV('ORWOR1 CHKDIG', [ID]) = '1';
end;

function GetDrugSchedule(const ID: string): string;
begin
  Result := sCallV('ORWOR1 GETDSCH', [ID]);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function GetExternalText(const ID: string): string;
//kt //codex original --> var
//kt //codex original -->   x,y: string;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWOR1 GETDTEXT', [ID]);
//kt //codex original -->   y := '';
//kt //codex original -->   with RPCBrokerV do while Results.Count > 0 do
//kt //codex original -->     begin
//kt //codex original -->       x := Results[0];
//kt //codex original -->       Results.Delete(0);
//kt //codex original -->       y := y + x;
//kt //codex original -->     end;
//kt //codex original -->   Result := y;
//kt //codex original --> end;
function GetExternalText(const ID: string): string; //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
  i: Integer;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWOR1 GETDTEXT', [ID]);
    Result := '';
    for i := 0 to BrokerResults.Count - 1 do begin
      Result := Result + BrokerResults[i];
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SetExternalText(const ID: string; ADrugSch: string; AUser: Int64): string;
//kt //codex original --> var
//kt //codex original -->   x,y: string;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWOR1 SETDTEXT', [ID, ADrugSch, AUser]);
//kt //codex original -->   y := '';
//kt //codex original -->   with RPCBrokerV do while Results.Count > 0 do
//kt //codex original -->     begin
//kt //codex original -->       x := Results[0];
//kt //codex original -->       Results.Delete(0);
//kt //codex original -->       y := y + x;
//kt //codex original -->     end;
//kt //codex original -->   Result := y;
//kt //codex original --> end;
function SetExternalText(const ID: string; ADrugSch: string; AUser: Int64): string; //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
  i: Integer;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWOR1 SETDTEXT', [ID, ADrugSch, AUser]);
    Result := '';
    for i := 0 to BrokerResults.Count - 1 do begin
      Result := Result + BrokerResults[i];
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function GetDigitalSignature(const ID: string): string;
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWORR GETDSIG', [ID]);
  //kt //codex original -->   Result := RPCBrokerV.Results.Text;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWORR GETDSIG', [ID]);
    Result := BrokerResults.Text;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

function GetDEA(const ID: string): string;
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWORR GETDEA', [ID]);
  //kt //codex original -->   Result := RPCBrokerV.Results.Text;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWORR GETDEA', [ID]);
    Result := BrokerResults.Text;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

function GetPKISite: Boolean;
begin
  Result := sCallV('ORWOR PKISITE', [nil]) = '1';
end;

function GetPKIUse: Boolean;
begin
  Result := sCallV('ORWOR PKIUSE', [nil]) = '1';
end;

function DoesOIPIInSigForQO(AnQOID: integer): integer;
begin
  Result := StrToIntDef(SCallV('ORWDPS1 HASOIPI',[AnQOID]),0);
end;

function GetDispGroupForLES: string;
begin
  Result := SCallV('ORWDPS5 LESGRP',[nil]);  
end;

function GetOrderPtEvtID(AnOrderID: string): string;
begin
  Result := SCallV('OREVNTX1 ODPTEVID',[AnOrderID]);
end;

function VerbTelPolicyOrder(AnOrderID: string): boolean;
begin
  Result := SCallV('ORWDPS5 ISVTP',[AnOrderID]) = '1';
end;

function ForIVandUD(AnOrderID: string): boolean;
begin
  Result := SCallV('ORWDPS4 ISUDIV',[AnOrderID]) = '1';
end;

function GetEventIFN(const AEvntID: string): string;
begin
  Result := sCallV('OREVNTX1 EVT',[AEvntID]);
end;

function GetEventName(const AEvntID: string): string;
begin
  Result := sCallV('OREVNTX1 NAME',[AEvntID]);
end;

function GetEventLoc(const APtEvntID: string): string;
begin
  Result := SCallV('OREVNTX1 LOC', [APtEvntID]);
end;

function GetEventLoc1(const AnEvntID: string): string;
begin
  Result := SCallV('OREVNTX1 LOC1', [AnEvntID]);
end;

function GetEventDiv(const APtEvntID: string): string;
begin
  Result := SCallV('OREVNTX1 DIV',[APtEvntID]);
end;

function GetEventDiv1(const AnEvntID: string): string;
begin
  Result := SCallV('OREVNTX1 DIV1',[AnEvntID]);
end;

function GetCurrentSpec(const APtIFN: string): string;
begin
  Result := SCallV('OREVNTX1 CURSPE', [APtIFN]);
end;

function GetDefaultEvt(const AProviderIFN: string): string;
begin
  Result := SCallV('OREVNTX1 DFLTEVT',[AProviderIFN]);
end;

procedure DeleteDefaultEvt;
begin
  SCallV('OREVNTX1 DELDFLT',[User.DUZ]);
end;

function isExistedEvent(const APtDFN: string; const AEvtID: string; var APtEvtID: string): Boolean;
begin
  Result := False;
  APtEvtID := SCallV('OREVNTX1 EXISTS', [APtDFN,AEvtID]);
  if StrToIntDef(APtEvtID,0) > 0 then
   Result := True;
end;

function TypeOfExistedEvent(APtDFN: string; AEvtID: Integer): Integer;
begin
  Result := StrToIntDef(SCallV('OREVNTX1 TYPEXT', [APtDFN,AEvtID]),0);
end;

function isMatchedEvent(const APtDFN: string; const AEvtID: string; var ATs:string): Boolean;
var
  rst: string;
begin
  Result := False;
  rst := SCallV('OREVNTX1 MATCH',[APtDFN,AEvtID]);
  if StrToIntDef(Piece(rst,'^',1),0)>0 then
  begin
    ATs := Piece(rst,'^',2);
    Result := True;
  end;
end;

function isDCedOrder(const AnOrderID: string): Boolean;
var
  rst: string;
begin
  Result := False;
  rst := SCAllV('OREVNTX1 ISDCOD',[AnOrderID]);
  if STrToIntDef(rst,0)>0 then
    Result := True;
end;

function isOnholdMedOrder(AnOrderID: string): Boolean;
var
  rst: string;
begin
  Result := False;
  rst := SCAllV('OREVNTX1 ISHDORD',[AnOrderID]);
  if StrToIntDef(rst,0)>0 then
    Result := True;
end;

function SetDefaultEvent(var AErrMsg: string; EvtID: string): Boolean;
begin
  AErrMsg := SCallV('OREVNTX1 SETDFLT',[EvtID]);
  Result := True;
end;

function GetEventPromptID: integer;
var
  evtPrompt: string;
begin
  evtPrompt := SCallV('OREVNTX1 PRMPTID',[nil]);
  Result := StrToIntDef(evtPrompt,0);
end;

function GetDefaultTSForEvt(AnEvtID: integer): string;
begin
  Result := SCallV('OREVNTX1 DEFLTS',[AnEvtID]);
end;

function GetPromptIDs: string;
begin
  Result := SCallV('OREVNTX1 PROMPT IDS',[nil]);
end;

function GetEventDefaultDlg(AEvtID: integer): string;
begin
  Result := SCallV('OREVNTX1 DFLTDLG',[AEvtID]);
end;

function CanManualRelease: boolean;
var
  rst: integer;
begin
  Result := False;
  rst := StrToIntDef(SCallV('OREVNTX1 AUTHMREL',[nil]),0);
  if rst > 0 then
    Result := True;
end;

function TheParentPtEvt(APtEvt: string): string;
begin
  Result := SCallV('OREVNTX1 HAVEPRT',[APtEvt]);
end;

function IsCompletedPtEvt(APtEvtID: integer): boolean;
var
  rst : integer;
begin
  Result := False;
  rst := StrToIntDef(SCallV('OREVNTX1 COMP',[APtEvtID]),0);
  if rst > 0 then
    Result := True;
end;

function IsPassEvt(APtEvtID: integer; APtEvtType: char): boolean;
var
  rst: integer;
begin
  Result := False;
  rst := StrToIntDef(SCallV('OREVNTX1 ISPASS',[APtEvtID, APtEvtType]),0);
  if rst = 1 then
    Result := True;
end;

function IsPassEvt1(AnEvtID: integer; AnEvtType: char): boolean;
var
  rst: integer;
begin
  Result := False;
  rst := StrToIntDef(SCallV('OREVNTX1 ISPASS1',[AnEvtID, AnEvtType]),0);
  if rst = 1 then
    Result := True;
end;

procedure TerminatePtEvt(APtEvtID: integer);
begin
  SCallV('OREVNTX1 DONE',[APtEvtID]);
end;

procedure SetPtEvtList(Dest: TStrings; APtDFN: string; var ATotal: Integer);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('OREVNTX LIST',[APtDFN]);
  //kt //codex original -->   if RPCBrokerV.Results.Count > 0 then
  //kt //codex original -->   begin
  //kt //codex original -->     ATotal := StrToIntDef(RPCBrokerV.Results[0],0);
  //kt //codex original -->     if ATotal > 0 then
  //kt //codex original -->     begin
  //kt //codex original -->       MixedCaseList( RPCBrokerV.Results );
  //kt //codex original -->       RPCBrokerV.Results.Delete(0);
  //kt //codex original -->       FastAssign(RPCBrokerV.Results, Dest);
  //kt //codex original -->     end;
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'OREVNTX LIST',[APtDFN]);
    if BrokerResults.Count > 0 then
    begin
      ATotal := StrToIntDef(BrokerResults[0],0);
      if ATotal > 0 then
      begin
        MixedCaseList( BrokerResults );
        BrokerResults.Delete(0);
        FastAssign(BrokerResults, Dest);
      end;
    end;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure GetTSListForEvt(Dest: TStrings; AnEvtID:integer);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('OREVNTX1 MULTS',[AnEvtID]);
  //kt //codex original -->   if RPCBrokerV.Results.Count > 0 then
  //kt //codex original -->   begin
  //kt //codex original -->     SortByPiece(TStringList(RPCBrokerV.Results),'^',2);
  //kt //codex original -->     FastAssign(RPCBrokerV.Results, Dest);
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'OREVNTX1 MULTS',[AnEvtID]);
    if BrokerResults.Count > 0 then
    begin
      SortByPiece(BrokerResults,'^',2);
      FastAssign(BrokerResults, Dest);
    end;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure GetChildEvent(var AChildList: TStringList; APtEvtID: string);
begin
//
end;

function DeleteEmptyEvt(APtEvntID: string; var APtEvntName: string; Ask: boolean): boolean;
const
  TX_EVTDEL1 = 'There are no orders tied to ';
  TX_EVTDEL2 = ', Would you like to cancel it?';
begin
  Result := false;
  if APtEvntID = '0' then
  begin
    Result := True;
    Exit;
  end;
  if PtEvtEmpty(APtEvntID) then
  begin
    if Length(APtEvntName)=0 then
      APtEvntName := GetEventName(APtEvntID);
    if Ask then
    begin
      if InfoBox(TX_EVTDEL1 + APtEvntName + TX_EVTDEL2, 'Confirmation', MB_YESNO or MB_ICONQUESTION) = IDYES then
      begin
        DeletePtEvent(APtEvntID);
        Result := True;
      end;
    end;
    if not Ask then
    begin
      DeletePtEvent(APtEvntID);
      Result := True;
    end;

  end;
end;

function CompleteEvt(APtEvntID: string; APtEvntName: string; Ask: boolean): boolean;
const
  TX_EVTFIN1 = 'All of the orders tied to ';
  TX_EVTFIN2 = ' have been released to a service, ' + #13 + 'Would you like to terminate this event?';
var
  ThePtEvtName: string;
begin
  Result := false;
  if APtEvntID = '0' then
  begin
    Result := True;
    Exit;
  end;
  if PtEvtEmpty(APtEvntID) then
  begin
    if Length(APtEvntName)=0 then
      ThePtEvtName := GetEventName(APtEvntID)
    else
      ThePtEvtName := APtEvntName;
    if Ask then
    begin
      if InfoBox(TX_EVTFIN1 + ThePtEvtName + TX_EVTFIN2, 'Confirmation', MB_OKCANCEL or MB_ICONQUESTION) = IDOK then
      begin
        SCallV('OREVNTX1 DONE',[APtEvntID]);
        Result := True;
      end;
    end else
    begin
      SCallV('OREVNTX1 DONE',[APtEvntID]);
      Result := True;
    end;
  end;
end;

{ Order Checking }

function FillerIDForDialog(IEN: Integer): string;
begin
  Result := sCallV('ORWDXC FILLID', [IEN]);
end;  
function IsMonograph(): Boolean;
var ret: string;
begin
  ret := CharAt(sCallV('ORCHECK ISMONO', [nil]), 1);
  Result := ret = '1';
end;

procedure GetMonographList(ListOfMonographs: TStringList);
begin
  //kt //codex original --> CallV('ORCHECK GETMONOL', []);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, ListOfMonographs);
  tCallV(ListOfMonographs, 'ORCHECK GETMONOL', []); //kt //codex 11/27/26
end;

procedure GetMonograph(Monograph: TStringList; x: Integer);
begin
  //kt //codex original --> CallV('ORCHECK GETMONO', [x]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Monograph);
  tCallV(Monograph, 'ORCHECK GETMONO', [x]); //kt //codex 11/27/26
end;

procedure DeleteMonograph();
begin
  CallV('ORCHECK DELMONO', []);
end;  

procedure GetXtraTxt(OCText: TStringList; x: String; y: String);
begin
  //kt //codex original --> CallV('ORCHECK GETXTRA', [x,y]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, OCText);
  tCallV(OCText, 'ORCHECK GETXTRA', [x,y]); //kt //codex 11/27/26
end;

function OrderChecksEnabled: Boolean;
begin
  if uOrderChecksOn = #0 then uOrderChecksOn := CharAt(sCallV('ORWDXC ON', [nil]), 1);
  Result := uOrderChecksOn = 'E';
end;

function OrderChecksOnDisplay(const FillerID: string): string;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDXC DISPLAY', [Patient.DFN, FillerID]);
//kt //codex original -->   with RPCBrokerV.Results do SetString(Result, GetText, Length(Text));
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWDXC DISPLAY', [Patient.DFN, FillerID]);
    Result := BrokerResults.Text;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure OrderChecksOnAccept(ListOfChecks: TStringList; const FillerID, StartDtTm: string;
//kt //codex original -->   OIList: TStringList; DupORIFN: string; Renewal: string);
//kt //codex original --> begin
//kt //codex original -->   // don't pass OIList if no items, since broker pauses 5 seconds per order
//kt //codex original -->   if OIList.Count > 0
//kt //codex original -->     then CallV('ORWDXC ACCEPT', [Patient.DFN, FillerID, StartDtTm, Encounter.Location, OIList, DupORIFN, Renewal])
//kt //codex original -->     else CallV('ORWDXC ACCEPT', [Patient.DFN, FillerID, StartDtTm, Encounter.Location]);
//kt //codex original -->   FastAssign(RPCBrokerV.Results, ListOfChecks);
//kt //codex original --> end;
procedure OrderChecksOnAccept(ListOfChecks: TStringList; const FillerID, StartDtTm: string; //kt //codex 11/27/26 -- begin mod --
  OIList: TStringList; DupORIFN: string; Renewal: string);
begin
  // don't pass OIList if no items, since broker pauses 5 seconds per order
  if OIList.Count > 0 then begin
    tCallV(ListOfChecks, 'ORWDXC ACCEPT', [Patient.DFN, FillerID, StartDtTm, Encounter.Location, OIList, DupORIFN, Renewal]);
  end else begin
    tCallV(ListOfChecks, 'ORWDXC ACCEPT', [Patient.DFN, FillerID, StartDtTm, Encounter.Location]);
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure OrderChecksOnDelay(ListOfChecks: TStringList; const FillerID, StartDtTm: string;
//kt //codex original -->   OIList: TStringList);
//kt //codex original --> begin
//kt //codex original -->   // don't pass OIList if no items, since broker pauses 5 seconds per order
//kt //codex original -->   if OIList.Count > 0
//kt //codex original -->     then CallV('ORWDXC DELAY', [Patient.DFN, FillerID, StartDtTm, Encounter.Location, OIList])
//kt //codex original -->     else CallV('ORWDXC DELAY', [Patient.DFN, FillerID, StartDtTm, Encounter.Location]);
//kt //codex original -->   FastAssign(RPCBrokerV.Results, ListOfChecks);
//kt //codex original --> end;
procedure OrderChecksOnDelay(ListOfChecks: TStringList; const FillerID, StartDtTm: string; //kt //codex 11/27/26 -- begin mod --
  OIList: TStringList);
begin
  // don't pass OIList if no items, since broker pauses 5 seconds per order
  if OIList.Count > 0 then begin
    tCallV(ListOfChecks, 'ORWDXC DELAY', [Patient.DFN, FillerID, StartDtTm, Encounter.Location, OIList]);
  end else begin
    tCallV(ListOfChecks, 'ORWDXC DELAY', [Patient.DFN, FillerID, StartDtTm, Encounter.Location]);
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure OrderChecksForSession(ListOfChecks, OrderList: TStringList);
begin
  //kt //codex original --> CallV('ORWDXC SESSION', [Patient.DFN, OrderList]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, ListOfChecks);
  tCallV(ListOfChecks, 'ORWDXC SESSION', [Patient.DFN, OrderList]); //kt //codex 11/27/26
end;

procedure SaveOrderChecksForSession(const AReason: string; ListOfChecks: TStringList);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original -->  i, inc, len, numLoop, remain: integer;
//kt //codex original -->  OCStr, TmpStr: string;
//kt //codex original --> begin
//kt //codex original -->   //CallV('ORWDXC SAVECHK', [Patient.DFN, AReason, ListOfChecks]);
//kt //codex original -->   { no result used currently }
//kt //codex original -->   RPCBrokerV.ClearParameters := True;
//kt //codex original -->   RPCBrokerV.RemoteProcedure := 'ORWDXC SAVECHK';
//kt //codex original -->   RPCBrokerV.Param[0].PType := literal;
//kt //codex original -->   RPCBrokerV.Param[0].Value := Patient.DFN;  //*DFN*
//kt //codex original -->   RPCBrokerV.Param[1].PType := literal;
//kt //codex original -->   RPCBrokerV.Param[1].Value := AReason;
//kt //codex original -->   RPCBrokerV.Param[2].PType := list;
//kt //codex original -->   RPCBrokerV.Param[2].Mult['"ORCHECKS"'] := IntToStr(ListOfChecks.count);
//kt //codex original -->   for i := 0 to ListOfChecks.Count - 1 do
//kt //codex original -->     begin
//kt //codex original -->        OCStr := ListofChecks.Strings[i];
//kt //codex original -->        len := Length(OCStr);
//kt //codex original -->        if len > 255 then
//kt //codex original -->         begin
//kt //codex original -->           numLoop := len div 255;
//kt //codex original -->           remain := len mod 255;
//kt //codex original -->           inc := 0;
//kt //codex original -->           while inc <= numLoop do
//kt //codex original -->             begin
//kt //codex original -->               tmpStr := Copy(OCStr, 1, 255);
//kt //codex original -->               OCStr := Copy(OCStr, 256, Length(OcStr));
//kt //codex original -->               RPCBrokerV.Param[2].Mult['"ORCHECKS",' + InttoStr(i) + ',' + InttoStr(inc)] := tmpStr;
//kt //codex original -->               inc := inc +1;
//kt //codex original -->             end;
//kt //codex original -->           if remain > 0 then  RPCBrokerV.Param[2].Mult['"ORCHECKS",' + InttoStr(i) + ',' + inttoStr(inc)] := OCStr;
//
//kt //codex original -->         end
//kt //codex original -->       else
//kt //codex original -->        RPCBrokerV.Param[2].Mult['"ORCHECKS",' + InttoStr(i)] := OCStr;
//kt //codex original -->     end;
//kt //codex original -->    CallBroker;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  i, Chunk, Offset, TextLength: Integer;
  CheckText, Subscript: string;
  ReasonParam, ChecksParam: TParamRecord;
begin
  ChecksParam := TParamRecord.Create(nil);
  ReasonParam := nil;
  try
    ReasonParam := TParamRecord.Create(nil);
    ReasonParam.PType := literal;
    ReasonParam.Value := AReason;
    ChecksParam.PType := list;
    ChecksParam.Mult['"ORCHECKS"'] := IntToStr(ListOfChecks.Count);
    for i := 0 to ListOfChecks.Count - 1 do begin
      CheckText := ListOfChecks[i];
      TextLength := Length(CheckText);
      Subscript := '"ORCHECKS",' + IntToStr(i);
      if TextLength > 255 then begin
        Offset := 1;
        // Retain the empty final node for lengths divisible by 255.
        for Chunk := 0 to TextLength div 255 do begin
          ChecksParam.Mult[Subscript + ',' + IntToStr(Chunk)] := Copy(CheckText, Offset, 255);
          Inc(Offset, 255);
        end;
      end else begin
        ChecksParam.Mult[Subscript] := CheckText;
      end;
    end;
    CallV('ORWDXC SAVECHK', [Patient.DFN, ReasonParam, ChecksParam]);
  finally
    ReasonParam.Free;
    ChecksParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function DeleteCheckedOrder(const OrderID: string): Boolean;
begin
  Result := sCallV('ORWDXC DELORD', [OrderID]) = '1';
end;

function DataForOrderCheck(const OrderID: string): string;
begin
  Result := sCallV('ORWDXR01 OXDATA',[OrderID]);
end;

(*
  TEMPORARILY COMMENTED OUT WHILE TESTING
function GetPromptandDeviceParameters(Location: integer; OrderList: TStringList; Nature: string): TPrintParams;
var
  TempParams: TPrintParams;
  x: string;
begin
  tempParams.OrdersToPrint := TStringList.Create;
  try
    CallV('ORWD1 PARAM', [Location, Nature, OrderList]);
    x := RPCBrokerV.Results[0];
    with TempParams do
      begin
        PromptForChartCopy    := CharAt(Piece(x, U, 1),1);
        if Piece(x, U, 5) <> '' then
          ChartCopyDevice     := Piece(Piece(x, U, 5),';',1) + '^' + Piece(Piece(x, U, 5),';',2);
        PromptForLabels       := CharAt(Piece(x, U, 2),1);
        if Piece(x, U, 6) <> '' then
          LabelDevice         := Piece(Piece(x, U, 6),';',1) + '^' + Piece(Piece(x, U, 6),';',2);
        PromptForRequisitions := CharAt(Piece(x, U, 3),1);
        if Piece(x, U, 7) <> '' then
          RequisitionDevice   := Piece(Piece(x, U, 7),';',1) + '^' + Piece(Piece(x, U, 7),';',2);
        PromptForWorkCopy     := CharAt(Piece(x, U, 4),1);
        if Piece(x, U, 8) <> '' then
          WorkCopyDevice      := Piece(Piece(x, U, 8),';',1) + '^' + Piece(Piece(x, U, 8),';',2);
        AnyPrompts            := ((PromptForChartCopy    in ['1','2']) or
                                  (PromptForLabels       in ['1','2']) or
                                  (PromptForRequisitions in ['1','2']) or
                                  (PromptForWorkCopy     in ['1','2']));
        RPCBrokerV.Results.Delete(0);
        FastAssign(RPCBrokerV.Results, OrdersToPrint);
      end;
    Result := TempParams;
  finally
    tempParams.OrdersToPrint.Free;
  end;
end;
*)

procedure OrderPrintDeviceInfo(OrderList: TStringList; var PrintParams: TPrintParams; Nature: Char; PrintLoc: Integer = 0);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original -->   x: string;
//kt //codex original -->   UserPrinter:string;
//kt //codex original --> begin
//kt //codex original -->   UserPrinter := uTMGOptions.ReadString('ORDER PRINTER','');   //TMG added 11/14/23
//kt //codex original -->   if Nature <> #0 then
//kt //codex original -->     begin
//kt //codex original -->        if PrintLoc > 0 then CallV('ORWD2 DEVINFO', [PrintLoc, Nature, OrderList])
//kt //codex original -->        else CallV('ORWD2 DEVINFO', [Encounter.Location, Nature, OrderList]);
//kt //codex original -->     end
//kt //codex original -->   else
//kt //codex original -->     begin
//kt //codex original -->       if PrintLoc > 0 then CallV('ORWD2 MANUAL', [PrintLoc, OrderList])
//kt //codex original -->       else CallV('ORWD2 MANUAL', [Encounter.Location, OrderList]);
//kt //codex original -->     end;
//kt //codex original -->   x := RPCBrokerV.Results[0];
//kt //codex original -->   if UserPrinter<>'' then x := StringReplace(UserPrinter,'@','^',[rfReplaceAll]);   //TMG added 11/14/23
//kt //codex original -->   FillChar(PrintParams, SizeOf(PrintParams), #0);
//kt //codex original -->   with PrintParams do
//kt //codex original -->   begin
//kt //codex original -->     PromptForChartCopy    := CharAt(Piece(x, U, 1),1);
//kt //codex original -->     if Piece(x, U, 5) <> '' then
//kt //codex original -->       ChartCopyDevice     := Piece(Piece(x, U, 5),';',1) + '^' + Piece(Piece(x, U, 5),';',2);
//kt //codex original -->     PromptForLabels       := CharAt(Piece(x, U, 2),1);
//kt //codex original -->     if Piece(x, U, 6) <> '' then
//kt //codex original -->       LabelDevice         := Piece(Piece(x, U, 6),';',1) + '^' + Piece(Piece(x, U, 6),';',2);
//kt //codex original -->     PromptForRequisitions := CharAt(Piece(x, U, 3),1);
//kt //codex original -->     if Piece(x, U, 7) <> '' then
//kt //codex original -->       RequisitionDevice   := Piece(Piece(x, U, 7),';',1) + '^' + Piece(Piece(x, U, 7),';',2);
//kt //codex original -->     PromptForWorkCopy     := CharAt(Piece(x, U, 4),1);
//kt //codex original -->     if Piece(x, U, 8) <> '' then
//kt //codex original -->     WorkCopyDevice      := Piece(Piece(x, U, 8),';',1) + '^' + Piece(Piece(x, U, 8),';',2);
//kt //codex original -->     //kt //codex original --> AnyPrompts := ((PromptForChartCopy in ['1','2']) or (PromptForLabels in ['1','2']) or (PromptForRequisitions in ['1','2']) or (PromptForWorkCopy in ['1','2']));
//kt //codex original -->     AnyPrompts            := (CharInSet(PromptForChartCopy, ['1','2']) or
//kt //codex original -->                               CharInSet(PromptForLabels, ['1','2']) or
//kt //codex original -->                               CharInSet(PromptForRequisitions, ['1','2']) or
//kt //codex original -->                               CharInSet(PromptForWorkCopy, ['1','2'])); //kt //codex 8/30/26
//kt //codex original -->   end;
//kt //codex original -->   if Nature <> #0 then
//kt //codex original -->     begin
//kt //codex original -->       RPCBrokerV.Results.Delete(0);
//kt //codex original -->       OrderList.Clear;
//kt //codex original -->       FastAssign(RPCBrokerV.Results, OrderList);
//kt //codex original -->     end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  x, UserPrinter: string;
  BrokerResults: TStringList;
begin
  UserPrinter := uTMGOptions.ReadString('ORDER PRINTER', '');
  if PrintLoc <= 0 then begin
    PrintLoc := Encounter.Location;
  end;
  BrokerResults := TStringList.Create;
  try
    if Nature <> #0 then begin
      tCallV(BrokerResults, 'ORWD2 DEVINFO', [PrintLoc, Nature, OrderList]);
    end else begin
      tCallV(BrokerResults, 'ORWD2 MANUAL', [PrintLoc, OrderList]);
    end;
    x := BrokerResults[0];
    if UserPrinter <> '' then begin
      x := StringReplace(UserPrinter, '@', '^', [rfReplaceAll]);
    end;
    FillChar(PrintParams, SizeOf(PrintParams), #0);
    with PrintParams do
    begin
      PromptForChartCopy    := CharAt(Piece(x, U, 1),1);
      if Piece(x, U, 5) <> '' then begin
        ChartCopyDevice     := Piece(Piece(x, U, 5),';',1) + '^' + Piece(Piece(x, U, 5),';',2);
      end;
      PromptForLabels       := CharAt(Piece(x, U, 2),1);
      if Piece(x, U, 6) <> '' then begin
        LabelDevice         := Piece(Piece(x, U, 6),';',1) + '^' + Piece(Piece(x, U, 6),';',2);
      end;
      PromptForRequisitions := CharAt(Piece(x, U, 3),1);
      if Piece(x, U, 7) <> '' then begin
        RequisitionDevice   := Piece(Piece(x, U, 7),';',1) + '^' + Piece(Piece(x, U, 7),';',2);
      end;
      PromptForWorkCopy     := CharAt(Piece(x, U, 4),1);
      if Piece(x, U, 8) <> '' then begin
        WorkCopyDevice      := Piece(Piece(x, U, 8),';',1) + '^' + Piece(Piece(x, U, 8),';',2);
      end;
      //kt //codex original --> AnyPrompts := ((PromptForChartCopy in ['1','2']) or (PromptForLabels in ['1','2']) or (PromptForRequisitions in ['1','2']) or (PromptForWorkCopy in ['1','2']));
      AnyPrompts            := (CharInSet(PromptForChartCopy, ['1','2']) or
                                CharInSet(PromptForLabels, ['1','2']) or
                                CharInSet(PromptForRequisitions, ['1','2']) or
                                CharInSet(PromptForWorkCopy, ['1','2'])); //kt //codex 8/30/26
    end;
    if Nature <> #0 then begin
      BrokerResults.Delete(0);
      FastAssign(BrokerResults, OrderList);
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure SaveEvtForOrder(APtDFN: string; AEvt: integer; AnOrderID: string);
var
  TheEventID: string;
begin
  TheEventID :=  SCallV('OREVNTX1 PUTEVNT',[APtDFN,IntToStr(AEvt),AnOrderID]);
end;

function EventExist(APtDFN:string; AEvt: integer): integer;
var
  AOutCome: string;
begin
  AOutCome := SCallV('OREVNTX1 EXISTS', [APtDFN,IntToStr(AEvt)]);
  if AOutCome = '' then
    Result := 0
  else
    Result := StrToInt(AOutCome);
end;

function UseNewMedDialogs: Boolean;
begin
  Result := sCallV('ORWDPS1 CHK94', [nil]) = '1';
end;

{ Copay }
procedure GetCoPay4Orders;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original -->   RPCBrokerV.RemoteProcedure := 'ORWDPS4 CPLST';
//kt //codex original -->   RPCBrokerV.Param[0].PType := literal;
//kt //codex original -->   RPCBrokerV.Param[0].Value := Patient.DFN;
//kt //codex original -->   CallBroker;
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  CallV('ORWDPS4 CPLST', [Patient.DFN]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure SaveCoPayStatus(AList: TStrings);
//kt //codex original --> var
//kt //codex original -->   i: integer;
//kt //codex original -->
//kt //codex original --> begin
//kt //codex original -->   if AList.Count > 0 then
//kt //codex original -->   begin
//kt //codex original -->     RPCBrokerV.ClearParameters := True;
//kt //codex original -->     RPCBrokerV.RemoteProcedure := 'ORWDPS4 CPINFO';
//kt //codex original -->     RPCBrokerV.Param[0].PType := list;
//kt //codex original -->     for i := 0 to AList.Count-1 do
//kt //codex original -->       RPCBrokerV.Param[0].Mult[IntToStr(i+1)] := AList[i];
//kt //codex original -->     CallBroker;
//kt //codex original -->   end;
//kt //codex original --> end;
procedure SaveCoPayStatus(AList: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  i: Integer;
  RPCParam: TParamRecord;
begin
  if AList.Count = 0 then begin
    Exit;
  end;
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    for i := 0 to AList.Count - 1 do begin
      RPCParam.Mult[IntToStr(i + 1)] := AList[i];
    end;
    CallV('ORWDPS4 CPINFO', [RPCParam]);
  finally
    RPCParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --



function IsValidIMOLoc(LocID: integer; PatientID: string): boolean;   //IMO
var
  rst: string;
begin
  rst := SCallV('ORIMO IMOLOC',[LocID, PatientID]);
  Result := StrToIntDef(rst,-1) > -1;
end;

function IsIMOOrder(OrderID: string): boolean;          //IMO
begin
  Result := SCallV('ORIMO IMOOD',[OrderId])='1';
end;

function IsInptQO(DlgID: integer): boolean;
begin
  Result := SCallV('ORWDXM3 ISUDQO', [DlgID]) = '1';
end;

function IsIVQO(DlgID: integer): boolean;
begin
  Result := SCallV('ORIMO ISIVQO', [DlgID]) = '1';
end;

function IsClinicLoc(ALoc: integer): boolean;
begin
  Result := SCallV('ORIMO ISCLOC', [ALoc]) = '1';
end;

function IsValidSchedule(AnOrderID: string): boolean; //nss
begin
  result := SCallV('ORWNSS VALSCH', [AnOrderID]) = '1';
end;

function IsValidQOSch(QOID: string): string;  //nss
begin
  Result := SCallV('ORWNSS QOSCH',[QOID]);
end;

function IsValidSchStr(ASchStr: string): boolean;
begin
  Result := SCallV('ORWNSS CHKSCH',[ASchStr]) = '1';
end;

function IsPendingHold(OrderID: string): boolean;
var
  ret: string;
begin
  ret := sCallV('ORDEA PNDHLD', [OrderID]);
  if ret = '1' then Result :=  True
  else Result := False;
end;

{ TParentEvent }

procedure TParentEvent.Assign(AnEvtID: string);
var
  evtInfo: string;
begin
// ORY = EVTTYPE_U_EVT_U_EVTNAME_U_EVTDISP_U_EVTDLG
  evtInfo := EventInfo1(AnEvtID);
  ParentIFN := StrToInt(AnEvtID);
  if Length(Piece(evtInfo,'^',4)) < 1 then
    ParentName := Piece(evtInfo,'^',3)
  else
    ParentName := Piece(evtInfo,'^',4);
  ParentType := CharAt(Piece(evtInfo,'^',1),1);
  ParentDlg := Piece(evtInfo,'^',5);
end;

constructor TParentEvent.Create;
begin
  ParentIFN  := 0;
  ParentName := '';
  ParentType := #0;
  ParentDlg  := '0';
end;

initialization
  uDGroupAll := 0;
  uOrderChecksOn := #0;

finalization
  if uDGroupMap <> nil then uDGroupMap.Free;

end.


