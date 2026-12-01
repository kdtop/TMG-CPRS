unit rReports;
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

uses Windows, SysUtils, Classes, ORNet, ORFn, ComCtrls, Chart,
     Forms,  //kt 9/11 added
     TRPCB,  //kt 2/17
     StrUtils,   //TMG  11/5/21
     graphics;
//uses Windows, SysUtils, Classes, ORNet, ORFn, ComCtrls, Chart, graphics, rWVEHR;

{ Consults }
procedure ListConsults(Dest: TStrings);
procedure LoadConsultText(Dest: TStrings; IEN: Integer);

{ Reports }
procedure ListReports(Dest: TStrings);
procedure ListLabReports(Dest: TStrings);
procedure ListReportDateRanges(Dest: TStrings);
procedure ListHealthSummaryTypes(Dest: TStrings);
procedure ListImagingExams(Dest: TStrings);
procedure ListImagingExamsForDFN(Dest: TStrings; DFN : string); //kt 11/1/21
procedure ListProcedures(Dest: TStrings);
procedure ListNutrAssessments(Dest: TStrings);
procedure ListSurgeryReports(Dest: TStrings);
procedure ColumnHeaders(Dest: TStrings; AReportType: String);
procedure SaveColumnSizes(aColumn: String);
procedure LoadReportText(Dest: TStrings; ReportType: string; const Qualifier: string; ARpc, AHSTag: string);
procedure LoadReportTextForDFN(Dest: TStrings; ADFN : string; ReportType: string; const Qualifier: string; ARpc, AHSTag: string);   //kt added 11/1/21
procedure RemoteQueryAbortAll;
procedure RemoteQuery(Dest: TStrings; AReportType: string; AHSType, ADaysback,
            AExamID: string; Alpha, AOmega: Double; ASite, ARemoteRPC, AHSTag: String);
procedure DirectQuery(Dest: TStrings; AReportType: string; AHSType, ADaysback,
            AExamID: string; Alpha, AOmega: Double; ASite, ARemoteRPC, AHSTag: String);
function ReportQualifierType(ReportType: Integer): Integer;
function ImagingParams: String;
function AutoRDV: String;
function HDRActive: String;
procedure PrintReportsToDevice(AReport: string; const Qualifier, Patient,
     ADevice: string; var ErrMsg: string; aComponents: TStringlist;
     ARemoteSiteID, ARemoteQuery, AHSTag: string);
