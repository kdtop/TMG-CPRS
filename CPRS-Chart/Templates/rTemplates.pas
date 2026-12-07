unit rTemplates;

interface

uses SysUtils, Classes, ORNet, ORFn, rCore, uCore, uConst, TRPCB, uTIU;

{ Templates }
//kt //codex original --> procedure GetTemplateRoots;
procedure GetTemplateRoots(Dest: TStrings); //kt //codex 11/27/26
function IsUserTemplateEditor(TemplateID: string; UserID :Int64): boolean;
//kt //codex original --> procedure GetTemplateChildren(ID: string);
procedure GetTemplateChildren(ID: string; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> procedure GetTemplateBoilerplate(ID: string);
procedure GetTemplateBoilerplate(ID: string; BrokerResults: TStrings); //kt //codex 11/27/26
procedure GetTemplateText(BoilerPlate: TStrings);
function IsTemplateEditor(ID: string): boolean;
//function SubSetOfTemplateOwners(const StartFrom: string; Direction: Integer): TStrings;
function UpdateTemplate(ID: string; Fields: TStrings): string;
//kt //codex original --> procedure UpdateChildren(ID: string; Children: TStrings);
procedure UpdateChildren(ID: string; Children, Dest: TStrings); //kt //codex 11/28/26
procedure DeleteTemplates(DelList: TStrings);
//kt //codex original --> procedure GetObjectList;
procedure GetObjectList(Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> procedure GetAllowedPersonalObjects;
procedure GetAllowedPersonalObjects(Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> procedure TestBoilerplate(BoilerPlate: TStrings);
procedure TestBoilerplate(BoilerPlate, BrokerResults: TStrings); //kt //codex 11/27/26
function GetTemplateAccess(ID: string): integer;
//kt //codex original --> function SubSetOfBoilerplatedTitles(const StartFrom: string; Direction: Integer): TStrings;
procedure SubSetOfBoilerplatedTitles(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26
function GetTitleBoilerplate(TitleIEN: string): string;
function GetUserTemplateDefaults(LoadFromServer: boolean = FALSE): string;
procedure SetUserTemplateDefaults(Value: string; PieceNum: integer);
procedure SaveUserTemplateDefaults;
//kt //codex original --> procedure LoadTemplateDescription(TemplateIEN: string);
procedure LoadTemplateDescription(TemplateIEN: string; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function GetTemplateAllowedReminderDialogs: TStrings;
procedure GetTemplateAllowedReminderDialogs(Dest: TStrings); //kt //codex 11/27/26
function IsRemDlgAllowed(RemDlgIEN: string): integer;
function LockTemplate(const ID: string): boolean; // returns true if successful
procedure UnlockTemplate(const ID: string);
function GetLinkedTemplateData(const Link: string): string;
//kt //codex original --> function SubSetOfAllTitles(const StartFrom: string; Direction: Integer): TStrings;
procedure SubSetOfAllTitles(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26

{ Template Fields }
//kt //codex original --> function SubSetOfTemplateFields(const StartFrom: string; Direction: Integer): TStrings;
procedure SubSetOfTemplateFields(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function LoadTemplateField(const DlgFld: string): TStrings;
procedure LoadTemplateField(const DlgFld: string; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function LoadTemplateFieldByIEN(const DlgFld: string): TStrings;
procedure LoadTemplateFieldByIEN(const DlgFld: string; Dest: TStrings); //kt //codex 11/27/26
function CanEditTemplateFields: boolean;
function UpdateTemplateField(const ID: string; Fields: TStrings): string;
function LockTemplateField(const ID: string): boolean;
procedure UnlockTemplateField(const ID: string);
procedure DeleteTemplateField(const ID: string);
//kt //codex original --> function ExportTemplateFields(FldList: TStrings): TStrings;
procedure ExportTemplateFields(FldList, Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function ImportTemplateFields(FldList: TStrings): TStrings;
procedure ImportTemplateFields(FldList, Dest: TStrings); //kt //codex 11/27/26
function IsTemplateFieldNameUnique(const FldName, IEN: string): boolean;
procedure Convert2LMText(Text: TStringList);
procedure CheckTemplateFields(ResultString: TStrings);
function BuildTemplateFields(XMLString: TStrings): boolean;
function ImportLoadedFields(ResultSet: TStrings): boolean;
function DBDialogFieldValuesGet(DFN, AVisitStr : string; Data : TStrings; var ErrStr : string) : boolean;  //kt added 5/16
function DBDialogFieldValuesSet(DFN, IEN8925, AVisitStr : string; Data : TStrings; var ErrStr : string) : boolean;  //kt added 5/16
procedure DBDialogFieldValuesDelete(DFN, IEN8925, AVistStr : string; var ErrStr : string);                      //kt added 5/16
function Get1DBFldValue(DFN, TemplateFldIEN: string; var ErrStr : string) : string;                             //kt added 5/16
procedure GetDBFieldsList(DFN, AVistStr : string; OutSL : TStringList);                                         //kt added 6/16
function HasDBFieldsData(DFN, AVistStr : string) : boolean;                                                     //kt added 6/16

implementation
uses
  StrUtils, uHTMLTools, rTIU;  //kt //codex 12/6/26

var
  uUserTemplateDefaults: string = '';
  uCanEditDlgFldChecked: boolean = FALSE;
  uCanEditDlgFlds: boolean;

{ Template RPCs -------------------------------------------------------------- }

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure GetTemplateRoots;
//kt //codex original --> begin
//kt //codex original -->   CallV('TIU TEMPLATE GETROOTS', [User.DUZ]);
//kt //codex original --> end;
procedure GetTemplateRoots(Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'TIU TEMPLATE GETROOTS', [User.DUZ]);
end; //kt //codex 11/27/26 -- end mod --

function IsUserTemplateEditor(TemplateID: string; UserID :Int64): boolean;
begin
  if StrToIntDef(TemplateID,0) > 0 then
    Result := (Piece(sCallV('TIU TEMPLATE ISEDITOR', [TemplateID, UserID]),U,1) = '1')
  else
    Result := FALSE;
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure GetTemplateChildren(ID: string);
//kt //codex original --> begin
//kt //codex original -->   if(ID = '') or (ID = '0') then
//kt //codex original -->     RPCBrokerV.Results.Clear
//kt //codex original -->   else
//kt //codex original -->     CallV('TIU TEMPLATE GETITEMS', [ID]);
//kt //codex original --> end;
procedure GetTemplateChildren(ID: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  if (ID = '') or (ID = '0') then begin
    Dest.Clear;
  end else begin
    tCallV(Dest, 'TIU TEMPLATE GETITEMS', [ID]);
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex original --> procedure GetTemplateBoilerplate(ID: string);
procedure GetTemplateBoilerplate(ID: string; BrokerResults: TStrings); //kt //codex 11/27/26
begin   //kt NOTE: ID is IEN, gets Template Text, with objects UNRESOLVED
  //kt //codex original --> if(ID = '') or (ID = '0') then
  //kt //codex original -->   RPCBrokerV.Results.Clear
  //kt //codex original --> else
  //kt //codex original -->   CallV('TIU TEMPLATE GETBOIL', [ID]);
  if (ID = '') or (ID = '0') then begin //kt //codex 11/27/26
    BrokerResults.Clear; //kt //codex 11/27/26
  end else begin //kt //codex 11/27/26
    tCallV(BrokerResults, 'TIU TEMPLATE GETBOIL', [ID]); //kt //codex 11/27/26
  end; //kt //codex 11/27/26
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure GetTemplateText(BoilerPlate: TStrings);
//kt //codex original --> var    //KT NOTE: This takes template text, with possible text objects, and has server resolve them
//kt //codex original -->   i: integer;
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'TIU TEMPLATE GETTEXT';
//kt //codex original -->     Param[0].PType := literal;
//kt //codex original -->     Param[0].Value := Patient.DFN;
//kt //codex original -->     Param[1].PType := literal;
//kt //codex original -->     Param[1].Value := Encounter.VisitStr;
//kt //codex original -->     Param[2].PType := list;
//kt //codex original -->     //kt HTML lines can be >1,000 chars in length.  So wrap, but add '{{NO-BR}}' so wrapping can be undone later.
//kt //codex original -->     for i := 0 to BoilerPlate.Count-1 do if length(BoilerPlate[i])>=255 then begin  //kt added block 11/24/15
//kt //codex original -->       WrapLongHTMLLines(BoilerPlate,255, NO_BR_TAG);
//kt //codex original -->       break;
//kt //codex original -->     end;
//kt //codex original -->     for i := 0 to BoilerPlate.Count-1 do
//kt //codex original -->       Param[2].Mult[IntToStr(i+1)+',0'] := BoilerPlate[i];
//kt //codex original -->     CallBroker;
//kt //codex original -->     RPCBrokerV.Results.Delete(0);
//kt //codex original -->     FastAssign(RPCBrokerV.Results, BoilerPlate);
//kt //codex original -->     RPCBrokerV.Results.Clear;
//kt //codex original -->   end;
//kt //codex original --> end;
procedure GetTemplateText(BoilerPlate: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  i: Integer;
  RPCParam: TParamRecord;
  BrokerResults: TStringList;
begin
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    // Wrap long HTML lines with the marker used to undo wrapping later.
    for i := 0 to BoilerPlate.Count - 1 do begin
      if Length(BoilerPlate[i]) >= 255 then begin
        WrapLongHTMLLines(BoilerPlate, 255, NO_BR_TAG);
        Break;
      end;
    end;
    for i := 0 to BoilerPlate.Count - 1 do begin
      RPCParam.Mult[IntToStr(i + 1) + ',0'] := BoilerPlate[i];
    end;
    BrokerResults := TStringList.Create;
    try
      tCallV(BrokerResults, 'TIU TEMPLATE GETTEXT', [Patient.DFN, Encounter.VisitStr, RPCParam]);
      BrokerResults.Delete(0);
      FastAssign(BrokerResults, BoilerPlate);
    finally
      BrokerResults.Free;
    end;
  finally
    RPCParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --



function IsTemplateEditor(ID: string): boolean;
begin
  Result := (sCallV('TIU TEMPLATE ISEDITOR', [ID, User.DUZ]) = '1');
end;

//function SubSetOfTemplateOwners(const StartFrom: string; Direction: Integer): TStrings;
//begin
//  CallV('TIU TEMPLATE LISTOWNR', [StartFrom, Direction]);
//  MixedCaseList(RPCBrokerV.Results);
//  Result := RPCBrokerV.Results;
//end;

function UpdateTIURec(RPC, ID: string; Fields: TStrings): string;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original --> i, j: integer;
//kt //codex original --> begin
//kt //codex original --> with RPCBrokerV do
//kt //codex original --> begin
//kt //codex original --> ClearParameters := True;
//kt //codex original --> RemoteProcedure := RPC;
//kt //codex original --> Param[0].PType := literal;
//kt //codex original --> Param[0].Value := ID;
//kt //codex original --> Param[1].PType := list;
//kt //codex original --> for i := 0 to Fields.Count-1 do
//kt //codex original --> begin
//kt //codex original --> j := pos('=',Fields[i]);
//kt //codex original --> if(j > 0) then
//kt //codex original --> Param[1].Mult[Fields.Names[i]] := copy(Fields[i],j+1,MaxInt);
//kt //codex original --> end;
//kt //codex original --> CallBroker;
//kt //codex original --> Result := RPCBrokerV.Results[0];
//kt //codex original --> end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  i, j: Integer;
  FieldsParam: TParamRecord;
  BrokerResults: TStringList;
begin
  FieldsParam := TParamRecord.Create(nil);
  try
    FieldsParam.PType := list;
    for i := 0 to Fields.Count - 1 do begin
      j := Pos('=', Fields[i]);
      if j > 0 then begin
        FieldsParam.Mult[Fields.Names[i]] := Copy(Fields[i], j + 1, MaxInt);
      end;
    end;
    BrokerResults := TStringList.Create;
    try
      tCallV(BrokerResults, RPC, [ID, FieldsParam]);
      Result := BrokerResults[0];
    finally
      BrokerResults.Free;
    end;
  finally
    FieldsParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function UpdateTemplate(ID: string; Fields: TStrings): string;
begin
  ClearTemplateSearchCache;  //kt //codex 12/6/26
  Result := UpdateTIURec('TIU TEMPLATE CREATE/MODIFY', ID, Fields);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure UpdateChildren(ID: string; Children: TStrings);
//kt //codex original --> var
//kt //codex original -->   i: integer;
//kt //codex original -->
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'TIU TEMPLATE SET ITEMS';
//kt //codex original -->     Param[0].PType := literal;
//kt //codex original -->     Param[0].Value := ID;
//kt //codex original -->     Param[1].PType := list;
//kt //codex original -->     for i := 0 to Children.Count-1 do
//kt //codex original -->       Param[1].Mult[IntToStr(i+1)] := Children[i];
//kt //codex original -->     CallBroker;
//kt //codex original -->   end;
//kt //codex original --> end;
procedure UpdateChildren(ID: string; Children, Dest: TStrings); //kt //codex 11/27/26 -- begin mod -- //kt //codex 11/28/26
var
  i: Integer;
  RPCParam: TParamRecord;
begin
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    for i := 0 to Children.Count - 1 do begin
      RPCParam.Mult[IntToStr(i + 1)] := Children[i];
    end;
    //kt //codex original --> CallV('TIU TEMPLATE SET ITEMS', [ID, RPCParam]);
    ClearTemplateSearchCache;  //kt //codex 12/6/26
    tCallV(Dest, 'TIU TEMPLATE SET ITEMS', [ID, RPCParam]); //kt //codex 11/28/26
  finally
    RPCParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure DeleteTemplates(DelList: TStrings);
//kt //codex original --> var
//kt //codex original -->   i: integer;
//kt //codex original -->
//kt //codex original --> begin
//kt //codex original -->   if(DelList.Count > 0) then
//kt //codex original -->   begin
//kt //codex original -->     with RPCBrokerV do
//kt //codex original -->     begin
//kt //codex original -->       ClearParameters := True;
//kt //codex original -->       RemoteProcedure := 'TIU TEMPLATE DELETE';
//kt //codex original -->       Param[0].PType := list;
//kt //codex original -->       for i := 0 to DelList.Count-1 do
//kt //codex original -->         Param[0].Mult[IntToStr(i+1)] := DelList[i];
//kt //codex original -->       CallBroker;
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original --> end;
procedure DeleteTemplates(DelList: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  i: Integer;
  RPCParam: TParamRecord;
begin
  if DelList.Count = 0 then begin
    Exit;
  end;
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    for i := 0 to DelList.Count - 1 do begin
      RPCParam.Mult[IntToStr(i + 1)] := DelList[i];
    end;
    ClearTemplateSearchCache;  //kt //codex 12/6/26
    CallV('TIU TEMPLATE DELETE', [RPCParam]);
  finally
    RPCParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure GetObjectList;
//kt //codex original --> begin
//kt //codex original -->   CallV('TIU GET LIST OF OBJECTS', []);
//kt //codex original --> end;
procedure GetObjectList(Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'TIU GET LIST OF OBJECTS', []);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure GetAllowedPersonalObjects;
//kt //codex original --> begin
//kt //codex original -->   CallV('TIU TEMPLATE PERSONAL OBJECTS', []);
//kt //codex original --> end;
procedure GetAllowedPersonalObjects(Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'TIU TEMPLATE PERSONAL OBJECTS', []);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex original --> procedure TestBoilerplate(BoilerPlate: TStrings);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure TestBoilerplate(BoilerPlate, BrokerResults: TStrings); //kt //codex 11/27/26
//kt //codex original --> var
//kt //codex original -->   i: integer;
//kt //codex original -->
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'TIU TEMPLATE CHECK BOILERPLATE';
//kt //codex original -->     Param[0].PType := list;
//kt //codex original -->     for i := 0 to BoilerPlate.Count-1 do
//kt //codex original -->       Param[0].Mult['2,'+IntToStr(i+1)+',0'] := BoilerPlate[i];
//kt //codex original -->     CallBroker;
//kt //codex original -->   end;
//kt //codex original -->   FastAssign(RPCBrokerV.Results, BrokerResults); //kt //codex 11/27/26
//kt //codex original --> end;
procedure TestBoilerplate(BoilerPlate, BrokerResults: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  i: Integer;
  RPCParam: TParamRecord;
begin
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    for i := 0 to BoilerPlate.Count - 1 do begin
      RPCParam.Mult['2,' + IntToStr(i + 1) + ',0'] := BoilerPlate[i];
    end;
    tCallV(BrokerResults, 'TIU TEMPLATE CHECK BOILERPLATE', [RPCParam]);
  finally
    RPCParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function GetTemplateAccess(ID: string): integer;
begin
  Result := StrToIntDef(sCallV('TIU TEMPLATE ACCESS LEVEL', [ID, User.DUZ, Encounter.Location]), 0);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubSetOfBoilerplatedTitles(const StartFrom: string; Direction: Integer): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('TIU LONG LIST BOILERPLATED', [StartFrom, Direction]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure SubSetOfBoilerplatedTitles(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'TIU LONG LIST BOILERPLATED', [StartFrom, Direction]);
end; //kt //codex 11/27/26 -- end mod --

function GetTitleBoilerplate(TitleIEN: string): string;
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('TIU GET BOILERPLATE', [TitleIEN]);
  //kt //codex original -->   Result := RPCBrokerV.Results.Text;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'TIU GET BOILERPLATE', [TitleIEN]);
    Result := BrokerResults.Text;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

function GetUserTemplateDefaults(LoadFromServer: boolean = FALSE): string;
begin
  if(LoadFromServer) then
  uUserTemplateDefaults := sCallV('TIU TEMPLATE GET DEFAULTS', []);
  Result := uUserTemplateDefaults;
end;

procedure SetUserTemplateDefaults(Value: string; PieceNum: integer);
begin
  SetPiece(uUserTemplateDefaults, '/', PieceNum, Value);
end;

procedure SaveUserTemplateDefaults;
begin
  CallV('TIU TEMPLATE SET DEFAULTS', [uUserTemplateDefaults]);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure LoadTemplateDescription(TemplateIEN: string);
//kt //codex original --> begin
//kt //codex original -->   CallV('TIU TEMPLATE GET DESCRIPTION', [TemplateIEN]);
//kt //codex original --> end;
procedure LoadTemplateDescription(TemplateIEN: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'TIU TEMPLATE GET DESCRIPTION', [TemplateIEN]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function GetTemplateAllowedReminderDialogs: TStrings;
//kt //codex original --> var
//kt //codex original -->   TmpList: TStringList;
//kt //codex original -->
//kt //codex original --> begin
//kt //codex original -->   CallV('TIU REMINDER DIALOGS', []);
//kt //codex original -->   TmpList := TStringList.Create;
//kt //codex original -->   try
//kt //codex original -->     FastAssign(RPCBrokerV.Results, TmpList);
//kt //codex original -->     SortByPiece(TmpList, U, 2);
//kt //codex original -->     MixedCaseList(TmpList);
//kt //codex original -->     FastAssign(TmpList, RPCBrokerV.Results);
//kt //codex original -->   finally
//kt //codex original -->     TmpList.Free;
//kt //codex original -->   end;
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure GetTemplateAllowedReminderDialogs(Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  TmpList: TStringList;
begin
  TmpList := TStringList.Create;
  try
    tCallV(TmpList, 'TIU REMINDER DIALOGS', []);
    SortByPiece(TmpList, U, 2);
    MixedCaseList(TmpList);
    //kt //codex QuickCopy(TmpList, Dest);
    FastAssign(TmpList, Dest); //kt //codex 12/1/26
  finally
    TmpList.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function IsRemDlgAllowed(RemDlgIEN: string): integer;
// -1 = inactive or deleted, 0 = not in Param, 1 = allowed
begin
  Result := StrToIntDef(sCallV('TIU REM DLG OK AS TEMPLATE', [RemDlgIEN]),-1);
end;

function LockTemplate(const ID: string): boolean; // returns true if successful
begin
  Result := (sCallV('TIU TEMPLATE LOCK', [ID]) = '1')
end;

procedure UnlockTemplate(const ID: string);
begin
  CallV('TIU TEMPLATE UNLOCK', [ID]);
end;

function GetLinkedTemplateData(const Link: string): string;
begin
  Result := sCallV('TIU TEMPLATE GETLINK', [Link]);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubSetOfAllTitles(const StartFrom: string; Direction: Integer): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('TIU TEMPLATE ALL TITLES', [StartFrom, Direction]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure SubSetOfAllTitles(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'TIU TEMPLATE ALL TITLES', [StartFrom, Direction]);
end; //kt //codex 11/27/26 -- end mod --

{ Template Fields }

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubSetOfTemplateFields(const StartFrom: string; Direction: Integer): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('TIU FIELD LIST', [StartFrom, Direction]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure SubSetOfTemplateFields(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'TIU FIELD LIST', [StartFrom, Direction]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function LoadTemplateField(const DlgFld: string): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('TIU FIELD LOAD', [DlgFld]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure LoadTemplateField(const DlgFld: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'TIU FIELD LOAD', [DlgFld]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function LoadTemplateFieldByIEN(const DlgFld: string): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('TIU FIELD LOAD BY IEN', [DlgFld]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure LoadTemplateFieldByIEN(const DlgFld: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'TIU FIELD LOAD BY IEN', [DlgFld]);
end; //kt //codex 11/27/26 -- end mod --

function CanEditTemplateFields: boolean;
begin
  if(not uCanEditDlgFldChecked) then
  begin
    uCanEditDlgFldChecked := TRUE;
    uCanEditDlgFlds := sCallV('TIU FIELD CAN EDIT', []) = '1';
  end;
  Result := uCanEditDlgFlds;
end;

function UpdateTemplateField(const ID: string; Fields: TStrings): string;
begin
  Result := UpdateTIURec('TIU FIELD SAVE', ID, Fields);
end;

function LockTemplateField(const ID: string): boolean; // returns true if successful
begin
  Result := (sCallV('TIU FIELD LOCK', [ID]) = '1')
end;

procedure UnlockTemplateField(const ID: string);
begin
  CallV('TIU FIELD UNLOCK', [ID]);
end;

procedure DeleteTemplateField(const ID: string);
begin
  CallV('TIU FIELD DELETE', [ID]);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function CallImportExportTemplateFields(FldList: TStrings; RPCName: string): TStrings;
//kt //codex original --> var
//kt //codex original -->   i: integer;
//kt //codex original -->
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := RPCName;
//kt //codex original -->     Param[0].PType := list;
//kt //codex original -->     for i := 0 to FldList.Count-1 do
//kt //codex original -->       Param[0].Mult[IntToStr(i+1)] := FldList[i];
//kt //codex original -->     CallBroker;
//kt //codex original -->   end;
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure CallImportExportTemplateFields(FldList: TStrings; RPCName: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  i: Integer;
  RPCParam: TParamRecord;
begin
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    for i := 0 to FldList.Count - 1 do begin
      RPCParam.Mult[IntToStr(i + 1)] := FldList[i];
    end;
    tCallV(Dest, RPCName, [RPCParam]);
  finally
    RPCParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ExportTemplateFields(FldList: TStrings): TStrings;
//kt //codex original --> begin
//kt //codex original -->   Result := CallImportExportTemplateFields(FldList, 'TIU FIELD EXPORT');
//kt //codex original --> end;
procedure ExportTemplateFields(FldList, Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  CallImportExportTemplateFields(FldList, 'TIU FIELD EXPORT', Dest);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ImportTemplateFields(FldList: TStrings): TStrings;
//kt //codex original --> begin
//kt //codex original -->   Result := CallImportExportTemplateFields(FldList, 'TIU FIELD IMPORT');
//kt //codex original --> end;
procedure ImportTemplateFields(FldList, Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  CallImportExportTemplateFields(FldList, 'TIU FIELD IMPORT', Dest);
end; //kt //codex 11/27/26 -- end mod --

procedure CheckTemplateFields(ResultString: TStrings);
begin
  //kt //codex original --> CallV('TIU FIELD CHECK',[nil]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, ResultString);
  tCallV(ResultString, 'TIU FIELD CHECK',[nil]); //kt //codex 11/27/26
end;

function IsTemplateFieldNameUnique(const FldName, IEN: string): boolean;
begin
  Result := sCallV('TIU FIELD NAME IS UNIQUE', [FldName, IEN]) = '1';
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure Convert2LMText(Text: TStringList);
//kt //codex original --> var
//kt //codex original -->   i: integer;
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'TIU FIELD DOLMTEXT';
//kt //codex original -->     Param[0].PType := list;
//kt //codex original -->     for i := 0 to Text.Count-1 do
//kt //codex original -->       Param[0].Mult[IntToStr(i+1)+',0'] := Text[i];
//kt //codex original -->     CallBroker;
//kt //codex original -->   end;
//kt //codex original -->   FastAssign(RPCBrokerV.Results, Text);
//kt //codex original --> end;
procedure Convert2LMText(Text: TStringList); //kt //codex 11/27/26 -- begin mod --
var
  i: Integer;
  RPCParam: TParamRecord;
begin
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    for i := 0 to Text.Count - 1 do begin
      RPCParam.Mult[IntToStr(i + 1) + ',0'] := Text[i];
    end;
    tCallV(Text, 'TIU FIELD DOLMTEXT', [RPCParam]);
  finally
    RPCParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function BuildTemplateFields(XMLString: TStrings): boolean;   //Simply builds XML fields on the server
//kt //codex original --> var                                                           //in chunks.
//kt //codex original -->   i,j,p1: integer;
//kt //codex original -->   ok: boolean;
//kt //codex original -->
//kt //codex original -->   procedure reset_broker;
//kt //codex original -->   begin
//kt //codex original -->     with RPCBrokerV do begin
//kt //codex original -->       ClearParameters := True;
//kt //codex original -->       RemoteProcedure := 'TIU FIELD LIST ADD';
//kt //codex original -->       Param[0].PType := list;
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original -->
//kt //codex original --> begin
//kt //codex original -->   ok := TRUE;
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     reset_broker;
//kt //codex original -->     j := 1;
//kt //codex original -->     for i := 0 to XMLString.Count-1 do begin
//kt //codex original -->       p1 := pos('<FIELD NAME="',XMLString[i]);
//kt //codex original -->       if (p1 > 0) and (pos('">',copy(XMLString[i],p1+13,maxint)) > 0) then begin
//kt //codex original -->         j := j + 1;
//kt //codex original -->         if (j > 50) then begin
//kt //codex original -->           j := 1;
//kt //codex original -->           CallBroker;
//kt //codex original -->           if pos('1',Results[0]) = 0 then begin
//kt //codex original -->             ok := FALSE;
//kt //codex original -->             break;
//kt //codex original -->           end;//if
//kt //codex original -->           reset_broker;
//kt //codex original -->         end;//if
//kt //codex original -->       end;//if
//kt //codex original -->       Param[0].Mult[IntToStr(i+1)] := XMLString[i];
//kt //codex original -->     end;//for
//kt //codex original -->     if ok then begin
//kt //codex original -->       CallBroker;
//kt //codex original -->       if pos('1',Results[0]) = 0 then ok := FALSE;
//kt //codex original -->     end;//if
//kt //codex original -->   end;
//kt //codex original -->   Result := ok;
//kt //codex original --> end;
function BuildTemplateFields(XMLString: TStrings): boolean; //kt //codex 11/27/26 -- begin mod --
var
  i, j, p1: Integer;
  BrokerResults: TStringList;
  RPCParam: TParamRecord;

  procedure ResetParam;
  begin
    FreeAndNil(RPCParam);
    RPCParam := TParamRecord.Create(nil);
    RPCParam.PType := list;
  end;

begin
  Result := True;
  RPCParam := nil;
  BrokerResults := TStringList.Create;
  try
    ResetParam;
    j := 1;
    for i := 0 to XMLString.Count - 1 do begin
      p1 := Pos('<FIELD NAME="', XMLString[i]);
      if (p1 > 0) and (Pos('">', Copy(XMLString[i], p1 + 13, MaxInt)) > 0) then begin
        Inc(j);
        if j > 50 then begin
          j := 1;
          tCallV(BrokerResults, 'TIU FIELD LIST ADD', [RPCParam]);
          if Pos('1', BrokerResults[0]) = 0 then begin
            Result := False;
            Break;
          end;
          ResetParam;
        end;
      end;
      RPCParam.Mult[IntToStr(i + 1)] := XMLString[i];
    end;
    if Result then begin
      tCallV(BrokerResults, 'TIU FIELD LIST ADD', [RPCParam]);
      Result := Pos('1', BrokerResults[0]) > 0;
    end;
  finally
    RPCParam.Free;
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function ImportLoadedFields(ResultSet: TStrings): boolean;
begin
  Result := TRUE;
  //kt //codex original --> CallV('TIU FIELD LIST IMPORT',[nil]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, ResultSet);
  tCallV(ResultSet, 'TIU FIELD LIST IMPORT',[nil]); //kt //codex 11/27/26
  if ResultSet.Count < 1 then
    Result := FALSE;
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function DBDialgFldChannel(DFN, IEN8925, DT : string; Data : TStrings; var ErrStr : string) : boolean;
//kt //codex original --> //kt added function 5/16
//kt //codex original -->   //Format sending to server:
//kt //codex original -->   //    DATA[0] = 'INFO^<DFN>^<IEN8925>^<DT>
//kt //codex original -->   //                IEN8925 is only used when SET'ing a DB value
//kt //codex original -->   //                DT is string in FilemanDT format
//kt //codex original -->   // when reading
//kt //codex original -->   //    DATA[#] = 'GET^<TEMPLATE FIELD IEN>^<any tag value>'
//kt //codex original -->   // or when writing
//kt //codex original -->   //    DATA[#] = 'SET^<TEMPLATE FIELD IEN>^<value of db control>^<any tag value>'
//kt //codex original -->   // or when deleting
//kt //codex original -->   //    DATA[#] = 'KILL    <-- kill all values with DFN and DT and IEN8925
//kt //codex original -->   //
//kt //codex original -->   //Expected format back from server:
//kt //codex original -->   //     RESULT[0] = 1^OK  or -1^Error message
//kt //codex original -->   //after reading
//kt //codex original -->   //     RESULT[#]'VALUE^<TEMPLATE FIELD IEN>^<value of db control>^<any tag value>
//kt //codex original -->   //        NOTE: any #13#0 (CRLF) characters in <value> will be come from server replaced as {{LF}}
//kt //codex original -->   //or after writing
//kt //codex original -->   //     RESULT[#]'STATUS^<TEMPLATE FIELD IEN>^<server message, if any>^<any tag value>
//kt //codex original -->   // or when deleting
//kt //codex original -->   //     RESULT[#]'STATUS^<TEMPLATE FIELD IEN>^<server message, if any>^<any tag value>
//kt //codex original -->   //Function result: TRUE if success, FALSE if error.
//kt //codex original -->   //Server code:  DBVALS^TMGDAT01
//kt //codex original --> var  i: integer;
//kt //codex original -->      ResultStr : string;
//kt //codex original --> begin
//kt //codex original -->   Result := false; //default to failure
//kt //codex original -->   ErrStr := '';
//kt //codex original -->   with RPCBrokerV do begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'TMG DB CONTROL VALUES';
//kt //codex original -->     Param[0].PType := list;
//kt //codex original -->     Param[0].Mult['0'] := 'INFO^'+DFN+'^'+IEN8925+'^'+DT;
//kt //codex original -->     for i := 0 to Data.Count-1 do
//kt //codex original -->       Param[0].Mult[IntToStr(i+1)] := Data[i];
//kt //codex original -->     ORNet.CallBroker;
//kt //codex original -->     //RPCBrokerV.Call;
//kt //codex original -->     Data.Assign(Results);
//kt //codex original -->     if Data.Count = 0 then exit;
//kt //codex original -->     ResultStr := Data.Strings[0]; Data.Delete(0);
//kt //codex original -->     if ResultStr[1] <> '1' then begin
//kt //codex original -->       ErrStr := piece(ResultStr,'^',2);
//kt //codex original -->     end else begin
//kt //codex original -->       if Data.Count < 1 then begin
//kt //codex original -->         ErrStr := '(No data returned from server for DB controls)';
//kt //codex original -->       end else begin
//kt //codex original -->         Result := true;
//kt //codex original -->       end;
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original --> end;
function DBDialgFldChannel(DFN, IEN8925, DT : string; Data : TStrings; var ErrStr : string) : boolean; //kt //codex 11/27/26 -- begin mod --
//kt added function 5/16
  //Format sending to server:
  //    DATA[0] = 'INFO^<DFN>^<IEN8925>^<DT>
  //                IEN8925 is only used when SET'ing a DB value
  //                DT is string in FilemanDT format
  // when reading
  //    DATA[#] = 'GET^<TEMPLATE FIELD IEN>^<any tag value>'
  // or when writing
  //    DATA[#] = 'SET^<TEMPLATE FIELD IEN>^<value of db control>^<any tag value>'
  // or when deleting
  //    DATA[#] = 'KILL    <-- kill all values with DFN and DT and IEN8925
  //
  //Expected format back from server:
  //     RESULT[0] = 1^OK  or -1^Error message
  //after reading
  //     RESULT[#]'VALUE^<TEMPLATE FIELD IEN>^<value of db control>^<any tag value>
  //        NOTE: any #13#0 (CRLF) characters in <value> will be come from server replaced as {{LF}}
  //or after writing
  //     RESULT[#]'STATUS^<TEMPLATE FIELD IEN>^<server message, if any>^<any tag value>
  // or when deleting
  //     RESULT[#]'STATUS^<TEMPLATE FIELD IEN>^<server message, if any>^<any tag value>
  //Function result: TRUE if success, FALSE if error.
  //Server code:  DBVALS^TMGDAT01
var
  i: Integer;
  ResultStr: string;
  RPCParam: TParamRecord;
  BrokerResults: TStringList;
begin
  Result := False;
  ErrStr := '';
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    RPCParam.Mult['0'] := 'INFO^' + DFN + '^' + IEN8925 + '^' + DT;
    for i := 0 to Data.Count - 1 do begin
      RPCParam.Mult[IntToStr(i + 1)] := Data[i];
    end;
    BrokerResults := TStringList.Create;
    try
      tCallV(BrokerResults, 'TMG DB CONTROL VALUES', [RPCParam]);
      Data.Assign(BrokerResults);
    finally
      BrokerResults.Free;
    end;
  finally
    RPCParam.Free;
  end;
  if Data.Count = 0 then begin
    Exit;
  end;
  ResultStr := Data[0];
  Data.Delete(0);
  if ResultStr[1] <> '1' then begin
    ErrStr := Piece(ResultStr, '^', 2);
  end else if Data.Count < 1 then begin
    ErrStr := '(No data returned from server for DB controls)';
  end else begin
    Result := True;
  end;
end; //kt //codex 11/27/26 -- end mod --

function DBDialogFieldValuesGet(DFN, AVisitStr : string; Data : TStrings; var ErrStr : string) : boolean;
//kt added function 5/16
  //Expected format back from server:
  //    RESULT[0] = '1^OK'  or '-1^Error message'
  //    RESULT[#] = 'VALUE^<TEMPLATE FIELD IEN>^<value of db control>^<any tag value>'
  //Function result: TRUE if success, FALSE if error.
  //Server code:  DBVALS^TMGDAT01
//e.g. of AVistStr: '6;3160523.175448;A'
var DT : string;
begin
  DT := piece(AVisitStr, ';', 2);
  Result := DBDialgFldChannel(DFN, '0', DT, Data, ErrStr);
end;

function DBDialogFieldValuesSet(DFN, IEN8925, AVisitStr : string; Data : TStrings; var ErrStr : string) : boolean;
  //Expected format of Data:
  //    Data.Strings[i]= 'SET^TemplateIEN^ControlValue'
  //           ControlValue should not contain '^' character.
  //Expected format back from server:
  //    RESULT[0] = '1^OK'  or '-1^Error message'
  //    RESULT[#] = 'STATUS^<TEMPLATE FIELD IEN>^<server message, if any>^<any tag value>'
  //Function result: TRUE if success, FALSE if error.
  //Server code:  DBVALS^TMGDAT01
//e.g. of AVistStr: '6;3160523.175448;A'
var DT : string;
begin
  DT := piece(AVisitStr, ';', 2);
  Result := DBDialgFldChannel(DFN, IEN8925, DT, Data, ErrStr);
end;

function Get1DBFldValue(DFN, TemplateFldIEN: string; var ErrStr : string) : string;
//kt added 5/19/16
var SL : TStringList;
    s, s0 : string;
begin
  Result := '';
  SL := TStringList.Create;
  SL.Add('GET^'+TemplateFldIEN);
  DBDialgFldChannel(DFN,'0', FloatToStr(DateTimeToFMDateTime(Now)), SL, ErrStr);
  if (SL.Count > 0) and (ErrStr = '') then begin
    s0 := SL.Strings[0];
    s := 'VALUE^'+TemplateFldIEN+'^';
    if LeftStr(s0, Length(s)) = s then begin
      Result := Piece(SL.Strings[0],'^',3)
    end;
  end;
  SL.Free;
end;

procedure GetDBFieldsList(DFN, AVistStr : string; OutSL : TStringList);
//kt added 6/16
//Get a list of fields that contain data for input data
var SL : TStringList;
    DT,ErrStr : string;
begin
  DT := piece(AVistStr, ';', 2);
  SL := TStringList.Create;
  SL.Add('GET^ALL');
  DBDialgFldChannel(DFN,'0', DT, SL, ErrStr);
  OutSL.Assign(SL);
  SL.Free;
end;

function HasDBFieldsData(DFN, AVistStr : string) : boolean;
//kt added 6/16
var SL : TStringList;
begin
  SL := TStringList.Create;
  GetDBFieldsList(DFN, AVistStr, SL);
  Result := (SL.Count > 0);
  SL.Free;
end;


procedure DBDialogFieldValuesDelete(DFN, IEN8925, AVistStr : string; var ErrStr : string);  //kt 5/16
//kt added 5/19/16
//e.g. of AVistStr: '6;3160523.175448;A'
var DT : string;
    SL : TStringList;
begin
  DT := piece(AVistStr, ';', 2);
  SL := TStringList.Create;
  SL.Add('KILL');
  DBDialgFldChannel(DFN, IEN8925, DT, SL, ErrStr);
  SL.Free;
end;

end.
