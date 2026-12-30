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
    FSharedDataNotice: Boolean; //kt //codex 12/24/26
  public
    constructor Create(AOwner: TComponent; const TableName: string; TableLines: TStrings; //kt //codex 12/20/26
      PlainText: Boolean = False; SharedDataNotice: Boolean = False); reintroduce; //kt //codex 12/24/26
    procedure CopyEditedLines(Destination: TStrings);
  end;

implementation

{$R *.dfm}

uses
  uHTMLTools;

const
  SharedDataNoticeTitle = '#NOTE:'; //kt //codex 12/24/26

constructor TfrmTopicTableEdit.Create(AOwner: TComponent; const TableName: string; TableLines: TStrings; //kt //codex 12/20/26
  PlainText, SharedDataNotice: Boolean); //kt //codex 12/24/26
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
    FSharedDataNotice := SharedDataNotice; //kt //codex 12/24/26 -- begin mod --
    if FSharedDataNotice then begin
      memoTableData.Lines.Insert(0, SharedDataNoticeTitle);
      memoTableData.Lines.Insert(1, '#  Saved edits to patient data here are immediately');
      memoTableData.Lines.Insert(2, '#  stored into the patient''s record, independent of');
      //kt //codex original --> memoTableData.Lines.Insert(2, '#  any document.');
      memoTableData.Lines.Insert(3, '#  any document.'); //kt //codex 12/29/26
      //kt //codex original --> memoTableData.Lines.Insert(3, '#---------------------------------------------------');
      memoTableData.Lines.Insert(4, '#---------------------------------------------------'); //kt //codex 12/29/26
      //kt //codex original --> memoTableData.Lines.Insert(4, '');
      memoTableData.Lines.Insert(5, ''); //kt //codex 12/29/26
    end; //kt //codex 12/24/26 -- end mod --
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
  Index, FirstDataLine: Integer; //kt //codex 12/24/26
  Modified: Boolean;
begin
  Destination.BeginUpdate;
  try
    if FPlainText then begin //kt //codex 12/20/26
      if FSharedDataNotice and (memoTableData.Lines.Count > 0) and //kt //codex 12/24/26 -- begin mod --
        (Trim(memoTableData.Lines[0]) = SharedDataNoticeTitle) then begin
        FirstDataLine := 0;
        while (FirstDataLine < memoTableData.Lines.Count) and
          (Copy(TrimLeft(memoTableData.Lines[FirstDataLine]), 1, 1) = '#') do begin
          Inc(FirstDataLine);
        end;
        if (FirstDataLine < memoTableData.Lines.Count) and
          (Trim(memoTableData.Lines[FirstDataLine]) = '') then begin
          Inc(FirstDataLine);
        end;
        Destination.Clear;
        for Index := FirstDataLine to memoTableData.Lines.Count - 1 do begin
          Destination.Add(memoTableData.Lines[Index]);
        end;
      end else begin
        Destination.Assign(memoTableData.Lines); //kt //codex 12/20/26
      end; //kt //codex 12/24/26 -- end mod --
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
