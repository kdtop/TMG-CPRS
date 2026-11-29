unit fNetworkMessengerClient;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs,uTMGOptions, StdCtrls, ORNet, VAUtils, Trpcb, uCore, uHTMLTools;

type
  TfrmNetworkMessagerClient = class(TForm)
    Memo1: TMemo;
    ComboBox1: TComboBox;
    Label1: TLabel;
    Label2: TLabel;
    Button1: TButton;
    procedure Button1Click(Sender: TObject);
  private
    { Private declarations }
    procedure LoadUsers;
  public
    { Public declarations }

  end;

var
  frmNetworkMessagerClient: TfrmNetworkMessagerClient;
  procedure SendMessenger(InitialMsg:string);
  function SendOneMessage(ToUser,FromUser:string;MsgArr:TStrings):string;
  function LabOrderMsgRecip(UsrType:string):string;
  function FollowUpMsgRecip(UsrType:string):string;
  function GetMyName():string;
  function GetCurrentUserName:string;


implementation

{$R *.dfm}

procedure SendMessenger(InitialMsg:string);
var
  MessageDemo:TfrmNetworkMessagerClient;
begin
  MessageDemo := TfrmNetworkMessagerClient.create(nil);
  MessageDemo.Memo1.Lines.Clear;
  MessageDemo.Memo1.Lines.Add(InitialMsg);
  MessageDemo.LoadUsers;
  MessageDemo.ShowModal;
  MessageDemo.free;
end;

procedure TfrmNetworkMessagerClient.LoadUsers;
var Users:TStringList;
    i :integer;
begin
  Users := TStringList.Create;
  //Users.LoadFromFile('\\server2\Public\NetworkMessenger\NetworkMessengerUsers.ini');
  ComboBox1.Items.Clear;
  tCallV(Users,'TMG MESSENGER GETUSERS',[]);
  for I := 1 to Users.Count - 1 do begin
    ComboBox1.Items.Add(piece(Users[i],'^',1));
  end;
  Users.Free;
  ComboBox1.ItemIndex := 0;
end;

procedure TfrmNetworkMessagerClient.Button1Click(Sender: TObject);
(* FileName:string; *)
begin
  //FileName := '\\server2\Public\NetworkMessenger\'+ComboBox1.Text+'-CPRS.mgr';
  //Memo1.Lines.SaveToFile(FileName);
  SendOneMessage(ComboBox1.Text,GetMyName,Memo1.Lines);
  Modalresult := mrok;
end;

function SendOneMessage(ToUser,FromUser:string;MsgArr:TStrings):string;
//Public function to send a NetworkMessenger message
//kt //codex 11/28/26 -- prior code below --
//kt //codex original --> var
//kt //codex original -->   i : integer;
//kt //codex original --> begin
//kt //codex original -->   RPCBrokerV.remoteprocedure := 'TMG MESSENGER SEND MESSAGE';
//kt //codex original -->   RPCBrokerV.Param[0].Value := ToUser;  // not used
//kt //codex original -->   RPCBrokerV.param[0].ptype := literal;
//kt //codex original -->   RPCBrokerV.Param[1].Value := FromUser;  // not used
//kt //codex original -->   RPCBrokerV.param[1].ptype := literal;
//kt //codex original -->   RPCBrokerV.param[2].ptype := list;
//kt //codex original -->   for I := 0 to MsgArr.Count - 1 do begin
//kt //codex original -->     RPCBrokerV.Param[2].Mult[inttostr(i)] := MsgArr.Strings[i];
//kt //codex original -->   end;
//kt //codex original -->   RPCBrokerV.Param[3].Value := '0';
//kt //codex original -->   RPCBrokerV.param[3].ptype := literal;
//kt //codex original -->   RPCBrokerV.Param[4].Value := Patient.DFN;
//kt //codex original -->   RPCBrokerV.param[4].ptype := literal;
//kt //codex original -->   CallBroker;
//kt //codex original -->   Result := RPCBrokerV.Results[0];    //returns:  error: -1;  success=1
//kt //codex original --> end;
var //kt //codex 11/28/26 -- begin mod --
  MessageParam: TParamRecord;
  Index: Integer;
begin
  MessageParam := TParamRecord.Create(nil);
  try
    MessageParam.PType := list;
    for Index := 0 to MsgArr.Count - 1 do begin
      MessageParam.Mult[IntToStr(Index)] := MsgArr[Index];
    end;
    Result := sCallV('TMG MESSENGER SEND MESSAGE', [ToUser, FromUser, MessageParam, '0', Patient.DFN]);
  finally
    MessageParam.Free;
  end;
end; //kt //codex 11/28/26 -- end mod --

function FollowUpMsgRecip(UsrType:string):string;
//Public function to get the User who is to get a Followup Message
begin
  Result := sCallV('TMG MESSENGER FOLLOWUP RECIP',[UsrType]);
  if piece(Result,'^',1)='1' then
    Result := piece(Result,'^',2);

end;

function LabOrderMsgRecip(UsrType:string):string;
//Public function to get the User who is to get a Lab Order Message
begin
  Result := sCallV('TMG MESSENGER LAB ORDER RECIP',[UsrType]);
  if piece(Result,'^',1)='1' then
    Result := piece(Result,'^',2);
end;

function GetMyName():string;
//Public function to get the current user's name, based on IP Address
begin
  //Result := sCallV('TMG MESSENGER GET MY NAME',[DottedIPStr,GetCurrentUserName]);
  Result := sCallV('TMG MESSENGER GET MY NAME',[GetIPAddress,GetCurrentUserName]);
  if piece(Result,'^',1)='1' then
    Result := piece(Result,'^',2);
end;

function GetCurrentUserName:string;
var
   Buffer: array[0..256] of Char;
   Size:Dword;
begin
   Size := 257;
   if GetUserName(Buffer, Size)then
     Result := Buffer
   else
     Result := '';
end;

end.

