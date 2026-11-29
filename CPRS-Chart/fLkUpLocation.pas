unit fLkUpLocation;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  fAutoSz, StdCtrls, ORCtrls, ORFn, VA508AccessibilityManager;

type
  TfrmLkUpLocation = class(TfrmAutoSz)
    lblInfo: TLabel;
    cboLocation: TORComboBox;
    lblLocation: TLabel;
    cmdOK: TButton;
    cmdCancel: TButton;
    procedure cmdCancelClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure cmdOKClick(Sender: TObject);
    procedure cboLocationNeedData(Sender: TObject; const StartFrom: String;
      Direction, InsertAt: Integer);
  private
    OKPressed: Boolean;
  end;

var
  LocType:   integer;


procedure LookupLocation(var IEN: Integer; var AName: string; const AType: integer; const HelpInfo: string);

implementation

{$R *.DFM}

uses rCore, uConst;

procedure LookupLocation(var IEN: Integer; var AName: string; const AType: integer; const HelpInfo: string);
var
  frmLkUpLocation: TfrmLkUpLocation;
begin
  LocType := AType;
  frmLkUpLocation := TfrmLkUpLocation.Create(Application);
  try
    ResizeFormToFont(TForm(frmLkUpLocation));
    frmLkUpLocation.lblInfo.Caption := HelpInfo;
    frmLkUpLocation.ShowModal;
    IEN := 0;
    AName := '';
    if frmLkUpLocation.OKPressed then
    begin
      IEN := frmLkUpLocation.cboLocation.ItemIEN;
      AName := frmLkUpLocation.cboLocation.Text;
    end;
  finally
    frmLkUpLocation.Release;
  end;
end;

procedure TfrmLkUpLocation.FormCreate(Sender: TObject);
begin
  inherited;
  OKPressed := False;
  cboLocation.InitLongList('');
end;

procedure TfrmLkUpLocation.cboLocationNeedData(Sender: TObject; const StartFrom: string;
  Direction, InsertAt: Integer);
var //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  inherited;
    case LocType of
      //kt //codex original --> LOC_ALL:   cboLocation.ForDataUse(SubSetOfLocations(StartFrom, Direction));
      LOC_ALL: begin //kt //codex 11/27/26 -- begin mod --
        BrokerResults := TStringList.Create;
        try
          SubSetOfLocations(StartFrom, Direction, BrokerResults);
          cboLocation.ForDataUse(BrokerResults);
        finally
          BrokerResults.Free;
        end;
      end; //kt //codex 11/27/26 -- end mod --
      //kt //codex original --> LOC_OUTP:  cboLocation.ForDataUse(SubSetOfClinics(StartFrom, Direction));
      LOC_OUTP: begin //kt //codex 11/27/26 -- begin mod --
        BrokerResults := TStringList.Create;
        try
          SubSetOfClinics(StartFrom, Direction, BrokerResults);
          cboLocation.ForDataUse(BrokerResults);
        finally
          BrokerResults.Free;
        end;
      end; //kt //codex 11/27/26 -- end mod --
      //kt //codex original --> LOC_INP:   cboLocation.ForDataUse(SubSetOfInpatientLocations(StartFrom, Direction));
      LOC_INP: begin //kt //codex 11/27/26 -- begin mod --
        BrokerResults := TStringList.Create;
        try
          SubSetOfInpatientLocations(StartFrom, Direction, BrokerResults);
          cboLocation.ForDataUse(BrokerResults);
        finally
          BrokerResults.Free;
        end;
      end; //kt //codex 11/27/26 -- end mod --
    end;

end;

procedure TfrmLkUpLocation.cmdOKClick(Sender: TObject);
begin
  inherited;
  OKPressed := True;
  Close;
end;

procedure TfrmLkUpLocation.cmdCancelClick(Sender: TObject);
begin
  inherited;
  Close;
end;

end.
