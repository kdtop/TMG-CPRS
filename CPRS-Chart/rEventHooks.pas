unit rEventHooks;

interface

uses
  Classes, ORNet;
  
function GetPatientChangeGUIDs: string;
function GetOrderAcceptGUIDs(DisplayGroup: integer): string;
//kt //codex original --> function GetAllActiveCOMObjects: TStrings;
procedure GetAllActiveCOMObjects(Dest: TStrings); //kt //codex 11/27/26
function GetCOMObjectDetails(IEN: integer): string;

implementation

function GetPatientChangeGUIDs: string;
begin
  Result := sCallV('ORWCOM PTOBJ', []);
end;

function GetOrderAcceptGUIDs(DisplayGroup: integer): string;
begin
  Result := sCallV('ORWCOM ORDEROBJ', [DisplayGroup]);
end;

//kt //codex original --> function GetAllActiveCOMObjects: TStrings;
procedure GetAllActiveCOMObjects(Dest: TStrings); //kt //codex 11/27/26
begin
  //kt //codex original --> CallV('ORWCOM GETOBJS', []);
  //kt //codex original --> Result := RPCBrokerV.Results;
  tCallV(Dest, 'ORWCOM GETOBJS', []); //kt //codex 11/27/26
end;

function GetCOMObjectDetails(IEN: integer): string;
begin
  Result := sCallV('ORWCOM DETAILS', [IEN]);
end;

end.
