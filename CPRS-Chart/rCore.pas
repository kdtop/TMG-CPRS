unit rCore;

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

uses SysUtils, Classes, Forms, ORNet, ORFn, ORClasses
     ,Graphics  //kt  10/23/14
     ;

{ record types used to return data from the RPC's.  Generally, the delimited strings returned
  by the RPC are mapped into the records defined below. }

const
  UC_UNKNOWN   = 0;                               // user class unknown
  UC_CLERK     = 1;                               // user class clerk
  UC_NURSE     = 2;                               // user class nurse
  UC_PHYSICIAN = 3;                               // user class physician

type
  TUserInfo = record                              // record for ORWU USERINFO
    DUZ: Int64;
    Name: string;
    UserClass: Integer;
    CanSignOrders: Boolean;
    IsProvider: Boolean;
    OrderRole: Integer;
    NoOrdering: Boolean;
    DTIME: Integer;
    CountDown: Integer;
    EnableVerify: Boolean;
    NotifyAppsWM: Boolean;
    PtMsgHang: Integer;
    Domain: string;
    Service: Integer;
    AutoSave: Integer;
    InitialTab: Integer;
    UseLastTab: Boolean;
    WebAccess: Boolean;
    IsRPL: string;
    RPLList: string;
    HasCorTabs: Boolean;
    HasRptTab: Boolean;
    IsReportsOnly: Boolean;
    ToolsRptEdit: Boolean;
    DisableHold: Boolean;
    GECStatusCheck: Boolean;
    StationNumber: string;
    IsProductionAccount: boolean;
  end;

  TPtIDInfo = record                              // record for ORWPT IDINFO
    Name: string;
    SSN: string;
    DOB: string;
    Age: string;
    Sex: string;
    SCSts: string;
    Vet: string;
    Location: string;
    RoomBed: string;
    //ADD VWPT BELOW FOR HRN  //kt 9/11 ported
    HRN : string;
    AltHRN :string;
    DueColor: TColor;  //kt 10/23/14
    DueHint: string;  //kt 10/23/14
  end;

  TPtSelect = record                              // record for ORWPT SELECT
    Name: string;
    ICN: string;
    SSN: string;
    DOB: TFMDateTime;
    Age: Integer;
    Sex: Char;
    LocationIEN: Integer;
    Location: string;
    WardService: string;
    RoomBed: string;
    SpecialtyIEN: Integer;
    SpecialtySvc: string;
    CWAD: string;
    Restricted: Boolean;
    AdmitTime: TFMDateTime;
    ServiceConnected: Boolean;
    SCPercent: Integer;
    PrimaryTeam: string;
    PrimaryProvider: string;
    MHTC: string;
    Attending: string;
    Associate: string;
    //ADD VWPT BELOW FOR HRN AltHRN  //kt 9/11
    HRN : string;
    AltHRN : string;
    InProvider: string;
    NickName: string;   //TMG added 8/29/22
  end;

  TEncounterText = record                         // record for ORWPT ENCTITL
    LocationName: string;
    LocationAbbr: string;
    RoomBed: string;
    ProviderName: string;
  end;

{ Date/Time functions - right now these make server calls to use server time}

function FMToday: TFMDateTime;
function FMNow: TFMDateTime;
function MakeRelativeDateTime(FMDateTime: TFMDateTime): string;
function StrToFMDateTime(const AString: string): TFMDateTime;
function ValidDateTimeStr(const AString, Flags: string): TFMDateTime;
procedure ListDateRangeClinic(Dest: TStrings);

{ General calls }

