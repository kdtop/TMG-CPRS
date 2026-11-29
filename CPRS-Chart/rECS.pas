unit rECS;

interface

uses SysUtils, Windows, Classes, Forms, ORFn, rCore, uConst, ORClasses, ORNet, uCore;

type
  TECSReport = Class(TObject)
  private
    FReportHandle: string;            // PCE report or Patient Summary report
    FReportType  : string;            // D: display  P: print
    FPrintDEV    : string;            // if Print, the print device IEN
    FReportStart : string;            // Start Date
    FReportEnd   : string;            // End Date
    FNeedReason  : string;           // Need procedure reason ?
    FECSPermit   : boolean;           // Authorized use of ECS
  public
    constructor Create;
    property ReportHandle: string       read FReportHandle  write FReportHandle;
    property ReportType  : string       read FReportType    write FReportType;
    property ReportStart : string       read FReportStart   write FReportStart;
    property ReportEnd   : string       read FReportEnd     write FReportEnd;
    property PrintDEV    : string       read FPrintDEV      write FPrintDEV;
    property NeedReason  : string       read FNeedReason    write FNeedReason;
    property ECSPermit   : boolean      read FECSPermit     write FECSPermit;
  end;

function GetVisitID: string;
function GetDivisionID: string;
function IsESSOInstalled: boolean;
procedure SaveUserPath(APathInfo: string; var CurPath: string);
procedure FormatECSDate(ADTStr: string; var AnECSRpt: TECSReport);
procedure LoadECSReportText(Dest: TStrings; AnECSRpt: TECSReport);
procedure PrintECSReportToDevice(AnECSRpt: TECSReport);

implementation
uses TRPCB;

constructor TECSReport.Create;
begin
  ReportHandle := '';
  ReportType   := '';
  ReportStart  := '';
  ReportEnd    := '';
  PrintDEV     := '';
  FNeedReason  := '';
  ECSPermit    := False;
end;

function IsESSOInstalled: boolean;
var
  rtn: integer;
begin
  Result := False;
  rtn := StrToIntDef(SCallV('ORECS01 CHKESSO',[nil]),0);
  if rtn > 0 then
    Result := True;
end;

function GetVisitID: string;
var
  vsitStr: string;
begin
  vsitStr := Encounter.VisitStr + ';' + Patient.DFN;
  Result := SCallV('ORECS01 VSITID',[vsitStr]);
end;

function GetDivisionID: string;
var
  divID: string;
begin
  divID := SCallV('ORECS01 GETDIV',[nil]);
  Result := divID;
end;

procedure SaveUserPath(APathInfo: string; var CurPath: string);
begin
  CurPath := SCallV('ORECS01 SAVPATH',[APathInfo]);
end;

procedure FormatECSDate(ADTStr: string; var AnECSRpt: TECSReport);
var
  x,DaysBack :string;
  Alpha, Omega: double;
begin
  Alpha := 0;
  Omega := 0;
  if CharAt(ADTStr, 1) = 'T' then
  begin
    Alpha := StrToFMDateTime(Piece(ADTStr,';',1));
    Omega := StrToFMDateTime(Piece(ADTStr,';',2));
  end;
  if CharAt(ADTStr, 1) = 'd' then
  begin
    x := Piece(ADTStr,';',1);
    DaysBack := Copy(x, 2, Length(x));
    Alpha := StrToFMDateTime('T-' + DaysBack);
    Omega := StrToFMDateTime('T');
  end;
  AnECSRpt.ReportStart := FloatToStr(Alpha);
  AnECSRpt.ReportEnd   := FloatToStr(Omega);
end;

