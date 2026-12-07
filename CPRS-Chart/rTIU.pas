unit rTIU;
 (*
 NOTE: The original version of this file may be obtained freely from the VA.

 This modified version of the file is Copyright 6/23/2015 Kevin S. Toppenberg, MD
 --------------------------------------------------------------------

 Licensed under the Apache License, Version 2.0 (the "License");
 you may not use this file except in compliance with the License.
 You may obtain a copy of the License at

     http://www.apache.org/licenses/LICENSE-2.0

 Unless required by applicable law or agreed to in writing, software
 distributed under the License is distributed on an "AS IS" BASIS,
 WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 See the License for the specific language governing permissions and
 limitations under the License.

 == Alternatively, at user's choice, GPL license below may be used ===

 This program is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.

 This program is distributed in the hope that it will be useful,
 but WITHOUT ANY WARRANTY; without even the implied warranty of
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 GNU General Public License for more details.

 You may view details of the GNU General Public License at this URL:
 http://www.gnu.org/licenses/
 *)


interface

uses SysUtils, Classes, ORNet, ORFn, rCore, uCore, uConst, TRPCB, uTIU;

type
  TPatchInstalled = record
    PatchInstalled: boolean;
    PatchChecked: boolean;
  end;

{ Progress Note Titles }
function DfltNoteTitle: Integer;
function DfltNoteTitleName: string;
procedure ResetNoteTitles;
function IsConsultTitle(TitleIEN: Integer): Boolean;
function IsPRFTitle(TitleIEN: Integer): Boolean;
function IsClinProcTitle(TitleIEN: Integer): Boolean;
procedure ListNoteTitlesShort(Dest: TStrings);
procedure LoadBoilerPlate(Dest: TStrings; Title: Integer);
function PrintNameForTitle(TitleIEN: Integer): string;
//kt //codex original --> function SubSetOfNoteTitles(const StartFrom: string; Direction: Integer; IDNotesOnly: boolean): TStrings;
procedure SubSetOfNoteTitles(const StartFrom: string; Direction: Integer; IDNotesOnly: boolean; Dest: TStrings); //kt //codex 11/27/26

{ TIU Preferences }
procedure ResetTIUPreferences;
function AskCosignerForNotes: Boolean;
function AskCosignerForDocument(ADocument: Integer; AnAuthor: Int64; ADate: TFMDateTime): Boolean;
function AskCosignerForTitle(ATitle: integer; AnAuthor: Int64; ADate: TFMDateTime): Boolean;
function AskSubjectForNotes: Boolean;
function CanCosign(ATitle, ADocType: integer; AUser: Int64; ADate: TFMDateTime): Boolean;
function CanChangeCosigner(IEN: integer): boolean;
procedure DefaultCosigner(var IEN: Int64; var Name: string);
function ReturnMaxNotes: Integer;
function SortNotesAscending: Boolean;
function GetCurrentTIUContext: TTIUContext;
procedure SaveCurrentTIUContext(AContext: TTIUContext) ;
function TIUSiteParams: string;
function DfltTIULocation: Integer;
function DfltTIULocationName: string;

{ Data Retrieval }
procedure ActOnDocument(var AuthSts: TActionRec; IEN: Integer; const ActionName: string);
function AuthorSignedDocument(IEN: Integer): boolean;
function CosignDocument(IEN: Integer): Boolean;
//function CPTRequiredForNote(IEN: Integer): Boolean;
procedure ListNotes(Dest: TStrings; Context: Integer; Early, Late: TFMDateTime;
  Person: int64; OccLim: Integer; SortAscending: Boolean);
procedure ListNotesForTree(Dest: TStrings; Context: Integer; Early, Late: TFMDateTime;
  Person: int64; OccLim: Integer; SortAscending: Boolean);
procedure GetNoteInfo(Dest : TStrings; IEN : string);   //kt added 12/9/2020
procedure ListConsultRequests(Dest: TStrings);
procedure ListDCSumm(Dest: TStrings);
procedure LoadDetailText(Dest: TStrings; IEN: Integer);    //**KCM**
procedure LoadDocumentText(Dest: TStrings; IEN: Integer; var VIsHTML : boolean);
procedure GetNoteForEdit(var EditRec: TEditNoteRec; IEN: Integer);
function VisitStrForNote(IEN: Integer): string;
//kt //codex original --> function GetCurrentSigners(IEN: integer): TStrings;
procedure GetCurrentSigners(IEN: Integer; Dest: TStrings); //kt //codex 11/27/26
function TitleForNote(IEN: Int64): Integer;
function GetConsultIENforNote(NoteIEN: integer): Integer;
function GetPackageRefForNote(NoteIEN: integer): string;
procedure LockDocument(IEN: Int64; var AnErrMsg: string); overload; //kt //codex 11/30/26
procedure LockDocument(IEN: Int64; var AnErrMsg: string; out LockedByAnotherSession: Boolean); overload; //kt //codex 11/30/26
procedure UnlockDocument(IEN: Int64);
function LastSaveClean(IEN: Int64): Boolean;
function NoteHasText(NoteIEN: integer): boolean;
function GetTIUListItem(IEN: Int64): string;

{ Data Storage }
//procedure ClearCPTRequired(IEN: Integer);
procedure DeleteDocument(var DeleteSts: TActionRec; IEN: Integer; const Reason: string);
function JustifyDocumentDelete(IEN: Integer): Boolean;
procedure SignDocument(var SignSts: TActionRec; IEN: Integer; const ESCode: string);
function DisplayCosignerDialog(IEN: Int64): boolean;   //elh   1/30/14   //kt
procedure AddProblemLink(RPCResult : TStrings; DocIEN, ProbIEN : string; POVIEN : string = '');  //kt 5/15
procedure ReadProblemLink(RPCResult : TStrings; ProbIEN : string);  //kt 5/15
procedure ProblemTopics(RPCResult : TStrings; Command : string; Section : string = 'HPI'; Option: string=''; SDT : string = ''; EDT : string = '');  //kt 5/15
procedure TMGTopicLinks(RPCResult : TStrings; Input: TStringList);  //kt 5/15
procedure ProblemTopicLinkSubset(RPCResult : TStrings; DFN: string; Starting : string=''; Dir : string = ''; Max : string = '');  //kt 5/15
procedure GetSuggestedCodesForTopic(RPCResult : TStrings; TopicName : string; Filtered : boolean = false);  //kt 4/2023
function GetTMGPSCode(IEN: Int64): string;  //kt //elh  5/13/14
function TMGSearchTemplates(OutSL : TStringList; SearchTerm : string; DUZ : Int64; CaseSensitiveStr : string = '0') : string;  //kt 5/15
procedure PrefetchTemplateSearch;  //kt //codex 12/6/26
procedure ClearTemplateSearchCache;  //kt //codex 12/6/26
procedure PutNewNote(var CreatedDoc: TCreatedDoc; const NoteRec: TNoteRec);
procedure PutAddendum(var CreatedDoc: TCreatedDoc; const NoteRec: TNoteRec; AddendumTo: Integer);
//kt //codex original --> procedure PutComponent(var CreatedDoc: TCreatedDoc; const NoteRec: TNoteRec; AddendumTo: Int64); //kt added
//kt //codex original --> procedure PutChildDoc(RPCName: string; var CreatedDoc: TCreatedDoc; const NoteRec: TNoteRec; AddendumTo: Int64; Suppress : boolean);  //kt added
procedure PutEditedNote(var UpdatedDoc: TCreatedDoc; const NoteRec: TNoteRec; NoteIEN: Int64);
procedure PutTextOnly(var ErrMsg: string; NoteText: TStrings; NoteIEN: Int64);
//kt //codex original --> procedure SetText(var ErrMsg: string; NoteText: TStrings; NoteIEN: Int64; Suppress: Integer);
procedure SetText(var ErrMsg: string; NoteText: TStrings; NoteIEN: Int64; Suppress: Integer); overload; //kt //codex 11/27/26
procedure SetText(var ErrMsg: string; NoteText: TStrings; NoteIEN: Int64; Suppress: Integer;
  const PatientName, PatientDFN: string); overload; //kt //codex 11/27/26
procedure TMGLocalBackup(Text : TStrings; NoteIEN : int64);  //kt 10/12/16
//kt //codex original --> function  TMGProcessNote(Lines : TStrings; NoteIEN : string; var ErrStr : string): TStrings;  //kt 3/16
procedure TMGProcessNote(Lines: TStrings; NoteIEN: string; var ErrStr: string); //kt //codex 11/27/26
//kt //codex original --> function  TMGTIUResolveMacro(MacroIEN,NoteIEN: string; Lines : TStrings; SelectionText : string; var Selection,ErrStr : string): TStrings;
procedure TMGTIUResolveMacro(MacroIEN, NoteIEN: string; Lines: TStrings; SelectionText: string; var Selection, ErrStr: string); //kt //codex 11/27/26
function  TMGResolveMacro(MacroName: string; Lines : TStrings; var ErrStr : string): string;
procedure ViewTOC(Lines: TStrings; out ErrStr: string); //kt //codex 11/27/26
//kt //codex original --> procedure InitParams(NoteIEN: Int64; Suppress: Integer);
procedure UpdateAdditionalSigners(IEN: integer; Signers: TStrings);
procedure ChangeCosigner(IEN: integer; Cosigner: int64);

{ Printing }
function AllowChartPrintForNote(ANote: Integer): Boolean;
procedure PrintNoteToDevice(ANote: Integer; const ADevice: string; ChartCopy: Boolean;
  var ErrMsg: string);
//kt //codex original --> function GetFormattedNote(ANote: Integer; ChartCopy: Boolean): TStrings;
procedure GetFormattedNote(ANote: Integer; ChartCopy: Boolean; Dest: TStrings); //kt //codex 11/27/26
procedure GetFormattedMultiNotes(NotesList: TStringList; ChartCopy: Boolean; Result : TStrings); //kt

//  Interdisciplinary Notes
function IDNotesInstalled: boolean;
function CanTitleBeIDChild(Title: integer; var WhyNot: string): boolean;
function CanReceiveAttachment(DocID: string; var WhyNot: string): boolean;
function CanBeAttached(DocID: string; var WhyNot: string): boolean;
function DetachEntryFromParent(DocID: string; var WhyNot: string): boolean;
function AttachEntryToParent(DocID, ParentDocID: string; var WhyNot: string): boolean;
function OneNotePerVisit(NoteEIN: Integer; DFN: String;VisitStr: String): boolean;

