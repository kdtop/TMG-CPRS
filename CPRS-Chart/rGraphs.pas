unit rGraphs;

interface

uses SysUtils, Classes, Controls, Forms, ORNet, ORFn, Graphics;

function rpcPublicEdit: Boolean;
function rpcReportParams(ien: integer): String;

procedure onoff(x: integer);

//kt //codex original --> function rpcTestGroups(user: int64): TStrings;
procedure rpcTestGroups(user: int64; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function rpcATest(test: integer): TStrings;
procedure rpcATest(test: integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function rpcATestGroup(testgroup: Integer; user: int64): TStrings;
procedure rpcATestGroup(testgroup: Integer; user: int64; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function rpcClass(itemtype: string): TStrings;
procedure rpcClass(itemtype: string; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function rpcTaxonomy(alltax: boolean; taxonomies: TStrings): TStrings;
procedure rpcTaxonomy(alltax: boolean; taxonomies: TStrings; Dest: TStrings); //kt //codex 11/27/26
procedure rpcDetailDay(Dest: TStrings; const PatientDFN: string; ADate1, ADate2: TFMDateTime;
  ATypeItem: string; complete: boolean);  //*DFN*
//kt //codex original --> function rpcDetailSelected(const PatientDFN: string; ADate1, ADate2: TFMDateTime;
//kt //codex original -->   tests: TStringList; complete: boolean): TStrings;  //*DFN*
procedure rpcDetailSelected(const PatientDFN: string; ADate1, ADate2: TFMDateTime; tests: TStringList; complete: boolean; Dest: TStrings); //kt //codex 11/27/26
procedure rpcFastData(const PatientDFN: string; alldata: TStrings; var ok: boolean);
procedure rpcFastItems(const PatientDFN: string; allitems: TStrings; var ok: boolean);
procedure rpcFastLabs(const PatientDFN: string; alllabs: TStrings; var ok: boolean);
function rpcFastTask(const PatientDFN, oldDFN: string): string;
//kt //codex original --> function rpcGetAllItems(const PatientDFN: string): TStrings;
procedure rpcGetAllItems(const PatientDFN: string; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function rpcGetItems(typeitem: string; const PatientDFN: string): TStrings;
procedure rpcGetItems(typeitem: string; const PatientDFN: string; Dest: TStrings; Append: Boolean = False); //kt //codex 11/27/26
//kt //codex original --> function rpcGetItemData(itemdata, timestamp: string; const PatientDFN: string): TStrings;
procedure rpcGetItemData(itemdata, timestamp: string; const PatientDFN: string; Dest: TStrings; Append: Boolean = False); //kt //codex 11/27/26
//kt //codex original --> function rpcGetTypes(const PatientDFN: string; subtypes: boolean): TStrings;
procedure rpcGetTypes(const PatientDFN: string; subtypes: boolean; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function rpcGetTestSpec: TStrings;
procedure rpcGetTestSpec(Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function rpcTesting: TStrings;
procedure rpcTesting(Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function rpcGetViews(vtype: string; user: int64): TStrings;
procedure rpcGetViews(vtype: string; user: int64; Dest: TStrings; Append: Boolean = False); //kt //codex 11/27/26

//kt //codex original --> function rpcGetGraphDateRange(reportid: string): TStrings;
procedure rpcGetGraphDateRange(reportid: string; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function rpcGetGraphSettings: TStrings;
procedure rpcGetGraphSettings(Dest: TStrings); //kt //codex 11/27/26
procedure rpcSetGraphSettings(paramsetting, permission: string);
//kt //codex original --> function rpcGetGraphSizing: TStrings;
procedure rpcGetGraphSizing(Dest: TStrings); //kt //codex 11/27/26
procedure rpcSetGraphSizing(values: TStrings);

//kt //codex original --> function rpcGetGraphProfiles(profiles, permission: string; ext: integer; userx: int64): TStrings;
procedure rpcGetGraphProfiles(profiles, permission: string; ext: integer; userx: int64; Dest: TStrings); //kt //codex 11/27/26
procedure rpcSetGraphProfile(paramname, permission: string; paramvalues: TStrings);
procedure rpcDeleteGraphProfile(paramname, permission: string);

//kt //codex original --> function rpcLookupItems(const filename, startfrom: string; direction: integer): TStrings;
procedure rpcLookupItems(const filename, StartFrom: string; Direction: integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function rpcDateItem(oldestdate, newestdate: double; filenum: string; const PatientDFN: string): TStrings;
procedure rpcDateItem(oldestdate, newestdate: double; filenum: string; const PatientDFN: string; Dest: TStrings); //kt //codex 11/27/26

implementation

//-------- RPCs copied from rLabs -------------
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function rpcTestGroups(user: int64): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWLRR TG', [user]);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure rpcTestGroups(user: int64; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWLRR TG', [user]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function rpcATest(test: integer): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWLRR ATESTS', [test]);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure rpcATest(test: integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWLRR ATESTS', [test]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function rpcATestGroup(testgroup: Integer; user: int64): TStrings;
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWLRR ATG', [testgroup, user]);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure rpcATestGroup(testgroup: Integer; user: int64; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORWLRR ATG', [testgroup, user]);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --
//------------------------------------------

function rpcPublicEdit: Boolean;
begin
  onoff(1);
  Result := sCallV('ORWGRPC PUBLIC', [nil]) = '1';
  //Result := false;  //************* for testing turn on
  onoff(0);
end;

function rpcReportParams(ien: integer): String;
begin
  onoff(1);
  Result := sCallV('ORWGRPC RPTPARAM', [ien]);
  onoff(0);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure rpcDetailDay(Dest: TStrings; const PatientDFN: string; ADate1, ADate2: TFMDateTime;
//kt //codex original -->   ATypeItem: string; complete: boolean);  //*DFN*
//kt //codex original --> var
//kt //codex original -->   includecomplete: string;
//kt //codex original --> begin
//kt //codex original -->   if complete then includecomplete := '1' else includecomplete := '0';
//kt //codex original -->   onoff(1);
//kt //codex original -->   CallV('ORWGRPC DETAILS', [PatientDFN, ADate1, ADate2, ATypeItem, includecomplete]);
//kt //codex original -->   onoff(0);
//kt //codex original -->   FastAssign(RPCBrokerV.Results, Dest);
//kt //codex original --> end;
procedure rpcDetailDay(Dest: TStrings; const PatientDFN: string; ADate1, ADate2: TFMDateTime; //kt //codex 11/27/26 -- begin mod --
  ATypeItem: string; complete: boolean);  //*DFN*
var
  includecomplete: string;
begin
  if complete then begin
    includecomplete := '1';
  end else begin
    includecomplete := '0';
  end;
  onoff(1);
  tCallV(Dest, 'ORWGRPC DETAILS', [PatientDFN, ADate1, ADate2, ATypeItem, includecomplete]);
  onoff(0);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function rpcDetailSelected(const PatientDFN: string; ADate1, ADate2: TFMDateTime;
//kt //codex original -->   tests: TStringList; complete: boolean): TStrings;  //*DFN*
//kt //codex original --> var
//kt //codex original -->   includecomplete: string;
//kt //codex original --> begin
//kt //codex original -->   if complete then includecomplete := '1' else includecomplete := '0';
//kt //codex original -->   onoff(1);
//kt //codex original -->   CallV('ORWGRPC DETAIL', [PatientDFN, ADate1, ADate2, tests, includecomplete]);
//kt //codex original -->   onoff(0);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure rpcDetailSelected(const PatientDFN: string; ADate1, ADate2: TFMDateTime; tests: TStringList; complete: boolean; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  includecomplete: string;
begin
  if complete then begin
    includecomplete := '1';
  end else begin
    includecomplete := '0';
  end;
  onoff(1);
  tCallV(Dest, 'ORWGRPC DETAIL', [PatientDFN, ADate1, ADate2, tests, includecomplete]);
  onoff(0);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure rpcFastData(const PatientDFN: string; alldata: TStrings; var ok: boolean);
//kt //codex original --> begin
//kt //codex original -->   onoff(1);
//kt //codex original -->   CallV('ORWGRPC FASTDATA', [PatientDFN]);
//kt //codex original -->   onoff(0);
//kt //codex original -->   FastAssign(RPCBrokerV.Results, alldata);
//kt //codex original -->   ok := alldata.Count > 0;
//kt //codex original --> end;
procedure rpcFastData(const PatientDFN: string; alldata: TStrings; var ok: boolean); //kt //codex 11/27/26 -- begin mod --
begin
  onoff(1);
  tCallV(alldata, 'ORWGRPC FASTDATA', [PatientDFN]);
  onoff(0);
  ok := alldata.Count > 0;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure rpcFastItems(const PatientDFN: string; allitems: TStrings; var ok: boolean);
//kt //codex original --> begin
//kt //codex original -->   onoff(1);
//kt //codex original -->   CallV('ORWGRPC FASTITEM', [PatientDFN]);
//kt //codex original -->   onoff(0);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   FastAssign(RPCBrokerV.Results, allitems);
//kt //codex original -->   ok := allitems.Count > 0;
//kt //codex original --> end;
procedure rpcFastItems(const PatientDFN: string; allitems: TStrings; var ok: boolean); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    onoff(1);
    tCallV(BrokerResults, 'ORWGRPC FASTITEM', [PatientDFN]);
    onoff(0);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, allitems);
    ok := allitems.Count > 0;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> procedure rpcFastLabs(const PatientDFN: string; alllabs: TStrings; var ok: boolean);
//kt //codex original --> begin
//kt //codex original -->   onoff(1);
//kt //codex original -->   CallV('ORWGRPC FASTLABS', [PatientDFN]);
//kt //codex original -->   onoff(0);
//kt //codex original -->   FastAssign(RPCBrokerV.Results, alllabs);
//kt //codex original -->   ok := alllabs.Count > 0;
//kt //codex original --> end;
procedure rpcFastLabs(const PatientDFN: string; alllabs: TStrings; var ok: boolean); //kt //codex 11/27/26 -- begin mod --
begin
  onoff(1);
  tCallV(alllabs, 'ORWGRPC FASTLABS', [PatientDFN]);
  onoff(0);
  ok := alllabs.Count > 0;
end; //kt //codex 11/27/26 -- end mod --

function rpcFastTask(const PatientDFN, oldDFN: string): string;
begin
  onoff(1);
  Result := sCallV('ORWGRPC FASTTASK', [PatientDFN, oldDFN]);
  onoff(0);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function rpcGetAllItems(const PatientDFN: string): TStrings;
//kt //codex original --> begin
//kt //codex original -->   onoff(1);
//kt //codex original -->   CallV('ORWGRPC ALLITEMS', [PatientDFN]);
//kt //codex original -->   onoff(0);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure rpcGetAllItems(const PatientDFN: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    onoff(1);
    tCallV(BrokerResults, 'ORWGRPC ALLITEMS', [PatientDFN]);
    onoff(0);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function rpcGetTypes(const PatientDFN: string; subtypes: boolean): TStrings;
//kt //codex original --> var
//kt //codex original -->   includesubtypes: string;
//kt //codex original --> begin
//kt //codex original -->   if subtypes then includesubtypes := '1' else includesubtypes := '0';
//kt //codex original -->   onoff(1);
//kt //codex original -->   CallV('ORWGRPC TYPES', [PatientDFN, includesubtypes]);
//kt //codex original -->   onoff(0);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure rpcGetTypes(const PatientDFN: string; subtypes: boolean; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  includesubtypes: string;
  BrokerResults: TStringList;
begin
  if subtypes then begin
    includesubtypes := '1';
  end else begin
    includesubtypes := '0';
  end;
  BrokerResults := TStringList.Create;
  try
    onoff(1);
    tCallV(BrokerResults, 'ORWGRPC TYPES', [PatientDFN, includesubtypes]);
    onoff(0);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function rpcGetItems(typeitem: string; const PatientDFN: string): TStrings;
//kt //codex original --> begin
//kt //codex original -->   onoff(1);
//kt //codex original -->   CallV('ORWGRPC ITEMS', [PatientDFN, typeitem]);
//kt //codex original -->   onoff(0);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure rpcGetItems(typeitem: string; const PatientDFN: string; Dest: TStrings; Append: Boolean); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    onoff(1);
    tCallV(BrokerResults, 'ORWGRPC ITEMS', [PatientDFN, typeitem]);
    onoff(0);
    MixedCaseList(BrokerResults);
    if Append then begin
      FastAddStrings(BrokerResults, Dest);
    end else begin
      FastAssign(BrokerResults, Dest);
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function rpcClass(itemtype: string): TStrings;
//kt //codex original --> begin
//kt //codex original -->   onoff(1);
//kt //codex original -->   CallV('ORWGRPC CLASS', [itemtype]);
//kt //codex original -->   onoff(0);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure rpcClass(itemtype: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    onoff(1);
    tCallV(BrokerResults, 'ORWGRPC CLASS', [itemtype]);
    onoff(0);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function rpcTaxonomy(alltax: boolean; taxonomies: TStrings): TStrings;
//kt //codex original --> var
//kt //codex original -->   getall: string;
//kt //codex original --> begin
//kt //codex original -->   if alltax then getall := '1' else getall := '0';
//kt //codex original -->   onoff(1);
//kt //codex original -->   CallV('ORWGRPC TAX', [getall, taxonomies]);
//kt //codex original -->   onoff(0);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure rpcTaxonomy(alltax: boolean; taxonomies: TStrings; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  getall: string;
begin
  if alltax then begin
    getall := '1';
  end else begin
    getall := '0';
  end;
  onoff(1);
  tCallV(Dest, 'ORWGRPC TAX', [getall, taxonomies]);
  onoff(0);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function rpcGetItemData(itemdata, timestamp: string; const PatientDFN: string): TStrings;
//kt //codex original --> begin
//kt //codex original -->   onoff(1);
//kt //codex original -->   CallV('ORWGRPC ITEMDATA', [itemdata, timestamp, PatientDFN]);
//kt //codex original -->   onoff(0);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure rpcGetItemData(itemdata, timestamp: string; const PatientDFN: string; Dest: TStrings; Append: Boolean); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    onoff(1);
    tCallV(BrokerResults, 'ORWGRPC ITEMDATA', [itemdata, timestamp, PatientDFN]);
    onoff(0);
    if Append then begin
      FastAddStrings(BrokerResults, Dest);
    end else begin
      FastAssign(BrokerResults, Dest);
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function rpcGetGraphDateRange(reportid: string): TStrings;
//kt //codex original --> begin
//kt //codex original -->   onoff(1);
//kt //codex original -->   CallV('ORWGRPC GETDATES', [reportid]);
//kt //codex original -->   onoff(0);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure rpcGetGraphDateRange(reportid: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  onoff(1);
  tCallV(Dest, 'ORWGRPC GETDATES', [reportid]);
  onoff(0);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function rpcGetGraphSettings: TStrings;
//kt //codex original --> begin
//kt //codex original -->   onoff(1);
//kt //codex original -->   CallV('ORWGRPC GETPREF', [nil]);
//kt //codex original -->   onoff(0);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure rpcGetGraphSettings(Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  onoff(1);
  tCallV(Dest, 'ORWGRPC GETPREF', [nil]);
  onoff(0);
end; //kt //codex 11/27/26 -- end mod --

procedure rpcSetGraphSettings(paramsetting, permission: string);
begin
  onoff(1);
  CallV('ORWGRPC SETPREF', [paramsetting, permission]);
  onoff(0);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function rpcGetGraphSizing: TStrings;
//kt //codex original --> begin
//kt //codex original -->   onoff(1);
//kt //codex original -->   CallV('ORWGRPC GETSIZE', [nil]);
//kt //codex original -->   onoff(0);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure rpcGetGraphSizing(Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  onoff(1);
  tCallV(Dest, 'ORWGRPC GETSIZE', [nil]);
  onoff(0);
end; //kt //codex 11/27/26 -- end mod --

procedure rpcSetGraphSizing(values: TStrings);
begin
  onoff(1);
  CallV('ORWGRPC SETSIZE', [values]);
  onoff(0);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function rpcGetGraphProfiles(profiles, permission: string; ext: integer; userx: int64): TStrings;
//kt //codex original --> begin
//kt //codex original -->   onoff(1);
//kt //codex original -->   CallV('ORWGRPC GETVIEWS', [profiles, permission, ext, userx]);
//kt //codex original -->   onoff(0);
//kt //codex original -->   if (profiles = '1') or (ext = 1) then
//kt //codex original -->     MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure rpcGetGraphProfiles(profiles, permission: string; ext: integer; userx: int64; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    onoff(1);
    tCallV(BrokerResults, 'ORWGRPC GETVIEWS', [profiles, permission, ext, userx]);
    onoff(0);
    if (profiles = '1') or (ext = 1) then begin
      MixedCaseList(BrokerResults);
    end;
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure rpcSetGraphProfile(paramname, permission: string; paramvalues: TStrings);
begin
  onoff(1);
  CallV('ORWGRPC SETVIEWS', [paramname, permission, paramvalues]);
  onoff(0);
end;

procedure rpcDeleteGraphProfile(paramname, permission: string);
begin
  onoff(1);
  CallV('ORWGRPC DELVIEWS', [paramname, permission]);
  onoff(0);
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function rpcGetTestSpec: TStrings;
//kt //codex original --> begin
//kt //codex original -->   onoff(1);
//kt //codex original -->   CallV('ORWGRPC TESTSPEC', []);
//kt //codex original -->   onoff(0);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure rpcGetTestSpec(Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  onoff(1);
  tCallV(Dest, 'ORWGRPC TESTSPEC', []);
  onoff(0);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function rpcTesting: TStrings;
//kt //codex original --> begin
//kt //codex original -->   onoff(1);
//kt //codex original -->   CallV('ORWGRPC TESTING', []);
//kt //codex original -->   onoff(0);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure rpcTesting(Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  onoff(1);
  tCallV(Dest, 'ORWGRPC TESTING', []);
  onoff(0);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function rpcGetViews(vtype: string; user: int64): TStrings;
//kt //codex original --> begin
//kt //codex original -->   onoff(1);
//kt //codex original -->   CallV('ORWGRPC ALLVIEWS', [vtype, user]);
//kt //codex original -->   onoff(0);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure rpcGetViews(vtype: string; user: int64; Dest: TStrings; Append: Boolean); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    onoff(1);
    tCallV(BrokerResults, 'ORWGRPC ALLVIEWS', [vtype, user]);
    onoff(0);
    MixedCaseList(BrokerResults);
    if Append then begin
      FastAddStrings(BrokerResults, Dest);
    end else begin
      FastAssign(BrokerResults, Dest);
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function rpcLookupItems(const filename, StartFrom: string; Direction: integer): TStrings;
//kt //codex original --> begin
//kt //codex original -->   onoff(1);
//kt //codex original -->   CallV('ORWGRPC LOOKUP', [filename, StartFrom, Direction]);
//kt //codex original -->   onoff(0);
//kt //codex original -->   MixedCaseList(RPCBrokerV.Results);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure rpcLookupItems(const filename, StartFrom: string; Direction: integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
var
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    onoff(1);
    tCallV(BrokerResults, 'ORWGRPC LOOKUP', [filename, StartFrom, Direction]);
    onoff(0);
    MixedCaseList(BrokerResults);
    FastAssign(BrokerResults, Dest);
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function rpcDateItem(oldestdate, newestdate: double; filenum: string; const PatientDFN: string): TStrings;
//kt //codex original --> begin
//kt //codex original -->   onoff(1);
//kt //codex original -->   CallV('ORWGRPC DATEITEM', [oldestdate, newestdate, filenum, PatientDFN]);
//kt //codex original -->   onoff(0);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure rpcDateItem(oldestdate, newestdate: double; filenum: string; const PatientDFN: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  onoff(1);
  tCallV(Dest, 'ORWGRPC DATEITEM', [oldestdate, newestdate, filenum, PatientDFN]);
  onoff(0);
end; //kt //codex 11/27/26 -- end mod --

procedure onoff(x: integer);
begin
  if x = 1 then
  begin
    //beep;
    //Screen.Cursor := crHourGlass;
  end
  else
  begin
    //sleep(3000);
    //Screen.Cursor := crDefault;
    //sleep(1000);
  end;
end;

end.
