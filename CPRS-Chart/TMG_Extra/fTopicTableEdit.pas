unit fTopicTableEdit;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, StdCtrls, ExtCtrls, Buttons;

type
  TfrmTopicTableEdit = class(TForm)
    memoTableData: TMemo;
    pnlButtons: TPanel;
    btnOK: TBitBtn;
    btnCancel: TBitBtn;
    //kt //codex original --> lblPlainTextInstructions: TLabel;
  private //kt //codex 12/20/26
    FPlainText: Boolean; //kt //codex 12/20/26
  public
    constructor Create(AOwner: TComponent; const TableName: string; TableLines: TStrings; //kt //codex 12/20/26
      PlainText: Boolean = False); reintroduce; //kt //codex 12/20/26
    procedure CopyEditedLines(Destination: TStrings);
  end;

implementation

{$R *.dfm}

uses
  uHTMLTools;

constructor TfrmTopicTableEdit.Create(AOwner: TComponent; const TableName: string; TableLines: TStrings; //kt //codex 12/20/26
  PlainText: Boolean); //kt //codex 12/20/26
//kt //codex added entire constructor 10/9/26
var
  Index: Integer;
begin
  inherited Create(AOwner);
  FPlainText := PlainText; //kt //codex 12/20/26 -- begin mod --
  //kt //codex original --> lblPlainTextInstructions.Visible := FPlainText;
  if FPlainText then begin
    Caption := 'Edit Table Data: ' + TableName;
    memoTableData.Lines.Assign(TableLines);
    Exit;
  end; //kt //codex 12/20/26 -- end mod --
  Caption := 'Edit Related Data Table: ' + TableName;
  for Index := 0 to TableLines.Count - 1 do begin
    memoTableData.Lines.Add(HTMLDecode(TableLines[Index]));
  end;
end;

procedure TfrmTopicTableEdit.CopyEditedLines(Destination: TStrings);
//kt //codex added entire procedure 10/9/26
var
  Index: Integer;
  Modified: Boolean;
begin
  Destination.BeginUpdate;
  try
    if FPlainText then begin //kt //codex 12/20/26
      Destination.Assign(memoTableData.Lines); //kt //codex 12/20/26
      Exit; //kt //codex 12/20/26
    end; //kt //codex 12/20/26
    Destination.Clear;
    for Index := 0 to memoTableData.Lines.Count - 1 do begin
      Modified := False;
      Destination.Add(HTMLEncode(memoTableData.Lines[Index], Modified));
    end;
  finally
    Destination.EndUpdate;
  end;
end;

end.
