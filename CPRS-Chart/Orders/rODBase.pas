unit rODBase;

interface                        

uses SysUtils, Windows, Classes, ORNet, ORFn, uCore, uConst, rOrders;

type
  TPrompt = class
    ID:        string;
    IEN:       Integer;
    Sequence:  Double;
    FmtCode:   string;
    Omit:      string;
    Leading:   string;
    Trailing:  string;
    NewLine:   Boolean;
    WrapWP:    Boolean;
    Children:  string;
    IsChild:   Boolean;
  end;

  TResponse = class
    PromptIEN: Integer;
    PromptID:  string;
    Instance:  Integer;
    IValue:    string;
    EValue:    string;
  end;

  TDialogItem = class
    ID:        string;
    Required:  Boolean;
    Hidden:    Boolean;
    Prompt:    string;
    DataType:  Char;
    Domain:    string;
    EDefault:  string;
    IDefault:  string;
    HelpText:  string;
    CrossRef:  string;
    ScreenRef: string;
  end;

  TDialogNames = record
    Internal: string;
    Display:  string;
    BaseIEN:  Integer;
    BaseName: string;
  end;

  TConstructOrder = record
    DialogName: string;
    LeadText:   string;
    TrailText:  string;
    DGroup:     Integer;
    OrderItem:  Integer;
    DelayEvent: Char;
    PTEventPtr: String;  // ptr to #100.2
    EventPtr:   String;  // ptr to #100.5
    Specialty:  Integer;
    Effective:  TFMDateTime;
    LogTime:    TFMDateTime;
    OCList: TStringList;
    DigSig:       string;
    ResponseList: TList;
    IsIMODialog:  boolean;  //imo
    IsEventDefaultOR: Integer;
  end;

  TPFSSActive = record
    PFSSActive: boolean;
    PFSSChecked: boolean;
  end;

{ General Calls }
function AskAnotherOrder(ADialog: Integer): Boolean;
function DisplayGroupByName(const AName: string): Integer;
function DisplayGroupForDialog(const DialogName: string): Integer;
procedure IdentifyDialog(var DialogNames: TDialogNames; ADialog: Integer);
procedure LoadDialogDefinition(Dest: TList; const DialogName: string);
procedure LoadOrderPrompting(Dest: TList; ADialog: Integer);
//procedure LoadResponses(Dest: TList; const OrderID: string);
procedure LoadResponses(Dest: TList; const OrderID: string; var HasObjects: boolean);
procedure PutNewOrder(var AnOrder: TOrder; ConstructOrder: TConstructOrder; OrderSource: string);
function WM_PutNewOrder(OrderText: string; AutoSign:boolean; PromptForPrint:boolean):string;        //TMG 5/20/19 //TMG 5/20/19
//procedure PutNewOrderAuto(var AnOrder: TOrder; ADialog: Integer); // no longer used
function OIMessage(IEN: Integer): string;
function OrderMenuStyle: Integer;
function ResolveScreenRef(const ARef: string): string;
//kt //codex original --> function SubsetOfEntries(const StartFrom: string; Direction: Integer;
//kt //codex original -->   const XRef, GblRef, ScreenRef: string): TStrings;
procedure SubsetOfEntries(Dest: TStrings; const StartFrom: string; Direction: Integer; const XRef, GblRef, ScreenRef: string); //kt //codex 11/27/26
//kt //codex original --> function SubSetOfOrderItems(const StartFrom: string; Direction: Integer;
//kt //codex original -->   const XRef: string): TStrings;
procedure SubSetOfOrderItems(Dest: TStrings; const StartFrom: string; Direction: Integer; const XRef: string); //kt //codex 11/27/26
function GetDefaultCopay(AnOrderID: string): String;
procedure SetDefaultCoPayToNewOrder(AnOrderID, CoPayInfo:string);
procedure ValidateNumericStr(const x, Dom: string; var ErrMsg: string);
function IsPFSSActive: boolean;

{ Quick Order Calls }
//function DisplayNameForOD(const InternalName: string): string;
function GetQuickName(const CRC: string): string;
procedure LoadQuickListForOD(Dest: TStrings; DGroup: Integer);
procedure SaveQuickListForOD(Src: TStrings;  DGroup: Integer);
//procedure PutQuickName(DialogIEN: Integer; const DisplayName: string);
procedure PutQuickOrder(var NewIEN: Integer; const CRC, DisplayName: string; DGroup: Integer;
  ResponseList: TList);

