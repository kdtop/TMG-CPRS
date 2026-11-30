unit rTMGMsg;

interface

uses
  System.Classes, System.SysUtils;

type
  ETMGMsgError = class(Exception); //kt //codex 11/29/26

// On success, Reply receives the server rows after the status row, including
// section headers. LIST and POST also retrieve pending messages for ClientID.
// Server status errors raise ETMGMsgError. Broker errors propagate to the caller.
procedure GetMessages(Reply: TStrings; const ClientID: string); //kt //codex 11/29/26
procedure ListClients(Reply: TStrings; const ClientID: string); //kt //codex 11/29/26
// Use '*' for a broadcast. Zero uses the server's default message lifetime.
procedure PostMessage(Reply: TStrings; const ClientID, RecipientID, MessageText: string;
  TimeoutSeconds: Integer = 0); //kt //codex 11/29/26

implementation

uses
  ORNet;

const
  RPC_TMG_CPRS_MSG = 'TMG CPRS MSG'; //kt //codex 11/29/26

procedure CallMessageBoard(Reply: TStrings; const ClientID, Command: string);
//kt //codex added entire procedure 11/29/26
var
  BrokerReply: TStringList;
  Status: string;
begin
  if Reply = nil then begin
    raise EArgumentNilException.Create('Reply');
  end;
  BrokerReply := TStringList.Create;
  try
    tCallV(BrokerReply, RPC_TMG_CPRS_MSG, [ClientID, Command], True);
    if BrokerReply.Count = 0 then begin
      raise ETMGMsgError.Create('TMG CPRS MSG returned an empty reply.');
    end;
    Status := BrokerReply[0];
    if Copy(Status, 1, 3) = '-1^' then begin
      raise ETMGMsgError.Create(Copy(Status, 4, MaxInt));
    end;
    if Status <> '1^OK' then begin
      raise ETMGMsgError.Create('TMG CPRS MSG returned an invalid status row.');
    end;
    BrokerReply.Delete(0);
    Reply.Assign(BrokerReply);
  finally
    BrokerReply.Free;
  end;
end;

procedure GetMessages(Reply: TStrings; const ClientID: string);
//kt //codex added entire procedure 11/29/26
begin
  CallMessageBoard(Reply, ClientID, 'GET');
end;

procedure ListClients(Reply: TStrings; const ClientID: string);
//kt //codex added entire procedure 11/29/26
begin
  CallMessageBoard(Reply, ClientID, 'LIST');
end;

procedure PostMessage(Reply: TStrings; const ClientID, RecipientID, MessageText: string;
  TimeoutSeconds: Integer);
//kt //codex added entire procedure 11/29/26
begin
  if Pos('^', RecipientID) > 0 then begin
    raise ETMGMsgError.Create('The recipient ID cannot contain a caret.');
  end;
  CallMessageBoard(Reply, ClientID,
    'POST:' + RecipientID + '^' + IntToStr(TimeoutSeconds) + '^' + MessageText);
end;

end.
