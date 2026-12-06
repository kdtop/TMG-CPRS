unit fMessageDemo;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs,uTMGOptions, StdCtrls, ORNet, VAUtils, Trpcb;

type
  TfrmMessageDemo = class(TForm)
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
    function SendOneMessage(ToUser,FromUser:string;MsgArr:TStrings):string;
  end;

var
  frmMessageDemo: TfrmMessageDemo;
  procedure SendMessenger(InitialMsg:string);


implementation

{$R *.dfm}

procedure SendMessenger(InitialMsg:string);
var
  MessageDemo:TfrmMessageDemo;
begin
  MessageDemo := TfrmMessageDemo.create(nil);
  try //kt //codex 12/5/26
    MessageDemo.Memo1.Lines.Clear; //kt //codex 12/5/26
    MessageDemo.Memo1.Lines.Add(InitialMsg); //kt //codex 12/5/26
    MessageDemo.LoadUsers; //kt //codex 12/5/26
    MessageDemo.ShowModal; //kt //codex 12/5/26
  finally //kt //codex 12/5/26
    MessageDemo.Free; //kt //codex 12/5/26
  end; //kt //codex 12/5/26
end;

procedure TfrmMessageDemo.LoadUsers;
var Users:TStringList;
    i :integer;
begin
  Users := TStringList.Create;
  //Users.LoadFromFile('\\server1\Public\NetworkMessenger\NetworkMessengerUsers.ini');
  ComboBox1.Items.Clear;
  tCallV(Users,'TMG MESSENGER GETUSERS',[]);
  for I := 1 to Users.Count - 1 do begin
    ComboBox1.Items.Add(piece(Users[i],'^',1));
  end;
  Users.Free;
  ComboBox1.ItemIndex := 0;
end;

procedure TfrmMessageDemo.Button1Click(Sender: TObject);
(* FileName:string; *)
begin
  //FileName := '\\server1\Public\NetworkMessenger\'+ComboBox1.Text+'-CPRS.mgr';
  //Memo1.Lines.SaveToFile(FileName);
  SendOneMessage(ComboBox1.Text,'CPRS',Memo1.Lines);
  Modalresult := mrok;
end;

function TfrmMessageDemo.SendOneMessage(ToUser,FromUser:string;MsgArr:TStrings):string;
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
    Result := sCallV('TMG MESSENGER SEND MESSAGE', [ToUser, FromUser, MessageParam]);
  finally
    MessageParam.Free;
  end;
end; //kt //codex 11/28/26 -- end mod --

end.