{ Medication Calls }
function AmountsForIVFluid(AnIEN: Integer; FluidType: Char): string;
procedure AppendMedRoutes(Dest: TStrings);
procedure CheckAuthForMeds(var x: string);
function DispenseMessage(AnIEN: Integer): string;
procedure LookupRoute(const AName: string; var ID, Abbreviation: string);
function MedIsSupply(AnIEN: Integer): Boolean;
function QuantityMessage(AnIEN: Integer): string;
function RequiresCopay(DispenseDrug: Integer): Boolean;
procedure LoadFormularyAlt(AList: TStringList; AnIEN: Integer; PSType: Char);
function MedTypeIsIV(AnIEN: Integer): Boolean;
//kt //codex original --> function ODForMedIn: TStrings;
procedure ODForMedIn(Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function OIForMedIn(AnIEN: Integer): TStrings;
procedure OIForMedIn(Dest: TStrings; AnIEN: Integer); //kt //codex 11/27/26
//kt //codex original --> function ODForIVFluids: TStrings;
procedure ODForIVFluids(Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function ODForMedOut: TStrings;
procedure ODForMedOut(Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function OIForMedOut(AnIEN: Integer): TStrings;
procedure OIForMedOut(Dest: TStrings; AnIEN: Integer); //kt //codex 11/27/26
function RatedDisabilities: string;
//function ValidIVRate(const x: string): Boolean;
procedure ValidateIVRate(var x: string);
function ValidSchedule(const x: string; PSType: Char = 'I'): Integer;
function ValidQuantity(const x: string): Boolean;

{ Vitals Calls }
//kt //codex original --> function ODForVitals: TStrings;
procedure ODForVitals(Dest: TStrings); //kt //codex 11/27/26

implementation

uses TRPCB, uOrders, uODBase, fODBase
     ,fOrders, fOrdersSign;  //TMG added  5/20/19

var
  uLastDispenseIEN: Integer;
  uLastDispenseMsg: string;
  uLastQuantityMsg: string;
  uMedRoutes: TStringList;
  uPFSSActive: TPFSSActive;

{ Common Internal Calls }

procedure SetupORDIALOG(AParam: TParamRecord; ResponseList: TList; IsIV: boolean = False);
const
  MAX_STR_LEN = 74;
var
  i,j,ALine,odIdx,piIdx : Integer;
  Subs, x, ODtxt, thePI: string;
  WPStrings: TStringList;
  IVDuration, IVDurVal: string;
  AResponse : TResponse; //kt
begin
  piIdx := 0;
  odIdx := 0;
  IVDuration := '';
  IVDurVal := '';
  AParam.PType := list;
  for j := 0 to ResponseList.Count - 1 do begin
    if TResponse(ResponseList.Items[j]).PromptID = 'SIG' then begin
      ODtxt := TResponse(ResponseList.Items[j]).EValue;
      odIdx := j;
    end;
    if TResponse(ResponseList.Items[j]).PromptID = 'PI' then begin
      thePI := TResponse(ResponseList.Items[j]).EValue;
    end;
    if Length(Trim(thePI)) > 0 then begin
      piIdx := Pos(thePI, ODtxt);
    end;
    if piIdx > 0 then begin
      Delete(ODtxt,piIdx,Length(thePI));
      TResponse(ResponseList.Items[odIdx]).EValue := ODtxt;
    end;
    if (IsIV and (TResponse(ResponseList.Items[j]).PromptID = 'DAYS')) then begin
      IVDuration := TResponse(ResponseList.Items[j]).EValue;
      if (Length(IVDuration) > 1) then begin
        if (Pos('TOTAL',upperCase(IVDuration))>0) or (Pos('FOR',upperCase(IVDuration))>0) then continue;
        if (Pos('H',upperCase(IVDuration))>0)  then begin
          IVDurVal := Copy(IVDuration,1,length(IVDuration)-1);
          TResponse(ResponseList.Items[j]).IValue := 'for ' + IVDurVal + ' hours';
        end else if (Pos('D',upperCase(IVDuration))>0) then begin
          if Pos('DOSES', upperCase(IVDuration)) > 0 then begin
            IVDurVal := Copy(IVDuration, 1, length(IVDuration)-5);
            TResponse(ResponseList.Items[j]).IValue := 'for a total of ' + IVDurVal + ' doses';
          end else begin
            IVDurVal := Copy(IVDuration,1,length(IVDuration)-1);
            TResponse(ResponseList.Items[j]).IValue := 'for ' + IVDurVal + ' days';
          end;
        end else if ((Pos('ML',upperCase(IVDuration))>0) or (Pos('CC',upperCase(IVDuration))>0)) then begin
          IVDurVal := Copy(IVDuration,1,length(IVDuration)-2);
          TResponse(ResponseList.Items[j]).IValue := 'with total volume ' + IVDurVal + 'ml';
        end else if (Pos('L',upperCase(IVDuration))>0) then begin
          IVDurVal := Copy(IVDuration,0,length(IVDuration)-1);
          TResponse(ResponseList.Items[j]).IValue := 'with total volume ' + IVDurVal + 'L';
        end;
      end;
    end;
  end;

  with AParam, ResponseList do for i := 0 to Count - 1 do begin
    AResponse := TResponse(Items[i]); //kt
    //with TResponse(Items[i]) do begin
    with AResponse do begin
      Subs := IntToStr(PromptIEN) + ',' + IntToStr(Instance);
      if IValue = TX_WPTYPE then begin
        WPStrings := TStringList.Create;
        try
          WPStrings.Text := EValue;
          LimitStringLength(WPStrings, MAX_STR_LEN);
          x := 'ORDIALOG("WP",' + Subs + ')';
          Mult[Subs] := x;
          for ALine := 0 to WPStrings.Count - 1 do begin
            x := '"WP",' + Subs + ',' + IntToStr(ALine+1) + ',0';
            Mult[x] := WPStrings[ALine];
          end; {for}
        finally
          WPStrings.Free;
        end; {try}
      end else begin
        Mult[Subs] := IValue;
      end;
    end; {with TResponse}
  end; {with AParam}
end;

{ Quick Order Calls }

//function DisplayNameForOD(const InternalName: string): string;
//begin
//  Result := sCallV('ORWDXQ DLGNAME', [InternalName]);
//end;

function GetQuickName(const CRC: string): string;
begin
  Result := sCallV('ORWDXQ GETQNAM', [CRC]);
end;

procedure LoadQuickListForOD(Dest: TStrings; DGroup: Integer);
begin
  //kt //codex original --> CallV('ORWDXQ GETQLST', [DGroup]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORWDXQ GETQLST', [DGroup]); //kt //codex 11/27/26
end;

procedure SaveQuickListForOD(Src: TStrings;  DGroup: Integer);
begin
  CallV('ORWDXQ PUTQLST', [DGroup, Src]);
  // ignore return value for now
end;

//procedure PutQuickName(DialogIEN: Integer; const DisplayName: string);
//begin
//  CallV('ORWDXQ PUTQNAM', [DialogIEN, DisplayName]);
//  // ignore return value for now
//end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure PutQuickOrder(var NewIEN: Integer; const CRC, DisplayName: string; DGroup: Integer;
//kt //codex original -->   ResponseList: TList);
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'ORWDXQ DLGSAVE';
//kt //codex original -->     Param[0].PType := literal;
//kt //codex original -->     Param[0].Value := CRC;
//kt //codex original -->     Param[1].PType := literal;
//kt //codex original -->     Param[1].Value := DisplayName;
//kt //codex original -->     Param[2].PType := literal;
//kt //codex original -->     Param[2].Value := IntToStr(DGroup);
//kt //codex original -->     SetupORDIALOG(Param[3], ResponseList);
//kt //codex original -->     CallBroker;
//kt //codex original -->     if Results.Count = 0 then Exit;  // error creating order
//kt //codex original -->     NewIEN := StrToIntDef(Results[0], 0);
//kt //codex original -->   end;
//kt //codex original --> end;
procedure PutQuickOrder(var NewIEN: Integer; const CRC, DisplayName: string; DGroup: Integer;
  ResponseList: TList); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
  DialogParam, NameParam, CRCParam: TParamRecord;
begin
  BrokerResults := TStringList.Create;
  DialogParam := nil;
  NameParam := nil;
  CRCParam := nil;
  try
    CRCParam := TParamRecord.Create(nil);
    CRCParam.PType := literal;
    CRCParam.Value := CRC;
    NameParam := TParamRecord.Create(nil);
    NameParam.PType := literal;
    NameParam.Value := DisplayName;
    DialogParam := TParamRecord.Create(nil);
    SetupORDIALOG(DialogParam, ResponseList);
    tCallV(BrokerResults, 'ORWDXQ DLGSAVE', [CRCParam, NameParam, DGroup, DialogParam]);
    if BrokerResults.Count > 0 then begin
      NewIEN := StrToIntDef(BrokerResults[0], 0);
    end;
  finally
    DialogParam.Free;
    NameParam.Free;
    CRCParam.Free;
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

{ General Calls }

function AskAnotherOrder(ADialog: Integer): Boolean;
begin
  Result := sCallV('ORWDX AGAIN', [ADialog]) = '1';
end;

function DisplayGroupByName(const AName: string): Integer;
begin
  Result := StrToIntDef(sCallV('ORWDX DGNM', [AName]), 0);
end;

function DisplayGroupForDialog(const DialogName: string): Integer;
begin
  Result := StrToIntDef(sCallV('ORWDX DGRP', [DialogName]),0);
end;

procedure IdentifyDialog(var DialogNames: TDialogNames; ADialog: Integer);
var
  x: string;
begin
  x := sCallV('ORWDXM DLGNAME', [ADialog]);
  with DialogNames do
  begin
    Internal := Piece(x, U, 1);
    Display  := Piece(x, U, 2);
    BaseIEN  := StrToIntDef(Piece(x, U, 3), 0);
    BaseName := Piece(x, U, 4);
  end;
end;

procedure LoadDialogDefinition(Dest: TList; const DialogName: string);
{ loads a list of TPrompt records
  Pieces: PromptID[1]^PromptIEN[2]^FmtSeq[3]^Fmt[4]^Omit[5]^Lead[6]^Trail[7]^NwLn[8]^Wrap[9]^Children[10]^IsChild[11] }
var
  i: Integer;
  APrompt: TPrompt;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWDX DLGDEF', [DialogName]);
  //kt //codex original -->   with RPCBrokerV do for i := 0 to Results.Count - 1 do
  //kt //codex original -->   begin
  //kt //codex original -->     APrompt := TPrompt.Create;
  //kt //codex original -->     with APrompt do
  //kt //codex original -->     begin
  //kt //codex original -->       ID        := Piece(Results[i], U, 1);
  //kt //codex original -->       IEN       := StrToIntDef(Piece(Results[i], U, 2), 0);
  //kt //codex original -->       if Length(Piece(Results[i], U, 3)) > 0
  //kt //codex original -->         then Sequence := StrToFloat(Piece(Results[i], U, 3))
  //kt //codex original -->         else Sequence := 0;
  //kt //codex original -->       FmtCode   := Piece(Results[i], U, 4);
  //kt //codex original -->       Omit      := Piece(Results[i], U, 5);
  //kt //codex original -->       Leading   := Piece(Results[i], U, 6);
  //kt //codex original -->       Trailing  := Piece(Results[i], U, 7);
  //kt //codex original -->       NewLine   := Piece(Results[i], U, 8) = '1';
  //kt //codex original -->       WrapWP    := Piece(Results[i], U, 9) = '1';
  //kt //codex original -->       Children  := Piece(Results[i], U, 10);
  //kt //codex original -->       IsChild   := Piece(Results[i], U, 11) = '1';
  //kt //codex original -->     end;
  //kt //codex original -->     Dest.Add(APrompt);
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWDX DLGDEF', [DialogName]);
    for i := 0 to BrokerResults.Count - 1 do begin
      APrompt := TPrompt.Create;
      with APrompt do
      begin
        ID        := Piece(BrokerResults[i], U, 1);
        IEN       := StrToIntDef(Piece(BrokerResults[i], U, 2), 0);
        if Length(Piece(BrokerResults[i], U, 3)) > 0 then begin
          Sequence := StrToFloat(Piece(BrokerResults[i], U, 3));
        end else begin
          Sequence := 0;
        end;
        FmtCode   := Piece(BrokerResults[i], U, 4);
        Omit      := Piece(BrokerResults[i], U, 5);
        Leading   := Piece(BrokerResults[i], U, 6);
        Trailing  := Piece(BrokerResults[i], U, 7);
        NewLine   := Piece(BrokerResults[i], U, 8) = '1';
        WrapWP    := Piece(BrokerResults[i], U, 9) = '1';
        Children  := Piece(BrokerResults[i], U, 10);
        IsChild   := Piece(BrokerResults[i], U, 11) = '1';
      end;
      Dest.Add(APrompt);
    end;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure LoadOrderPrompting(Dest: TList; ADialog: Integer);
// ID^REQ^HID^PROMPT^TYPE^DOMAIN^DEFAULT^IDFLT^HELP
var
  i: Integer;
  DialogItem: TDialogItem;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWDXM PROMPTS', [ADialog]);
  //kt //codex original -->   DialogItem := nil;
  //kt //codex original -->   with RPCBrokerV do for i := 0 to Results.Count - 1 do
  //kt //codex original -->   begin
  //kt //codex original -->     if CharAt(Results[i], 1) = '~' then
  //kt //codex original -->     begin
  //kt //codex original -->       DialogItem := TDialogItem.Create;                       // create a new dialog item
  //kt //codex original -->       with DialogItem do
  //kt //codex original -->       begin
  //kt //codex original -->         Results[i] := Copy(Results[i], 2, Length(Results[i]));
  //kt //codex original -->         ID         := Piece(Results[i], U, 1);
  //kt //codex original -->         Required   := Piece(Results[i], U, 2) = '1';
  //kt //codex original -->         Hidden     := Piece(Results[i], U, 3) = '1';
  //kt //codex original -->         Prompt     := Piece(Results[i], U, 4);
  //kt //codex original -->         DataType   := CharAt(Piece(Results[i], U, 5), 1);
  //kt //codex original -->         Domain     := Piece(Results[i], U, 6);
  //kt //codex original -->         EDefault   := Piece(Results[i], U, 7);
  //kt //codex original -->         IDefault   := Piece(Results[i], U, 8);
  //kt //codex original -->         HelpText   := Piece(Results[i], U, 9);
  //kt //codex original -->         CrossRef   := Piece(Results[i], U, 10);
  //kt //codex original -->         ScreenRef  := Piece(Results[i], U, 11);
  //kt //codex original -->         if Hidden then DataType := 'H';                       // if hidden, use 'Hidden' type
  //kt //codex original -->       end;
  //kt //codex original -->       Dest.Add(DialogItem);
  //kt //codex original -->     end;
  //kt //codex original -->     if (CharAt(Results[i], 1) = 't') and (DialogItem <> nil) then  // use last DialogItem
  //kt //codex original -->       with DialogItem do EDefault := EDefault + Copy(Results[i], 2, Length(Results[i])) + CRLF;
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWDXM PROMPTS', [ADialog]);
    DialogItem := nil;
    for i := 0 to BrokerResults.Count - 1 do begin
      if CharAt(BrokerResults[i], 1) = '~' then begin
        DialogItem := TDialogItem.Create;                       // create a new dialog item
        with DialogItem do
        begin
          BrokerResults[i] := Copy(BrokerResults[i], 2, Length(BrokerResults[i]));
          ID         := Piece(BrokerResults[i], U, 1);
          Required   := Piece(BrokerResults[i], U, 2) = '1';
          Hidden     := Piece(BrokerResults[i], U, 3) = '1';
          Prompt     := Piece(BrokerResults[i], U, 4);
          DataType   := CharAt(Piece(BrokerResults[i], U, 5), 1);
          Domain     := Piece(BrokerResults[i], U, 6);
          EDefault   := Piece(BrokerResults[i], U, 7);
          IDefault   := Piece(BrokerResults[i], U, 8);
          HelpText   := Piece(BrokerResults[i], U, 9);
          CrossRef   := Piece(BrokerResults[i], U, 10);
          ScreenRef  := Piece(BrokerResults[i], U, 11);
          if Hidden then begin
            DataType := 'H'; // if hidden, use 'Hidden' type
          end;
        end;
        Dest.Add(DialogItem);
      end;
      if (CharAt(BrokerResults[i], 1) = 't') and (DialogItem <> nil) then begin // use last DialogItem
        with DialogItem do EDefault := EDefault + Copy(BrokerResults[i], 2, Length(BrokerResults[i])) + CRLF;
      end;
    end;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

//kt //codex original --> procedure ExtractToResponses(Dest: TList; var HasObjects: boolean);
procedure ExtractToResponses(Dest: TList; var HasObjects: boolean; TempBroker: TStrings); //kt //codex 11/27/26
{ Load a list of TResponse records from the supplied RPC results. } //kt //codex 11/27/26
var
  i: Integer;
  AResponse: TResponse;
  WPContainsObjects, TxContainsObjects: boolean;
  //kt //codex original --> TempBroker: TStrings;
begin
  i := 0;
  HasObjects := FALSE;
  //kt //codex original --> TempBroker := TStringlist.Create;
  //kt //codex original --> FastAssign(RPCBrokerV.Results, TempBroker);
  //kt //codex original --> try
  with TempBroker do while i < Count do
  begin
    if CharAt(Strings[i], 1) = '~' then
    begin
      AResponse := TResponse.Create;
      with AResponse do
      begin
        PromptIEN := StrToIntDef(Piece(Copy(Strings[i], 2, 255), U, 1), 0);
        Instance := StrToIntDef(Piece(Strings[i], U, 2), 0);
        PromptID := Piece(Strings[i], U, 3);
        Inc(i);
        while (i < Count) and (CharAt(Strings[i], 1) <> '~') do
        begin
          if CharAt(Strings[i], 1) = 'i' then IValue := Copy(Strings[i], 2, 255);
          if CharAt(Strings[i], 1) = 'e' then EValue := Copy(Strings[i], 2, 255);
          if CharAt(Strings[i], 1) = 't' then
          begin
            if Length(EValue) > 0 then EValue := EValue + CRLF;
            EValue := EValue + Copy(Strings[i], 2, 255);
            IValue := TX_WPTYPE;  // signals that this is a word processing field
          end;
          Inc(i);
        end; {while i}
        if IValue <> TX_WPTYPE then ExpandOrderObjects(IValue, TxContainsObjects);
        ExpandOrderObjects(EValue, WPContainsObjects);
        HasObjects := HasObjects or WPContainsObjects or TxContainsObjects;
        Dest.Add(AResponse);
      end; {with AResponse}
    end; {if CharAt}
  end; {with TempBroker} //kt //codex 11/27/26
  //kt //codex original --> finally
    //kt //codex original --> TempBroker.Free;
  //kt //codex original --> end;
end;

procedure LoadResponses(Dest: TList; const OrderID: string; var HasObjects: boolean);
var
Transfer: boolean;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  if ((XferOuttoInOnMeds = True) or (XfInToOutNow = True)) and (CharAt(OrderID,1)='C') then Transfer := true
  else Transfer := false;
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original --> CallV('ORWDX LOADRSP', [OrderID, Transfer]);
  //kt //codex original --> ExtractToResponses(Dest, HasObjects);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWDX LOADRSP', [OrderID, Transfer]);
    ExtractToResponses(Dest, HasObjects, BrokerResults);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure PutNewOrder(var AnOrder: TOrder; ConstructOrder: TConstructOrder; OrderSource: string);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original -->   i, inc, len, numLoop, remain: Integer;
//kt //codex original -->   ocStr, tmpStr, x, y, z: string;
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'ORWDX SAVE';
//kt //codex original -->     Param[0].PType := literal;
//kt //codex original -->     Param[0].Value := Patient.DFN;  //*DFN*
//kt //codex original -->     Param[1].PType := literal;
//kt //codex original -->     Param[1].Value := IntToStr(Encounter.Provider);
//kt //codex original -->     Param[2].PType := literal;
//kt //codex original -->     (*if loc > 0 then Param[2].Value := IntToStr(Loc)
//kt //codex original -->     else Param[2].Value := IntToStr(Encounter.Location);*)
//kt //codex original -->     Param[2].Value := IntToStr(Encounter.Location);
//kt //codex original -->     Param[3].PType := literal;
//kt //codex original -->     Param[3].Value := ConstructOrder.DialogName;
//kt //codex original -->     Param[4].PType := literal;
//kt //codex original -->     Param[4].Value := IntToStr(ConstructOrder.DGroup);
//kt //codex original -->     Param[5].PType := literal;
//kt //codex original -->     Param[5].Value := IntToStr(ConstructOrder.OrderItem);
//kt //codex original -->     Param[6].PType := literal;
//kt //codex original -->     Param[6].Value := AnOrder.EditOf;        // null if new order, otherwise ORIFN of original
//kt //codex original -->     if (ConstructOrder.DGroup = IVDisp) or (ConstructOrder.DialogName = 'PSJI OR PAT FLUID OE') then
//kt //codex original -->       SetupORDIALOG(Param[7], ConstructOrder.ResponseList, True)
//kt //codex original -->     else
//kt //codex original -->       SetupORDIALOG(Param[7], ConstructOrder.ResponseList);
//kt //codex original -->     if Length(ConstructOrder.LeadText)  > 0
//kt //codex original -->       then Param[7].Mult['"ORLEAD"']  := ConstructOrder.LeadText;
//kt //codex original -->     if Length(ConstructOrder.TrailText) > 0
//kt //codex original -->       then Param[7].Mult['"ORTRAIL"'] := ConstructOrder.TrailText;
//kt //codex original -->     Param[7].Mult['"ORCHECK"'] := IntToStr(ConstructOrder.OCList.Count);
//kt //codex original -->     with ConstructOrder do for i := 0 to OCList.Count - 1 do begin
//kt //codex original -->       // put quotes around everything to prevent broker from choking
//kt //codex original -->       y := '"ORCHECK","' + Piece(OCList[i], U, 1) + '","' + Piece(OCList[i], U, 3) +
//kt //codex original -->         '","' + IntToStr(i+1) + '"';
//kt //codex original -->       //Param[7].Mult[y] := Pieces(OCList[i], U, 2, 4);
//kt //codex original -->       OCStr :=  Pieces(OCList[i], U, 2, 4);
//kt //codex original -->       len := Length(OCStr);
//kt //codex original -->       if len > 255 then begin
//kt //codex original -->         numLoop := len div 255;
//kt //codex original -->         remain := len mod 255;
//kt //codex original -->         inc := 0;
//kt //codex original -->         while inc <= numLoop do begin
//kt //codex original -->           tmpStr := Copy(OCStr, 1, 255);
//kt //codex original -->           OCStr := Copy(OCStr, 256, Length(OcStr));
//kt //codex original -->           Param[7].Mult[y + ',' + InttoStr(inc)] := tmpStr;
//kt //codex original -->           inc := inc +1;
//kt //codex original -->         end;
//kt //codex original -->         if remain > 0 then  Param[7].Mult[y + ',' + inttoStr(inc)] := OCStr;
//kt //codex original -->       end else begin
//kt //codex original -->        Param[7].Mult[y] := OCStr;
//kt //codex original -->       end;
//kt //codex original -->     end;
//kt //codex original -->     //kt //codex original --> if ConstructOrder.DelayEvent in ['A','D','T','M','O'] then
//kt //codex original -->     if CharInSet(ConstructOrder.DelayEvent, ['A','D','T','M','O']) then //kt //codex 8/30/26
//kt //codex original -->       Param[7].Mult['"OREVENT"'] := ConstructOrder.PTEventPtr;
//kt //codex original -->     if ConstructOrder.LogTime > 0
//kt //codex original -->       then Param[7].Mult['"ORSLOG"'] := FloatToStr(ConstructOrder.LogTime);
//kt //codex original -->     Param[7].Mult['"ORTS"'] := IntToStr(Patient.Specialty);  // pass in treating specialty for ORTS
//kt //codex original -->     Param[8].PType := literal;
//kt //codex original -->     Param[8].Value := ConstructOrder.DigSig;
//kt //codex original -->     if Constructorder.IsIMODialog then begin
//kt //codex original -->       Param[9].PType := literal;                       //IMO
//kt //codex original -->       Param[9].Value := FloatToStr(Encounter.DateTime);
//kt //codex original -->     end else begin
//kt //codex original -->       Param[9].PType := literal;                       //IMO
//kt //codex original -->       Param[9].Value := '';
//kt //codex original -->     end;
//kt //codex original -->     Param[10].PType := literal;
//kt //codex original -->     Param[10].Value := OrderSource;
//kt //codex original -->     Param[11].PType := literal;
//kt //codex original -->     Param[11].Value := IntToStr(Constructorder.IsEventDefaultOR);
//
//kt //codex original -->     CallBroker;
//kt //codex original -->     if Results.Count = 0 then Exit;          // error creating order
//kt //codex original -->     x := Results[0];
//kt //codex original -->     Results.Delete(0);
//kt //codex original -->     y := '';
//
//kt //codex original -->     while (Results.Count > 0) and (CharAt(Results[0], 1) <> '~') and (CharAt(Results[0], 1) <> '|') do begin
//kt //codex original -->       y := y + Copy(Results[0], 2, Length(Results[0])) + CRLF;
//kt //codex original -->       Results.Delete(0);
//kt //codex original -->     end;
//kt //codex original -->     if Length(y) > 0 then y := Copy(y, 1, Length(y) - 2);  // take off last CRLF
//kt //codex original -->     z := '';
//kt //codex original -->     if (Results.Count > 0) and (Results[0] = '|') then begin
//kt //codex original -->       Results.Delete(0);
//kt //codex original -->       while (Results.Count > 0) and (CharAt(Results[0], 1) <> '~') and (CharAt(Results[0], 1) <> '|') do begin
//kt //codex original -->         z := z + Copy(Results[0], 2, Length(Results[0]));
//kt //codex original -->         Results.Delete(0);
//kt //codex original -->       end;
//kt //codex original -->     end;
//kt //codex original -->     SetOrderFields(AnOrder, x, y, z);
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  i, inc, len, numLoop, remain: Integer;
  ocStr, tmpStr, x, y, z, Appointment: string;
  DialogParam: TParamRecord;
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  DialogParam := nil;
  try
    DialogParam := TParamRecord.Create(nil);
    SetupORDIALOG(DialogParam, ConstructOrder.ResponseList,
      (ConstructOrder.DGroup = IVDisp) or (ConstructOrder.DialogName = 'PSJI OR PAT FLUID OE'));
    if Length(ConstructOrder.LeadText) > 0 then begin
      DialogParam.Mult['"ORLEAD"'] := ConstructOrder.LeadText;
    end;
    if Length(ConstructOrder.TrailText) > 0 then begin
      DialogParam.Mult['"ORTRAIL"'] := ConstructOrder.TrailText;
    end;
    DialogParam.Mult['"ORCHECK"'] := IntToStr(ConstructOrder.OCList.Count);
    with ConstructOrder do for i := 0 to OCList.Count - 1 do begin
      // put quotes around everything to prevent broker from choking
      y := '"ORCHECK","' + Piece(OCList[i], U, 1) + '","' + Piece(OCList[i], U, 3) +
        '","' + IntToStr(i+1) + '"';
      OCStr :=  Pieces(OCList[i], U, 2, 4);
      len := Length(OCStr);
      if len > 255 then begin
        numLoop := len div 255;
        remain := len mod 255;
        inc := 0;
        while inc <= numLoop do begin
          tmpStr := Copy(OCStr, 1, 255);
          OCStr := Copy(OCStr, 256, Length(OcStr));
          DialogParam.Mult[y + ',' + InttoStr(inc)] := tmpStr;
          inc := inc +1;
        end;
        if remain > 0 then begin
          DialogParam.Mult[y + ',' + IntToStr(inc)] := OCStr;
        end;
      end else begin
        DialogParam.Mult[y] := OCStr;
      end;
    end;
    if CharInSet(ConstructOrder.DelayEvent, ['A','D','T','M','O']) then begin
      DialogParam.Mult['"OREVENT"'] := ConstructOrder.PTEventPtr;
    end;
    if ConstructOrder.LogTime > 0 then begin
      DialogParam.Mult['"ORSLOG"'] := FloatToStr(ConstructOrder.LogTime);
    end;
    DialogParam.Mult['"ORTS"'] := IntToStr(Patient.Specialty);
    Appointment := '';
    if ConstructOrder.IsIMODialog then begin
      Appointment := FloatToStr(Encounter.DateTime);
    end;
    tCallV(BrokerResults, 'ORWDX SAVE', [Patient.DFN, Encounter.Provider, Encounter.Location,
      ConstructOrder.DialogName, ConstructOrder.DGroup, ConstructOrder.OrderItem, AnOrder.EditOf,
      DialogParam, ConstructOrder.DigSig, Appointment, OrderSource, IntToStr(ConstructOrder.IsEventDefaultOR)]);

    if BrokerResults.Count = 0 then begin
      Exit;
    end;
    x := BrokerResults[0];
    BrokerResults.Delete(0);
    y := '';

    while (BrokerResults.Count > 0) and (CharAt(BrokerResults[0], 1) <> '~') and (CharAt(BrokerResults[0], 1) <> '|') do begin
      y := y + Copy(BrokerResults[0], 2, Length(BrokerResults[0])) + CRLF;
      BrokerResults.Delete(0);
    end;
    if Length(y) > 0 then begin
      SetLength(y, Length(y) - Length(CRLF));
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
  finally
    DialogParam.Free;
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function WM_PutNewOrder(OrderText: string; AutoSign:boolean; PromptForPrint:boolean):string;        //TMG 5/20/19
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original -->   i, IndexOfOrder: Integer;
//kt //codex original -->   var
//kt //codex original -->   (* inc, len, numLoop, remain: Integer; *)
//kt //codex original -->   x: string;
//kt //codex original -->   var
//kt //codex original -->   (* ocStr, tmpStr, y, z: string; *)
//kt //codex original -->   AList : Tlist;
//kt //codex original -->   j : integer;
//kt //codex original -->   OrderArray : TStringList;
//kt //codex original --> begin
//kt //codex original -->   if Patient.DFN='' then begin
//kt //codex original -->     result := 'No patient selected';
//kt //codex original -->     exit;
//kt //codex original -->   end;
//
//kt //codex original -->   with RPCBrokerV do begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'ORWDX SAVE';
//kt //codex original -->     Param[0].PType := literal;
//kt //codex original -->     Param[0].Value := Patient.DFN;  //*DFN*
//kt //codex original -->     Param[1].PType := literal;
//kt //codex original -->     Param[1].Value := User.DUZ;    //IntToStr(Encounter.Provider);
//kt //codex original -->     Param[2].PType := literal;
//kt //codex original -->     Param[2].Value := '6';
//kt //codex original -->     Param[3].PType := literal;
//kt //codex original -->     Param[3].Value := 'OR GXTEXT WORD PROCESSING ORDER';
//kt //codex original -->     Param[4].PType := literal;
//kt //codex original -->     Param[4].Value := '13';
//kt //codex original -->     Param[5].PType := literal;
//kt //codex original -->     Param[5].Value := '49';
//kt //codex original -->     Param[6].PType := literal;
//kt //codex original -->     Param[6].Value := '';        // null if new order, otherwise ORIFN of original
//
//kt //codex original -->     {if (ConstructOrder.DGroup = IVDisp) or (ConstructOrder.DialogName = 'PSJI OR PAT FLUID OE') then
//kt //codex original -->       SetupORDIALOG(Param[7], ConstructOrder.ResponseList, True)
//kt //codex original -->     else
//kt //codex original -->       SetupORDIALOG(Param[7], ConstructOrder.ResponseList);
//kt //codex original -->     if Length(ConstructOrder.LeadText)  > 0
//kt //codex original -->       then Param[7].Mult['"ORLEAD"']  := ConstructOrder.LeadText;
//kt //codex original -->     if Length(ConstructOrder.TrailText) > 0
//kt //codex original -->       then Param[7].Mult['"ORTRAIL"'] := ConstructOrder.TrailText;
//kt //codex original -->     Param[7].Mult['"ORCHECK"'] := IntToStr(ConstructOrder.OCList.Count);
//kt //codex original -->     with ConstructOrder do for i := 0 to OCList.Count - 1 do
//kt //codex original -->     begin
//kt //codex original -->       // put quotes around everything to prevent broker from choking
//kt //codex original -->       y := '"ORCHECK","' + Piece(OCList[i], U, 1) + '","' + Piece(OCList[i], U, 3) +
//kt //codex original -->         '","' + IntToStr(i+1) + '"';
//kt //codex original -->       //Param[7].Mult[y] := Pieces(OCList[i], U, 2, 4);
//kt //codex original -->       OCStr :=  Pieces(OCList[i], U, 2, 4);
//kt //codex original -->       len := Length(OCStr);
//kt //codex original -->       if len > 255 then
//kt //codex original -->         begin
//kt //codex original -->           numLoop := len div 255;
//kt //codex original -->           remain := len mod 255;
//kt //codex original -->           inc := 0;
//kt //codex original -->           while inc <= numLoop do
//kt //codex original -->             begin
//kt //codex original -->               tmpStr := Copy(OCStr, 1, 255);
//kt //codex original -->               OCStr := Copy(OCStr, 256, Length(OcStr));
//kt //codex original -->               Param[7].Mult[y + ',' + InttoStr(inc)] := tmpStr;
//kt //codex original -->               inc := inc +1;
//kt //codex original -->             end;
//kt //codex original -->           if remain > 0 then  Param[7].Mult[y + ',' + inttoStr(inc)] := OCStr;
//
//kt //codex original -->         end
//kt //codex original -->       else
//kt //codex original -->        Param[7].Mult[y] := OCStr;
//kt //codex original -->     end;
//kt //codex original -->     if ConstructOrder.DelayEvent in ['A','D','T','M','O'] then
//kt //codex original -->       Param[7].Mult['"OREVENT"'] := ConstructOrder.PTEventPtr;
//kt //codex original -->     if ConstructOrder.LogTime > 0
//kt //codex original -->       then Param[7].Mult['"ORSLOG"'] := FloatToStr(ConstructOrder.LogTime);
//kt //codex original -->     }
//kt //codex original -->     Param[7].PType := list;
//kt //codex original -->     Param[7].Mult['6,1'] := 'NOW';
//kt //codex original -->     Param[7].Mult['15,1'] := 'ORDIALOG("WP",15,1)';
//kt //codex original -->     OrderArray := TStringList.Create;
//kt //codex original -->     OrderArray.Text := OrderText;
//kt //codex original -->     LimitStringLength(OrderArray, 74);
//kt //codex original -->     for j := 0 to OrderArray.Count - 1 do begin
//kt //codex original -->       Param[7].Mult['"WP",15,1,'+inttostr(j+1)+',0'] := OrderArray[j];  // Mult[x] := WPStrings[ALine];
//kt //codex original -->     end;
//kt //codex original -->     OrderArray.Free;
//kt //codex original -->     //Param[7].Mult['"WP",15,1,'+inttostr(j)+',0'] := OrderText;
//kt //codex original -->     Param[7].Mult['"ORTS"'] := '0';
//kt //codex original -->     Param[7].Mult['"ORCHECK"'] := '0';
//kt //codex original -->     Param[7].Mult['"ORTS"'] := '0';  // pass in treating specialty for ORTS
//
//kt //codex original -->     Param[8].PType := literal;
//kt //codex original -->     Param[8].Value := '';
//kt //codex original -->     Param[9].PType := literal;                       //IMO
//kt //codex original -->     Param[9].Value := '';
//kt //codex original -->     Param[10].PType := literal;
//kt //codex original -->     Param[10].Value := '';
//kt //codex original -->     Param[11].PType := literal;
//kt //codex original -->     Param[11].Value := '0';
//
//kt //codex original -->     CallBroker;
//kt //codex original -->     if Results.Count = 0 then Exit;          // error creating order
//kt //codex original -->     x := Results[0];
//kt //codex original -->     Results.Delete(0);
//kt //codex original -->     frmOrders.RefreshToFirstItem;
//
//kt //codex original -->     if AutoSign then begin
//kt //codex original -->       AList := TList.Create();
//kt //codex original -->       IndexOfOrder := -1;
//kt //codex original -->       for i := 0 to frmOrders.lstOrders.Items.Count - 1 do begin
//kt //codex original -->         if TOrder(frmOrders.lstOrders.Items.Objects[i]).ID = piece(piece(x,'^',1),'~',2) then IndexOfOrder := i;
//kt //codex original -->       end;
//kt //codex original -->       if IndexOfOrder <> -1 then begin
//kt //codex original -->         AList.Add(frmOrders.lstOrders.Items.Objects[IndexOfOrder]);
//kt //codex original -->         if fOrdersSign.ExecuteSignOrders(AList) then begin
//kt //codex original -->           frmOrders.RefreshToFirstItem;
//kt //codex original -->         end;
//kt //codex original -->         AList.free;
//kt //codex original -->       end;
//kt //codex original -->     end;
//kt //codex original -->     Result := Results.Text;
//kt //codex original -->    end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  i, IndexOfOrder: Integer;
  OrderID: string;
  OrdersToSign: TList;
  OrderArray, BrokerResults: TStringList;
  DialogParam: TParamRecord;
begin
  if Patient.DFN = '' then begin
    Result := 'No patient selected';
    Exit;
  end;

  BrokerResults := TStringList.Create;
  DialogParam := nil;
  try
    DialogParam := TParamRecord.Create(nil);
    DialogParam.PType := list;
    DialogParam.Mult['6,1'] := 'NOW';
    DialogParam.Mult['15,1'] := 'ORDIALOG("WP",15,1)';
    OrderArray := TStringList.Create;
    try
      OrderArray.Text := OrderText;
      LimitStringLength(OrderArray, 74);
      for i := 0 to OrderArray.Count - 1 do begin
        DialogParam.Mult['"WP",15,1,' + IntToStr(i + 1) + ',0'] := OrderArray[i];
      end;
    finally
      OrderArray.Free;
    end;
    DialogParam.Mult['"ORTS"'] := '0';
    DialogParam.Mult['"ORCHECK"'] := '0';

    tCallV(BrokerResults, 'ORWDX SAVE', [Patient.DFN, uCore.User.DUZ, '6',
      'OR GXTEXT WORD PROCESSING ORDER', '13', '49', '', DialogParam, '', '', '', '0']);
    if BrokerResults.Count = 0 then begin
      Exit('');
    end;
    OrderID := Piece(Piece(BrokerResults[0], U, 1), '~', 2);
    BrokerResults.Delete(0);
    Result := BrokerResults.Text;
  finally
    DialogParam.Free;
    BrokerResults.Free;
  end;

  frmOrders.RefreshToFirstItem;
  if AutoSign then begin
    IndexOfOrder := -1;
    for i := 0 to frmOrders.lstOrders.Items.Count - 1 do begin
      if TOrder(frmOrders.lstOrders.Items.Objects[i]).ID = OrderID then begin
        IndexOfOrder := i;
      end;
    end;
    if IndexOfOrder <> -1 then begin
      OrdersToSign := TList.Create;
      try
        OrdersToSign.Add(frmOrders.lstOrders.Items.Objects[IndexOfOrder]);
        if fOrdersSign.ExecuteSignOrders(OrdersToSign) then begin
          frmOrders.RefreshToFirstItem;
        end;
      finally
        OrdersToSign.Free;
      end;
    end;
  end;
end; //kt //codex 11/27/26 -- end mod --

{ no longer used -
procedure PutNewOrderAuto(var AnOrder: TOrder; ADialog: Integer);
var
  i: Integer;
  y: string;
begin
  CallV('ORWDXM AUTOACK', [Patient.DFN, Encounter.Provider, Encounter.Location, ADialog]);
  with RPCBrokerV do if Results.Count > 0 then
  begin
    y := '';
    for i := 1 to Results.Count - 1 do
      y := y + Copy(Results[i], 2, Length(Results[i])) + CRLF;
    if Length(y) > 0 then y := Copy(y, 1, Length(y) - 2);  // take off last CRLF
    SetOrderFields(AnOrder, Results[0], y);
  end;
end;
}

function OIMessage(IEN: Integer): string;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDX MSG', [IEN]);
//kt //codex original -->   with RPCBrokerV.Results do SetString(Result, GetText, Length(Text));
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWDX MSG', [IEN]);
    Result := BrokerResults.Text;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function OrderMenuStyle: Integer;
begin
  Result := StrToIntDef(sCallV('ORWDXM MSTYLE', [nil]), 0);
end;

function ResolveScreenRef(const ARef: string): string;
begin
  Result := sCallV('ORWDXM RSCRN', [ARef]);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubSetOfOrderItems(const StartFrom: string; Direction: Integer;
//kt //codex original -->   const XRef: string): TStrings;
//kt //codex original --> { returns a pointer to a list of orderable items matching an S.xxx cross reference (for use in
//kt //codex original -->   a long list box) -  The return value is  a pointer to RPCBrokerV.Results, so the data must
//kt //codex original -->   be used BEFORE the next broker call! }
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDX ORDITM', [StartFrom, Direction, XRef]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure SubSetOfOrderItems(Dest: TStrings; const StartFrom: string; Direction: Integer; const XRef: string); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWDX ORDITM', [StartFrom, Direction, XRef]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function GetDefaultCopay(AnOrderID: string): String;
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'ORWDPS4 CPLST';
//kt //codex original -->     Param[0].PType := literal;
//kt //codex original -->     Param[0].Value := Patient.DFN;
//kt //codex original -->     Param[1].PType := list;
//kt //codex original -->     Param[1].Mult['1'] := AnOrderID;
//kt //codex original -->   end;
//kt //codex original -->   CallBroker;
//kt //codex original -->   if RPCBrokerV.Results.Count > 0 then
//kt //codex original -->     Result := RPCBrokerV.Results[0]
//kt //codex original -->   else
//kt //codex original -->     Result := '';
//kt //codex original --> end;
function GetDefaultCopay(AnOrderID: string): String; //kt //codex 11/27/26 -- begin mod --
var
  RPCParam: TParamRecord;
begin
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    RPCParam.Mult['1'] := AnOrderID;
    Result := sCallV('ORWDPS4 CPLST', [Patient.DFN, RPCParam]);
  finally
    RPCParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure SetDefaultCoPayToNewOrder(AnOrderID, CoPayInfo:string);
var
  temp,CPExems: string;
  CoPayValue: array [1..7] of Char;
  i: integer;
  RPCParam: TParamRecord; //kt //codex 11/27/26
begin
  // SC AO IR EC MST HNC CV
  CoPayValue[1] := 'N';
  CoPayValue[2] := 'N';
  CoPayValue[3] := 'N';
  CoPayValue[4] := 'N';
  CoPayValue[5] := 'N';
  CoPayValue[6] := 'N';
  CoPayValue[7] := 'N';
  temp := Pieces(CoPayInfo,'^',2,6);
  i := 1;
  while Length(Piece(temp,'^',i))>0 do
  begin
    if Piece(Piece(temp,'^',i),';',1) = 'SC' then
    begin
      if Piece( Piece(temp,'^',i),';',2) = '1' then
        CoPayValue[1] := 'C'
      else
        CopayValue[1] := 'U';
    end;
    if Piece(Piece(temp,'^',i),';',1) = 'AO' then
    begin
      if Piece( Piece(temp,'^',i),';',2) = '1' then
        CoPayValue[2] := 'C'
      else
        CopayValue[2] := 'U';
    end;
    if Piece(Piece(temp,'^',i),';',1) = 'IR' then
    begin
      if Piece( Piece(temp,'^',i),';',2) = '1' then
        CoPayValue[3] := 'C'
      else
        CopayValue[3] := 'U';
    end;
    if Piece(Piece(temp,'^',i),';',1) = 'EC' then
    begin
      if Piece( Piece(temp,'^',i),';',2) = '1' then
        CoPayValue[4] := 'C'
      else
        CopayValue[4] := 'U';
    end;
    if Piece(Piece(temp,'^',i),';',1) = 'MST' then
    begin
      if Piece( Piece(temp,'^',i),';',2) = '1' then
        CoPayValue[5] := 'C'
      else
        CopayValue[5] := 'U';
    end;
    if Piece(Piece(temp,'^',i),';',1) = 'HNC' then
    begin
      if Piece( Piece(temp,'^',i),';',2) = '1' then
        CoPayValue[6] := 'C'
      else
        CopayValue[6] := 'U';
    end;
    if Piece(Piece(temp,'^',i),';',1) = 'CV' then
    begin
      if Piece( Piece(temp,'^',i),';',2) = '1' then
        CoPayValue[7] := 'C'
      else
        CopayValue[7] := 'U';
    end;
    i := i + 1;
  end;
  CPExems := CoPayValue[1] + CoPayValue[2] + CoPayValue[3] + CoPayValue[4]
           + CoPayValue[5] + CoPayValue[6] + CoPayValue[7];
  CPExems := AnOrderId + '^' + CPExems;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'ORWDPS4 CPINFO';
//kt //codex original -->     Param[0].PType := list;
//kt //codex original -->     Param[0].Mult['1'] := CPExems;
//kt //codex original -->     CallBroker;
//kt //codex original -->   end;
  RPCParam := TParamRecord.Create(nil); //kt //codex 11/27/26 -- begin mod --
  try
    RPCParam.PType := list;
    RPCParam.Mult['1'] := CPExems;
    CallV('ORWDPS4 CPINFO', [RPCParam]);
  finally
    RPCParam.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubsetOfEntries(const StartFrom: string; Direction: Integer;
//kt //codex original -->   const XRef, GblRef, ScreenRef: string): TStrings;
//kt //codex original --> { returns a pointer to a list of file entries (for use in a long list box) -
//kt //codex original -->   The return value is  a pointer to RPCBrokerV.Results, so the data must
//kt //codex original -->   be used BEFORE the next broker call! }
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDOR LKSCRN', [StartFrom, Direction, XRef, GblRef, ScreenRef]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure SubsetOfEntries(Dest: TStrings; const StartFrom: string; Direction: Integer; const XRef, GblRef, ScreenRef: string); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWDOR LKSCRN', [StartFrom, Direction, XRef, GblRef, ScreenRef]);
end; //kt //codex 11/27/26 -- end mod --

procedure ValidateNumericStr(const x, Dom: string; var ErrMsg: string);
begin
  ErrMsg := sCallV('ORWDOR VALNUM', [x, Dom]);
  if ErrMsg = '0' then ErrMsg := '' else ErrMsg := Piece(ErrMsg, U, 2);
end;

function IsPFSSActive: boolean;
begin
  with uPFSSActive do
    if not PFSSChecked then
      begin
        PFSSActive := (sCallV('ORWPFSS IS PFSS ACTIVE?', [nil]) = '1');
        PFSSChecked := True;
      end;
  Result := uPFSSActive.PFSSActive
end;

{ Medication Calls }

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure AppendMedRoutes(Dest: TStrings);
//kt //codex original --> var
//kt //codex original -->   i: Integer;
//kt //codex original -->   x: string;
//kt //codex original --> begin
//kt //codex original -->   if uMedRoutes = nil then
//kt //codex original -->   begin
//kt //codex original -->     CallV('ORWDPS32 ALLROUTE', [nil]);
//kt //codex original -->     with RPCBrokerV do
//kt //codex original -->     begin
//kt //codex original -->       uMedRoutes := TStringList.Create;
//kt //codex original -->       FastAssign(RPCBrokerV.Results, uMedRoutes);
//kt //codex original -->       for i := 0 to Results.Count - 1 do if Length(Piece(Results[i], U, 3)) > 0 then
//kt //codex original -->       begin
//kt //codex original -->         x := Piece(Results[i], U, 1) + U + Piece(Results[i], U, 3) +
//kt //codex original -->              ' (' + Piece(Results[i], U, 2) + ')' + U + Piece(Results[i], U, 3);
//kt //codex original -->         uMedRoutes.Add(x);
//kt //codex original -->       end; {if Length}
//kt //codex original -->       SortByPiece(uMedRoutes, U, 2);
//kt //codex original -->     end; {with RPCBrokerV}
//kt //codex original -->   end; {if uMedRoutes}
//kt //codex original -->   FastAddStrings(uMedRoutes, Dest);
//kt //codex original --> end;
procedure AppendMedRoutes(Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  i: Integer;
  x: string;
  BrokerResults: TStringList;
begin
  if uMedRoutes = nil then begin
    BrokerResults := TStringList.Create;
    try
      tCallV(BrokerResults, 'ORWDPS32 ALLROUTE', [nil]);
      uMedRoutes := TStringList.Create;
      FastAssign(BrokerResults, uMedRoutes);
      for i := 0 to BrokerResults.Count - 1 do begin
        if Length(Piece(BrokerResults[i], U, 3)) > 0 then begin
          x := Piece(BrokerResults[i], U, 1) + U + Piece(BrokerResults[i], U, 3) +
               ' (' + Piece(BrokerResults[i], U, 2) + ')' + U + Piece(BrokerResults[i], U, 3);
          uMedRoutes.Add(x);
        end;
      end;
      SortByPiece(uMedRoutes, U, 2);
    finally
      BrokerResults.Free;
    end;
  end;
  FastAddStrings(uMedRoutes, Dest);
end; //kt //codex 11/27/26 -- end mod --

procedure CheckAuthForMeds(var x: string);
begin
  x := Piece(sCallV('ORWDPS32 AUTH', [Encounter.Provider]), U, 2);
end;

function DispenseMessage(AnIEN: Integer): string;
var
  x: string;
begin
  if AnIEN = uLastDispenseIEN then Result := uLastDispenseMsg else
  begin
    x := sCallV('ORWDPS32 DRUGMSG', [AnIEN]);
    uLastDispenseIEN := AnIEN;
    uLastDispenseMsg := Piece(x, U, 1);
    uLastQuantityMsg := Piece(x, U, 2);
    Result := uLastDispenseMsg;
  end;
end;

function QuantityMessage(AnIEN: Integer): string;
var
  x: string;
begin
  if AnIEN = uLastDispenseIEN then Result := uLastQuantityMsg else
  begin
    x := sCallV('ORWDPS32 DRUGMSG', [AnIEN]);
    uLastDispenseIEN := AnIEN;
    uLastDispenseMsg := Piece(x, U, 1);
    uLastQuantityMsg := Piece(x, U, 2);
    Result := uLastQuantityMsg;
  end;
end;

function RequiresCopay(DispenseDrug: Integer): Boolean;
begin
  Result := sCallV('ORWDPS32 SCSTS', [Patient.DFN, DispenseDrug]) = '1';
end;

procedure LoadFormularyAlt(AList: TStringList; AnIEN: Integer; PSType: Char);
begin
  //kt //codex original --> CallV('ORWDPS32 FORMALT', [AnIEN, PSType]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, AList);
  tCallV(AList, 'ORWDPS32 FORMALT', [AnIEN, PSType]); //kt //codex 11/27/26
end;

procedure LookupRoute(const AName: string; var ID, Abbreviation: string);
var
  x: string;
begin
  x := sCallV('ORWDPS32 VALROUTE', [AName]);
  ID := Piece(x, U, 1);
  Abbreviation := Piece(x, U, 2);
end;

function MedIsSupply(AnIEN: Integer): Boolean;
begin
  Result := sCallV('ORWDPS32 ISSPLY', [AnIEN]) = '1';
end;

function MedTypeIsIV(AnIEN: Integer): Boolean;
begin
  Result := sCallV('ORWDPS32 MEDISIV', [AnIEN]) = '1';
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ODForMedIn: TStrings;
//kt //codex original --> { Returns init values for inpatient meds dialog.  The results must be used immediately. }
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDPS32 DLGSLCT', [PST_UNIT_DOSE, patient.dfn, patient.location]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure ODForMedIn(Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWDPS32 DLGSLCT', [PST_UNIT_DOSE, patient.dfn, patient.location]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ODForIVFluids: TStrings;
//kt //codex original --> { Returns init values for IV Fluids dialog.  The results must be used immediately. }
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDPS32 DLGSLCT', [PST_IV_FLUIDS, patient.dfn, patient.location]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure ODForIVFluids(Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWDPS32 DLGSLCT', [PST_IV_FLUIDS, patient.dfn, patient.location]);
end; //kt //codex 11/27/26 -- end mod --

function AmountsForIVFluid(AnIEN: Integer; FluidType: Char): string;
begin
  Result := sCallV('ORWDPS32 IVAMT', [AnIEN, FluidType]);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ODForMedOut: TStrings;
//kt //codex original --> { Returns init values for outpatient meds dialog.  The results must be used immediately. }
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDPS32 DLGSLCT', [PST_OUTPATIENT, patient.dfn, patient.location]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure ODForMedOut(Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWDPS32 DLGSLCT', [PST_OUTPATIENT, patient.dfn, patient.location]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function OIForMedIn(AnIEN: Integer): TStrings;
//kt //codex original --> { Returns init values for inpatient meds order item.  The results must be used immediately. }
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDPS32 OISLCT', [AnIEN, PST_UNIT_DOSE, Patient.DFN]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure OIForMedIn(Dest: TStrings; AnIEN: Integer); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWDPS32 OISLCT', [AnIEN, PST_UNIT_DOSE, Patient.DFN]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function OIForMedOut(AnIEN: Integer): TStrings;
//kt //codex original --> { Returns init values for outpatient meds order item.  The results must be used immediately. }
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDPS32 OISLCT', [AnIEN, PST_OUTPATIENT, Patient.DFN]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure OIForMedOut(Dest: TStrings; AnIEN: Integer); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWDPS32 OISLCT', [AnIEN, PST_OUTPATIENT, Patient.DFN]);
end; //kt //codex 11/27/26 -- end mod --

function RatedDisabilities: string;
{ Returns a list of rated disabilities, if any, for a patient }
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWPCE SCDIS', [Patient.DFN]);
  //kt //codex original -->   Result := RPCBrokerV.Results.Text;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWPCE SCDIS', [Patient.DFN]);
    Result := BrokerResults.Text;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ValidateIVRate(var x: string);
begin
  x := sCallV('ORWDPS32 VALRATE', [x]);
end;

//function ValidIVRate(const x: string): Boolean;
//{ returns true if the text entered as the IV rate is valid }
//begin
//  Result := sCallV('ORWDPS32 VALRATE', [x]) = '1';
//end;

function ValidSchedule(const x: string; PSType: Char = 'I'): Integer;
{ returns 1 if schedule is valid, 0 if schedule is not valid, -1 pharmacy routine not there }
begin
  Result := StrToIntDef(sCallV('ORWDPS32 VALSCH', [x, PSType]), -1);
end;

function ValidQuantity(const x: string): Boolean;
{ returns true if the text entered as the quantity is valid }
begin
  Result := sCallV('ORWDPS32 VALQTY', [Trim(x)]) = '1';
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ODForVitals: TStrings;
//kt //codex original --> { Returns init values for vitals dialog.  The results must be used immediately. }
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDOR VMSLCT', [nil]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure ODForVitals(Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWDOR VMSLCT', [nil]);
end; //kt //codex 11/27/26 -- end mod --

initialization
  uLastDispenseIEN := 0;
  uLastDispenseMsg := '';

finalization
  if uMedRoutes <> nil then uMedRoutes.Free;

end.
