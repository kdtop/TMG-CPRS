unit fxBroker;

//kt 9/11 made changes to this unit

 (*
 NOTE: The original version of this file may be obtained freely from the VA.

 This modified version of the file is Copyright 6/23/2015 Kevin S. Toppenberg, MD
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
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, DateUtils, ORNet, ORFn, rMisc, ComCtrls, Buttons, ExtCtrls,
  ORCtrls, ORSystem, fBase508Form, VA508AccessibilityManager, Menus; //kt //codex 12/22/26

type
  tViewModes = (rpcvTime=0, rpcvName=1, rpcvTree=2, rpcvOther);  //kt added

  TfrmBroker = class(TfrmBase508Form)
    pnlTop: TORAutoPanel;
    lblMaxCalls: TLabel;
    txtMaxCalls: TCaptionEdit;
    cmdPrev: TBitBtn;
    cmdNext: TBitBtn;
    udMax: TUpDown;
    memData: TRichEdit;
    lblCallID: TStaticText;
    btnRLT: TButton;
    cboJumpTo: TComboBox;      //kt 9/11
    btnClear: TBitBtn;         //kt 9/11
    lblStoredCallsNum: TLabel; //kt 9/11
    btnFilter: TBitBtn;        //kt
    pnlBottom: TPanel;         //kt 3/23
    PanelBottomLeft: TPanel;   //kt 3/23
    Splitter1: TSplitter;      //kt 3/23
    pnlbottomRight: TPanel;    //kt 3/23
    tabRPCViewMode: TTabControl;
    lbTimeRPCList: TListBox;
    tvRPC: TTreeView;
    pnlBanner: TPanel;
    edtSearch: TEdit;
    btnSearch: TBitBtn;
    btnClearSrch: TBitBtn;
    RefreshTimer: TTimer;
    lbNameRPCList: TListBox;
    chkHiding: TCheckBox; //kt //codex 12/22/26
    pmRPC: TPopupMenu; //kt //codex 12/22/26
    miHideRPC: TMenuItem; //kt //codex 12/22/26
    procedure RPCContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean); //kt //codex 12/22/26
    procedure miHideRPCClick(Sender: TObject); //kt //codex 12/22/26
    procedure chkHidingClick(Sender: TObject); //kt //codex 12/22/26
    procedure lbNameRPCListClick(Sender: TObject);
    procedure RefreshTimerTimer(Sender: TObject);
    procedure btnClearSrchClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnSearchClick(Sender: TObject);
    procedure tvRPCDblClick(Sender: TObject);       //kt 3/23
    procedure tvRPCCollapsing(Sender: TObject; Node: TTreeNode; var AllowCollapse: Boolean); //kt 3/23
    procedure tvRPCClick(Sender: TObject);  //kt 3/23
    procedure lbTimeRPCListClick(Sender: TObject);    //kt 3/23
    procedure tabRPCViewModeChange(Sender: TObject);        //kt 9/11
    procedure btnFilterClick(Sender: TObject); //kt 9/11
    procedure btnClearClick(Sender: TObject);  //kt 9/11
    procedure cmdPrevClick(Sender: TObject);
    procedure cmdNextClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormResize(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure btnRLTClick(Sender: TObject);
    procedure cboJumpToDropDown(Sender: TObject);
    procedure cboJumpToChange(Sender: TObject);
  private
    { Private declarations }
    FSearchTerms : TStringList;
    FHiddenRPCNames: TStringList; //kt //codex 12/22/26
    FContextRPCName: string; //kt //codex 12/22/26
    //kt //codex original --> FSelectedTVNode : TTreeNode;
    FTVRootNode : TTreeNode;
    //kt FRetained: Integer;
    //kt  FCurrent: Integer;
    FCurrentID : integer;
    FCollapsing : boolean;
    procedure UpdateCallPosition; //kt //codex 12/22/26
    procedure SetCurrentID(ID : integer); //kt 9/23
    procedure DisplayIDRPCData(ID : integer); //kt 9/11
    function ExcludeBySearchTerms(SL : TStringList) : boolean;  //kt
    procedure LoadRPCDataIntoControls();  //kt added
    procedure SyncSelectedID(ID : integer; CalledFrom : tViewModes);
    procedure lbNameRPCListSelectByID(ID : integer);  //kt added
    procedure lbTimeRPCListSelectByID(ID : integer);  //kt added
    procedure tvRPCSelectByID(ID : integer);          //kt added
    procedure DoTVSelectNode(Node : TTreeNode);       //kt added
  public
    { Public declarations }
  end;

procedure ShowBroker;

implementation

{$R *.DFM}

uses
  fMemoEdit;  //kt 9/11 added

const
  RPCTreeGroup = -1; //kt //codex 12/22/26
  RPCTreeName = -2; //kt //codex 12/22/26
  JumpPrompt = '-- Select a call to jump to --'; //kt //codex 12/22/26

var
  frmBroker: TfrmBroker;  //kt added here



procedure ShowBroker;
//kt var
//kt   frmBroker: TfrmBroker;
begin
  frmBroker := TfrmBroker.Create(Application);
  try
    ResizeAnchoredFormToFont(frmBroker);
    with frmBroker do begin
      //kt FRetained := RetainedRPCCount - 1;
      //kt FCurrent := FRetained;
      LoadRPCDataIntoControls();  //kt
      tabRPCViewModeChange(nil); //kt
      if lbTimeRPCList.Items.Count > 0 then begin //kt //codex 12/22/26
        SetCurrentID(Integer(lbTimeRPCList.Items.Objects[0])); //kt //codex 12/22/26
      end; //kt //codex 12/22/26
      { //kt 9/11 moved to UpdateDisplay
      LoadRPCData(memData.Lines, FCurrent);
      memData.SelStart := 0;
      lblCallID.Caption := 'Last Call Minus: ' + IntToStr(FRetained - FCurrent);
      }
      //kt 9/9/23  ShowModal;
      Show;  //note: will be released in the OnClose event
    end;
  finally
    //kt 9/9/23 frmBroker.Release;
  end;
end;

procedure TfrmBroker.cmdPrevClick(Sender: TObject);
begin
  //kt //codex original --> SetCurrentID(PrevRPCDataID(FCurrentID));
  if cmdPrev.Enabled then begin //kt //codex 12/22/26
    SetCurrentID(Integer(lbTimeRPCList.Items.Objects[lbTimeRPCList.ItemIndex + 1])); //kt //codex 12/22/26
  end; //kt //codex 12/22/26
  //kt FCurrent := HigherOf(FCurrent - 1, 0);
  { //kt 9/11 moved to UpdateDisplay
  LoadRPCData(memData.Lines, FCurrent);
  memData.SelStart := 0;
  lblCallID.Caption := 'Last Call Minus: ' + IntToStr(FRetained - FCurrent);
  }
end;

procedure TfrmBroker.cmdNextClick(Sender: TObject);
begin
  //kt //codex original --> SetCurrentID(NextRPCDataID(FCurrentID));
  if lbTimeRPCList.ItemIndex > 0 then begin //kt //codex 12/22/26
    SetCurrentID(Integer(lbTimeRPCList.Items.Objects[lbTimeRPCList.ItemIndex - 1])); //kt //codex 12/22/26
  end else if (lbTimeRPCList.ItemIndex < 0) and (lbTimeRPCList.Items.Count > 0) then begin //kt //codex 12/22/26
    SetCurrentID(Integer(lbTimeRPCList.Items.Objects[lbTimeRPCList.Items.Count - 1])); //kt //codex 12/22/26
  end; //kt //codex 12/22/26
  //kt FCurrent := LowerOf(FCurrent + 1, FRetained);
  { //kt 9/11 moved to UpdateDisplay
  LoadRPCData(memData.Lines, FCurrent);
  memData.SelStart := 0;
  lblCallID.Caption := 'Last Call Minus: ' + IntToStr(FRetained - FCurrent);
  }
end;

procedure TfrmBroker.SetCurrentID(ID : integer); //kt 9/23
//kt //codex original --> var CurrentIndex, LastIndex, Delta : integer;
begin
  FCurrentID := ID;
  SyncSelectedID(FCurrentID, rpcvOther);  //kt added
  DisplayIDRPCData(FCurrentID); //kt 9/11
  UpdateCallPosition; //kt //codex 12/22/26
end;

procedure TfrmBroker.UpdateCallPosition;
//kt //codex added entire procedure 12/22/26
var
  CurrentIndex, Delta: Integer;
begin
  CurrentIndex := lbTimeRPCList.ItemIndex;
  cmdNext.Enabled := (CurrentIndex > 0) or ((CurrentIndex < 0) and (lbTimeRPCList.Items.Count > 0));
  cmdPrev.Enabled := (CurrentIndex >= 0) and (CurrentIndex < lbTimeRPCList.Items.Count - 1);
  if FCurrentID >= 0 then begin
    Delta := RetainedRPCCount - 1 - IndexOfRPCID(FCurrentID);
    lblCallID.Caption := 'Last Call Minus: ' + IntToStr(Delta);
  end else begin
    lblCallID.Caption := 'No call selected';
  end;
end;

procedure TfrmBroker.DisplayIDRPCData(ID : integer); //kt 9/11 added
begin
  LoadRPCData(memData.Lines, ID);
  memData.SelStart := 0;
end;

//kt //codex 12/22/26 -- prior code below --
(*
procedure TfrmBroker.cboJumpToDropDown(Sender: TObject);
//kt 9/11 added
var i : integer;
    ID : integer;   //kt
    s : string;
    Info : TStringList;   //Not owned here...
begin
  cboJumpTo.Items.Clear;
  for i := 0 to RetainedRPCCount - 1 do begin
    //kt Info := AccessRPCData(i);
    Info := AccessRPCDataByIndex(i, ID);  //kt 9/9/23  ID is an OUT parameter
    if Info.Count < 2 then continue;
    s := Info.Strings[1];
    s := piece2(s,'Called at: ',2);
    s := s + ':  ' + Info.Strings[0];
    //kt 9/9/23 -- cboJumpTo.Items.Insert(0,s);
    cboJumpTo.Items.InsertObject(0, s, TObject(ID)); //kt 9/9/23
  end;
end;
*)
procedure TfrmBroker.cboJumpToDropDown(Sender: TObject);
begin //kt //codex 12/22/26 -- begin mod --
  if RPCDataChanged then begin
    LoadRPCDataIntoControls;
  end;
  cboJumpTo.Items.Assign(lbTimeRPCList.Items);
end; //kt //codex 12/22/26 -- end mod --

procedure TfrmBroker.cboJumpToChange(Sender: TObject);
//kt 9/11 added
var ID : integer;
begin
  if cboJumpTo.ItemIndex >= 0 then begin //kt //codex 12/22/26
    ID := integer(cboJumpTo.Items.Objects[cboJumpTo.ItemIndex]);  //kt 9/9/23
    if lbTimeRPCList.Items.IndexOfObject(TObject(ID)) >= 0 then begin //kt //codex 12/22/26
      SetCurrentID(ID); //kt //codex 12/22/26
    end; //kt //codex 12/22/26
  end;
end;

procedure TfrmBroker.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  SetRetainedRPCMax(StrToIntDef(txtMaxCalls.Text, 5));
  frmBroker := nil; //kt 9/9/23 NOTE: This is just modifying the pointer.  The object still exists in memory
  Self.Release;     //kt 9/9/23 NOTE: This posts message to object, which will then free itself.
end;

procedure TfrmBroker.FormResize(Sender: TObject);
begin
  Refresh;
end;

procedure TfrmBroker.lbNameRPCListClick(Sender: TObject);
//kt added
var i : integer;
begin
  inherited;
  if not lbNameRPCList.Visible then exit;
  i := lbNameRPCList.ItemIndex;
  if (i<0) or (i>= lbNameRPCList.Items.Count) then exit;
  SetCurrentID(integer(lbNameRPCList.Items.Objects[i])); //kt 9/23
end;

procedure TfrmBroker.lbTimeRPCListClick(Sender: TObject);
//kt added
var i : integer;
begin
  inherited;
  if not lbTimeRPCList.Visible then exit;
  i := lbTimeRPCList.ItemIndex;
  if (i<0) or (i>= lbTimeRPCList.Items.Count) then exit;
  SetCurrentID(integer(lbTimeRPCList.Items.Objects[i])); //kt 9/23
end;

procedure TfrmBroker.tvRPCClick(Sender: TObject);
//kt 3/23
var ANode : TTreeNode;
    value : integer;
begin
  inherited;
  if FCollapsing then exit;
  if not tvRPC.Visible then exit;
  ANode := tvRPC.Selected;
  //kt //codex 12/22/26 -- prior code below --
  (*
  if not Assigned(ANode) then begin
    memData.Lines.Clear;
    exit;
  end;
  value := integer(ANode.Data);
  if value < 0 then begin
    memData.Lines.Clear;
    exit;
  end;
  *)
  if not Assigned(ANode) then begin //kt //codex 12/22/26 -- begin mod --
    Exit;
  end;
  value := Integer(NativeInt(ANode.Data));
  if value < 0 then begin
    Exit;
  end; //kt //codex 12/22/26 -- end mod --
  SetCurrentID(value); //kt 9/23
end;

procedure TfrmBroker.RPCContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
//kt //codex added entire procedure 12/22/26
var
  ListBox: TListBox;
  Node: TTreeNode;
  Info: TStringList;
  Index, ID: Integer;
  KeyboardPopup: Boolean;
begin
  FContextRPCName := '';
  Handled := True;
  KeyboardPopup := (MousePos.X = -1) and (MousePos.Y = -1);
  ID := -1;
  if Sender = tvRPC then begin
    if KeyboardPopup then begin
      Node := tvRPC.Selected;
    end else begin
      Node := tvRPC.GetNodeAt(MousePos.X, MousePos.Y);
    end;
    if not Assigned(Node) then begin
      Exit;
    end;
    ID := Integer(NativeInt(Node.Data));
    if ID = RPCTreeName then begin
      FContextRPCName := Node.Text;
    end;
  end else begin
    ListBox := Sender as TListBox;
    if KeyboardPopup then begin
      Index := ListBox.ItemIndex;
    end else begin
      Index := ListBox.ItemAtPos(MousePos, True);
    end;
    if Index >= 0 then begin
      ID := Integer(ListBox.Items.Objects[Index]);
    end;
  end;
  if ID >= 0 then begin
    Info := AccessRPCData(ID);
    if Assigned(Info) and (Info.Count > 0) then begin
      FContextRPCName := Info[0];
    end;
  end;
  Handled := FContextRPCName = '';
end;

procedure TfrmBroker.miHideRPCClick(Sender: TObject);
//kt //codex added entire procedure 12/22/26
begin
  if FContextRPCName = '' then begin
    Exit;
  end;
  if FHiddenRPCNames.IndexOf(FContextRPCName) < 0 then begin
    FHiddenRPCNames.Add(FContextRPCName);
  end;
  chkHiding.Checked := True;
  chkHidingClick(chkHiding);
end;

procedure TfrmBroker.chkHidingClick(Sender: TObject);
//kt //codex added entire procedure 12/22/26
begin
  cboJumpTo.Text := JumpPrompt;
  LoadRPCDataIntoControls;
end;

procedure TfrmBroker.RefreshTimerTimer(Sender: TObject);   //kt added
begin
  inherited;
  if not RPCDataChanged then exit;
  LoadRPCDataIntoControls();
  //kt //codex original --> SyncSelectedID(FCurrentID, rpcvOther);
  //kt //codex original --> DisplayIDRPCData(FCurrentID);
end;


procedure TfrmBroker.SyncSelectedID(ID : integer; CalledFrom : tViewModes);   //kt added
//  tViewModes = (rpcvTime=0, rpcvName=1, rpcvTree=2);  //kt added
begin
  if CalledFrom <> rpcvTime then lbTimeRPCListSelectByID(ID);
  if CalledFrom <> rpcvName then lbNameRPCListSelectByID(ID);
  if CalledFrom <> rpcvTree then tvRPCSelectByID(ID);
end;

procedure TfrmBroker.lbNameRPCListSelectByID(ID : integer); //kt added
var i : integer;
    OneID : integer;
begin
  for i := 0 to lbNameRPCList.Items.Count-1 do begin
    oneID := Integer(lbNameRPCList.Items.Objects[i]);
    if oneID <> ID then continue;
    lbNameRPCList.ItemIndex := i;
    break;
  end;
end;

procedure TfrmBroker.lbTimeRPCListSelectByID(ID : integer); //kt added
var i : integer;
    OneID : integer;
begin
  for i := 0 to lbTimeRPCList.Items.Count-1 do begin
    oneID := Integer(lbTimeRPCList.Items.Objects[i]);
    if oneID <> ID then continue;
    lbTimeRPCList.ItemIndex := i;
    break;
  end;
end;

procedure TfrmBroker.DoTVSelectNode(Node : TTreeNode); //kt added
var ANode : TTreeNode;
begin
  //kt //codex original --> tvRPC.FullCollapse;
  //FTVRootNode.Collapse(false); //collapse all
  ANode := Node;
  while (ANode <> nil) do begin
    ANode.Expand(false);
    ANode := ANode.Parent;
  end;
  tvRPC.Select(Node);
  //kt //codex original --> FSelectedTVNode := Node;
end;

procedure TfrmBroker.tvRPCSelectByID(ID : integer); //kt added
var i : integer;
    ANode : TTreeNode;
    OneID : integer;
begin
  for i := 0 to tvRPC.Items.Count-1 do begin
    ANode := tvRPC.Items[i];
    oneID := Integer(ANode.Data);
    if oneID <> ID then continue;
    if tvRPC.Selected <> ANode then begin //kt //codex 12/22/26
      DoTVSelectNode(ANode); //kt //codex 12/22/26
    end; //kt //codex 12/22/26
    break;
  end;
end;


//kt //codex 12/22/26 -- prior code below --
(*
procedure TfrmBroker.LoadRPCDataIntoControls();
//kt added
type
  tTimePos = (tFirst, tLast, tNone, tTagged);

var SL : TStringList;
    i, index : integer;
    ANode, CurrentNode : TTreeNode;

  function LoadRPCs(SL : TStrings; TimePos: tTimePos; CurrentID : integer) : integer;
  var
    i : integer;
    index : integer;
    ID : integer;   //kt
    TimeStr, s : string;
    Info : TStringList;   //Not owned here...
  begin
    result := -1;
    for i := RetainedRPCCount - 1 downto 0 do begin
      Info := AccessRPCDataByIndex(i, ID);  //kt 9/9/23  ID is an OUT parameter
      if ExcludeBySearchTerms(Info) then continue;
      if Info.Count < 2 then continue;
      s := Info.Strings[1];
      TimeStr := piece2(s,'Called at: ',2);
      s := Info.Strings[0];
      case TimePos of
        tFirst:    s := TimeStr + ': ' + s;
        tLast:     s := s + ' - ' + TimeStr;
        tTagged :  s := s + '^' + TimeStr;
        tNone:     s := s;
      end;
      index := SL.AddObject(s,TObject(ID));  //linked 'object' will really be ID of RPC data
      if CurrentID = ID then result := index;
    end;
  end;

  function GetNamedChild(Parent : TTreeNode; Name : string) : TTreeNode;
  var AChild : TTreeNode;
  begin
    Result := nil;
    if not Assigned(Parent) then exit;
    AChild := Parent.getFirstChild;
    while Assigned(AChild) and (Result = nil) do begin
      if AChild.Text = Name then begin
        Result := AChild;
        break;
      end;
      AChild := AChild.getNextSibling;
    end;
  end;

  function EnsureNode(TV : TTreeView; Parent : TTreeNode; Name : string; Data : pointer)  : TTreeNode;
  begin
    Result := GetNamedChild(Parent, Name);
    if not Assigned(Result) then begin
      Result := tvRPC.Items.AddChild(Parent, Name);
    end;
    Result.Data := Data;
  end;

  function AddToTV(TV : TTreeView; s : string; Data : pointer) : TTreeNode;
  var TimeStr : string;
      InsertNode: TTreeNode;
  begin
    TimeStr := piece(s, '^',2);
    s := piece(s,'^',1);
    InsertNode := TV.Items.GetFirstNode;
    if Pos(' ',s) > 0 then begin
      InsertNode := EnsureNode(TV, InsertNode, piece(s,' ', 1), pointer(-1));
    end;
    InsertNode := EnsureNode(TV, InsertNode, s, nil);  //data
    InsertNode := EnsureNode(TV, InsertNode, ' call time: ' + TimeStr, Data);
    result := InsertNode;
  end;

begin //LoadRPCDataIntoControls
  inherited;
  SL := TStringList.Create;
  try
    //Load Time listbox
    index := LoadRPCs(SL, tFirst, FCurrentID);  //load with name set for time sequence order
    lbTimeRPCList.Items.Assign(SL);
    lbTimeRPCList.ItemIndex := index;
    SL.Clear;

    //Load Name listbox
    index := LoadRPCs(SL, tLast, FCurrentID);  //load by name set for RPC Name order
    SL.Sort;  //sort by name
    lbNameRPCList.Items.Assign(SL);
    lbNameRPCList.ItemIndex := index;
    SL.Clear;

    //Load treeview
    tvRPC.Items.BeginUpdate;
    tvRPC.Items.Clear;
    CurrentNode := nil;
    FTVRootNode := tvRPC.Items.Add(nil,'RPC''s by Name');  //a root note
    index := LoadRPCs(SL, tTagged, FCurrentID);  //load with formatted name
    for i := 0 to SL.Count - 1 do begin
      ANode := AddToTV(tvRPC, SL.Strings[i], SL.Objects[i]);
      if i = index then begin
        CurrentNode := ANode;
      end;
    end;
    tvRPC.Items.AlphaSort(true);
    //DoTVSelectNode(CurrentNode);
    tvRPC.Items.EndUpdate;

    //Mark as reviewed (loaded)
    SetRPCDataAsReviewed;
  finally
    SL.Free;
  end;
  lblStoredCallsNum.Caption := 'Stored Calls: ' + IntToStr(RetainedRPCCount);
end;
*)
procedure TfrmBroker.LoadRPCDataIntoControls();
const
  NoTopID = -1;
var
  Calls, ViewRows, ExpandedNodes: TStringList;
  I, ID, Count: Integer;
  Info: TStringList;
  CallInfo: TArray<TStringList>;
  Node, TopNode, SelectedNode: TTreeNode;
  TopKey, SelectedKey, Key, RPCName, CallTime: string;
  ViewChanged: Boolean;

  function NodeKey(Node: TTreeNode): string;
  var
    NodeID: NativeInt;
  begin
    Result := '';
    if not Assigned(Node) then begin
      Exit;
    end;
    NodeID := NativeInt(Node.Data);
    if NodeID >= 0 then begin
      Result := 'Call:' + IntToStr(NodeID);
    end else begin
      Result := IntToStr(NodeID) + ':' + Node.Text;
    end;
  end;

  procedure AssignList(ListBox: TListBox; Items: TStrings);
  var
    TopID, OldTop, NewTop: Integer;
  begin
    TopID := NoTopID;
    OldTop := ListBox.TopIndex;
    if (OldTop >= 0) and (OldTop < ListBox.Items.Count) then begin
      TopID := Integer(ListBox.Items.Objects[OldTop]);
    end;
    ListBox.Items.BeginUpdate;
    try
      ListBox.Items.Assign(Items);
      ListBox.ItemIndex := Items.IndexOfObject(TObject(FCurrentID));
      NewTop := Items.IndexOfObject(TObject(TopID));
      if NewTop >= 0 then begin
        ListBox.TopIndex := NewTop;
      end else if (OldTop >= 0) and (OldTop < Items.Count) then begin
        ListBox.TopIndex := OldTop;
      end;
    finally
      ListBox.Items.EndUpdate;
    end;
  end;

  function EnsureBranch(Parent: TTreeNode; const Name: string; NodeType: NativeInt): TTreeNode;
  begin
    Result := Parent.GetFirstChild;
    while Assigned(Result) do begin
      if (NativeInt(Result.Data) = NodeType) and (Result.Text = Name) then begin
        Exit;
      end;
      Result := Result.GetNextSibling;
    end;
    Result := tvRPC.Items.AddChildObject(Parent, Name, Pointer(NodeType));
  end;

  procedure AddTreeCall(const Name, Time: string; CallID: TObject);
  var
    Parent: TTreeNode;
  begin
    Parent := FTVRootNode;
    if Pos(' ', Name) > 0 then begin
      Parent := EnsureBranch(Parent, Piece(Name, ' ', 1), RPCTreeGroup);
    end;
    Parent := EnsureBranch(Parent, Name, RPCTreeName);
    tvRPC.Items.AddChildObject(Parent, ' call time: ' + Time, Pointer(CallID));
  end;

begin //kt //codex 12/22/26 -- begin mod --
  inherited;
  Count := RetainedRPCCount;
  lblStoredCallsNum.Caption := 'Stored Calls: ' + IntToStr(Count);
  SetLength(CallInfo, Count);
  Calls := TStringList.Create;
  try
    for I := Count - 1 downto 0 do begin
      Info := AccessRPCDataByIndex(I, ID);
      if not Assigned(Info) or (Info.Count < 2) then begin
        Continue;
      end;
      if (chkHiding.Checked and (FHiddenRPCNames.IndexOf(Info[0]) >= 0)) or
        ExcludeBySearchTerms(Info) then begin
        Continue;
      end;
      CallInfo[Calls.AddObject(Info[0], TObject(ID))] := Info;
    end;
    SetRPCDataAsReviewed;
    if FCurrentID >= 0 then begin
      Info := AccessRPCData(FCurrentID);
      if not Assigned(Info) or (Info.Count = 0) or
        (chkHiding.Checked and (FHiddenRPCNames.IndexOf(Info[0]) >= 0)) then begin
        FCurrentID := -1;
        memData.Clear;
      end;
    end;
    ViewChanged := Calls.Count <> lbTimeRPCList.Items.Count;
    if not ViewChanged then begin
      for I := 0 to Calls.Count - 1 do begin
        if Calls.Objects[I] <> lbTimeRPCList.Items.Objects[I] then begin
          ViewChanged := True;
          Break;
        end;
      end;
    end;
    if not ViewChanged then begin
      UpdateCallPosition;
      Exit;
    end;

    ViewRows := TStringList.Create;
    ExpandedNodes := TStringList.Create;
    try
      TopKey := NodeKey(tvRPC.TopItem);
      SelectedKey := NodeKey(tvRPC.Selected);
      for I := 0 to tvRPC.Items.Count - 1 do begin
        if tvRPC.Items[I].Expanded then begin
          ExpandedNodes.Add(NodeKey(tvRPC.Items[I]));
        end;
      end;

      tvRPC.Items.BeginUpdate;
      try
        tvRPC.Items.Clear;
        FTVRootNode := tvRPC.Items.AddObject(nil, 'RPC''s by Name', Pointer(RPCTreeGroup));
        for I := 0 to Calls.Count - 1 do begin
          RPCName := Calls[I];
          CallTime := Piece2(CallInfo[I][1], 'Called at: ', 2);
          AddTreeCall(RPCName, CallTime, Calls.Objects[I]);
          ViewRows.AddObject(RPCName + ' - ' + CallTime, Calls.Objects[I]);
          Calls[I] := CallTime + ': ' + RPCName;
        end;
        tvRPC.Items.AlphaSort(True);
        TopNode := nil;
        SelectedNode := nil;
        for I := 0 to tvRPC.Items.Count - 1 do begin
          Node := tvRPC.Items[I];
          Key := NodeKey(Node);
          if ExpandedNodes.IndexOf(Key) >= 0 then begin
            Node.Expand(False);
          end;
          if Key = TopKey then begin
            TopNode := Node;
          end;
          if Key = SelectedKey then begin
            SelectedNode := Node;
          end;
        end;
        tvRPC.Selected := SelectedNode;
        if Assigned(TopNode) then begin
          tvRPC.TopItem := TopNode;
        end;
      finally
        tvRPC.Items.EndUpdate;
      end;

      AssignList(lbTimeRPCList, Calls);
      ViewRows.Sort;
      AssignList(lbNameRPCList, ViewRows);
    finally
      ExpandedNodes.Free;
      ViewRows.Free;
    end;
  finally
    Calls.Free;
  end;
  UpdateCallPosition;
end; //kt //codex 12/22/26 -- end mod --

procedure TfrmBroker.tabRPCViewModeChange(Sender: TObject);
//kt added
var Mode : tViewModes;

begin //tabRPCViewModeChange
  inherited;
  Mode := tViewModes(tabRPCViewMode.TabIndex);
  case Mode of
    rpcvTime: begin
      lbTimeRPCList.Align := alClient;
      lbTimeRPCList.Visible := true;
      tvRPC.Visible := false;
      lbNameRPCList.Visible := false;
    end;
    rpcvName: begin
      lbNameRPCList.Align := alClient;
      lbNameRPCList.Visible := true;
      tvRPC.Visible := false;
      lbTimeRPCList.Visible := false;
    end;
    rpcvTree: begin
      tvRPC.Align := alClient;
      tvRPC.Visible := true;
      lbNameRPCList.Visible := false;
      lbTimeRPCList.Visible := false;
      //kt //codex original --> DoTVSelectNode(FSelectedTVNode);
    end;
  end;
end;

procedure TfrmBroker.tvRPCCollapsing(Sender: TObject; Node: TTreeNode; var AllowCollapse: Boolean);
//kt 3/23
begin
  inherited;
  {
  FCollapsing := true;
  tvRPC.Selected := Node;
  Application.ProcessMessages;
  FCollapsing := false;
  }
end;

procedure TfrmBroker.tvRPCDblClick(Sender: TObject);
begin
  inherited;
  tvRPCClick(Sender);
  if not Assigned(tvRPC.Selected) then exit;
  tvRPC.Selected.Expand(false);
end;

procedure TfrmBroker.FormCreate(Sender: TObject);
begin
  FCollapsing := false;     //kt 3/23
  udMax.Max := GetRPCMax;   //kt 3/23
  //kt //codex original --> FSelectedTVNode := nil;   //kt 9/23
  FCurrentID := -1; //kt //codex 12/22/26
  udMax.Position := GetRPCMax;
  txtMaxCalls.Text := IntToStr(GetRPCMax);
  FSearchTerms := TStringList.Create; //kt
  FHiddenRPCNames := TStringList.Create; //kt //codex 12/22/26
  tabRPCViewModeChange(Sender); //kt 3/23
end;

procedure TfrmBroker.FormDestroy(Sender: TObject);
//kt added
begin
  FHiddenRPCNames.Free; //kt //codex 12/22/26
  FSearchTerms.Free; //kt
  inherited;
end;

procedure TfrmBroker.FormKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    Close;
  end;
end;

procedure TfrmBroker.btnFilterClick(Sender: TObject);
//kt 9/11 added entire unit
//kt note: 3/23/24 -- this filter is different from search filter
var
  frmMemoEdit: TfrmMemoEdit;

begin
  inherited;
  frmMemoEdit := TfrmMemoEdit.Create(Self);
  frmMemoEdit.lblMessage.Caption := 'Add/Del/Edit list of FILTERED RPC calls (No ''*'' matching):';
  frmMemoEdit.memEdit.Lines.Assign(ORNet.FilteredRPCCalls);
  frmMemoEdit.ShowModal;
  ORNet.FilteredRPCCalls.Assign(frmMemoEdit.memEdit.Lines);
  frmMemoEdit.Free;
end;

procedure TfrmBroker.btnRLTClick(Sender: TObject);
var
  startTime, endTime: tDateTime;
  clientVer, serverVer, diffDisplay: string;
  theDiff: integer;
const
  TX_OPTION  = 'OR CPRS GUI CHART';
  disclaimer = 'NOTE: Strictly relative indicator:';
begin
  clientVer := clientVersion(Application.ExeName); // Obtain before starting.

  // Check time lapse between a standard RPC call:
  startTime := now;
  serverVer :=  serverVersion(TX_OPTION, clientVer);
  endTime := now;
  theDiff := milliSecondsBetween(endTime, startTime);
  diffDisplay := intToStr(theDiff);

  // Show the results:
  infoBox('Lapsed time (milliseconds) for sample RPC = ' + diffDisplay + '.', disclaimer, MB_OK);
end;

procedure TfrmBroker.btnClearSrchClick(Sender: TObject);
begin
  inherited;
  edtSearch.Text := '';
  btnSearchClick(Sender);
end;

procedure TfrmBroker.btnSearchClick(Sender: TObject);  //kt added
var SearchText : string;
begin
  inherited;
  SearchText := UpperCase(edtSearch.Text);
  PiecesToList(SearchText, ' ', FSearchTerms);
  LoadRPCDataIntoControls();  //this will filter based in FSearchTerms
  //kt //codex original --> DisplayIDRPCData(FCurrentID);
end;

function TfrmBroker.ExcludeBySearchTerms(SL : TStringList) : boolean;
var i : integer;
    ATerm : string;

  function ContainsTerm(SL : TStringList; ATerm : string) : boolean;
  //Does SL contain ATerm on ANY of its lines?
  var i : integer;
  begin
    Result := false;
    for i := 0 to SL.Count - 1 do begin
      if Pos(ATerm, SL[i]) = 0  then continue;  //not found on this 1 line
      Result := true;
      break;
    end;
  end;

begin
  Result := false;
  for i := 0 to FSearchTerms.Count - 1 do begin
    ATerm := FSearchTerms[i];
    if ContainsTerm(SL, ATerm) then continue;
    Result := true;
    break;
  end;
end;


procedure TfrmBroker.btnClearClick(Sender: TObject);
//kt 9/11 added
begin
  ORNet.RPCCallsClear;
  memData.Lines.Clear; //kt 4/15/10
  cboJumpTo.Text := JumpPrompt; //kt //codex 12/22/26
  //kt FCurrent := 0;
  //kt //codex original --> FCurrentID := 0;  //kt
  FCurrentID := -1; //kt //codex 12/22/26
  LoadRPCDataIntoControls(); //kt //codex 12/22/26
  //kt FRetained := RetainedRPCCount - 1;
  //kt //codex original --> cmdNextClick(Sender);
  tabRPCViewModeChange(Sender);
end;

end.
