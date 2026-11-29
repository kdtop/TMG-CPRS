unit rODDiet;

interface

uses SysUtils, Windows, Classes, ORNet, ORFn, uCore, uConst, rOrders;

type
  TOutpatientPatchInstalled = record
    PatchInstalled: boolean;
    PatchChecked: boolean;
  end;

  TUserHasFHAUTHKey = record
    UserHasKey: boolean;
    KeyChecked: boolean;
  end;

  TDietParams = record
    Tray: Boolean;
    Cafeteria: Boolean;
    DiningRm: Boolean;
    Bagged: Boolean;
    RegIEN: Integer;
    NPOIEN: Integer;
    EarlyIEN: string;
    LateIEN: string;
    CurTF:  string;
    BTimes: string;
    NTimes: string;
    ETimes: string;
    Alarms: string;
    OPMaxDays: integer;
    OPDefaultDiet: integer;
  end;

function CurrentDietText: string;
function DietAttributes(OI: Integer): string;
function ExpandedQuantity(Product, Strength: Integer; const Qty: string): string;
procedure LoadDietParams(var DietParams: TDietParams; ALocation: string);
procedure AppendTFProducts(Dest: TStrings);
//kt //codex original --> function SubSetOfDiets(const StartFrom: string; Direction: Integer): TStrings;
procedure SubSetOfDiets(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function SubSetOfOPDiets: TStrings;
procedure AppendOPDiets(Dest: TStrings); //kt //codex 11/27/26
procedure OrderLateTray(NewOrder: TOrder; Meal: Char; const MealTime: string; Bagged: Boolean);
function IsolationID: string;
function CurrentIsolation: string;
procedure LoadIsolations(Dest: TStrings);
procedure LoadDietQuickList(Dest: TStrings; const GroupID: string);
function DietDialogType(GroupIEN: Integer): Char;
function OutpatientPatchInstalled: boolean;
function UserHasFHAUTHKey: boolean;
procedure GetCurrentRecurringOPMeals(Dest: TStrings; MealType: string = '');
function OutpatientLocationConfigured(ALocation: string): boolean;


implementation

uses TRPCB, rMisc, rCore;

var
  uOutpatientPatchInstalled: TOutpatientPatchInstalled;
  uUserHasFHAUTHKey: TUserHasFHAUTHKey;

function DietAttributes(OI: Integer): string;
var
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original --> CallV('ORWDFH ATTR', [OI]);
  //kt //codex original --> Result := RPCBrokerV.Results[0];
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWDFH ATTR', [OI]);
    Result := BrokerResults[0];
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure LoadDietParams(var DietParams: TDietParams; ALocation: string);
var
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWDFH PARAM', [Patient.DFN, ALocation]);
  //kt //codex original -->   with RPCBrokerV, DietParams do
  //kt //codex original -->   begin
  //kt //codex original -->     if Results.Count > 0 then
  //kt //codex original -->     begin
  //kt //codex original -->       BTimes := Pieces(Results[0], U,  1,  6);
  //kt //codex original -->       NTimes := Pieces(Results[0], U,  7, 12);
  //kt //codex original -->       ETimes := Pieces(Results[0], U, 13, 18);
  //kt //codex original -->     end;
  //kt //codex original -->     if Results.Count > 1 then
  //kt //codex original -->     begin
  //kt //codex original -->       Alarms := Pieces(Results[1], U, 1, 6);
  //kt //codex original -->       Bagged := Piece(Results[1], U, 10) = 'Y';
  //kt //codex original -->     end;
  //kt //codex original -->     if Results.Count > 2 then
  //kt //codex original -->     begin
  //kt //codex original -->       Tray      := Pos('T', Results[2]) > 0;
  //kt //codex original -->       Cafeteria := Pos('C', Results[2]) > 0;
  //kt //codex original -->       DiningRm  := Pos('D', Results[2]) > 0;
  //kt //codex original -->       RegIEN    := StrToIntDef(Piece(Results[2], U, 2), 0);
  //kt //codex original -->       NPOIEN    := StrToIntDef(Piece(Results[2], U, 3), 0);
  //kt //codex original -->       EarlyIEN  := Piece(Results[2], U, 4);
  //kt //codex original -->       LateIEN   := Piece(Results[2], U, 5);
  //kt //codex original -->       CurTF     := Piece(Results[2], U, 6);
  //kt //codex original -->     end;
  //kt //codex original -->     if (not Tray) and (not Cafeteria) and (not DiningRm) then Tray := True;
  //kt //codex original -->     if Results.Count > 3 then
  //kt //codex original -->       OPMaxDays := StrToIntDef(Results[3], 30)
  //kt //codex original -->     else
  //kt //codex original -->       OPMaxDays := 30;
  //kt //codex original -->     if Results.Count > 4 then
  //kt //codex original -->       OPDefaultDiet := StrToIntDef(Results[4], 0)
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWDFH PARAM', [Patient.DFN, ALocation]);
    with DietParams do
    begin
      if BrokerResults.Count > 0 then begin
        BTimes := Pieces(BrokerResults[0], U,  1,  6);
        NTimes := Pieces(BrokerResults[0], U,  7, 12);
        ETimes := Pieces(BrokerResults[0], U, 13, 18);
      end;
      if BrokerResults.Count > 1 then begin
        Alarms := Pieces(BrokerResults[1], U, 1, 6);
        Bagged := Piece(BrokerResults[1], U, 10) = 'Y';
      end;
      if BrokerResults.Count > 2 then begin
        Tray      := Pos('T', BrokerResults[2]) > 0;
        Cafeteria := Pos('C', BrokerResults[2]) > 0;
        DiningRm  := Pos('D', BrokerResults[2]) > 0;
        RegIEN    := StrToIntDef(Piece(BrokerResults[2], U, 2), 0);
        NPOIEN    := StrToIntDef(Piece(BrokerResults[2], U, 3), 0);
        EarlyIEN  := Piece(BrokerResults[2], U, 4);
        LateIEN   := Piece(BrokerResults[2], U, 5);
        CurTF     := Piece(BrokerResults[2], U, 6);
      end;
      if (not Tray) and (not Cafeteria) and (not DiningRm) then begin
        Tray := True;
      end;
      if BrokerResults.Count > 3 then begin
        OPMaxDays := StrToIntDef(BrokerResults[3], 30);
      end else begin
        OPMaxDays := 30;
      end;
      if BrokerResults.Count > 4 then begin
        OPDefaultDiet := StrToIntDef(BrokerResults[4], 0);
      end;
    end;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

function CurrentDietText: string;
var
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original --> CallV('ORWDFH TXT', [Patient.DFN]);
  //kt //codex original --> Result := RPCBrokerV.Results.Text;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWDFH TXT', [Patient.DFN]);
    Result := BrokerResults.Text;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

function CurrentTFText(const IENStr: string): string;
begin
end;

procedure AppendTFProducts(Dest: TStrings);
var
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original --> CallV('ORWDFH TFPROD', [nil]);
  //kt //codex original --> FastAddStrings(RPCBrokerV.Results, Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWDFH TFPROD', [nil]);
    FastAddStrings(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

function ExpandedQuantity(Product, Strength: Integer; const Qty: string): string;
begin
  Result := '';
  if (Product = 0) or (Strength = 0) or (Length(Qty) = 0) then Exit;
  Result := sCallV('ORWDFH QTY2CC', [Product, Strength, Qty]);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubSetOfDiets(const StartFrom: string; Direction: Integer): TStrings;
//kt //codex original --> { returns a pointer to a list of orderable items matching an S.xxx cross reference (for use in
//kt //codex original -->   a long list box) -  The return value is  a pointer to RPCBrokerV.Results, so the data must
//kt //codex original -->   be used BEFORE the next broker call! }
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDFH DIETS', [StartFrom, Direction]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure SubSetOfDiets(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWDFH DIETS', [StartFrom, Direction]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubSetOfOPDiets: TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDFH OPDIETS', [nil]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure AppendOPDiets(Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWDFH OPDIETS', [nil]);
    FastAddStrings(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure OrderLateTray(NewOrder: TOrder; Meal: Char; const MealTime: string; Bagged: Boolean);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDFH ADDLATE', [Patient.DFN, Encounter.Provider, Encounter.Location, Meal, MealTime, Bagged]);
//kt //codex original -->   SetOrderFromResults(NewOrder);
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWDFH ADDLATE', [Patient.DFN, Encounter.Provider, Encounter.Location, Meal, MealTime, Bagged]);
    SetOrderFromResults(NewOrder, BrokerResults);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function IsolationID: string;
begin
  Result := sCallV('ORWDFH ISOIEN', [nil]);
end;

function CurrentIsolation: string;
begin
  Result := sCallV('ORWDFH CURISO', [Patient.DFN]);
end;

procedure LoadIsolations(Dest: TStrings);
begin
  //kt //codex original --> CallV('ORWDFH ISOLIST', [nil]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORWDFH ISOLIST', [nil]); //kt //codex 11/27/26
end;

procedure LoadDietQuickList(Dest: TStrings; const GroupID: string);
begin
  //kt //codex original --> CallV('ORWDXQ GETQLST', [GroupID, 'Q']);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORWDXQ GETQLST', [GroupID, 'Q']); //kt //codex 11/27/26
end;

function DietDialogType(GroupIEN: Integer): Char;
begin
  Result := CharAt(sCallV('ORWDFH FINDTYP', [GroupIEN]), 1);
  //kt //codex original --> if not (Result in ['A', 'D', 'E', 'N', 'P', 'T', 'M']) then Result := 'D';
  if not (CharInSet(Result, ['A', 'D', 'E', 'N', 'P', 'T', 'M'])) then Result := 'D'; //kt //codex 8/30/26
end;

function OutpatientPatchInstalled: boolean;
begin
  with uOutpatientPatchInstalled do
    if not PatchChecked then
      begin
        //PatchInstalled := True;
        { TODO -oRich V. -cOutpatient Meals : Uncomment when available }
        PatchInstalled := (PackageVersion('FH') >= '5.5');
        PatchChecked := True;
      end;
  Result := uOutpatientPatchInstalled.PatchInstalled;
end;

function UserHasFHAUTHKey: boolean;
begin
  with uUserHasFHAUTHKey do
    if not KeyChecked then
      begin
        UserHasKey := HasSecurityKey('FHAUTH');
        KeyChecked := True;
      end;
  Result := uUserHasFHAUTHKey.UserHasKey;
end;

procedure GetCurrentRecurringOPMeals(Dest: TStrings; MealType: string = '');
begin
  //kt //codex original --> CallV('ORWDFH CURRENT MEALS', [Patient.DFN, MealType]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORWDFH CURRENT MEALS', [Patient.DFN, MealType]); //kt //codex 11/27/26
  MixedCaseList(Dest);
end;

function OutpatientLocationConfigured(ALocation: string): boolean;
begin
  Result := (sCallV('ORWDFH NFSLOC READY', [ALocation]) = '1');
end;

end.
