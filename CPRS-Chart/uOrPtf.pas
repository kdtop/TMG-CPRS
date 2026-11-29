unit uOrPtf;   //PRF

interface

uses SysUtils, Windows, Classes, Forms, ORFn, ORNet, uCore;

Type
  TPatientFlag = Class(TObject)
  private
    FFlagID:   string;
    FName: string;
    FNarr: TStringList;
    FFlagIndex: integer;
  public
    property FlagID: string      read FFlagID  write FFlagID;
    property Name:   string      read FName    write FName;
    property Narr:   TStringList read FNarr    write FNarr;
    property FlagIndex: integer  read FFlagIndex write FFlagIndex;
    constructor Create;
    procedure Clearup;
  end;

procedure HasActiveFlg(var FlagList: TStringList; var HasFlag: boolean; const PTDFN: string);
function TriggerPRFPopUp(PTDFN: String): boolean;
procedure GetActiveFlg(FlagInfo: TStrings; const PTDFN, FlagRecordID: string);
procedure ClearFlag;

implementation

procedure HasActiveFlg(var FlagList: TStringList; var HasFlag: boolean; const PTDFN: string);
begin
  //kt //codex 11/28/26 -- prior code below --
  //kt //codex original --> FlagList.Clear;
  //kt //codex original --> HasFlag := False;
  //kt //codex original --> CallV('ORPRF HASFLG',[PTDFN]);
  //kt //codex original --> if RPCBrokerV.Results.Count > 0 then
  //kt //codex original --> begin
  //kt //codex original -->   FastAssign(RPCBrokerV.Results, FlagList);
  //kt //codex original -->   HasFlag := True;
  //kt //codex original --> end;
  FlagList.Clear; //kt //codex 11/28/26 -- begin mod --
  HasFlag := False;
  tCallV(FlagList, 'ORPRF HASFLG', [PTDFN]);
  HasFlag := FlagList.Count > 0; //kt //codex 11/28/26 -- end mod --
end;

function TriggerPRFPopUp(PTDFN: String): boolean;
begin
  //kt //codex original --> CallV('ORPRF TRIGGER POPUP',[PTDFN]);
  //kt //codex original --> Result := RPCBrokerV.Results[0] = '1';
  //kt //codex original --> RPCBrokerV.Results.Delete(0);
  Result := sCallV('ORPRF TRIGGER POPUP', [PTDFN]) = '1'; //kt //codex 11/28/26
end;

procedure TPatientFlag.Clearup;
begin
  FFlagID := '0';
  FName   := '';
  FNarr.Clear;
  FFlagIndex := -1;
end;

constructor TPatientFlag.Create;
begin
  FFlagID   := '0';
  FName := '';
  FNarr := TStringList.Create;
  FFlagIndex := -1;
end;

procedure GetActiveFlg(FlagInfo: TStrings; const PTDFN, FlagRecordID: string);
//kt //codex 11/28/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original -->   CallV('ORPRF GETFLG', [PTDFN,FlagRecordID]);
//kt //codex original -->   if RPCBrokerV.Results.Count > 0 then
//kt //codex original -->     FastAssign(RPCBrokerV.Results, FlagInfo);
//kt //codex original --> end;
var //kt //codex 11/28/26 -- begin mod --
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'ORPRF GETFLG', [PTDFN, FlagRecordID]);
    if BrokerResults.Count > 0 then begin
      FastAssign(BrokerResults, FlagInfo);
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/28/26 -- end mod --

procedure ClearFlag;
begin
  //kt //codex original --> sCallV('ORPRF CLEAR',[nil]);
  CallV('ORPRF CLEAR', [nil]); //kt //codex 11/28/26
end;

end.