function ExternalName(IEN: Int64; FileNumber: Double): string;
function PersonHasKey(APerson: Int64; const AKey: string): Boolean;
function GlobalRefForFile(const FileID: string): string;
//kt //codex original --> function SubsetOfGeneric(const StartFrom: string; Direction: Integer; const GlobalRef: string): TStrings;
procedure SubsetOfGeneric(const StartFrom: string; Direction: Integer; const GlobalRef: string; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function SubsetOfDevices(const StartFrom: string; Direction: Integer): TStrings;
procedure SubsetOfDevices(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function SubSetOfPersons(const StartFrom: string; Direction: Integer): TStrings;
procedure SubSetOfPersons(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function SubSetOfActiveAndInactivePersons(const StartFrom: string; Direction: Integer): TStrings;
procedure SubSetOfActiveAndInactivePersons(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26
function GetDefaultPrinter(DUZ: Int64; Location: integer): string;

{ User specific calls }

function GetUserInfo: TUserInfo;
function GetUserParam(const AParamName: string): string;
procedure GetUserListParam(Dest: TStrings; const AParamName: string);
function HasSecurityKey(const KeyName: string): Boolean;
function HasMenuOptionAccess(const OptionName: string): Boolean;
function ValidESCode(const ACode: string): Boolean;

{ Notifications calls }

procedure LoadNotifications(Dest: TStrings);
procedure DeleteAlert(XQAID: string);
procedure DeleteAlertForUser(XQAID: string);
function  GetXQAData(XQAID: string): string;
function  GetTIUAlertInfo(XQAID: string): string;
procedure UpdateUnsignedOrderAlerts(PatientDFN: string);
function UnsignedOrderAlertFollowup(XQAID: string): string;
procedure UpdateExpiringMedAlerts(PatientDFN: string);
procedure UpdateExpiringFlaggedOIAlerts(PatientDFN: string; FollowUp: integer);
procedure AutoUnflagAlertedOrders(PatientDFN, XQAID: string);
procedure UpdateUnverifiedMedAlerts(PatientDFN: string);
procedure UpdateUnverifiedOrderAlerts(PatientDFN: string);
//kt //codex original --> function GetNotificationFollowUpText(PatientDFN: string; Notification: integer; XQADATA: string): TStrings;
procedure GetNotificationFollowUpText(PatientDFN: string; Notification: integer; XQADATA: string; Dest: TStrings); //kt //codex 11/27/26
procedure ForwardAlert(XQAID: string; Recip: string; FWDtype: string; Comment: string);
procedure RenewAlert(XQAID: string);
function GetSortMethod: string;
procedure SetSortMethod(Sort: string; Direction: string);
procedure UpdateIndOrderAlerts();

{ Patient List calls }

function DfltPtList: string;
function DfltPtListSrc: Char;
procedure SavePtListDflt(const x: string);
procedure ListSpecialtyAll(Dest: TStrings);
procedure ListTeamAll(Dest: TStrings);
procedure ListWardAll(Dest: TStrings);
procedure ListProviderTop(Dest: TStrings);
//kt //codex original --> function SubSetOfProviders(const StartFrom: string; Direction: Integer): TStrings;
procedure SubSetOfProviders(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function SubSetOfCosigners(const StartFrom: string; Direction: Integer; Date: TFMDateTime;
//kt //codex original -->   ATitle: integer; ADocType: integer): TStrings;
procedure SubSetOfCosigners(const StartFrom: string; Direction: Integer; Date: TFMDateTime; ATitle, ADocType: Integer; Dest: TStrings); //kt //codex 11/27/26
procedure ListClinicTop(Dest: TStrings);
procedure SubSetOfTMGProviders(Dest: TStrings);  //ELH ADDED
//kt //codex original --> function SubSetOfClinics(const StartFrom: string; Direction: Integer): TStrings;
procedure SubSetOfClinics(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26
function GetDfltSort: string;
procedure ResetDfltSort;
procedure ListPtByDflt(Dest: TStrings);
procedure ListPtByProvider(Dest: TStrings; ProviderIEN: Int64);
procedure ListPtByTeam(Dest: TStrings; TeamIEN: Integer);
procedure ListPtByAppt(Dest: TStrings; Provider:integer; FirstDt, LastDt: string); //TFMDateTime);   //elh added
procedure ListPtBySpecialty(Dest: TStrings; SpecialtyIEN: Integer);
procedure ListPtByClinic(Dest: TStrings; ClinicIEN: Integer; FirstDt, LastDt: string);
procedure ListPtByWard(Dest: TStrings; WardIEN: Integer);
procedure ListPtByLast5(Dest: TStrings; const Last5: string);
procedure ListPtByRPLLast5(Dest: TStrings; const Last5: string);
procedure ListPtByFullSSN(Dest: TStrings; const FullSSN: string);
procedure ListPtByRPLFullSSN(Dest: TStrings; const FullSSN: string);
procedure ListPtTop(Dest: TStrings);
procedure ListPtByHx (Dest: Tstrings; Mode : Int64; FirstDt, LastDt: string);  //kt added 11/11/13
//ORIGINAL LINE function SubSetOfPatients(const StartFrom: string; Direction: Integer): TStrings;
//kt //codex original --> function SubSetOfPatients(const StartFrom: string; Direction: Integer; IgnoreInactivePats:String='0'): TStrings;
procedure SubSetOfPatients(const StartFrom: string; Direction: Integer; Dest: TStrings; IgnoreInactivePats: string = '0'); //kt //codex 11/27/26
function DfltDateRangeClinic: string;
function MakeRPLPtList(RPLList: string): string;
//kt //codex original --> function ReadRPLPtList(RPLJobNumber: string; const StartFrom: string; Direction: Integer) : TStrings;
procedure ReadRPLPtList(RPLJobNumber: string; const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26
procedure KillRPLPtList(RPLJobNumber: string);

// VWPT ADDITIONS FOR ENHANCED PATIENT LOOKUP
procedure ListPtByOther (Dest: Tstrings; const othertext: string ;caption :string);//:string; radbutton:Tobject);
procedure ListPtByTimson (Dest: Tstrings; const othertext: string);
//end VWPT

{ Patient specific calls }

function CalcAge(BirthDate, DeathDate: TFMDateTime): Integer;
procedure CheckSensitiveRecordAccess(const DFN: string; var AccessStatus: Integer;
  var MessageText: string);
procedure CheckRemotePatient(var Dest: string; Patient, ASite: string; var AccessStatus: Integer);
procedure CurrentLocationForPatient(const DFN: string; var ALocation: Integer; var AName: string; var ASvc: string);
function DateOfDeath(const DFN: string): TFMDateTime;
function GetPtIDInfo(const DFN: string): TPtIDInfo;
function HasLegacyData(const DFN: string; var AMsg: string): Boolean;
function LogSensitiveRecordAccess(const DFN: string): Boolean;
function MeansTestRequired(const DFN: string; var AMsg: string): Boolean;
function RestrictedPtRec(const DFN: string): Boolean;
procedure SelectPatient(const DFN: string; var PtSelect: TPtSelect);
function SimilarRecordsFound(const DFN: string; var AMsg: string): Boolean;
function GetDFNFromICN(AnICN: string): string;
function GetPatientDueInfo(DueInfo: TStringList; DFN: string; var ToolText: string; DefaultColor:TColor = clInfoBK):TColor;  //kt 10/23/14

{ Encounter specific calls }

function GetEncounterText(const DFN: string; Location: integer; Provider: Int64): TEncounterText;  //*DFN*
function GetActiveICDVersion(ADate: TFMDateTime = 0): String;
function GetICD10ImplementationDate: TFMDateTime;
procedure ListApptAll(Dest: TStrings; const DFN: string; From: TFMDateTime = 0;
                                                         Thru: TFMDateTime = 0);
procedure ListAdmitAll(Dest: TStrings; const DFN: string);
procedure ListVisitsAll(Dest: TStrings; const DFN: string; From: TFMDateTime = 0;
                                                         Thru: TFMDateTime = 0);   //TMG  5/26/22
procedure ListSequelApptsAll(Dest: TStrings; const DFN: string; From: TFMDateTime = 0;
                                                         Thru: TFMDateTime = 0);   //TMG  5/26/22
//kt //codex original --> function SubSetOfLocations(const StartFrom: string; Direction: Integer): TStrings;
procedure SubSetOfLocations(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function SubSetOfNewLocs(const StartFrom: string; Direction: Integer): TStrings;
procedure SubSetOfNewLocs(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function SubSetOfInpatientLocations(const StartFrom: string; Direction: Integer): TStrings;
procedure SubSetOfInpatientLocations(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function SubSetOfProvWithClass(const StartFrom: string; Direction: Integer; DateTime: string): TStrings;
procedure SubSetOfProvWithClass(const StartFrom: string; Direction: Integer; DateTime: string; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function SubSetOfUsersWithClass(const StartFrom: string; Direction: Integer; DateTime: string): TStrings;
procedure SubSetOfUsersWithClass(const StartFrom: string; Direction: Integer; DateTime: string; Dest: TStrings); //kt //codex 11/27/26

{ Remote Data Access calls }
function HasRemoteData(const DFN: string; var ALocations: TStringList): Boolean;
function CheckHL7TCPLink: Boolean;
function GetVistaWebAddress(value: string): string;

implementation

uses
  Hash, uCore, ShlObj, Windows
  , StrUtils, uTMGUtil, uTMGOptions  //kt 1015
  ;

var
  uPtListDfltSort: string = '';                  // Current user's patient selection list default sort order.

{ private calls }

function FormatSSN(const x: string): string;
{ places the dashes in a social security number }
//vwpt code 4/17/0  see below

  //end vwpt
begin
  //agp wv begin change  //kt changed slightly
  if hidePtSSN = true then begin
    Result := x;
    exit;
  end;
  //agp wv end change
  //kt 9/11 -- Start Mod ----
  Result := AnsiReplaceStr(x,'-','');  //kt 6/9/10 -- fix when SSN passed from server with imbedded dashes
  if Length(Result) = 8 then begin
    Result := Copy(Result,1,3) + '-' + Copy(Result,4,2) + '-' + Copy(Result,6,Length(Result))
  end;
  //kt 9/11 -- End Mod ----
  { //kt original block below
//vwpt code to prevent extra dashes 4/17/07
  Result := x;
  ///take out for i := 1 to Length(x) do if (x[i] in ['-'..'-']) then Exit;
  //end vwpt
  if Length(x) > 8
    then Result := Copy(x,1,3) + '-' + Copy(x,4,2) + '-' + Copy(x,6,Length(x))
    else Result := x;
  }
end;

function IsSSN(const x: string): Boolean;
var
  i: Integer;
begin
  Result := False;
  if (Length(x) < 9) or (Length(x) > 10) then Exit;
  for i := 1 to 9 do if not CharInSet(x[i], ['0'..'9']) then Exit;
  Result := True;
end;

function IsFMDate(const x: string): Boolean;
var
  i: Integer;
begin
  Result := False;
  if Length(x) <> 7 then Exit;
  for i := 1 to 7 do if not CharInSet(x[i], ['0'..'9']) then Exit;
  Result := True;
end;

{ Date/Time functions - not in ORFn because they make server calls to use server time}

function FMToday: TFMDateTime;
{ return the current date in Fileman format }
begin
  Result := Int(FMNow);
end;

function FMNow: TFMDateTime;
{ return the current date/time in Fileman format }
//kt //codex original --> var
//kt //codex original -->   x: string;
begin
  //kt //codex original -->   x := sCallV('ORWU DT', ['NOW']);
  //kt //codex original -->   Result := StrToFloatDef(x, 0.0);
  Result := BrokerFMNow; //kt //codex 12/6/26
end;

function MakeRelativeDateTime(FMDateTime: TFMDateTime): string;
var
  Offset: Integer;
  h,n,s,l: Word;
  ADateTime: TDateTime;
  ATime: string;
begin
  Result := '';
  if FMDateTime <= 0 then Exit;
  ADateTime := FMDateTimeToDateTime(FMDateTime);
  Offset := Trunc(Int(ADateTime) - Int(FMDateTimeToDateTime(FMToday)));
  if Offset < 0 then Result := 'T' + IntToStr(Offset)
  else if Offset = 0 then Result := 'T'
  else Result := 'T+' + IntToStr(Offset);
  DecodeTime(ADateTime, h, n, s, l);
  ATime := Format('@%.2d:%.2d', [h, n]);
  if ATime <> '@00:00' then Result := Result + ATime;
end;

function StrToFMDateTime(const AString: string): TFMDateTime;
{ use %DT the validate and convert a string to Fileman format (accepts T, T-1, NOW, etc.) }
var
  x: string;
begin
  //kt //codex 12/6/26 -- begin mod --
  if BrokerConnected and SameText(Trim(AString), 'NOW') then begin
    Exit(BrokerFMNow);
  end;
  //kt //codex 12/6/26 -- end mod --
  x := sCallV('ORWU DT', [AString]);
  Result := StrToFloat(x);
end;

function ValidDateTimeStr(const AString, Flags: string): TFMDateTime;
{ use %DT to validate & convert a string to Fileman format, accepts %DT flags }
begin
  Result := StrToFloat(sCallV('ORWU VALDT', [AString, Flags]));
end;

procedure ListDateRangeClinic(Dest: TStrings);
{ returns date ranges for displaying clinic appointments in patient lookup }
begin
  //kt //codex original --> CallV('ORWPT CLINRNG', [nil]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORWPT CLINRNG', [nil]); //kt //codex 11/27/26
end;

function DfltDateRangeClinic;
{ returns current default date range settings for displaying clinic appointments in patient lookup }
begin
  Result := sCallV('ORQPT DEFAULT CLINIC DATE RANG', [nil]);
end;

{ General calls }

function ExternalName(IEN: Int64; FileNumber: Double): string;
{ returns the external name of the IEN within a file }
begin
  Result := sCallV('ORWU EXTNAME', [IEN, FileNumber]);
end;

function PersonHasKey(APerson: Int64; const AKey: string): Boolean;
begin
  Result := sCallV('ORWU NPHASKEY', [APerson, AKey]) = '1';
end;

function GlobalRefForFile(const FileID: string): string;
begin
  Result := sCallV('ORWU GBLREF', [FileID]);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubsetOfGeneric(const StartFrom: string; Direction: Integer; const GlobalRef: string): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWU GENERIC', [StartFrom, Direction, GlobalRef]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure SubsetOfGeneric(const StartFrom: string; Direction: Integer; const GlobalRef: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWU GENERIC', [StartFrom, Direction, GlobalRef]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubsetOfDevices(const StartFrom: string; Direction: Integer): TStrings;
//kt //codex original --> { returns a pointer to a list of devices (for use in a long list box) -  The return value is
//kt //codex original -->   a pointer to RPCBrokerV.Results, so the data must be used BEFORE the next broker call! }
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWU DEVICE', [StartFrom, Direction]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure SubsetOfDevices(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWU DEVICE', [StartFrom, Direction]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubSetOfPersons(const StartFrom: string; Direction: Integer): TStrings;
//kt //codex original --> { returns a pointer to a list of persons (for use in a long list box) -  The return value is
//kt //codex original -->   a pointer to RPCBrokerV.Results, so the data must be used BEFORE the next broker call! }
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWU NEWPERS', [StartFrom, Direction]);
//kt //codex original --> //  MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure SubSetOfPersons(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWU NEWPERS', [StartFrom, Direction]);
end; //kt //codex 11/27/26 -- end mod --

{ User specific calls }

function GetUserInfo: TUserInfo;
{ returns a record of user information,
  Pieces: DUZ^NAME^USRCLS^CANSIGN^ISPROVIDER^ORDERROLE^NOORDER^DTIME^CNTDN^VERORD^NOTIFYAPPS^
          MSGHANG^DOMAIN^SERVICE^AUTOSAVE^INITTAB^LASTTAB^WEBACCESS^ALLOWHOLD^ISRPL^RPLLIST^
          CORTABS^RPTTAB^STATION#^GECStatus^Production account?}
var
  x: string;
begin
  x := sCallV('ORWU USERINFO', [nil]);
  with Result do
  begin
    DUZ := StrToInt64Def(Piece(x, U, 1), 0);
    Name := Piece(x, U, 2);
    UserClass := StrToIntDef(Piece(x, U, 3), 0);
    CanSignOrders := Piece(x, U, 4) = '1';
    IsProvider := Piece(x, U, 5) = '1';
    OrderRole := StrToIntDef(Piece(x, U, 6), 0);
    NoOrdering := Piece(x, U, 7) = '1';
    DTIME := StrToIntDef(Piece(x, U, 8), 300);
    CountDown := StrToIntDef(Piece(x, U, 9), 10);
    EnableVerify := Piece(x, U, 10) = '1';
    NotifyAppsWM := Piece(x, U, 11) = '1';
    PtMsgHang := StrToIntDef(Piece(x, U, 12), 5);
    Domain := Piece(x, U, 13);
    Service := StrToIntDef(Piece(x, U, 14), 0);
    AutoSave := StrToIntDef(Piece(x, U, 15), 180);
    InitialTab := StrToIntDef(Piece(x, U, 16), 1);
    UseLastTab := Piece(x, U, 17) = '1';
    WebAccess := Piece(x, U, 18) <> '1';
    DisableHold := Piece(x, U, 19) = '1';
    IsRPL := Piece(x, U, 20);
    RPLList := Piece(x, U, 21);
    HasCorTabs := Piece(x, U, 22) = '1';
    HasRptTab := Piece(x, U, 23) = '1';
    StationNumber := Piece(x, U, 24);
    GECStatusCheck := Piece(x, U, 25) = '1';
    IsProductionAccount := Piece(x, U, 26) = '1';
    IsReportsOnly := false;
    if ((HasRptTab) and (not HasCorTabs)) then
      IsReportsOnly := true;
    // Remove next if and nested if should an "override" later be provided for RPL users,etc.:
    if HasCorTabs then
      if (IsRPL = '1') then
        begin
          //TMG commented following line on 9/10/18
          //IsRPL := '0'; // Hard set for now.
          IsReportsOnly := false;
        end;
    // Following hard set to TRUE per VHA mgt decision:
    ToolsRptEdit := true;
     //    x := GetUserParam('ORWT TOOLS RPT SETTINGS OFF');
     //    if x = '1' then
    //      ToolsRptEdit := false;
  end;
end;

function GetUserParam(const AParamName: string): string;
begin
  Result := sCallV('ORWU PARAM', [AParamName]);
end;

procedure GetUserListParam(Dest: TStrings; const AParamName: string);
var
  tmplst: TStringList;
begin
  tmplst := TStringList.Create;
  try
    tCallV(tmplst, 'ORWU PARAMS', [AParamName]);
    FastAssign(tmplst, Dest);
  finally
    tmplst.Free;
  end;
end;

function HasSecurityKey(const KeyName: string): Boolean;
{ returns true if the currently logged in user has a given security key }
var
  x: string;
begin
  Result := False;
  x := sCallV('ORWU HASKEY', [KeyName]);
  if x = '1' then Result := True;
end;

function HasMenuOptionAccess(const OptionName: string): Boolean;
begin
  Result := (sCallV('ORWU HAS OPTION ACCESS', [OptionName]) = '1');
end;

function ValidESCode(const ACode: string): Boolean;
{ returns true if the electronic signature code in ACode is valid }
begin
  Result := sCallV('ORWU VALIDSIG', [Encrypt(ACode)]) = '1';
end;

{ Notifications Calls }

procedure LoadNotifications(Dest: TStrings);
var
  tmplst: TStringList;
begin
  tmplst := TStringList.Create;
  try
    //UpdateUnsignedOrderAlerts(Patient.DFN);      //moved to AFTER signature and DC actions
    tCallV(tmplst, 'ORWORB FASTUSER', [nil]);
    FastAssign(tmplst, Dest);
  finally
    tmplst.Free;
  end;
end;

procedure UpdateUnsignedOrderAlerts(PatientDFN: string);
begin
  CallV('ORWORB KILL UNSIG ORDERS ALERT',[PatientDFN]);
end;

function UnsignedOrderAlertFollowup(XQAID: string): string;
begin
  Result := sCallV('ORWORB UNSIG ORDERS FOLLOWUP',[XQAID]);
end;

procedure UpdateIndOrderAlerts();
begin
  if Notifications.IndOrderDisplay then
  begin
    Notifications.IndOrderDisplay := False;
    Notifications.Delete;
  end;
end;

procedure UpdateExpiringMedAlerts(PatientDFN: string);
begin
  CallV('ORWORB KILL EXPIR MED ALERT',[PatientDFN]);
end;

procedure UpdateExpiringFlaggedOIAlerts(PatientDFN: string; FollowUp: integer);
begin
  CallV('ORWORB KILL EXPIR OI ALERT',[PatientDFN, FollowUp]);
end;

procedure UpdateUnverifiedMedAlerts(PatientDFN: string);
begin
  CallV('ORWORB KILL UNVER MEDS ALERT',[PatientDFN]);
end;

procedure UpdateUnverifiedOrderAlerts(PatientDFN: string);
begin
  CallV('ORWORB KILL UNVER ORDERS ALERT',[PatientDFN]);
end;

procedure AutoUnflagAlertedOrders(PatientDFN, XQAID: string);
begin
  CallV('ORWORB AUTOUNFLAG ORDERS',[PatientDFN, XQAID]);
end;

procedure DeleteAlert(XQAID: string);
//deletes an alert
begin
  CallV('ORB DELETE ALERT',[XQAID]);
end;

procedure DeleteAlertForUser(XQAID: string);
//deletes an alert
begin
  CallV('ORB DELETE ALERT',[XQAID, True]);
end;

procedure ForwardAlert(XQAID: string; Recip: string; FWDtype: string; Comment: string);
// Forwards an alert with comment to Recip[ient]
begin
   CallV('ORB FORWARD ALERT', [XQAID, Recip, FWDtype, Comment]);
end;

procedure RenewAlert(XQAID: string);
// Restores/renews an alert
begin
   CallV('ORB RENEW ALERT', [XQAID]);
end;

function GetSortMethod: string;
// Returns alert sort method
begin
  Result := sCallV('ORWORB GETSORT',[nil]);
end;

procedure SetSortMethod(Sort: string; Direction: string);
// Sets alert sort method for user
begin
   CallV('ORWORB SETSORT', [Sort, Direction]);
end;

function GetXQAData(XQAID: string): string;
// Returns data associated with an alert
begin
  Result := sCallV('ORWORB GETDATA',[XQAID]);
end;

function  GetTIUAlertInfo(XQAID: string): string;
// Returns DFN and document type associated with a TIU alert
begin
  Result := sCallV('TIU GET ALERT INFO',[XQAID]);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function GetNotificationFollowUpText(PatientDFN: string; Notification: integer; XQADATA: string): TStrings;
//kt //codex original --> // Returns follow-up text for an alert
//kt //codex original --> begin
//kt //codex original -->    CallV('ORWORB TEXT FOLLOWUP', [PatientDFN, Notification, XQADATA]);
//kt //codex original -->    Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure GetNotificationFollowUpText(PatientDFN: string; Notification: integer; XQADATA: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWORB TEXT FOLLOWUP', [PatientDFN, Notification, XQADATA]);
end; //kt //codex 11/27/26 -- end mod --

{ Patient List Calls }

function DfltPtList: string;
{ returns the name of the current user's default patient list, null if none is defined
  Pieces: Ptr to Source File^Source Name^Source Type }
begin
  Result := sCallV('ORQPT DEFAULT LIST SOURCE', [nil]);
  if Length(Result) > 0 then Result := Pieces(Result, U, 2, 3);
end;

function DfltPtListSrc: Char;
begin
  Result := CharAt(sCallV('ORWPT DFLTSRC', [nil]), 1);
end;

procedure SavePtListDflt(const x: string);
begin
  CallV('ORWPT SAVDFLT', [x]);
end;

procedure ListSpecialtyAll(Dest: TStrings);
{ lists all treating specialties: IEN^Treating Specialty Name }
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('ORQPT SPECIALTIES', [nil]);
  //kt //codex original --> MixedCaseList(RPCBrokerV.Results);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORQPT SPECIALTIES', [nil]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListTeamAll(Dest: TStrings);
{ lists all patient care teams: IEN^Team Name }
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('ORQPT TEAMS', [nil]);
  //kt //codex original --> MixedCaseList(RPCBrokerV.Results);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORQPT TEAMS', [nil]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListWardAll(Dest: TStrings);
{ lists all active inpatient wards: IEN^Ward Name }
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORQPT WARDS', [nil]);
  //kt //codex original -->   //MixedCaseList(RPCBrokerV.Results);
  //kt //codex original -->   FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORQPT WARDS', [nil]); //kt //codex 11/27/26
end;

procedure ListProviderTop(Dest: TStrings);
{ checks parameters for list of commonly selected providers }
begin
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubSetOfProviders(const StartFrom: string; Direction: Integer): TStrings;
//kt //codex original --> { returns a pointer to a list of providers (for use in a long list box) -  The return value is
//kt //codex original -->   a pointer to RPCBrokerV.Results, so the data must be used BEFORE the next broker call! }
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWU NEWPERS', [StartFrom, Direction, 'PROVIDER']);
//kt //codex original --> //  MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure SubSetOfProviders(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWU NEWPERS', [StartFrom, Direction, 'PROVIDER']);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubSetOfCosigners(const StartFrom: string; Direction: Integer; Date: TFMDateTime;
//kt //codex original -->   ATitle: integer; ADocType: integer): TStrings;
//kt //codex original --> { returns a pointer to a list of cosigners (for use in a long list box) -  The return value is
//kt //codex original -->   a pointer to RPCBrokerV.Results, so the data must be used BEFORE the next broker call! }
//kt //codex original --> begin
//kt //codex original -->   if ATitle > 0 then ADocType := 0;
//kt //codex original -->   // CQ #17218 - Correcting order of parameters for this call - jcs
//kt //codex original -->   //CallV('ORWU2 COSIGNER', [StartFrom, Direction, Date, ATitle, ADocType]);
//kt //codex original -->   CallV('ORWU2 COSIGNER', [StartFrom, Direction, Date, ADocType, ATitle]);
//kt //codex original -->
//kt //codex original -->   //  MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure SubSetOfCosigners(const StartFrom: string; Direction: Integer; Date: TFMDateTime; ATitle, ADocType: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  if ATitle > 0 then begin
    ADocType := 0;
  end;
  tCallV(Dest, 'ORWU2 COSIGNER', [StartFrom, Direction, Date, ADocType, ATitle]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubSetOfProvWithClass(const StartFrom: string; Direction: Integer; DateTime: string): TStrings;
//kt //codex original --> { returns a pointer to a list of providers (for use in a long list box) -  The return value is
//kt //codex original -->   a pointer to RPCBrokerV.Results, so the data must be used BEFORE the next broker call! }
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWU NEWPERS', [StartFrom, Direction, 'PROVIDER', DateTime]);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure SubSetOfProvWithClass(const StartFrom: string; Direction: Integer; DateTime: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWU NEWPERS', [StartFrom, Direction, 'PROVIDER', DateTime]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubSetOfUsersWithClass(const StartFrom: string; Direction: Integer; DateTime: string): TStrings;
//kt //codex original --> { returns a pointer to a list of users (for use in a long list box) -  The return value is
//kt //codex original -->   a pointer to RPCBrokerV.Results, so the data must be used BEFORE the next broker call! }
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWU NEWPERS', [StartFrom, Direction, '', DateTime]);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure SubSetOfUsersWithClass(const StartFrom: string; Direction: Integer; DateTime: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWU NEWPERS', [StartFrom, Direction, '', DateTime]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubSetOfActiveAndInactivePersons(const StartFrom: string; Direction: Integer): TStrings;
//kt //codex original --> { returns a pointer to a list of users (for use in a long list box) -  The return value is
//kt //codex original -->   a pointer to RPCBrokerV.Results, so the data must be used BEFORE the next broker call!}
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWU NEWPERS', [StartFrom, Direction, '', '', '', True]);  //TRUE = return all active and inactive users
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure SubSetOfActiveAndInactivePersons(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWU NEWPERS', [StartFrom, Direction, '', '', '', True]);  //TRUE = return all active and inactive users
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --


procedure ListClinicTop(Dest: TStrings);
{ checks parameters for list of commonly selected clinics }
begin
end;

procedure SubSetOfTMGProviders(Dest: TStrings);  //ELH ADDED
{ returns a pointer to a list of providers (for use in a long list box) -  The return value is
  a pointer to RPCBrokerV.Results, so the data must be used BEFORE the next broker call! }
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('TMG CPRS GET PROVIDERS', []);
  //kt //codex original --> //  MixedCaseList(RPCBrokerV.Results);
  //kt //codex original -->   FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'TMG CPRS GET PROVIDERS', []); //kt //codex 11/27/26
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubSetOfClinics(const StartFrom: string; Direction: Integer): TStrings;
//kt //codex original --> { returns a pointer to a list of clinics (for use in a long list box) -  The return value is
//kt //codex original -->   a pointer to RPCBrokerV.Results, so the data must be used BEFORE the next broker call! }
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWU CLINLOC', [StartFrom, Direction]);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure SubSetOfClinics(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWU CLINLOC', [StartFrom, Direction]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function GetDfltSort: string;
{ Assigns uPtLstDfltSort to user's default patient list sort order (string character).}
begin
  uPtListDfltSort := sCallV('ORQPT DEFAULT LIST SORT', [nil]);
  if uPtListDfltSort = '' then uPtListDfltSort := 'A'; // Default is always "A" for alpha.
  result := uPtListDfltSort;
end;

procedure ResetDfltSort;
begin
  uPtListDfltSort := '';
end;

procedure ListPtByDflt(Dest: TStrings);
{ loads the default patient list into Dest, Pieces: DFN^PATIENT NAME, ETC. }
var
  i, SourceType: Integer;
  ATime, APlace, Sort, Source, x: string;
  tmplst: TORStringList;
begin
  Sort := GetDfltSort();
  tmplst := TORStringList.Create;
  try
    tCallV(tmplst, 'ORQPT DEFAULT PATIENT LIST', [nil]);
    Source := sCallV('ORWPT DFLTSRC', [nil]);
    if Source = 'C' then                    // Clinics.
    begin
      if Sort = 'P' then                    // "Appointments" sort.
        SortByPiece(tmplst, U, 4)
      else
        SortByPiece(tmplst, U, 2);
      for i := 0 to tmplst.Count - 1 do
      begin
        x := tmplst[i];
        ATime := Piece(x, U, 4);
        APlace := Piece(x, U, 3);
        ATime := FormatFMDateTime('hh:nn  mmm dd, yyyy', MakeFMDateTime(ATime));
        SetPiece(x, U, 3, ATime);
        x := x + U + APlace;
        tmplst[i] := x;
      end;
    end
    else
    begin
      SourceType := 0;                      // Default.
      if Source = 'M' then SourceType := 1; // Combinations.
      if Source = 'W' then SourceType := 2; // Wards.
      case SourceType of
        1 : if Sort = 'S' then tmplst.SortByPieces([3, 8, 2]) // "Source" sort.
            else if Sort = 'P' then tmplst.SortByPieces([8, 2]) // "Appointment" sort.
                 else if Sort = 'T' then SortByPiece(tmplst, U, 5) // "Terminal Digit" sort.
                      else SortByPiece(tmplst, U, 2); // "Alphabetical" (also the default) sort.
        2 : if Sort = 'R' then tmplst.SortByPieces([3, 2])
            else SortByPiece(tmplst, U, 2);
      else SortByPiece(tmplst, U, 2);
      end;
    end;
    MixedCaseList(tmplst);
    FastAssign(tmplst, Dest);
  finally
    tmplst.Free;
  end;
end;

procedure ListPtByProvider(Dest: TStrings; ProviderIEN: Int64);
{ lists all patients associated with a given provider: DFN^Patient Name }
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORQPT PROVIDER PATIENTS', [ProviderIEN]);
  //kt //codex original -->   SortByPiece(TStringList(RPCBrokerV.Results), U, 2);
  //kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
  //kt //codex original -->   FastAssign(RPCBrokerV.Results, Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORQPT PROVIDER PATIENTS', [ProviderIEN]);
    SortByPiece(BrokerResults, U, 2);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListPtByTeam(Dest: TStrings; TeamIEN: Integer);
{ lists all patients associated with a given team: DFN^Patient Name }
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORQPT TEAM PATIENTS', [TeamIEN]);
  //kt //codex original -->   SortByPiece(TStringList(RPCBrokerV.Results), U, 2);
  //kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
  //kt //codex original -->   FastAssign(RPCBrokerV.Results, Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORQPT TEAM PATIENTS', [TeamIEN]);
    SortByPiece(BrokerResults, U, 2);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListPtByAppt(Dest: TStrings; Provider:integer; FirstDt, LastDt: string); //TFMDateTime);   //elh added
{ lists all patients associated with a given clinic: DFN^Patient Name^App't }
var
  i: Integer;
  x, ATime, APlace, Sort: string;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  Sort := GetDfltSort();
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('TMG GET APPOINTMENT LIST', [Provider, FirstDt, LastDt]);
  //kt //codex original -->   with RPCBrokerV do
  //kt //codex original -->   begin
  //kt //codex original -->     //if Sort = 'P' then
  //kt //codex original -->       //2/16/21  ->  let the RPC sort the data SortByPiece(TStringList(Results), U, 4);
  //kt //codex original -->     //else
  //kt //codex original -->       //SortByPiece(TStringList(Results), U, 2);
  //kt //codex original -->     for i := 0 to Results.Count - 1 do
  //kt //codex original -->     begin
  //kt //codex original -->       x := Results[i];
  //kt //codex original -->       ATime := Piece(x, U, 4);
  //kt //codex original -->       APlace := Piece(x, U, 3);
  //kt //codex original -->       ATime := FormatFMDateTime('hh:nn  mmm dd, yyyy', MakeFMDateTime(ATime));
  //kt //codex original -->       SetPiece(x, U, 3, ATime+piece(x,U,5));
  //kt //codex original -->       x := x + U + APlace;
  //kt //codex original -->       Results[i] := x;
  //kt //codex original -->     end;
  //kt //codex original -->     MixedCaseList(Results);
  //kt //codex original -->     FastAssign(Results, Dest);
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'TMG GET APPOINTMENT LIST', [Provider, FirstDt, LastDt]);
    //if Sort = 'P' then
      //2/16/21  ->  let the RPC sort the data SortByPiece(BrokerResults, U, 4);
    //else
      //SortByPiece(BrokerResults, U, 2);
    for i := 0 to BrokerResults.Count - 1 do begin
      x := BrokerResults[i];
      ATime := Piece(x, U, 4);
      APlace := Piece(x, U, 3);
      ATime := FormatFMDateTime('hh:nn  mmm dd, yyyy', MakeFMDateTime(ATime));
      SetPiece(x, U, 3, ATime+piece(x,U,5));
      x := x + U + APlace;
      BrokerResults[i] := x;
    end;
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListPtBySpecialty(Dest: TStrings; SpecialtyIEN: Integer);
{ lists all patients associated with a given specialty: DFN^Patient Name }
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORQPT SPECIALTY PATIENTS', [SpecialtyIEN]);
  //kt //codex original -->   SortByPiece(TStringList(RPCBrokerV.Results), U, 2);
  //kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
  //kt //codex original -->   FastAssign(RPCBrokerV.Results, Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORQPT SPECIALTY PATIENTS', [SpecialtyIEN]);
    SortByPiece(BrokerResults, U, 2);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListPtByClinic(Dest: TStrings; ClinicIEN: Integer; FirstDt, LastDt: string); //TFMDateTime);
{ lists all patients associated with a given clinic: DFN^Patient Name^App't }
var
  i: Integer;
  x, ATime, APlace, Sort: string;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  Sort := GetDfltSort();
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORQPT CLINIC PATIENTS', [ClinicIEN, FirstDt, LastDt]);
  //kt //codex original -->   with RPCBrokerV do
  //kt //codex original -->   begin
  //kt //codex original -->     if Sort = 'P' then
  //kt //codex original -->       SortByPiece(TStringList(Results), U, 4)
  //kt //codex original -->     else
  //kt //codex original -->       SortByPiece(TStringList(Results), U, 2);
  //kt //codex original -->     for i := 0 to Results.Count - 1 do
  //kt //codex original -->     begin
  //kt //codex original -->       x := Results[i];
  //kt //codex original -->       ATime := Piece(x, U, 4);
  //kt //codex original -->       APlace := Piece(x, U, 3);
  //kt //codex original -->       ATime := FormatFMDateTime('hh:nn  mmm dd, yyyy', MakeFMDateTime(ATime));
  //kt //codex original -->       SetPiece(x, U, 3, ATime);
  //kt //codex original -->       x := x + U + APlace;
  //kt //codex original -->       Results[i] := x;
  //kt //codex original -->     end;
  //kt //codex original -->     MixedCaseList(Results);
  //kt //codex original -->     FastAssign(Results, Dest);
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORQPT CLINIC PATIENTS', [ClinicIEN, FirstDt, LastDt]);
    if Sort = 'P' then begin
      SortByPiece(BrokerResults, U, 4);
    end else begin
      SortByPiece(BrokerResults, U, 2);
    end;
    for i := 0 to BrokerResults.Count - 1 do begin
      x := BrokerResults[i];
      ATime := Piece(x, U, 4);
      APlace := Piece(x, U, 3);
      ATime := FormatFMDateTime('hh:nn  mmm dd, yyyy', MakeFMDateTime(ATime));
      SetPiece(x, U, 3, ATime);
      x := x + U + APlace;
      BrokerResults[i] := x;
    end;
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListPtByWard(Dest: TStrings; WardIEN: Integer);
{ lists all patients associated with a given ward: DFN^Patient Name^Room/Bed }
var
  Sort: string;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  Sort := GetDfltSort();
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWPT BYWARD', [WardIEN]);
  //kt //codex original -->   if Sort = 'R' then
  //kt //codex original -->     SortByPiece(TStringList(RPCBrokerV.Results), U, 3)
  //kt //codex original -->   else
  //kt //codex original -->     SortByPiece(TStringList(RPCBrokerV.Results), U, 2);
  //kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
  //kt //codex original -->   FastAssign(RPCBrokerV.Results, Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWPT BYWARD', [WardIEN]);
    if Sort = 'R' then begin
      SortByPiece(BrokerResults, U, 3);
    end else begin
      SortByPiece(BrokerResults, U, 2);
    end;
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

//kt added following block 11/12/13
procedure ListPtByHx (Dest: Tstrings; Mode : Int64; FirstDt, LastDt: string);
var DUZ, ModeS : string;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  DUZ := IntToStr(User.DUZ);
  ModeS := IntToStr(Mode);
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('TMG CPRS GET AUDIT PER USER',[DUZ, FirstDt, LastDt, ModeS]);
  //kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
  //kt //codex original -->   Dest.Assign(RPCBrokerV.Results);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'TMG CPRS GET AUDIT PER USER',[DUZ, FirstDt, LastDt, ModeS]);
    MixedCaseList(BrokerResults);
    Dest.Assign(BrokerResults);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
  if Dest.Count=0 then exit;
  if piece(Dest.Strings[0],'^',1) = '-1' then begin
    Dest.Strings[0] := '0^Error: '+ piece(Dest.Strings[0],'^',2)
  end else begin
    if Dest.Count>1 then begin
      if ModeS='1' then Dest.Strings[0] := '0^Patients accessed by you, sorted by Name'
      else Dest.Strings[0] := '0^Patients accessed by you, sorted by Date/Time';
      Dest.Insert(1,'0^---------------------');
    end else begin
      Dest.Strings[0] := '0^No patients found';
    end;
  end;
end;

// VWPT ADDITIONS FOR ENHANCED PATIENT LOOKUP   //kt 9/11 ported
// VWPT ADDITIONS FOR ENHANCED PATIENT LOOKUP
procedure ListPtByOther (Dest: Tstrings; const othertext: string;caption:string );//:string; radbutton:Tobject);

var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin

  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->    CallV('ORWPT OTHER-RADIOBUTTONS',[othertext, caption]);
  //kt //codex original -->   //SortByPiece(TStringList(RPCBrokerV.Results), U, 2);
  //kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
  //kt //codex original -->   Dest.Assign(RPCBrokerV.Results);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWPT OTHER-RADIOBUTTONS',[othertext, caption]);
    //SortByPiece(BrokerResults, U, 2);
    MixedCaseList(BrokerResults);
    Dest.Assign(BrokerResults);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListPtByTimson (Dest: Tstrings; const othertext: string);

var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin

  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWPT ENHANCED PATLOOKUP',[othertext]);
  //kt //codex original -->   //SortByPiece(TStringList(RPCBrokerV.Results), U, 2);
  //kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
  //kt //codex original -->   Dest.Assign(RPCBrokerV.Results);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWPT ENHANCED PATLOOKUP',[othertext]);
    //SortByPiece(BrokerResults, U, 2);
    MixedCaseList(BrokerResults);
    Dest.Assign(BrokerResults);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;



//END VWPT ADDITIONS
procedure ListPtByLast5(Dest: TStrings; const Last5: string);
var
  i: Integer;
  x, ADate, AnSSN: string;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
{ Lists all patients found in the BS and BS5 xrefs that match Last5: DFN^Patient Name }
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWPT LAST5', [UpperCase(Last5)]);
  //kt //codex original -->   SortByPiece(TStringList(RPCBrokerV.Results), U, 2);
  //kt //codex original -->   with RPCBrokerV do for i := 0 to Results.Count - 1 do
  //kt //codex original -->   begin
  //kt //codex original -->     x := Results[i];
  //kt //codex original -->     ADate := Piece(x, U, 3);
  //kt //codex original -->     AnSSN := Piece(x, U, 4);
  //kt //codex original -->     if IsFMDate(ADate) then ADate := FormatFMDateTimeStr('mmm d, yyyy', ADate);
  //kt //codex original -->     if IsSSN(AnSSN)    then AnSSN := FormatSSN(AnSSN);
  //kt //codex original -->     SetPiece(x, U, 3, AnSSN + '   ' + ADate);
  //kt //codex original -->     Results[i] := x;
  //kt //codex original -->   end;
  //kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
  //kt //codex original -->   FastAssign(RPCBrokerV.Results, Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWPT LAST5', [UpperCase(Last5)]);
    SortByPiece(BrokerResults, U, 2);
    for i := 0 to BrokerResults.Count - 1 do begin
      x := BrokerResults[i];
      ADate := Piece(x, U, 3);
      AnSSN := Piece(x, U, 4);
      if IsFMDate(ADate) then begin
        ADate := FormatFMDateTimeStr('mmm d, yyyy', ADate);
      end;
      if IsSSN(AnSSN) then begin
        AnSSN := FormatSSN(AnSSN);
      end;
      SetPiece(x, U, 3, AnSSN + '   ' + ADate);
      BrokerResults[i] := x;
    end;
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListPtByRPLLast5(Dest: TStrings; const Last5: string);
var
  i: Integer;
  x, ADate, AnSSN: string;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
{ Lists patients from RPL list that match Last5: DFN^Patient Name }
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWPT LAST5 RPL', [UpperCase(Last5)]);
  //kt //codex original -->   SortByPiece(TStringList(RPCBrokerV.Results), U, 2);
  //kt //codex original -->   with RPCBrokerV do for i := 0 to Results.Count - 1 do
  //kt //codex original -->   begin
  //kt //codex original -->     x := Results[i];
  //kt //codex original -->     ADate := Piece(x, U, 3);
  //kt //codex original -->     AnSSN := Piece(x, U, 4);
  //kt //codex original -->     if IsFMDate(ADate) then ADate := FormatFMDateTimeStr('mmm d, yyyy', ADate);
  //kt //codex original -->     if IsSSN(AnSSN)    then AnSSN := FormatSSN(AnSSN);
  //kt //codex original -->     SetPiece(x, U, 3, AnSSN + '   ' + ADate);
  //kt //codex original -->     Results[i] := x;
  //kt //codex original -->   end;
  //kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
  //kt //codex original -->   FastAssign(RPCBrokerV.Results, Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWPT LAST5 RPL', [UpperCase(Last5)]);
    SortByPiece(BrokerResults, U, 2);
    for i := 0 to BrokerResults.Count - 1 do begin
      x := BrokerResults[i];
      ADate := Piece(x, U, 3);
      AnSSN := Piece(x, U, 4);
      if IsFMDate(ADate) then begin
        ADate := FormatFMDateTimeStr('mmm d, yyyy', ADate);
      end;
      if IsSSN(AnSSN) then begin
        AnSSN := FormatSSN(AnSSN);
      end;
      SetPiece(x, U, 3, AnSSN + '   ' + ADate);
      BrokerResults[i] := x;
    end;
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListPtByFullSSN(Dest: TStrings; const FullSSN: string);
{ lists all patients found in the SSN xref that match FullSSN: DFN^Patient Name }
var
  i: integer;
  x, ADate, AnSSN: string;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  x := FullSSN;
  i := Pos('-', x);
  while i > 0 do
  begin
    x := Copy(x, 1, i-1) + Copy(x, i+1, 12);
    i := Pos('-', x);
  end;
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWPT FULLSSN', [UpperCase(x)]);
  //kt //codex original -->   SortByPiece(TStringList(RPCBrokerV.Results), U, 2);
  //kt //codex original -->   with RPCBrokerV do for i := 0 to Results.Count - 1 do
  //kt //codex original -->   begin
  //kt //codex original -->     x := Results[i];
  //kt //codex original -->     ADate := Piece(x, U, 3);
  //kt //codex original -->     AnSSN := Piece(x, U, 4);
  //kt //codex original -->     if IsFMDate(ADate) then ADate := FormatFMDateTimeStr('mmm d, yyyy', ADate);
  //kt //codex original -->     if IsSSN(AnSSN)    then AnSSN := FormatSSN(AnSSN);
  //kt //codex original -->     SetPiece(x, U, 3, AnSSN + '   ' + ADate);
  //kt //codex original -->     Results[i] := x;
  //kt //codex original -->   end;
  //kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
  //kt //codex original -->   FastAssign(RPCBrokerV.Results, Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWPT FULLSSN', [UpperCase(x)]);
    SortByPiece(BrokerResults, U, 2);
    for i := 0 to BrokerResults.Count - 1 do begin
      x := BrokerResults[i];
      ADate := Piece(x, U, 3);
      AnSSN := Piece(x, U, 4);
      if IsFMDate(ADate) then begin
        ADate := FormatFMDateTimeStr('mmm d, yyyy', ADate);
      end;
      if IsSSN(AnSSN) then begin
        AnSSN := FormatSSN(AnSSN);
      end;
      SetPiece(x, U, 3, AnSSN + '   ' + ADate);
      BrokerResults[i] := x;
    end;
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListPtByRPLFullSSN(Dest: TStrings; const FullSSN: string);
{ lists all patients found in the SSN xref that match FullSSN: DFN^Patient Name }
var
  i: integer;
  x, ADate, AnSSN: string;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  x := FullSSN;
  i := Pos('-', x);
  while i > 0 do
  begin
    x := Copy(x, 1, i-1) + Copy(x, i+1, 12);
    i := Pos('-', x);
  end;
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWPT FULLSSN RPL', [UpperCase(x)]);
  //kt //codex original -->   SortByPiece(TStringList(RPCBrokerV.Results), U, 2);
  //kt //codex original -->   with RPCBrokerV do for i := 0 to Results.Count - 1 do
  //kt //codex original -->   begin
  //kt //codex original -->     x := Results[i];
  //kt //codex original -->     ADate := Piece(x, U, 3);
  //kt //codex original -->     AnSSN := Piece(x, U, 4);
  //kt //codex original -->     if IsFMDate(ADate) then ADate := FormatFMDateTimeStr('mmm d, yyyy', ADate);
  //kt //codex original -->     if IsSSN(AnSSN)    then AnSSN := FormatSSN(AnSSN);
  //kt //codex original -->     SetPiece(x, U, 3, AnSSN + '   ' + ADate);
  //kt //codex original -->     Results[i] := x;
  //kt //codex original -->   end;
  //kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
  //kt //codex original -->   FastAssign(RPCBrokerV.Results, Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWPT FULLSSN RPL', [UpperCase(x)]);
    SortByPiece(BrokerResults, U, 2);
    for i := 0 to BrokerResults.Count - 1 do begin
      x := BrokerResults[i];
      ADate := Piece(x, U, 3);
      AnSSN := Piece(x, U, 4);
      if IsFMDate(ADate) then begin
        ADate := FormatFMDateTimeStr('mmm d, yyyy', ADate);
      end;
      if IsSSN(AnSSN) then begin
        AnSSN := FormatSSN(AnSSN);
      end;
      SetPiece(x, U, 3, AnSSN + '   ' + ADate);
      BrokerResults[i] := x;
    end;
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListPtTop(Dest: TStrings);
{ currently returns the last patient selected }
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('ORWPT TOP', [nil]);
  //kt //codex original --> MixedCaseList(RPCBrokerV.Results);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWPT TOP', [nil]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubSetOfPatients(const StartFrom: string; Direction: Integer; IgnoreInactivePats:String='0'): TStrings;
//kt //codex original --> //6/25/24  TMG added InactivePats
//kt //codex original --> { returns a pointer to a list of patients (for use in a long list box) -  The return value is
//kt //codex original -->   a pointer to RPCBrokerV.Results, so the data must be used BEFORE the next broker call! }
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWPT LIST ALL', [StartFrom, Direction, IgnoreInactivePats]);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure SubSetOfPatients(const StartFrom: string; Direction: Integer; Dest: TStrings; IgnoreInactivePats: string); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWPT LIST ALL', [StartFrom, Direction, IgnoreInactivePats]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function MakeRPLPtList(RPLList: string): string;
{ Creates "RPL" Restricted Patient List based on Team List info in user's record. }
begin
  result := sCallV('ORQPT MAKE RPL', [RPLList]);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ReadRPLPtList(RPLJobNumber: string; const StartFrom: string; Direction: Integer) : TStrings;
//kt //codex original --> { returns a pointer to a list of patients (for use in a long list box) -  The return value is
//kt //codex original -->   a pointer to RPCBrokerV.Results, so the data must be used BEFORE the next broker call! }
//kt //codex original --> begin
//kt //codex original -->   CallV('ORQPT READ RPL', [RPLJobNumber, StartFrom, Direction]);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure ReadRPLPtList(RPLJobNumber: string; const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORQPT READ RPL', [RPLJobNumber, StartFrom, Direction]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure KillRPLPtList(RPLJobNumber: string);
begin
  CallV('ORQPT KILL RPL', [RPLJobNumber]);
end;

{ Patient Specific Calls }

function CalcAge(BirthDate, DeathDate: TFMDateTime): Integer;
{ calculates age based on today's date and a birthdate (in Fileman format) }
begin
  if (DeathDate > BirthDate) then
    Result := Trunc(DeathDate - BirthDate) div 10000
  else
    Result := Trunc(FMToday - BirthDate) div 10000
end;

procedure CheckSensitiveRecordAccess(const DFN: string; var AccessStatus: Integer;
  var MessageText: string);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('DG SENSITIVE RECORD ACCESS', [DFN]);
  //kt //codex original -->   AccessStatus := -1;
  //kt //codex original -->   MessageText := '';
  //kt //codex original -->   with RPCBrokerV do
  //kt //codex original -->   begin
  //kt //codex original -->     if Results.Count > 0 then
  //kt //codex original -->     begin
  //kt //codex original -->       AccessStatus := StrToIntDef(Results[0], -1);
  //kt //codex original -->       Results.Delete(0);
  //kt //codex original -->       if Results.Count > 0 then MessageText := Results.Text;
  //kt //codex original -->     end;
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'DG SENSITIVE RECORD ACCESS', [DFN]);
    AccessStatus := -1;
    MessageText := '';
    if BrokerResults.Count > 0 then begin
      AccessStatus := StrToIntDef(BrokerResults[0], -1);
      BrokerResults.Delete(0);
      if BrokerResults.Count > 0 then begin
        MessageText := BrokerResults.Text;
      end;
    end;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure CheckRemotePatient(var Dest: string; Patient, ASite: string; var AccessStatus: Integer);

var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('XWB DIRECT RPC', [ASite, 'ORWCIRN RESTRICT', 0, Patient]);
  //kt //codex original -->   AccessStatus := -1;
  //kt //codex original -->   Dest := '';
  //kt //codex original -->   with RPCBrokerV do
  //kt //codex original -->   begin
  //kt //codex original -->     if Results.Count > 0 then
  //kt //codex original -->       begin
  //kt //codex original -->         if Results[0] = '' then Results.Delete(0);
  //kt //codex original -->       end;
  //kt //codex original -->     if Results.Count > 0 then
  //kt //codex original -->       begin
  //kt //codex original -->         if (length(piece(Results[0],'^',2)) > 0) and ((StrToIntDef(piece(Results[0],'^',1),0) = -1)) then
  //kt //codex original -->           begin
  //kt //codex original -->             AccessStatus := -1;
  //kt //codex original -->             Dest := piece(Results[0],'^',2);
  //kt //codex original -->           end
  //kt //codex original -->         else
  //kt //codex original -->           begin
  //kt //codex original -->             AccessStatus := StrToIntDef(Results[0], -1);
  //kt //codex original -->             Results.Delete(0);
  //kt //codex original -->             if Results.Count > 0 then Dest := Results.Text;
  //kt //codex original -->           end;
  //kt //codex original -->       end;
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'XWB DIRECT RPC', [ASite, 'ORWCIRN RESTRICT', 0, Patient]);
    AccessStatus := -1;
    Dest := '';
    if BrokerResults.Count > 0 then begin
      if BrokerResults[0] = '' then begin
        BrokerResults.Delete(0);
      end;
    end;
    if BrokerResults.Count > 0 then begin
      if (Length(Piece(BrokerResults[0], '^', 2)) > 0) and
         (StrToIntDef(Piece(BrokerResults[0], '^', 1), 0) = -1) then begin
        AccessStatus := -1;
        Dest := Piece(BrokerResults[0], '^', 2);
      end else begin
        AccessStatus := StrToIntDef(BrokerResults[0], -1);
        BrokerResults.Delete(0);
        if BrokerResults.Count > 0 then begin
          Dest := BrokerResults.Text;
        end;
      end;
    end;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure CurrentLocationForPatient(const DFN: string; var ALocation: Integer; var AName: string; var ASvc: string);
var
  x: string;
begin
  x := sCallV('ORWPT INPLOC', [DFN]);
  ALocation := StrToIntDef(Piece(x, U, 1), 0);
  AName := Piece(x, U, 2);
  ASvc := Piece(x, U, 3);
end;

function DateOfDeath(const DFN: string): TFMDateTime;
{ returns 0 or the date a patient died }
begin
  Result := MakeFMDateTime(sCallV('ORWPT DIEDON', [DFN]));
end;

function GetPtIDInfo(const DFN: string): TPtIDInfo;  //*DFN*
{ returns the identifiers displayed upon patient selection
//VWPT ADD HRN   ,ALT HRN (FUTURE)
  Pieces: SSN[1]^DOB[2]^SEX[3]^VET[4]^SC%[5]^WARD[6]^RM-BED[7]^NAME[8]^HRN[9]^ALTHRN[10] }
 // Pieces: SSN[1]^DOB[2]^SEX[3]^VET[4]^SC%[5]^WARD[6]^RM-BED[7]^NAME[8] }
 
var
  x: string;
  DueResult: TStringList;
begin
  x := sCallV('ORWPT ID INFO', [DFN]);
  with Result do                                    // map string into TPtIDInfo record
  begin
    Name := MixedCase(Piece(x, U, 8));                                  // Name
    SSN  := Piece(x, U, 1);
    DOB  := Piece(x, U, 2);
    Age  := '';
    if IsSSN(SSN)    then SSN := FormatSSN(Piece(x, U, 1));                // SSN (PID)
    if IsFMDate(DOB) then DOB := FormatFMDateTimeStr('mmm dd,yyyy', DOB);  // Date of Birth
    Age := IntToStr(CalcAge(MakeFMDateTime(Piece(x, U, 2)),0));            //elh added back in // Age
    Sex := Piece(x, U, 3);                                                 // Sex
    if Length(Sex) = 0 then Sex := 'U';
    case Sex[1] of
    'F','f': Sex := 'Female';
    'M','m': Sex := 'Male';
    else     Sex := 'Unknown';
    end;
    if Piece(x, U, 4) = 'Y' then Vet := 'Veteran' else Vet := '';       // Veteran?
    if Length(Piece(x, U, 5)) > 0                                       // % Service Connected
      then SCSts := Piece(x, U, 5) + '% Service Connected'
      else SCSts := '';
    Location := Piece(x, U, 6);                                         // Inpatient Location
    RoomBed  := Piece(x, U, 7);                                         // Inpatient Room-Bed
    // VWPT ADD HRN
    HRN :=   Piece(x, U, 9);
    AltHRN := Piece(x, U, 10);
  end;
  //kt begin change   10/23/14
  DueResult := TStringList.Create();
  Result.DueColor := GetPatientDueInfo(DueResult,DFN,Result.DueHint,clBtnFace);
  DueResult.Free;
  //kt end change   10/23/14
end;

function HasLegacyData(const DFN: string; var AMsg: string): Boolean;
var
  i: Integer;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  Result := False;
  AMsg := '';
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWPT LEGACY', [DFN]);
  //kt //codex original -->   with RPCBrokerV do if Results.Count > 0 then
  //kt //codex original -->   begin
  //kt //codex original -->     Result := Results[0] = '1';
  //kt //codex original -->     for i := 1 to Results.Count - 1 do AMsg := AMsg + Results[i] + CRLF;
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWPT LEGACY', [DFN]);
    if BrokerResults.Count > 0 then begin
      Result := BrokerResults[0] = '1';
      for i := 1 to BrokerResults.Count - 1 do begin
        AMsg := AMsg + BrokerResults[i] + CRLF;
      end;
    end;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

function LogSensitiveRecordAccess(const DFN: string): Boolean;
begin
  Result := sCallV('DG SENSITIVE RECORD BULLETIN', [DFN]) = '1';
end;

function MeansTestRequired(const DFN: string; var AMsg: string): Boolean;
var
  i: Integer;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  Result := False;
  AMsg := '';
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('DG CHK PAT/DIV MEANS TEST', [DFN]);
  //kt //codex original -->   with RPCBrokerV do if Results.Count > 0 then
  //kt //codex original -->   begin
  //kt //codex original -->     Result := Results[0] = '1';
  //kt //codex original -->     for i := 1 to Results.Count - 1 do AMsg := AMsg + Results[i] + CRLF;
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'DG CHK PAT/DIV MEANS TEST', [DFN]);
    if BrokerResults.Count > 0 then begin
      Result := BrokerResults[0] = '1';
      for i := 1 to BrokerResults.Count - 1 do begin
        AMsg := AMsg + BrokerResults[i] + CRLF;
      end;
    end;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

function RestrictedPtRec(const DFN: string): Boolean;  //*DFN*
{ returns true if the record for a patient identified by DFN is restricted }
begin
  Result := Piece(sCallV('ORWPT SELCHK', [DFN]), U, 1) = '1';
end;

procedure SelectPatient(const DFN: string; var PtSelect: TPtSelect);   //*DFN*
{ selects the patient (updates DISV, calls Pt Select actions) & returns key fields
  Pieces: NAME[1]^SEX[2]^DOB[3]^SSN[4]^LOCIEN[5]^LOCNAME[6]^ROOMBED[7]^CWAD[8]^SENSITIVE[9]^
  //VWPT add HRN and ALTERNATE HRN used with PID hl7 segments
  ADMITTIME[10]^CONVERTED[11]^SVCONN[12]^SC%[13]^ICN[14]^Age[15]^TreatSpec[16]^HRN[17]^AltHRN[18] }
 //  BEFORE THIS VWPT WAS        ADMITTIME[10]^CONVERTED[11]^SVCONN[12]^SC%[13]^ICN[14]^Age[15]^TreatSpec[16] }
        //  ADMITTIME[10]^CONVERTED[11]^SVCONN[12]^SC%[13]^ICN[14]^Age[15]^TreatSpec[16] }
var
  x: string;
begin
  x := sCallV('ORWPT SELECT', [DFN]);
  with PtSelect do
  begin
    Name := Piece(x, U, 1);
    ICN := Piece(x, U, 14);
    SSN := FormatSSN(Piece(x, U, 4));
    DOB := MakeFMDateTime(Piece(x, U, 3));
    Age := StrToIntDef(Piece(x, U, 15), 0);
    //Age := CalcAge(DOB, DateOfDeath(DFN));
    if Length(Piece(x, U, 2)) > 0 then Sex := Piece(x, U, 2)[1] else Sex := 'U';
    LocationIEN := StrToIntDef(Piece(x, U, 5), 0);
    Location := Piece(x, U, 6);
    RoomBed := Piece(x, U, 7);
    SpecialtyIEN := StrToIntDef(Piece(x, U, 16), 0);
    SpecialtySvc := Piece(x, U, 17);
    CWAD := Piece(x, U, 8);
    Restricted := Piece(x, U, 9) = '1';
    AdmitTime := MakeFMDateTime(Piece(x, U, 10));
    ServiceConnected := Piece(x, U, 12) = '1';
    SCPercent := StrToIntDef(Piece(x, U, 13), 0);
    //VWPT ADD HRN   AltHRN (future)
    HRN := Piece(x, U, 17);
    AltHRN := Piece(x, U, 18);
    NickName := Piece(x,U,19);   //tmg 8/29/22
  end;
  x := sCallV('ORWPT1 PRCARE', [DFN]);
  with PtSelect do
  begin
    PrimaryTeam     := Piece(x, U, 1);
    PrimaryProvider := Piece(x, U, 2);
    Associate := Piece(x, U, 4);
    MHTC := Piece(x, U, 5);
    if Length(Location) > 0 then
      begin
        Attending := Piece(x, U, 3);
        InProvider := Piece(x, U, 6);
        x := sCallV('ORWPT INPLOC', [DFN]);
        WardService := Piece(x, U, 3);
      end;
  end;
end;

function GetPatientDueInfo(DueInfo: TStringList; DFN: string; var ToolText: string; DefaultColor:TColor = clInfoBK):TColor;
//kt created entire function  10/23/14
var
  ColorString: string;
begin
  ToolText := '';
  //kt if uTMGOptions.ReadString('SpecialLocation','')='FPG' then begin
  if AtFPGLoc() then begin
    DueInfo.Clear;
    result := DefaultColor;    //Default color
    tCallV(DueInfo,'TMG CPRS GET PT DUE STATUS',[DFN]);
    if DueInfo.count >1 then begin
      ColorString := piece(DueInfo[1],'^',1);
      ToolText := piece(DueInfo[1],'^',2);
      result := HexToTColor(ColorString);
    end;
  end else begin
    result := DefaultColor;
  end;
end;

function SimilarRecordsFound(const DFN: string; var AMsg: string): Boolean;
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  Result := False;
  AMsg := '';
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('DG CHK BS5 XREF Y/N', [DFN]);
  //kt //codex original -->   with RPCBrokerV do if Results.Count > 0 then
  //kt //codex original -->   begin
  //kt //codex original -->     Result := Results[0] = '1';
  //kt //codex original -->     Results.Delete(0);
  //kt //codex original -->     AMsg := Results.Text;
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'DG CHK BS5 XREF Y/N', [DFN]);
    if BrokerResults.Count > 0 then begin
      Result := BrokerResults[0] = '1';
      BrokerResults.Delete(0);
      AMsg := BrokerResults.Text;
    end;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
  (*
  CallV('DG CHK BS5 XREF ARRAY', [DFN]);
  with RPCBrokerV do if Results.Count > 0 then
  begin
    Result := Results[0] = '1';
    for i := 1 to Results.Count - 1 do
    begin
      if Piece(Results[i], U, 1) = '0' then AMsg := AMsg + Copy(Results[i], 3, Length(Results[i])) + CRLF;
      if Piece(Results[i], U, 1) = '1' then AMsg := AMsg + Piece(Results[i], U, 3) + #9 +
        FormatFMDateTimeStr('mmm dd,yyyy', Piece(Results[i], U, 4)) + #9 + Piece(Results[i], U, 5) + CRLF;
    end;
  end;
  *)
end;

function GetDFNFromICN(AnICN: string): string;
begin
  Result := Piece(sCallV('VAFCTFU CONVERT ICN TO DFN', [AnICN]), U, 1);
end;

{ Encounter specific calls }

function GetEncounterText(const DFN: string; Location: integer; Provider: Int64): TEncounterText;  //*DFN*
{ returns resolved external values  Pieces: LOCNAME[1]^PROVNAME[2]^ROOMBED[3] }
var
  x: string;
begin
  x := sCallV('ORWPT ENCTITL', [DFN, Location, Provider]);
  with Result do
  begin
    LocationName := Piece(x, U, 1);
    LocationAbbr := Piece(x, U, 2);
    RoomBed      := Piece(x, U, 3);
    ProviderName := Piece(x, U, 4);    
//    ProviderName := sCallV('ORWU1 NAMECVT', [Provider]);
 end;
end;

function  GetActiveICDVersion(ADate: TFMDateTime = 0): String;
begin
  Result := sCallV('ORWPCE ICDVER', [ADate]);
end;

function GetICD10ImplementationDate: TFMDateTime;
var
  impDt: String;
begin
  impDt := sCallV('ORWPCE I10IMPDT', [nil]);
  if impDt <> '' then
    Result := StrToFMDateTime(impDt)
  else
    Result := 3141001;  //Default to 10/01/2014
end;

procedure ListApptAll(Dest: TStrings; const DFN: string; From: TFMDateTime = 0;
                                                         Thru: TFMDateTime = 0);
{ lists appts/visits for a patient (uses same call as cover sheet)
  V|A;DateTime;LocIEN^DateTime^LocName^Status }
const
  SKIP_ADMITS = 1;
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWCV VST', [Patient.DFN, From, Thru, SKIP_ADMITS]);
  //kt //codex original -->   with RPCBrokerV do
  //kt //codex original -->   begin
  //kt //codex original -->     InvertStringList(TStringList(Results));
  //kt //codex original -->     MixedCaseList(Results);
  //kt //codex original -->     SetListFMDateTime('mmm dd,yyyy hh:nn', TStringList(Results), U, 2);
  //kt //codex original -->     FastAssign(Results, Dest);
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWCV VST', [Patient.DFN, From, Thru, SKIP_ADMITS]);
    InvertStringList(BrokerResults);
    MixedCaseList(BrokerResults);
    SetListFMDateTime('mmm dd,yyyy hh:nn', BrokerResults, U, 2);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
  (*
  CallV('ORWPT APPTLST', [DFN]);
  with RPCBrokerV do
  begin
    SortByPiece(TStringList(Results), U, 1);
    InvertStringList(TStringList(Results));
    for i := 0 to Results.Count - 1 do
    begin
      x := Results[i];
      ATime := Piece(x, U, 1);
      ATime := FormatFMDateTime('mmm dd, yyyy hh:nn', MakeFMDateTime(ATime));
      SetPiece(x, U, 5, ATime);
      Results[i] := x;
    end;
    FastAssign(Results, Dest);
  end;
  *)
end;

procedure ListAdmitAll(Dest: TStrings; const DFN: string);  //*DFN*
{ lists all admissions for a patient: MovementTime^LocIEN^LocName^Type }
var
  i: Integer;
  ATime, x: string;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWPT ADMITLST', [DFN]);
  //kt //codex original -->   with RPCBrokerV do
  //kt //codex original -->   begin
  //kt //codex original -->     for i := 0 to Results.Count - 1 do
  //kt //codex original -->     begin
  //kt //codex original -->       x := Results[i];
  //kt //codex original -->       ATime := Piece(x, U, 1);
  //kt //codex original -->       ATime := FormatFMDateTime('mmm dd, yyyy hh:nn', MakeFMDateTime(ATime));
  //kt //codex original -->       SetPiece(x, U, 5, ATime);
  //kt //codex original -->       Results[i] := x;
  //kt //codex original -->     end;
  //kt //codex original -->     FastAssign(Results, Dest);
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWPT ADMITLST', [DFN]);
    for i := 0 to BrokerResults.Count - 1 do begin
      x := BrokerResults[i];
      ATime := Piece(x, U, 1);
      ATime := FormatFMDateTime('mmm dd, yyyy hh:nn', MakeFMDateTime(ATime));
      SetPiece(x, U, 5, ATime);
      BrokerResults[i] := x;
    end;
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListVisitsAll(Dest: TStrings; const DFN: string; From: TFMDateTime = 0;
                                                         Thru: TFMDateTime = 0);  //*DFN*
{ lists all admissions for a patient: MovementTime^LocIEN^LocName^Type }
//var
  (* i: Integer; *)
  (* ATime, x: string; *)
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('TMG ORWCV VISITS', [DFN, From, Thru]);
  //kt //codex original -->   with RPCBrokerV do
  //kt //codex original -->   begin
  //kt //codex original -->     InvertStringList(TStringList(Results));
  //kt //codex original -->     MixedCaseList(Results);
  //kt //codex original -->     SetListFMDateTime('mmm dd,yyyy hh:nn', TStringList(Results), U, 2);
  //kt //codex original -->     FastAssign(Results, Dest);
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'TMG ORWCV VISITS', [DFN, From, Thru]);
    InvertStringList(BrokerResults);
    MixedCaseList(BrokerResults);
    SetListFMDateTime('mmm dd,yyyy hh:nn', BrokerResults, U, 2);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListSequelApptsAll(Dest: TStrings; const DFN: string; From: TFMDateTime = 0;
                                                         Thru: TFMDateTime = 0);  //*DFN*
{ lists all admissions for a patient: MovementTime^LocIEN^LocName^Type }
//var
  (* i: Integer; *)
  (* ATime, x: string; *)
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('TMG ORWCV APPTS', [DFN, From, Thru]);
  //kt //codex original -->   with RPCBrokerV do
  //kt //codex original -->   begin
  //kt //codex original -->     InvertStringList(TStringList(Results));
  //kt //codex original -->     MixedCaseList(Results);
  //kt //codex original -->     SetListFMDateTime('mmm dd,yyyy hh:nn', TStringList(Results), U, 2);
  //kt //codex original -->     FastAssign(Results, Dest);
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'TMG ORWCV APPTS', [DFN, From, Thru]);
    InvertStringList(BrokerResults);
    MixedCaseList(BrokerResults);
    SetListFMDateTime('mmm dd,yyyy hh:nn', BrokerResults, U, 2);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubSetOfLocations(const StartFrom: string; Direction: Integer): TStrings;
//kt //codex original --> { returns a pointer to a list of locations (for use in a long list box) -  The return value is
//kt //codex original -->   a pointer to RPCBrokerV.Results, so the data must be used BEFORE the next broker call! }
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWU HOSPLOC', [StartFrom, Direction]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure SubSetOfLocations(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWU HOSPLOC', [StartFrom, Direction]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubSetOfNewLocs(const StartFrom: string; Direction: Integer): TStrings;
//kt //codex original --> { Returns a pointer to a list of locations (for use in a long list box) -  the return value is
//kt //codex original -->   a pointer to RPCBrokerV.Results, so the data must be used BEFORE the next broker call!
//kt //codex original -->   Filtered by C, W, and Z types - i.e., Clinics, Wards, and "Other" type locations.}
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWU1 NEWLOC', [StartFrom, Direction]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure SubSetOfNewLocs(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWU1 NEWLOC', [StartFrom, Direction]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubSetOfInpatientLocations(const StartFrom: string; Direction: Integer): TStrings;
//kt //codex original --> { returns a pointer to a list of locations (for use in a long list box) -  The return value is
//kt //codex original -->   a pointer to RPCBrokerV.Results, so the data must be used BEFORE the next broker call! }
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWU INPLOC', [StartFrom, Direction]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure SubSetOfInpatientLocations(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWU INPLOC', [StartFrom, Direction]);
end; //kt //codex 11/27/26 -- end mod --

{ Remote Data Access calls }

function HasRemoteData(const DFN: string; var ALocations: TStringList): Boolean;
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWCIRN FACLIST', [DFN]);
  //kt //codex original -->   FastAssign(RPCBrokerV.Results, ALocations);
  //kt //codex original -->   Result := not (Piece(RPCBrokerV.Results[0], U, 1) = '-1');
  //kt //codex original -->
  //kt //codex original --> //   '-1^NO DFN'
  //kt //codex original --> //   '-1^PATIENT NOT IN DATABASE'
  //kt //codex original --> //   '-1^NO MPI Node'
  //kt //codex original --> //   '-1^NO ICN'
  //kt //codex original --> //   '-1^Parameter missing.'
  //kt //codex original --> //   '-1^No patient DFN.'
  //kt //codex original --> //   '-1^Could not find Treating Facilities'
  //kt //codex original --> //   '-1^Remote access not allowed'     <===parameter ORWCIRN REMOTE DATA ALLOW
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWCIRN FACLIST', [DFN]);
    FastAssign(BrokerResults, ALocations);
    Result := not (Piece(BrokerResults[0], U, 1) = '-1');

  //   '-1^NO DFN'
  //   '-1^PATIENT NOT IN DATABASE'
  //   '-1^NO MPI Node'
  //   '-1^NO ICN'
  //   '-1^Parameter missing.'
  //   '-1^No patient DFN.'
  //   '-1^Could not find Treating Facilities'
  //   '-1^Remote access not allowed'     <===parameter ORWCIRN REMOTE DATA ALLOW
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function CheckHL7TCPLink: Boolean;
//kt //codex original -->  begin
//kt //codex original -->    CallV('ORWCIRN CHECKLINK',[nil]);
//kt //codex original -->    Result := RPCBrokerV.Results[0] = '1';
//kt //codex original -->  end;
function CheckHL7TCPLink: Boolean; //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWCIRN CHECKLINK', [nil]);
    Result := BrokerResults[0] = '1';
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function GetVistaWebAddress(value: string): string;
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWCIRN WEBADDR', [value]);
  //kt //codex original -->   result := RPCBrokerV.Results[0];
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWCIRN WEBADDR', [value]);
    result := BrokerResults[0];
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

function GetDefaultPrinter(DUZ: Int64; Location: integer): string;
begin
  Result := sCallV('ORWRP GET DEFAULT PRINTER', [DUZ, Location]) ;
end;

end.
