unit uTMGMsg;

interface

procedure MessageHeartbeat; //kt //codex 11/29/26

implementation

uses
  System.Classes, System.SysUtils, System.UITypes, Winapi.Windows, Vcl.Dialogs, //kt //codex 11/29/26
  System.StrUtils, Vcl.Controls, Vcl.ExtCtrls, Vcl.Forms, Vcl.StdCtrls, //kt //codex 11/29/26
  Trpcb, ORNet, rTMGMsg, fFrame, fNotes; //kt //codex 11/29/26

const
  NoteAccessPrefix = 'NEED NOTE ACCESS:'; //kt //codex 11/29/26

//kt //codex 11/29/26 -- begin mod --
type
  TNoteClosureDialog = class(TForm)
  private
    FCountdown: TLabel;
    FTimer: TTimer;
    FDeadline: UInt64;
    procedure UpdateCountdown(Sender: TObject);
  public
    constructor Create(const RequesterName: string); reintroduce;
  end;
//kt //codex 11/29/26 -- end mod --

var
  ClientID: string; //kt //codex 11/29/26
  HeartbeatRunning: Boolean; //kt //codex 11/29/26

constructor TNoteClosureDialog.Create(const RequesterName: string);
//kt //codex added entire procedure 11/29/26
var
  Prompt: TLabel;
  CloseButton, DenyButton: TButton;
begin
  inherited CreateNew(nil);
  Caption := 'Note closure request';
  BorderStyle := bsDialog;
  BorderIcons := [biSystemMenu];
  Position := poMainFormCenter;
  ClientWidth := 380;
  ClientHeight := 132;

  Prompt := TLabel.Create(Self);
  Prompt.Parent := Self;
  Prompt.AutoSize := False;
  Prompt.WordWrap := True;
  Prompt.ShowAccelChar := False;
  Prompt.SetBounds(16, 16, 348, 42);
  Prompt.Caption := Format('User %s requesting note closure.', [RequesterName]);

  FCountdown := TLabel.Create(Self);
  FCountdown.Parent := Self;
  FCountdown.SetBounds(16, 62, 348, 20);
  FCountdown.Caption := 'Closing in 5 seconds';

  CloseButton := TButton.Create(Self);
  CloseButton.Parent := Self;
  CloseButton.Caption := 'OK To Close';
  CloseButton.ModalResult := mrOk;
  CloseButton.SetBounds(142, 94, 104, 26);

  DenyButton := TButton.Create(Self);
  DenyButton.Parent := Self;
  DenyButton.Caption := 'Deny Close';
  DenyButton.ModalResult := mrCancel;
  DenyButton.Cancel := True;
  DenyButton.Default := True;
  DenyButton.SetBounds(260, 94, 104, 26);
  ActiveControl := DenyButton;

  FTimer := TTimer.Create(Self);
  FTimer.Enabled := False;
  FTimer.Interval := 200;
  FTimer.OnTimer := UpdateCountdown;
  FDeadline := GetTickCount64 + 5000;
  FTimer.Enabled := True;
end;

procedure TNoteClosureDialog.UpdateCountdown(Sender: TObject);
//kt //codex added entire procedure 11/29/26
var
  CurrentTick: UInt64;
  SecondsLeft: Integer;
begin
  CurrentTick := GetTickCount64;
  if CurrentTick >= FDeadline then begin
    FTimer.Enabled := False;
    ModalResult := mrOk;
  end else begin
    SecondsLeft := Integer((FDeadline - CurrentTick + 999) div 1000);
    FCountdown.Caption := Format('Closing in %d seconds', [SecondsLeft]);
  end;
end;

function CanHandleNoteClosure(const DFN: string; NoteIEN: Int64): Boolean;
//kt //codex added entire function 11/29/26
begin
  Result := not Application.Terminated and not RPCBrokerBusy and BrokerConnected
    and Assigned(frmFrame) and not frmFrame.Closing and not frmFrame.ContextChanging
    and not frmFrame.TimedOut
    and not (csDestroying in frmFrame.ComponentState) and Assigned(frmNotes)
    and not (csDestroying in frmNotes.ComponentState)
    and frmNotes.CanReleaseEditedNote(DFN, NoteIEN);
end;

procedure HandleNoteClosureRequest(const SenderID, Payload: string; PendingReplies: TStrings);
//kt //codex added entire procedure 11/29/26
var
  FirstComma, SecondComma, ThirdComma: Integer;
  DFN, NoteIEN, RequesterDUZ: Int64;
  PatientID, RequesterName: string;
  Dialog: TNoteClosureDialog;
  Accepted, Released: Boolean;
  PostReply: TStringList;
