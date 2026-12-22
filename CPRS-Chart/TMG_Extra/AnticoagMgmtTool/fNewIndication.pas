unit fNewIndication;

interface

uses
  Windows, Messages, SysUtils, Variants, Graphics,
  Forms, Dialogs,  
  uTypesACM, StdCtrls, Buttons, Controls, Classes;

type
  TfrmNewIndication = class(TForm)
    lblNewIndication: TLabel;
    edtNewIndication: TEdit;
    lblNewICD: TLabel;
    edtNewICDCode: TEdit;
    btnOK: TBitBtn;
    btnCancel: TBitBtn;
    procedure FormShow(Sender: TObject);
    procedure edtNICD9Change(Sender: TObject);
    procedure edtNewIndicationChange(Sender: TObject);
  private
    { Private declarations }
    function ValidInput: boolean;
    procedure CheckValidity;
    function GetIndication : string;
    function GetIndicationCode : string;

  public
    { Public declarations }
    property NewIndication_Text : string read GetIndication;
    property NewIndication_Code : string read GetIndicationCode;
  end;

//var
//  frmNewIndication: TfrmNewIndication;

implementation

{$R *.dfm}

procedure TfrmNewIndication.FormShow(Sender: TObject);
begin
  CheckValidity;
end;

function TfrmNewIndication.ValidInput: boolean;
begin
  Result := (Trim(edtNewIndication.Text) <> '') and //kt //codex 12/21/26
            (Length(edtNewIndication.Text) < 30) and //kt //codex 12/21/26
            (Trim(edtNewICDCode.Text) <> ''); //kt //codex 12/21/26
end;

procedure TfrmNewIndication.CheckValidity;
begin
  btnOK.Enabled := ValidInput;
end;

function TfrmNewIndication.GetIndication : string;
begin
  Result := edtNewIndication.Text;
end;

function TfrmNewIndication.GetIndicationCode : string;
begin
  Result := edtNewICDCode.Text;
end;

procedure TfrmNewIndication.edtNICD9Change(Sender: TObject);
begin
  CheckValidity;
end; //kt //codex 12/21/26


procedure TfrmNewIndication.edtNewIndicationChange(Sender: TObject);
begin
  edtNewIndication.Color := VALID_COLOR[Length(edtNewIndication.Text) <= 30];
  CheckValidity;
end;

end.

































