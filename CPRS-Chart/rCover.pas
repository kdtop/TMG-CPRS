unit rCover;

interface

uses SysUtils, Windows, Classes, ORNet, ORFn, uConst, extctrls, ORCtrls, fFrame;

type
  TCoverSheetList = class(TObject)
  private
    FPanel: TList;
    FLabel: TList;
    FListBox: TList;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Add(APanel: TPanel; ALabel: TOROffsetLabel; AListBox: TORListBox);
    function CVpln(index: integer): TPanel;
    function CVlbl(index: integer): TOROffsetLabel;
    function CVlst(index: integer): TORListBox;
  end;

//kt //codex original --> function DetailGeneric(IEN: integer; ID, aRPC: string): TStrings;
procedure DetailGeneric(IEN: integer; ID, aRPC: string; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function DetailProblem(IEN: Integer): TStrings;
procedure DetailProblem(IEN: Integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function DetailAllergy(IEN: Integer): TStrings;
procedure DetailAllergy(IEN: Integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function DetailPosting(ID: string): TStrings;
procedure DetailPosting(ID: string; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function DetailMed(ID: string): TStrings;
procedure DetailMed(ID: string; Dest: TStrings); //kt //codex 11/27/26
procedure LoadCoverSheetList(Dest: TStrings);
procedure ListGeneric(Dest: TStrings; ARpc: String; ACase, AInvert: Boolean;
  ADatePiece: integer; ADateFormat, AParam1, ADetail, AID: String);
procedure ListActiveProblems(Dest: TStrings);
procedure ListAllergies(Dest: TStrings);
procedure ListPostings(Dest: TStrings);
procedure ListReminders(Dest: TStrings);
procedure ListActiveMeds(Dest: TStrings);
procedure ListCoverSheetMedications(Dest: TStrings); //kt //codex 12/21/26
procedure ListRecentLabs(Dest: TStrings);
procedure ListVitals(Dest: TStrings);
procedure ListVisits(Dest: TStrings);
procedure LoadDemographics(Dest: TStrings);

function StartCoverSheet(const IPAddress: string; const AHandle: HWND;
                         const DontDo: string; const NewReminders: boolean): string;
procedure StopCoverSheet(const ADFN, IPAddress: string; AHandle: HWND);  //*DFN*
procedure ListAllBackGround(var Done: Boolean; DestProb, DestCWAD, DestMeds, DestRmnd, DestLabs,
  DestVitl, DestVsit: TStrings; const IPAddr: string; AHandle: HWND);
function NoDataText(Reminders: boolean): string;
function DoesHTMLFacesheetExist: Boolean;  //TMG added entire function
procedure LoadHTMLDemographics(Dest: TStrings);  //TMG added entire function

implementation

uses rCore, uCore, rMeds, uReminders
     ,uTMGUtil;  //kt TMG added  1/16/17

procedure TCoverSheetList.Add(APanel: TPanel; ALabel: TOROffsetLabel; AListBox: TORListBox);
begin
  FPanel.Add(APanel);
  FLabel.Add(ALabel);
  FListBox.Add(AListBox);
end;

constructor TCoverSheetList.Create;
begin
  FPanel := TList.Create;
  FLabel := TList.Create;
  FListBox := TList.Create;
end;

destructor TCoverSheetList.Destroy;
begin
  FPanel.Free;
  FLabel.Free;
  FListBox.Free;
  inherited;
end;

function TCoverSheetList.CVpln(index: integer): TPanel;
begin
  Result := TPanel(FPanel[index]);
end;

function TCoverSheetList.CVlbl(index: integer): TOROffsetLabel;
begin
  Result := TOROffsetLabel(FLabel[index]);
end;

function TCoverSheetList.CVlst(index: integer): TORListBox;
begin
  Result := TORListBox(FListBox[index]);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function DetailGeneric(IEN: integer; ID, aRPC: string): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV(aRPC, [Patient.DFN, IEN, ID]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure DetailGeneric(IEN: integer; ID, aRPC: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, aRPC, [Patient.DFN, IEN, ID]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function DetailProblem(IEN: Integer): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORQQPL DETAIL', [Patient.DFN, IEN, '']);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure DetailProblem(IEN: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQPL DETAIL', [Patient.DFN, IEN, '']);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function DetailAllergy(IEN: Integer): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORQQAL DETAIL', [Patient.DFN, IEN, '']);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure DetailAllergy(IEN: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQAL DETAIL', [Patient.DFN, IEN, '']);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function DetailPosting(ID: string): TStrings;
//kt //codex original --> begin
//kt //codex original -->   if ID = 'A' then CallV('ORQQAL LIST REPORT', [Patient.DFN])
//kt //codex original -->   else if Length(ID) > 0 then CallV('TIU GET RECORD TEXT', [ID])
//kt //codex original -->   else RPCBrokerV.Results.Clear;
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure DetailPosting(ID: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  if ID = 'A' then begin
    tCallV(Dest, 'ORQQAL LIST REPORT', [Patient.DFN]);
  end else if Length(ID) > 0 then begin
    tCallV(Dest, 'TIU GET RECORD TEXT', [ID]);
  end else begin
    Dest.Clear;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function DetailMed(ID: string): TStrings;
//kt //codex original --> begin
//kt //codex original -->   (*
//kt //codex original -->   CallV('ORQQPS DETAIL', [Patient.DFN, UpperCase(ID)]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original -->   *)
//kt //codex original -->   Result := DetailMedLM(ID);  // from rMeds
//kt //codex original --> end;
procedure DetailMed(ID: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  DetailMedLM(ID, Dest);
end; //kt //codex 11/27/26 -- end mod --

procedure LoadCoverSheetList(Dest: TStrings);
begin
  //kt //codex original --> CallV('ORWCV1 COVERSHEET LIST', [nil]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORWCV1 COVERSHEET LIST', [nil]); //kt //codex 11/27/26
end;

procedure ExtractActiveMeds(Dest: TStrings; Src: TStringList);
const
  MED_TYPE: array[boolean] of string = ('INPT', 'OUTPT');
var
  i: Integer;
  MedType, NonVA, x: string;
  MarkForDelete: Boolean;
begin
  NonVA := 'N;';
  if Patient.Inpatient then
    begin
      if Patient.WardService = 'D' then MedType := 'IO'     //  Inpatient - DOM - show both
      else MedType := 'I';                                  //  Inpatient non-DOM
    end
  else
    MedType := 'O';                                         //  Outpatient
  for i := Src.Count - 1 downto 0 do
  begin
    MarkForDelete := False;
    // clear outpt meds if inpt, inpt meds if outpt.  Keep all for DOM patients.
    if (Pos(Piece(Piece(Src[i], U, 1), ';', 2), MedType) = 0)
       and (Piece(Src[i], U, 5)<> 'C') then MarkForDelete := True;
    if Pos(NonVA, Piece(Src[i], U, 1)) > 0 then    // Non-VA Med
      begin
        MarkForDelete := False;                    // always display non-VA meds
        x := Src[i];
        SetPiece(x, U, 2, 'Non-VA  ' + Piece(x, U, 2));
        Src[i] := x;
      end;
    if (Piece(Src[i], U, 5)='C') then  // Clin Meds
    begin
       MarkForDelete := False;                    // always display non-VA meds
       x := Src[i];
       SetPiece(x, U, 2, 'Clin Meds  ' + Piece(x, U, 2));
       Src[i] := x;
    end;
    // clear non-active meds   (SHOULD THIS INCLUDE PENDING ORDERS?)
    if MedStatusGroup(Piece(Src[i], U, 4)) = MED_NONACTIVE then MarkForDelete := True;
    if AtFPGLoc then MarkForDelete := False;     //TMG added to allow all server returned meds   1/26/17
    if MarkForDelete then Src.Delete(i)
    else if MedType = 'IO' then   // for DOM patients only, distinguish between inpatient/outpatient meds
      begin
        x := Src[i];
        SetPiece(x, U, 2, MED_TYPE[Piece(Piece(x, U, 1), ';', 2)='O'] + ' - ' + Piece(x, U, 2));
        Src[i] := x;
      end;
  end;
  InvertStringList(Src);        // makes inverse chronological by order time
  MixedCaseList(Src);
  if Src.Count = 0 then Src.Add('0^No active medications found');
  FastAssign(Src, Dest);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure ListGeneric(Dest: TStrings; ARpc: String; ACase, AInvert: Boolean;
//kt //codex original -->   ADatePiece: integer; ADateFormat, AParam1, ADetail, AID: String);
//kt //codex original --> var
//kt //codex original -->   Param: array[0..1] of string;
//kt //codex original -->   i: integer;
//kt //codex original -->   s, x0, x2: string;
//kt //codex original -->   tmplist: TStringList;
//kt //codex original --> begin
//kt //codex original -->   Param[0] := Patient.DFN;
//kt //codex original -->   Param[1] := '';
//kt //codex original -->   if AID = '50' then
//kt //codex original -->     begin
//kt //codex original -->       if (InteractiveRemindersActive) then  //special path for Reminders
//kt //codex original -->           CallV('ORQQPXRM REMINDERS APPLICABLE', [Patient.DFN, Encounter.Location])
//kt //codex original -->       else
//kt //codex original -->         begin
//kt //codex original -->           CallV('ORQQPX REMINDERS LIST', [Patient.DFN]);
//kt //codex original -->           SetListFMDateTime('mmm dd,yy', TStringList(RPCBrokerV.Results), U, 3, TRUE);
//kt //codex original -->         end;
//kt //codex original -->         FastAssign(RPCBrokerV.Results, Dest);
//kt //codex original -->       exit;
//kt //codex original -->     end;
//kt //codex original -->   tmplist := TStringList.Create;
//kt //codex original -->   try
//kt //codex original -->     tmplist.Clear;
//kt //codex original -->     if Length(AParam1) > 0 then
//kt //codex original -->       begin
//kt //codex original -->         Param[1] := AParam1;
//kt //codex original -->         CallV(ARpc, [Param[0], Param[1]]);
//kt //codex original -->       end
//kt //codex original -->     else
//kt //codex original -->       CallV(ARpc, [Param[0]]);
//kt //codex original -->     if AID = '40' then
//kt //codex original -->       ExtractActiveMeds(TStringList(tmplist), TStringList(RPCBrokerV.Results))
//kt //codex original -->     else
//kt //codex original -->       FastAssign(RPCBrokerV.Results, tmpList);
//kt //codex original -->     if ACase = TRUE then MixedCaseList(tmplist);
//kt //codex original -->     if AID = '10' then for i := 0 to tmplist.Count - 1 do    // capitalize SC exposures for problems
//kt //codex original -->     begin
//kt //codex original -->       x0 := tmplist[i];
//kt //codex original -->       x2 := Piece(x0, U, 2);
//kt //codex original -->       if Pos('(', x2) > 0 then SetPiece(x2, '(', 2, UpperCase(Piece(x2, '(', 2)));
//kt //codex original -->       SetPiece(x0, U, 2, x2);
//kt //codex original -->       tmplist[i] := x0;
//kt //codex original -->     end;
//kt //codex original -->     if AInvert = TRUE then InvertStringList(TStringList(tmplist));
//kt //codex original -->     if ADatePiece > 0 then
//kt //codex original -->       begin
//kt //codex original -->         if ADateFormat = 'D' then
//kt //codex original -->           SetListFMDateTime('mmm dd,yyyy', TStringList(tmplist), U, ADatePiece, TRUE)
//kt //codex original -->         else
//kt //codex original -->           SetListFMDateTime('mmm dd,yyyy hh:nn', TStringList(tmplist), U, ADatePiece, TRUE);
//kt //codex original -->       end;
//kt //codex original -->     if Length(ADetail) > 0 then
//kt //codex original -->       begin
//kt //codex original -->         for i := 0 to tmplist.Count - 1 do
//kt //codex original -->           begin
//kt //codex original -->             s := tmplist[i];
//kt //codex original -->             SetPiece(s, U, 12, ADetail);
//kt //codex original -->             tmplist[i] := s
//kt //codex original -->           end;
//kt //codex original -->       end;
//kt //codex original -->     FastAssign(tmplist, Dest);
//kt //codex original -->   finally
//kt //codex original -->     tmplist.Free;
//kt //codex original -->   end;
//kt //codex original --> end;
procedure ListGeneric(Dest: TStrings; ARpc: String; ACase, AInvert: Boolean;
  ADatePiece: integer; ADateFormat, AParam1, ADetail, AID: String); //kt //codex 11/27/26 -- begin mod --
var
  i: Integer;
  s, x0, x2: string;
  BrokerResults, TmpList: TStringList;
begin
  if AID = '50' then begin
    ListReminders(Dest);
    Exit;
  end;
  BrokerResults := TStringList.Create;
  try
    if Length(AParam1) > 0 then begin
      tCallV(BrokerResults, ARpc, [Patient.DFN, AParam1]);
    end else begin
      tCallV(BrokerResults, ARpc, [Patient.DFN]);
    end;
    TmpList := TStringList.Create;
    try
      if AID = '40' then begin
        ExtractActiveMeds(TmpList, BrokerResults);
      end else begin
        FastAssign(BrokerResults, TmpList);
      end;
      if ACase then begin
        MixedCaseList(TmpList);
      end;
      if AID = '10' then begin
        // Capitalize SC exposures for problems.
        for i := 0 to TmpList.Count - 1 do begin
          x0 := TmpList[i];
          x2 := Piece(x0, U, 2);
          if Pos('(', x2) > 0 then begin
            SetPiece(x2, '(', 2, UpperCase(Piece(x2, '(', 2)));
          end;
          SetPiece(x0, U, 2, x2);
          TmpList[i] := x0;
        end;
      end;
      if AInvert then begin
        InvertStringList(TmpList);
      end;
      if ADatePiece > 0 then begin
        if ADateFormat = 'D' then begin
          SetListFMDateTime('mmm dd,yyyy', TmpList, U, ADatePiece, True);
        end else begin
          SetListFMDateTime('mmm dd,yyyy hh:nn', TmpList, U, ADatePiece, True);
        end;
      end;
      if Length(ADetail) > 0 then begin
        for i := 0 to TmpList.Count - 1 do begin
          s := TmpList[i];
          SetPiece(s, U, 12, ADetail);
          TmpList[i] := s;
        end;
      end;
      FastAssign(TmpList, Dest);
    finally
      TmpList.Free;
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure ListActiveProblems(Dest: TStrings);
{ lists active problems, format: IEN^ProblemText^ICD^onset^last modified^SC^SpExp }
const
  ACTIVE_PROBLEMS = 'A';
var
  i: integer;
  x0, x2: string;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('ORQQPL LIST', [Patient.DFN, ACTIVE_PROBLEMS]);
  //kt //codex original --> MixedCaseList(RPCBrokerV.Results);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORQQPL LIST', [Patient.DFN, ACTIVE_PROBLEMS]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
  for i := 0 to Dest.Count - 1 do
    begin
      x0 := Dest[i];
      x2 := Piece(x0, U, 2);
      if Pos('(', x2) > 0 then SetPiece(x2, '(', 2, UpperCase(Piece(x2, '(', 2)));
      SetPiece(x0, U, 2, x2);
      Dest[i] := x0;
    end;
end;

procedure ListAllergies(Dest: TStrings);
{ lists allergies, format: }
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('ORQQAL LIST', [Patient.DFN]);
  //kt //codex original --> MixedCaseList(RPCBrokerV.Results);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORQQAL LIST', [Patient.DFN]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListPostings(Dest: TStrings);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORQQPP LIST', [Patient.DFN]);
  //kt //codex original -->   with RPCBrokerV do
  //kt //codex original -->   begin
  //kt //codex original -->     MixedCaseList(Results);
  //kt //codex original -->     SetListFMDateTime('mmm dd,yy', TStringList(Results), U, 3);
  //kt //codex original -->     FastAssign(Results, Dest);
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORQQPP LIST', [Patient.DFN]);
    MixedCaseList(BrokerResults);
    SetListFMDateTime('mmm dd,yy', BrokerResults, U, 3);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure ListReminders(Dest: TStrings);
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     if(InteractiveRemindersActive) then
//kt //codex original -->       CallV('ORQQPXRM REMINDERS APPLICABLE', [Patient.DFN, Encounter.Location])
//kt //codex original -->     else
//kt //codex original -->     begin
//kt //codex original -->       CallV('ORQQPX REMINDERS LIST', [Patient.DFN]);
//kt //codex original -->       SetListFMDateTime('mmm dd,yy', TStringList(Results), U, 3, TRUE);
//kt //codex original -->     end;
//kt //codex original --> //    MixedCaseList(Results);
//kt //codex original -->     FastAssign(Results, Dest);
//kt //codex original -->   end;
//kt //codex original --> end;
procedure ListReminders(Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    if InteractiveRemindersActive then begin
      tCallV(BrokerResults, 'ORQQPXRM REMINDERS APPLICABLE', [Patient.DFN, Encounter.Location]);
    end else begin
      tCallV(BrokerResults, 'ORQQPX REMINDERS LIST', [Patient.DFN]);
      SetListFMDateTime('mmm dd,yy', BrokerResults, U, 3, True);
    end;
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure ListCoverSheetMedications(Dest: TStrings);
//kt //codex added entire procedure 12/21/26
var
  Sections, Medications: TStringList;
  DFN, Section, Med, CaptionText, FieldList, FieldValue: string;
  Index, FieldNumber: Integer;
  Configured: Boolean;
begin
  DFN := Patient.DFN;
  Dest.Clear;
  if DFN = '' then begin
    Exit;
  end;
  Sections := TStringList.Create;
  Medications := TStringList.Create;
  try
    LoadCoverSheetList(Sections);
    if Patient.DFN <> DFN then begin
      Exit;
    end;
    FieldList := '2';
    Configured := False;
    for Section in Sections do begin
      if (Piece(Section, U, 1) <> '40') or (Piece(Section, U, 6) = '') then begin
        Continue;
      end;
      ListGeneric(Medications, Piece(Section, U, 6), Piece(Section, U, 7) = '1',
        Piece(Section, U, 8) = '1', StrToIntDef(Piece(Section, U, 11), 0),
        Piece(Section, U, 10), Piece(Section, U, 12), Piece(Section, U, 16), '40');
      FieldList := Piece(Section, U, 15);
      Configured := True;
      Break;
    end;
    if not Configured then begin
      ListActiveMeds(Medications);
    end;
    if Patient.DFN <> DFN then begin
      Exit;
    end;
    for Med in Medications do begin
      CaptionText := '';
      for Index := 1 to NumPieces(FieldList, ',') do begin
        FieldNumber := StrToIntDef(Trim(Piece(FieldList, ',', Index)), 0);
        if FieldNumber <= 0 then begin
          Continue;
        end;
        FieldValue := Trim(Piece(Med, U, FieldNumber));
        if FieldValue = '' then begin
          Continue;
        end;
        if CaptionText <> '' then begin
          CaptionText := CaptionText + '  ';
        end;
        CaptionText := CaptionText + FieldValue;
      end;
      if (CaptionText = '') or (Piece(Med, U, 1) = '0') then begin
        CaptionText := Piece(Med, U, 2);
      end;
      if CaptionText <> '' then begin
        Dest.Add(CaptionText);
      end;
    end;
  finally
    Medications.Free;
    Sections.Free;
  end;
end;

procedure ListActiveMeds(Dest: TStrings);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWPS COVER', [Patient.DFN]);  // PharmID^DrugName^OrderID^StatusName
  //kt //codex original -->   ExtractActiveMeds(Dest, TStringList(RPCBrokerV.Results));
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWPS COVER', [Patient.DFN]);  // PharmID^DrugName^OrderID^StatusName
    ExtractActiveMeds(Dest, BrokerResults);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListRecentLabs(Dest: TStrings);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWCV LAB', [Patient.DFN]);
  //kt //codex original -->   with RPCBrokerV do
  //kt //codex original -->   begin
  //kt //codex original -->     MixedCaseList(Results);
  //kt //codex original -->     SetListFMDateTime('mmm dd,yy', TStringList(Results), U, 3);
  //kt //codex original -->     FastAssign(Results, Dest);
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWCV LAB', [Patient.DFN]);
    MixedCaseList(BrokerResults);
    SetListFMDateTime('mmm dd,yy', BrokerResults, U, 3);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListVitals(Dest: TStrings);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORQQVI VITALS', [Patient.DFN]);            // nulls are start/stop dates
  //kt //codex original -->   with RPCBrokerV do
  //kt //codex original -->   begin
  //kt //codex original -->     SetListFMDateTime('mmm dd,yy', TStringList(Results), U, 4);
  //kt //codex original -->     if Results.Count = 0 then Results.Add('0^No vitals found');
  //kt //codex original -->     FastAssign(Results, Dest);
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORQQVI VITALS', [Patient.DFN]);            // nulls are start/stop dates
    SetListFMDateTime('mmm dd,yy', BrokerResults, U, 4);
    if BrokerResults.Count = 0 then begin
      BrokerResults.Add('0^No vitals found');
    end;
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListVisits(Dest: TStrings);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWCV VST', [Patient.DFN]);
  //kt //codex original -->   with RPCBrokerV do
  //kt //codex original -->   begin
  //kt //codex original -->     InvertStringList(TStringList(Results));
  //kt //codex original -->     MixedCaseList(Results);
  //kt //codex original -->     SetListFMDateTime('mmm dd,yy hh:nn', TStringList(Results), U, 2);
  //kt //codex original -->     FastAssign(Results, Dest);
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWCV VST', [Patient.DFN]);
    InvertStringList(BrokerResults);
    MixedCaseList(BrokerResults);
    SetListFMDateTime('mmm dd,yy hh:nn', BrokerResults, U, 2);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure ListAllBackGround(var Done: Boolean; DestProb, DestCWAD, DestMeds, DestRmnd, DestLabs,
//kt //codex original -->   DestVitl, DestVsit: TStrings; const IPAddr: string; AHandle: HWND);
//kt //codex original --> var
//kt //codex original -->   tmplst: TStringList;
//kt //codex original -->
//kt //codex original -->   function SubListPresent(const AName: string): Boolean;
//kt //codex original -->   var
//kt //codex original -->     i: Integer;
//kt //codex original -->   begin
//kt //codex original -->     Result := False;
//kt //codex original -->     with RPCBrokerV do for i := 0 to Results.Count - 1 do
//kt //codex original -->       if Results[i] = AName then
//kt //codex original -->       begin
//kt //codex original -->         Result := True;
//kt //codex original -->         break;
//kt //codex original -->       end;
//kt //codex original -->   end;
//kt //codex original -->
//kt //codex original -->   procedure AssignList(DestList: TStrings; const SectionID: string);
//kt //codex original -->   var
//kt //codex original -->     i: integer;
//kt //codex original -->     x0, x2: string;
//kt //codex original -->   begin
//kt //codex original -->     tmplst.Clear;
//kt //codex original -->     ExtractItems(tmplst, RPCBrokerV.Results, SectionID);
//kt //codex original -->     if SectionID  = 'VSIT' then InvertStringList(tmplst);
//kt //codex original -->     if(SectionID <> 'VITL') and (SectionID <> 'RMND') then MixedCaseList(tmplst);
//kt //codex original -->     if SectionID <> 'PROB' then
//kt //codex original -->     begin
//kt //codex original -->       if SectionID = 'VSIT' then SetListFMDateTime('mmm dd,yy hh:nn', tmplst, U, 2)
//kt //codex original -->       else if SectionID = 'VITL' then SetListFMDateTime('mmm dd,yy hh:nn', tmplst, U, 4)
//kt //codex original -->       else if (SectionID <> 'RMND') or (not InteractiveRemindersActive) then
//kt //codex original -->         SetListFMDateTime('mmm dd,yy', tmplst, U, 3, (SectionID = 'RMND'));
//kt //codex original -->     end
//kt //codex original -->     else for i := 0 to tmplst.Count - 1 do    // capitalize SC exposures for problems
//kt //codex original -->     begin
//kt //codex original -->       x0 := tmplst[i];
//kt //codex original -->       x2 := Piece(x0, U, 2);
//kt //codex original -->       if Pos('(', x2) > 0 then SetPiece(x2, '(', 2, UpperCase(Piece(x2, '(', 2)));
//kt //codex original -->       SetPiece(x0, U, 2, x2);
//kt //codex original -->       tmplst[i] := x0;
//kt //codex original -->     end;
//kt //codex original -->     if tmplst.Count = 0 then
//kt //codex original -->       tmplst.Add(NoDataText(SectionID = 'RMND'));
//kt //codex original -->     FastAssign(tmplst, DestList);
//kt //codex original -->   end;
//kt //codex original -->
//kt //codex original --> begin
//kt //codex original -->   if frmFrame.DLLActive = true then exit;
//kt //codex original -->   CallV('ORWCV POLL', [Patient.DFN, IPAddr, IntToHex(AHandle, 8)]);
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     tmplst := TStringList.Create;
//kt //codex original -->     try
//kt //codex original -->       Done := Results.Values['~Done'] = '1';
//kt //codex original -->       if SubListPresent('~PROB') then AssignList(DestProb, 'PROB');
//kt //codex original -->       if SubListPresent('~CWAD') then AssignList(DestCWAD, 'CWAD');
//kt //codex original -->       if SubListPresent('~MEDS') then
//kt //codex original -->       begin
//kt //codex original -->         tmplst.Clear;
//kt //codex original -->         ExtractItems(tmplst, Results, 'MEDS');
//kt //codex original -->         ExtractActiveMeds(DestMeds, tmplst);
//kt //codex original -->       end;
//kt //codex original -->       if SubListPresent('~RMND') then
//kt //codex original -->         AssignList(DestRmnd, 'RMND');
//kt //codex original -->       if SubListPresent('~LABS') then AssignList(DestLabs, 'LABS');
//kt //codex original -->       if SubListPresent('~VITL') then AssignList(DestVitl, 'VITL');
//kt //codex original -->       if SubListPresent('~VSIT') then AssignList(DestVsit, 'VSIT');
//kt //codex original -->     finally
//kt //codex original -->       tmplst.Free;
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original --> end;
procedure ListAllBackGround(var Done: Boolean; DestProb, DestCWAD, DestMeds, DestRmnd, DestLabs,
  DestVitl, DestVsit: TStrings; const IPAddr: string; AHandle: HWND); //kt //codex 11/27/26 -- begin mod --
var
  tmplst, BrokerResults: TStringList;

  function SubListPresent(const AName: string): Boolean;
  var
    i: Integer;
  begin
    Result := False;
    for i := 0 to BrokerResults.Count - 1 do begin
      if BrokerResults[i] = AName then begin
        Result := True;
        Break;
      end;
    end;
  end;

  procedure AssignList(DestList: TStrings; const SectionID: string);
  var
    i: integer;
    x0, x2: string;
  begin
    tmplst.Clear;
    ExtractItems(tmplst, BrokerResults, SectionID);
    if SectionID  = 'VSIT' then InvertStringList(tmplst);
    if(SectionID <> 'VITL') and (SectionID <> 'RMND') then MixedCaseList(tmplst);
    if SectionID <> 'PROB' then
    begin
      if SectionID = 'VSIT' then SetListFMDateTime('mmm dd,yy hh:nn', tmplst, U, 2)
      else if SectionID = 'VITL' then SetListFMDateTime('mmm dd,yy hh:nn', tmplst, U, 4)
      else if (SectionID <> 'RMND') or (not InteractiveRemindersActive) then
        SetListFMDateTime('mmm dd,yy', tmplst, U, 3, (SectionID = 'RMND'));
    end
    else for i := 0 to tmplst.Count - 1 do    // capitalize SC exposures for problems
    begin
      x0 := tmplst[i];
      x2 := Piece(x0, U, 2);
      if Pos('(', x2) > 0 then SetPiece(x2, '(', 2, UpperCase(Piece(x2, '(', 2)));
      SetPiece(x0, U, 2, x2);
      tmplst[i] := x0;
    end;
    if tmplst.Count = 0 then
      tmplst.Add(NoDataText(SectionID = 'RMND'));
    FastAssign(tmplst, DestList);
  end;

begin
  if frmFrame.DLLActive then begin
    Exit;
  end;
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWCV POLL', [Patient.DFN, IPAddr, IntToHex(AHandle, 8)]);
    tmplst := TStringList.Create;
    try
      Done := BrokerResults.Values['~Done'] = '1';
      if SubListPresent('~PROB') then begin
        AssignList(DestProb, 'PROB');
      end;
      if SubListPresent('~CWAD') then begin
        AssignList(DestCWAD, 'CWAD');
      end;
      if SubListPresent('~MEDS') then begin
        tmplst.Clear;
        ExtractItems(tmplst, BrokerResults, 'MEDS');
        ExtractActiveMeds(DestMeds, tmplst);
      end;
      if SubListPresent('~RMND') then begin
        AssignList(DestRmnd, 'RMND');
      end;
      if SubListPresent('~LABS') then begin
        AssignList(DestLabs, 'LABS');
      end;
      if SubListPresent('~VITL') then begin
        AssignList(DestVitl, 'VITL');
      end;
      if SubListPresent('~VSIT') then begin
        AssignList(DestVsit, 'VSIT');
      end;
    finally
      tmplst.Free;
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function NoDataText(Reminders: boolean): string;
begin
  if(Reminders) then
    Result := '0^No reminders due'
  else
    Result := '0^No data found';
end;

procedure LoadDemographics(Dest: TStrings);
(* i :integer; *)
begin
  //kt //codex original --> CallV('ORWPT PTINQ', [Patient.DFN]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORWPT PTINQ', [Patient.DFN]); //kt //codex 11/27/26

end;

procedure LoadHTMLDemographics(Dest: TStrings);  //TMG added entire function
(* i :integer; *)
begin
  //kt //codex original --> CallV('TMG GET HTML DEMOGRAPHICS', [Patient.DFN]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'TMG GET HTML DEMOGRAPHICS', [Patient.DFN]); //kt //codex 11/27/26
end;

function DoesHTMLFacesheetExist: Boolean;  //TMG added entire function
var RPCResult:string;
begin
  RPCResult := sCallV('TMG DOES HTML FACESHEET EXIST', []);
  result := (strtoint(RPCResult) > 0);
end;

function StartCoverSheet(const IPAddress: string; const AHandle: HWND;
                         const DontDo: string; const NewReminders: boolean): string;
begin
  Result := sCallV('ORWCV START', [Patient.DFN, IPAddress, IntToHex(AHandle, 8),
                                   Encounter.Location, DontDo, NewReminders]);
end;

procedure StopCoverSheet(const ADFN, IPAddress: string; AHandle: HWND);  //*DFN*
begin
  CallV('ORWCV STOP', [ADFN, IPAddress, IntToHex(AHandle, 8)]);
end;

end.

