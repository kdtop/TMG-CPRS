unit rMeds;

{$O-}

interface

uses SysUtils, Classes, ORFn, ORNet, uCore, uConst;

type
  TMedListRec = class
  public
    PharmID:   string;
    OrderID:   string;
    Instruct:  string;
    StartDate: TFMDateTime;
    StopDate:  TFMDateTime;
    Status:    string;
    Refills:   string;
    Inpatient: Boolean;
    NonVAMed:  Boolean;
    IVFluid:   Boolean;
    SrvSeq:    Integer;
    LastFill:  TFMDateTime;
    Location:   String;
    Drug:      String;
    //Action:    Integer;
  end;

procedure ClearMedList(AList: TList);
//kt //codex original --> function DetailMedLM(ID: string): TStrings;
procedure DetailMedLM(ID: string; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function MedAdminHistory(OrderID: string): TStrings;
procedure MedAdminHistory(OrderID: string; Dest: TStrings; Append: Boolean = False); //kt //codex 11/27/26
function MedStatusGroup(const s: string): Integer;
procedure LoadActiveMedLists(InPtMeds, OutPtMeds, NonVAMeds: TList; var view: integer; var DateRange: string);
function GetNewDialog: string;
function PickUpDefault: string;
procedure Refill(AnOrderID, PickUpAt: string);
function IsFirstDoseNowOrder(OrderID: string): boolean;
function GetMedStatus(MedID: TStringList): boolean;

implementation

procedure ClearMedList(AList: TList);
var
  i: Integer;
begin
  if Assigned(AList) then with AList do
  begin
    for i := 0 to Count - 1 do
      if Assigned(Items[i]) then TMedListRec(Items[i]).Free;
    Clear;
  end;
  //with AList do for i := 0 to Count - 1 do with TMedListRec(Items[i]) do Free;
  //AList.Clear;
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function DetailMedLM(ID: string): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWPS DETAIL', [Patient.DFN, UpperCase(ID)]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure DetailMedLM(ID: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWPS DETAIL', [Patient.DFN, UpperCase(ID)]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function MedAdminHistory(OrderID: string): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWPS MEDHIST', [Patient.DFN, OrderID]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure MedAdminHistory(OrderID: string; Dest: TStrings; Append: Boolean); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  if Append then begin
    BrokerResults := TStringList.Create;
    try
      tCallV(BrokerResults, 'ORWPS MEDHIST', [Patient.DFN, OrderID]);
      FastAddStrings(BrokerResults, Dest);
    finally
      BrokerResults.Free;
    end;
  end else begin
    tCallV(Dest, 'ORWPS MEDHIST', [Patient.DFN, OrderID]);
  end;
end; //kt //codex 11/27/26 -- end mod --

function MedStatusGroup(const s: string): Integer;
const
  MG_ACTIVE  = '^ACTIVE^REFILL^HOLD^SUSPENDED^PROVIDER HOLD^ON CALL^';
  MG_PENDING = '^NON-VERIFIED^DRUG INTERACTIONS^INCOMPLETE^PENDING^';
  MG_NONACT  = '^DONE^EXPIRED^DISCONTINUED^DELETED^DISCONTINUED BY PROVIDER' +
               '^DISCONTINUED (EDIT)^REINSTATED^RENEWED^';
begin
  Result := MED_ACTIVE;
  if Pos(U+UpperCase(s)+U, MG_PENDING) > 0 then Result := MED_PENDING;
  if Pos(U+UpperCase(s)+U, MG_NONACT)  > 0 then Result := MED_NONACTIVE;
end;

procedure SetMedFields(AMed: TMedListRec; const x, y: string);
{          1     2      3     4       5     6       7       8        9      10     11
{ Pieces: Typ^PharmID^Drug^InfRate^StopDt^RefRem^TotDose^UnitDose^OrderID^Status^LastFill  }
begin
  with AMed do
  begin
    PharmID   := Piece(x, U, 2);
    OrderID   := Piece(x, U, 9);
    Instruct  := TrimRight(y);
    StopDate  := MakeFMDateTime(Piece(x, U, 5));
    Status    := MixedCase(Piece(x, U, 10));
    Refills   := Piece(x, U, 6);
   if ( Piece(Piece(x, U, 2), ';', 2) = 'I' )
       or (Piece(Piece(x, U, 2), ';', 2) = 'C') then
         Inpatient := True
     else
       Inpatient := False;
    NonVAMed  := Piece(x, U, 1) = '~NV';
    if NonVAMed then
        Instruct := 'Non-VA  ' + Instruct;
    IVFluid   := Piece(x, U, 1) = '~IV';
    SrvSeq    := 0;
    LastFill  := MakeFMDateTime(Piece(x, U, 11));
    Location  := Piece(Piece(x,U,1),':',2);
    //LocationID := StrToIntDef(Piece(Piece(x,U,1),':',3),0);
  end;
end;

function ByStatusThenStop(Item1, Item2: Pointer): Integer;
{ < 0 if Item1 is less and Item2, 0 if they are equal and > 0 if Item1 is greater than Item2 }
var
  Status1, Status2: Integer;
  loc1, loc2: string;
  Med1, Med2: TMedListRec;
begin
  Med1 := TMedListRec(Item1);
  Med2 := TMedListRec(Item2);
  loc1 := Med1.Location;
  loc2 := Med2.Location;
  Status1 := MedStatusGroup(Med1.Status);
  Status2 := MedStatusGroup(Med2.Status);
  if ( compareText(loc1,loc2)>0 ) then Result := -1
  else if ( compareText(loc1,loc2)<0 ) then Result := 1
  else if Status1 < Status2 then Result := -1
  else if Status1 > Status2 then Result := 1
  else if Med1.StopDate > Med2.StopDate then Result := -1
  else if Med1.StopDate < Med2.StopDate then Result := 1
  else if Med1.SrvSeq < Med2.SrvSeq then Result := -1
  else if Med1.SrvSeq > Med2.SrvSeq then Result := 1
  else Result := 0;
end;

function ByStatusThenLocation(Item1, Item2: Pointer): Integer;
{ < 0 if Item1 is less and Item2, 0 if they are equal and > 0 if Item1 is greater than Item2 }
var
  //Status1, Status2: Integer;
  loc1, loc2: string;
  Med1, Med2: TMedListRec;
begin
  Med1 := TMedListRec(Item1);
  Med2 := TMedListRec(Item2);
  loc1 := Med1.Location;
  loc2 := Med2.Location;
  //Status1 := MedStatusGroup(Med1.Status);
  //Status2 := MedStatusGroup(Med2.Status);
  if (compareText(Med1.Status,Med2.Status) >0) then Result := 1
  else if (compareText(Med1.Status,Med2.Status) <0) then Result := -1
  else if ( compareText(loc1,loc2)>0 ) then Result := -1
  else if ( compareText(loc1,loc2)<0 ) then Result := 1
  else if (compareText(Med1.Drug,Med2.Drug) >0) then Result := 1
  else if (compareText(Med1.Drug,Med2.Drug) <0) then Result := -1
  //else if Med1.StopDate > Med2.StopDate then Result := -1
  //else if Med1.StopDate < Med2.StopDate then Result := 1
  //else if Med1.SrvSeq < Med2.SrvSeq then Result := -1
  //else if Med1.SrvSeq > Med2.SrvSeq then Result := 1
  else Result := 0;
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure LoadActiveMedLists(InPtMeds, OutPtMeds, NonVAMeds: TList; var view: integer; var DateRange: string);
//kt //codex original --> var
//kt //codex original -->   idx, ASeq: Integer;
//kt //codex original -->   x, y: string;
//kt //codex original -->   ClinMeds, tmpInPtMeds: TList;
//kt //codex original -->   AMed: TMedListRec;
//kt //codex original --> begin
//kt //codex original -->   //Check for CQ 9814 this should prevent an M error is DFn is not defined.
//kt //codex original -->   if patient=nil then exit;
//kt //codex original -->   if patient.DFN='' then exit;
//kt //codex original -->   ClinMeds := TList.Create;           //IMO new
//kt //codex original -->   tmpInPtMeds := TList.Create;        //IMO new
//kt //codex original -->   ClearMedList(InPtMeds);
//kt //codex original -->   ClearMedList(OutPtMeds);
//kt //codex original -->   ClearMedList(NonVAMeds);
//kt //codex original -->   CallV('ORWPS ACTIVE', [Patient.DFN, User.DUZ, view, '1']);
//kt //codex original -->   ASeq := 0;
//kt //codex original -->   if (view = 0) and (RPCBrokerV.Results.Count > 0) then
//kt //codex original -->     view := StrToIntDef(Piece(RPCBrokerV.Results.Strings[0], U, 1), 0);
//kt //codex original -->   DateRange := Piece(RPCBrokerV.Results.Strings[0], U, 2);
//kt //codex original -->   with RPCBrokerV do while Results.Count > 0 do
//kt //codex original -->   begin
//kt //codex original -->     x := Results[0];
//kt //codex original -->     Results.Delete(0);
//kt //codex original -->     if CharAt(x, 1) <> '~' then Continue;        // only happens if out of synch
//kt //codex original -->     y := '';
//kt //codex original -->     while (Results.Count > 0) and (CharAt(Results[0], 1) <> '~') do
//kt //codex original -->     begin
//kt //codex original -->       if CharAt(Results[0], 1) = '\' then y := y + CRLF;
//kt //codex original -->       y := y + Copy(Results[0], 2, Length(Results[0])) + ' ';
//kt //codex original -->       Results.Delete(0);
//kt //codex original -->     end;
//kt //codex original -->     AMed := TMedListRec.Create;
//kt //codex original -->     SetMedFields(AMed, x, y);
//kt //codex original -->     Inc(ASeq);
//kt //codex original -->     AMed.SrvSeq := ASeq;
//kt //codex original -->     if (AMed.Inpatient) then
//kt //codex original -->     begin
//kt //codex original -->       tmpInPtMeds.Add(AMed);
//kt //codex original -->       //if (Copy(x,2,2)='CP') then tmpInPtMeds.Add(AMed);
//kt //codex original -->      // if (Copy(x,2,2)='CP') and ((view = 2) or (view = 0)) then ClinMeds.Add(AMed)
//kt //codex original -->      // else tmpInPtMeds.Add(AMed);
//kt //codex original -->     end
//kt //codex original -->     else
//kt //codex original -->     if  AMed.NonVAMed then
//kt //codex original -->         NonVAMeds.Add(AMed)
//kt //codex original -->     else
//kt //codex original -->        OutPtMeds.Add(AMed);
//kt //codex original -->   end;
//kt //codex original -->  // 12-4 if view <> 1 then ClinMeds.Sort(ByStatusThenStop);
//kt //codex original -->  // 12-4 if view = 1 then tmpInPtMeds.Sort(ByStatusThenLocation)
//kt //codex original -->  // 12-4 else tmpInPtMeds.Sort(ByStatusThenStop);
//kt //codex original -->   //tmpInPtMeds.Sort(ByStatusThenStop);                           //IMO
//kt //codex original -->  //12-4 if view <> 1 then InPtMeds.Assign(ClinMeds);
//kt //codex original -->   for idx := 0 to tmpInPtMeds.Count - 1 do
//kt //codex original -->     InPtMeds.Add(TMedListRec(tmpInPtMeds.Items[idx]));
//kt //codex original -->   //if view <> 1 then OutPtMeds.Sort(ByStatusThenStop)
//kt //codex original -->   //else OutPtMeds.Sort(ByStatusThenLocation);
//kt //codex original -->  //12-4 if view <> 1 then NonVAMeds.Sort(ByStatusThenStop)
//kt //codex original -->  //12-4 else NonVAMeds.Sort(ByStatusThenLocation);
//kt //codex original -->   if Assigned(ClinMeds) then FreeAndNil(ClinMeds);
//kt //codex original -->   if Assigned(tmpInPtMeds) then FreeAndNil(tmpInPtMeds);
//kt //codex original --> end;
procedure LoadActiveMedLists(InPtMeds, OutPtMeds, NonVAMeds: TList; var view: integer; var DateRange: string); //kt //codex 11/27/26 -- begin mod --
var
  idx, ASeq: Integer;
  x, y: string;
  TmpInPtMeds: TList;
  BrokerResults: TStringList;
  AMed: TMedListRec;
begin
  // CQ 9814: avoid calling VistA when no patient is selected.
  if Patient = nil then begin
    Exit;
  end;
  if Patient.DFN = '' then begin
    Exit;
  end;
  ClearMedList(InPtMeds);
  ClearMedList(OutPtMeds);
  ClearMedList(NonVAMeds);
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWPS ACTIVE', [Patient.DFN, User.DUZ, view, '1']);
    if BrokerResults.Count = 0 then begin
      DateRange := '';
      Exit;
    end;
    if view = 0 then begin
      view := StrToIntDef(Piece(BrokerResults[0], U, 1), 0);
    end;
    DateRange := Piece(BrokerResults[0], U, 2);
    ASeq := 0;
    TmpInPtMeds := TList.Create;
    try
      while BrokerResults.Count > 0 do begin
        x := BrokerResults[0];
        BrokerResults.Delete(0);
        if CharAt(x, 1) <> '~' then begin
          Continue;
        end;
        y := '';
        while (BrokerResults.Count > 0) and (CharAt(BrokerResults[0], 1) <> '~') do begin
          if CharAt(BrokerResults[0], 1) = '\' then begin
            y := y + CRLF;
          end;
          y := y + Copy(BrokerResults[0], 2, Length(BrokerResults[0])) + ' ';
          BrokerResults.Delete(0);
        end;
        AMed := TMedListRec.Create;
        SetMedFields(AMed, x, y);
        Inc(ASeq);
        AMed.SrvSeq := ASeq;
        if AMed.Inpatient then begin
          TmpInPtMeds.Add(AMed);
        end else if AMed.NonVAMed then begin
          NonVAMeds.Add(AMed);
        end else begin
          OutPtMeds.Add(AMed);
        end;
      end;
      for idx := 0 to TmpInPtMeds.Count - 1 do begin
        InPtMeds.Add(TmpInPtMeds.Items[idx]);
      end;
    finally
      TmpInPtMeds.Free;
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function GetNewDialog: string;
{ get dialog for new medications depending on patient being inpatient or outpatient }
begin
  Result := sCallV('ORWPS1 NEWDLG', [Patient.Inpatient]);
end;

function PickUpDefault: string;
{ returns 'C', 'W', or 'M' for location to pickup refill }
begin
  Result := sCallV('ORWPS1 PICKUP', [nil]);
end;

procedure Refill(AnOrderID, PickUpAt: string);
{ sends request for refill to pharmacy }
begin
  CallV('ORWPS1 REFILL', [AnOrderID, PickUpAt, Patient.DFN, Encounter.Provider, Encounter.Location]);
end;

function IsFirstDoseNowOrder(OrderID: string): boolean;
begin
  Result := SCallV('ORWDXR ISNOW',[OrderID])= '1';
end;

function GetMedStatus(MedID: TStringList): boolean;
begin
 Result := SCallV('ORWDX1 STCHANGE',[Patient.DFN, MedID])= '1';
end;

end.
