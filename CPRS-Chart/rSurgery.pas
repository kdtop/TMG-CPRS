unit rSurgery;

interface

uses SysUtils, Classes, ORNet, ORFn, rCore, uCore, TRPCB, dialogs, uSurgery;

type
  TSurgCaseContext = record
    Changed: Boolean;
    OpProc:  string;
    BeginDate: string;
    FMBeginDate: TFMDateTime;
    EndDate: string;
    FMEndDate: TFMDateTime;
    MaxDocs: integer;
    Status: string;
    GroupBy: string;
    TreeAscending: Boolean;
  end ;

  TShowSurgeryTab = record
    Evaluated: boolean;
    ShowIt:     boolean;
  end;

  TShowOpTop = record
    Evaluated: boolean;
    ShowIt:    integer;
  end;

{Surgery Titles }
function  DfltSurgeryTitle(AClassName: string): integer;
function  DfltSurgeryTitleName(AClassName: string): string;
procedure ListSurgeryTitlesShort(Dest: TStrings; AClassName: string);
//kt //codex original --> function SubSetOfSurgeryTitles(const StartFrom: string; Direction: Integer; AClassName: string): TStrings;
procedure SubSetOfSurgeryTitles(const StartFrom: string; Direction: Integer; AClassName: string; Dest: TStrings); //kt //codex 11/27/26
function IsSurgeryTitle(TitleIEN: Integer): Boolean;
procedure ResetSurgeryTitles;

{ Data Retrieval }
procedure GetSurgCaseList(Dest: TStrings; Early, Late: double; Context, Max: integer);
procedure ListSurgeryCases(Dest: TStrings);
procedure GetSingleCaseListItemWithDocs(Dest: TStrings; NoteIEN: integer);
function GetSingleCaseListItemWithoutDocs(NoteIEN: integer): string;
//procedure LoadOpTop(Dest: TStrings; ACaseIEN: integer; IsNonORProc, ShowReport: boolean) ;
procedure LoadSurgReportText(Dest: TStrings; IEN: integer) ;
procedure LoadSurgReportDetail(Dest: TStrings; IEN: integer) ;
function  GetCurrentSurgCaseContext: TSurgCaseContext;
procedure SaveCurrentSurgCaseContext(AContext: TSurgCaseContext) ;
function  GetSurgCaseRefForNote(NoteIEN: integer): string;
//function  ShowOpTopOnSignature(ACaseIEN: integer): integer;
function ShowSurgeryTab: boolean;
function IsNonORProcedure(ACaseIEN: integer): boolean;

implementation

var
  uSurgeryTitles: TSurgeryTitles;
  uShowSurgeryTab: TShowSurgeryTab;
  //uShowOpTop: TShowOpTop;

function ShowSurgeryTab: boolean;
begin
  with uShowSurgeryTab do
    begin
      if not Evaluated then
        begin
          ShowIt := sCallV('ORWSR SHOW SURG TAB', [nil]) = '1';
          Evaluated := True;
        end;
      Result := ShowIt;
    end;
end;
{ -------------------------- Surgery Titles --------------------------------- }

procedure LoadSurgeryTitles(AClassName: string);
{ private - called to set up the uSurgeryTitles object }
var
  SurgeryClass: integer;
  x: string;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  if uSurgeryTitles <> nil then
  begin
    if uSurgeryTitles.Classname = AClassName then exit;
    uSurgeryTitles.Free;
    uSurgeryTitles := nil;
  end;
  // pass in class name to return OR/non-OR class, depending on selected case
  SurgeryClass := StrToInt(sCallV('TIU IDENTIFY SURGERY CLASS',[AClassName]))  ;
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('TIU PERSONAL TITLE LIST', [User.DUZ, SurgeryClass]);
  //kt //codex original -->   RPCBrokerV.Results.Insert(0, '~SHORT LIST');  // insert so can call ExtractItems
  //kt //codex original -->   uSurgeryTitles := TSurgeryTitles.Create;
  //kt //codex original -->   ExtractItems(uSurgeryTitles.ShortList, RPCBrokerV.Results, 'SHORT LIST');
  //kt //codex original -->   x := ExtractDefault(RPCBrokerV.Results, 'SHORT LIST');
  //kt //codex original -->   uSurgeryTitles.ClassName := AClassName;
  //kt //codex original -->   uSurgeryTitles.DfltTitle := StrToIntDef(Piece(x, U, 1), 0);
  //kt //codex original -->   uSurgeryTitles.DfltTitleName := Piece(x, U, 2);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'TIU PERSONAL TITLE LIST', [User.DUZ, SurgeryClass]);
    BrokerResults.Insert(0, '~SHORT LIST');  // insert so can call ExtractItems
    uSurgeryTitles := TSurgeryTitles.Create;
    ExtractItems(uSurgeryTitles.ShortList, BrokerResults, 'SHORT LIST');
    x := ExtractDefault(BrokerResults, 'SHORT LIST');
    uSurgeryTitles.ClassName := AClassName;
    uSurgeryTitles.DfltTitle := StrToIntDef(Piece(x, U, 1), 0);
    uSurgeryTitles.DfltTitleName := Piece(x, U, 2);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ResetSurgeryTitles;