procedure LoadECSReportText(Dest: TStrings; AnECSRpt: TECSReport);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original --> userid: string;
//kt //codex original --> begin
//kt //codex original --> with RPCBrokerv do
//kt //codex original --> begin
//kt //codex original --> ClearParameters := True;
//kt //codex original --> RemoteProcedure := 'ORECS01 ECRPT';
//kt //codex original --> Param[0].PType  := list;
//kt //codex original --> Param[0].Mult['"ECHNDL"'] := AnECSRpt.ReportHandle;
//kt //codex original --> Param[0].Mult['"ECPTYP"'] := AnECSRpt.ReportType;
//kt //codex original --> Param[0].Mult['"ECDEV"']  := AnECSRpt.PrintDEV;
//kt //codex original --> Param[0].Mult['"ECDFN"']  := Patient.DFN;
//kt //codex original --> Param[0].Mult['"ECSD"']   := AnECSRpt.ReportStart;
//kt //codex original --> Param[0].Mult['"ECED"']   := AnECSRpt.ReportEnd;
//kt //codex original --> Param[0].Mult['"ECRY"']   := AnECSRpt.NeedReason;
//kt //codex original --> Param[0].Mult['"ECDUZ"']  := userid;
//kt //codex original --> CallBroker;
//kt //codex original --> end;
//kt //codex original --> QuickCopy(RPCBrokerV.Results,Dest);
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  userid: string;
  RPCParam: TParamRecord;
  BrokerResults: TStringList;
begin
  userid := '';
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    RPCParam.Mult['"ECHNDL"'] := AnECSRpt.ReportHandle;
    RPCParam.Mult['"ECPTYP"'] := AnECSRpt.ReportType;
    RPCParam.Mult['"ECDEV"'] := AnECSRpt.PrintDEV;
    RPCParam.Mult['"ECDFN"'] := Patient.DFN;
    RPCParam.Mult['"ECSD"'] := AnECSRpt.ReportStart;
    RPCParam.Mult['"ECED"'] := AnECSRpt.ReportEnd;
    RPCParam.Mult['"ECRY"'] := AnECSRpt.NeedReason;
    RPCParam.Mult['"ECDUZ"'] := userid;
    BrokerResults := TStringList.Create;
    try
      tCallV(BrokerResults, 'ORECS01 ECRPT', [RPCParam]);
      QuickCopy(BrokerResults, Dest);
    finally
      BrokerResults.Free;
    end;
  finally
    RPCParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure PrintECSReportToDevice(AnECSRpt: TECSReport);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original --> userid: string;
//kt //codex original --> begin
//kt //codex original --> userid := IntToStr(User.DUZ);
//kt //codex original --> with RPCBrokerV do
//kt //codex original --> begin
//kt //codex original --> clearParameters := True;
//kt //codex original --> RemoteProcedure := 'ORECS01 ECPRINT';
//kt //codex original --> Param[0].PType := List;
//kt //codex original --> Param[0].Mult['"ECHNDL"'] := AnECSRpt.ReportHandle;
//kt //codex original --> Param[0].Mult['"ECPTYP"'] := AnECSRpt.ReportType;
//kt //codex original --> Param[0].Mult['"ECDEV"']  := AnECSRpt.PrintDEV;
//kt //codex original --> Param[0].Mult['"ECDFN"']  := Patient.DFN;
//kt //codex original --> Param[0].Mult['"ECSD"']   := AnECSRpt.ReportStart;
//kt //codex original --> Param[0].Mult['"ECED"']   := AnECSRpt.ReportEnd;
//kt //codex original --> Param[0].Mult['"ECRY"']   := AnECSRpt.NeedReason;
//kt //codex original --> Param[0].Mult['"ECDUZ"']  := userid;
//kt //codex original --> CallBroker;
//kt //codex original --> end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  userid: string;
  RPCParam: TParamRecord;
begin
  userid := IntToStr(User.DUZ);
  RPCParam := TParamRecord.Create(nil);
  try
    RPCParam.PType := list;
    RPCParam.Mult['"ECHNDL"'] := AnECSRpt.ReportHandle;
    RPCParam.Mult['"ECPTYP"'] := AnECSRpt.ReportType;
    RPCParam.Mult['"ECDEV"'] := AnECSRpt.PrintDEV;
    RPCParam.Mult['"ECDFN"'] := Patient.DFN;
    RPCParam.Mult['"ECSD"'] := AnECSRpt.ReportStart;
    RPCParam.Mult['"ECED"'] := AnECSRpt.ReportEnd;
    RPCParam.Mult['"ECRY"'] := AnECSRpt.NeedReason;
    RPCParam.Mult['"ECDUZ"'] := userid;
    CallV('ORECS01 ECPRINT', [RPCParam]);
  finally
    RPCParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

end.
