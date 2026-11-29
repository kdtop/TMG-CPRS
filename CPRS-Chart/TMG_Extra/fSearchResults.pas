unit fSearchResults;
 (*
 Copyright 6/23/2015 Kevin S. Toppenberg, MD
 --------------------------------------------------------------------

 Licensed under the Apache License, Version 2.0 (the "License");
 you may not use this file except in compliance with the License.
 You may obtain a copy of the License at

     http://www.apache.org/licenses/LICENSE-2.0

 Unless required by applicable law or agreed to in writing, software
 distributed under the License is distributed on an "AS IS" BASIS,
 WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 See the License for the specific language governing permissions and
 limitations under the License.

 == Alternatively, at user's choice, GPL license below may be used ===

 This program is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.

 This program is distributed in the hope that it will be useful,
 but WITHOUT ANY WARRANTY; without even the implied warranty of
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 GNU General Public License for more details.

 You may view details of the GNU General Public License at this URL:
 http://www.gnu.org/licenses/
 *)


interface

uses
  System.UITypes,

  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ORCtrls, StdCtrls, ORNet, ORFn, ComCtrls, Trpcb, Buttons,
  ExtCtrls, OleCtrls, SHDocVw, TMGHTML2, SortStringGrid, Grids;

type
  TDisplayMode = (tdmMemo, tdmGrid, tdmHTML);

  TfrmSrchResults = class(TForm)
    lblCaption: TLabel;
    pnlLeft: TPanel;
    cboResultList: TORComboBox;
    pnlDetails: TPanel;
    btnCancel: TBitBtn;
    Splitter1: TSplitter;
    pnlMiddle: TPanel;
    Label1: TLabel;
    lstFoundRecs: TListBox;
    Memo: TMemo;
    pnlBottom: TPanel;
    btnSelectRecord: TBitBtn;
    pnlTop: TPanel;
    Splitter2: TSplitter;
    procedure btnCancelClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure lstFoundRecsClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure cboResultListNeedData(Sender: TObject;
      const StartFrom: String; Direction, InsertAt: Integer);
    procedure cboResultListChange(Sender: TObject);
    procedure btnSelectRecordClick(Sender: TObject);
  private
    { Private declarations }
    HtmlViewer : THTMLObj;
    GridRecDetail      : TSortStringGrid;
    //GridRecDetail : TStringGrid;
    FJobNum : string;
    FTargetFName : string;
    //FTargetFNumber : string;
    FLastDFN : string;
    FDisplayMode : TDisplayMode;
    FSearchTerms : string;
    FFoundRecsInfo : TStringList; //will have 1:1 relationship to order of lstFoundRecs.items
    procedure SetDisplayMode(Mode : TDisplayMode);
    procedure SetDisplayModeForFile(FileNumber : string);
    //kt //codex original --> function SubSetOfResults(JobNum: string; const StartFrom: string; Direction: Integer): TStrings;
    procedure SubSetOfResults(JobNum: string; const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/28/26
    procedure ShowDemog(OneDFN: string);
    procedure InitORComboBox(ORComboBox: TORComboBox; initValue : string; boxtype : string);
    //kt //codex original --> function GetIENDetails(IEN:string) : TStrings;
    procedure GetIENDetails(const IEN: string; Dest: TStrings); //kt //codex 11/28/26
  public
    { Public declarations }
    SelectedIEN : string;   //used only as OUT parameters
    SelectedName : string; //used only as OUT parameters
    NoteText : TStringList;
    function PrepForm(JobNum, TargetFName, NumMatches, Fields, SearchStr: string) : Boolean;
    procedure AssignRecordToStringGrid(Grid: TSortStringGrid;FileNum,IENS:string);
  end;

var
  //frmSrchResults: TfrmSrchResults;
  TMGSearchResultsLastSelectedTIUIEN : String;

implementation

{$R *.dfm}

  //kt //codex original --> uses rcore,fPtDocSearch,fPtDemoEdit,uCarePlan;
  uses rcore, fPtDocSearch, fPtDemoEdit, uCarePlan, rTMGRPCs; //kt //codex 11/28/26


  procedure TfrmSrchResults.FormCreate(Sender: TObject);
  begin
    NoteText := TStringList.Create;
    FFoundRecsInfo := TStringList.Create;
    HtmlViewer := THtmlObj.Create(pnlDetails, Application);
    TWinControl(HtmlViewer).Parent := pnlDetails;
    TWinControl(HTMLViewer).Align := alClient;
    GridRecDetail := TSortStringGrid.Create(Self);
    //GridRecDetail := TStringGrid.create(self);
    GridRecDetail.Parent := pnlDetails;
    GridRecDetail.Anchors := [akLeft,akTop,akRight,akBottom];
    GridRecDetail.Left := 0;
    GridRecDetail.Top := 0;
    GridRecDetail.Width := pnlDetails.Width;
    GridRecDetail.Height := cboResultList.Height;
    GridRecDetail.Options := [goFixedVertLine,goFixedHorzLine,goVertLine,goHorzLine,goColSizing];
    GridRecDetail.ColCount := 3;
    GridRecDetail.Cells[0,0] := 'Field No.';
    GridRecDetail.Cells[1,0] := 'Field Name';
    GridRecDetail.Cells[2,0] := 'Value';
    TMGSearchResultsLastSelectedTIUIEN := '';
  end;


  procedure TfrmSrchResults.FormDestroy(Sender: TObject);
  begin
    HTMLViewer.Free;
    GridRecDetail.Free;
    NoteText.free;
    FFoundRecsInfo.Free;
  end;


  procedure TfrmSrchResults.FormShow(Sender: TObject);
  begin
    HTMLViewer.Loaded;
  end;

  function ExtractStrings(SearchTerms : string) : string;
  var InQt : boolean;
      i : integer;
      lastCh, ch : char;
  begin
    Result := '';
    lastCh := 'x';
    InQt := false;
    for i := 1 to length(SearchTerms) do begin
      ch := SearchTerms[i];
      if ch = '"' then begin
        InQt := not InQt;
        if lastCh = '"' then Result := Result + ch
        else if not InQt then Result := Result + ' ';
      end else begin
        if InQt then Result := Result + ch;
      end;
      lastCh := ch;
    end;
  end;


  function TfrmSrchResults.PrepForm(JobNum, TargetFName, NumMatches, Fields, SearchStr: string) : Boolean;
  //Returns TRUE if OK, and FALSE if error
  var
    //kt //codex original --> cmd,RPCResult : string;
    RPCResult: string; //kt //codex 11/28/26
    tempIEN : integer;
  begin
    FJobNum := JobNum;
    FTargetFName := TargetFName;
    FSearchTerms := ExtractStrings(SearchStr);
    //FTargetFNumber := piece(SearchStr,':',1);  //<-- CHECK this!!  Does this work with multiple terms??

    lblCaption.Caption := 'Select Desired Record from File '+ TargetFName + '   '
                          + NumMatches + ' found.';

    //kt //codex 11/28/26 -- prior code below --
    //kt //codex original -->     Result := TRUE; //default
    //kt //codex original -->     RPCBrokerV.remoteprocedure := 'TMG SEARCH CHANNEL';
    //kt //codex original -->     RPCBrokerV.Param[0].Value := '.X';  // not used
    //kt //codex original -->     RPCBrokerV.param[0].ptype := list;
    //kt //codex original -->     cmd := 'PREP SUBSET';
    //kt //codex original -->     cmd := cmd + '^' + JobNum + '^' + Fields;
    //kt //codex original -->     RPCBrokerV.Param[0].Mult['"REQUEST"'] := cmd;
    //kt //codex original -->     CallBroker;
    //kt //codex original -->     if RPCBrokerV.Results.Count > 0 then begin
    //kt //codex original -->       RPCResult := RPCBrokerV.Results[0];    //returns:  error: -1;  success=1
    //kt //codex original -->       if piece(RPCResult,'^',1)='-1' then begin
    //kt //codex original -->         MessageDlg(piece(RPCResult,'^',2),mtInformation,[mbOK],0);
    //kt //codex original -->         Result := false;
    //kt //codex original -->       end;
    //kt //codex original -->     end;
    //kt //codex original -->     if Result=false then exit;
    RPCResult := SearchCommandStatus('PREP SUBSET^' + JobNum + '^' + Fields); //kt //codex 11/28/26 -- begin mod --
    Result := Piece(RPCResult, U, 1) <> '-1';
    if not Result then begin
      MessageDlg(Piece(RPCResult, U, 2), mtInformation, [mbOK], 0);
      Exit;
    end; //kt //codex 11/28/26 -- end mod --
    InitORComboBox(cboResultList,'A','record');
    //Autoselect first entry
    if cboResultList.Items.Count > 0 then begin
      tempIEN := StrToIntDef(piece(cboResultList.Items.Strings[0],'^',1),0);
      cboResultList.SelectByIEN(tempIEN);
      cboResultListChange(cboResultList);  //trigger change event
    end;
  end;


  procedure TfrmSrchResults.InitORComboBox(ORComboBox: TORComboBox; initValue : string; boxtype : string);
  begin
    ORComboBox.Items.Clear;
    ORComboBox.Text := '';  //initValue;
    ORComboBox.InitLongList(initValue);
    if ORComboBox.Items.Count > 0 then begin
      ORComboBox.Text := Piece(ORComboBox.Items[0],'^',2);
    end else begin
      ORComboBox.Text := '<Begin by selecting ' + boxtype + '>';
    end;
  end;


procedure TfrmSrchResults.lstFoundRecsClick(Sender: TObject);
var IEN: string;
    index : integer;
    FileNumber, info : string;
begin
  index := lstFoundRecs.ItemIndex;
  info := FFoundRecsInfo.Strings[index]; //will have 1:1 relationship to order of lstFoundRecs.items
  FileNumber := piece(info, '^',1);
  IEN := piece(info, '^',2);
  SetDisplayModeForFile(FileNumber);
  TMGSearchResultsLastSelectedTIUIEN := '';
  If FileNumber = '2' then begin
    ShowDemog(IEN);
  end else if FileNumber = '8925' then begin
    fPtDocSearch.ShowDocument(StrToInt(IEN), HtmlViewer, NoteText, FSearchTerms);
    TMGSearchResultsLastSelectedTIUIEN := IEN;
  end else begin
    AssignRecordToStringGrid(GridRecDetail,FileNumber,IEN+',');
  end;
end;

//kt //codex 11/28/26 -- prior code below --
//kt //codex original --> function TfrmSrchResults.SubSetOfResults(JobNum: string;
//kt //codex original -->                                          const StartFrom: string;
//kt //codex original -->                                          Direction: Integer       ): TStrings;

//kt //codex original -->   { returns a pointer to a list of file entries (for use in a long list box) -
//kt //codex original -->     The return value is a pointer to RPCBrokerV.Results, so the data must
//kt //codex original -->     be used BEFORE the next broker call! }
//kt //codex original -->   var
//kt //codex original -->     cmd,RPCResult : string;
//kt //codex original -->   begin
//kt //codex original -->     RPCBrokerV.remoteprocedure := 'TMG SEARCH CHANNEL';
//kt //codex original -->     RPCBrokerV.Param[0].Value := '.X';  // not used
//kt //codex original -->     RPCBrokerV.param[0].ptype := list;
//kt //codex original -->     cmd := 'RESULTS LIST SUBSET';
//kt //codex original -->     cmd := cmd + '^' + JobNum + '^' + StartFrom + '^' + IntToStr(Direction);
//kt //codex original -->     RPCBrokerV.Param[0].Mult['"REQUEST"'] := cmd;
//kt //codex original -->     //RPCBrokerV.Call;
//kt //codex original -->     CallBroker;
//kt //codex original -->     if RPCBrokerV.Results.Count > 0 then begin
//kt //codex original -->       RPCResult := RPCBrokerV.Results[0];    //returns:  error: -1;  success=1
//kt //codex original -->       if piece(RPCResult,'^',1)='-1' then begin
//kt //codex original -->        // handle error...
//kt //codex original -->       end else begin
//kt //codex original -->         RPCBrokerV.Results.Delete(0);
//kt //codex original -->         if RPCBrokerV.Results.Count=0 then begin
//kt //codex original -->           //RPCBrokerV.Results.Add('0^<NO DATA>');
//kt //codex original -->         end;
//kt //codex original -->       end;
//kt //codex original -->     end;
//kt //codex original -->     Result := RPCBrokerV.Results;
//kt //codex original -->   end;
procedure TfrmSrchResults.SubSetOfResults(JobNum: string; const StartFrom: string; //kt //codex 11/28/26 -- begin mod --
  Direction: Integer; Dest: TStrings);
begin
  GetSearchPage('RESULTS LIST SUBSET^' + JobNum + '^' + StartFrom + '^' + IntToStr(Direction), Dest);
end; //kt //codex 11/28/26 -- end mod --


  //kt //codex 11/28/26 -- prior code below --
  //kt //codex original -->   procedure TfrmSrchResults.cboResultListNeedData(Sender: TObject;
  //kt //codex original -->                         const StartFrom: String; Direction, InsertAt: Integer);
  //kt //codex original -->   var  Result : TStrings;
  //kt //codex original -->        ORComboBox : TORComboBox;
  //kt //codex original -->   begin
  //kt //codex original -->     ORComboBox := TORComboBox(Sender);
  //kt //codex original -->     Result := SubSetOfResults(FJobNum, StartFrom, Direction);
  //kt //codex original -->     ORComboBox.ForDataUse(Result);
  //kt //codex original -->   end;
  procedure TfrmSrchResults.cboResultListNeedData(Sender: TObject; //kt //codex 11/28/26 -- begin mod --
                        const StartFrom: String; Direction, InsertAt: Integer);
  var
    Reply: TStringList;
  begin
    Reply := TStringList.Create;
    try
      SubSetOfResults(FJobNum, StartFrom, Direction, Reply);
      TORComboBox(Sender).ForDataUse(Reply);
    finally
      Reply.Free;
    end;
  end; //kt //codex 11/28/26 -- end mod --


  //kt //codex 11/28/26 -- prior code below --
  //kt //codex original -->   function TfrmSrchResults.GetIENDetails(IEN : string) : TStrings;
  //kt //codex original -->   var  cmd  : string;
  //kt //codex original -->   begin
  //kt //codex original -->     RPCBrokerV.remoteprocedure := 'TMG SEARCH CHANNEL';
  //kt //codex original -->     RPCBrokerV.param[0].ptype := list;
  //kt //codex original -->     RPCBrokerV.Param[0].Value := '.X';
  //kt //codex original -->     cmd := 'IEN DETAILS';
  //kt //codex original -->     cmd := cmd + '^' + FJobNum + '^' + IEN;
  //kt //codex original -->     RPCBrokerV.Param[0].Mult['"REQUEST"'] := cmd;
  //kt //codex original -->     CallBroker;
  //kt //codex original -->     Result := RPCBrokerV.Results;
  //kt //codex original -->   end;
  procedure TfrmSrchResults.GetIENDetails(const IEN: string; Dest: TStrings); //kt //codex 11/28/26 -- begin mod --
  begin
    GetSearchReply('IEN DETAILS^' + FJobNum + '^' + IEN, Dest);
  end; //kt //codex 11/28/26 -- end mod --


  procedure TfrmSrchResults.cboResultListChange(Sender: TObject);
  var SelEntry : string;
      DetailSet : TStringList;
      FileNumber : String;
      IEN : String;
      ItemStr, DispStr : string;
      i : integer;
  begin
    lstFoundRecs.clear;   FFoundRecsInfo.Clear;
    if cboResultList.ItemIndex >=0 then begin
      SelEntry := cboResultList.Items[cboResultList.ItemIndex];
      SelectedIEN := piece(SelEntry,'^',1);
      SelectedName := piece(SelEntry,'^',2);
    end else begin
      SelectedIEN := '';
      SelectedName := ''
    end;
    DetailSet := TStringList.Create;
    try
      //kt //codex original --> DetailSet.Assign(GetIENDetails(SelectedIEN));
      GetIENDetails(SelectedIEN, DetailSet); //kt //codex 11/28/26
      //showmessage('Details are: '+DetailSet.Text);
      //kt //codex 11/28/26 -- prior code below --
      //kt //codex original -->       if Piece(DetailSet[0],'^',1)<>'1' then exit;
      if (DetailSet.Count = 0) or (Piece(DetailSet[0], U, 1) <> '1') then begin //kt //codex 11/28/26 -- begin mod --
        Exit;
      end; //kt //codex 11/28/26 -- end mod --
      for i := 1 to DetailSet.Count - 1 do begin
        ItemStr := DetailSet[i];
        FileNumber := Piece(ItemStr,'^',1);
        IEN := piece(ItemStr,'^',2);
        if FileNumber = '2' then begin
          DispStr := piece(ItemStr,'^',3) + ' (' + piece(ItemStr,'^',4) + ')';
        end else if FileNumber = '8925' then begin
          DispStr := piece(ItemStr,'^',3) + ' -- ' + piece(ItemStr,'^',4);
        end else begin
          DispStr := piece(ItemStr,'^',3);
        end;
        //lstFoundRecs.additem(DispStr);
        lstFoundRecs.Items.add(DispStr);
        FFoundRecsInfo.Add(FileNumber + '^' + IEN);  //will have 1:1 relationship to order of lstFoundRecs.items
      end;
    finally
      DetailSet.Free;
    end;
    if lstFoundRecs.Items.Count > 0 then begin
      lstFoundRecs.ItemIndex := 0;
      LstFoundRecsClick(lstFoundRecs);
    end;
  end;

  procedure TfrmSrchResults.btnCancelClick(Sender: TObject);
begin
  TMGSearchResultsLastSelectedTIUIEN := '';
end;

procedure TfrmSrchResults.btnSelectRecordClick(Sender: TObject);
  begin
   //Check that something is selected, etc.
    if SelectedName = '' then begin
      MessageDlg('Please Select a Record First.',mtInformation,[mbOK],0);
    end else begin
      ModalResult := mrOK;
      //Self.Close;
    end;
  end;


  procedure TfrmSrchResults.ShowDemog(OneDFN: string);
  var   PtRec: TPtIDInfo;
  begin
    if OneDFN = '' then begin
      Memo.Lines.Clear;
      FLastDFN := '';
      Exit;
    end;
    if OneDFN = FLastDFN then Exit;
    Memo.Lines.Clear;
    FLastDFN := OneDFN;
    PtRec := rCore.GetPtIDInfo(OneDFN);
    with PtRec do begin
      Memo.Lines.Add(Name);
      Memo.Lines.Add('SSN: ' + SSN + '.');
      Memo.Lines.Add('DOB:' + DOB + '.');
      if Sex <> '' then Memo.Lines.Add(Sex + '.');
      if Location <> '' then
        Memo.Lines.Add('Location: ' + Location + '.');
      if RoomBed <> '' then
        Memo.Lines.Add('Room: ' + RoomBed + '.');
      if HRN <> '' then Memo.Lines.Add('HRN: ' + HRN + '.');
    end;
  end;

  procedure TfrmSrchResults.SetDisplayModeForFile(FileNumber : string);
  begin
    If FileNumber = '2' then begin
      SetDisplayMode(tdmMemo);
    end else If FileNumber = '8925' then begin
      SetDisplayMode(tdmHTML);
    end else begin
      SetDisplayMode(tdmGrid);
    end;
  end;

  procedure TfrmSrchResults.SetDisplayMode(Mode : TDisplayMode);
  begin
    FDisplayMode := Mode;
    case Mode of
      tdmMemo: begin
                 Memo.Lines.Clear;
                 Memo.BringToFront;
               end;
      tdmGrid: begin
                 //Do something to clear prior grid entries
                 GridRecDetail.BringToFront;
               end;
      tdmHTML: begin
                 HTMLViewer.Text :=' ';
                 HTMLViewer.BringToFront;
               end;
    end;
  end;

//kt //codex 11/28/26 -- prior code below --
//kt //codex original --> procedure TfrmSrchResults.AssignRecordToStringGrid(Grid: TSortStringGrid;FileNum,IENS:string);
//kt //codex original --> var RPCResult: string;
//kt //codex original -->   cmd : string;
//kt //codex original -->   i : integer;
//kt //codex original --> begin
//kt //codex original -->   if (IENS='') then exit;
//kt //codex original -->   RPCBrokerV.remoteprocedure := 'TMG CHANNEL';
//kt //codex original -->   RPCBrokerV.Param[0].Value := '.X';  // not used
//kt //codex original -->   RPCBrokerV.param[0].ptype := list;
//kt //codex original -->   cmd := 'GET ONE RECORD^' + FileNum + '^' + IENS;
//kt //codex original -->   RPCBrokerV.Param[0].Mult['"REQUEST"'] := cmd;
//kt //codex original -->   //RPCBrokerV.Call;
//kt //codex original -->   CallBroker;
//kt //codex original -->   RPCResult := RPCBrokerV.Results[0];    //returns:  error: -1;  success=1
//kt //codex original -->   if piece(RPCResult,'^',1)='-1' then begin
//kt //codex original -->     ShowMessage('Error returning results: '+Piece(RPCResult,'^',2));
//kt //codex original -->   end else begin
//kt //codex original -->     showmessage(RPCBrokerV.Results.Text);
//kt //codex original -->     // Store the row data
//kt //codex original -->     for i := 1 to Grid.RowCount - 1 do
//kt //codex original -->        Grid.Rows[i].Clear;
//kt //codex original -->     Grid.RowCount := RPCBrokerV.Results.Count;
//kt //codex original -->     With Grid do Begin
//kt //codex original -->       for i:=1 to RPCBrokerV.Results.Count-1 do begin
//kt //codex original -->         //Rows[i].Delimiter := '^';
//kt //codex original -->         //Rows[i].DelimitedText:=RPCBrokerV.Results[i];
//kt //codex original -->         Cells[0,i] := piece(RPCBrokerV.Results[i],'^',3);
//kt //codex original -->         Cells[1,i] := piece(RPCBrokerV.Results[i],'^',5);
//kt //codex original -->         Cells[2,i] := piece(RPCBrokerV.Results[i],'^',4);
//kt //codex original -->       end;
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original -->   SetDisplayMode(tdmGrid);
//kt //codex original --> end;
procedure TfrmSrchResults.AssignRecordToStringGrid(Grid: TSortStringGrid; FileNum, IENS: string); //kt //codex 11/28/26 -- begin mod --
var
  Reply: TStringList;
  RPCStatus: string;
  i: Integer;
begin
  if IENS = '' then begin
    Exit;
  end;
  Reply := TStringList.Create;
  try
    SendChannel('GET ONE RECORD', [FileNum, IENS], Reply);
    if Reply.Count = 0 then begin
      Exit;
    end;
    RPCStatus := Reply[0];
    if Piece(RPCStatus, U, 1) = '-1' then begin
      ShowMessage('Error returning results: ' + Piece(RPCStatus, U, 2));
    end else begin
      ShowMessage(Reply.Text);
      for i := 1 to Grid.RowCount - 1 do begin
        Grid.Rows[i].Clear;
      end;
      Grid.RowCount := Reply.Count;
      for i := 1 to Reply.Count - 1 do begin
        Grid.Cells[0, i] := Piece(Reply[i], U, 3);
        Grid.Cells[1, i] := Piece(Reply[i], U, 5);
        Grid.Cells[2, i] := Piece(Reply[i], U, 4);
      end;
    end;
  finally
    Reply.Free;
  end;
  SetDisplayMode(tdmGrid);
end; //kt //codex 11/28/26 -- end mod --

end.