//kt //codex original --> function HSFileLookup(aFile: String; const StartFrom: string;
//kt //codex original -->          Direction: Integer): TStrings;
procedure HSFileLookup(aFile: String; const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26
procedure HSComponentFiles(Dest: TStrings; aComponent: String);
procedure HSSubItems(Dest: TStrings; aItem: String);
procedure HSReportText(Dest: TStrings; aComponents: TStringlist);
procedure HSComponents(Dest: TStrings);
procedure HSABVComponents(Dest: TStrings);
procedure HSDispComponents(Dest: TStrings);
procedure HSComponentSubs(Dest: TStrings; aItem: String);
procedure HealthSummaryCheck(Dest: TStrings; aQualifier: string);
//kt //codex original --> function GetFormattedReport(AReport: string; const Qualifier, Patient: string;
//kt //codex original -->            aComponents: TStringlist; ARemoteSiteID, ARemoteQuery, AHSTag: string): TStrings;
procedure GetFormattedReport(AReport: string; const Qualifier, Patient: string;
         aComponents: TStringlist; ARemoteSiteID, ARemoteQuery, AHSTag: string; Dest: TObject); //kt //codex 11/27/26
//kt 9/11 procedure PrintWindowsReport(ARichEdit: TRichEdit; APageBreak, ATitle: string);
procedure PrintWindowsReport(ARichEdit: TRichEdit; APageBreak, Atitle: string; var ErrMsg: string; IncludeHeader: Boolean = false);  //kt 9/11
 // var ErrMsg: string
function DefaultToWindowsPrinter: Boolean;
procedure PrintGraph(GraphImage: TChart; PageTitle: string);
procedure PrintBitmap(Canvas: TCanvas; DestRect: TRect; Bitmap: TBitmap);
procedure CreatePatientHeader(var HeaderList: TStringList; PageTitle: string);
procedure SaveDefaultPrinter(DefPrinter: string) ;
function GetRemoteStatus(aHandle: string): String;
function GetAdhocLookup: integer;
procedure SetAdhocLookup(aLookup: integer);
procedure GetRemoteData(Dest: TStrings; aHandle: string; aItem: PChar);
procedure ModifyHDRData(Dest: string; aHandle: string; aID: string);
procedure PrintVReports(Dest, ADevice, AHeader: string; AReport: TStringList);
function TMGSendImagingAlert(Recipients : TStringList; Info1 : string; Info2 : string = ''; Level : string = '') : string; //kt added 3/15/17

implementation

uses
  uHTMLTools,  //kt 9/11
  uCore, rCore, Printers, clipbrd, uReports, fReports;

var
  uTree:       TStringList;
  uReportsList:    TStringList;
  uLabReports: TStringList;
  uDateRanges: TStringList;
  uHSTypes:    TStringList;

{ Consults }

procedure ListConsults(Dest: TStrings);
var
  i: Integer;
  x: string;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWCS LIST OF CONSULT REPORTS', [Patient.DFN]);
  //kt //codex original -->   with RPCBrokerV do
  //kt //codex original -->   begin
  //kt //codex original -->     SortByPiece(TStringList(Results), U, 2);
  //kt //codex original -->     InvertStringList(TStringList(Results));
  //kt //codex original -->     SetListFMDateTime('mmm dd,yy', TStringList(Results), U, 2);
  //kt //codex original -->     for i := 0 to Results.Count - 1 do
  //kt //codex original -->     begin
  //kt //codex original -->       x := Results[i];
  //kt //codex original -->       x := Pieces(x, U, 1, 2) + U + Piece(x, U, 3) + '  (' + Piece(x, U, 4) + ')';
  //kt //codex original -->       Results[i] := x;
  //kt //codex original -->     end;
  //kt //codex original -->     FastAssign(Results, Dest);
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWCS LIST OF CONSULT REPORTS', [Patient.DFN]);
    SortByPiece(BrokerResults, U, 2);
    InvertStringList(BrokerResults);
    SetListFMDateTime('mmm dd,yy', BrokerResults, U, 2);
    for i := 0 to BrokerResults.Count - 1 do begin
      x := BrokerResults[i];
      x := Pieces(x, U, 1, 2) + U + Piece(x, U, 3) + '  (' + Piece(x, U, 4) + ')';
      BrokerResults[i] := x;
    end;
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure LoadConsultText(Dest: TStrings; IEN: Integer);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('ORWCS REPORT TEXT', [Patient.DFN, IEN]);
  //kt //codex original --> QuickCopy(RPCBrokerV.Results,Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWCS REPORT TEXT', [Patient.DFN, IEN]);
    QuickCopy(BrokerResults,Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

{ Reports }

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure ExtractSection(Dest: TStrings; const Section: string; Mixed: Boolean);
//kt //codex original --> var
//kt //codex original -->   i: Integer;
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->   begin
//kt //codex original -->     i := -1;
//kt //codex original -->     repeat Inc(i) until (i = Results.Count) or (Results[i] = Section);
//kt //codex original -->     Inc(i);
//kt //codex original -->     while (i < Results.Count) and (Results[i] <> '$$END') do
//kt //codex original -->     begin
//kt //codex original -->       {if (Pos('OR_ECS',UpperCase(Results[i]))>0) and (not uECSReport.ECSPermit) then
//kt //codex original -->       begin
//kt //codex original -->         Inc(i);
//kt //codex original -->         Continue;
//kt //codex original -->       end;}
//kt //codex original -->       if Mixed = true then
//kt //codex original -->         Dest.Add(MixedCase(Results[i]))
//kt //codex original -->       else
//kt //codex original -->         Dest.Add(Results[i]);
//kt //codex original -->       Inc(i);
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original --> end;
procedure ExtractSection(Dest, BrokerResults: TStrings; const Section: string; Mixed: Boolean); //kt //codex 11/27/26 -- begin mod --
var
  i: Integer;
begin
  i := -1;
  repeat Inc(i) until (i = BrokerResults.Count) or (BrokerResults[i] = Section);
  Inc(i);
  while (i < BrokerResults.Count) and (BrokerResults[i] <> '$$END') do begin
    {if (Pos('OR_ECS',UpperCase(BrokerResults[i]))>0) and (not uECSReport.ECSPermit) then
    begin
      Inc(i);
      Continue;
    end;}
    if Mixed then begin
      Dest.Add(MixedCase(BrokerResults[i]));
    end else begin
      Dest.Add(BrokerResults[i]);
    end;
    Inc(i);
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure LoadReportLists;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWRP REPORT LISTS', [nil]);
//kt //codex original -->   uDateRanges := TStringList.Create;
//kt //codex original -->   uHSTypes    := TStringList.Create;
//kt //codex original -->   uReportsList    := TStringList.Create;
//kt //codex original -->   ExtractSection(uDateRanges, '[DATE RANGES]', true);
//kt //codex original -->   ExtractSection(uHSTypes,    '[HEALTH SUMMARY TYPES]', true);
//kt //codex original -->   ExtractSection(uReportsList,    '[REPORT LIST]', true);
//kt //codex original --> end;
procedure LoadReportLists; //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWRP REPORT LISTS', [nil]);
    uDateRanges := TStringList.Create;
    uHSTypes    := TStringList.Create;
    uReportsList    := TStringList.Create;
    ExtractSection(uDateRanges, BrokerResults, '[DATE RANGES]', true);
    ExtractSection(uHSTypes, BrokerResults,    '[HEALTH SUMMARY TYPES]', true);
    ExtractSection(uReportsList, BrokerResults,    '[REPORT LIST]', true);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure LoadLabReportLists;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWRP LAB REPORT LISTS', [nil]);
//kt //codex original -->   uLabReports  := TStringList.Create;
//kt //codex original -->   ExtractSection(uLabReports, '[LAB REPORT LIST]', true);
//kt //codex original --> end;
procedure LoadLabReportLists; //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWRP LAB REPORT LISTS', [nil]);
    uLabReports  := TStringList.Create;
    ExtractSection(uLabReports, BrokerResults, '[LAB REPORT LIST]', true);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure LoadTree(Tab: String);
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWRP3 EXPAND COLUMNS', [Tab]);
//kt //codex original -->   uTree    := TStringList.Create;
//kt //codex original -->   ExtractSection(uTree, '[REPORT LIST]', false);
//kt //codex original --> end;
procedure LoadTree(Tab: String); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWRP3 EXPAND COLUMNS', [Tab]);
    uTree    := TStringList.Create;
    ExtractSection(uTree, BrokerResults, '[REPORT LIST]', false);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure ListReports(Dest: TStrings);
var
  i: Integer;
begin
  if uTree = nil
    then LoadTree('REPORTS')
  else
    begin
      uTree.Clear;
      LoadTree('REPORTS');
    end;
  for i := 0 to uTree.Count - 1 do Dest.Add(Pieces(uTree[i], '^', 1, 20));
end;

procedure ListLabReports(Dest: TStrings);
var
  i: integer;
begin
  {if uLabreports = nil then LoadLabReportLists;
  for i := 0 to uLabReports.Count - 1 do Dest.Add(Pieces(uLabReports[i], U, 1, 10)); }
  if uTree = nil
    then LoadTree('LABS')
  else
    begin
      uTree.Clear;
      LoadTree('LABS');
    end;
  for i := 0 to uTree.Count - 1 do Dest.Add(Pieces(uTree[i], '^', 1, 20));
end;

procedure ListReportDateRanges(Dest: TStrings);
begin
  if uDateRanges = nil then LoadReportLists;
  FastAssign(uDateRanges, Dest);
end;

procedure ListHealthSummaryTypes(Dest: TStrings);
begin
  if uHSTypes = nil then LoadReportLists;
  MixedCaseList(uHSTypes);
  FastAssign(uHSTypes, Dest);
end;

procedure HealthSummaryCheck(Dest: TStrings; aQualifier: string);

begin
  if aQualifier = '1' then
    begin
      ListHealthSummaryTypes(Dest);
    end;
end;

procedure ColumnHeaders(Dest: TStrings; AReportType: String);
begin
  //kt //codex original --> CallV('ORWRP COLUMN HEADERS',[AReportType]);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
  tCallV(Dest, 'ORWRP COLUMN HEADERS',[AReportType]); //kt //codex 11/27/26
end;

procedure SaveColumnSizes(aColumn: String);
begin
  CallV('ORWCH SAVECOL', [aColumn]);
end;

procedure ListImagingExams(Dest: TStrings);
//kt 11/1/21 moved bulk of this original function to ListImagingExamsForDFN
//   to allow getting report for any DFN
begin
  ListImagingExamsForDFN(Dest, Patient.DFN);
{
var
  x: string;
  i: Integer;
begin
  CallV('ORWRA IMAGING EXAMS1', [Patient.DFN]);
  with RPCBrokerV do
  begin
    SetListFMDateTime('mm/dd/yyyy hh:nn', TStringList(Results), U, 3);
    for i := 0 to Results.Count - 1 do
    begin
      x := Results[i];
      if Piece(x,U,7) = 'Y' then SetPiece(x,U,7, ' - Abnormal');
        x := Piece(x,U,1) + U + 'i' + Pieces(x,U,2,3)+ U + Piece(x,U,4)
             + U + Piece(x,U,6)  + Piece(x,U,7) + U
             + MixedCase(Piece(Piece(x,U,9),'~',2)) + U + Piece(x,U,5) +  U + '[+]'
             + U + Pieces(x, U, 15,17);
(*      x := Piece(x,U,1) + U + 'i' + Pieces(x,U,2,3)+ U + Piece(x,U,4)
        + U + Piece(x,U,6) + Piece(x,U,7) + U + Piece(x,U,5) +  U + '[+]' + U + Piece(x, U, 15);*)
      Results[i] := x;
    end;
    FastAssign(Results, Dest);
  end;
}
end;

procedure ListImagingExamsForDFN(Dest: TStrings; DFN : string); //kt 11/1/21 split from ListImagingExams above.
var
  x: string;
  i: Integer;
  DataMode : string;

  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt original 8/24/26 --> CallV('ORWRA IMAGING EXAMS1', [DFN]);
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('TMG TIU RAD/PROC EXAMS', [DFN]);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'TMG TIU RAD/PROC EXAMS', [DFN]);

  {  EXAMPLE return data   -- SEE ALSO BELOW.
    Family Phys of Greeneville;777^6778973.86615-1^3221026.13375^CT ABDOMEN PELVIS W CONTRAST^64^Electronically Filed^^7252^9~COMPLETE^LAUGHLIN RADIOLOGY DEPT^RAD~GENERAL RADIOLOGY^^72193^^N^^
    Family Phys of Greeneville;777^6779477.8881-1^3220522.1118^US LEG DUPLEX BILATERAL VENOUS^2^Electronically Filed^^6204^9~COMPLETE^LAUGHLIN RADIOLOGY DEPT^RAD~GENERAL RADIOLOGY^^93970^^N^^
    Family Phys of Greeneville;777^6779482.8196-1^3220517.1803^CT ABDOMEN PELVIS W CONTRAST^53^Electronically Filed^^6182^9~COMPLETE^LAUGHLIN RADIOLOGY DEPT^RAD~GENERAL RADIOLOGY^^72193^^N^^
    Family Phys of Greeneville;777^6779482.868658-1^3220517.131242^XR ABDOMEN 1 VIEW KUB^45^Electronically Filed^^6178^9~COMPLETE^LAUGHLIN RADIOLOGY DEPT^RAD~GENERAL RADIOLOGY^^74000^^N^^
    Family Phys of Greeneville;777^6779489.919253-1^3220510.080647^CT ABDOMEN PELVIS WOW CONTRAST^39^Electronically Filed^^6126^9~COMPLETE^LAUGHLIN RADIOLOGY DEPT^RAD~GENERAL RADIOLOGY^^74178^^N^^

    Breakdown of 1 line:
    piece #     Usage    Format          Example
    1           Site     SiteName;#      Family Phys of Greeneville;777^
    2           ExamID   IDT-CaseIEN     6779489.919253-1^
    3           Exam DT  Exam FMD    T   3220510.080647^
    4     ProcedureName  Free Text       CT ABDOMEN PELVIS WOW CONTRAST^
    5          Case#     #               39^
    6          Status    Free Text       Electronically Filed^
    7          Severity  Y or Null       ^                <-- (i.e. Is it an abnormal result?)
    8            ?                       6126^
    9            ?                       9~COMPLETE^
    10           ?                       LAUGHLIN RADIOLOGY DEPT^
    11           ?                       RAD~GENERAL RADIOLOGY^
    12           ?                       ^
    13           ?                       74178^
    14           ?                       ^
    15           ?                       N^
    16           ?                       ^
    ...
    20          MODE     RAD or TIU      Specifies format of data line <--- //kt added 8/24/26

    NOTE: With change from ORWRA IMAGING EXAMS1 --> TMG TIU RAD/PROC EXAMS, additional information is returned, sorted in reverse chronological order.
    For example:

    799039^RAD REPORT (IMAGE)^3240726.01^^^^^^^^^^^^^^^^^TIU
    Family Phys of Greeneville;777^6759674.8454-1^3240325.1545^XR TOE RIGHT 2 VIEW +^110572^Electronically Filed^^10795^9~COMPLETE^LAUGHLIN RADIOLOGY DEPT^RAD~GENERAL RADIOLOGY^^73660^^N^^^^^RAD"
    786017^RAD REPORT (IMAGE)^3240325.01^^^^^^^^^^^^^^^^^TIU"

    Notice that piece 20 is 'TIU' for entries showing TIU note titles (scanned images of rad reports), or 'RAD' for traditional rad study reports.
    Format of additional information
    Breakdown of 1 line:
    piece #     Usage         Format          Example
    1           IEN 8925        #             786017
    2           Title         string          RAD REPORT (IMAGE)
    3           Ref Date       FMDT           3240726.01
    ...
    20          MODE          RAD or TIU      Specifies format of data line <--- //kt added 8/24/26
  }

    //kt //codex 11/27/26 -- prior code below --
    //kt //codex original -->   with RPCBrokerV do begin
    //kt //codex original -->     SetListFMDateTime('mm/dd/yyyy hh:nn', TStringList(Results), U, 3);
    //kt //codex original -->     for i := 0 to Results.Count - 1 do begin
    //kt //codex original -->       x := Results[i];
    //kt //codex original -->       DataMode := Piece(x,U,20);        //kt
    //kt //codex original -->       if DataMode = 'TIU' then begin  //kt
    //kt //codex original -->         //Put future manipulation here if needed.  Nothing for now...  //kt
    //kt //codex original -->       end else if DataMode = 'RAD' then begin  //kt
    //kt //codex original -->         if Piece(x,U,7) = 'Y' then SetPiece(x,U,7, ' - Abnormal');
    //kt //codex original -->         x := Piece(x,U,1) + U +                          //SiteName;#
    //kt //codex original -->              'i' + Pieces(x,U,2,3)+ U +                  //'i'IDT-CaseIEN^Exam FMDT
    //kt //codex original -->              Piece(x,U,4) + U +                          //ProcedureName
    //kt //codex original -->              Piece(x,U,6) + Piece(x,U,7) + U +           //Status - [Abnormal]
    //kt //codex original -->              MixedCase(Piece(Piece(x,U,9),'~',2)) + U +  //e.g. COMPLETE
    //kt //codex original -->              Piece(x,U,5) +  U +                         //Case#
    //kt //codex original -->              '[+]' + U +                                 //[+]
    //kt //codex original -->              Pieces(x, U, 15,17);                        //?
    //kt //codex original -->   (*      x := Piece(x,U,1) + U + 'i' + Pieces(x,U,2,3)+ U + Piece(x,U,4)
    //kt //codex original -->           + U + Piece(x,U,6) + Piece(x,U,7) + U + Piece(x,U,5) +  U + '[+]' + U + Piece(x, U, 15);*)
    //kt //codex original -->           SetPiece(x, U, 20, 'RAD');  //kt
    //kt //codex original -->       end;
    //kt //codex original -->       Results[i] := x;
    //kt //codex original -->     end;
    //kt //codex original -->     FastAssign(Results, Dest);
    //kt //codex original -->   end;
    SetListFMDateTime('mm/dd/yyyy hh:nn', BrokerResults, U, 3);
    for i := 0 to BrokerResults.Count - 1 do begin
      x := BrokerResults[i];
      DataMode := Piece(x,U,20);        //kt
      if DataMode = 'TIU' then begin  //kt
        //Put future manipulation here if needed.  Nothing for now...  //kt
      end else if DataMode = 'RAD' then begin  //kt
        if Piece(x,U,7) = 'Y' then SetPiece(x,U,7, ' - Abnormal');
        x := Piece(x,U,1) + U +                          //SiteName;#
             'i' + Pieces(x,U,2,3)+ U +                  //'i'IDT-CaseIEN^Exam FMDT
             Piece(x,U,4) + U +                          //ProcedureName
             Piece(x,U,6) + Piece(x,U,7) + U +           //Status - [Abnormal]
             MixedCase(Piece(Piece(x,U,9),'~',2)) + U +  //e.g. COMPLETE
             Piece(x,U,5) +  U +                         //Case#
             '[+]' + U +                                 //[+]
             Pieces(x, U, 15,17);                        //?
  (*      x := Piece(x,U,1) + U + 'i' + Pieces(x,U,2,3)+ U + Piece(x,U,4)
          + U + Piece(x,U,6) + Piece(x,U,7) + U + Piece(x,U,5) +  U + '[+]' + U + Piece(x, U, 15);*)
          SetPiece(x, U, 20, 'RAD');  //kt
      end;
      BrokerResults[i] := x;
    end;
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListProcedures(Dest: TStrings);
var
  x,sdate: string;
  i: Integer;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWMC PATIENT PROCEDURES1', [Patient.DFN]);
  //kt //codex original -->   with RPCBrokerV do
  //kt //codex original -->   begin
  //kt //codex original -->     for i := 0 to Results.Count - 1 do
  //kt //codex original -->     begin
  //kt //codex original -->       x := Results[i];
  //kt //codex original -->       if length(piece(x, U, 8)) > 0 then
  //kt //codex original -->         begin
  //kt //codex original -->           sdate := ShortDateStrToDate(piece(piece(x, U, 8),'@',1)) + ' ' + piece(piece(x, U, 8),'@',2);
  //kt //codex original -->         end;
  //kt //codex original -->       x := Piece(x, U, 1) + U + 'i' + Piece(x, U, 2) + U + sdate + U + Piece(x, U, 3) + U + Piece(x, U, 9) + '^[+]';
  //kt //codex original -->       Results[i] := x;
  //kt //codex original -->     end;
  //kt //codex original -->     FastAssign(Results, Dest);
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWMC PATIENT PROCEDURES1', [Patient.DFN]);
    for i := 0 to BrokerResults.Count - 1 do begin
      x := BrokerResults[i];
      if length(piece(x, U, 8)) > 0 then
        begin
          sdate := ShortDateStrToDate(piece(piece(x, U, 8),'@',1)) + ' ' + piece(piece(x, U, 8),'@',2);
        end;
      x := Piece(x, U, 1) + U + 'i' + Piece(x, U, 2) + U + sdate + U + Piece(x, U, 3) + U + Piece(x, U, 9) + '^[+]';
      BrokerResults[i] := x;
    end;
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListNutrAssessments(Dest: TStrings);
var
  x: string;
  i: Integer;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWRP1 LISTNUTR', [Patient.DFN]);
  //kt //codex original -->   with RPCBrokerV do
  //kt //codex original -->   begin
  //kt //codex original -->     for i := 0 to Results.Count - 1 do
  //kt //codex original -->       begin
  //kt //codex original -->         x := Results[i];
  //kt //codex original -->         x := Piece(x, U, 1) + U + 'i' + Piece(x, U, 3) + U + Piece(x, U, 3);
  //kt //codex original -->         Results[i] := x;
  //kt //codex original -->       end;
  //kt //codex original -->     FastAssign(Results, Dest);
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWRP1 LISTNUTR', [Patient.DFN]);
    for i := 0 to BrokerResults.Count - 1 do begin
        x := BrokerResults[i];
        x := Piece(x, U, 1) + U + 'i' + Piece(x, U, 3) + U + Piece(x, U, 3);
        BrokerResults[i] := x;
      end;
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure ListSurgeryReports(Dest: TStrings);
{ returns a list of surgery cases for a patient, without documents}
//Facility^Case #^Date/Time of Operation^Operative Procedure^Surgeon name)
var
  i: integer;
  x, AFormat: string;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWSR RPTLIST', [Patient.DFN]);
  //kt //codex original -->   with RPCBrokerV do
  //kt //codex original -->    begin
  //kt //codex original -->     for i := 0 to Results.Count - 1 do
  //kt //codex original -->       begin
  //kt //codex original -->         x := Results[i];
  //kt //codex original -->         if Piece(Piece(x, U, 3), '.', 2) = '' then AFormat := 'mm/dd/yyyy' else AFormat := 'mm/dd/yyyy hh:nn';
  //kt //codex original -->         x := Piece(x, U, 1) + U + 'i' + Piece(x, U, 2) + U + FormatFMDateTimeStr(AFormat, Piece(x, U, 3))+ U +
  //kt //codex original -->              Piece(x, U, 4)+ U + Piece(x, U, 5);
  //kt //codex original -->         if Piece(Results[i], U, 6) = '+' then x := x + '^[+]';
  //kt //codex original -->         Results[i] := x;
  //kt //codex original -->       end;
  //kt //codex original -->     FastAssign(Results, Dest);
  //kt //codex original -->   end;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWSR RPTLIST', [Patient.DFN]);
    for i := 0 to BrokerResults.Count - 1 do begin
        x := BrokerResults[i];
        if Piece(Piece(x, U, 3), '.', 2) = '' then AFormat := 'mm/dd/yyyy' else AFormat := 'mm/dd/yyyy hh:nn';
        x := Piece(x, U, 1) + U + 'i' + Piece(x, U, 2) + U + FormatFMDateTimeStr(AFormat, Piece(x, U, 3))+ U +
             Piece(x, U, 4)+ U + Piece(x, U, 5);
        if Piece(BrokerResults[i], U, 6) = '+' then x := x + '^[+]';
        BrokerResults[i] := x;
      end;
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure LoadReportText(Dest: TStrings; ReportType: string; const Qualifier: string; ARpc, AHSTag: string);
//kt 11/1/21 split out function below to allow calling for other DFN's
begin
  LoadReportTextForDFN(Dest, Patient.DFN, ReportType, Qualifier, ARpc, AHSTag);
{
var
  HSType, DaysBack, ExamID, MaxOcc, AReport, x: string;
  Alpha, Omega, Trans: double;
begin
  HSType := '';
  DaysBack := '';
  ExamID := '';
  Alpha := 0;
  Omega := 0;
  if CharAt(Qualifier, 1) = 'T' then
    begin
      Alpha := StrToFMDateTime(Piece(Qualifier,';',1));
      Omega := StrToFMDateTime(Piece(Qualifier,';',2));
      if Alpha > Omega then
        begin
          Trans := Omega;
          Omega := Alpha;
          Alpha := Trans;
        end;
      MaxOcc := Piece(Qualifier,';',3);
      SetPiece(AHSTag,';',4,MaxOcc);
    end;
  if CharAt(Qualifier, 1) = 'd' then
    begin
      MaxOcc := Piece(Qualifier,';',2);
      SetPiece(AHSTag,';',4,MaxOcc);
      x := Piece(Qualifier,';',1);
      DaysBack := Copy(x, 2, Length(x));
    end;
  if CharAt(Qualifier, 1) = 'h' then HSType   := Copy(Qualifier, 2, Length(Qualifier));
  if CharAt(Qualifier, 1) = 'i' then ExamID   := Copy(Qualifier, 2, Length(Qualifier));
  AReport := ReportType + '~' + AHSTag;
  if Length(ARpc) > 0 then
    begin
      CallV(ARpc, [Patient.DFN, AReport, HSType, DaysBack, ExamID, Alpha, Omega]);
      QuickCopy(RPCBrokerV.Results,Dest);
    end
  else
    begin
      Dest.Add('RPC is missing from report definition (file 101.24).');
      Dest.Add('Please contact Technical Support.');
    end;
}
end;

procedure LoadReportTextForDFN(Dest: TStrings; ADFN : string; ReportType: string; const Qualifier: string; ARpc, AHSTag: string);
//kt added procedure 11/1/21.  The only difference here is that Patient.DFN was changed to ADFN
//kt added documentation below.
//Inputs:  Dest -- OUT object for loading report into
//         ADFN -- patient IEN
//         ReportType: Combined with AHSTag and passed to server as ReportID:  ReportType~AHSTag
//           Server code comments:
//             <Unique report ID>;<Remote ID>~<HSComponent for listview> (ent;rtn;0;MaxOcc) or text (ent;rtn;#component;MaxOcc)
//           ReportID is .02 field (ID) in OE/RR REPORT file.   Format:
//             [L:]IDEntry[:IgnoredText]    Note: [...] means optional part
//             Optional prefix with "L:" forces TAB to L (for LABS)
//         Qualifier: Format:  Code+Data.
//           <T><StartDT>;<EndDT>;<MaxOcc>
//           <d><DaysBack>;<MaxOcc>
//           <h><HSType>
//           <i><ExamID>
//         ARpc -- RPC name of report to get
//         AHSTag -- "HS" = Health Summary
var
  HSType, DaysBack, ExamID, MaxOcc, AReport, x: string;
  Alpha, Omega, Trans: double;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  HSType := '';
  DaysBack := '';
  ExamID := '';
  Alpha := 0;
  Omega := 0;
  if CharAt(Qualifier, 1) = 'T' then begin
    Alpha := StrToFMDateTime(piece(Qualifier,';',1));
    Omega := StrToFMDateTime(Piece(Qualifier,';',2));
    if Alpha > Omega then begin
      Trans := Omega;
      Omega := Alpha;
      Alpha := Trans;
    end;
    MaxOcc := Piece(Qualifier,';',3);
    SetPiece(AHSTag,';',4,MaxOcc);
  end;
  if CharAt(Qualifier, 1) = 'd' then begin
    MaxOcc := Piece(Qualifier,';',2);
    SetPiece(AHSTag,';',4,MaxOcc);
    x := Piece(Qualifier,';',1);
    DaysBack := Copy(x, 2, Length(x));
  end;
  if LeftStr(Qualifier, 3) = 'TMG' then begin
    Alpha := StrToFloat(piece2(piece(Qualifier,';',1),'TMG',2));
    Omega := StrToFloat(Piece(Qualifier,';',2));
  end;
  if CharAt(Qualifier, 1) = 'h' then HSType   := Copy(Qualifier, 2, Length(Qualifier));
  if CharAt(Qualifier, 1) = 'i' then ExamID   := Copy(Qualifier, 2, Length(Qualifier));
  AReport := ReportType + '~' + AHSTag;
  if Length(ARpc) > 0 then begin
    //Server RPC documentation:  (//kt added)
    // DFN=Patient DFN ; ICN for remote sites
    // RPTID=Unique report ID_";"_Remote ID_"~"_HSComponent for listview (ent;rtn;0;MaxOcc) or text (ent;rtn;#component;MaxOcc)
    // HSTYPE=Health Sum Type
    // DTRANGE=# days back from today
    // EXAMID=Rad exam ID
    // ALPHA=Start date
    // OMEGA=End date
    //kt //codex original --> CallV(ARpc, [ADFN, AReport, HSType, DaysBack, ExamID, Alpha, Omega]); //kt Patient.DFN changed to ADFN 11/1/21
    //kt //codex original --> QuickCopy(RPCBrokerV.Results,Dest);
    BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
    try
      tCallV(BrokerResults, ARpc, [ADFN, AReport, HSType, DaysBack, ExamID, Alpha, Omega]); //kt Patient.DFN changed to ADFN 11/1/21
      QuickCopy(BrokerResults,Dest);
    finally
      BrokerResults.Free;
    end; //kt //codex 11/27/26 -- end mod --
  end else begin
    Dest.Add('RPC is missing from report definition (file 101.24).');
    Dest.Add('Please contact Technical Support.');
  end;
end;

procedure RemoteQueryAbortAll;
begin
  CallV('XWB DEFERRED CLEARALL',[nil]);
end;

procedure RemoteQuery(Dest: TStrings; AReportType: string; AHSType, ADaysback,
            AExamID: string; Alpha, AOmega: Double; ASite, ARemoteRPC, AHSTag: String);
var
  AReport: string;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  AReport := AReportType + ';1' + '~' + AHSTag;
  if length(AHSType) > 0 then
    AHSType := piece(AHSType,':',1) + ';' + piece(AHSType,':',2);  //format for backward compatibility
  //kt //codex original --> CallV('XWB REMOTE RPC', [ASite, ARemoteRPC, 0, Patient.DFN + ';' + Patient.ICN,
  //kt //codex original --> AReport, AHSType, ADaysBack, AExamID, Alpha, AOmega]);
  //kt //codex original --> QuickCopy(RPCBrokerV.Results,Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'XWB REMOTE RPC', [ASite, ARemoteRPC, 0, Patient.DFN + ';' + Patient.ICN,
            AReport, AHSType, ADaysBack, AExamID, Alpha, AOmega]);
    QuickCopy(BrokerResults,Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure DirectQuery(Dest: TStrings; AReportType: string; AHSType, ADaysback,
            AExamID: string; Alpha, AOmega: Double; ASite, ARemoteRPC, AHSTag: String);
var
  AReport: string;
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  AReport := AReportType + ';1' + '~' + AHSTag;
  if length(AHSType) > 0 then
    AHSType := piece(AHSType,':',1) + ';' + piece(AHSType,':',2);  //format for backward compatibility
  //kt //codex original --> CallV('XWB DIRECT RPC', [ASite, ARemoteRPC, 0, Patient.DFN + ';' + Patient.ICN,
  //kt //codex original --> AReport, AHSType, ADaysBack, AExamID, Alpha, AOmega]);
  //kt //codex original --> QuickCopy(RPCBrokerV.Results,Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'XWB DIRECT RPC', [ASite, ARemoteRPC, 0, Patient.DFN + ';' + Patient.ICN,
            AReport, AHSType, ADaysBack, AExamID, Alpha, AOmega]);
    QuickCopy(BrokerResults,Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

function ReportQualifierType(ReportType: Integer): Integer;
var
  i: Integer;
begin
  Result := 0;
  for i := 0 to uReportsList.Count - 1 do
    if StrToIntDef(Piece(uReportsList[i], U, 1), 0) = ReportType
      then Result := StrToIntDef(Piece(uReportsList[i], U, 3), 0);
end;

function ImagingParams: String;
begin
  Result := sCallV('ORWTPD GETIMG',[nil]);
end;

function AutoRDV: String;
begin
  Result := sCallV('ORWCIRN AUTORDV', [nil]);
end;

function HDRActive: String;
begin
  Result := sCallV('ORWCIRN HDRON', [nil]);
end;

procedure PrintVReports(Dest, ADevice, AHeader: string; AReport: TStringList);
begin
  CallV('ORWRP PRINT V REPORT', [ADevice, Patient.DFN, AHeader, AReport]);
end;

procedure PrintReportsToDevice(AReport: string; const Qualifier, Patient, ADevice: string;
 var ErrMsg: string; aComponents: TStringlist; ARemoteSiteID, ARemoteQuery, AHSTag: string);
{ prints a report on the selected device }
var
  HSType, DaysBack, ExamID, MaxOcc, ARpt, x: string;
  Alpha, Omega: double;
  j: integer;
  RemoteHandle,Report: string;
  aHandles: TStringlist;
begin
  HSType := '';
  DaysBack := '';
  ExamID := '';
  Alpha := 0;
  Omega := 0;
  aHandles := TStringList.Create;
  if CharAt(Qualifier, 1) = 'T' then
    begin
      Alpha := StrToFMDateTime(Piece(Qualifier,';',1));
      Omega := StrToFMDateTime(Piece(Qualifier,';',2));
      MaxOcc := Piece(Qualifier,';',3);
      SetPiece(AHSTag,';',4,MaxOcc);
    end;
  if CharAt(Qualifier, 1) = 'd' then
    begin
      MaxOcc := Piece(Qualifier,';',2);
      SetPiece(AHSTag,';',4,MaxOcc);
      x := Piece(Qualifier,';',1);
      DaysBack := Copy(x, 2, Length(x));
    end;
  if CharAt(Qualifier, 1) = 'h' then HSType   := Copy(Qualifier, 2, Length(Qualifier));
  if CharAt(Qualifier, 1) = 'i' then ExamID   := Copy(Qualifier, 2, Length(Qualifier));
  if Length(ARemoteSiteID) > 0 then
    begin
      RemoteHandle := '';
      for j := 0 to RemoteReports.Count - 1 do
        begin
          Report := TRemoteReport(RemoteReports.ReportList.Items[j]).Report;
          if Report = ARemoteQuery then
            begin
              RemoteHandle := TRemoteReport(RemoteReports.ReportList.Items[j]).Handle
                + '^' + Pieces(Report,'^',9,10);
              break;
            end;
        end;
      if Length(RemoteHandle) > 1 then
        with RemoteSites.SiteList do
            aHandles.Add(ARemoteSiteID + '^' + RemoteHandle);
    end;
  ARpt := AReport + '~' + AHSTag;
  if aHandles.Count > 0 then
    begin
      ErrMsg := sCallV('ORWRP PRINT REMOTE REPORT',[ADevice, Patient, ARpt, aHandles]);
      if Piece(ErrMsg, U, 1) = '0' then ErrMsg := '' else ErrMsg := Piece(ErrMsg, U, 2);
    end
  else
    begin
      ErrMsg := sCallV('ORWRP PRINT REPORT',[ADevice, Patient, ARpt, HSType,
        DaysBack, ExamID, aComponents, Alpha, Omega]);
      if Piece(ErrMsg, U, 1) = '0' then ErrMsg := '' else ErrMsg := Piece(ErrMsg, U, 2);
    end;
  aHandles.Clear;
  aHandles.Free;
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function GetFormattedReport(AReport: string; const Qualifier, Patient: string;
//kt //codex original -->          aComponents: TStringlist; ARemoteSiteID, ARemoteQuery, AHSTag: string): TStrings;
//kt //codex original --> { prints a report on the selected device }
//kt //codex original --> var
//kt //codex original -->   HSType, DaysBack, ExamID, MaxOcc, ARpt, x: string;
//kt //codex original -->   Alpha, Omega: double;
//kt //codex original -->   j: integer;
//kt //codex original -->   RemoteHandle,Report: string;
//kt //codex original -->   aHandles: TStringlist;
//kt //codex original --> begin
//kt //codex original -->   HSType := '';
//kt //codex original -->   DaysBack := '';
//kt //codex original -->   ExamID := '';
//kt //codex original -->   Alpha := 0;
//kt //codex original -->   Omega := 0;
//kt //codex original -->   aHandles := TStringList.Create;
//kt //codex original -->   if CharAt(Qualifier, 1) = 'T' then
//kt //codex original -->     begin
//kt //codex original -->       Alpha := StrToFMDateTime(Piece(Qualifier,';',1));
//kt //codex original -->       Omega := StrToFMDateTime(Piece(Qualifier,';',2));
//kt //codex original -->       MaxOcc := Piece(Qualifier,';',3);
//kt //codex original -->       SetPiece(AHSTag,';',4,MaxOcc);
//kt //codex original -->     end;
//kt //codex original -->   if CharAt(Qualifier, 1) = 'd' then
//kt //codex original -->     begin
//kt //codex original -->       MaxOcc := Piece(Qualifier,';',2);
//kt //codex original -->       SetPiece(AHSTag,';',4,MaxOcc);
//kt //codex original -->       x := Piece(Qualifier,';',1);
//kt //codex original -->       DaysBack := Copy(x, 2, Length(x));
//kt //codex original -->     end;
//kt //codex original -->   if CharAt(Qualifier, 1) = 'h' then HSType   := Copy(Qualifier, 2, Length(Qualifier));
//kt //codex original -->   if CharAt(Qualifier, 1) = 'i' then ExamID   := Copy(Qualifier, 2, Length(Qualifier));
//kt //codex original -->   if Length(ARemoteSiteID) > 0 then
//kt //codex original -->     begin
//kt //codex original -->       RemoteHandle := '';
//kt //codex original -->       for j := 0 to RemoteReports.Count - 1 do
//kt //codex original -->         begin
//kt //codex original -->           Report := TRemoteReport(RemoteReports.ReportList.Items[j]).Report;
//kt //codex original -->           if Report = ARemoteQuery then
//kt //codex original -->             begin
//kt //codex original -->               RemoteHandle := TRemoteReport(RemoteReports.ReportList.Items[j]).Handle
//kt //codex original -->                 + '^' + Pieces(Report,'^',9,10);
//kt //codex original -->               break;
//kt //codex original -->             end;
//kt //codex original -->         end;
//kt //codex original -->       if Length(RemoteHandle) > 1 then
//kt //codex original -->         with RemoteSites.SiteList do
//kt //codex original -->             aHandles.Add(ARemoteSiteID + '^' + RemoteHandle);
//kt //codex original -->     end;
//kt //codex original -->   ARpt := AReport + '~' + AHSTag;
//kt //codex original -->   if aHandles.Count > 0 then
//kt //codex original -->     begin
//kt //codex original -->       CallV('ORWRP PRINT WINDOWS REMOTE',[Patient, ARpt, aHandles]);
//kt //codex original -->       Result := RPCBrokerV.Results;
//kt //codex original -->     end
//kt //codex original -->   else
//kt //codex original -->     begin
//kt //codex original -->       CallV('ORWRP PRINT WINDOWS REPORT',[Patient, ARpt, HSType,
//kt //codex original -->         DaysBack, ExamID, aComponents, Alpha, Omega]);
//kt //codex original -->       Result := RPCBrokerV.Results;
//kt //codex original -->     end;
//kt //codex original -->   aHandles.Clear;
//kt //codex original -->   aHandles.Free;
//kt //codex original --> end;
procedure GetFormattedReport(AReport: string; const Qualifier, Patient: string;
         aComponents: TStringlist; ARemoteSiteID, ARemoteQuery, AHSTag: string; Dest: TObject); //kt //codex 11/27/26 -- begin mod --
{ prints a report on the selected device }
var
  HSType, DaysBack, ExamID, MaxOcc, ARpt, x: string;
  Alpha, Omega: double;
  j: integer;
  RemoteHandle,Report: string;
  aHandles: TStringlist;
  BrokerResults: TStringList;
begin
  HSType := '';
  DaysBack := '';
  ExamID := '';
  Alpha := 0;
  Omega := 0;
  BrokerResults := TStringList.Create;
  try
    aHandles := TStringList.Create;
    try
      if CharAt(Qualifier, 1) = 'T' then begin
          Alpha := StrToFMDateTime(Piece(Qualifier,';',1));
          Omega := StrToFMDateTime(Piece(Qualifier,';',2));
          MaxOcc := Piece(Qualifier,';',3);
          SetPiece(AHSTag,';',4,MaxOcc);
        end;
      if CharAt(Qualifier, 1) = 'd' then begin
          MaxOcc := Piece(Qualifier,';',2);
          SetPiece(AHSTag,';',4,MaxOcc);
          x := Piece(Qualifier,';',1);
          DaysBack := Copy(x, 2, Length(x));
        end;
      if CharAt(Qualifier, 1) = 'h' then begin
        HSType   := Copy(Qualifier, 2, Length(Qualifier));
      end;
      if CharAt(Qualifier, 1) = 'i' then begin
        ExamID   := Copy(Qualifier, 2, Length(Qualifier));
      end;
      if Length(ARemoteSiteID) > 0 then begin
          RemoteHandle := '';
          for j := 0 to RemoteReports.Count - 1 do begin
              Report := TRemoteReport(RemoteReports.ReportList.Items[j]).Report;
              if Report = ARemoteQuery then begin
                  RemoteHandle := TRemoteReport(RemoteReports.ReportList.Items[j]).Handle
                    + '^' + Pieces(Report,'^',9,10);
                  break;
                end;
            end;
          if Length(RemoteHandle) > 1 then
            with RemoteSites.SiteList do
                aHandles.Add(ARemoteSiteID + '^' + RemoteHandle);
        end;
      ARpt := AReport + '~' + AHSTag;
      if aHandles.Count > 0 then begin
          tCallV(BrokerResults, 'ORWRP PRINT WINDOWS REMOTE',[Patient, ARpt, aHandles]);
        end else begin
          tCallV(BrokerResults, 'ORWRP PRINT WINDOWS REPORT',[Patient, ARpt, HSType,
            DaysBack, ExamID, aComponents, Alpha, Omega]);
        end;
    finally
      aHandles.Free;
    end;
    QuickCopy(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function DefaultToWindowsPrinter: Boolean;
begin
  Result := (StrToIntDef(sCallV('ORWRP WINPRINT DEFAULT',[]), 0) > 0);
end;

procedure PrintWindowsReport(ARichEdit: TRichEdit; APageBreak, Atitle: string; var ErrMsg: string; IncludeHeader: Boolean = false);
var
  i, j, x, y, LineHeight: integer;
  aGoHead: string;
  aHeader: TStringList;
const
  TX_ERR_CAP = 'Print Error';
  TX_FONT_SIZE = 10;
  TX_FONT_NAME = 'Courier New';
begin
  aHeader := TStringList.Create;
  aGoHead := '';
  if piece(Atitle,';',2) = '1' then
    begin
      Atitle := piece(Atitle,';',1);
      aGoHead := '1';
    end;
  CreatePatientHeader(aHeader ,ATitle);
  if not uHTMLTools.IsHTML(ARichEdit.Lines) then begin  //kt 9/11
  with ARichEdit do
    begin
(*      if Lines[Lines.Count - 1] = APageBreak then      //  remove trailing form feed
        Lines.Delete(Lines.Count - 1);
      while (Lines[0] = '') or (Lines[0] = APageBreak) do
        Lines.Delete(0);                               //  remove leading blank lines and form feeds*)

        {v20.4 - SFC-0602-62899 - RV}
        while (Lines.Count > 0) and ((Lines[Lines.Count - 1] = '') or (Lines[Lines.Count - 1] = APageBreak)) do
          Lines.Delete(Lines.Count - 1);                 //  remove trailing blank lines and form feeds
        while (Lines.Count > 0) and ((Lines[0] = '') or (Lines[0] = APageBreak)) do
          Lines.Delete(0);                               //  remove leading blank lines and form feeds

      if Lines.Count > 1 then
        begin
(*          i := Lines.IndexOf(APageBreak);
          if ((i >= 0 ) and (i < Lines.Count - 1)) then        // removed in v15.9 (RV)
            begin*)
              Printer.Canvas.Font.Size := TX_FONT_SIZE;
              Printer.Canvas.Font.Name := TX_FONT_NAME;
              Printer.Title := ATitle;
              x := Trunc(Printer.Canvas.TextWidth(StringOfChar('=', TX_FONT_SIZE)) * 0.75);
              LineHeight := Printer.Canvas.TextHeight(TX_FONT_NAME);
              y := LineHeight * 5;            // 5 lines = .83" top margin   v15.9 (RV)
              Printer.BeginDoc;

              //Do we need to add the header?
              IF IncludeHeader then begin
               for j := 0 to aHeader.Count - 1 do
                begin
                 Printer.Canvas.TextOut(x, y, aHeader[j]);
                 y := y + LineHeight;
                end;
              end;

              for i := 0 to Lines.Count - 1 do
                begin
                  if Lines[i] = APageBreak then
                    begin
                      Printer.NewPage;
                      y := LineHeight * 5;   // 5 lines = .83" top margin    v15.9 (RV)
                      if (IncludeHeader) then
                        begin
                          for j := 0 to aHeader.Count - 1 do
                            begin
                              Printer.Canvas.TextOut(x, y, aHeader[j]);
                              y := y + LineHeight;
                            end;
                        end;
                    end
                  else
                    begin
                      Printer.Canvas.TextOut(x, y, Lines[i]);
                      y := y + LineHeight;
                    end;
                end;
              Printer.EndDoc;
(*            end
          else                               // removed in v15.9 (RV)  TRichEdit.Print no longer used.
            try
              Font.Size := TX_FONT_SIZE;
              Font.Name := TX_FONT_NAME;
              Print(ATitle);
            except
              ErrMsg := TX_ERR_CAP;
            end;*)
        end
      else if ARichEdit.Lines.Count = 1 then
        if Piece(ARichEdit.Lines[0], U, 1) <> '0' then
          ErrMsg := Piece(ARichEdit.Lines[0], U, 2);
    end;
  end;  //kt 9/11
  aHeader.Free;
end;

procedure CreatePatientHeader(var HeaderList: TStringList; PageTitle: string);
// standard patient header, from HEAD^ORWRPP
var
  tmpStr, tmpItem: string;
begin
  with HeaderList do
    begin
      Add(' ');
      Add(StringOfChar(' ', (74 - Length(PageTitle)) div 2) + PageTitle);
      Add(' ');
      tmpStr := Patient.Name + '   ' + Patient.SSN;
      tmpItem := tmpStr + StringOfChar(' ', 39 - Length(tmpStr)) + Encounter.LocationName;
      //WV Change Patient Age
      //tmpStr := FormatFMDateTime('mmm dd, yyyy', Patient.DOB) + ' (' + GetPatientBriefAge(Patient.DFN) + ')';
//      tmpStr := FormatFMDateTime('mmm dd, yyyy', Patient.DOB) + ' (' + IntToStr(Patient.Age) + ')';
      //WV End patient age change
      tmpStr := FormatFMDateTime('mmm dd, yyyy', Patient.DOB) + ' (' + IntToStr(Patient.Age) + ')';
      tmpItem := tmpItem + StringOfChar(' ', 74 - (Length(tmpItem) + Length(tmpStr))) + tmpStr;
      Add(tmpItem);
      Add(StringOfChar('=', 74));
      Add('*** WORK COPY ONLY ***' + StringOfChar(' ', 24) + 'Printed: ' + FormatFMDateTime('mmm dd, yyyy  hh:nn', FMNow));
      Add(' ');
      Add(' ');
    end;
end;

procedure PrintGraph(GraphImage: TChart; PageTitle: string);
var
  AHeader: TStringList;
  i, y, LineHeight: integer;
  GraphPic: TBitMap;
  Magnif: integer;
const
  TX_FONT_SIZE = 12;
  TX_FONT_NAME = 'Courier New';
  CF_BITMAP = 2;      // from Windows.pas
begin
  ClipBoard;
  AHeader := TStringList.Create;
  CreatePatientHeader(AHeader, PageTitle);
  GraphPic := TBitMap.Create;
  try
    GraphImage.CopyToClipboardBitMap;
    GraphPic.LoadFromClipBoardFormat(CF_BITMAP, ClipBoard.GetAsHandle(CF_BITMAP), 0);
    with Printer do
      begin
        Canvas.Font.Size := TX_FONT_SIZE;
        Canvas.Font.Name := TX_FONT_NAME;
        Title := PageTitle;
        Magnif := (Canvas.TextWidth(StringOfChar('=', 74)) div GraphImage.Width);
        LineHeight := Printer.Canvas.TextHeight(TX_FONT_NAME);
        y := LineHeight;
        BeginDoc;
        try
          for i := 0 to AHeader.Count - 1 do
            begin
              Canvas.TextOut(0, y, AHeader[i]);
              y := y + LineHeight;
            end;
          y := y + (4 * LineHeight);
          //GraphImage.PrintPartial(Rect(0, y, Canvas.TextWidth(StringOfChar('=', 74)), y + (Magnif * GraphImage.Height)));
          PrintBitmap(Canvas, Rect(0, y, Canvas.TextWidth(StringOfChar('=', 74)), y + (Magnif * GraphImage.Height)), GraphPic);
        finally
          EndDoc;
        end;
      end;
  finally
    ClipBoard.Clear;
    GraphPic.Free;
    AHeader.Free;
  end;
end;

procedure SaveDefaultPrinter(DefPrinter: string) ;
begin
  CallV('ORWRP SAVE DEFAULT PRINTER', [DefPrinter]);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function HSFileLookup(aFile: String; const StartFrom: string;
//kt //codex original -->           Direction:Integer): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWRP2 HS FILE LOOKUP', [aFile, StartFrom, Direction]);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure HSFileLookup(aFile: String; const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWRP2 HS FILE LOOKUP', [aFile, StartFrom, Direction]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure HSComponentFiles(Dest: TStrings; aComponent: String);
//kt //codex 12/1/26 -- prior code below --
//kt //codex original --> var //kt //codex 11/27/26
//kt //codex original -->   BrokerResults: TStringList; //kt //codex 11/27/26
//kt //codex original --> begin
  //kt //codex original --> CallV('ORWRP2 HS COMP FILES', [aComponent]);
  //kt //codex original --> QuickCopy(RPCBrokerV.Results,Dest);
//kt //codex original -->   BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
//kt //codex original -->   try
//kt //codex original -->     tCallV(BrokerResults, 'ORWRP2 HS COMP FILES', [aComponent]);
//kt //codex original -->     QuickCopy(BrokerResults,Dest);
//kt //codex original -->   finally
//kt //codex original -->     BrokerResults.Free;
//kt //codex original -->   end; //kt //codex 11/27/26 -- end mod --
begin //kt //codex 12/1/26 -- begin mod --
  tCallV(Dest, 'ORWRP2 HS COMP FILES', [aComponent]);
end; //kt //codex 12/1/26 -- end mod --

procedure HSSubItems(Dest: TStrings; aItem: String);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('ORWRP2 HS SUBITEMS', [aItem]);
  //kt //codex original --> MixedCaseList(RPCBrokerV.Results);
  //kt //codex original --> QuickCopy(RPCBrokerV.Results,Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWRP2 HS SUBITEMS', [aItem]);
    MixedCaseList(BrokerResults);
    //kt //codex original --> QuickCopy(BrokerResults,Dest);
    FastAssign(BrokerResults, Dest); //kt //codex 12/1/26
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure HSReportText(Dest: TStrings; aComponents: TStringlist);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('ORWRP2 HS REPORT TEXT', [aComponents, Patient.DFN]);
  //kt //codex original --> QuickCopy(RPCBrokerV.Results,Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWRP2 HS REPORT TEXT', [aComponents, Patient.DFN]);
    QuickCopy(BrokerResults,Dest);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure HSComponents(Dest: TStrings);
//kt //codex 12/1/26 -- prior code below --
//kt //codex original --> var //kt //codex 11/27/26
//kt //codex original -->   BrokerResults: TStringList; //kt //codex 11/27/26
//kt //codex original --> begin
  //kt //codex original --> CallV('ORWRP2 HS COMPONENTS', [nil]);
  //kt //codex original --> QuickCopy(RPCBrokerV.Results,Dest);
//kt //codex original -->   BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
//kt //codex original -->   try
//kt //codex original -->     tCallV(BrokerResults, 'ORWRP2 HS COMPONENTS', [nil]);
//kt //codex original -->     QuickCopy(BrokerResults,Dest);
//kt //codex original -->   finally
//kt //codex original -->     BrokerResults.Free;
//kt //codex original -->   end; //kt //codex 11/27/26 -- end mod --
begin //kt //codex 12/1/26 -- begin mod --
  tCallV(Dest, 'ORWRP2 HS COMPONENTS', [nil]);
end; //kt //codex 12/1/26 -- end mod --

procedure HSABVComponents(Dest: TStrings);
//kt //codex 12/1/26 -- prior code below --
//kt //codex original --> var //kt //codex 11/27/26
//kt //codex original -->   BrokerResults: TStringList; //kt //codex 11/27/26
//kt //codex original --> begin
  //kt //codex original --> CallV('ORWRP2 COMPABV', [nil]);
  //kt //codex original --> QuickCopy(RPCBrokerV.Results,Dest);
//kt //codex original -->   BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
//kt //codex original -->   try
//kt //codex original -->     tCallV(BrokerResults, 'ORWRP2 COMPABV', [nil]);
//kt //codex original -->     QuickCopy(BrokerResults,Dest);
//kt //codex original -->   finally
//kt //codex original -->     BrokerResults.Free;
//kt //codex original -->   end; //kt //codex 11/27/26 -- end mod --
begin //kt //codex 12/1/26 -- begin mod --
  tCallV(Dest, 'ORWRP2 COMPABV', [nil]);
end; //kt //codex 12/1/26 -- end mod --

procedure HSDispComponents(Dest: TStrings);
//kt //codex 12/1/26 -- prior code below --
//kt //codex original --> var //kt //codex 11/27/26
//kt //codex original -->   BrokerResults: TStringList; //kt //codex 11/27/26
//kt //codex original --> begin
  //kt //codex original --> CallV('ORWRP2 COMPDISP', [nil]);
  //kt //codex original --> QuickCopy(RPCBrokerV.Results,Dest);
//kt //codex original -->   BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
//kt //codex original -->   try
//kt //codex original -->     tCallV(BrokerResults, 'ORWRP2 COMPDISP', [nil]);
//kt //codex original -->     QuickCopy(BrokerResults,Dest);
//kt //codex original -->   finally
//kt //codex original -->     BrokerResults.Free;
//kt //codex original -->   end; //kt //codex 11/27/26 -- end mod --
begin //kt //codex 12/1/26 -- begin mod --
  tCallV(Dest, 'ORWRP2 COMPDISP', [nil]);
end; //kt //codex 12/1/26 -- end mod --

procedure HSComponentSubs(Dest: TStrings; aItem: String);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('ORWRP2 HS COMPONENT SUBS',[aItem]);
  //kt //codex original --> MixedCaseList(RPCBrokerV.Results);
  //kt //codex original --> QuickCopy(RPCBrokerV.Results,Dest);
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWRP2 HS COMPONENT SUBS',[aItem]);
    MixedCaseList(BrokerResults);
    //kt //codex original --> QuickCopy(BrokerResults,Dest);
    FastAssign(BrokerResults, Dest); //kt //codex 12/1/26
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

function GetRemoteStatus(aHandle: string): String;
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('XWB REMOTE STATUS CHECK', [aHandle]);
  //kt //codex original -->   Result := RPCBrokerV.Results[0];
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'XWB REMOTE STATUS CHECK', [aHandle]);
    Result := BrokerResults[0];
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

function GetAdhocLookup: integer;
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   CallV('ORWRP2 GETLKUP', [nil]);
  //kt //codex original -->   if RPCBrokerV.Results.Count > 0 then
  //kt //codex original -->     Result := StrToInt(RPCBrokerV.Results[0])
  //kt //codex original -->   else
  //kt //codex original -->     Result := 0;
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    tCallV(BrokerResults, 'ORWRP2 GETLKUP', [nil]);
    if BrokerResults.Count > 0 then begin
      Result := StrToInt(BrokerResults[0]);
    end else begin
      Result := 0;
    end;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure SetAdhocLookup(aLookup: integer);

begin
  CallV('ORWRP2 SAVLKUP', [IntToStr(aLookup)]);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure GetRemoteData(Dest: TStrings; aHandle: string; aItem: PChar);
//kt //codex original --> begin
//kt //codex original -->   CallV('XWB REMOTE GETDATA', [aHandle]);
//kt //codex original -->   if RPCBrokerV.Results.Count < 1 then
//kt //codex original -->     RPCBrokerV.Results[0] := 'No data found.';
//kt //codex original -->   if (RPCBrokerV.Results.Count < 2) and (RPCBrokerV.Results[0] = '') then
//kt //codex original -->     RPCBrokerV.Results[0] := 'No data found.';
//kt //codex original -->   QuickCopy(RPCBrokerV.Results,Dest);
//kt //codex original --> end;
procedure GetRemoteData(Dest: TStrings; aHandle: string; aItem: PChar); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'XWB REMOTE GETDATA', [aHandle]);
    if BrokerResults.Count = 0 then begin
      BrokerResults.Add('No data found.');
    end else if (BrokerResults.Count = 1) and (BrokerResults[0] = '') then begin
      BrokerResults[0] := 'No data found.';
    end;
    QuickCopy(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure ModifyHDRData(Dest: string; aHandle: string; aID: string);
begin
  CallV('ORWRP4 HDR MODIFY', [aHandle, aID]);
end;

procedure PrintBitmap(Canvas:  TCanvas; DestRect:  TRect;  Bitmap:  TBitmap);
var
  BitmapHeader:  pBitmapInfo;
  BitmapImage :  POINTER;
  HeaderSize  :  DWORD;    // Use DWORD for D3-D5 compatibility
  ImageSize   :  DWORD;
begin
  GetDIBSizes(Bitmap.Handle, HeaderSize, ImageSize);
  GetMem(BitmapHeader, HeaderSize);
  GetMem(BitmapImage,  ImageSize);
  try
    GetDIB(Bitmap.Handle, Bitmap.Palette, BitmapHeader^, BitmapImage^);
    StretchDIBits(Canvas.Handle,
                  DestRect.Left, DestRect.Top,     // Destination Origin
                  DestRect.Right  - DestRect.Left, // Destination Width
                  DestRect.Bottom - DestRect.Top,  // Destination Height
                  0, 0,                            // Source Origin
                  Bitmap.Width, Bitmap.Height,     // Source Width & Height
                  BitmapImage,
                  TBitmapInfo(BitmapHeader^),
                  DIB_RGB_COLORS,
                  SRCCOPY)
  finally
    FreeMem(BitmapHeader);
    FreeMem(BitmapImage)
  end
end {PrintBitmap};


//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function TMGSendImagingAlert(Recipients : TStringList; Info1 : string; Info2 : string = ''; Level : string = '') : string;
//kt //codex original --> //kt added 2/17
//kt //codex original --> //Expected format:
//kt //codex original --> //    -- Recipients.Strings[i] = '<IEN200>'
//kt //codex original --> //    -- Info1:  PatientDFN^IDT^CaseNum^[Addendum]'   <-- level and node are optional
//kt //codex original --> //                   PatientDFN = IEN2
//kt //codex original --> //                   IDT is type inverse DT of the study, converted to string
//kt //codex original --> //                   CaseNum is the case number for the study to send alert for
//kt //codex original --> //                   Level: Optional.  Default=1.  1->normal 2->abnormal
//kt //codex original --> //                   Addendum:  Optional.  1=study has been addended, 0=not (default)
//kt //codex original --> //    -- Info2:  Not used here.
//kt //codex original --> //    -- Level:  string giving level of alert, 1, 2, 3 etc.
//kt //codex original --> //Result:  1^OK or -1^Error Message
//kt //codex original --> //Note: this is similar to rLabs.TMGSendLabAlert
//kt //codex original --> var i : integer;
//kt //codex original -->     Recip : string;
//kt //codex original --> begin
//kt //codex original -->   //RPC NAME -- 'TMG CPRS IMAGING ALERT' --> RPCALERT^TMGRAU01(OUT,RECIP,DFN,IDT,CASENUM,LEVEL,ADDEND)
//kt //codex original -->   with RPCBrokerV do begin
//kt //codex original -->     ClearParameters := True;
//kt //codex original -->     RemoteProcedure := 'TMG CPRS IMAGING ALERT';  //<-- TO BE CREATED
//kt //codex original -->     Param[0].PType := list;
//kt //codex original -->     Param[0].Value :='';
//kt //codex original -->     for i := 0 to Recipients.Count-1 do begin
//kt //codex original -->       Recip := Recipients.Strings[i];
//kt //codex original -->       Param[0].Mult[Recip] := '';
//kt //codex original -->     end;
//kt //codex original -->     Param[1].PType := literal;
//kt //codex original -->     Param[1].Value := piece(Info1,'^',1);  //PatientDFN;
//kt //codex original -->     Param[2].PType := literal;
//kt //codex original -->     Param[2].Value := piece(Info1,'^',2);  //IDT;
//kt //codex original -->     Param[3].PType := literal;
//kt //codex original -->     Param[3].Value := piece(Info1,'^',3);  //CaseNumber;
//kt //codex original -->     Param[4].PType := literal;
//kt //codex original -->     Param[4].Value := Level;               //Level;
//kt //codex original -->     Param[5].PType := literal;
//kt //codex original -->     Param[5].Value := piece(Info1,'^',4);  //Addendum;
//kt //codex original -->     CallBroker;
//kt //codex original -->     if RPCBrokerV.Results.Count > 0 then begin
//kt //codex original -->       Result := RPCBrokerV.Results.Strings[0];
//kt //codex original -->     end else begin
//kt //codex original -->       Result := '-1^No result returned';
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original --> end;
function TMGSendImagingAlert(Recipients : TStringList; Info1 : string; Info2 : string = ''; Level : string = '') : string; //kt //codex 11/27/26 -- begin mod --
//kt added 2/17
//Expected format:
//    -- Recipients.Strings[i] = '<IEN200>'
//    -- Info1:  PatientDFN^IDT^CaseNum^[Addendum]'   <-- level and node are optional
//                   PatientDFN = IEN2
//                   IDT is type inverse DT of the study, converted to string
//                   CaseNum is the case number for the study to send alert for
//                   Level: Optional.  Default=1.  1->normal 2->abnormal
//                   Addendum:  Optional.  1=study has been addended, 0=not (default)
//    -- Info2:  Not used here.
//    -- Level:  string giving level of alert, 1, 2, 3 etc.
//Result:  1^OK or -1^Error Message
//Note: this is similar to rLabs.TMGSendLabAlert
var
  i: Integer;
  RPCParam: TParamRecord;
  BrokerResults: TStringList;
begin
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    for i := 0 to Recipients.Count - 1 do begin
      RPCParam.Mult[Recipients[i]] := '';
    end;
    BrokerResults := TStringList.Create;
    try
      tCallV(BrokerResults, 'TMG CPRS IMAGING ALERT', [RPCParam, Piece(Info1, '^', 1), Piece(Info1, '^', 2), Piece(Info1, '^', 3), Level, Piece(Info1, '^', 4)]);
      if BrokerResults.Count > 0 then begin
        Result := BrokerResults[0];
      end else begin
        Result := '-1^No result returned';
      end;
    finally
      BrokerResults.Free;
    end;
  finally
    RPCParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --



initialization
  { nothing to initialize }

finalization
  uTree.Free;
  uReportsList.Free;
  uLabReports.Free;
  uDateRanges.Free;
  uHSTypes.Free;

end.
