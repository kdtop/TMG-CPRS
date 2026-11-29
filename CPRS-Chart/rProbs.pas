unit rProbs;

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

uses SysUtils, Classes, ORNet, ORFn, uCore;

//kt //codex original --> function AddSave(PatientInfo: string; ProviderID: int64; ptVAMC: string;
//kt //codex original -->            ProbFile: TStringList; SearchString: String): TStrings ;
procedure AddSave(Dest: TStrings; PatientInfo: string; ProviderID: int64; ptVAMC: string;
           ProbFile: TStringList; SearchString: String); //kt //codex 11/27/26
//kt //codex original --> function AuditHistory(ProblemIFN: string): TStrings ;
procedure AuditHistory(Dest: TStrings; ProblemIFN: string); //kt //codex 11/27/26
//kt //codex original --> function ClinicFilterList(LocList: TStringList): TStrings ;
procedure ClinicFilterList(Dest: TStrings; LocList: TStringList); //kt //codex 11/27/26
//kt //codex original --> function ClinicSearch(DummyArg:string): TStrings ;
procedure ClinicSearch(Dest: TStrings; DummyArg:string); //kt //codex 11/27/26
//kt //codex original --> function ProblemDelete(ProblemIFN: string; ProviderID: int64; ptVAMC, Comment: string): TStrings ;
procedure ProblemDelete(Dest: TStrings; ProblemIFN: string; ProviderID: int64; ptVAMC, Comment: string); //kt //codex 11/27/26
{function ProblemDetail}
//kt //codex original --> function EditLoad(ProblemIFN: string; ProviderID: int64; ptVAMC: string): TStrings ;
procedure EditLoad(Dest: TStrings; ProblemIFN: string; ProviderID: int64; ptVAMC: string); //kt //codex 11/27/26
//kt //codex original --> function EditSave(ProblemIFN: string; ProviderID: int64; ptVAMC, PrimUser: string;
//kt //codex original -->            ProbFile: TStringList; SearchString: String): TStrings ;
procedure EditSave(Dest: TStrings; ProblemIFN: string; ProviderID: int64; ptVAMC, PrimUser: string;
           ProbFile: TStringList; SearchString: String); //kt //codex 11/27/26
//kt //codex original --> function InitPt(const PatientDFN: string): TStrings ;  //*DFN*
procedure InitPt(Dest: TStrings; const PatientDFN: string); //kt //codex 11/27/26
//kt //codex original --> function InitUser(ProviderID: int64): TStrings ;
procedure InitUser(Dest: TStrings; ProviderID: int64); //kt //codex 11/27/26
//kt //codex original --> function PatientProviders(const PatientDFN: string): TStrings ;  //*DFN*
procedure PatientProviders(Dest: TStrings; const PatientDFN: string); //kt //codex 11/27/26
//kt //codex original --> function OldProblemLexiconSearch(SearchFor: string; Matches: integer; ADate: TFMDateTime = 0): TStrings ;
procedure OldProblemLexiconSearch(Dest: TStrings; SearchFor: string; Matches: integer; ADate: TFMDateTime = 0); //kt //codex 11/27/26
//kt //codex original --> function ProblemList(const PatientDFN: string; Status:string; ADate: TFMDateTime): TStrings ;  //*DFN*
procedure ProblemList(Dest: TStrings; const PatientDFN: string; Status:string; ADate: TFMDateTime); //kt //codex 11/27/26
//kt //codex original --> function ProblemLexiconSearch(SearchFor: string; ADate: TFMDateTime = 0; Extend: Boolean = False): TStrings ;
procedure ProblemLexiconSearch(Dest: TStrings; SearchFor: string; ADate: TFMDateTime = 0; Extend: Boolean = False); //kt //codex 11/27/26
function ProblemNTRTBulletin(term: String; ProviderID: String; PatientID: String; comment: String): String;
//kt //codex original --> function ProviderFilterList(ProvList: TStringList): TStrings ;
procedure ProviderFilterList(Dest: TStrings; ProvList: TStringList); //kt //codex 11/27/26
//kt //codex original --> function ProviderList(Flag:string; Number:integer; From,Part: string): TStrings ;
procedure ProviderList(Dest: TStrings; Flag:string; Number:integer; From,Part: string); //kt //codex 11/27/26
//kt //codex original --> function ProblemReplace(ProblemIFN: string): TStrings ;
procedure ProblemReplace(Dest: TStrings; ProblemIFN: string); //kt //codex 11/27/26
//kt //codex original --> function ServiceFilterList(LocList: TStringList): TStrings ;
procedure ServiceFilterList(Dest: TStrings; LocList: TStringList); //kt //codex 11/27/26
//kt //codex original --> function ServiceSearch(const StartFrom: string; Direction: Integer; All: boolean = FALSE): TStrings;
procedure ServiceSearch(Dest: TStrings; const StartFrom: string; Direction: Integer; All: boolean = FALSE); //kt //codex 11/27/26
//kt //codex original --> function ProblemUpdate(AltProbFile: TStringList): TStrings ;
procedure ProblemUpdate(Dest: TStrings; AltProbFile: TStringList); //kt //codex 11/27/26
//kt //codex original --> function UserProblemCategories(Provider: int64; Location: integer): TStrings ;
procedure UserProblemCategories(Dest: TStrings; Provider: int64; Location: integer); //kt //codex 11/27/26
//kt //codex original --> function UserProblemList(CategoryIEN: string): TStrings ;
procedure UserProblemList(Dest: TStrings; CategoryIEN: string); //kt //codex 11/27/26
//kt //codex original --> function ProblemVerify(ProblemIFN: string): TStrings ;
procedure ProblemVerify(Dest: TStrings; ProblemIFN: string); //kt //codex 11/27/26
//kt //codex original --> function GetProblemComments(ProblemIFN: string): TStrings;
procedure GetProblemComments(Dest: TStrings; ProblemIFN: string); //kt //codex 11/27/26
procedure SaveViewPreferences(ViewPref: string);
function CheckForDuplicateProblem(TermIEN, TermText: string): string;