begin
  if uSurgeryTitles <> nil then
    begin
      uSurgeryTitles.Free;
      uSurgeryTitles := nil;
    end;
end;

function DfltSurgeryTitle(AClassName: string): integer;
{ returns the user defined default Surgery title (if any) }
begin
  if AClassName <> uSurgeryTitles.ClassName then LoadSurgeryTitles(AClassName);
  Result := uSurgeryTitles.DfltTitle;
end;

function DfltSurgeryTitleName(AClassName: string): string;
{ returns the name of the user defined default progress note title (if any) }
begin
  if AClassName <> uSurgeryTitles.ClassName then LoadSurgeryTitles(AClassName);
  Result := uSurgeryTitles.DfltTitleName;
end;

procedure ListSurgeryTitlesShort(Dest: TStrings; AClassName: string);
{ returns the user defined list (short list) of Surgery titles }
begin
  if (uSurgeryTitles = nil) or (AClassName <> uSurgeryTitles.ClassName) then LoadSurgeryTitles(AClassName);
  FastAddStrings(uSurgeryTitles.ShortList, Dest);
  if uSurgeryTitles.ShortList.Count > 0 then
  begin
    Dest.Add('0^________________________________________________________________________');
    Dest.Add('0^ ');
  end;
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubSetOfSurgeryTitles(const StartFrom: string; Direction: Integer; AClassName: string): TStrings;
//kt //codex original --> { returns a pointer to a list of Surgery progress note titles (for use in a long list box) -
//kt //codex original -->   The return value is a pointer to RPCBrokerV.Results, so the data must be used BEFORE
//kt //codex original -->   the next broker call! }
//kt //codex original --> begin
//kt //codex original -->    // pass in class name based on OR/non-OR
//kt //codex original -->    CallV('TIU LONG LIST SURGERY TITLES', [StartFrom, Direction, AClassName]);
//kt //codex original -->   //MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure SubSetOfSurgeryTitles(const StartFrom: string; Direction: Integer; AClassName: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  // Pass the class name based on OR/non-OR.
  tCallV(Dest, 'TIU LONG LIST SURGERY TITLES', [StartFrom, Direction, AClassName]);
end; //kt //codex 11/27/26 -- end mod --

function IsSurgeryTitle(TitleIEN: Integer): Boolean;
begin
  Result := False;
  if not ShowSurgeryTab then exit;
  if TitleIEN <= 0 then Exit;
  Result := sCallV('TIU IS THIS A SURGERY?', [TitleIEN]) = '1';
end;

{--------------- data retrieval ------------------------------------------}