//User Classes
//kt //codex original --> function SubSetOfUserClasses(const StartFrom: string; Direction: Integer): TStrings;
procedure SubSetOfUserClasses(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function UserDivClassInfo(User: Int64): TStrings;
procedure UserDivClassInfo(User: Int64; Dest: TStrings); //kt //codex 11/27/26
function UserInactive(EIN: String): boolean;

//Miscellaneous
function TIUPatch175Installed: boolean;
//function ExportChart(NotesList,LabList,RadList,ScansList,OtherDocList: TStringList; Recip,Fax,Re,Mode,Uploaded,Consultant,Template,Demographics:String; Comments:TStrings): String;
function ExportChart(NotesList,LabList,RadList,OrdersList,ScansList,OtherDocList: TStringList; Recip,Fax,Re,Mode,Uploaded,Consultant,Template,Demographics:String; Comments:TStrings): String;
function ReExportChart(ExportIEN:String): String;

const
  CLS_PROGRESS_NOTES = 3;

implementation

uses rMisc, fImages,
     rFileTransferU,  //kt added 10/27/20
     uHTMLTools, //kt 8/19/21
     //kt //codex original --> StrUtils;  //kt added
     StrUtils, Math, Winapi.Windows;  //kt //codex 12/6/26

const
  TemplateSearchRPC = 'TMG CPRS SEARCH TEMPLATE';  //kt //codex 12/6/26

var
  TemplateSearchRows: TStringList;  //kt //codex 12/6/26
  TemplateSearchUser: Int64;  //kt //codex 12/6/26
  TemplateSearchGeneration: Cardinal;  //kt //codex 12/6/26
  TemplateSearchPending: Boolean;  //kt //codex 12/6/26
  uTIUSiteParams: string;
  uTIUSiteParamsLoaded: boolean = FALSE;
  uNoteTitles: TNoteTitles;
  uTIUPrefs: TTIUPrefs;
  uPatch175Installed: TPatchInstalled;


{ Progress Note Titles  -------------------------------------------------------------------- }

procedure LoadNoteTitles;
{ private - called one time to set up the uNoteTitles object }
const
  CLASS_PROGRESS_NOTES = 3;
var
  x: string;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  if uNoteTitles <> nil then Exit;
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('TIU PERSONAL TITLE LIST', [User.DUZ, CLS_PROGRESS_NOTES]);
  //kt //codex original -->   RPCBrokerV.Results.Insert(0, '~SHORT LIST');  // insert so can call ExtractItems
  //kt //codex original -->   uNoteTitles := TNoteTitles.Create;
  //kt //codex original -->   ExtractItems(uNoteTitles.ShortList, RPCBrokerV.Results, 'SHORT LIST');
  //kt //codex original -->   x := ExtractDefault(RPCBrokerV.Results, 'SHORT LIST');
  //kt //codex original -->   uNoteTitles.DfltTitle := StrToIntDef(Piece(x, U, 1), 0);
  //kt //codex original -->   uNoteTitles.DfltTitleName := Piece(x, U, 2);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'TIU PERSONAL TITLE LIST', [User.DUZ, CLS_PROGRESS_NOTES]);
    BrokerResults.Insert(0, '~SHORT LIST');  // insert so can call ExtractItems
    uNoteTitles := TNoteTitles.Create;
    ExtractItems(uNoteTitles.ShortList, BrokerResults, 'SHORT LIST');
    x := ExtractDefault(BrokerResults, 'SHORT LIST');
    uNoteTitles.DfltTitle := StrToIntDef(Piece(x, U, 1), 0);
    uNoteTitles.DfltTitleName := Piece(x, U, 2);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ResetNoteTitles;
begin
  if uNoteTitles <> nil then
    begin
      uNoteTitles.Free;
      uNoteTitles := nil;
      LoadNoteTitles;
    end;
end;

function DfltNoteTitle: Integer;
{ returns the IEN of the user defined default progress note title (if any) }
begin
  if uNoteTitles = nil then LoadNoteTitles;
  Result := uNoteTitles.DfltTitle;
end;

function DfltNoteTitleName: string;
{ returns the name of the user defined default progress note title (if any) }
begin
  if uNoteTitles = nil then LoadNoteTitles;
  Result := uNoteTitles.DfltTitleName;
end;

function IsConsultTitle(TitleIEN: Integer): Boolean;
begin
  Result := False;
  if TitleIEN <= 0 then Exit;
  Result := sCallV('TIU IS THIS A CONSULT?', [TitleIEN]) = '1';
end;

function IsPRFTitle(TitleIEN: Integer): Boolean;
begin
  Result := False;
  if TitleIEN <= 0 then Exit;
  Result := sCallV('TIU ISPRF', [TitleIEN]) = '1';
end;

function IsClinProcTitle(TitleIEN: Integer): Boolean;
begin
  Result := False;
  if TitleIEN <= 0 then Exit;
  Result := sCallV('TIU IS THIS A CLINPROC?', [TitleIEN]) = '1';
end;

procedure ListNoteTitlesShort(Dest: TStrings);
{ returns the user defined list (short list) of progress note titles }
begin
  if uNoteTitles = nil then LoadNoteTitles;
  Dest.AddStrings(uNoteTitles.Shortlist);
  //FastAddStrings(uNoteTitles.ShortList, Dest);  // backed out from v27.27 - CQ #14619 - RV
  if uNoteTitles.ShortList.Count > 0 then
  begin
    Dest.Add('0^________________________________________________________________________');
    Dest.Add('0^ ');
  end;
end;

procedure LoadBoilerPlate(Dest: TStrings; Title: Integer);
{ returns the boilerplate text (if any) for a given progress note title }
begin
  //kt //codex original --> CallV('TIU LOAD BOILERPLATE TEXT', [Title, Patient.DFN, Encounter.VisitStr]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'TIU LOAD BOILERPLATE TEXT', [Title, Patient.DFN, Encounter.VisitStr]); //kt //codex 11/27/26
end;

function PrintNameForTitle(TitleIEN: Integer): string;
begin
  Result := sCallV('TIU GET PRINT NAME', [TitleIEN]);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubSetOfNoteTitles(const StartFrom: string; Direction: Integer; IDNotesOnly: boolean): TStrings;
//kt //codex original --> { returns a pointer to a list of progress note titles (for use in a long list box) -
//kt //codex original -->   The return value is a pointer to RPCBrokerV.Results, so the data must be used BEFORE
//kt //codex original -->   the next broker call! }
//kt //codex original --> begin
//kt //codex original -->   if IDNotesOnly then
//kt //codex original -->     CallV('TIU LONG LIST OF TITLES', [CLS_PROGRESS_NOTES, StartFrom, Direction, IDNotesOnly])
//kt //codex original -->   else
//kt //codex original -->     CallV('TIU LONG LIST OF TITLES', [CLS_PROGRESS_NOTES, StartFrom, Direction]);
//kt //codex original -->   //MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure SubSetOfNoteTitles(const StartFrom: string; Direction: Integer; IDNotesOnly: boolean; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  if IDNotesOnly then begin
    tCallV(Dest, 'TIU LONG LIST OF TITLES', [CLS_PROGRESS_NOTES, StartFrom, Direction, IDNotesOnly]);
  end else begin
    tCallV(Dest, 'TIU LONG LIST OF TITLES', [CLS_PROGRESS_NOTES, StartFrom, Direction]);
  end;
end; //kt //codex 11/27/26 -- end mod --

{ TIU Preferences  ------------------------------------------------------------------------- }

procedure LoadTIUPrefs;
{ private - creates TIUPrefs object for reference throughout the session }
var
  x: string;
begin
  uTIUPrefs := TTIUPrefs.Create;
  with uTIUPrefs do
  begin
    x := sCallV('TIU GET PERSONAL PREFERENCES', [User.DUZ]);
    DfltLoc := StrToIntDef(Piece(x, U, 2), 0);
    DfltLocName := ExternalName(DfltLoc, FN_HOSPITAL_LOCATION);
    SortAscending := Piece(x, U, 4) = 'A';
    SortBy := Piece(x, U, 3);
    AskNoteSubject := Piece(x, U, 8) = '1';
    DfltCosigner := StrToInt64Def(Piece(x, U, 9), 0);
    DfltCosignerName := ExternalName(DfltCosigner, FN_NEW_PERSON);
    MaxNotes := StrToIntDef(Piece(x, U, 10), 0);
    x := sCallV('TIU REQUIRES COSIGNATURE', [TYP_PROGRESS_NOTE, 0, User.DUZ]);
    AskCosigner := Piece(x, U, 1) = '1';
  end;
end;

procedure ResetTIUPreferences;
begin
  if uTIUPrefs <> nil then
    begin
      uTIUPrefs.Free;
      uTIUPrefs := nil;
      LoadTIUPrefs;
    end;
end;

function AskCosignerForDocument(ADocument: Integer; AnAuthor: Int64; ADate: TFMDateTime): Boolean;
begin
  if TIUPatch175Installed then
    Result := Piece(sCallV('TIU REQUIRES COSIGNATURE', [0, ADocument, AnAuthor, ADate]), U, 1) = '1'
  else
    Result := Piece(sCallV('TIU REQUIRES COSIGNATURE', [0, ADocument, AnAuthor]), U, 1) = '1';
end;

function AskCosignerForTitle(ATitle: integer; AnAuthor: Int64; ADate: TFMDateTime): Boolean;
{ returns TRUE if a cosignature is required for a document title and author }
begin
  if TIUPatch175Installed then
    Result := Piece(sCallV('TIU REQUIRES COSIGNATURE', [ATitle, 0, AnAuthor, ADate]), U, 1) = '1'
  else
    Result := Piece(sCallV('TIU REQUIRES COSIGNATURE', [ATitle, 0, AnAuthor]), U, 1) = '1';
end;

function AskCosignerForNotes: Boolean;
{ returns true if cosigner should be asked when creating a new progress note }
begin
  if uTIUPrefs = nil then LoadTIUPrefs;
  Result := uTIUPrefs.AskCosigner;
end;

function AskSubjectForNotes: Boolean;
{ returns true if subject should be asked when creating a new progress note }
begin
  if uTIUPrefs = nil then LoadTIUPrefs;
  Result := uTIUPrefs.AskNoteSubject;
end;

function CanCosign(ATitle, ADocType: integer; AUser: Int64; ADate: TFMDateTime): Boolean;
begin
  if ATitle > 0 then ADocType := 0;
  if TIUPatch175Installed and (ADocType = 0) then
    Result := Piece(sCallV('TIU REQUIRES COSIGNATURE', [ATitle, ADocType, AUser, ADate]), U, 1) <> '1'
  else
    Result := Piece(sCallV('TIU REQUIRES COSIGNATURE', [ATitle, ADocType, AUser]), U, 1) <> '1';
end;

procedure DefaultCosigner(var IEN: Int64; var Name: string);
{ returns the IEN (from the New Person file) and Name of this user's default cosigner }
begin
  if uTIUPrefs = nil then LoadTIUPrefs;
  IEN := uTIUPrefs.DfltCosigner;
  Name := uTIUPrefs.DfltCosignerName;
end;

function ReturnMaxNotes: Integer;
begin
  if uTIUPrefs = nil then LoadTIUPrefs;
  Result := uTIUPrefs.MaxNotes;
  if Result = 0 then Result := 100;
end;

function SortNotesAscending: Boolean;
{ returns true if progress notes should be sorted from oldest to newest (chronological) }
begin
  if uTIUPrefs = nil then LoadTIUPrefs;
  Result := uTIUPrefs.SortAscending;
end;

function DfltTIULocation: Integer;
{ returns the IEN of the user defined default progress note title (if any) }
begin
  if uTIUPrefs = nil then LoadTIUPrefs;
  Result := uTIUPrefs.DfltLoc;
end;

function DfltTIULocationName: string;
{ returns the name of the user defined default progress note title (if any) }
begin
  if uTIUPrefs = nil then LoadTIUPrefs;
  Result := uTIUPrefs.DfltLocName;
end;

{ Data Retrieval --------------------------------------------------------------------------- }

procedure ActOnDocument(var AuthSts: TActionRec; IEN: Integer; const ActionName: string);
var
  x: string;
begin
  if not (IEN > 0) then
  begin
    AuthSts.Success := True;
    AuthSts.Reason := '';
    Exit;
  end;
  x := sCallV('TIU AUTHORIZATION', [IEN, ActionName]);
  AuthSts.Success := Piece(x, U, 1) = '1';
  AuthSts.Reason  := Piece(x, U, 2);
end;

function AuthorSignedDocument(IEN: Integer): boolean;
begin
  Result := SCallV('TIU HAS AUTHOR SIGNED?', [IEN, User.DUZ]) = '1';
end;

function CosignDocument(IEN: Integer): Boolean;
var
  x: string;
begin
  x := sCallV('TIU WHICH SIGNATURE ACTION', [IEN]);
  Result := x = 'COSIGNATURE';
end;

(*function CPTRequiredForNote(IEN: Integer): Boolean;
begin
  If IEN > 0 then
    Result := sCallV('ORWPCE CPTREQD', [IEN]) = '1'
  else
    Result := False;
end;*)

procedure ListConsultRequests(Dest: TStrings);
{ lists outstanding consult requests for a patient: IEN^Request D/T^Service^Procedure }
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('GMRC LIST CONSULT REQUESTS', [Patient.DFN]);
  //kt //codex original -->   //MixedCaseList(RPCBrokerV.Results);
  //kt //codex original -->   { remove first returned string, it is just a count }
  //kt //codex original -->   if RPCBrokerV.Results.Count > 0 then RPCBrokerV.Results.Delete(0);
  //kt //codex original -->   SetListFMDateTime('mmm dd,yy hh:nn', TStringList(RPCBrokerV.Results), U, 2);
  //kt //codex original -->   FastAssign(RPCBrokerV.Results, Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'GMRC LIST CONSULT REQUESTS', [Patient.DFN]);
    //MixedCaseList(BrokerResults);
    { remove first returned string, it is just a count }
    if BrokerResults.Count > 0 then begin
      BrokerResults.Delete(0);
    end;
    SetListFMDateTime('mmm dd,yy hh:nn', BrokerResults, U, 2);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListNotes(Dest: TStrings; Context: Integer; Early, Late: TFMDateTime;
  Person: int64; OccLim: Integer; SortAscending: Boolean);
{ retrieves existing progress notes for a patient according to the parameters passed in
  Pieces: IEN^Title^FMDateOfNote^Patient^Author^Location^Status^Visit
  Return: IEN^ExDateOfNote^Title, Location, Author^ImageCount^Visit }
var
  i: Integer;
  x: string;
  SortSeq: Char;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  if SortAscending then SortSeq := 'A' else SortSeq := 'D';
  //if OccLim = 0 then OccLim := MaxNotesReturned;
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('TIU DOCUMENTS BY CONTEXT',
  //kt //codex original -->          [3, Context, Patient.DFN, Early, Late, Person, OccLim, SortSeq]);
  //kt //codex original -->   with RPCBrokerV do
  //kt //codex original -->   begin
  //kt //codex original -->     for i := 0 to Results.Count - 1 do
  //kt //codex original -->     begin
  //kt //codex original -->       x := Results[i];
  //kt //codex original -->       x := Piece(x, U, 1) + U + FormatFMDateTime('mmm dd,yy', MakeFMDateTime(Piece(x, U, 3))) +
  //kt //codex original -->            U + Piece(x, U, 2) + ', ' + Piece(x, U, 6) + ', ' + Piece(Piece(x, U, 5), ';', 2) +
  //kt //codex original -->            U + Piece(x, U, 11) + U + Piece(x, U, 8) + U + Piece(x, U, 3);
  //kt //codex original -->       Results[i] := x;
  //kt //codex original -->     end; {for}
  //kt //codex original -->     FastAssign(RPCBrokerV.Results, Dest);
  //kt //codex original -->   end; {with}
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'TIU DOCUMENTS BY CONTEXT',
         [3, Context, Patient.DFN, Early, Late, Person, OccLim, SortSeq]);
    for i := 0 to BrokerResults.Count - 1 do begin
      x := BrokerResults[i];
      x := Piece(x, U, 1) + U + FormatFMDateTime('mmm dd,yy', MakeFMDateTime(Piece(x, U, 3))) +
           U + Piece(x, U, 2) + ', ' + Piece(x, U, 6) + ', ' + Piece(Piece(x, U, 5), ';', 2) +
           U + Piece(x, U, 11) + U + Piece(x, U, 8) + U + Piece(x, U, 3);
      BrokerResults[i] := x;
    end; {for}
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListNotesForTree(Dest: TStrings; Context: Integer; Early, Late: TFMDateTime;
  Person: int64; OccLim: Integer; SortAscending: Boolean);
{ retrieves existing progress notes for a patient according to the parameters passed in
  Pieces: IEN^Title^FMDateOfNote^Patient^Author^Location^Status^Visit
  Return: IEN^ExDateOfNote^Title, Location, Author^ImageCount^Visit }
var
  SortSeq: Char;
const
  SHOW_ADDENDA = True;
begin
  if SortAscending then SortSeq := 'A' else SortSeq := 'D';
  if Context > 0 then
    begin
      //kt //codex original --> CallV('TIU DOCUMENTS BY CONTEXT', [3, Context, Patient.DFN, Early, Late, Person, OccLim, SortSeq, SHOW_ADDENDA]);
      //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
      tCallV(Dest, 'TIU DOCUMENTS BY CONTEXT', [3, Context, Patient.DFN, Early, Late, Person, OccLim, SortSeq, SHOW_ADDENDA]); //kt //codex 11/27/26
    end;
end;

procedure GetNoteInfo(Dest : TStrings; IEN : string);   //kt added 12/9/2020
{Gets information about selected notes.
  Input: IEN can be 1 or more TIU-IEN values.  E.g. '12345' or '12345^23456^45678'
  Output: Dest[0]='1^OK' or '-1^Error message'
          Dest[i]=string with pieces as below
   piece 1:  TIU IEN
         2:  DisplayTitle         e.g. Addendum to LAB/XRAYS/STUDIES RESULTS
         3:  FMReferenceDate(#1301)   e.g. 3150422.174108
         4:  PatientName   e.g. ZZTEST, BABY  (Z0103)
         5:  AuthorIEN;AuthorSigName;AuthorName   e.g. 168;KEVIN S TOPPENBERG, MD;TOPPENBERG,KEVIN S
         6:  LocationName   e.g. Laughlin_Office
         7:  Status  e.g. unsigned
         8:  Adm[or Visit]: DateStr;FMDT   e.g. Visit: 04/21/15;3150421.083119
         9:  Dis: DateStr;FMDT   e.g. "        ;"
        10:  REQUESTING PACKAGE REFERENCE IEN(var ptr)  e.g. ""
        11:  Image Count   e.g. 0
        12:  Subject(#1701)  e.g. ""
        13:  Prefix (child indicator)   e.g. "+"
        14:  ParentIEN (#.06), or IDParentien (#2101), or Context, or 1  e.g. 361381
        15:  ID Sort indicator  e.g.  ""
        16:  Highlight Note  ELH   8/4/16
        17:  Hospital Note   ELH   4/30/19
}
begin
  //kt //codex original --> CallV('TMG CPRS GET NOTES INFO', [IEN]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'TMG CPRS GET NOTES INFO', [IEN]); //kt //codex 11/27/26
end;

procedure ListDCSumm(Dest: TStrings);
{ returns the list of discharge summaries for a patient - see ListNotes for pieces }
var
  i: Integer;
  x: string;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('TIU SUMMARIES', [Patient.DFN]);
  //kt //codex original -->   with RPCBrokerV do
  //kt //codex original -->   begin
  //kt //codex original -->     SortByPiece(TStringList(Results), U, 3);     // sort on date/time of summary
  //kt //codex original -->     for i := 0 to Results.Count - 1 do
  //kt //codex original -->     begin
  //kt //codex original -->       x := Results[i];
  //kt //codex original -->       x := Piece(x, U, 1) + U + FormatFMDateTime('mmm dd,yy', MakeFMDateTime(Piece(x, U, 3)))
  //kt //codex original -->            + U + Piece(x, U, 2) + ', ' + Piece(x, U, 6) + ', ' + Piece(Piece(x, U, 5), ';', 2);
  //kt //codex original -->       Results[i] := x;
  //kt //codex original -->     end; {for}
  //kt //codex original -->     FastAssign(RPCBrokerV.Results, Dest);
  //kt //codex original -->   end; {with}
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'TIU SUMMARIES', [Patient.DFN]);
    SortByPiece(BrokerResults, U, 3);     // sort on date/time of summary
    for i := 0 to BrokerResults.Count - 1 do begin
      x := BrokerResults[i];
      x := Piece(x, U, 1) + U + FormatFMDateTime('mmm dd,yy', MakeFMDateTime(Piece(x, U, 3)))
           + U + Piece(x, U, 2) + ', ' + Piece(x, U, 6) + ', ' + Piece(Piece(x, U, 5), ';', 2);
      BrokerResults[i] := x;
    end; {for}
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure LoadDocumentText(Dest: TStrings; IEN: Integer; var VIsHTML : boolean);
{ returns the text of a document (progress note, discharge summary, etc.) }
begin
//kt //codex original -->   //kt overloading 2nd parameter to pass new, custom 'A' param.  Param is optional.
//kt //codex original -->   //kt 'A' means get note and child components and grandchild etc components. Without 'A', granchild components are ignored.
//kt //codex original -->   CallV('TIU GET RECORD TEXT', [IEN, 'VIEW;A']);
  //kt //codex original --> CallV('TIU GET RECORD TEXT', [IEN]); //kt //codex 9/8/26
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'TIU GET RECORD TEXT', [IEN]); //kt //codex 11/27/26 //kt //codex 9/8/26
  VIsHTML := IsHTML(Dest);
  if VIsHTML then ScanForSubs(Dest);
end;

procedure LoadDetailText(Dest: TStrings; IEN: Integer);    //**KCM**
begin
  //kt //codex original --> CallV('TIU DETAILED DISPLAY', [IEN]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'TIU DETAILED DISPLAY', [IEN]); //kt //codex 11/27/26
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure GetNoteForEdit(var EditRec: TEditNoteRec; IEN: Integer);
//kt //codex original --> { retrieves internal/external values for progress note fields & loads them into EditRec
//kt //codex original -->   Fields: Title:.01, RefDate:1301, Author:1204, Cosigner:1208, Subject:1701, Location:1205 }
//kt //codex original --> var
//kt //codex original -->   i, j: Integer;
//kt //codex original -->   //x: string;
//kt //codex original -->
//kt //codex original -->   function FindDT(const FieldID: string): TFMDateTime;
//kt //codex original -->   var
//kt //codex original -->     i: Integer;
//kt //codex original -->   begin
//kt //codex original -->     Result := 0;
//kt //codex original -->     with RPCBrokerV do for i := 0 to Results.Count - 1 do
//kt //codex original -->       if Piece(Results[i], U, 1) = FieldID then
//kt //codex original -->       begin
//kt //codex original -->         Result := MakeFMDateTime(Piece(Results[i], U, 2));
//kt //codex original -->         Break;
//kt //codex original -->       end;
//kt //codex original -->   end;
//kt //codex original -->
//kt //codex original -->   function FindExt(const FieldID: string): string;
//kt //codex original -->   var
//kt //codex original -->     i: Integer;
//kt //codex original -->   begin
//kt //codex original -->     Result := '';
//kt //codex original -->     with RPCBrokerV do for i := 0 to Results.Count - 1 do
//kt //codex original -->       if Piece(Results[i], U, 1) = FieldID then
//kt //codex original -->       begin
//kt //codex original -->         Result := Piece(Results[i], U, 3);
//kt //codex original -->         Break;
//kt //codex original -->       end;
//kt //codex original -->   end;
//kt //codex original -->
//kt //codex original -->   function FindInt(const FieldID: string): Integer;
//kt //codex original -->   var
//kt //codex original -->     i: Integer;
//kt //codex original -->   begin
//kt //codex original -->     Result := 0;
//kt //codex original -->     with RPCBrokerV do for i := 0 to Results.Count - 1 do
//kt //codex original -->       if Piece(Results[i], U, 1) = FieldID then
//kt //codex original -->       begin
//kt //codex original -->         Result := StrToIntDef(Piece(Results[i], U, 2), 0);
//kt //codex original -->         Break;
//kt //codex original -->       end;
//kt //codex original -->   end;
//kt //codex original -->
//kt //codex original -->   function FindInt64(const FieldID: string): Int64;
//kt //codex original -->   var
//kt //codex original -->     i: Integer;
//kt //codex original -->   begin
//kt //codex original -->     Result := 0;
//kt //codex original -->     with RPCBrokerV do for i := 0 to Results.Count - 1 do
//kt //codex original -->       if Piece(Results[i], U, 1) = FieldID then
//kt //codex original -->       begin
//kt //codex original -->         Result := StrToInt64Def(Piece(Results[i], U, 2), 0);
//kt //codex original -->         Break;
//kt //codex original -->       end;
//kt //codex original -->   end;
//kt //codex original -->
//kt //codex original -->   function FindVal(const FieldID: string): string;
//kt //codex original -->   var
//kt //codex original -->     i: Integer;
//kt //codex original -->   begin
//kt //codex original -->     Result := '';
//kt //codex original -->     with RPCBrokerV do for i := 0 to Results.Count - 1 do
//kt //codex original -->       if Piece(Results[i], U, 1) = FieldID then
//kt //codex original -->       begin
//kt //codex original -->         Result := Piece(Results[i], U, 2);
//kt //codex original -->         Break;
//kt //codex original -->       end;
//kt //codex original -->   end;
//kt //codex original -->
//kt //codex original --> begin
//kt //codex original -->   CallV('TIU LOAD RECORD FOR EDIT', [IEN, '.01;.06;.07;1301;1204;1208;1701;1205;1405;2101;70201;70202']);
//kt //codex original -->   FillChar(EditRec, SizeOf(EditRec), 0);
//kt //codex original -->   with EditRec do
//kt //codex original -->   begin
//kt //codex original -->     Title        := FindInt('.01');
//kt //codex original -->     TitleName    := FindExt('.01');
//kt //codex original -->     DateTime     := FindDT('1301');
//kt //codex original -->     Author       := FindInt64('1204');
//kt //codex original -->     AuthorName   := FindExt('1204');
//kt //codex original -->     Cosigner     := FindInt64('1208');
//kt //codex original -->     CosignerName := FindExt('1208');
//kt //codex original -->     Subject      := FindExt('1701');
//kt //codex original -->     Location     := FindInt('1205');
//kt //codex original -->     LocationName := FindExt('1205');
//kt //codex original -->     IDParent     := FindInt('2101');
//kt //codex original -->     ClinProcSummCode := FindInt('70201');
//kt //codex original -->     ClinProcDateTime := FindDT('70202');
//kt //codex original -->     VisitDate    := FindDT('.07');
//kt //codex original -->     PkgRef       := FindVal('1405');
//kt //codex original -->     PkgIEN       := StrToIntDef(Piece(PkgRef, ';', 1), 0);
//kt //codex original -->     PkgPtr       := Piece(PkgRef, ';', 2);
//kt //codex original --> //kt //codex original -->     IsComponent  := (Pos('['+Subject+']',TitleName)=1); //kt added
//kt //codex original -->     if Title = TYP_ADDENDUM then Addend := FindInt('.06');
//kt //codex original -->     with RPCBrokerV do
//kt //codex original -->     begin
//kt //codex original -->       for i := 0 to Results.Count - 1 do if Results[i] = '$TXT' then break;
//kt //codex original -->       for j := i downto 0 do Results.Delete(j);
//kt //codex original -->       // -------------------- v19.1 (RV) LOST NOTES?----------------------------
//kt //codex original -->       //Lines := Results;   'Lines' is being overwritten by subsequent Broker calls
//kt //codex original -->       if not Assigned(Lines) then Lines := TStringList.Create;
//kt //codex original -->       FastAssign(RPCBrokerV.Results, Lines);
//kt //codex original -->       // -----------------------------------------------------------------------
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original --> end;
procedure GetNoteForEdit(var EditRec: TEditNoteRec; IEN: Integer); //kt //codex 11/27/26 -- begin mod --
{ retrieves internal/external values for progress note fields & loads them into EditRec
  Fields: Title:.01, RefDate:1301, Author:1204, Cosigner:1208, Subject:1701, Location:1205 }
var
  i, j: Integer;
  BrokerResults: TStringList;
  //x: string;

  function FindDT(const FieldID: string): TFMDateTime;
  var
    i: Integer;
  begin
    Result := 0;
    for i := 0 to BrokerResults.Count - 1 do begin
      if Piece(BrokerResults[i], U, 1) = FieldID then begin
        Result := MakeFMDateTime(Piece(BrokerResults[i], U, 2));
        Break;
      end;
    end;
  end;

  function FindExt(const FieldID: string): string;
  var
    i: Integer;
  begin
    Result := '';
    for i := 0 to BrokerResults.Count - 1 do begin
      if Piece(BrokerResults[i], U, 1) = FieldID then begin
        Result := Piece(BrokerResults[i], U, 3);
        Break;
      end;
    end;
  end;

  function FindInt(const FieldID: string): Integer;
  var
    i: Integer;
  begin
    Result := 0;
    for i := 0 to BrokerResults.Count - 1 do begin
      if Piece(BrokerResults[i], U, 1) = FieldID then begin
        Result := StrToIntDef(Piece(BrokerResults[i], U, 2), 0);
        Break;
      end;
    end;
  end;

  function FindInt64(const FieldID: string): Int64;
  var
    i: Integer;
  begin
    Result := 0;
    for i := 0 to BrokerResults.Count - 1 do begin
      if Piece(BrokerResults[i], U, 1) = FieldID then begin
        Result := StrToInt64Def(Piece(BrokerResults[i], U, 2), 0);
        Break;
      end;
    end;
  end;

  function FindVal(const FieldID: string): string;
  var
    i: Integer;
  begin
    Result := '';
    for i := 0 to BrokerResults.Count - 1 do begin
      if Piece(BrokerResults[i], U, 1) = FieldID then begin
        Result := Piece(BrokerResults[i], U, 2);
        Break;
      end;
    end;
  end;

begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'TIU LOAD RECORD FOR EDIT', [IEN, '.01;.06;.07;1301;1204;1208;1701;1205;1405;2101;70201;70202']);
    FillChar(EditRec, SizeOf(EditRec), 0);
    with EditRec do
    begin
      Title        := FindInt('.01');
      TitleName    := FindExt('.01');
      DateTime     := FindDT('1301');
      Author       := FindInt64('1204');
      AuthorName   := FindExt('1204');
      Cosigner     := FindInt64('1208');
      CosignerName := FindExt('1208');
      Subject      := FindExt('1701');
      Location     := FindInt('1205');
      LocationName := FindExt('1205');
      IDParent     := FindInt('2101');
      ClinProcSummCode := FindInt('70201');
      ClinProcDateTime := FindDT('70202');
      VisitDate    := FindDT('.07');
      PkgRef       := FindVal('1405');
      PkgIEN       := StrToIntDef(Piece(PkgRef, ';', 1), 0);
      PkgPtr       := Piece(PkgRef, ';', 2);
  //kt //codex original -->     IsComponent  := (Pos('['+Subject+']',TitleName)=1); //kt added
      if Title = TYP_ADDENDUM then begin
        Addend := FindInt('.06');
      end;
      for i := 0 to BrokerResults.Count - 1 do begin
        if BrokerResults[i] = '$TXT' then begin
          Break;
        end;
      end;
      for j := i downto 0 do begin
        BrokerResults.Delete(j);
      end;
      if not Assigned(Lines) then begin
        Lines := TStringList.Create;
      end;
      FastAssign(BrokerResults, Lines);
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function VisitStrForNote(IEN: Integer): string;
begin
  Result := sCallV('ORWPCE NOTEVSTR', [IEN]);
end;

function TitleForNote(IEN: Int64): Integer;
begin
  Result := StrToIntDef(sCallV('TIU GET DOCUMENT TITLE', [IEN]), 3);
//  with RPCBrokerV do
//  begin
//    ClearParameters := True;
//    RemoteProcedure := 'XWB GET VARIABLE VALUE';
//    Param[0].PType := reference;
//    Param[0].Value := '$G(^TIU(8925,' + IntToStr(IEN) + ',0))';
//    CallBroker;
//    Result := StrToIntDef(Piece(Results[0], U, 1), 3);
//  end;
end;

function GetPackageRefForNote(NoteIEN: integer): string;
begin
  Result := sCallV('TIU GET REQUEST', [NoteIEN]);
end;

function GetConsultIENforNote(NoteIEN: integer): Integer;
var
  x: string;
begin
  x := sCallV('TIU GET REQUEST', [NoteIEN]);
  if Piece(x, ';', 2) <> PKG_CONSULTS then
    Result := -1
  else
    Result := StrTOIntDef(Piece(x, ';', 1), -1);
end;

procedure LockDocument(IEN: Int64; var AnErrMsg: string);
var
  //kt //codex original --> x: string;
  LockedByAnotherSession: Boolean; //kt //codex 11/30/26
begin
  //kt //codex original --> x := sCallV('TIU LOCK RECORD', [IEN]);
  //kt //codex original --> if CharAt(x, 1) = '0' then AnErrMsg := '' else AnErrMsg := Piece(x, U, 2);
  LockDocument(IEN, AnErrMsg, LockedByAnotherSession); //kt //codex 11/30/26
end;

procedure LockDocument(IEN: Int64; var AnErrMsg: string; out LockedByAnotherSession: Boolean);
//kt //codex added entire procedure 11/30/26
var
  Reply, Status: string;
begin
  Reply := sCallV('TIU LOCK RECORD', [IEN]);
  Status := Piece(Reply, U, 1);
  LockedByAnotherSession := Status = '1';
  AnErrMsg := '';
  if Status = '0' then begin
    Exit;
  end;
  AnErrMsg := Trim(Piece(Reply, U, 2));
  if AnErrMsg = '' then begin
    AnErrMsg := 'VistA did not confirm the note lock.';
  end;
end;

procedure UnlockDocument(IEN: Int64);
begin
  CallV('TIU UNLOCK RECORD', [IEN]);
end;

function LastSaveClean(IEN: Int64): Boolean;
begin
  Result := sCallV('TIU WAS THIS SAVED?', [IEN]) = '1';
end;

function GetTIUListItem(IEN: Int64): string;
begin
  Result := sCallV('ORWTIU GET LISTBOX ITEM', [IEN]);
end;

{ Data Updates ----------------------------------------------------------------------------- }

(*procedure ClearCPTRequired(IEN: Integer);
{ sets CREDIT STOP CODE ON COMPLETION to NO when no more need to get encounter information }
begin
  with RPCBrokerV do
  begin
    ClearParameters := True;
    RemoteProcedure := 'TIU UPDATE RECORD';
    Param[0].PType := literal;
    Param[0].Value := IntToStr(IEN);
    Param[1].PType := list;
    with Param[1] do Mult['.11']  := '0';          //  **** block removed in v19.1  {RV} ****
    CallBroker;
  end;
end;*)

procedure DeleteDocument(var DeleteSts: TActionRec; IEN: Integer; const Reason: string);
{ delete a TIU document given the internal entry number, return reason if unable to delete }
var
  x: string;
begin
  x := sCallV('TIU DELETE RECORD', [IEN, Reason]);
  DeleteSts.Success := Piece(x, U, 1) = '0';
  DeleteSts.Reason  := Piece(x, U, 2);
end;

function JustifyDocumentDelete(IEN: Integer): Boolean;
begin
  Result := sCallV('TIU JUSTIFY DELETE?', [IEN]) = '1';
end;

procedure SignDocument(var SignSts: TActionRec; IEN: Integer; const ESCode: string);
{ update signed status of a TIU document, return reason if signature is not accepted }
var
  x: string;
begin
(*  with RPCBrokerV do                           // temp - to insure sign doesn't go interactive
  begin
    ClearParameters := True;
    RemoteProcedure := 'TIU UPDATE RECORD';
    Param[0].PType := literal;
    Param[0].Value := IntToStr(IEN);
    Param[1].PType := list;
    with Param[1] do Mult['.11']  := '0';                 //  **** block removed in v19.1  {RV} ****
    CallBroker;
  end;                                         // temp - end*)
  x := sCallV('TIU SIGN RECORD', [IEN, ESCode]);
  SignSts.Success := Piece(x, U, 1) = '0';
  SignSts.Reason  := Piece(x, U, 2);
end;

function DisplayCosignerDialog(IEN: Int64): boolean;
//kt
{ determine if cosigner dialog should be displayed for TIU Document Type }
var
  x: string;
begin
  x := sCallV('TMG CPRS DISPLAY COS DIALOG', [IEN,User.DUZ]);
  result := (x='1');
end;

function GetTMGPSCode(IEN: Int64): string;
//kt
{ determine if cosigner dialog should be displayed for TIU Document Type }
//var
//  x: string;
begin
  result := '';
  if sCallV('XWB IS RPC AVAILABLE',['TMG CPRS GET CUSTOM PS CODE'])='1' then
    result := sCallV('TMG CPRS GET CUSTOM PS CODE', [IEN]);
end;


procedure ClearTemplateSearchCache;
//kt //codex added entire procedure 12/6/26
begin
  Inc(TemplateSearchGeneration);
  TemplateSearchPending := False;
  FreeAndNil(TemplateSearchRows);
end;

procedure CacheTemplateSearchRows(Rows: TStrings; DUZ: Int64);
//kt //codex added entire procedure 12/6/26
begin
  if (Rows = nil) or (Rows.Count = 0) or (Piece(Rows[0], U, 1) <> '1') then begin
    Exit;
  end;
  if TemplateSearchRows = nil then begin
    TemplateSearchRows := TStringList.Create;
  end;
  FastAssign(Rows, TemplateSearchRows);
  TemplateSearchUser := DUZ;
end;

procedure PrefetchTemplateSearch;
//kt //codex added entire procedure 12/6/26
var
  RequestedUser: Int64;
  Generation: Cardinal;
begin
  RequestedUser := User.DUZ;
  if (RequestedUser <= 0) or TemplateSearchPending or RPCBrokerBusy or
    (Assigned(TemplateSearchRows) and (TemplateSearchUser = RequestedUser)) then begin
    Exit;
  end;
  Generation := TemplateSearchGeneration;
  TemplateSearchPending := True;
  try
    Async_tCallV(TemplateSearchRPC, ['', RequestedUser, '0'],
      procedure(Results: TStrings; const ErrorMessage: string)
      begin
        if Generation <> TemplateSearchGeneration then begin
          Exit;
        end;
        TemplateSearchPending := False;
        if ErrorMessage <> '' then begin
          OutputDebugString(PChar('Template search prefetch: ' + ErrorMessage));
          Exit;
        end;
        if (User.DUZ = RequestedUser) and
          ((TemplateSearchRows = nil) or (TemplateSearchUser <> RequestedUser)) then begin
          CacheTemplateSearchRows(Results, RequestedUser);
        end;
      end);
  except
    on E: EBrokerError do begin
      TemplateSearchPending := False;
      OutputDebugString(PChar('Template search prefetch: ' + E.Message));
    end;
  end;
end;

function TMGSearchTemplates(OutSL : TStringList; SearchTerm : string; DUZ : Int64; CaseSensitiveStr : string = '0') : string;
var  //kt //codex 12/6/26
  UseCache: Boolean;  //kt //codex 12/6/26
begin
  Result := '-1^Unknown error';
  //kt //codex original --> CallV('TMG CPRS SEARCH TEMPLATE', [SearchTerm, DUZ, CaseSensitiveStr]);
  //kt //codex original --> OutSL.Assign(RPCBrokerV.Results);
  UseCache := (SearchTerm = '') and (CaseSensitiveStr = '0');  //kt //codex 12/6/26
  if UseCache and Assigned(TemplateSearchRows) and (TemplateSearchUser = DUZ) then begin  //kt //codex 12/6/26
    FastAssign(TemplateSearchRows, OutSL);  //kt //codex 12/6/26
  end else begin  //kt //codex 12/6/26
    tCallV(OutSL, TemplateSearchRPC, [SearchTerm, DUZ, CaseSensitiveStr]);  //kt //codex 12/6/26
    if UseCache then begin  //kt //codex 12/6/26
      CacheTemplateSearchRows(OutSL, DUZ);  //kt //codex 12/6/26
    end;  //kt //codex 12/6/26
  end;  //kt //codex 12/6/26
  if OutSL.Count > 0 then begin
    Result := OutSL.Strings[0];
    OutSL.Delete(0);
  end;
end;


procedure AddProblemLink(RPCResult : TStrings; DocIEN, ProbIEN : string; POVIEN : string = '');
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //kt added entire function 5/15
//kt //codex original --> begin
//kt //codex original -->   RPCBrokerV.ClearParameters := True;
//kt //codex original -->   RPCBrokerV.RemoteProcedure := 'TMG CPRS PROBLEM LINK';
//kt //codex original -->   RPCBrokerV.Param[1].PType := list;
//kt //codex original -->   RPCBrokerV.Param[1].Mult['"PATIENT"'] := Patient.DFN;
//kt //codex original -->   RPCBrokerV.Param[1].Mult['"ADD",1,"DOC"'] := DocIEN;
//kt //codex original -->   RPCBrokerV.Param[1].Mult['"ADD",1,"PROB"'] := ProbIEN;
//kt //codex original -->   if POVIEN<> '' then RPCBrokerV.Param[1].Mult['"ADD",1,"POV"'] := POVIEN;
//kt //codex original -->   CallBroker;
//kt //codex original -->   FastAssign(RPCBrokerV.Results, RPCResult);
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  LinkParam: TParamRecord;
begin
  LinkParam := TParamRecord.Create(nil);
  try
    LinkParam.PType := list;
    LinkParam.Mult['"PATIENT"'] := Patient.DFN;
    LinkParam.Mult['"ADD",1,"DOC"'] := DocIEN;
    LinkParam.Mult['"ADD",1,"PROB"'] := ProbIEN;
    if POVIEN <> '' then begin
      LinkParam.Mult['"ADD",1,"POV"'] := POVIEN;
    end;
    tCallV(RPCResult, 'TMG CPRS PROBLEM LINK', [LinkParam]);
  finally
    LinkParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --


procedure ReadProblemLink(RPCResult : TStrings; ProbIEN : string);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //kt added entire function 5/15
//kt //codex original --> begin
//kt //codex original -->   RPCBrokerV.ClearParameters := True;
//kt //codex original -->   RPCBrokerV.RemoteProcedure := 'TMG CPRS PROBLEM LINK';
//kt //codex original -->   RPCBrokerV.Param[1].PType := list;
//kt //codex original -->   RPCBrokerV.Param[1].Mult['"PATIENT"'] := Patient.DFN;
//kt //codex original -->   RPCBrokerV.Param[1].Mult['"READ","PROB","'+ProbIEN+'"'] := '""';
//kt //codex original -->   CallBroker;
//kt //codex original -->   FastAssign(RPCBrokerV.Results, RPCResult);
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  LinkParam: TParamRecord;
begin
  LinkParam := TParamRecord.Create(nil);
  try
    LinkParam.PType := list;
    LinkParam.Mult['"PATIENT"'] := Patient.DFN;
    LinkParam.Mult['"READ","PROB","' + ProbIEN + '"'] := '""';
    tCallV(RPCResult, 'TMG CPRS PROBLEM LINK', [LinkParam]);
  finally
    LinkParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure ProblemTopics(RPCResult : TStrings; Command : string; Section : string = 'HPI'; Option: string=''; SDT : string = ''; EDT : string = '');
//kt added entire function 5/15
//Command should be: 'LIST' or 'SUM1'
//Section should be: 'HPI' (default) or 'A&P'
//Option: used only when Command = 'SUM1'.  It is topic to summarize.
//   Format for option:  TopicName, TopicName2, TopicName3, ...  (i.e. 1 or more names allowed)
{  ;"INPUT: OUT -- AN OUT PARAMETER.  PASS BY REFERENCE.  Format depends on CMD
  ;"        If CMD="LIST", then
  ;"          OUT(0)="1^OK" or "-1^Error message"
  ;"          OUT(#)=<TOPIC NAME>^<IEN8925>^<FM DT>
  ;"        If CMD="SUM1", then
  ;"          OUT(0)="1^OK" or "-1^Error message"
  ;"          OUT(#)=FMDT^line#^line of text
  ;"       CMD -- The mode of the function.  Should be: 'LIST', or 'SUM1'
  ;"       ADFN -- PATIENT IEN NUMBER
  ;"       SECTION -- 'HPI', or 'A&P'  OPTIONAL.  Default is 'HPI'
  ;"       OPTION -- if CMD="SUM1", then this should be name of desired topic for summary.
  ;"            To provide multiple topic names, separate by "," character.  E.g.
  ;"             "HTN,HYPERTENSION.,HYPERTENSION"
  ;"       SDT -- FM date for starting date range.  OPTIONAL.  Default = 0;
  ;"       EDT -- FM date for ENDING date range.  OPTIONAL.  Default = 9999999;}
begin
  //kt //codex original --> CallV('TMG CPRS PROBLEM TOPICS', [Command, Patient.DFN, Section, Option, SDT, EDT]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, RPCResult);
  tCallV(RPCResult, 'TMG CPRS PROBLEM TOPICS', [Command, Patient.DFN, Section, Option, SDT, EDT]); //kt //codex 11/27/26
end;

procedure TMGTopicLinks(RPCResult : TStrings; Input: TStringList);
//kt added entire function 5/15
//Input syntax:
//          NOTE: one or many lines can be passed.  Each is a separate command,
//              and are executed in the number order #
//          Input(#)='<CMD>^<Info>...'
//            <CMD> can be:
//               'SET', in which case <Info> should be as follows:
//                   'SET^<DFN>^<TopicName>^<ProblemIEN>^<ICD_INFO*>^<SCTIEN>'  <-- can have any combo of IENS's
//                   'SET^1234^A-fib^5678'
//                   NOTE: ProblemIEN is IEN in 9000011, SCT is snowmed code in ____ (to do!)
//                   NOTE: *For ICD_INFO, format should be:
//                        '<ICD_IEN>;<ICD_CODE>;<ICD_CODING_SYS>;<AS-OF FMDT>'
//                        ICD_IEN is IEN in 80.   If valid IEN provided, then rest is optional and ignored
//                        ICD_CODE e.g. I10 for Essential HTN
//                        ICD_CODING_SYS.  e.g. 10D for ICD 10
//                        AS-OF FMDT: FMDT for date lookup.  Default is NOW
//               'GET', in which case <Info> should be as follows:
//                   'GET^<DFN>^PROB=<ProblemIEN>'
//                or 'GET^<DFN>^TOPIC=<TopicName>'
//                or 'GET^<DFN>^ICD=<ICDIEN>'
//                or 'GET^<DFN>^SCT=<SCTIEN>'  <-- to do!
//                or 'GET^<DFN>^ALL'
//               'KILL', in which case <Info> should be as follows:
//                   'KILL^<DFN>^<TopicName>'
//---- Result syntax ---
//Output: Out(0)=1^OK   <-- only if all filings were OK, otherwise -1^Problem
//        Out(#)=1^OK  or -1^ErrorMessage  <-- if line command was a SET or KILL command
//        Out(#)=<result value>   <-- if line command was a GET command.
//         e.g.   1^OK^DFN^PROB=<ProblemIEN>^TOPIC=<Name>,<Name>,<Name>,....   <-- if input was PROB=<IEN>
//          or    1^OK^DFN^ICD=<ICDIEN>^^TOPIC=<Name>,<Name>,<Name>,....       <-- if input was ICD=<IEN>
//          or    1^OK^DFN^TOPIC=<TopicName>^PROB=<IEN>                        <-- if input was TOPIC=<Name>
//          or    1^OK^DFN^TOPIC=<TopicName>^PROB=<IEN>^ICD=<ICDIEN>^SCT=<SCTIEN> <-- if input was ALL  (SCT IS STILL TO DO...)
//          or   -1^Error Message
//        The # will match the # from the IN array
begin
  //kt //codex original --> CallV('TMG CPRS TOPIC LINKS', [Input]);  //WAS TMG CPRS TOPIC PROBLEM LINK
  //kt //codex original --> FastAssign(RPCBrokerV.Results, RPCResult);
  tCallV(RPCResult, 'TMG CPRS TOPIC LINKS', [Input]); //kt //codex 11/27/26  //WAS TMG CPRS TOPIC PROBLEM LINK
end;

procedure ProblemTopicLinkSubset(RPCResult : TStrings; DFN: string;
                                 Starting : string=''; Dir : string = ''; Max : string = '');
//kt added entire function 5/15
begin
  //kt //codex original --> CallV('TMG CPRS TOPIC SUBSET', [DFN, Starting, Dir, Max]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, RPCResult);
  tCallV(RPCResult, 'TMG CPRS TOPIC SUBSET', [DFN, Starting, Dir, Max]); //kt //codex 11/27/26
end;

procedure GetSuggestedCodesForTopic(RPCResult : TStrings; TopicName : string; Filtered : boolean = false);
//kt added entired function 4/2023
{
  OUT is filled as follows.
      OUT(0)="1^OK" or "-1^Error Message"
      OUT(#)=<TopicName>^<ICD CodeSystem>^<ICD CODE>^<ICD NAME>^<ProbIEN>^<SCT CODE>^<SCT NAME>

  Topic name is a prior topic name found to match.
    e.g. if input is "edema", and a prior topic of "CHF WITH PEDAL EDEMA" is
    found, then TopicName returned would be "CHF WITH PEDAL EDEMA"

  ICD CodeSystem will typicall by "ICD" or "10D", though others are possible.
    "ICD" means ICD9 coding system
    "10D" means ICD10 coding system

  ICD CODE
    e.g. I10. for ICD-10 system,  or 401.1 for ICD9 syste

  ICD Name
    This is the long name, or description, of the ICD code

  ProbIEN
    This is a link to file 9000011 (PROBLEM)
    This and subsequent nodes are provided only if a linked PROBLEM is found.

  SCT code -- the Snomed code (if any)

  SCT Name -- the Snomed code description (if any)

  If multiple matches found, then multiple will be returned.
  If no entries are found, then none returned.
  Either way, OUT(0) will be "1^OK"
}
var i1, i2 : integer;
    S1, S2 : string;
    Code1, Code2 : string;
begin
  //kt //codex original --> CallV('TMG CPRS TOPIC CODE SUGGEST', [TopicName]);  //WAS TMG CPRS TOPIC PROB SUGGEST
  //kt //codex original --> FastAssign(RPCBrokerV.Results, RPCResult);
  tCallV(RPCResult, 'TMG CPRS TOPIC CODE SUGGEST', [TopicName]); //kt //codex 11/27/26  //WAS TMG CPRS TOPIC PROB SUGGEST
  if RPCResult.Count>0 then RPCResult.Delete(0);  //This should be "1^OK"
  if Filtered then begin
    //Filter out duplicate ICD code entries.....
    //  SL(#)=<TopicName>^<ICD CodeSystem>^<ICD CODE>^<ICD NAME>^<ProbIEN>^<SCT CODE>^<SCT NAME>
    for i2 := RPCResult.Count - 1 downto 1 do begin
      s2 := RPCResult.Strings[i2];
      Code2 := piece(s2, U, 3);
      for i1 := 0 to i2-1 do begin
        s1 := RPCResult.Strings[i1];
        Code1 := piece(s1, U, 3);
        if Code1 <> Code2 then continue;
        if piece(s1, U, 2) <> piece(s2, U, 2) then continue;
        RPCResult.Delete(i2);
        break;
      end;
    end;
  end;

end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure PutNewNote(var CreatedDoc: TCreatedDoc; const NoteRec: TNoteRec);
//kt //codex original --> { create a new progress note with the data in NoteRec and return its internal entry number
//kt //codex original -->   load broker directly since there isn't a good way to set up mutilple subscript arrays }
//kt //codex original --> (*var
//kt //codex original -->   i: Integer;*)
//kt //codex original --> var
//kt //codex original -->   ErrMsg: string;
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'TIU CREATE RECORD';
//kt //codex original -->     Param[0].PType := literal;
//kt //codex original -->     Param[0].Value := Patient.DFN;  //*DFN*
//kt //codex original -->     Param[1].PType := literal;
//kt //codex original -->     Param[1].Value := IntToStr(NoteRec.Title);
//kt //codex original -->     Param[2].PType := literal;
//kt //codex original -->     Param[2].Value := ''; //FloatToStr(Encounter.DateTime);
//kt //codex original -->     Param[3].PType := literal;
//kt //codex original -->     Param[3].Value := ''; //IntToStr(Encounter.Location);
//kt //codex original -->     Param[4].PType := literal;
//kt //codex original -->     Param[4].Value := '';
//kt //codex original -->     Param[5].PType := list;
//kt //codex original -->     with Param[5] do
//kt //codex original -->     begin
//kt //codex original -->       //Mult['.11'] := BOOLCHAR[NoteRec.NeedCPT];  //  **** removed in v19.1  {RV} ****
//kt //codex original -->       Mult['1202'] := IntToStr(NoteRec.Author);
//kt //codex original -->       Mult['1301'] := FloatToStr(NoteRec.DateTime);
//kt //codex original -->       Mult['1205'] := IntToStr(Encounter.Location);
//kt //codex original -->       if NoteRec.Cosigner > 0 then Mult['1208'] := IntToStr(NoteRec.Cosigner);
//kt //codex original -->       if NoteRec.PkgRef <> '' then Mult['1405'] := NoteRec.PkgRef;
//kt //codex original -->       Mult['1701'] := FilteredString(Copy(NoteRec.Subject, 1, 80));
//kt //codex original -->       if NoteRec.IDParent > 0 then Mult['2101'] := IntToStr(NoteRec.IDParent);
//kt //codex original --> (*      if NoteRec.Lines <> nil then
//kt //codex original -->         for i := 0 to NoteRec.Lines.Count - 1 do
//kt //codex original -->           Mult['"TEXT",' + IntToStr(i+1) + ',0'] := FilteredString(NoteRec.Lines[i]);*)
//kt //codex original -->     end;
//kt //codex original -->     Param[6].PType := literal;
//kt //codex original -->     Param[6].Value := Encounter.VisitStr;
//kt //codex original -->     Param[7].PType := literal;
//kt //codex original -->     Param[7].Value := '1';  // suppress commit logic
//kt //codex original -->     CallBroker;
//kt //codex original -->     CreatedDoc.IEN := StrToIntDef(Piece(Results[0], U, 1), 0);
//kt //codex original -->     CreatedDoc.ErrorText := Piece(Results[0], U, 2);
//kt //codex original -->   end;
//kt //codex original -->   if ( NoteRec.Lines <> nil ) and ( CreatedDoc.IEN <> 0 ) then
//kt //codex original -->   begin
//kt //codex original -->     SetText(ErrMsg, NoteRec.Lines, CreatedDoc.IEN, 1);
//kt //codex original -->     if ErrMsg <> '' then
//kt //codex original -->     begin
//kt //codex original -->       CreatedDoc.IEN := 0;
//kt //codex original -->       CreatedDoc.ErrorText := ErrMsg;
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original --> end;
procedure PutNewNote(var CreatedDoc: TCreatedDoc; const NoteRec: TNoteRec); //kt //codex 11/27/26 -- begin mod --
{ create a new progress note with the data in NoteRec and return its internal entry number }
var
  ErrMsg: string;
  RPCParam: TParamRecord;
  BrokerResults: TStringList;
begin
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    //Mult['.11'] := BOOLCHAR[NoteRec.NeedCPT];  //  **** removed in v19.1  {RV} ****
    RPCParam.Mult['1202'] := IntToStr(NoteRec.Author);
    RPCParam.Mult['1301'] := FloatToStr(NoteRec.DateTime);
    RPCParam.Mult['1205'] := IntToStr(Encounter.Location);
    if NoteRec.Cosigner > 0 then begin
      RPCParam.Mult['1208'] := IntToStr(NoteRec.Cosigner);
    end;
    if NoteRec.PkgRef <> '' then begin
      RPCParam.Mult['1405'] := NoteRec.PkgRef;
    end;
    RPCParam.Mult['1701'] := FilteredString(Copy(NoteRec.Subject, 1, 80));
    if NoteRec.IDParent > 0 then begin
      RPCParam.Mult['2101'] := IntToStr(NoteRec.IDParent);
    end;
    BrokerResults := TStringList.Create;
    try
      tCallV(BrokerResults, 'TIU CREATE RECORD', [Patient.DFN, IntToStr(NoteRec.Title), '', '', '', RPCParam, Encounter.VisitStr, '1']);
      CreatedDoc.IEN := StrToIntDef(Piece(BrokerResults[0], U, 1), 0);
      CreatedDoc.ErrorText := Piece(BrokerResults[0], U, 2);
    finally
      BrokerResults.Free;
    end;
  finally
    RPCParam.Free;
  end;
  if ( NoteRec.Lines <> nil ) and ( CreatedDoc.IEN <> 0 ) then begin
    SetText(ErrMsg, NoteRec.Lines, CreatedDoc.IEN, 1);
    if ErrMsg <> '' then begin
      CreatedDoc.IEN := 0;
      CreatedDoc.ErrorText := ErrMsg;
    end;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure PutAddendum(var CreatedDoc: TCreatedDoc; const NoteRec: TNoteRec; AddendumTo: Integer);
//kt //codex original --> { create a new addendum for note identified in AddendumTo, returns IEN of new document
//kt //codex original -->   load broker directly since there isn't a good way to set up mutilple subscript arrays }
//kt //codex original --> var
//kt //codex original -->   ErrMsg: string;
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'TIU CREATE ADDENDUM RECORD';
//kt //codex original -->     Param[0].PType := literal;
//kt //codex original -->     Param[0].Value := IntToStr(AddendumTo);
//kt //codex original -->     Param[1].PType := list;
//kt //codex original -->     with Param[1] do
//kt //codex original -->     begin
//kt //codex original -->       Mult['1202'] := IntToStr(NoteRec.Author);
//kt //codex original -->       Mult['1301'] := FloatToStr(NoteRec.DateTime);
//kt //codex original -->       if NoteRec.Cosigner > 0 then Mult['1208'] := IntToStr(NoteRec.Cosigner);
//kt //codex original --> (*      if NoteRec.Lines <> nil then
//kt //codex original -->         for i := 0 to NoteRec.Lines.Count - 1 do
//kt //codex original -->           Mult['"TEXT",' + IntToStr(i+1) + ',0'] := FilteredString(NoteRec.Lines[i]);*)
//kt //codex original -->     end;
//kt //codex original -->     Param[2].PType := literal;
//kt //codex original -->     Param[2].Value := '1';  // suppress commit logic
//kt //codex original -->     CallBroker;
//kt //codex original -->     CreatedDoc.IEN := StrToIntDef(Piece(Results[0], U, 1), 0);
//kt //codex original -->     CreatedDoc.ErrorText := Piece(Results[0], U, 2);
//kt //codex original -->   end;
//kt //codex original -->   if ( NoteRec.Lines <> nil ) and ( CreatedDoc.IEN <> 0 ) then
//kt //codex original -->   begin
//kt //codex original -->     SetText(ErrMsg, NoteRec.Lines, CreatedDoc.IEN, 1);
//kt //codex original -->     if ErrMsg <> '' then
//kt //codex original -->     begin
//kt //codex original -->       CreatedDoc.IEN := 0;
//kt //codex original -->       CreatedDoc.ErrorText := ErrMsg;
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original --> end;
procedure PutAddendum(var CreatedDoc: TCreatedDoc; const NoteRec: TNoteRec; AddendumTo: Integer); //kt //codex 11/27/26 -- begin mod --
{ create a new addendum for note identified in AddendumTo, returns IEN of new document }
var
  ErrMsg: string;
  RPCParam: TParamRecord;
  BrokerResults: TStringList;
begin
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    RPCParam.Mult['1202'] := IntToStr(NoteRec.Author);
    RPCParam.Mult['1301'] := FloatToStr(NoteRec.DateTime);
    if NoteRec.Cosigner > 0 then begin
      RPCParam.Mult['1208'] := IntToStr(NoteRec.Cosigner);
    end;
    BrokerResults := TStringList.Create;
    try
      tCallV(BrokerResults, 'TIU CREATE ADDENDUM RECORD', [IntToStr(AddendumTo), RPCParam, '1']);
      CreatedDoc.IEN := StrToIntDef(Piece(BrokerResults[0], U, 1), 0);
      CreatedDoc.ErrorText := Piece(BrokerResults[0], U, 2);
    finally
      BrokerResults.Free;
    end;
  finally
    RPCParam.Free;
  end;
  if ( NoteRec.Lines <> nil ) and ( CreatedDoc.IEN <> 0 ) then begin
    SetText(ErrMsg, NoteRec.Lines, CreatedDoc.IEN, 1);
    if ErrMsg <> '' then begin
      CreatedDoc.IEN := 0;
      CreatedDoc.ErrorText := ErrMsg;
    end;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex original --> procedure PutComponent(var CreatedDoc: TCreatedDoc; const NoteRec: TNoteRec; AddendumTo: Int64);
//kt //codex original --> begin
//kt //codex original -->   PutChildDoc('TMG CPRS CREATE COMPONENT REC', CreatedDoc, NoteRec, AddendumTo, false);
//kt //codex original --> end;

//kt //codex original --> procedure PutChildDoc(RPCName: string; var CreatedDoc: TCreatedDoc; const NoteRec: TNoteRec; AddendumTo: Int64; Suppress : boolean);
//kt //codex original --> //kt added, patterned after (split out from) PutAddendum
//kt //codex original --> { Create a new component for note identified in AddendumTo, returns IEN of new document }

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure PutEditedNote(var UpdatedDoc: TCreatedDoc; const NoteRec: TNoteRec; NoteIEN: Int64);
//kt //codex original --> { update the fields and content of the note identified in NoteIEN, returns 1 if successful
//kt //codex original -->   load broker directly since there isn't a good way to set up mutilple subscript arrays }
//kt //codex original --> (*var
//kt //codex original -->   i: Integer;*)
//kt //codex original --> var
//kt //codex original -->   ErrMsg: string;
//kt //codex original --> begin
//kt //codex original -->   // First, file field data
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'TIU UPDATE RECORD';
//kt //codex original -->     Param[0].PType := literal;
//kt //codex original -->     Param[0].Value := IntToStr(NoteIEN);
//kt //codex original -->     Param[1].PType := list;
//kt //codex original -->     with Param[1] do
//kt //codex original -->     begin
//kt //codex original -->       if NoteRec.Addend = 0 then
//kt //codex original -->         begin
//kt //codex original -->           Mult['.01']  := IntToStr(NoteRec.Title);
//kt //codex original -->           //Mult['.11']  := BOOLCHAR[NoteRec.NeedCPT];  //  **** removed in v19.1  {RV} ****
//kt //codex original -->         end;
//kt //codex original -->       Mult['1202'] := IntToStr(NoteRec.Author);
//kt //codex original -->       if NoteRec.Cosigner > 0 then Mult['1208'] := IntToStr(NoteRec.Cosigner);
//kt //codex original -->       if NoteRec.PkgRef <> '' then Mult['1405'] := NoteRec.PkgRef;
//kt //codex original -->       Mult['1301'] := FloatToStr(NoteRec.DateTime);
//kt //codex original -->       Mult['1701'] := FilteredString(Copy(NoteRec.Subject, 1, 80));
//kt //codex original -->       if NoteRec.ClinProcSummCode > 0 then Mult['70201'] := IntToStr(NoteRec.ClinProcSummCode);
//kt //codex original -->       if NoteRec.ClinProcDateTime > 0 then Mult['70202'] := FloatToStr(NoteRec.ClinProcDateTime);
//kt //codex original --> (*      for i := 0 to NoteRec.Lines.Count - 1 do
//kt //codex original -->         Mult['"TEXT",' + IntToStr(i+1) + ',0'] := FilteredString(NoteRec.Lines[i]);*)
//kt //codex original -->     end;
//kt //codex original -->     CallBroker;
//kt //codex original -->     UpdatedDoc.IEN := StrToIntDef(Piece(Results[0], U, 1), 0);
//kt //codex original -->     UpdatedDoc.ErrorText := Piece(Results[0], U, 2);
//kt //codex original -->   end;
//kt //codex original -->
//kt //codex original -->   if UpdatedDoc.IEN <= 0 then              //v22.12 - RV
//kt //codex original -->   //if UpdatedDoc.ErrorText <> '' then    //v22.5 - RV
//kt //codex original -->     begin
//kt //codex original -->       UpdatedDoc.ErrorText := UpdatedDoc.ErrorText + #13#10 + #13#10 + 'Document #:  ' + IntToStr(NoteIEN);
//kt //codex original -->       exit;
//kt //codex original -->     end;
//kt //codex original -->
//kt //codex original -->   // next, if no error, file document body
//kt //codex original -->   SetText(ErrMsg, NoteRec.Lines, NoteIEN, 0);
//kt //codex original -->   if ErrMsg <> '' then
//kt //codex original -->   begin
//kt //codex original -->     UpdatedDoc.IEN := 0;
//kt //codex original -->     UpdatedDoc.ErrorText := ErrMsg;
//kt //codex original -->   end;
//kt //codex original --> end;
procedure PutEditedNote(var UpdatedDoc: TCreatedDoc; const NoteRec: TNoteRec; NoteIEN: Int64); //kt //codex 11/27/26 -- begin mod --
{ update the fields and content of the note identified in NoteIEN, returns 1 if successful }
var
  ErrMsg: string;
  RPCParam: TParamRecord;
  BrokerResults: TStringList;
begin
  // File the document fields before filing its text.
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    if NoteRec.Addend = 0 then begin
      RPCParam.Mult['.01']  := IntToStr(NoteRec.Title);
      //Mult['.11']  := BOOLCHAR[NoteRec.NeedCPT];  //  **** removed in v19.1  {RV} ****
    end;
    RPCParam.Mult['1202'] := IntToStr(NoteRec.Author);
    if NoteRec.Cosigner > 0 then begin
      RPCParam.Mult['1208'] := IntToStr(NoteRec.Cosigner);
    end;
    if NoteRec.PkgRef <> '' then begin
      RPCParam.Mult['1405'] := NoteRec.PkgRef;
    end;
    RPCParam.Mult['1301'] := FloatToStr(NoteRec.DateTime);
    RPCParam.Mult['1701'] := FilteredString(Copy(NoteRec.Subject, 1, 80));
    if NoteRec.ClinProcSummCode > 0 then begin
      RPCParam.Mult['70201'] := IntToStr(NoteRec.ClinProcSummCode);
    end;
    if NoteRec.ClinProcDateTime > 0 then begin
      RPCParam.Mult['70202'] := FloatToStr(NoteRec.ClinProcDateTime);
    end;
    BrokerResults := TStringList.Create;
    try
      tCallV(BrokerResults, 'TIU UPDATE RECORD', [IntToStr(NoteIEN), RPCParam]);
      UpdatedDoc.IEN := StrToIntDef(Piece(BrokerResults[0], U, 1), 0);
      UpdatedDoc.ErrorText := Piece(BrokerResults[0], U, 2);
    finally
      BrokerResults.Free;
    end;
  finally
    RPCParam.Free;
  end;

  if UpdatedDoc.IEN <= 0 then begin  //v22.12 - RV
    UpdatedDoc.ErrorText := UpdatedDoc.ErrorText + #13#10 + #13#10 + 'Document #:  ' + IntToStr(NoteIEN);
    Exit;
  end;

  // next, if no error, file document body
  SetText(ErrMsg, NoteRec.Lines, NoteIEN, 0);
  if ErrMsg <> '' then begin
    UpdatedDoc.IEN := 0;
    UpdatedDoc.ErrorText := ErrMsg;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure PutTextOnly(var ErrMsg: string; NoteText: TStrings; NoteIEN: Int64);
//kt //codex original --> var
//kt //codex original -->   i: Integer;
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'TIU UPDATE RECORD';
//kt //codex original -->     Param[0].PType := literal;
//kt //codex original -->     Param[0].Value := IntToStr(NoteIEN);
//kt //codex original -->     Param[1].PType := list;
//kt //codex original -->     for i := 0 to Pred(NoteText.Count) do
//kt //codex original -->       Param[1].Mult['"TEXT",' + IntToStr(Succ(i)) + ',0'] := FilteredString(NoteText[i]);
//kt //codex original -->     Param[2].PType := literal;
//kt //codex original -->     Param[2].Value :='1';  // suppress commit code
//kt //codex original -->     CallBroker;
//kt //codex original -->     if Piece(Results[0], U, 1) = '0' then ErrMsg := Piece(Results[0], U, 2) else ErrMsg := '';
//kt //codex original -->   end;
//kt //codex original --> end;
procedure PutTextOnly(var ErrMsg: string; NoteText: TStrings; NoteIEN: Int64); //kt //codex 11/27/26 -- begin mod --
var
  i: Integer;
  RPCParam: TParamRecord;
  BrokerResults: TStringList;
begin
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    for i := 0 to NoteText.Count - 1 do begin
      RPCParam.Mult['"TEXT",' + IntToStr(i + 1) + ',0'] := FilteredString(NoteText[i]);
    end;
    BrokerResults := TStringList.Create;
    try
      tCallV(BrokerResults, 'TIU UPDATE RECORD', [NoteIEN, RPCParam, '1']); // suppress commit code
      if Piece(BrokerResults[0], U, 1) = '0' then begin
        ErrMsg := Piece(BrokerResults[0], U, 2);
      end else begin
        ErrMsg := '';
      end;
    finally
      BrokerResults.Free;
    end;
  finally
    RPCParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex original --> procedure TMGLocalBackup(Text : TStrings; NoteIEN : int64);
procedure SaveLocalNoteBackup(Text: TStrings; NoteIEN: Int64; const PatientName, PatientDFN: string); //kt //codex 11/27/26
//kt added entire function 10/12/16
//Note: TfrmImages.EmptyCache() will delete all these files when CPRS exits normally.
var SL : TStringList;
    BackupDir, Filename, NowStr : string;
    i : integer;
begin
  NowStr := DateTimeToStr(Now);
  NowStr := StringReplace(NowStr,'/','-', [rfReplaceAll]);
  NowStr := StringReplace(NowStr,':','-', [rfReplaceAll]);
  NowStr := StringReplace(NowStr,' ','_', [rfReplaceAll]);
  SL := TStringList.Create;
  SL.Add('Backup: ' + NowStr);
  //kt //codex original --> SL.Add('Patient Name: ' + Patient.Name);
  SL.Add('Patient Name: ' + PatientName); //kt //codex 11/27/26
  //kt //codex original --> SL.Add('Patient DFN: ' + Patient.DFN);
  SL.Add('Patient DFN: ' + PatientDFN); //kt //codex 11/27/26
  SL.Add('NOTE IEN: ' + IntTostr(NoteIEN));
  SL.Add('== TEXT ===');
  for i := 0 to Text.Count-1 do begin
    SL.Add(Text.Strings[i]);
  end;
  SL.Add('== END TEXT ===');
  BackupDir := GetEnvironmentVariable('USERPROFILE')+'\.CPRS\Cache';
  if not DirectoryExists(BackupDir) then CreateDir(BackupDir);
  Filename := BackupDir + '\' + 'BACKUP-' + NowStr+'.txt';
  SL.SaveToFile(Filename);
  SL.Free;
end;

procedure TMGLocalBackup(Text : TStrings; NoteIEN : int64); //kt //codex 11/27/26
begin //kt //codex 11/27/26 -- begin mod --
  SaveLocalNoteBackup(Text, NoteIEN, Patient.Name, Patient.DFN);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex original --> procedure SetText(var ErrMsg: string; NoteText: TStrings; NoteIEN: Int64; Suppress: Integer);
procedure SetText(var ErrMsg: string; NoteText: TStrings; NoteIEN: Int64; Suppress: Integer); overload; //kt //codex 11/27/26
begin //kt //codex 11/27/26 -- begin mod --
  SetText(ErrMsg, NoteText, NoteIEN, Suppress, Patient.Name, Patient.DFN);
end; //kt //codex 11/27/26 -- end mod --

procedure SetText(var ErrMsg: string; NoteText: TStrings; NoteIEN: Int64; Suppress: Integer;
  const PatientName, PatientDFN: string); overload; //kt //codex 11/27/26
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //kt documentation.  If Suppress=1, then save is put into TEMP node on server, instead of TEXT node.
//kt //codex original --> const
//kt //codex original -->   DOCUMENT_PAGE_SIZE = 300;
//kt //codex original -->   TX_SERVER_ERROR = 'An error occurred on the server.' ;
//kt //codex original --> var
//kt //codex original -->   i, j, page, pages: Integer;
//kt //codex original --> begin
//kt //codex original -->   TMGLocalBackup(NoteText, NoteIEN); //kt added 10/12/16
//kt //codex original -->   // Compute pages, initialize Params
//kt //codex original -->   pages := ( NoteText.Count div DOCUMENT_PAGE_SIZE );
//kt //codex original -->   if (NoteText.Count mod DOCUMENT_PAGE_SIZE) > 0 then pages := pages + 1;
//kt //codex original -->   page := 1;
//kt //codex original -->   InitParams( NoteIEN, Suppress );
//kt //codex original -->   // Loop through NoteRec.Lines
//kt //codex original -->   for i := 0 to NoteText.Count - 1 do
//kt //codex original -->   begin
//kt //codex original -->     j := i + 1;
//kt //codex original -->     //Add each successive line to Param[1].Mult...
//kt //codex original -->     RPCBrokerV.Param[1].Mult['"TEXT",' + IntToStr(j) + ',0'] := FilteredString(NoteText[i]);
//kt //codex original -->     // When current page is filled, call broker, increment page, itialize params,
//kt //codex original -->     // and continue...
//kt //codex original -->     if ( j mod DOCUMENT_PAGE_SIZE ) = 0 then
//kt //codex original -->     begin
//kt //codex original -->       RPCBrokerV.Param[1].Mult['"HDR"'] := IntToStr(page) + U + IntToStr(pages);
//kt //codex original -->       CallBroker;
//kt //codex original -->       if RPCBrokerV.Results.Count > 0 then
//kt //codex original -->         ErrMsg := Piece(RPCBrokerV.Results[0], U, 4)
//kt //codex original -->       else
//kt //codex original -->         ErrMsg := TX_SERVER_ERROR;
//kt //codex original -->       if ErrMsg <> '' then Exit;
//kt //codex original -->       page := page + 1;
//kt //codex original -->       InitParams( NoteIEN, Suppress );
//kt //codex original -->     end; // if
//kt //codex original -->   end;   // for
//kt //codex original -->   // finally, file any remaining partial page
//kt //codex original -->   if ( NoteText.Count mod DOCUMENT_PAGE_SIZE ) <> 0 then
//kt //codex original -->   begin
//kt //codex original -->     RPCBrokerV.Param[1].Mult['"HDR"'] := IntToStr(page) + U + IntToStr(pages);
//kt //codex original -->     CallBroker;
//kt //codex original -->     if RPCBrokerV.Results.Count > 0 then
//kt //codex original -->       ErrMsg := Piece(RPCBrokerV.Results[0], U, 4)
//kt //codex original -->     else
//kt //codex original -->       ErrMsg := TX_SERVER_ERROR;
//kt //codex original -->   end;
//kt //codex original --> end;
const //kt //codex 11/27/26 -- begin mod --
  DOCUMENT_PAGE_SIZE = 300;
  TX_SERVER_ERROR = 'An error occurred on the server.';
var
  LineIndex, LastLine, Page, Pages: Integer;
  PageParam: TParamRecord;
  BrokerResults: TStringList;
begin
  //kt //codex original --> TMGLocalBackup(NoteText, NoteIEN); //kt added 10/12/16
  SaveLocalNoteBackup(NoteText, NoteIEN, PatientName, PatientDFN); //kt //codex 11/27/26
  ErrMsg := '';
  if NoteText.Count = 0 then begin
    Exit;
  end;
  Pages := (NoteText.Count - 1) div DOCUMENT_PAGE_SIZE + 1;
  BrokerResults := TStringList.Create;
  try
    for Page := 1 to Pages do begin
      PageParam := TParamRecord.Create(nil);
      try
        PageParam.PType := list;
        PageParam.Mult['"HDR"'] := IntToStr(Page) + U + IntToStr(Pages);
        LastLine := Min(Page * DOCUMENT_PAGE_SIZE, NoteText.Count) - 1;
        for LineIndex := (Page - 1) * DOCUMENT_PAGE_SIZE to LastLine do begin
          PageParam.Mult['"TEXT",' + IntToStr(LineIndex + 1) + ',0'] := FilteredString(NoteText[LineIndex]);
        end;
        tCallV(BrokerResults, 'TIU SET DOCUMENT TEXT', [NoteIEN, PageParam, Suppress]);
      finally
        PageParam.Free;
      end;
      if BrokerResults.Count = 0 then begin
        ErrMsg := TX_SERVER_ERROR;
      end else begin
        ErrMsg := Piece(BrokerResults[0], U, 4);
      end;
      if ErrMsg <> '' then begin
        Exit;
      end;
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex original --> function TMGProcessNote(Lines : TStrings; NoteIEN : string; var ErrStr : string): TStrings;
procedure TMGProcessNote(Lines: TStrings; NoteIEN: string; var ErrStr: string); //kt //codex 11/27/26
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //kt added entire function 3/16
//kt //codex original --> var
//kt //codex original -->   line, s, RPCResult : string;
//kt //codex original -->   i, TxtIdx : integer;
//kt //codex original -->   p1, p2 : integer;
//kt //codex original -->   //Response: integer;
//kt //codex original --> begin
//kt //codex original -->   ErrStr := '';
//kt //codex original -->   Result := Lines;  //Default is to return pointer to original Lines
//kt //codex original -->   RPCBrokerV.remoteprocedure := 'TMG CPRS PROCESS NOTE';
//kt //codex original -->   RPCBrokerV.Param[0].Value := '.X';  // not used
//kt //codex original -->   RPCBrokerV.param[0].ptype := list;
//kt //codex original -->   RPCBrokerV.Param[0].Mult['"DFN"'] := Patient.DFN;
//kt //codex original -->   RPCBrokerV.Param[0].Mult['"NoteIEN"'] := NoteIEN;  //added 1/15/18
//kt //codex original -->   TxtIdx := 0;
//kt //codex original -->   i := 0;
//kt //codex original -->   while i < Lines.Count do begin
//kt //codex original -->     line := Lines.Strings[i];
//kt //codex original -->     p1 := Pos(CRLF, line);
//kt //codex original -->     p2 := Pos(LFCR, line);
//kt //codex original -->     if (p1 > 0) or (p2 > 0) then begin
//kt //codex original -->       while (p1 > 0) or (p2 > 0) do begin
//kt //codex original -->         s := '';
//kt //codex original -->         if (p1 > 0) and ((p1 < p2) or (p2 = 0)) then begin
//kt //codex original -->           s := Piece2(line, CRLF, 1);
//kt //codex original -->           //kt //codex original --> line := MidStr(line, length(s)+ length(CRLF) + 1, MaxInt);
//kt //codex original -->           line := Copy(line, length(s)+ length(CRLF) + 1, MaxInt); //kt //codex 8/3/26
//kt //codex original -->         end else if (p2 > 0) and ((p2 < p1) or (p1 = 0)) then begin
//kt //codex original -->           s := Piece2(line, LFCR, 1);
//kt //codex original -->           //kt //codex original --> line := MidStr(line, length(s)+ length(LFCR)+1, MaxInt);
//kt //codex original -->           line := Copy(line, length(s)+ length(LFCR)+1, MaxInt); //kt //codex 8/3/26
//kt //codex original -->         end;
//kt //codex original -->         RPCBrokerV.Param[0].Mult['"TEXT",' + IntToStr(TxtIdx+1)] := s; inc(TxtIdx);
//kt //codex original -->         p1 := Pos(CRLF, line);
//kt //codex original -->         p2 := Pos(LFCR, line);
//kt //codex original -->       end;
//kt //codex original -->       if line <> '' then begin
//kt //codex original -->         RPCBrokerV.Param[0].Mult['"TEXT",' + IntToStr(TxtIdx+1)] := line; inc(TxtIdx);
//kt //codex original -->       end;
//kt //codex original -->     end else begin
//kt //codex original -->       RPCBrokerV.Param[0].Mult['"TEXT",' + IntToStr(TxtIdx+1)] := line; inc(TxtIdx);
//kt //codex original -->     end;
//kt //codex original -->     inc (i);
//kt //codex original -->   end;
//kt //codex original -->   //for i := 0 to Lines.Count-1 do begin
//kt //codex original -->   //  RPCBrokerV.Param[0].Mult['"TEXT",' + IntToStr(i+1)] := Lines.Strings[i];
//kt //codex original -->   //end;
//kt //codex original -->   CallBroker;
//kt //codex original -->   RPCResult := RPCBrokerV.Results[0];    //returns:  error: -1;  success=1
//kt //codex original -->   if piece(RPCResult,'^',1)='-1' then begin
//kt //codex original -->     ErrStr := Piece(RPCResult,'^',2);
//kt //codex original -->     //error - return original note
//kt //codex original -->   end else begin
//kt //codex original -->     //success - return result
//kt //codex original -->     RPCBrokerV.Results.Delete(0);
//kt //codex original -->     Result := RPCBrokerV.Results;
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  Line, s, RPCResult: string;
  i, TxtIdx, p1, p2: Integer;
  TextParam: TParamRecord;
  Reply: TStringList;
begin
  ErrStr := '';
  Reply := TStringList.Create;
  TextParam := nil;
  try
    TextParam := TParamRecord.Create(nil);
    TextParam.PType := list;
    TextParam.Mult['"DFN"'] := Patient.DFN;
    TextParam.Mult['"NoteIEN"'] := NoteIEN;
    TxtIdx := 0;
    i := 0;
    while i < Lines.Count do begin
      line := Lines.Strings[i];
      p1 := Pos(CRLF, line);
      p2 := Pos(LFCR, line);
      if (p1 > 0) or (p2 > 0) then begin
        while (p1 > 0) or (p2 > 0) do begin
          s := '';
          if (p1 > 0) and ((p1 < p2) or (p2 = 0)) then begin
            s := Piece2(line, CRLF, 1);
            line := Copy(line, length(s)+ length(CRLF) + 1, MaxInt); //kt //codex 8/3/26
          end else if (p2 > 0) and ((p2 < p1) or (p1 = 0)) then begin
            s := Piece2(line, LFCR, 1);
            line := Copy(line, length(s)+ length(LFCR)+1, MaxInt); //kt //codex 8/3/26
          end;
          TextParam.Mult['"TEXT",' + IntToStr(TxtIdx+1)] := s;
          Inc(TxtIdx);
          p1 := Pos(CRLF, line);
          p2 := Pos(LFCR, line);
        end;
        if line <> '' then begin
          TextParam.Mult['"TEXT",' + IntToStr(TxtIdx+1)] := line;
          Inc(TxtIdx);
        end;
      end else begin
        TextParam.Mult['"TEXT",' + IntToStr(TxtIdx+1)] := line;
        Inc(TxtIdx);
      end;
      inc (i);
    end;
    tCallV(Reply, 'TMG CPRS PROCESS NOTE', [TextParam]);
    if Reply.Count = 0 then begin
      ErrStr := 'The server returned no reply.';
      Exit;
    end;
    RPCResult := Reply[0];
    if Piece(RPCResult, U, 1) = '-1' then begin
      ErrStr := Piece(RPCResult, U, 2);
    end else begin
      Reply.Delete(0);
      Lines.Assign(Reply);
    end;
  finally
    TextParam.Free;
    Reply.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex original --> function TMGTIUResolveMacro(MacroIEN,NoteIEN: string; Lines : TStrings; SelectionText : string; var Selection,ErrStr : string): TStrings;
procedure TMGTIUResolveMacro(MacroIEN, NoteIEN: string; Lines: TStrings; SelectionText: string; var Selection, ErrStr: string); //kt //codex 11/27/26
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //kt added entire function 3/20
//kt //codex original --> var
//kt //codex original -->   line, s, RPCResult : string;
//kt //codex original -->   i, TxtIdx : integer;
//kt //codex original -->   p1, p2 : integer;
//kt //codex original -->   //Response: integer;
//kt //codex original --> begin
//kt //codex original -->   ErrStr := '';
//kt //codex original -->   Result := Lines;  //Default is to return pointer to original Lines
//kt //codex original -->   RPCBrokerV.remoteprocedure := 'TMG CPRS MACRO RESOLVE';
//kt //codex original -->   RPCBrokerV.Param[0].Value := '.X';  // not used
//kt //codex original -->   RPCBrokerV.param[0].ptype := list;
//kt //codex original -->   RPCBrokerV.Param[0].Mult['"DFN"'] := Patient.DFN;
//kt //codex original -->   RPCBrokerV.Param[0].Mult['"MACRO"'] := MacroIEN;
//kt //codex original -->   RPCBrokerV.Param[0].Mult['"SELECTION"'] := Selection;
//kt //codex original -->   RPCBrokerV.Param[0].Mult['"SELTEXT"'] := SelectionText;
//kt //codex original -->   RPCBrokerV.Param[0].Mult['"NoteIEN"'] := NoteIEN;  //added 1/15/18
//kt //codex original -->   TxtIdx := 0;
//kt //codex original -->   i := 0;
//kt //codex original -->   while i < Lines.Count do begin
//kt //codex original -->     line := Lines.Strings[i];
//kt //codex original -->     p1 := Pos(CRLF, line);
//kt //codex original -->     p2 := Pos(LFCR, line);
//kt //codex original -->     if (p1 > 0) or (p2 > 0) then begin
//kt //codex original -->       while (p1 > 0) or (p2 > 0) do begin
//kt //codex original -->         s := '';
//kt //codex original -->         if (p1 > 0) and ((p1 < p2) or (p2 = 0)) then begin
//kt //codex original -->           s := Piece2(line, CRLF, 1);
//kt //codex original -->           //kt //codex original --> line := MidStr(line, length(s)+ length(CRLF) + 1, MaxInt);
//kt //codex original -->           line := Copy(line, length(s)+ length(CRLF) + 1, MaxInt); //kt //codex 8/3/26
//kt //codex original -->         end else if (p2 > 0) and ((p2 < p1) or (p1 = 0)) then begin
//kt //codex original -->           s := Piece2(line, LFCR, 1);
//kt //codex original -->           //kt //codex original --> line := MidStr(line, length(s)+ length(LFCR)+1, MaxInt);
//kt //codex original -->           line := Copy(line, length(s)+ length(LFCR)+1, MaxInt); //kt //codex 8/3/26
//kt //codex original -->         end;
//kt //codex original -->         RPCBrokerV.Param[0].Mult['"TEXT",' + IntToStr(TxtIdx+1)] := s; inc(TxtIdx);
//kt //codex original -->         p1 := Pos(CRLF, line);
//kt //codex original -->         p2 := Pos(LFCR, line);
//kt //codex original -->       end;
//kt //codex original -->       if line <> '' then begin
//kt //codex original -->         RPCBrokerV.Param[0].Mult['"TEXT",' + IntToStr(TxtIdx+1)] := line; inc(TxtIdx);
//kt //codex original -->       end;
//kt //codex original -->     end else begin
//kt //codex original -->       RPCBrokerV.Param[0].Mult['"TEXT",' + IntToStr(TxtIdx+1)] := line; inc(TxtIdx);
//kt //codex original -->     end;
//kt //codex original -->     inc (i);
//kt //codex original -->   end;
//kt //codex original -->   //for i := 0 to Lines.Count-1 do begin
//kt //codex original -->   //  RPCBrokerV.Param[0].Mult['"TEXT",' + IntToStr(i+1)] := Lines.Strings[i];
//kt //codex original -->   //end;
//kt //codex original -->   CallBroker;
//kt //codex original -->   RPCResult := RPCBrokerV.Results[0];    //returns:  error: -1;  success=1
//kt //codex original -->   if piece(RPCResult,'^',1)='-1' then begin
//kt //codex original -->     ErrStr := Piece(RPCResult,'^',2);
//kt //codex original -->     //error - return original note
//kt //codex original -->   end else begin
//kt //codex original -->     //success - return result
//kt //codex original -->     Selection := piece(RPCResult,'^',3);
//kt //codex original -->     RPCBrokerV.Results.Delete(0);
//kt //codex original -->     Result := RPCBrokerV.Results;
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  Line, s, RPCResult: string;
  i, TxtIdx, p1, p2: Integer;
  TextParam: TParamRecord;
  Reply: TStringList;
begin
  ErrStr := '';
  Reply := TStringList.Create;
  TextParam := nil;
  try
    TextParam := TParamRecord.Create(nil);
    TextParam.PType := list;
    TextParam.Mult['"DFN"'] := Patient.DFN;
    TextParam.Mult['"MACRO"'] := MacroIEN;
    TextParam.Mult['"SELECTION"'] := Selection;
    TextParam.Mult['"SELTEXT"'] := SelectionText;
    TextParam.Mult['"NoteIEN"'] := NoteIEN;
    TxtIdx := 0;
    i := 0;
    while i < Lines.Count do begin
      line := Lines.Strings[i];
      p1 := Pos(CRLF, line);
      p2 := Pos(LFCR, line);
      if (p1 > 0) or (p2 > 0) then begin
        while (p1 > 0) or (p2 > 0) do begin
          s := '';
          if (p1 > 0) and ((p1 < p2) or (p2 = 0)) then begin
            s := Piece2(line, CRLF, 1);
            line := Copy(line, length(s)+ length(CRLF) + 1, MaxInt); //kt //codex 8/3/26
          end else if (p2 > 0) and ((p2 < p1) or (p1 = 0)) then begin
            s := Piece2(line, LFCR, 1);
            line := Copy(line, length(s)+ length(LFCR)+1, MaxInt); //kt //codex 8/3/26
          end;
          TextParam.Mult['"TEXT",' + IntToStr(TxtIdx+1)] := s;
          Inc(TxtIdx);
          p1 := Pos(CRLF, line);
          p2 := Pos(LFCR, line);
        end;
        if line <> '' then begin
          TextParam.Mult['"TEXT",' + IntToStr(TxtIdx+1)] := line;
          Inc(TxtIdx);
        end;
      end else begin
        TextParam.Mult['"TEXT",' + IntToStr(TxtIdx+1)] := line;
        Inc(TxtIdx);
      end;
      inc (i);
    end;
    tCallV(Reply, 'TMG CPRS MACRO RESOLVE', [TextParam]);
    if Reply.Count = 0 then begin
      ErrStr := 'The server returned no reply.';
      Exit;
    end;
    RPCResult := Reply[0];
    if Piece(RPCResult, U, 1) = '-1' then begin
      ErrStr := Piece(RPCResult, U, 2);
    end else begin
      Selection := Piece(RPCResult, U, 3);
      Reply.Delete(0);
      Lines.Assign(Reply);
    end;
  finally
    TextParam.Free;
    Reply.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function TMGResolveMacro(MacroName: string; Lines : TStrings; var ErrStr : string): string;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //kt added entire function    10/16/14
//kt //codex original --> //This will upload current note being edited, and expect back a snippet that comprises macro result
//kt //codex original --> var
//kt //codex original -->   RPCResult : string;
//kt //codex original -->   i : integer;
//kt //codex original --> begin
//kt //codex original -->   ErrStr := '';
//kt //codex original -->   RPCBrokerV.remoteprocedure := 'TMG CPRS MACRO RESOLVE';
//kt //codex original -->   RPCBrokerV.Param[0].Value := '.X';  // not used
//kt //codex original -->   RPCBrokerV.param[0].ptype := list;
//kt //codex original -->   RPCBrokerV.Param[0].Mult['"NAME"'] := MacroName;
//kt //codex original -->   RPCBrokerV.Param[0].Mult['"DFN"'] := Patient.DFN;
//kt //codex original -->   for i := 0 to Lines.Count-1 do begin
//kt //codex original -->     RPCBrokerV.Param[0].Mult['"TEXT",' + IntToStr(i+1)] := Lines.Strings[i];
//kt //codex original -->   end;
//kt //codex original -->   CallBroker;
//kt //codex original -->   RPCResult := RPCBrokerV.Results[0];    //returns:  error: -1;  success=1
//kt //codex original -->   if piece(RPCResult,'^',1)='-1' then begin
//kt //codex original -->     ErrStr := Piece(RPCResult,'^',2);
//kt //codex original -->     Result := '[Error with macro: '+MacroName+']';
//kt //codex original -->   end else begin  //success - return result
//kt //codex original -->     RPCBrokerV.Results.Delete(0);
//kt //codex original -->     Result := RPCBrokerV.Results.Text;
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  RPCResult: string;
  i: Integer;
  TextParam: TParamRecord;
  Reply: TStringList;
begin
  ErrStr := '';
  Reply := TStringList.Create;
  TextParam := nil;
  try
    TextParam := TParamRecord.Create(nil);
    TextParam.PType := list;
    TextParam.Mult['"NAME"'] := MacroName;
    TextParam.Mult['"DFN"'] := Patient.DFN;
    for i := 0 to Lines.Count - 1 do begin
      TextParam.Mult['"TEXT",' + IntToStr(i + 1)] := Lines[i];
    end;
    tCallV(Reply, 'TMG CPRS MACRO RESOLVE', [TextParam]);
    Result := '[Error with macro: ' + MacroName + ']';
    if Reply.Count = 0 then begin
      ErrStr := 'The server returned no reply.';
      Exit;
    end;
    RPCResult := Reply[0];
    if Piece(RPCResult, U, 1) = '-1' then begin
      ErrStr := Piece(RPCResult, U, 2);
    end else begin
      Reply.Delete(0);
      Result := Reply.Text;
    end;
  finally
    TextParam.Free;
    Reply.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --


//kt //codex original --> procedure InitParams( NoteIEN: Int64; Suppress: Integer );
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

procedure ViewTOC(Lines: TStrings; out ErrStr: string);
//kt //codex added entire procedure 11/27/26
var
  i: Integer;
  RPCStatus: string;
  NoteParam: TParamRecord;
  Reply: TStringList;
begin
  ErrStr := '';
  Reply := TStringList.Create;
  NoteParam := nil;
  try
    NoteParam := TParamRecord.Create(nil);
    NoteParam.PType := list;
    NoteParam.Mult['"DFN"'] := Patient.DFN;
    for i := 0 to Lines.Count - 1 do begin
      NoteParam.Mult['"TEXT",' + IntToStr(i + 1)] := Lines[i];
    end;
    tCallV(Reply, 'TMG CPRS GET NOTE TOC', [NoteParam]);
    if Reply.Count = 0 then begin
      ErrStr := 'The server returned no reply.';
      Exit;
    end;
    RPCStatus := Reply[0];
    if Piece(RPCStatus, U, 1) = '-1' then begin
      ErrStr := Piece(RPCStatus, U, 2);
      if ErrStr = '' then begin
        ErrStr := 'The server could not generate a table of contents.';
      end;
    end else begin
      Reply.Delete(0);
      Lines.Assign(Reply);
    end;
  finally
    NoteParam.Free;
    Reply.Free;
  end;
end;

{ Printing --------------------------------------------------------------------------------- }

function AllowChartPrintForNote(ANote: Integer): Boolean;
{ returns true if a progress note may be printed outside of MAS }
begin
  Result := (Piece(sCallV('TIU GET DOCUMENT PARAMETERS', [ANote]), U, 9) = '1');
  //        or (sCallV('TIU USER IS MEMBER OF CLASS', [User.DUZ, 'MEDICAL INFORMATION SECTION']) = '1');
  //         (V16? - RV)  New TIU RPC required, per discussion on NOIS MAR-0900-21265
end;

procedure PrintNoteToDevice(ANote: Integer; const ADevice: string; ChartCopy: Boolean;
  var ErrMsg: string);
{ prints a progress note on the selected device }
begin
  ErrMsg := sCallV('TIU PRINT RECORD', [ANote, ADevice, ChartCopy]);
  if Piece(ErrMsg, U, 1) = '0' then ErrMsg := '' else ErrMsg := Piece(ErrMsg, U, 2);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function GetFormattedNote(ANote: Integer; ChartCopy: Boolean): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWTIU WINPRINT NOTE',[ANote, ChartCopy]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure GetFormattedNote(ANote: Integer; ChartCopy: Boolean; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWTIU WINPRINT NOTE',[ANote, ChartCopy]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure GetFormattedMultiNotes(NotesList: TStringList; ChartCopy: Boolean; Result : TStrings);
//kt //codex original --> //kt 7/23/18 --- FINISH!!
//kt //codex original --> //The server should concatinate all the files into one long single document.
//kt //codex original --> //<p style="page-break-before: always"> can suggest to browser to split into separate pages during printing.
//kt //codex original -->
//kt //codex original --> //NOTE: Expected input: NotesList[i] = 'NoteIEN^Display Text'
//kt //codex original --> var
//kt //codex original -->   RPCResult : string;
//kt //codex original -->   i : integer;
//kt //codex original --> begin
//kt //codex original -->   if not Assigned(Result) then exit;
//kt //codex original -->   RPCBrokerV.remoteprocedure := 'TMG CPRS GET NOTES TO PRINT';
//kt //codex original -->   RPCBrokerV.Param[0].Value := '.X';  // not used
//kt //codex original -->   RPCBrokerV.param[0].ptype := list;
//kt //codex original -->   for i := 0 to NotesList.Count-1 do begin
//kt //codex original -->     RPCBrokerV.Param[0].Mult[piece(NotesList.Strings[i],'^',1)] := NotesList.Strings[i];
//kt //codex original -->   end;
//kt //codex original -->   CallBroker;
//kt //codex original -->   Result.Assign(RPCBrokerV.Results);
//kt //codex original -->   RPCResult := Result[0];    //returns:  error: -1;  success=1
//kt //codex original -->   if piece(RPCResult,'^',1)='-1' then exit;
//kt //codex original -->   Result.Delete(0);
//kt //codex original --> end;
procedure GetFormattedMultiNotes(NotesList: TStringList; ChartCopy: Boolean; Result: TStrings); //kt //codex 11/27/26 -- begin mod --
// NotesList[i] = 'NoteIEN^Display Text'. The server concatenates the selected notes.
var
  RPCResult: string;
  i: Integer;
  NoteParam: TParamRecord;
  BrokerResults: TStringList;
begin
  if not Assigned(Result) then begin
    Exit;
  end;
  NoteParam := TParamRecord.Create(nil);
  try
    NoteParam.Value := '.X';
    NoteParam.PType := list;
    for i := 0 to NotesList.Count - 1 do begin
      NoteParam.Mult[Piece(NotesList[i], '^', 1)] := NotesList[i];
    end;
    BrokerResults := TStringList.Create;
    try
      tCallV(BrokerResults, 'TMG CPRS GET NOTES TO PRINT', [NoteParam]);
      Result.Assign(BrokerResults);
    finally
      BrokerResults.Free;
    end;
  finally
    NoteParam.Free;
  end;
  RPCResult := Result[0]; // -1 for error, 1 for success
  if Piece(RPCResult, '^', 1) = '-1' then begin
    Exit;
  end;
  Result.Delete(0);
end; //kt //codex 11/27/26 -- end mod --


function ExportUniqueFName : String;
//NOTE: Could also consider using uHTMLTool.UniqueCacheFName(FName : string) : AnsiString;
var  FName,tempFName : String;
     count : integer;
begin
  FName := 'ChartExport';
  count := 0;
  repeat
    tempFName := GetEnvironmentVariable('USERPROFILE')+'\.CPRS\Cache\' + FName + inttostr(count) + '.pdf';
    //FName := FName + '1';
    count := count+1;
  until (fileExists(tempFName)=false);
  result := tempFName;
end;


function SaveChartExportReply(Reply: TStrings): string;
//kt //codex added entire function 11/27/26
const
  MaxBlockSize = 1024;
var
  i: Integer;
  BrokerResult, FileName, ErrorMessage: string;
  Block: AnsiString;
  OutFile: TFileStream;
  Complete: Boolean;
begin
  if Reply.Count = 0 then begin
    Exit('0^ERROR: Unknown download error.');
  end;
  BrokerResult := Reply[0];
  if Piece(BrokerResult, U, 1) <> '1' then begin
    ErrorMessage := Piece(BrokerResult, U, 2);
    if ErrorMessage = '' then begin
      ErrorMessage := 'Unknown download error.';
    end;
    Exit('0^ERROR: ' + ErrorMessage);
  end;

  FileName := ExportUniqueFName();
  OutFile := TFileStream.Create(FileName, fmCreate);
  Complete := False;
  try
    for i := 1 to Reply.Count - 1 do begin
      Block := Decode64(AnsiString(Reply[i]));
      if Length(Block) > MaxBlockSize then begin
        Exit('0^ERROR: The server sent a chart export block that was too long.');
      end;
      if Length(Block) > 0 then begin
        OutFile.WriteBuffer(Block[1], Length(Block));
      end;
    end;
    Complete := True;
  finally
    OutFile.Free;
    if not Complete then begin
      SysUtils.DeleteFile(FileName);  //kt //codex 12/6/26
    end;
  end;
  Result := '1^' + FileName;
end;

function ExportChart(NotesList,LabList,RadList,OrdersList,ScansList,OtherDocList: TStringList; Recip,Fax,Re,Mode,Uploaded,Consultant,Template,Demographics:String; Comments:TStrings): String;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //Export selected chart items into one PDF files and download to client
//
//kt //codex original --> var
//kt //codex original -->   //RPCResult : string;
//kt //codex original -->   i : integer;
//kt //codex original -->   FileName                      : string;
//kt //codex original -->   count                         : integer;
//kt //codex original -->   j                             : word;
//kt //codex original -->   OutFile                       : TFileStream;
//kt //codex original -->   s                             : AnsiString;
//kt //codex original -->   Buffer                        : array[0..1024] of byte;
//kt //codex original -->   //RefreshCountdown              : integer;
//kt //codex original -->   bResult                       : boolean;
//kt //codex original -->   BrokerResult                  : string;
//kt //codex original -->   ErrMsg                        : string;
//
//kt //codex original --> begin
//kt //codex original -->   result := '1';
//kt //codex original -->   RPCBrokerV.remoteprocedure := 'TMG CPRS EXPORT CHART';
//kt //codex original -->   RPCBrokerV.Param[0].Value := Patient.DFN;
//kt //codex original -->   RPCBrokerV.Param[0].ptype := literal;
//kt //codex original -->   RPCBrokerV.Param[1].Value := '.X';  // not used
//kt //codex original -->   RPCBrokerV.param[1].ptype := list;
//kt //codex original -->   for i := 0 to NotesList.Count-1 do begin
//kt //codex original -->     RPCBrokerV.Param[1].Mult[piece(NotesList.Strings[i],'^',3)+','+piece(NotesList.Strings[i],'^',1)] := NotesList.Strings[i];
//kt //codex original -->   end;
//kt //codex original -->   RPCBrokerV.Param[2].Value := '.X';  // not used
//kt //codex original -->   RPCBrokerV.param[2].ptype := list;
//kt //codex original -->   for i := 0 to LabList.Count-1 do begin
//kt //codex original -->     RPCBrokerV.Param[2].Mult['"'+LabList.Strings[i]+'"'] := '';
//kt //codex original -->   end;
//kt //codex original -->   RPCBrokerV.Param[3].Value := '.X';  // not used
//kt //codex original -->   RPCBrokerV.param[3].ptype := list;
//kt //codex original -->   for i := 0 to RadList.Count-1 do begin
//kt //codex original -->     RPCBrokerV.Param[3].Mult['"'+piece(RadList.Strings[i],'^',1)+'"'] := RadList.Strings[i];
//kt //codex original -->   end;
//kt //codex original -->   RPCBrokerV.Param[4].Value := '.X';  // not used
//kt //codex original -->   RPCBrokerV.param[4].ptype := list;
//kt //codex original -->   RPCBrokerV.Param[4].Mult['"TO"'] := Recip;
//kt //codex original -->   RPCBrokerV.Param[4].Mult['"FAX"'] := FAX;
//kt //codex original -->   RPCBrokerV.Param[4].Mult['"RE"'] := RE;
//kt //codex original -->   RPCBrokerV.Param[4].Mult['"MODE"'] := Mode;
//kt //codex original -->   RPCBrokerV.Param[4].Mult['"UPLOADED"'] := Uploaded;
//kt //codex original -->   RPCBrokerV.Param[4].Mult['"CONSULTANT"'] := piece(Consultant,'^',1);
//kt //codex original -->   RPCBrokerV.Param[4].Mult['"DEMOGRAPHICS"'] := Demographics;
//kt //codex original -->   RPCBrokerV.Param[4].Mult['"TEMPLATE"'] := Template;
//kt //codex original -->   for i := 0 to Comments.Count-1 do begin
//kt //codex original -->     RPCBrokerV.Param[4].Mult['"COMMENTS",' + IntToStr(i+1)] := Comments[i];
//kt //codex original -->   end;
//
//kt //codex original -->   RPCBrokerV.Param[5].Value := '.X';  // not used
//kt //codex original -->   RPCBrokerV.param[5].ptype := list;
//kt //codex original -->   for i := 0 to ScansList.Count-1 do begin
//kt //codex original -->     RPCBrokerV.Param[5].Mult['"'+piece(ScansList.Strings[i],'^',18)+'"'] := ScansList.Strings[i];
//kt //codex original -->   end;
//
//kt //codex original -->   RPCBrokerV.Param[6].Value := '.X';  // not used
//kt //codex original -->   RPCBrokerV.param[6].ptype := list;
//kt //codex original -->   for i := 0 to OtherDocList.Count-1 do begin
//kt //codex original -->     RPCBrokerV.Param[6].Mult['"'+piece(OtherDocList.Strings[i],'^',1)+'"'] := '';  //RadList.Strings[i];
//kt //codex original -->   end;
//
//kt //codex original -->   RPCBrokerV.Param[7].Value := '.X';  // not used
//kt //codex original -->   RPCBrokerV.param[7].ptype := list;
//kt //codex original -->   for i := 0 to OrdersList.Count-1 do begin
//kt //codex original -->     RPCBrokerV.Param[7].Mult['"'+piece(OrdersList.Strings[i],'^',1)+'"'] := '';  //RadList.Strings[i];
//kt //codex original -->   end;
//
//kt //codex original -->   CallBroker;
//
//
//kt //codex original -->   if RPCBrokerV.Results.Count=0 then RPCBrokerV.Results.Add('-1^Unknown download error.');
//kt //codex original -->   BrokerResult := RPCBrokerV.Results[0];
//kt //codex original -->   if Piece(BrokerResult,'^',1)='1' then begin
//
//kt //codex original -->     FileName := ExportUniqueFName();
//kt //codex original -->     //OutFile := TFileStream.Create(GetEnvironmentVariable('USERPROFILE')+'\.CPRS\Cache\ChartExport.pdf',fmCreate);
//kt //codex original -->     OutFile := TFileStream.Create(FileName,fmCreate);
//kt //codex original -->     for i:=1 to (RPCBrokerV.Results.Count-1) do begin
//kt //codex original -->       s :=Decode64(AnsiString(RPCBrokerV.Results[i]));
//kt //codex original -->       count := Length(s);
//kt //codex original -->       if count>1024 then begin
//kt //codex original -->         bResult := false; //failure of load.
//kt //codex original -->         break;
//kt //codex original -->       end;
//kt //codex original -->       for j := 1 to count do Buffer[j-1] := ord(s[j]);
//kt //codex original -->       OutFile.Write(Buffer,count);
//kt //codex original -->     end;
//kt //codex original -->     OutFile.Free;
//kt //codex original -->     result := '1^'+FileName;
//kt //codex original -->   end else begin
//kt //codex original -->     ErrMsg := Piece(BrokerResult,'^',2);
//kt //codex original -->     bresult := false;
//kt //codex original -->   end;
//kt //codex original -->   if ErrMsg <> '' then begin
//kt //codex original -->     result := '0^ERROR: '+ErrMsg;
//kt //codex original -->   end;
//
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  i: Integer;
  Params: array[1..7] of TParamRecord;
  Reply: TStringList;
begin
  for i := Low(Params) to High(Params) do begin
    Params[i] := nil;
  end;
  Reply := TStringList.Create;
  try
    for i := Low(Params) to High(Params) do begin
      Params[i] := TParamRecord.Create(nil);
      Params[i].PType := list;
    end;
    for i := 0 to NotesList.Count-1 do begin
      Params[1].Mult[piece(NotesList.Strings[i],'^',3)+','+piece(NotesList.Strings[i],'^',1)] := NotesList.Strings[i];
    end;
    for i := 0 to LabList.Count-1 do begin
      Params[2].Mult['"'+LabList.Strings[i]+'"'] := '';
    end;
    for i := 0 to RadList.Count-1 do begin
      Params[3].Mult['"'+piece(RadList.Strings[i],'^',1)+'"'] := RadList.Strings[i];
    end;
    Params[4].Mult['"TO"'] := Recip;
    Params[4].Mult['"FAX"'] := FAX;
    Params[4].Mult['"RE"'] := RE;
    Params[4].Mult['"MODE"'] := Mode;
    Params[4].Mult['"UPLOADED"'] := Uploaded;
    Params[4].Mult['"CONSULTANT"'] := piece(Consultant,'^',1);
    Params[4].Mult['"DEMOGRAPHICS"'] := Demographics;
    Params[4].Mult['"TEMPLATE"'] := Template;
    for i := 0 to Comments.Count-1 do begin
      Params[4].Mult['"COMMENTS",' + IntToStr(i+1)] := Comments[i];
    end;

    for i := 0 to ScansList.Count-1 do begin
      Params[5].Mult['"'+piece(ScansList.Strings[i],'^',18)+'"'] := ScansList.Strings[i];
    end;

    for i := 0 to OtherDocList.Count-1 do begin
      Params[6].Mult['"'+piece(OtherDocList.Strings[i],'^',1)+'"'] := '';
    end;

    for i := 0 to OrdersList.Count-1 do begin
      Params[7].Mult['"'+piece(OrdersList.Strings[i],'^',1)+'"'] := '';
    end;

    tCallV(Reply, 'TMG CPRS EXPORT CHART', [Patient.DFN, Params[1], Params[2], Params[3],
      Params[4], Params[5], Params[6], Params[7]]);
    Result := SaveChartExportReply(Reply);
  finally
    for i := Low(Params) to High(Params) do begin
      Params[i].Free;
    end;
    Reply.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function ReExportChart(ExportIEN:String): String;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //Export selected chart items into one PDF files and download to client
//
//kt //codex original --> var
//kt //codex original -->   //RPCResult : string;
//kt //codex original -->   i : integer;
//kt //codex original -->   FileName                      : string;
//kt //codex original -->   count                         : integer;
//kt //codex original -->   j                             : word;
//kt //codex original -->   OutFile                       : TFileStream;
//kt //codex original -->   s                             : AnsiString;
//kt //codex original -->   Buffer                        : array[0..1024] of byte;
//kt //codex original -->   //RefreshCountdown              : integer;
//kt //codex original -->   bResult                       : boolean;
//kt //codex original -->   BrokerResult                  : string;
//kt //codex original -->   ErrMsg                        : string;
//
//kt //codex original --> begin
//kt //codex original -->   result := '1';
//kt //codex original -->   RPCBrokerV.remoteprocedure := 'TMG CPRS REEXPORT CHART';
//kt //codex original -->   RPCBrokerV.Param[0].Value := Patient.DFN;
//kt //codex original -->   RPCBrokerV.Param[0].ptype := literal;
//kt //codex original -->   RPCBrokerV.Param[1].Value := ExportIEN;  // not used
//kt //codex original -->   RPCBrokerV.param[1].ptype := literal;
//
//kt //codex original -->   CallBroker;
//
//kt //codex original -->   if RPCBrokerV.Results.Count=0 then RPCBrokerV.Results.Add('-1^Unknown download error.');
//kt //codex original -->   BrokerResult := RPCBrokerV.Results[0];
//kt //codex original -->   if Piece(BrokerResult,'^',1)='1' then begin
//
//kt //codex original -->     FileName := ExportUniqueFName();
//kt //codex original -->     //OutFile := TFileStream.Create(GetEnvironmentVariable('USERPROFILE')+'\.CPRS\Cache\ChartExport.pdf',fmCreate);
//kt //codex original -->     OutFile := TFileStream.Create(FileName,fmCreate);
//kt //codex original -->     for i:=1 to (RPCBrokerV.Results.Count-1) do begin
//kt //codex original -->       //s :=frmImages.Decode(RPCBrokerV.Results[i]);
//kt //codex original -->       s :=Decode64(Ansistring(RPCBrokerV.Results[i]));
//kt //codex original -->       count := Length(s);
//kt //codex original -->       if count>1024 then begin
//kt //codex original -->         bResult := false; //failure of load.
//kt //codex original -->         break;
//kt //codex original -->       end;
//kt //codex original -->       for j := 1 to count do Buffer[j-1] := ord(s[j]);
//kt //codex original -->       OutFile.Write(Buffer,count);
//kt //codex original -->     end;
//kt //codex original -->     OutFile.Free;
//kt //codex original -->     result := '1^'+FileName;
//kt //codex original -->   end else begin
//kt //codex original -->     ErrMsg := Piece(BrokerResult,'^',2);
//kt //codex original -->     bresult := false;
//kt //codex original -->   end;
//kt //codex original -->   if ErrMsg <> '' then begin
//kt //codex original -->     result := '0^ERROR: '+ErrMsg;
//kt //codex original -->   end;
//
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  Reply: TStringList;
begin
  Reply := TStringList.Create;
  try
    tCallV(Reply, 'TMG CPRS REEXPORT CHART', [Patient.DFN, ExportIEN]);
    Result := SaveChartExportReply(Reply);
  finally
    Reply.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --


//kt //codex original --> function GetCurrentSigners(IEN: integer): TStrings;
procedure GetCurrentSigners(IEN: Integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original -->   CallV('TIU GET ADDITIONAL SIGNERS', [IEN]);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results ;
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  tCallV(Dest, 'TIU GET ADDITIONAL SIGNERS', [IEN]);
  MixedCaseList(Dest);
end; //kt //codex 11/27/26 -- end mod --

procedure UpdateAdditionalSigners(IEN: integer; Signers: TStrings);
begin
  CallV('TIU UPDATE ADDITIONAL SIGNERS', [IEN, Signers]);
end;

function CanChangeCosigner(IEN: integer): boolean;
begin
  Result := Piece(sCallV('TIU CAN CHANGE COSIGNER?', [IEN]), U, 1) = '1';
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure ChangeCosigner(IEN: integer; Cosigner: int64);
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'TIU UPDATE RECORD';
//kt //codex original -->     Param[0].PType := literal;
//kt //codex original -->     Param[0].Value := IntToStr(IEN);
//kt //codex original -->     Param[1].PType := list;
//kt //codex original -->     with Param[1] do
//kt //codex original -->       if Cosigner > 0 then
//kt //codex original -->         Mult['1208']  := IntToStr(Cosigner)
//kt //codex original -->       else
//kt //codex original -->         Mult['1208']  := '@';
//kt //codex original -->     CallBroker;
//kt //codex original -->   end;
//kt //codex original --> end;
procedure ChangeCosigner(IEN: integer; Cosigner: int64); //kt //codex 11/27/26 -- begin mod --
var
  RPCParam: TParamRecord;
begin
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    if Cosigner > 0 then begin
      RPCParam.Mult['1208'] := IntToStr(Cosigner);
    end else begin
      RPCParam.Mult['1208'] := '@';
    end;
    CallV('TIU UPDATE RECORD', [IEN, RPCParam]);
  finally
    RPCParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

// Determine if given note title is allowed more than once per visit.    12/2002-GRE
function OneNotePerVisit(NoteEIN: Integer; DFN: String; VisitStr: String):boolean;
var x: string;
begin
    x := sCallV('TIU ONE VISIT NOTE?', [IntToStr(NoteEIN),DFN,VisitStr]);
    if StrToInt(x) > 0 then
       Result := True  //Only one per visit
    else
       Result := False;
end;

function GetCurrentTIUContext: TTIUContext;
var
  x: string;
  AContext: TTIUContext;
begin
  x := sCallV('ORWTIU GET TIU CONTEXT', [User.DUZ]) ;
  with AContext do
    begin
      Changed       := True;
      BeginDate     := Piece(x, ';', 1);
      FMBeginDate   := StrToFMDateTime(BeginDate);
      EndDate       := Piece(x, ';', 2);
      FMEndDate     := StrToFMDateTime(EndDate);
      Status        := Piece(x, ';', 3);
      if (StrToIntDef(Status, 0) < 1) or (StrToIntDef(Status, 0) > 5) then Status := '1';
      Author        := StrToInt64Def(Piece(x, ';', 4), 0);
      MaxDocs       := StrToIntDef(Piece(x, ';', 5), 0);
      ShowSubject   := StrToIntDef(Piece(x, ';', 6), 0) > 0;   //TIU PREFERENCE??
      SortBy        := Piece(x, ';', 7);                       //TIU PREFERENCE??
      ListAscending := StrToIntDef(Piece(x, ';', 8), 0) > 0;
      TreeAscending := StrToIntDef(Piece(x, ';', 9), 0) > 0;   //TIU PREFERENCE??
      GroupBy       := Piece(x, ';', 10);
      SearchField   := Piece(x, ';', 11);
      KeyWord       := Piece(x, ';', 12);
      Filtered      := (Keyword <> '');
    end;
  Result := AContext;
end;

procedure SaveCurrentTIUContext(AContext: TTIUContext) ;
var
  x: string;
begin
  with AContext do
    begin
      SetPiece(x, ';', 1, BeginDate);
      SetPiece(x, ';', 2, EndDate);
      SetPiece(x, ';', 3, Status);
      if Author > 0 then
        SetPiece(x, ';', 4, IntToStr(Author))
      else
        SetPiece(x, ';', 4, '');
      SetPiece(x, ';', 5, IntToStr(MaxDocs));
      SetPiece(x, ';', 6, BOOLCHAR[ShowSubject]);       //TIU PREFERENCE??
      SetPiece(x, ';', 7, SortBy);                      //TIU PREFERENCE??
      SetPiece(x, ';', 8, BOOLCHAR[ListAscending]);
      SetPiece(x, ';', 9, BOOLCHAR[TreeAscending]);     //TIU PREFERENCE??
      SetPiece(x, ';', 10, GroupBy);
      SetPiece(x, ';', 11, SearchField);
      SetPiece(x, ';', 12, KeyWord);
    end;
  CallV('ORWTIU SAVE TIU CONTEXT', [x]);
end;

function TIUSiteParams: string;
begin
  if(not uTIUSiteParamsLoaded) then
  begin
    uTIUSiteParams := sCallV('TIU GET SITE PARAMETERS', []) ;
    uTIUSiteParamsLoaded := TRUE;
  end;
  Result := uTIUSiteParams;
end;

//  ===================Interdisciplinary Notes RPCs =====================

function IDNotesInstalled: boolean;
begin
  Result := True;   // old patch check no longer called
end;

function CanTitleBeIDChild(Title: integer; var WhyNot: string): boolean;
var
  x: string;
begin
  Result := False;
  x := sCallV('ORWTIU CANLINK', [Title]);
  if Piece(x, U, 1) = '1' then
    Result := True
  else if Piece(x, U, 1) = '0' then
    begin
      Result := False;
      WhyNot := Piece(x, U, 2);
    end;
end;

function CanBeAttached(DocID: string; var WhyNot: string): boolean;
var
  x: string;
const
  TX_NO_ATTACH = 'This note appears to be an interdisciplinary parent.  Please drag the child note you wish to ' + CRLF +
                 'attach instead of attempting to drag the parent, or check with IRM or your' + CRLF +
                 'clinical coordinator.';
begin
  Result := False;
  if StrToIntDef(DocID, 0) = 0 then exit;
  x := sCallV('TIU ID CAN ATTACH', [DocID]);
  if Piece(x, U, 1) = '1' then
    Result := True
  else if Piece(x, U, 1) = '0' then
    begin
      Result := False;
      WhyNot := Piece(x, U, 2);
    end
  else if Piece(x, U, 1) = '-1' then
    begin
      Result := False;
      WhyNot := TX_NO_ATTACH;
    end;
end;

function CanReceiveAttachment(DocID: string; var WhyNot: string): boolean;
var
  x: string;
begin
  x := sCallV('TIU ID CAN RECEIVE', [DocID]);
  if Piece(x, U, 1) = '1' then
    Result := True
  else
    begin
      Result := False;
      WhyNot := Piece(x, U, 2);
    end;
end;

function AttachEntryToParent(DocID, ParentDocID: string; var WhyNot: string): boolean;
var
  x: string;
begin
  x := sCallV('TIU ID ATTACH ENTRY', [DocID, ParentDocID]);
  if StrToIntDef(Piece(x, U, 1), 0) > 0 then
    Result := True
  else
    begin
      Result := False;
      WhyNot := Piece(x, U, 2);
    end;
end;

function DetachEntryFromParent(DocID: string; var WhyNot: string): boolean;
var
  x: string;
begin
  x := sCallV('TIU ID DETACH ENTRY', [DocID]);
  if StrToIntDef(Piece(x, U, 1), 0) > 0 then
    Result := True
  else
    begin
      Result := False;
      WhyNot := Piece(x, U, 2);
    end;
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubSetOfUserClasses(const StartFrom: string; Direction: Integer): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('TIU USER CLASS LONG LIST', [StartFrom, Direction]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure SubSetOfUserClasses(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'TIU USER CLASS LONG LIST', [StartFrom, Direction]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function UserDivClassInfo(User: Int64): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('TIU DIV AND CLASS INFO', [User]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure UserDivClassInfo(User: Int64; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'TIU DIV AND CLASS INFO', [User]);
end; //kt //codex 11/27/26 -- end mod --

function UserInactive(EIN: String): boolean;
var x: string;
begin
   x:= sCallv('TIU USER INACTIVE?', [EIN]) ;
   if (StrToInt(x) > 0) then
    Result := True
  else
     Result := False;
end;

function TIUPatch175Installed: boolean;
begin
  with uPatch175Installed do
    if not PatchChecked then
      begin
        PatchInstalled := ServerHasPatch('TIU*1.0*175');
        PatchChecked := True;
      end;
  Result := uPatch175Installed.PatchInstalled;
end;

function NoteHasText(NoteIEN: integer): boolean;
begin
  Result := (StrToIntDef(sCallV('ORWTIU CHKTXT', [NoteIEN]), 0) > 0);
end;


initialization
  // nothing for now

finalization
  TemplateSearchRows.Free;  //kt //codex 12/6/26
  if uNoteTitles <> nil then uNoteTitles.Free;
  if uTIUPrefs <> nil then uTIUPrefs.Free;

end.
