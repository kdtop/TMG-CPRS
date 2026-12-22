unit fMedChangeDestination;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.Buttons;

type
  TfrmMedChangeDest = class(TForm)
    SpeedButton1: TSpeedButton;
    SpeedButton2: TSpeedButton;
    btnCancel: TBitBtn;
    btnOK: TBitBtn;
    Label1: TLabel;
    procedure DestinationClick(Sender: TObject); //kt //codex 12/21/26
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmMedChangeDest: TfrmMedChangeDest;

function ChooseMedicationChangeDestination(AOwner: TComponent; out FinalOnly: Boolean): Boolean; //kt //codex 12/21/26

implementation

{$R *.dfm}

procedure TfrmMedChangeDest.DestinationClick(Sender: TObject);
//kt //codex added entire procedure 12/21/26
begin
  btnOK.Enabled := SpeedButton1.Down or SpeedButton2.Down;
end;

function ChooseMedicationChangeDestination(AOwner: TComponent; out FinalOnly: Boolean): Boolean;
//kt //codex added entire function 12/21/26
var
  Dialog: TfrmMedChangeDest;
begin
  FinalOnly := False;
  Dialog := TfrmMedChangeDest.Create(AOwner);
  try
    Result := (Dialog.ShowModal = mrOK) and (Dialog.SpeedButton1.Down or Dialog.SpeedButton2.Down);
    if Result then begin
      FinalOnly := Dialog.SpeedButton2.Down;
    end;
  finally
    Dialog.Free;
  end;
end;

end.