begin
  FirstComma := Pos(',', Payload);
  if FirstComma = 0 then begin
    Exit;
  end;
  SecondComma := PosEx(',', Payload, FirstComma + 1);
  if SecondComma = 0 then begin
    Exit;
  end;
  ThirdComma := PosEx(',', Payload, SecondComma + 1);
  if ThirdComma = 0 then begin
    Exit;
  end;

  RequesterName := Trim(Copy(Payload, ThirdComma + 1, MaxInt));
  if (RequesterName = '') or not TryStrToInt64(Copy(Payload, 1, FirstComma - 1), DFN)
    or (DFN <= 0) or not TryStrToInt64(Copy(Payload, FirstComma + 1,
    SecondComma - FirstComma - 1), NoteIEN) or (NoteIEN <= 0)
    or not TryStrToInt64(Copy(Payload, SecondComma + 1,
    ThirdComma - SecondComma - 1), RequesterDUZ) or (RequesterDUZ <= 0) then begin
    Exit;
  end;

  PatientID := IntToStr(DFN);
  if not CanHandleNoteClosure(PatientID, NoteIEN) then begin
    Exit;
  end;
  Dialog := TNoteClosureDialog.Create(RequesterName);
  try
    Accepted := Dialog.ShowModal = mrOk;
  finally
    Dialog.Free;
  end;
  if not Accepted or not CanHandleNoteClosure(PatientID, NoteIEN) then begin
    Exit;
  end;

  Released := False;
  try
    Released := frmNotes.ReleaseEditedNote(PatientID, NoteIEN);
    if not Released then begin
      Exit;
    end;
    PostReply := TStringList.Create;
    try
      rTMGMsg.PostMessage(PostReply, ClientID, SenderID,
        'RELEASED NOTE:' + PatientID + ',' + IntToStr(NoteIEN));
      // POST also retrieves any messages waiting for this client.
      PendingReplies.AddStrings(PostReply);
    finally
      PostReply.Free;
    end;
  except
    on E: EBrokerError do begin
      if Released then begin
        MessageDlg('The note was released, but the reply could not be sent.' + sLineBreak + E.Message,
          mtWarning, [mbOK], 0);
      end else begin
        MessageDlg('Could not complete the note closure request.' + sLineBreak + E.Message,
          mtWarning, [mbOK], 0);
      end;
    end;
    on E: ETMGMsgError do begin
      MessageDlg('The note was released, but the reply could not be sent.' + sLineBreak + E.Message,
        mtWarning, [mbOK], 0);
    end;
  end;
end;

procedure HandleReceivedMessages(Reply: TStrings);
//kt //codex added entire procedure 11/29/26
//kt //codex 11/29/26 -- prior code below --
// var
//   Row: string;
//   Separator: Integer;
// begin
//   for Row in Reply do begin
//     // Section headers have no caret. The first caret separates sender and text.
//     Separator := Pos('^', Row);
//     if Separator > 1 then begin
//       MessageDlg(Copy(Row, Separator + 1, MaxInt), mtInformation, [mbOK], 0);
//     end;
//   end;
// end;
var //kt //codex 11/29/26 -- begin mod --
  Row, SenderID, MessageText: string;
  Index, Separator: Integer;
  IsDirect, IsBroadcast: Boolean; //kt //codex 11/29/26
begin
  Index := 0;
  IsDirect := False;
  IsBroadcast := False; //kt //codex 11/29/26
  while (Index < Reply.Count) and not Application.Terminated do begin
    Row := Reply[Index];
    Inc(Index);
    Separator := Pos('^', Row);
    if Separator = 0 then begin
      IsDirect := Row = '[MESSAGES for ' + ClientID + ']';
      IsBroadcast := Row = '[MESSAGES for *]'; //kt //codex 11/29/26
    end else if Separator > 1 then begin
      SenderID := Copy(Row, 1, Separator - 1);
      MessageText := Copy(Row, Separator + 1, MaxInt);
      if StartsStr(NoteAccessPrefix, MessageText) then begin
        //kt //codex original --> if IsDirect and (SenderID <> '*') then begin
        if (SenderID <> '*') and (IsDirect or //kt //codex 11/29/26
          (IsBroadcast and (SenderID <> ClientID))) then begin //kt //codex 11/29/26
          HandleNoteClosureRequest(SenderID,
            Copy(MessageText, Length(NoteAccessPrefix) + 1, MaxInt), Reply);
        end;
      end else begin
        MessageDlg(MessageText, mtInformation, [mbOK], 0);
      end;
    end;
  end;
end; //kt //codex 11/29/26 -- end mod --

procedure MessageHeartbeat;
//kt //codex added entire procedure 11/29/26
var
  LocalIP: string;
  Reply: TStringList;
begin
  if HeartbeatRunning or RPCBrokerBusy or not BrokerConnected //kt //codex 11/29/26
    or (Application.ModalLevel > 0) then begin //kt //codex 11/29/26
    Exit;
  end;
  HeartbeatRunning := True;
  try
    if ClientID = '' then begin
      LocalIP := DottedIPStr;
      if LocalIP = 'No IP Address' then begin
        Exit;
      end;
      ClientID := LocalIP + ':' + IntToStr(GetCurrentProcessId);
    end;

    Reply := TStringList.Create;
    try
      try
        //kt //codex original --> // The existing RPC log captures the reply for heartbeat testing.
        rTMGMsg.GetMessages(Reply, ClientID);
      except
        on E: EBrokerError do begin
          OutputDebugString(PChar('CPRS message heartbeat: ' + E.Message));
          Exit; //kt //codex 11/29/26
        end;
        on E: ETMGMsgError do begin
          OutputDebugString(PChar('CPRS message heartbeat: ' + E.Message));
          Exit; //kt //codex 11/29/26
        end;
      end;
      HandleReceivedMessages(Reply); //kt //codex 11/29/26
    finally
      Reply.Free;
    end;
  finally
    HeartbeatRunning := False;
  end;
end;

end.