implementation

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function AddSave(PatientInfo: string; ProviderID: int64; ptVAMC: string;
//kt //codex original -->            ProbFile: TStringList; SearchString: String): TStrings ;
//kt //codex original --> begin
//kt //codex original -->    CallV('ORQQPL ADD SAVE',[PatientInfo, ProviderID, ptVAMC, ProbFile, SearchString]);
//kt //codex original -->    Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure AddSave(Dest: TStrings; PatientInfo: string; ProviderID: int64; ptVAMC: string;
           ProbFile: TStringList; SearchString: String); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQPL ADD SAVE',[PatientInfo, ProviderID, ptVAMC, ProbFile, SearchString]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function AuditHistory(ProblemIFN: string): TStrings ;
//kt //codex original --> begin
//kt //codex original -->    CallV('ORQQPL AUDIT HIST',[ProblemIFN]);
//kt //codex original -->    Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure AuditHistory(Dest: TStrings; ProblemIFN: string); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQPL AUDIT HIST',[ProblemIFN]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ClinicFilterList(LocList: TStringList): TStrings ;
//kt //codex original --> begin
//kt //codex original -->    CallV('ORQQPL CLIN FILTER LIST',[LocList]);
//kt //codex original -->    MixedCaseList(RPCBrokerV.Results) ;
//kt //codex original -->    Result := RPCBrokerV.Results;
//kt //codex original --> end ;
procedure ClinicFilterList(Dest: TStrings; LocList: TStringList); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORQQPL CLIN FILTER LIST',[LocList]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ClinicSearch(DummyArg:string): TStrings ;
//kt //codex original --> begin
//kt //codex original -->    CallV('ORQQPL CLIN SRCH',[DummyArg]);
//kt //codex original -->    Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure ClinicSearch(Dest: TStrings; DummyArg:string); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQPL CLIN SRCH',[DummyArg]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ProblemDelete(ProblemIFN: string; ProviderID: int64; ptVAMC, Comment: string): TStrings ;
//kt //codex original --> begin
//kt //codex original -->    CallV('ORQQPL DELETE',[ProblemIFN, ProviderID, ptVAMC, Comment]);
//kt //codex original -->    Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure ProblemDelete(Dest: TStrings; ProblemIFN: string; ProviderID: int64; ptVAMC, Comment: string); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQPL DELETE',[ProblemIFN, ProviderID, ptVAMC, Comment]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function EditLoad(ProblemIFN: string; ProviderID: int64; ptVAMC: string): TStrings ;
//kt //codex original --> //kt NOTE: With patching of my system, it appears that the parameters ProviderID and ptVAMC has been REMOVED
//kt //codex original --> //         Because server code (as of 4/26/2019) only accepts 1 parameters (beyone return parameter), not 3.
//kt //codex original --> //         So will removed ProviderID and ptVAMC
//kt //codex original --> begin
//kt //codex original -->    //kt CallV('ORQQPL EDIT LOAD',[ProblemIFN, ProviderID, ptVAMC]);
//kt //codex original -->    CallV('ORQQPL EDIT LOAD',[ProblemIFN]);  //kt mod  2/19/23
//kt //codex original -->    Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure EditLoad(Dest: TStrings; ProblemIFN: string; ProviderID: int64; ptVAMC: string); //kt //codex 11/27/26 -- begin mod --
//kt NOTE: With patching of my system, it appears that the parameters ProviderID and ptVAMC has been REMOVED
//         Because server code (as of 4/26/2019) only accepts 1 parameters (beyone return parameter), not 3.
//         So will removed ProviderID and ptVAMC
begin
   //kt CallV('ORQQPL EDIT LOAD',[ProblemIFN, ProviderID, ptVAMC]);
  tCallV(Dest, 'ORQQPL EDIT LOAD',[ProblemIFN]);  //kt mod  2/19/23
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function EditSave(ProblemIFN: string; ProviderID: int64; ptVAMC, PrimUser: string;
//kt //codex original -->            ProbFile: TStringList; SearchString: String): TStrings ;
//kt //codex original --> begin
//kt //codex original -->    CallV('ORQQPL EDIT SAVE',[ProblemIFN, ProviderID, ptVAMC, PrimUser, ProbFile, SearchString]);
//kt //codex original -->    Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure EditSave(Dest: TStrings; ProblemIFN: string; ProviderID: int64; ptVAMC, PrimUser: string;
           ProbFile: TStringList; SearchString: String); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQPL EDIT SAVE',[ProblemIFN, ProviderID, ptVAMC, PrimUser, ProbFile, SearchString]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function InitPt(const PatientDFN: string): TStrings ;  //*DFN*
