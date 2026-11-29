unit rTMGRPCs;

 (*
 Copyright 6/23/2015 Kevin S. Toppenberg, MD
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

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, Buttons, ExtCtrls, StrUtils, ComCtrls, uTMGTypes,
  ORNet, ORFn, Trpcb, FMErrorU;

procedure SendChannel(const Command: string; const Args: array of string; Reply: TStrings; //kt //codex 11/28/26
  Request: TParamRecord = nil); // Reply includes the status row. //kt //codex 11/28/26
procedure SendSearchCommand(const Command: string); //kt //codex 11/28/26
function SearchCommandStatus(const Command: string): string; //kt //codex 11/28/26
procedure GetSearchReply(const Command: string; Reply: TStrings); //kt //codex 11/28/26
procedure GetSearchPage(const Command: string; Dest: TStrings); //kt //codex 11/28/26
procedure GetAllSubRecordsRPC(SubFileNum, ParentIENS : string; SubRecsList : TStringList; OUT Map : string; Fields : string = ''; Identifier : string = '');
procedure ReminderTest(ReminderIEN, DFNorPtName, AsOfDate : string; DisplayAllTerms : boolean; Result : TStrings);
procedure TaxonomyInquire(IEN : string; Result : TStrings);
function  ExpandFileNumber(var FileNumberOrName : string) : string;
function  GetCurrentUserName : string;
procedure GetUsersList(UsersList : TStringList; HideInactive: boolean);
procedure GetRecordsList(RecordsList : TStringList; FileNum : string);
//kt //codex original --> function  RPCGetRecordInfo(var RPCStringsResult : TStrings; FileNum, IENS : string; CmdName : string='') : boolean;  //RPCBroker owns result
function RPCGetRecordInfo(RPCStringsResult: TStrings; FileNum, IENS: string; CmdName: string = ''): Boolean; //kt //codex 11/27/26
function  DoCloneUser(SourceIENS, New01Field : String) : string;
function  DoCloneRecord(FileNum, SourceIENS, New01Field : String) : string;
function  FieldHelp(CachedHelp, CachedHelpIdx : TStringList; FileNum, IENS, FieldNum, HelpStyle : string) : string;
function  IsWPField(CachedWPField : TStringList; FileNum,FieldNum : string) : boolean;
Procedure GetBlankFileInfo(FileNum : string; BlankList : TStringList);
procedure GetOneRecord(FileNum, IENS : string; Data, BlankFileInfo: TStringList);
procedure GetWPField(FileNum, FieldNum, IENS : string; SL : TStringList);
function  PostWPField(Lines: TStrings; FileNum,FieldNum,IENS : string) : boolean;
//kt //codex original --> function  PostChanges(ChangesList : TStringList) : Boolean;
function PostChanges(ChangesList: TStringList; PostedIENS: TStrings = nil): Boolean; //kt //codex 11/28/26
function  MoveReminderElement(SourceNode, DestNode : TTreeNode) : boolean;
//kt //codex original --> function  SubSetOfFile(FileNum: string; const StartFrom: string; Direction: Integer; Screen : string = ''): TStrings;
procedure SubSetOfFile(FileNum: string; const StartFrom: string; Direction: Integer; Dest: TStrings; Screen: string = ''); //kt //codex 11/27/26
function  Find1Record(FileNum, Value : string; IENS: string = '';Flags: string = '';Indexes: string = '';Screen: string = '') : string;
function  FindRecord(Results: TStringList; FileNum: string;Value: string;IENS: string = '';Fields: string = '';Flags: string = '';Number: string = '*';Indexes: string = '';Screen: string = '';Identifier: string = '') : boolean;
procedure GetRemDialogItemTreeRoots(RemDlgItemIEN : string; Result : TStrings);
function  ReminderDlgCopyTree(SourceIEN, NameSpace, SponsorIEN : string; AcceptList: TStringList) : string;
function  GetReminderDlgChildList(IEN : string; ChildList: TStrings) : boolean;
procedure GetCodeRoutine(RoutineName : string; SL : TStrings);
function GetFunctionFindingArgumentSignature(FunctionName : string) : string;

var
  LastRPCHadError : boolean;

implementation

{uses
  MainU;}

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function CallBrokerAndErrorCheck(var RPCResult : string) : boolean;
//kt //codex original --> //NOTE: the RPC call must be set up prior to call this function.
//kt //codex original --> //Result of this function: true  if all OK, or false if error.
//kt //codex original --> //Also RPCResult is OUT parameter of the RPCBrokerV.Results[0] value
//kt //codex original --> //ALSO LastRPCHadError variable (global scope) is set to error state call.
//kt //codex original --> //Results of RPC Call itself will be in RPCBrokerV
//kt //codex original --> var
//kt //codex original -->   FMErrorForm: TFMErrorForm;
//
//kt //codex original --> begin
//kt //codex original -->   LastRPCHadError := false;
//kt //codex original -->   Result := true;
//kt //codex original -->   RPCBrokerV.Results.Clear;
//kt //codex original -->   CallBroker;
//kt //codex original -->   RPCResult := RPCBrokerV.Results[0];    //returns:  error: -1;  success=1
//kt //codex original -->   RPCBrokerV.Results.Delete(0);
//kt //codex original -->   if piece(RPCResult,'^',1)='-1' then begin
//kt //codex original -->     LastRPCHadError := true;
//kt //codex original -->     Result := false;
//kt //codex original -->     if RPCBrokerV.Results.Count = 0 then RPCBrokerV.Results.Add(RPCResult);
//kt //codex original -->     FMErrorForm:= TFMErrorForm.Create(nil);
//kt //codex original -->     FMErrorForm.Memo.Lines.Assign(RPCBrokerV.Results);
//kt //codex original -->     FMErrorForm.PrepMessage;
//kt //codex original -->     FMErrorForm.ShowModal;
//kt //codex original -->     FMErrorForm.Free;
//kt //codex original -->   end;
//kt //codex original --> end;
//
//kt //codex original --> procedure PrepRPC(FnName : string; StrArgs : Array of string);
//kt //codex original --> var cmd : string;
//kt //codex original -->     i : integer;
//kt //codex original --> begin
//kt //codex original -->   RPCBrokerV.remoteprocedure := 'TMG CHANNEL';
//kt //codex original -->   RPCBrokerV.Param[0].Value := '.X';  // not used
//kt //codex original -->   RPCBrokerV.param[0].ptype := list;
//kt //codex original -->   cmd := FnName;
//kt //codex original -->   for i := 0 to High(StrArgs) do begin
//kt //codex original -->     if cmd <> '' then cmd := cmd + '^';
//kt //codex original -->     cmd := cmd + StrArgs[i];
//
//kt //codex original -->   end;
//kt //codex original -->   RPCBrokerV.Param[0].Mult['"REQUEST"'] := cmd;
//kt //codex original --> end;

procedure SendChannel(const Command: string; const Args: array of string; Reply: TStrings;
  //kt //codex original --> Request: TParamRecord = nil);
  Request: TParamRecord); //kt //codex 11/28/26
//kt //codex added entire procedure 11/27/26
var
  i: Integer;
  RequestText: string;
  OwnsRequest: Boolean;
begin
  OwnsRequest := Request = nil;
  if OwnsRequest then begin
    Request := TParamRecord.Create(nil);
  end;
  try
    Request.PType := list;
    RequestText := Command;
    for i := 0 to High(Args) do begin
      if RequestText <> '' then begin
        RequestText := RequestText + U;
      end;
      RequestText := RequestText + Args[i];
    end;
    Request.Mult['"REQUEST"'] := RequestText;
    tCallV(Reply, 'TMG CHANNEL', [Request]);
  finally
    if OwnsRequest then begin
      Request.Free;
    end;
  end;
end;

function CreateSearchRequest(const Command: string): TParamRecord;
//kt //codex added entire function 11/28/26
begin
  Result := TParamRecord.Create(nil);
  try
    Result.PType := list;
    Result.Value := '.X';
    Result.Mult['"REQUEST"'] := Command;
  except
    Result.Free;
    raise;
  end;
end;

procedure SendSearchCommand(const Command: string);
//kt //codex added entire procedure 11/28/26
var
  Request: TParamRecord;
begin
  Request := CreateSearchRequest(Command);
  try
    CallV('TMG SEARCH CHANNEL', [Request]);
  finally
    Request.Free;
  end;
end;

function SearchCommandStatus(const Command: string): string;
//kt //codex added entire function 11/28/26
var
  Request: TParamRecord;
begin
  Request := CreateSearchRequest(Command);
  try
    Result := sCallV('TMG SEARCH CHANNEL', [Request]);
  finally
    Request.Free;
  end;
end;

procedure GetSearchReply(const Command: string; Reply: TStrings);
//kt //codex added entire procedure 11/28/26
var
  Request: TParamRecord;
begin
  Request := CreateSearchRequest(Command);
  try
    tCallV(Reply, 'TMG SEARCH CHANNEL', [Request]);
  finally
    Request.Free;
  end;
end;

procedure GetSearchPage(const Command: string; Dest: TStrings);
//kt //codex added entire procedure 11/28/26
begin
  GetSearchReply(Command, Dest);
  // Keep the error row in the picker, as other FileMan lookups do.
  if (Dest.Count > 0) and (Piece(Dest[0], U, 1) <> '-1') then begin
    Dest.Delete(0);
  end;
end;

function CallChannel(const Command: string; const Args: array of string; out RPCStatus: string;
  Dest: TStrings = nil; Request: TParamRecord = nil; KeepErrorDetails: Boolean = False): Boolean;
//kt //codex added entire function 11/27/26
var
  Reply: TStringList;
  ErrorForm: TFMErrorForm;
begin
  LastRPCHadError := False;
  Reply := TStringList.Create;
  try
    SendChannel(Command, Args, Reply, Request);
    if Reply.Count = 0 then begin
      RPCStatus := '-1^The server returned no reply for ' + Command + '.';
    end else begin
      RPCStatus := Reply[0];
      Reply.Delete(0);
    end;
    Result := Piece(RPCStatus, U, 1) <> '-1';
    LastRPCHadError := not Result;
    if not Result then begin
      if Reply.Count = 0 then begin
        Reply.Add(RPCStatus);
      end;
      ErrorForm := TFMErrorForm.Create(nil);
      try
        ErrorForm.Memo.Lines.Assign(Reply);
        ErrorForm.PrepMessage;
        ErrorForm.ShowModal;
      finally
        ErrorForm.Free;
      end;
    end;
    if Assigned(Dest) and (Result or KeepErrorDetails) then begin
      Dest.Assign(Reply);
    end;
  finally
    Reply.Free;
  end;
end;

procedure GetAllSubRecordsRPC(SubFileNum, ParentIENS : string;
                              SubRecsList : TStringList;
                              OUT Map : string;
                              Fields : string = '';
                              Identifier : string = '');
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var  RPCResult : string;
//kt //codex original --> begin
//kt //codex original -->   SubRecsList.Clear;
//kt //codex original -->   if Pos('^', Identifier)>0 then begin
//kt //codex original -->     Identifier := StringReplace(Identifier, '^', '%', [rfReplaceAll]);  //This will be converted back in server RPC code.
//kt //codex original -->   end;
//kt //codex original -->   PrepRPC('GET SUB RECS LIST', [SubFileNum, ParentIENS, Fields, Identifier]);
//kt //codex original -->   if CallBrokerAndErrorCheck(RPCResult) then begin
//kt //codex original -->     //kt //codex original --> Map := MidStr(RPCResult, Length('1^Success^')+1, Length(RPCResult));
//kt //codex original -->     Map := Copy(RPCResult, Length('1^Success^')+1, Length(RPCResult)); //kt //codex 8/3/26
//kt //codex original -->     SubRecsList.Assign(RPCBrokerV.Results);
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  RPCStatus: string;
begin
  SubRecsList.Clear;
  if Pos(U, Identifier) > 0 then begin
    // The server restores carets in this argument.
    Identifier := StringReplace(Identifier, U, '%', [rfReplaceAll]);
  end;
  if CallChannel('GET SUB RECS LIST', [SubFileNum, ParentIENS, Fields, Identifier], RPCStatus, SubRecsList) then begin
    Map := Copy(RPCStatus, Length('1^Success^') + 1, Length(RPCStatus));
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure ReminderTest(ReminderIEN, DFNorPtName, AsOfDate : string;
                       DisplayAllTerms : boolean; Result : TStrings);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //ReminderIEN is IEN in file 811.9 (REMINDER DEFINITION)
//kt //codex original --> var RPCResult : string;
//
//kt //codex original --> begin
//kt //codex original -->   Result.Clear;
//kt //codex original -->   PrepRPC('GET REMINDER TEST',[ReminderIEN, DFNorPtName, AsOfDate, TF_TXT[DisplayAllTerms]]);
//kt //codex original -->   if CallBrokerAndErrorCheck(RPCResult) then begin
//kt //codex original -->     Result.Assign(RPCBrokerV.Results);
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  RPCStatus: string;
begin
  Result.Clear;
  CallChannel('GET REMINDER TEST', [ReminderIEN, DFNorPtName, AsOfDate, TF_TXT[DisplayAllTerms]], RPCStatus, Result);
end; //kt //codex 11/27/26 -- end mod --

procedure GetRemDialogItemTreeRoots(RemDlgItemIEN : string; Result : TStrings);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //For a given Reminder dialog item, return list of the root item of
//kt //codex original --> //   any tree that item is a member of.
//kt //codex original --> //Resulting list format:  .Strings[x]='IEN^Name'
//kt //codex original --> var RPCResult : string;
//kt //codex original --> begin
//kt //codex original -->   Result.Clear;
//kt //codex original -->   PrepRPC('GET REMINDER DLG ITEM TREE ROOTS', [RemDlgItemIEN]);
//kt //codex original -->   if CallBrokerAndErrorCheck(RPCResult) then begin
//kt //codex original -->     Result.Assign(RPCBrokerV.Results);
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  RPCStatus: string;
begin
  Result.Clear;
  CallChannel('GET REMINDER DLG ITEM TREE ROOTS', [RemDlgItemIEN], RPCStatus, Result);
end; //kt //codex 11/27/26 -- end mod --


procedure TaxonomyInquire(IEN : string; Result : TStrings);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var RPCResult : string;
//kt //codex original --> begin
//kt //codex original -->   Result.Clear;
//kt //codex original -->   PrepRPC('GET REMINDER TAXONOMY INQUIRE', [IEN]);
//kt //codex original -->   if CallBrokerAndErrorCheck(RPCResult) then begin
//kt //codex original -->     Result.Assign(RPCBrokerV.Results);
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  RPCStatus: string;
begin
  Result.Clear;
  CallChannel('GET REMINDER TAXONOMY INQUIRE', [IEN], RPCStatus, Result);
end; //kt //codex 11/27/26 -- end mod --

function ExpandFileNumber(var FileNumberOrName : string) : string;  //Returns expanded file NAME
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //NOTE: FileNumberOrName is also an OUT parameter.  File NUMBER is returned if no problems.
//kt //codex original --> var RPCResult : string;
//kt //codex original --> begin
//kt //codex original -->   Result := '??'; //default result
//kt //codex original -->   PrepRPC('GET EXPANDED FILENAME', [FileNumberOrName]);
//kt //codex original -->   if CallBrokerAndErrorCheck(RPCResult) then begin
//kt //codex original -->     if RPCBrokerV.Results.Count > 0 then begin
//kt //codex original -->       Result := RPCBrokerV.Results[0];  //This was index 1 before 0 index was deleted above
//kt //codex original -->       FileNumberOrName := piece(Result,'^',2);
//kt //codex original -->       Result := piece(Result,'^',1);
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  RPCStatus: string;
  Reply: TStringList;
begin
  Result := '??';
  Reply := TStringList.Create;
  try
    if CallChannel('GET EXPANDED FILENAME', [FileNumberOrName], RPCStatus, Reply) and (Reply.Count > 0) then begin
      FileNumberOrName := Piece(Reply[0], U, 2);
      Result := Piece(Reply[0], U, 1);
    end;
  finally
    Reply.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --


function GetCurrentUserName : string;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var RPCResult : string;
//kt //codex original --> begin
//kt //codex original -->   PrepRPC('GET CURRENT USER NAME',[]);
//kt //codex original -->   if CallBrokerAndErrorCheck(RPCResult) then begin
//kt //codex original -->     result := piece(RPCResult,'^',3);
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  RPCStatus: string;
begin
  Result := '';
  if CallChannel('GET CURRENT USER NAME', [], RPCStatus) then begin
    Result := Piece(RPCStatus, U, 3);
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure GetUsersList(UsersList : TStringList; HideInactive: boolean);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var  RPCResult : string;
//kt //codex original --> begin
//kt //codex original -->   UsersList.Clear;
//kt //codex original -->   PrepRPC('GET USER LIST', []);
//kt //codex original -->   if CallBrokerAndErrorCheck(RPCResult) then begin
//kt //codex original -->     UsersList.Assign(RPCBrokerV.Results);
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  RPCStatus: string;
begin
  UsersList.Clear;
  CallChannel('GET USER LIST', [], RPCStatus, UsersList);
end; //kt //codex 11/27/26 -- end mod --

procedure GetRecordsList(RecordsList : TStringList; FileNum : string);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //Format of Records list:
//kt //codex original --> //  .01Value^IEN^FileNum
//kt //codex original --> //  .01Value^IEN^FileNum
//kt //codex original --> var  RPCResult : string;
//kt //codex original --> begin
//kt //codex original -->   RecordsList.Clear;
//kt //codex original -->   PrepRPC('GET RECORDS LIST', [FileNum]);
//kt //codex original -->   if CallBrokerAndErrorCheck(RPCResult) then begin
//kt //codex original -->     RecordsList.Assign(RPCBrokerV.Results);
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  RPCStatus: string;
begin
  RecordsList.Clear;
  CallChannel('GET RECORDS LIST', [FileNum], RPCStatus, RecordsList);
end; //kt //codex 11/27/26 -- end mod --


//kt //codex original --> function RPCGetRecordInfo(var RPCStringsResult : TStrings; FileNum, IENS : string; CmdName : string='') : boolean;  //RPCBroker owns result
function RPCGetRecordInfo(RPCStringsResult: TStrings; FileNum, IENS: string; CmdName: string = ''): Boolean; //kt //codex 11/27/26
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var RPCResult : string;
//kt //codex original --> begin
//kt //codex original -->   Result := true;
//kt //codex original -->   if CmdName = '' then CmdName := 'GET ONE RECORD';
//kt //codex original -->   PrepRPC(CmdName, [FileNum, IENS]);
//kt //codex original -->   Result := CallBrokerAndErrorCheck(RPCResult);
//kt //codex original -->   RPCStringsResult := RPCBrokerV.Results;
//kt //codex original -->   //RPCBrokerV passed out in RPCStringsResult
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  RPCStatus: string;
begin
  if CmdName = '' then begin
    CmdName := 'GET ONE RECORD';
  end;
  Result := CallChannel(CmdName, [FileNum, IENS], RPCStatus, RPCStringsResult, nil, True);
end; //kt //codex 11/27/26 -- end mod --


function DoCloneUser(SourceIENS, New01Field : String) : string;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //Returns IENS of new record in FileNum, or '' if error
//kt //codex original --> var  RPCResult : string;
//kt //codex original --> begin
//kt //codex original -->   Result := '';
//kt //codex original -->   PrepRPC('CLONE USER', [SourceIENS, New01Field]);
//kt //codex original -->   if CallBrokerAndErrorCheck(RPCResult) then begin
//kt //codex original -->     result := piece(RPCResult,'^',3);
//kt //codex original -->   end;
//kt //codex original --> end;
// Returns the new record's IENS, or an empty string on error. //kt //codex 11/27/26 -- begin mod --
var
  RPCStatus: string;
begin
  Result := '';
  if CallChannel('CLONE USER', [SourceIENS, New01Field], RPCStatus) then begin
    Result := Piece(RPCStatus, U, 3);
  end;
end; //kt //codex 11/27/26 -- end mod --

function DoCloneRecord(FileNum, SourceIENS, New01Field : String) : string;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //Returns IENS of new record in FileNum, or '' if error
//kt //codex original --> var  RPCResult : string;
//kt //codex original --> begin
//kt //codex original -->   Result := '';
//kt //codex original -->   PrepRPC('CLONE RECORD', [FileNum, SourceIENS, New01Field]);
//kt //codex original -->   if CallBrokerAndErrorCheck(RPCResult) then begin
//kt //codex original -->     result := piece(RPCResult,'^',3);
//kt //codex original -->   end;
//kt //codex original --> end;
// Returns the new record's IENS, or an empty string on error. //kt //codex 11/27/26 -- begin mod --
var
  RPCStatus: string;
begin
  Result := '';
  if CallChannel('CLONE RECORD', [FileNum, SourceIENS, New01Field], RPCStatus) then begin
    Result := Piece(RPCStatus, U, 3);
  end;
end; //kt //codex 11/27/26 -- end mod --

function FieldHelp(CachedHelp, CachedHelpIdx : TStringList; FileNum, IENS, FieldNum, HelpStyle : string) : string;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original -->    RPCResult: string;
//kt //codex original -->    SrchStr : string;
//kt //codex original -->    Idx : integer;
//kt //codex original --> begin
//kt //codex original -->   Result := '';
//kt //codex original -->   SrchStr := FileNum + '^' + FieldNum + '^' + HelpStyle + '^' + IENS;
//kt //codex original -->   Idx := CachedHelpIdx.IndexOf(SrchStr);
//kt //codex original -->   if Idx = -1 then begin
//kt //codex original -->     PrepRPC('GET HELP MSG', [SrchStr]);
//kt //codex original -->     if CallBrokerAndErrorCheck(RPCResult) then begin
//kt //codex original -->       if RPCBrokerV.Results.Count > 0 then begin
//kt //codex original -->         if RPCBrokerV.Results.Strings[RPCBrokerV.Results.Count-1]='' then begin
//kt //codex original -->           RPCBrokerV.Results.Delete(RPCBrokerV.Results.Count-1);
//kt //codex original -->         end;
//kt //codex original -->       end;
//kt //codex original -->       result := RPCBrokerV.Results.Text;
//kt //codex original -->       if result = '' then result := ' ';
//kt //codex original -->       //Maybe later replace text with "Enter F1 for more help."
//kt //codex original -->       Result := ReplaceText(Result,'Enter ''??'' for more help.','');
//kt //codex original -->       //kt //codex original --> while Result[Length(Result)] in [#10,#13] do begin
//kt //codex original -->       while CharInSet(Result[Length(Result)], [#10,#13]) do begin //kt //codex 8/30/26
//kt //codex original -->         Result := LeftStr(Result,Length(Result)-1);
//kt //codex original -->       end;
//kt //codex original -->       Idx := CachedHelp.Add(result);
//kt //codex original -->       CachedHelpIdx.AddObject(SrchStr,Pointer(Idx));  //Store index here to help stored in CachedHelp
//kt //codex original -->     end;
//kt //codex original -->   end else begin
//kt //codex original -->     Idx := Integer(CachedHelpIdx.Objects[Idx]);
//kt //codex original -->     if (Idx >= 0) and (Idx < CachedHelp.Count) then begin
//kt //codex original -->       result := CachedHelp.Strings[Idx];
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  RPCStatus, SrchStr: string;
  Idx: Integer;
  Reply: TStringList;
begin
  Result := '';
  SrchStr := FileNum + U + FieldNum + U + HelpStyle + U + IENS;
  Idx := CachedHelpIdx.IndexOf(SrchStr);
  if Idx = -1 then begin
    Reply := TStringList.Create;
    try
      if CallChannel('GET HELP MSG', [SrchStr], RPCStatus, Reply) then begin
        if Reply.Count > 0 then begin
          if Reply[Reply.Count - 1] = '' then begin
            Reply.Delete(Reply.Count - 1);
          end;
        end;
        Result := Reply.Text;
        if Result = '' then begin
          Result := ' ';
        end;
        Result := ReplaceText(Result, 'Enter ''??'' for more help.', '');
        while (Length(Result) > 0) and CharInSet(Result[Length(Result)], [#10, #13]) do begin
          SetLength(Result, Length(Result) - 1);
        end;
        Idx := CachedHelp.Add(Result);
        CachedHelpIdx.AddObject(SrchStr, Pointer(Idx));
      end;
    finally
      Reply.Free;
    end;
  end else begin
    Idx := Integer(CachedHelpIdx.Objects[Idx]);
    if (Idx >= 0) and (Idx < CachedHelp.Count) then begin
      Result := CachedHelp[Idx];
    end;
  end;
end; //kt //codex 11/27/26 -- end mod --

Procedure GetBlankFileInfo(FileNum : string; BlankList : TStringList);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var   RPCResult: string;
//kt //codex original --> //Returned format for BlankList is:
//kt //codex original --> //FileNum^^FieldNum^^FieldName^More DDInfo
//kt //codex original --> //FileNum^^FieldNum^^FieldName^More DDInfo
//kt //codex original --> begin
//kt //codex original -->   PrepRPC('GET EMPTY ENTRY', [FileNum]);
//kt //codex original -->   if CallBrokerAndErrorCheck(RPCResult) then begin
//kt //codex original -->     BlankList.Assign(RPCBrokerV.Results);
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  RPCStatus: string;
begin
  CallChannel('GET EMPTY ENTRY', [FileNum], RPCStatus, BlankList);
end; //kt //codex 11/27/26 -- end mod --

function IsWPField(CachedWPField : TStringList; FileNum,FieldNum : string) : boolean;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var RPCResult : string;
//kt //codex original -->     SrchStr : string;
//kt //codex original -->     Idx: integer;
//kt //codex original --> begin
//kt //codex original -->   SrchStr := FileNum + '^' +  FieldNum + '^';
//kt //codex original -->   Idx := CachedWPField.IndexOf(SrchStr + 'YES');
//kt //codex original -->   if Idx > -1 then begin Result := true; exit; end;
//kt //codex original -->   Idx := CachedWPField.IndexOf(SrchStr + 'NO');
//kt //codex original -->   if Idx > -1 then begin Result := false; exit; end;
//
//kt //codex original -->   result := false;
//kt //codex original -->   PrepRPC('IS WP FIELD', [FileNum, FieldNum]);
//kt //codex original -->   if CallBrokerAndErrorCheck(RPCResult) then begin
//kt //codex original -->     RPCResult := piece(RPCResult,'^',3);
//kt //codex original -->     result := (RPCResult = 'YES');
//kt //codex original -->     CachedWPField.Add(SrchStr + RPCResult);
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  RPCStatus, SrchStr, FieldType: string;
begin
  SrchStr := FileNum + U + FieldNum + U;
  if CachedWPField.IndexOf(SrchStr + 'YES') > -1 then begin
    Exit(True);
  end;
  if CachedWPField.IndexOf(SrchStr + 'NO') > -1 then begin
    Exit(False);
  end;

  Result := False;
  if CallChannel('IS WP FIELD', [FileNum, FieldNum], RPCStatus) then begin
    FieldType := Piece(RPCStatus, U, 3);
    Result := FieldType = 'YES';
    CachedWPField.Add(SrchStr + FieldType);
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure GetOneRecord(FileNum, IENS : string; Data, BlankFileInfo: TStringList);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //Data is an OUT parameter.
//
//kt //codex original --> var RPCResult : string;
//kt //codex original -->     i : integer;
//kt //codex original -->     oneEntry : string;
//kt //codex original --> begin
//kt //codex original -->   Data.Clear;
//kt //codex original -->   if (IENS='') then exit;
//kt //codex original -->   if Pos('+',IENS)=0 then begin //don't ask server to load +1 records.
//kt //codex original -->     PrepRPC('GET ONE RECORD', [FileNum, IENS]);
//kt //codex original -->     if CallBrokerAndErrorCheck(RPCResult) then begin
//kt //codex original -->       Data.Assign(RPCBrokerV.Results);
//kt //codex original -->     end;
//kt //codex original -->   end else begin
//kt //codex original -->     //Data.Add('1^Success');  //to keep same as call to server
//kt //codex original -->     if BlankFileInfo.Count = 0 then begin
//kt //codex original -->       //Format is: FileNum^^FieldNum^^DDInfo...
//kt //codex original -->       GetBlankFileInfo(FileNum,BlankFileInfo);
//kt //codex original -->     end;
//kt //codex original -->     for i := 0 to BlankFileInfo.Count-1 do begin
//kt //codex original -->       oneEntry := BlankFileInfo.Strings[i];
//kt //codex original -->       SetPiece(oneEntry,'^',2,IENS);
//kt //codex original -->       Data.Add(oneEntry);
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  RPCStatus, Entry: string;
  i: Integer;
begin
  Data.Clear;
  if IENS = '' then begin
    Exit;
  end;
  if Pos('+', IENS) = 0 then begin
    CallChannel('GET ONE RECORD', [FileNum, IENS], RPCStatus, Data);
  end else begin
    if BlankFileInfo.Count = 0 then begin
      GetBlankFileInfo(FileNum, BlankFileInfo);
    end;
    for i := 0 to BlankFileInfo.Count - 1 do begin
      Entry := BlankFileInfo[i];
      SetPiece(Entry, U, 2, IENS);
      Data.Add(Entry);
    end;
  end;
end; //kt //codex 11/27/26 -- end mod --


procedure GetWPField(FileNum, FieldNum, IENS : string; SL : TStringList);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var   RPCResult: string;
//kt //codex original -->       lastLine : string;
//kt //codex original --> begin
//kt //codex original -->   SL.Clear;
//kt //codex original -->   RPCBrokerV.Results.Clear;
//kt //codex original -->   if (FileNum <> '') and (FieldNum <> '') and (IENS <> '') then begin
//kt //codex original -->     PrepRPC('GET ONE WP FIELD', [FileNum, FieldNum, IENS]);
//kt //codex original -->     if CallBrokerAndErrorCheck(RPCResult) then begin
//kt //codex original -->       SL.Assign(RPCBrokerV.Results);
//kt //codex original -->       if SL.Count > 0 then begin
//kt //codex original -->         lastLine := SL.Strings[SL.Count-1];
//kt //codex original -->         //I can't figure out where these are coming from...
//kt //codex original -->         if (lastLine='WORD-PROCESSING') or (lastLine = 'POINTER')
//kt //codex original -->         or (lastLine='FREE TEXT') then begin
//kt //codex original -->           SL.Delete(SL.Count-1);
//kt //codex original -->         end;
//kt //codex original -->       end;
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  RPCStatus, LastLine: string;
begin
  SL.Clear;
  if (FileNum = '') or (FieldNum = '') or (IENS = '') then begin
    Exit;
  end;
  if CallChannel('GET ONE WP FIELD', [FileNum, FieldNum, IENS], RPCStatus, SL) and (SL.Count > 0) then begin
    LastLine := SL[SL.Count - 1];
    if (LastLine = 'WORD-PROCESSING') or (LastLine = 'POINTER') or (LastLine = 'FREE TEXT') then begin
      SL.Delete(SL.Count - 1);
    end;
  end;
end; //kt //codex 11/27/26 -- end mod --


function PostWPField(Lines: TStrings; FileNum,FieldNum,IENS : string) : boolean;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //Returns true if successful.
//kt //codex original --> var   RPCResult: string;
//kt //codex original -->       i : integer;
//kt //codex original --> begin
//kt //codex original -->   Result := false; //default to failure.
//kt //codex original -->   RPCBrokerV.Results.Clear;
//kt //codex original -->   if (FileNum <> '') and (FieldNum <> '') and (IENS <> '') then begin
//kt //codex original -->     PrepRPC('POST WP FIELD', [FileNum, FieldNum, IENS]);
//kt //codex original -->     if Lines.Count > 0 then begin
//kt //codex original -->       for i := 0 to Lines.Count-1 do begin
//kt //codex original -->         RPCBrokerV.Param[0].Mult['"' + IntToStr(i+1) + '"'] := Lines.Strings[i];
//kt //codex original -->       end;
//kt //codex original -->     end else begin
//kt //codex original -->       RPCBrokerV.Param[0].Mult['"1"'] := '';
//kt //codex original -->     end;
//kt //codex original -->     Result := CallBrokerAndErrorCheck(RPCResult)
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  RPCStatus: string;
  Request: TParamRecord;
  i: Integer;
begin
  Result := False;
  if (FileNum = '') or (FieldNum = '') or (IENS = '') then begin
    Exit;
  end;
  Request := TParamRecord.Create(nil);
  try
    if Lines.Count > 0 then begin
      for i := 0 to Lines.Count - 1 do begin
        Request.Mult['"' + IntToStr(i + 1) + '"'] := Lines[i];
      end;
    end else begin
      Request.Mult['"1"'] := '';
    end;
    Result := CallChannel('POST WP FIELD', [FileNum, FieldNum, IENS], RPCStatus, nil, Request);
  finally
    Request.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex original --> function PostChanges(ChangesList : TStringList) : Boolean;
function PostChanges(ChangesList: TStringList; PostedIENS: TStrings): Boolean; //kt //codex 11/28/26
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //ChangesList Format:  .Strings[x]=FileNum^IENS^FieldNum^FieldName^newValue^oldValue
//kt //codex original --> //Result: TRUE if no errors
//
//kt //codex original --> var  RPCResult : string;
//kt //codex original -->      i : integer;
//kt //codex original --> begin
//kt //codex original -->   PrepRPC('POST DATA', []);
//kt //codex original -->   RPCBrokerV.Param[0].Mult.Sorted := false;
//kt //codex original -->   for i := 0 to ChangesList.Count-1 do begin
//kt //codex original -->     // FileNum^IENS^FieldNum^FieldName^newValue^oldValue
//kt //codex original -->     RPCBrokerV.Param[0].Mult[IntToStr(i)] := ChangesList.Strings[i];
//kt //codex original -->   end;
//kt //codex original -->   Result := CallBrokerAndErrorCheck(RPCResult);
//kt //codex original --> end;
// Each row contains FileNum^IENS^FieldNum^FieldName^newValue^oldValue. //kt //codex 11/27/26 -- begin mod --
var
  RPCStatus: string;
  Request: TParamRecord;
  i: Integer;
begin
  if Assigned(PostedIENS) then begin //kt //codex 11/28/26
    PostedIENS.Clear; //kt //codex 11/28/26
  end; //kt //codex 11/28/26
  Request := TParamRecord.Create(nil);
  try
    Request.Mult.Sorted := False;
    for i := 0 to ChangesList.Count - 1 do begin
      Request.Mult[IntToStr(i)] := ChangesList[i];
    end;
    //kt //codex original --> Result := CallChannel('POST DATA', [], RPCStatus, nil, Request);
    Result := CallChannel('POST DATA', [], RPCStatus, PostedIENS, Request); //kt //codex 11/28/26
  finally
    Request.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --


function MoveReminderElement(SourceNode, DestNode : TTreeNode) : boolean;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //Returns TRUE if no error
//kt //codex original --> var  RPCResult : string;
//kt //codex original -->      SrcIEN,DestIEN,ParentIEN : String;
//kt //codex original -->      SeqNum : string;
//kt //codex original --> begin
//kt //codex original -->   SrcIEN := IntToStr(Integer(SourceNode.Data));
//kt //codex original -->   DestIEN := IntToStr(Integer(DestNode.Data));
//kt //codex original -->   ParentIEN := IntToStr(Integer(SourceNode.Parent.Data));
//kt //codex original -->   SeqNum := ''; //Later determine new sequence number...
//kt //codex original -->   PrepRPC('REMINDER DIALOG MOVE ELEMENT', [SrcIEN, ParentIEN, DestIEN, SeqNum]);
//kt //codex original -->   Result := CallBrokerAndErrorCheck(RPCResult);
//kt //codex original -->   if Result then begin
//kt //codex original -->     SourceNode.MoveTo(DestNode, naAddChild);  //**FINISH** change TNodeAttachMode to match Sequence
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  RPCStatus, SrcIEN, DestIEN, ParentIEN, SeqNum: string;
begin
  SrcIEN := IntToStr(Integer(SourceNode.Data));
  DestIEN := IntToStr(Integer(DestNode.Data));
  ParentIEN := IntToStr(Integer(SourceNode.Parent.Data));
  SeqNum := ''; //Later determine new sequence number...
  Result := CallChannel('REMINDER DIALOG MOVE ELEMENT', [SrcIEN, ParentIEN, DestIEN, SeqNum], RPCStatus);
  if Result then begin
    SourceNode.MoveTo(DestNode, naAddChild); // Adjust attach mode when a sequence number is supplied.
  end;
end; //kt //codex 11/27/26 -- end mod --


//kt //codex original --> function SubSetOfFile(FileNum: string; const StartFrom: string;
//kt //codex original -->                       Direction: Integer; Screen : string = ''): TStrings;
procedure SubSetOfFile(FileNum: string; const StartFrom: string; Direction: Integer; Dest: TStrings; Screen: string = ''); //kt //codex 11/27/26
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> { returns a pointer to a list of file entries (for use in a long list box) -
//kt //codex original -->   The return value is a pointer to RPCBrokerV.Results, so the data must
//kt //codex original -->   be used BEFORE the next broker call! }
//kt //codex original --> var
//kt //codex original -->   RPCResult : string;
//kt //codex original --> begin
//kt //codex original -->   PrepRPC('FILE ENTRY SUBSET', [FileNum, StartFrom, IntToStr(Direction), '', '', Screen]);
//kt //codex original -->   CallBroker; //RPCBrokerV.Call;
//kt //codex original -->   RPCResult := RPCBrokerV.Results[0];    //returns:  error: -1;  success=1
//kt //codex original -->   if piece(RPCResult,'^',1)='-1' then begin
//kt //codex original -->    // handle error...
//kt //codex original -->   end else begin
//kt //codex original -->     RPCBrokerV.Results.Delete(0);
//kt //codex original -->     if RPCBrokerV.Results.Count=0 then begin
//kt //codex original -->       //RPCBrokerV.Results.Add('0^<NO DATA>');
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  SendChannel('FILE ENTRY SUBSET', [FileNum, StartFrom, IntToStr(Direction), '', '', Screen], Dest);
  // Keep the lookup's inline error row and avoid a modal dialog during paging.
  if (Dest.Count > 0) and (Piece(Dest[0], U, 1) <> '-1') then begin
    Dest.Delete(0);
  end;
end; //kt //codex 11/27/26 -- end mod --


function Find1Record(FileNum, Value : string;
                     IENS    : string = '';
                     Flags   : string = '';
                     Indexes : string = '';
                     Screen  : string = ''    ) : string;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //Wrapper for $$FIND1^DIC.  See Fileman documentation regarding use of inputs.
//kt //codex original --> //Note: Indexes MUST be delimited with ";", not "^"
//kt //codex original --> //      Screen can not contain "^"
//kt //codex original --> //Returns found IEN, or 0 if none
//kt //codex original --> var   RPCResult: string;
//kt //codex original -->       //i : integer;
//kt //codex original --> begin
//kt //codex original -->   Result := '0'; //default to failure.
//kt //codex original -->   PrepRPC('FIND ONE RECORD', [FileNum, IENS, Value, Flags, Indexes, Screen]);
//kt //codex original -->   if CallBrokerAndErrorCheck(RPCResult) then begin
//kt //codex original -->     Result := piece(RPCResult, '^',2);
//kt //codex original -->     if Result = '' then Result := '0';
//kt //codex original -->   end;
//kt //codex original --> end;
// Returns the found IEN, or '0' if there is no match. //kt //codex 11/27/26 -- begin mod --
var
  RPCStatus: string;
begin
  Result := '0';
  if CallChannel('FIND ONE RECORD', [FileNum, IENS, Value, Flags, Indexes, Screen], RPCStatus) then begin
    Result := Piece(RPCStatus, U, 2);
    if Result = '' then begin
      Result := '0';
    end;
  end;
end; //kt //codex 11/27/26 -- end mod --

function FindRecord(Results    : TStringList;
                    FileNum    : string;
                    Value      : string;
                    IENS       : string = '';
                    Fields     : string = '';
                    Flags      : string = '';
                    Number     : string = '*';
                    Indexes    : string = '';
                    Screen     : string = '';
                    Identifier : string = ''   ) : boolean;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //Wrapper for FIND^DIC.  See Fileman documentation regarding use of inputs.
//kt //codex original --> //Note: Indexes MUST be delimited with ";", not "^"
//kt //codex original --> //      Screen can not contain "^"
//kt //codex original --> //Returns: true if successfule, or false if error.
//kt //codex original --> //NOTE: Fills Results list from RPCBrokerV.Results
//kt //codex original --> var   RPCResult: string;
//kt //codex original -->       //i : integer;
//kt //codex original --> begin
//kt //codex original -->   Result := false;  //default
//kt //codex original -->   if not assigned(Results) then exit;
//kt //codex original -->   PrepRPC('FIND RECORDS', [FileNum, IENS, Value, Flags, Indexes, Screen]);
//kt //codex original -->   Result := CallBrokerAndErrorCheck(RPCResult);
//kt //codex original -->   Results.Assign(RPCBrokerV.Results);
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  RPCStatus: string;
begin
  Result := False;
  if not Assigned(Results) then begin
    Exit;
  end;
  Result := CallChannel('FIND RECORDS', [FileNum, IENS, Value, Flags, Indexes, Screen], RPCStatus, Results, nil, True);
end; //kt //codex 11/27/26 -- end mod --


function ReminderDlgCopyTree(SourceIEN, NameSpace, SponsorIEN : string; AcceptList: TStringList) : string;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //IEN = IEN in 801.41
//kt //codex original --> //Namespace = e.g. 'ZZ', or 'TMG'  Namespace for copied record(s)
//kt //codex original --> //AcceptList (Optional) -- List of child names or namespaces to NOT copy.
//kt //codex original --> //Result is IEN^NewName of newly copied record or '' if problem
//
//kt //codex original --> var RPCResult : string;
//kt //codex original -->     i : integer;
//kt //codex original -->     AcceptListStr : string;
//kt //codex original --> begin
//kt //codex original -->   Result := '';
//kt //codex original -->   if (SourceIEN='') then exit;
//kt //codex original -->   AcceptListStr := '';
//kt //codex original -->   if assigned(AcceptList) then for i := 0 to AcceptList.Count - 1 do begin
//kt //codex original -->     AcceptListStr := AcceptListStr + AcceptList.Strings[i]+';';
//kt //codex original -->   end;
//kt //codex original -->   PrepRPC('REMINDER DIALOG COPY TREE', [SourceIEN, NameSpace, SponsorIEN, AcceptListStr]);
//kt //codex original -->   //PrepRPC('REMINDER DIALOG COPY TREE', [SourceIEN, NameSpace, AcceptListStr]);
//kt //codex original -->   if CallBrokerAndErrorCheck(RPCResult) then begin
//kt //codex original -->     Result := pieces(RPCResult,'^',3,4);
//kt //codex original -->   end;
//kt //codex original --> end;
// Returns IEN^NewName or an empty string on error. //kt //codex 11/27/26 -- begin mod --
var
  RPCStatus, AcceptListStr: string;
  i: Integer;
begin
  Result := '';
  if SourceIEN = '' then begin
    Exit;
  end;
  AcceptListStr := '';
  if Assigned(AcceptList) then begin
    for i := 0 to AcceptList.Count - 1 do begin
      AcceptListStr := AcceptListStr + AcceptList[i] + ';';
    end;
  end;
  if CallChannel('REMINDER DIALOG COPY TREE', [SourceIEN, NameSpace, SponsorIEN, AcceptListStr], RPCStatus) then begin
    Result := Pieces(RPCStatus, U, 3, 4);
  end;
end; //kt //codex 11/27/26 -- end mod --


function GetReminderDlgChildList(IEN : string; ChildList: TStrings) : boolean;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //IEN = IEN in 801.41
//kt //codex original --> //ChildList -- List to load children into.
//kt //codex original --> //Result : True if OK, or false if problem.
//kt //codex original --> var RPCResult : string;
//kt //codex original --> begin
//kt //codex original -->   Result := false;
//kt //codex original -->   if not assigned(ChildList) then exit;
//kt //codex original -->   ChildList.Clear;
//kt //codex original -->   if (IEN='') then exit;
//kt //codex original -->   PrepRPC('GET REMINDER DLG CHILD LIST', [IEN]);
//kt //codex original -->   Result := CallBrokerAndErrorCheck(RPCResult);
//kt //codex original -->   if Result then begin
//kt //codex original -->     ChildList.Assign(RPCBrokerV.Results);
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  RPCStatus: string;
begin
  Result := False;
  if not Assigned(ChildList) then begin
    Exit;
  end;
  ChildList.Clear;
  if IEN = '' then begin
    Exit;
  end;
  Result := CallChannel('GET REMINDER DLG CHILD LIST', [IEN], RPCStatus, ChildList);
end; //kt //codex 11/27/26 -- end mod --

procedure GetCodeRoutine(RoutineName : string; SL : TStrings);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var   RPCResult: string;
//kt //codex original --> begin
//kt //codex original -->   SL.Clear;
//kt //codex original -->   RPCBrokerV.Results.Clear;
//kt //codex original -->   PrepRPC('GET CODE ROUTINE', [RoutineName]);
//kt //codex original -->   if CallBrokerAndErrorCheck(RPCResult) then begin
//kt //codex original -->     SL.Assign(RPCBrokerV.Results);
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  RPCStatus: string;
begin
  SL.Clear;
  CallChannel('GET CODE ROUTINE', [RoutineName], RPCStatus, SL);
end; //kt //codex 11/27/26 -- end mod --

function GetFunctionFindingArgumentSignature(FunctionName : string) : string;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> //Result:  X^X^X^X^X ....  or '' if not found / problem
//kt //codex original --> //   'X' is code for argument types:  F=Finding, N=Number, S=String
//kt //codex original --> //Note: Some functions (MAXDATE, MINDATE etc) will return a result with
//kt //codex original --> //      99 pieces, because 1-99 args are allowed
//kt //codex original --> var   RPCResult: string;
//kt //codex original --> begin
//kt //codex original -->   Result := '';
//kt //codex original -->   RPCBrokerV.Results.Clear;
//kt //codex original -->   PrepRPC('GET FUNC FINDING ARG SIGNATURE', [FunctionName]);
//kt //codex original -->   if CallBrokerAndErrorCheck(RPCResult) then begin
//kt //codex original -->     if RPCBrokerV.Results.Count>0 then begin
//kt //codex original -->       Result := RPCBrokerV.Results.Strings[0];
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original --> end;
// The returned pieces identify argument types (F=Finding, N=Number, S=String). //kt //codex 11/27/26 -- begin mod --
var
  RPCStatus: string;
  Reply: TStringList;
begin
  Result := '';
  Reply := TStringList.Create;
  try
    if CallChannel('GET FUNC FINDING ARG SIGNATURE', [FunctionName], RPCStatus, Reply) and (Reply.Count > 0) then begin
      Result := Reply[0];
    end;
  finally
    Reply.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

end.
