unit fLabInfo;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, fAutoSz, ORFn, ORCtrls, VA508AccessibilityManager;

type
  TfrmLabInfo = class(TfrmAutoSz)
    Panel1: TPanel;
    btnOK: TButton;
    memInfo: TCaptionMemo;
    cboTests: TORComboBox;
    procedure btnOKClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure cboTestsNeedData(Sender: TObject; const StartFrom: string;
      Direction, InsertAt: Integer);
    procedure cboTestsClick(Sender: TObject);
  private
    { Private declarations }
    OKPressed: Boolean;
  public
    { Public declarations }
  end;

var
  frmLabInfo: TfrmLabInfo;
  function ExecuteLabInfo: Boolean;

implementation

uses fLabs, rLabs;

{$R *.DFM}

function ExecuteLabInfo: Boolean;
begin
  Result := False;
  frmLabInfo := TfrmLabInfo.Create(Application);
  try
    ResizeFormToFont(TForm(frmLabInfo));
    frmLabInfo.ShowModal;
    if frmLabInfo.OKPressed then
      Result := True;
  finally
    frmLabInfo.Release;
  end;
end;

procedure TfrmLabInfo.btnOKClick(Sender: TObject);
begin
  OKPressed := true;
  Close;
end;

procedure TfrmLabInfo.FormCreate(Sender: TObject);

begin
  RedrawSuspend(cboTests.Handle);
  cboTests.InitLongList('');
  RedrawActivate(cboTests.Handle);
end;

procedure TfrmLabInfo.cboTestsNeedData(Sender: TObject;
  const StartFrom: string; Direction, InsertAt: Integer);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  //kt //codex original --> cboTests.ForDataUse(AllTests(StartFrom, Direction));
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    AllTests(BrokerResults, StartFrom, Direction);
    cboTests.ForDataUse(BrokerResults);
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

procedure TfrmLabInfo.cboTestsClick(Sender: TObject);
begin
  inherited;
  //kt //codex original --> FastAssign(TestInfo(cboTests.Items[cboTests.ItemIndex]), memInfo.Lines);
  TestInfo(memInfo.Lines, cboTests.Items[cboTests.ItemIndex]); //kt //codex 11/27/26
end;

end.