procedure GetSurgCaseList(Dest: TStrings; Early, Late: double; Context, Max: integer);
{ returns a list of surgery cases for a patient, based on selected dates, service, status, or ALL}
(*
CASE #^Operative Procedure^Date/Time of Operation^Surgeon;Surgeon name^^^^^^^^^+^Context*)
var
  date1, date2: string;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  if Early <= 0 then date1 := '' else date1 := FloatToStr(Early) ;
  if Late  <= 0 then date2 := '' else date2 := FloatToStr(Late)  ;
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWSR LIST', [Patient.DFN, date1, date2, Context, Max]);
  //kt //codex original -->   with RPCBrokerV do
  //kt //codex original -->    begin
  //kt //codex original -->     if Results.Count > 0 then
  //kt //codex original -->       begin
  //kt //codex original -->        SortByPiece(TStringList(Results), U, 2);
  //kt //codex original -->        InvertStringList(TStringList(Results));
  //kt //codex original -->        FastAssign(Results, Dest);
  //kt //codex original -->      end
  //kt //codex original -->     else
  //kt //codex original -->      begin
  //kt //codex original -->        Dest.Clear ;
  //kt //codex original -->        Dest.Add('-1^No Matches') ;
  //kt //codex original -->      end ;
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWSR LIST', [Patient.DFN, date1, date2, Context, Max]);
    if BrokerResults.Count > 0 then begin
      SortByPiece(BrokerResults, U, 2);
      InvertStringList(BrokerResults);
      FastAssign(BrokerResults, Dest);
    end else begin
      Dest.Clear;
      Dest.Add('-1^No Matches');
    end;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListSurgeryCases(Dest: TStrings);
{ returns a list of surgery cases for a patient, without documents, for fNoteProps case selection}
//CASE #^Operative Procedure^Date/Time of Operation^Surgeon;Surgeon name)
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWSR CASELIST', [Patient.DFN]);
  //kt //codex original -->   with RPCBrokerV do
  //kt //codex original -->    begin
  //kt //codex original -->     if Results.Count > 0 then
  //kt //codex original -->       begin
  //kt //codex original -->        SortByPiece(TStringList(Results), U, 3);
  //kt //codex original -->        InvertStringList(TStringList(Results));
  //kt //codex original -->        SetListFMDateTime('mmm dd,yy hh:nn', TStringList(Results), U, 3);
  //kt //codex original -->        FastAssign(Results, Dest);
  //kt //codex original -->      end
  //kt //codex original -->     else
  //kt //codex original -->      begin
  //kt //codex original -->        Dest.Clear ;
  //kt //codex original -->        Dest.Add('-1^No Cases Found') ;
  //kt //codex original -->      end ;
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWSR CASELIST', [Patient.DFN]);
    if BrokerResults.Count > 0 then begin
      SortByPiece(BrokerResults, U, 3);
      InvertStringList(BrokerResults);
      SetListFMDateTime('mmm dd,yy hh:nn', BrokerResults, U, 3);
      FastAssign(BrokerResults, Dest);
    end else begin
      Dest.Clear;
      Dest.Add('-1^No Cases Found');
    end;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;


procedure LoadSurgReportText(Dest: TStrings; IEN: integer) ;
{ returns the text of a surgery report }
begin
  //kt //codex original --> CallV('TIU GET RECORD TEXT', [IEN]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'TIU GET RECORD TEXT', [IEN]); //kt //codex 11/27/26
end;

procedure LoadSurgReportDetail(Dest: TStrings; IEN: integer) ;
{ returns the detail of a surgery report }
begin
  //kt //codex original --> CallV('TIU DETAILED DISPLAY', [IEN]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'TIU DETAILED DISPLAY', [IEN]); //kt //codex 11/27/26
end;

(*procedure LoadOpTop(Dest: TStrings; ACaseIEN: integer; IsNonORProc, ShowReport: boolean) ;
{ returns the OpTop for a surgical case }
begin
  if IsNonORProc then
    CallV('ORWSR OPTOP NON-OR', [ACaseIEN, ShowReport])
  else
    CallV('ORWSR OPTOP', [ACaseIEN, ShowReport]);
  with RPCBrokerV do
    begin
      //if Results.Count > 0 then Results.Delete(0);   //This is the value of the ShowOpTopOnSignature site parameter.
      FastAssign(Results, Dest);
    end;
end;*)

function GetCurrentSurgCaseContext: TSurgCaseContext;
var
  x: string;
  AContext: TSurgCaseContext;
begin
  x := sCallV('ORWSR GET SURG CONTEXT', [User.DUZ]) ;
  with AContext do
    begin
      Changed       := True;
      BeginDate     := Piece(x, ';', 1);
      FMBeginDate   := StrToFMDateTime(BeginDate);
      EndDate       := Piece(x, ';', 2);
      FMEndDate     := StrToFMDateTime(EndDate);
      Status        := Piece(x, ';', 3);
      GroupBy       := Piece(x, ';', 4);
      MaxDocs       := StrToIntDef(Piece(x, ';', 5), 0);
      TreeAscending     := (Piece(x, ';', 6) = '1');
    end;
  Result := AContext;
end ;

procedure SaveCurrentSurgCaseContext(AContext: TSurgCaseContext) ;
var
  x: string;
begin
  with AContext do
    begin
      SetPiece(x, ';', 1, BeginDate);
      SetPiece(x, ';', 2, EndDate);
      SetPiece(x, ';', 3, Status);
      SetPiece(x, ';', 4, GroupBy);
      SetPiece(x, ';', 5, IntToStr(MaxDocs));
      SetPiece(x, ';', 6, BOOLCHAR[TreeAscending]);
    end;
  CallV('ORWSR SAVE SURG CONTEXT', [x]);
end;                                                                                 

function GetSurgCaseRefForNote(NoteIEN: integer): string;
var
  x: string;
begin
  x := sCallV('TIU GET REQUEST', [NoteIEN]);
  if Piece(x, ';', 2) <> 'SRF(' then
    Result := '-1'
  else
    Result := x
end;

procedure GetSingleCaseListItemWithDocs(Dest: TStrings; NoteIEN: integer);
begin
  //kt //codex original --> CallV('ORWSR ONECASE', [NoteIEN]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORWSR ONECASE', [NoteIEN]); //kt //codex 11/27/26
end;

function GetSingleCaseListItemWithoutDocs(NoteIEN: integer): string;
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWSR ONECASE', [NoteIEN]);
  //kt //codex original -->   if RPCBrokerV.Results.Count > 0 then Result := RPCBrokerV.Results[0];
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWSR ONECASE', [NoteIEN]);
    if BrokerResults.Count > 0 then begin
      Result := BrokerResults[0];
    end;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

(*function  ShowOpTopOnSignature(ACaseIEN: integer): integer;
begin
  with uShowOpTop do
    begin
      if not Evaluated then
        begin
          ShowIt := StrToIntDef(sCallV('ORWSR SHOW OPTOP WHEN SIGNING', [ACaseIEN]), 0);
          Evaluated := True;
        end;
      Result := ShowIt;
    end;
end;*)

function IsNonORProcedure(ACaseIEN: integer): boolean;
begin
  Result := sCallV('ORWSR IS NON-OR PROCEDURE', [ACaseIEN]) = '1';
end;

initialization

finalization
  if uSurgeryTitles <> nil then uSurgeryTitles.Free;

end.
