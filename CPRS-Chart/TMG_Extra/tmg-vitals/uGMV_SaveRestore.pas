unit uGMV_SaveRestore;

interface
uses System.UITypes, SysUtils, Forms, Dialogs; //kt //codex 8/30/26

procedure SaveWindowSettings(Form: TForm);

implementation

uses uGMV_Common, uGMV_Const
  , uGMV_Engine;

procedure SaveWindowSettings(Form: TForm);
var
  WindowSetting: string;
  State: TWindowState;
  s: String;
begin
  State := Form.WindowState;
  Form.WindowState := wsNormal;
  Form.Visible := False;
  WindowSetting :=
    IntToStr(Screen.Width) + ';' +
    IntToStr(Screen.Height) + ';' +
    IntToStr(Form.Left) + ';' +
    IntToStr(Form.Top) + ';' +
    IntToStr(Form.Width) + ';' +
    IntToStr(Form.Height) + ';' +
    IntToStr(integer(State));
{
  CallRemoteProc(RPCBroker, RPC_USER, ['SETPAR', Form.ClassName + '^' + WindowSetting]);
  if Piece(RPCBroker.RemoteProcedure[0], '^', 1) = '-1' then
    MessageDlg(
      'Unable to set parameter ' + Form.ClassName + '.' + #13 +
      'Error Message: ' + Piece(RPCBroker.RemoteProcedure[0], '^', 2), mtError, [mbOK], 0);
}
  s := setUserSettings(Form.ClassName,WindowSetting);
  if Piece(s,'^', 1) = '-1' then
    MessageDlg(
      'Unable to set parameter ' + Form.ClassName + '.' + #13 +
      'Error Message: ' + Piece(s, '^', 2), mtError, [mbOK], 0);
end;

end.
