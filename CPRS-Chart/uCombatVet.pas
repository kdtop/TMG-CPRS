unit uCombatVet;

interface

type
  TCombatVet = Class(TObject)
  private
    FServiceBranch: String;
    FOIF_OEF: String;
    FExpirationDate: String;
    FEligibilityDate: String;
    FStatus: String;
    FSeperationDate: String;
    FDFN : String;
    FLocation: String;
    FIsEligible: Boolean;
    procedure ClearProperties;
  public
    procedure UpdateData;
    constructor Create(DFN : String);
    property ServiceBranch : String read FServiceBranch write FServiceBranch;
    property Status : String read FStatus write FStatus;
    property ServiceSeparationDate : String read FSeperationDate write FSeperationDate;
    property EligibilityDate : String read FEligibilityDate write FEligibilityDate;
    property ExpirationDate : String read FExpirationDate write FExpirationDate;
    property OEF_OIF : String read FOIF_OEF write FOIF_OEF;
    property Location : String read FLocation write FLocation;
    property IsEligible : Boolean read FIsEligible write FIsEligible;
  End;

implementation

//kt //codex original --> uses ORNet, VAUtils, ORFn;
uses Classes, ORNet, VAUtils, ORFn; //kt //codex 11/28/26

{ TCombatVet }

procedure TCombatVet.ClearProperties;
begin
  FServiceBranch := '';
  FStatus := '';
  FSeperationDate := '';
  FExpirationDate := '';
  FOIF_OEF := '';
end;

constructor TCombatVet.Create(DFN: String);
begin
  FDFN := DFN;
  //elh for port from VA  UpdateData;
end;

procedure TCombatVet.UpdateData;
//kt //codex 11/28/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original -->   sCallV('OR GET COMBAT VET',[FDFN]);
//kt //codex original -->   FIsEligible := True;
//kt //codex original -->   if RPCBrokerV.Results[0] = 'NOTCV' then begin
//kt //codex original -->     FIsEligible := False;
//kt //codex original -->     ClearProperties;
//kt //codex original -->     Exit;
//kt //codex original -->   end;
//kt //codex original -->   FServiceBranch := Piece(RPCBrokerV.Results[0],U,2);
//kt //codex original -->   FStatus := Piece(RPCBrokerV.Results[1],U,2);
//kt //codex original -->   FSeperationDate := Piece(RPCBrokerV.Results[2],U,2);
//kt //codex original -->   FExpirationDate := Piece(RPCBrokerV.Results[3],U,2);
//kt //codex original -->   FOIF_OEF := RPCBrokerV.Results[4];
//kt //codex original --> end;
var //kt //codex 11/28/26 -- begin mod --
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'OR GET COMBAT VET', [FDFN]);
    FIsEligible := True;
    if BrokerResults[0] = 'NOTCV' then begin
      FIsEligible := False;
      ClearProperties;
      Exit;
    end;
    FServiceBranch := Piece(BrokerResults[0], U, 2);
    FStatus := Piece(BrokerResults[1], U, 2);
    FSeperationDate := Piece(BrokerResults[2], U, 2);
    FExpirationDate := Piece(BrokerResults[3], U, 2);
    FOIF_OEF := BrokerResults[4];
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/28/26 -- end mod --

end.