//kt //codex original --> begin
//kt //codex original -->    CallV('ORQQPL INIT PT',[PatientDFN]);
//kt //codex original -->    Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure InitPt(Dest: TStrings; const PatientDFN: string); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQPL INIT PT',[PatientDFN]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function InitUser(ProviderID: int64): TStrings ;
//kt //codex original --> begin
//kt //codex original -->    CallV('ORQQPL INIT USER',[ProviderID]);
//kt //codex original -->    Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure InitUser(Dest: TStrings; ProviderID: int64); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQPL INIT USER',[ProviderID]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function PatientProviders(const PatientDFN: string): TStrings ;  //*DFN*
//kt //codex original --> begin
//kt //codex original -->    CallV('ORQPT PATIENT TEAM PROVIDERS',[PatientDFN]);
//kt //codex original -->    Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure PatientProviders(Dest: TStrings; const PatientDFN: string); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQPT PATIENT TEAM PROVIDERS',[PatientDFN]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ProblemLexiconSearch(SearchFor: string; ADate: TFMDateTime = 0; Extend: Boolean = False): TStrings ;
//kt //codex original --> var
//kt //codex original -->   View: String;
//kt //codex original --> begin
//kt //codex original -->   if Extend then
//kt //codex original -->     View := 'CLF'
//kt //codex original -->   else
//kt //codex original -->     View := 'PLS';
//kt //codex original -->   CallV('ORQQPL4 LEX',[SearchFor, VIEW, ADate, True]);
//kt //codex original -->   Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure ProblemLexiconSearch(Dest: TStrings; SearchFor: string; ADate: TFMDateTime = 0; Extend: Boolean = False); //kt //codex 11/27/26 -- begin mod --
var
  View: String;
begin
  if Extend then begin
    View := 'CLF';
  end else begin
    View := 'PLS';
  end;
  tCallV(Dest, 'ORQQPL4 LEX',[SearchFor, VIEW, ADate, True]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function OldProblemLexiconSearch(SearchFor: string; Matches: integer; ADate: TFMDateTime = 0): TStrings ;
//kt //codex original --> //kt documentation.  returns list of: <IEN757.01>^<.01Name>^<ICD Code>^<ICD IEN (in 80)>^<Coding System name>
//kt //codex original --> const
//kt //codex original -->   VIEW = '';
//kt //codex original --> begin
//kt //codex original -->    CallV('ORQQPL PROBLEM LEX SEARCH',[SearchFor, Matches, VIEW, ADate]);
//kt //codex original -->    Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure OldProblemLexiconSearch(Dest: TStrings; SearchFor: string; Matches: integer; ADate: TFMDateTime = 0); //kt //codex 11/27/26 -- begin mod --
//kt documentation.  returns list of: <IEN757.01>^<.01Name>^<ICD Code>^<ICD IEN (in 80)>^<Coding System name>
const
  VIEW = '';
begin
  tCallV(Dest, 'ORQQPL PROBLEM LEX SEARCH',[SearchFor, Matches, VIEW, ADate]);
end; //kt //codex 11/27/26 -- end mod --

function ProblemNTRTBulletin(term: String; ProviderID: String; PatientID: String; comment: String): String;
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORQQPL PROBLEM NTRT BULLETIN', [term, ProviderID, PatientID, comment]);
  //kt //codex original -->   result := RPCBrokerV.Results[0];
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORQQPL PROBLEM NTRT BULLETIN', [term, ProviderID, PatientID, comment]);
    result := BrokerResults[0];
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end ;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ProblemList(const PatientDFN: string; Status:string; ADate: TFMDateTime): TStrings ;  //*DFN*
//kt //codex original --> begin
//kt //codex original -->    CallV('ORQQPL PROBLEM LIST',[PatientDFN, Status, ADate]);
//kt //codex original -->    Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure ProblemList(Dest: TStrings; const PatientDFN: string; Status:string; ADate: TFMDateTime); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQPL PROBLEM LIST',[PatientDFN, Status, ADate]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ProviderFilterList(ProvList: TStringList): TStrings ;
//kt //codex original --> begin
//kt //codex original -->    CallV('ORQQPL PROV FILTER LIST',[ProvList]);
//kt //codex original -->    Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure ProviderFilterList(Dest: TStrings; ProvList: TStringList); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQPL PROV FILTER LIST',[ProvList]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ProviderList(Flag:string; Number:integer; From,Part: string): TStrings ;
//kt //codex original --> begin
//kt //codex original -->    CallV('ORQQPL PROVIDER LIST',[Flag,Number,From,Part]);
//kt //codex original -->    Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure ProviderList(Dest: TStrings; Flag:string; Number:integer; From,Part: string); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQPL PROVIDER LIST',[Flag,Number,From,Part]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ProblemReplace(ProblemIFN: string): TStrings ;
//kt //codex original --> begin
//kt //codex original -->    CallV('ORQQPL REPLACE',[ProblemIFN]);
//kt //codex original -->    Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure ProblemReplace(Dest: TStrings; ProblemIFN: string); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQPL REPLACE',[ProblemIFN]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ServiceFilterList(LocList: TStringList): TStrings ;
//kt //codex original --> begin
//kt //codex original -->    CallV('ORQQPL SERV FILTER LIST',[LocList]);
//kt //codex original -->    MixedCaseList(RPCBrokerV.Results) ;
//kt //codex original -->    Result := RPCBrokerV.Results;
//kt //codex original --> end ;
procedure ServiceFilterList(Dest: TStrings; LocList: TStringList); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORQQPL SERV FILTER LIST',[LocList]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ServiceSearch(const StartFrom: string; Direction: Integer; All: boolean = FALSE): TStrings;
//kt //codex original --> begin
//kt //codex original -->    CallV('ORQQPL SRVC SRCH',[StartFrom, Direction, BoolChar[All]]);
//kt //codex original -->    MixedCaseList(RPCBrokerV.Results) ;
//kt //codex original -->    Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure ServiceSearch(Dest: TStrings; const StartFrom: string; Direction: Integer; All: boolean = FALSE); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORQQPL SRVC SRCH',[StartFrom, Direction, BoolChar[All]]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ProblemUpdate(AltProbFile: TStringList): TStrings ;
//kt //codex original --> begin
//kt //codex original -->    CallV('ORQQPL UPDATE',[AltProbFile]);
//kt //codex original -->    Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure ProblemUpdate(Dest: TStrings; AltProbFile: TStringList); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQPL UPDATE',[AltProbFile]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ProblemVerify(ProblemIFN: string): TStrings ;
//kt //codex original --> begin
//kt //codex original -->    CallV('ORQQPL VERIFY',[ProblemIFN]);
//kt //codex original -->    Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure ProblemVerify(Dest: TStrings; ProblemIFN: string); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQPL VERIFY',[ProblemIFN]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function UserProblemCategories(Provider: int64; Location: integer): TStrings ;
//kt //codex original --> begin
//kt //codex original -->    CallV('ORQQPL USER PROB CATS',[Provider, Location]);
//kt //codex original -->    Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure UserProblemCategories(Dest: TStrings; Provider: int64; Location: integer); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQPL USER PROB CATS',[Provider, Location]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function UserProblemList(CategoryIEN: string): TStrings ;
//kt //codex original --> begin
//kt //codex original -->    CallV('ORQQPL USER PROB LIST',[CategoryIEN]);
//kt //codex original -->    Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure UserProblemList(Dest: TStrings; CategoryIEN: string); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQPL USER PROB LIST',[CategoryIEN]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function GetProblemComments(ProblemIFN: string): TStrings;
//kt //codex original --> begin
//kt //codex original -->    CallV('ORQQPL PROB COMMENTS',[ProblemIFN]);
//kt //codex original -->    Result := RPCBrokerV.Results ;
//kt //codex original --> end;
procedure GetProblemComments(Dest: TStrings; ProblemIFN: string); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORQQPL PROB COMMENTS',[ProblemIFN]);
end; //kt //codex 11/27/26 -- end mod --

procedure SaveViewPreferences(ViewPref: string);
begin
  CallV('ORQQPL SAVEVIEW',[ViewPref]);
end;

function CheckForDuplicateProblem(TermIEN, TermText: string): string;
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORQQPL CHECK DUP',[Patient.DFN, TermIEN, TermText]);
  //kt //codex original -->   Result := RPCBrokerV.Results[0];
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORQQPL CHECK DUP',[Patient.DFN, TermIEN, TermText]);
    Result := BrokerResults[0];
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

end.
