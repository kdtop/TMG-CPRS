unit fMultiTIUSign;

//kt Added entire form 9/2020

interface

uses
  System.UITypes,

  Windows, Messages, SysUtils, DateUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ComCtrls, rCore, fFrame, fAddlSigners, Math,fImagePatientPhotoID, fNotes, uCore,
  TMGHTML2, StdCtrls, Buttons, ORCtrls, ORNet, ExtCtrls, OleCtrls, SHDocVw, rMisc,
  rReports, uTMGOptions;

type
  TMultiSignMode = (tmsmUnassigned, tmsmAlerts, tmsmLooseDocs, tmsmLooseDocsAllPts);
  TItemInfoType = (tiitUnassigned, tiitTIU, tiitLab, tiitRadRpt);
  TItemInfo = class(TObject)
  public
    ItemType : TItemInfoType;
    DFN : string;
    PtName : string;
    Message : string;
    IEN8925 : string;
    intIEN8925 : int64;
    XQAID : string;
    FollowupNum : string;
    PtRecLoaded : boolean;
    PtRec: TPtIDInfo;
    LocalHTMLFile : string;
    Signed : boolean;
    PromptToLinkToConsult : boolean;
    DeferredMoveToLoose : boolean;
    //DeferredMoveToLooseTitle : String;
    DeferredConsultItemIEN : integer;
    DeferredConsultCompletionDesired : boolean;
    DeferredToDelete : boolean;
    ProcessDeferredConsultAfterSignature : boolean;
    PromptForAdditionalSigners : boolean;
    ProcessDeferredAdditonalSigners : boolean;
    DeferredAdditionalSignersList : TSignerList; //<-- this is a RECORD
    DeferredSigAction : integer;
    IsLooseDocument : boolean;
    FailMsg : TStringList; //note: default is to be nil.  Only instantiated if problem encountered.
    RptType : string;
    RptQualifier  : string;
    RptRPC : string;
    RptHSTAg : string;
    DateStr : string;
    procedure AddErrMsg(msg : string);
    constructor Create();
    destructor Destroy(); override; //kt //codex 8/30/26
  end;

  TfrmMultiTIUSign = class(TForm)
    pnlTop: TPanel;
    pnlBottom: TPanel;
    pnlLeft: TPanel;
    Splitter1: TSplitter;
    pnlCenter: TPanel;
    Splitter2: TSplitter;
    pnlRight: TPanel;
    pnlRightCenter: TPanel;
    pnlRightBottom: TPanel;
    pnlHTMLEdit: TPanel;
    pnlCenterBottom: TPanel;
    btnPrev: TBitBtn;
    btnAddToSign: TBitBtn;
    btnNext: TBitBtn;
    btnRemove: TBitBtn;
    btnSignAll: TBitBtn;
    pnlRightTop: TPanel;
    lblSignList: TLabel;
    btnCancel: TBitBtn;
    pnlCenterTop: TPanel;
    lblPatientInfo: TLabel;
    lbSelected: TListBox;
    pnlLeftTop: TPanel;
    lblItemsTitle: TLabel;
    WebBrowser: TWebBrowser;
    pnlPatientID: TPanel;
    btnEditZoomOut: TSpeedButton;
    btnEditNormalZoom: TSpeedButton;
    btnEditZoomIn: TSpeedButton;
    PatientImage: TImage;
    btnMoveToLoose: TBitBtn;
    lvUnSelected: TCaptionListView;
    lblNextAppt: TLabel;
    btnDelete: TBitBtn;
    procedure FormActivate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure btnDeleteClick(Sender: TObject);
    procedure lvUnSelectedChange(Sender: TObject; Item: TListItem; Change: TItemChange);
    procedure lvUnSelectedResize(Sender: TObject);
    procedure lvUnSelectedClick(Sender: TObject);
    procedure lvUnSelectedCompare(Sender: TObject; Item1, Item2: TListItem; Data: Integer; var Compare: Integer);
    procedure lvUnSelectedColumnClick(Sender: TObject; Column: TListColumn);
    procedure pnlRightCanResize(Sender: TObject; var NewWidth, NewHeight: Integer; var Resize: Boolean);
    procedure pnlCenterBottomResize(Sender: TObject);
    procedure btnMoveToLooseClick(Sender: TObject);
    procedure PatientImageMouseLeave(Sender: TObject);
    procedure PatientImageMouseEnter(Sender: TObject);
    procedure btnEditZoomInClick(Sender: TObject);
    procedure btnEditNormalZoomClick(Sender: TObject);
    procedure btnEditZoomOutClick(Sender: TObject);
    procedure btnSignAllClick(Sender: TObject);
    procedure lbSelectedClick(Sender: TObject);
    procedure lbSelectedDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState); //kt //codex 11/3/26
    procedure btnRemoveClick(Sender: TObject);
    procedure btnNextClick(Sender: TObject);
    procedure btnPrevClick(Sender: TObject);
    procedure lbUnSelectedClick(Sender: TObject);
    procedure btnAddToSignClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
    ItemInfoList : TList; //will own objects.  Will hold TItemInfo objects
    ESCode : string;
    FZoomValue : integer;
    FZoomStep : integer;  //e.g. 5% change with each zoom in
    FInitZoomValue : integer;
    SelectedDFN : string;
    //ColLeftWidth, ColCenterWidth, ColRightWidth : integer;
    frmPatientPhotoID : TfrmPatientPhotoID;
    FsortCol: integer;
    FsortDirection: string;
    FsortAscending: boolean;
    FMaximizedOnce:Boolean;
    FFormMode: TMultiSignMode;
    FItemsTitleName : string;
    procedure WndProc(var Msg:TMessage); override; //kt //codex 8/30/26
    procedure LoadInfoListIntoLV;
    Procedure InitializeFromAlerts(Items : TListItems);
    Procedure InitializeFromLoose();
    Procedure InitializeFromLooseAllPts();
    procedure SetupAlertInfoList(Items : TListItems);
    procedure SetupLooseInfoList(Items : TStringList; MultiplePatients: boolean);
    procedure LoadNoteForView(ItemInfo : TItemInfo);
    function PatientDisplayName(ItemInfo : TItemInfo) : string;
    procedure UpdateButtonEnableStates;
    procedure MoveItemBetweenLists(j : integer; CurLB:TListBox; TargetLB : TListView);overload;
    procedure MoveItemBetweenLists(j : integer; CurLB:TListView; TargetLB : TListBox); overload;
    procedure DisplayFromList(LB : TListBox);
    procedure DisplayFromListView(LV : TListView);
    function UniqueFilename(FolderPath : string; FileSuffix : string) : string;
    function ProcessOne(ItemInfo : TItemInfo; ESCode : string) : boolean;  //result TRUE if successful sign.
    function SignOneTIU(ItemInfo : TItemInfo; ESCode : string) : boolean;  //result TRUE if successful sign.
    function DeleteOneTIU(ItemInfo : TItemInfo): boolean;  //result TRUE if note deleted
    function AllowSignature(ItemInfo : TItemInfo): Boolean;
    function SelectedItemInfoFromLB(LB : TListBox) : TItemInfo;
    function SelectedItemInfoFromLV(LV : TListView) : TItemInfo;
    procedure IdentifyAdditionalSigners(ItemInfo : TItemInfo);
    procedure SetZoom(Pct : integer);
    procedure ZoomReset;
    procedure ZoomIn;
    procedure ZoomOut;
    function ProcessDeltaDocumentStatus(ItemInfo : TItemInfo; Status : string):boolean;
    procedure TransferCurrentFromUnselectedToActionList();
    procedure UpdateLabels;
    procedure SetFormMode(Value : TMultiSignMode);
  public
    { Public declarations }
    property  FormMode: TMultiSignMode read FFormMode write SetFormMode;
  end;


function ShowMultiAlertsSign(Items : TListItems) : boolean;
function ShowMultiLooseSign() : boolean;
function ShowMultiLooseSignForAllPatients() : boolean;


implementation

{$R *.dfm}

uses VAUtils, ORFn, uConst, StrUtils, fSignItem, fImages, uImages,
     uTIU, rTIU, uHTMLTools, fConsultLink;

const
  BlankWebPage = 'about:blank';
  WM_MYMAXIMIZE = WM_USER + 1;

  TIU_STATUS_LOOSE = 'LOOSE';
  TIU_STATUS_UNSIGNED = 'UNSIGNED';

  DATE_FORMAT_STR = 'yyyy-mm-dd';

//===========================================================
//===========================================================
function InstantiateForm(Mode: TMultiSignMode): TfrmMultiTIUSign;
var
  aMultiTIUSignForm: TfrmMultiTIUSign;
  InitialBounds:string;
  InitPnlLeft,InitPnlCenter,InitZoom : string;
  InitLeftWidth,InitCenterWidth : integer;
begin
  InitialBounds := sCallV('ORWCH LOADSIZ',['frmMultiTIUSign']);
  InitPnlLeft := sCallV('ORWCH LOADSIZ',['frmMultiTIUSign.pnlLeft']);
  InitPnlCenter := sCallV('ORWCH LOADSIZ',['frmMultiTIUSign.pnlCenter']);
  InitZoom := sCallV('ORWCH LOADSIZ',['frmMultiTIUSign.ZoomValue']);
  aMultiTIUSignForm := TfrmMultiTIUSign.Create(Application);
  aMultiTIUSignForm.SetFormMode(Mode);
  if InitialBounds<>'' then begin
    aMultiTIUSignForm.Left := strtoint(piece(InitialBounds,',',1));
    aMultiTIUSignForm.Top := strtoint(piece(InitialBounds,',',2));
    aMultiTIUSignForm.Width := strtoint(piece(InitialBounds,',',3));
    aMultiTIUSignForm.Height := strtoint(piece(InitialBounds,',',4));
  end;
  if InitPnlLeft<>'' then begin
    InitLeftWidth := strtoint(piece(InitPnlLeft,',',1));
    if InitLeftWidth > 1 then aMultiTIUSignForm.pnlLeft.Width := InitLeftWidth;
  end;
  if InitPnlCenter<>'' then begin
    InitCenterWidth := strtoint(piece(InitPnlCenter,',',1));
    if (aMultiTIUSignForm.pnlLeft.Width+InitCenterWidth+20)<aMultiTIUSignForm.width then
      aMultiTIUSignForm.pnlCenter.Width := strtoint(piece(InitPnlCenter,',',1));
  end;
  if InitZoom<>'' then begin
    aMultiTIUSignForm.FInitZoomValue := strtoint(piece(InitZoom,',',1));
  end else begin
    aMultiTIUSignForm.FInitZoomValue := -1;
  end;
  Result := aMultiTIUSignForm;
end;


function ShowMultiLooseSign() : boolean;
//Result: True if some documents were changed (i.e. refresh of documents ListView will be needed)
var
  frmMultiTIUSign: TfrmMultiTIUSign;
begin
  result := false;
  frmMultiTIUSign := InstantiateForm(tmsmLooseDocs);
  try
    frmMultiTIUSign.InitializeFromLoose();
    if frmMultiTIUSign.ShowModal = mrOK then begin
      result := true;
    end;
  finally
    frmMultiTIUSign.Free;
  end;
end;

function ShowMultiLooseSignForAllPatients() : boolean;
//Result: True if some documents were changed (i.e. refresh of documents ListView will be needed)
var
  frmMultiTIUSign: TfrmMultiTIUSign;
begin
  result := false;
  frmMultiTIUSign := InstantiateForm(tmsmLooseDocsAllPts);
  try
    frmMultiTIUSign.InitializeFromLooseAllPts();
    if frmMultiTIUSign.ShowModal = mrOK then begin
      result := true;
    end;
  finally
    frmMultiTIUSign.Free;
  end;
end;

function ShowMultiAlertsSign(Items : TListItems) : boolean;
//Result: True if some documents were signed (i.e. refresh of alerts will be needed)
//NOTE: AllItems contents should NOT BE MODIFIED!  They are owned and managed by sender.
//Input: Items is really lstvAlerts.Items
var
  frmMultiTIUSign: TfrmMultiTIUSign;
begin
  result := false;
  frmMultiTIUSign := InstantiateForm(tmsmAlerts);
  try
    frmMultiTIUSign.InitializeFromAlerts(Items);
    if frmMultiTIUSign.ShowModal = mrOK then begin
      result := true;
    end;
  finally
    frmMultiTIUSign.Free;
  end;
end;



(*   //original unified function
function ShowMultiAlertsSign(Items : TListItems) : boolean;
//Result: True if some documents were signed (i.e. refresh of alerts will be needed)
//NOTE: AllItems contents should NOT BE MODIFIED!  They are owned and managed by sender.
//Input: Items is really lstvAlerts.Items
var
  frmMultiTIUSign: TfrmMultiTIUSign;
  InitialBounds:string;
  InitPnlLeft,InitPnlCenter,InitZoom : string;
  InitLeftWidth,InitCenterWidth : integer;
begin
  result := false;

  InitialBounds := sCallV('ORWCH LOADSIZ',['frmMultiTIUSign']);
  InitPnlLeft := sCallV('ORWCH LOADSIZ',['frmMultiTIUSign.pnlLeft']);
  InitPnlCenter := sCallV('ORWCH LOADSIZ',['frmMultiTIUSign.pnlCenter']);
  InitZoom := sCallV('ORWCH LOADSIZ',['frmMultiTIUSign.ZoomValue']);
  frmMultiTIUSign := TfrmMultiTIUSign.Create(Application);
  try
    frmMultiTIUSign.Initialize(Items);
    {MOVED TO FORM SHOW }
    if InitialBounds<>'' then begin
      frmMultiTIUSign.Left := strtoint(piece(InitialBounds,',',1));
      frmMultiTIUSign.Top := strtoint(piece(InitialBounds,',',2));
      frmMultiTIUSign.Width := strtoint(piece(InitialBounds,',',3));
      frmMultiTIUSign.Height := strtoint(piece(InitialBounds,',',4));
    end;
    if InitPnlLeft<>'' then begin
      InitLeftWidth := strtoint(piece(InitPnlLeft,',',1));
      if InitLeftWidth > 1 then frmMultiTIUSign.pnlLeft.Width := InitLeftWidth;
    end;
    if InitPnlCenter<>'' then begin
      InitCenterWidth := strtoint(piece(InitPnlCenter,',',1));
      if (frmMultiTIUSign.pnlLeft.Width+InitCenterWidth+20)<frmMultiTIUSign.width then
        frmMultiTIUSign.pnlCenter.Width := strtoint(piece(InitPnlCenter,',',1));
    end;
    if InitZoom<>'' then begin
      //frmMultiTIUSign.FZoomValue := strtoint(piece(InitZoom,',',1));
      //frmMultiTIUSign.SetZoom(strtoint(piece(InitZoom,',',1)));
      frmMultiTIUSign.FInitZoomValue := strtoint(piece(InitZoom,',',1));
    end else begin
      frmMultiTIUSign.FInitZoomValue := -1;
    end;
    if frmMultiTIUSign.ShowModal = mrOK then begin
      result := true;
    end;
  finally
    frmMultiTIUSign.Free;
  end;
end;
*)
//===========================================================
//===========================================================

//=======================================

constructor TItemInfo.Create();
begin
  inherited;
  ItemType := tiitUnassigned;
  DFN := '';
  PtName := '';
  Message := '';
  IEN8925 := '';
  intIEN8925 := 0;
  XQAID := '';
  FollowupNum := '';
  PtRecLoaded := false;
  LocalHTMLFile := '';
  Signed := false;
  PromptToLinkToConsult := false;
  DeferredMoveToLoose := false;
  DeferredConsultItemIEN := 0;
  DeferredConsultCompletionDesired := false;
  DeferredToDelete := false;
  ProcessDeferredConsultAfterSignature := false;
  PromptForAdditionalSigners := false;
  ProcessDeferredConsultAfterSignature := false;
  IsLooseDocument := false;
  DeferredSigAction := 0;
  FailMsg := nil;
  RptType := '';
  RptQualifier  := '';
  RptRPC := '';
  RptHSTAg := '';
  DateStr := '';
end;

destructor TItemInfo.Destroy();
begin
  DeleteFile(self.LocalHTMLFile);
  DeferredAdditionalSignersList.Signers.Free;
  if assigned(self.FailMsg) then FailMsg.Free;
  inherited;
end;

procedure TItemInfo.AddErrMsg(msg : string);
begin
  if not assigned(FailMsg) then FailMsg := TStringList.Create;
  FailMsg.Add(msg);
end;


//===========================================================

procedure TfrmMultiTIUSign.SetFormMode(Value : TMultiSignMode);

begin
  case Value of
    tmsmUnassigned,
    tmsmAlerts: begin
      btnMoveToLoose.Visible := true;
      FItemsTitleName := 'Alerted';
    end;
    tmsmLooseDocs,
    tmsmLooseDocsAllPts: begin
      btnMoveToLoose.Visible := false;
      FItemsTitleName := 'Loose';
    end;
  end;
  FFormMode := Value;
  lblItemsTitle.Caption := FItemsTitleName + ' Notes';
end;


procedure TfrmMultiTIUSign.FormActivate(Sender: TObject);
begin
  if not FMaximizedOnce then begin
    if uTMGOptions.ReadInteger('MultiSignWindowState',0) = 2 then WindowState := wsMaximized;
    FMaximizedOnce := True;
  end;
end;

procedure TfrmMultiTIUSign.FormClose(Sender: TObject; var Action: TCloseAction);
var Bounds,SaveResults:string;
begin
   Bounds := inttostr(Self.Left)+','+inttostr(Self.Top);
   Bounds := Bounds+','+inttostr(Self.Width)+','+ inttostr(Self.Height);
   SaveResults := sCallV('ORWCH SAVESIZ',['frmMultiTIUSign',Bounds]);
   Bounds := inttostr(pnlLeft.Width)+',0,0,0';
   SaveResults := sCallV('ORWCH SAVESIZ',['frmMultiTIUSign.pnlLeft',Bounds]);
   Bounds := inttostr(pnlCenter.Width)+',0,0,0';
   SaveResults := sCallV('ORWCH SAVESIZ',['frmMultiTIUSign.pnlCenter',Bounds]);
   Bounds := inttostr(FZoomValue)+',0,0,0';
   SaveResults := sCallV('ORWCH SAVESIZ',['frmMultiTIUSign.ZoomValue',Bounds]);
   uTMGOptions.WriteInteger('MultiSignWindowState',integer(WindowState));
end;

procedure TfrmMultiTIUSign.FormCreate(Sender: TObject);
begin
  ItemInfoList := TList.create();
  FFormMode:= tmsmUnassigned;
  FZoomValue := 100;  //100%
  FZoomStep := 20;  //e.g. 5% change with each zoom in
end;

procedure TfrmMultiTIUSign.FormDestroy(Sender: TObject);
var i : integer;
begin
  for i := 0 to ItemInfoList.Count - 1 do begin
    TItemInfo(ItemInfoList[i]).Free;  //destructor will free up files, objects etc.
  end;
  ItemInfoList.Free;
end;

procedure TfrmMultiTIUSign.FormShow(Sender: TObject);
begin
  if lvUnSelected.Items.Count > 0 then begin
    lblItemsTitle.Caption := FItemsTitleName + ' Notes ('+inttostr(lvUnSelected.Items.Count)+' total)';
    lvUnSelected.ItemIndex := 0;
    lvUnSelectedClick(self);
    Application.ProcessMessages;
    if FInitZoomValue<>-1 then SetZoom(FInitZoomValue);
  end;
  UpdateButtonEnableStates;
  FsortDirection := 'F';
  FsortAscending := true;
  //if FInitZoomValue<>-1 then SetZoom(FInitZoomValue);
  //if uTMGOptions.ReadInteger('MultiSignWindowState',0) = 2 then PostMessage(Handle, WM_MYMAXIMIZE, 0, 0);
end;

procedure TfrmMultiTIUSign.WndProc(var Msg:TMessage);
begin
  if Msg.Msg = WM_MYMAXIMIZE then begin
    WindowState := wsMaximized;
    exit;
  end;
  inherited WndProc(Msg);
end;


Procedure TfrmMultiTIUSign.InitializeFromLoose();
var
  Items : TStringList;

begin
  Items := TStringList.Create;
  ListNotesForTree(Items, NC_LOOSE_DOCS, 0, 0, 0, 0, false);  //Load items via RPC call.
  try
    SetupLooseInfoList(Items, false);
    LoadInfoListIntoLV;
  finally
    Items.Free;
  end;
end;

Procedure TfrmMultiTIUSign.InitializeFromLooseAllPts();
var
  Items : TStringList;

begin
  Items := TStringList.Create;
  //TO DO .. change NC_LOOSE_DOCS_ALL_PTS definition to value expected by RPC
  ListNotesForTree(Items, NC_LOOSE_DOCS_ALL_PTS, 0, 0, 0, 0, false);  //Load items via RPC call.
  try
    SetupLooseInfoList(Items, true);
    LoadInfoListIntoLV;
  finally
    Items.Free;
  end;
end;

procedure TfrmMultiTIUSign.InitializeFromAlerts(Items : TListItems);
//NOTE: Items contents should NOT BE MODIFIED!  They are owned and managed by sender.
//Input: Items is really lstvAlerts.Items
begin
  SetupAlertInfoList(Items);  //fills self.ItemInfoList
  LoadInfoListIntoLV;
end;

procedure TfrmMultiTIUSign.LoadInfoListIntoLV;
//Put elements from local ItemInfoList into form control lvUnSelected
var
  i : integer;
  ItemInfo : TItemInfo;
  NewItem: TListItem;
begin
  for i := 0 to ItemInfoList.Count - 1 do begin
    ItemInfo := TItemInfo(ItemInfoList[i]);
    NewItem := lvUnSelected.Items.Add;
    //Date := piece(ItemInfo.XQAID,';',3);
    //Date := FormatFMDateTime('mmm dd,yyyy', strtofloat(Date));
    //NewItem.Caption := Date;
    NewItem.Caption := ItemInfo.DateStr;
    NewItem.SubItems.Add(ItemInfo.PtName);
    NewItem.SubItems.Add(ItemInfo.Message);
    NewItem.Data := Pointer(i);
  end;

end;

procedure TfrmMultiTIUSign.SetupLooseInfoList(Items : TStringList; MultiplePatients: boolean);
//NOTE: Items contents is owned locally.  Could be modified.
(* Example of Items
  777968^INSURANCE NOTE;^3240110.01^MILx, GERx^168;KEVIN S TOPPENBERG, MD;TOPPENBERG,KEVIN S^Laughlin_Office^loose^Visit: 01/10/24;3240110.01^Dis: 01/10/24;3240110.01^^2^^^11^^$F866F7^$F866F7^Created: 01/12/24;3240112.075204
  793147^INSURANCE NOTE;^3240516.01^MILx, GERx^168;KEVIN S TOPPENBERG, MD;TOPPENBERG,KEVIN S^Laughlin_Office^loose^Visit: 05/16/24;3240516.01^Dis: 05/16/24;3240516.01^^2^^^11^^$F866F7^$F866F7^Created: 06/03/24;3240603.091135
  807000^INSURANCE NOTE;^3241008.01^MILx, GERx^168;KEVIN S TOPPENBERG, MD;TOPPENBERG,KEVIN S^Laughlin_Office^loose^Visit: 10/08/24;3241008.01^Dis: 10/08/24;3241008.01^^2^^^11^^$F866F7^$F866F7^Created: 10/11/24;3241011.08211
  827171^INSURANCE NOTE;^3250218.01^MILx, GERx^168;KEVIN S TOPPENBERG, MD;TOPPENBERG,KEVIN S^Laughlin_Office^loose^Visit: 02/18/25;3250218.01^Dis: 02/18/25;3250218.01^^2^^^11^^$F866F7^$F866F7^Created: 02/27/25;3250227.092252
  844385^INSURANCE NOTE;^3250716.01^MILx, GERx^168;KEVIN S TOPPENBERG, MD;TOPPENBERG,KEVIN S^Laughlin_Office^loose^Visit: 07/16/25;3250716.01^Dis: 07/16/25;3250716.01^^2^^^11^^$F866F7^$F866F7^Created: 07/17/25;3250717.080722

 piece 1:  TIU_IEN (IEN_8925)
       2:  DisplayTitle         e.g. Addendum to LAB/XRAYS/STUDIES RESULTS
       3:  FMReferenceDate(#1301)   e.g. 3150422.174108
       4:  PatientName   e.g. ZZTEST, BABY  (Z0103)
       5:  AuthorIEN;AuthorSigName;AuthorName   e.g. 168;KEVIN S TOPPENBERG, MD;TOPPENBERG,KEVIN S
       6:  LocationName   e.g. Laughlin_Office
       7:  Status  e.g. unsigned
       8:  Adm[or Visit]: DateStr;FMDT   e.g. Visit: 04/21/15;3150421.083119
       9:  Dis: DateStr;FMDT   e.g. "        ;"
      10:  REQUESTING PACKAGE REFERENCE IEN(var ptr)  e.g. ""
      11:  Image Count   e.g. 0
      12:  Subject(#1701)  e.g. ""
      13:  Prefix (child indicator)   e.g. "+"
      14:  ParentIEN (#.06), or IDParentien (#2101), or Context, or 1  e.g. 361381
      15:  ID Sort indicator  e.g.  ""
      16:  Highlight Note  ELH   8/4/16
      17:  Hospital Note   ELH   4/30/19
      18:  Creation Date   ELH   1/28/25
      19:  PatientDFN  <-- present if context # was NC_LOOSE_DOCS_ALL_PTS.
*)
var
  OneStr : string;
  ItemInfo : TItemInfo;
  ADFN : string;
  FMDateStr : string;
  i : integer;
begin
  ItemInfo := nil;
  for i := 0 to Items.Count - 1 do begin
    OneStr := Items.Strings[i];
    ItemInfo := TItemInfo.Create; //will be owned by ItemInfoList
    ItemInfo.ItemType := tiitTIU;
    ItemInfo.IEN8925 := Piece(OneStr, U, 1);
    ItemInfo.intIEN8925 := StrToIntDef(ItemInfo.IEN8925, 0);
    ItemInfo.IsLooseDocument:= true;
    if MultiplePatients then begin
      ADFN := Piece(OneStr, U, 19);
    end else begin
      ADFN := Patient.DFN;
    end;
    ItemInfo.DFN := ADFN;
    FMDateStr := Piece(Piece(OneStr, U, 18),';',2);
    ItemInfo.DateStr := FormatFMDateTime(DATE_FORMAT_STR, StrToFloat(FMDateStr));
    ItemInfo.PtName := Piece(OneStr, U, 4);
    ItemInfo.Message := Piece(OneStr, U, 2);
    ItemInfoList.Add(ItemInfo);
    ItemInfo := nil;
  end;
end;

procedure TfrmMultiTIUSign.SetupAlertInfoList(Items : TListItems);
//NOTE: Items contents should NOT BE MODIFIED!  They are owned and managed by sender.
var
  i,j : integer;
  XQAID, XQData, x : string;
  AlertType: string;
  tempS : string;
  ADFN : string;
  ItemInfo : TItemInfo;
  AFollowUp : integer;
  OneStudy, CaseNum : string;
  SelectID : string;
  var
  (* RecordID : string; *)
  Data  : TStringList;
  OrderIFN : string;
  DT,SDT,EDT : string;

begin
  Data := TStringList.Create;
  try
    ItemInfo := nil;
    ADFN := '0'; //default
    //Filter out entries that are not documents to be signed
    for i := 0 to Items.Count - 1 do begin
      { Items[i].Selected    =  Boolean TRUE if item is selected
            "   .Caption     =  Info flag ('I')
            "   .SubItems[0] =  Patient ('ABC,PATIE (A4321)')
            "   .    "   [1] =  Patient location ('[2B]')
            "   .    "   [2] =  Alert urgency level ('HIGH, Moderate, low')
            "   .    "   [3] =  Alert date/time ('2002/12/31@12:10')
            "   .    "   [4] =  Alert message ('New order(s) placed.')
            "   .    "   [5] =  Forwarded by/when
            "   .    "   [6] =  XQAID ('OR,66,50;1416;3021231.121024')
                                       'TIU6028;1423;3021203.09')
            "   .    "   [7] =  Remove without processing flag ('YES')
            "   .    "   [8] =  Forwarding comments (if applicable) }
      if Items[i].Caption = 'I' then continue;   //information only alert.
      XQAID := Items[i].SubItems[6];
      AlertType := Copy(XQAID, 1, 3);
      if AlertType = 'TIU' then begin  //e.g. TIU6028;1423;3021203.09
        x := GetTIUAlertInfo(XQAID);    //658502^11514^903
        if (Piece(x, U, 2) <> '') and (Piece(x, U, 4) <> 'Y') then begin   //11/19/20
          ItemInfo := TItemInfo.Create; //owned by ItemInfoList
          ItemInfo.ItemType := tiitTIU;
          tempS := piece(XQAID,';',1);
          //kt //codex original --> ItemInfo.IEN8925 := MidStr(tempS, 4, length(tempS));
          ItemInfo.IEN8925 := Copy(tempS, 4, length(tempS)); //kt //codex 8/3/26
          ItemInfo.intIEN8925 := StrToIntDef(ItemInfo.IEN8925, 0);
          ADFN := Piece(x, U, 2);  //*DFN*
          ItemInfo.FollowupNum := Piece(Piece(x, U, 3), ';', 1);  //Matches Notification types in uConst, e.g. NF_NOTES_UNSIGNED_NOTE
          ItemInfo.PromptToLinkToConsult := (GetTMGPSCode(ItemInfo.intIEN8925) = 'C');
          ItemInfo.PromptForAdditionalSigners := DisplayCosignerDialog(ItemInfo.intIEN8925);
        end;
      end else if AlertType = 'OR,' then begin       // e.g. 'OR,75730,22;168;3211101.162004'
        ADFN := Piece(XQAID, ',', 2);  //*DFN*
        AFollowUp := StrToIntDef(Piece(Piece(XQAID, ';', 1), ',', 3), 0);  //kt Matches Notification types in uConst, e.g. NF_NOTES_UNSIGNED_NOTE
        XQData := GetXQAData(XQAID); //in rCore    //e.g. '6788898.858362~1'
        if AFollowUp in [NF_IMAGING_RESULTS, NF_ABNORMAL_IMAGING_RESULTS, NF_IMAGING_RESULTS_AMENDED] then begin
          SelectID := 'i' + Piece(XQData, '~', 1) + '-' + Piece(XQData, '~', 2); //From fReports.ProcessNotifications  //e.g. i6788898.858362-1
          Data.Clear;
          ListImagingExamsForDFN(Data, ADFN);
          for j := 0 to Data.Count - 1 do begin
            OneStudy := Data[j];  //e.g. 'Family Phys of Greeneville;777^i6788898.858362-1^11/01/2021 14:15^CT CHEST WITH CONTRAST^Electronically Filed^Complete^7^[+]^N^^'
            x := Piece(OneStudy, ';',2);
            x := Piece(x, '^',2);
            if x <> SelectID then continue;
            ItemInfo := TItemInfo.Create; //owned by ItemInfoList
            ItemInfo.ItemType := tiitRadRpt;
            // Save enough info to call: rReports.LoadReportTextForDFN()
            ItemInfo.RptType := '18:IMAGING (LOCAL ONLY)';  //note: only the '18' part is used on server. --> points to ORPP IMAGING entry ('6) in OE/RR REPORT file.
            CaseNum := Piece(OneStudy, '^', 7);
            ItemInfo.RptQualifier  := SelectID+'#'+CaseNum;
            break; //note: should only match against 1 study, and thus create only 1 ItemInfo.
          end;
        end else if AFollowup in [NF_LAB_RESULTS, NF_ABNORMAL_LAB_RESULTS] then begin //from TfrmLabs.ProcessNotifications;
          OrderIFN := Piece(XQData, '@', 1);
          if OrderIFN = '0'  then begin
            ItemInfo := TItemInfo.Create; //owned by ItemInfoList
            ItemInfo.ItemType := tiitLab;
            // Save enough info to call: rReports.LoadReportTextForDFN()
            ItemInfo.RptType := '612:LAB RESULTS REPORT';  //Note: Only 612 part is used on server.
            DT := piece(piece(XQData,'|',2),';',2);
            SDT := piece(DT,'.',1)+'.000000';
            EDT := piece(DT,'.',1)+'.999999';
            ItemInfo.RptQualifier := 'TMG'+SDT+';'+EDT;
          end;
        end;
        if assigned(ItemInfo) then begin
          ItemInfo.RptRPC := 'ORWRP REPORT TEXT';
          ItemInfo.RptHSTag := '';
        end;
      end;
      if assigned(ItemInfo) then begin
        ItemInfo.DFN := ADFN;
        ItemInfo.XQAID := XQAID;
        //ItemInfo.DateStr := FormatFMDateTime('mmm dd,yyyy', strtofloat(piece(XQAID,';',3)));
        ItemInfo.DateStr := FormatFMDateTime(DATE_FORMAT_STR, strtofloat(piece(XQAID,';',3)));
        ItemInfo.PtName := Items[i].SubItems[0];
        ItemInfo.Message := Items[i].SubItems[4];
        ItemInfoList.Add(ItemInfo);
        ItemInfo := nil;
      end;
    end;
  finally
    Data.Free;
  end;
end;


procedure TfrmMultiTIUSign.btnAddToSignClick(Sender: TObject);
var ItemInfo : TItemInfo;
    Success : boolean;
begin
  //ItemInfo := SelectedItemInfoFromLB(lvUnSelected);
  ItemInfo := SelectedItemInfoFromLV(lvUnSelected);
  if not assigned(ItemInfo) then exit;

  if ItemInfo.PromptToLinkToConsult then begin
    Success := DeferLinkConsult(ItemInfo.intIEN8925, ItemInfo.DFN,
                                ItemInfo.DeferredConsultItemIEN,
                                ItemInfo.DeferredConsultCompletionDesired);
    ItemInfo.ProcessDeferredConsultAfterSignature := Success;
  end;

  if ItemInfo.PromptForAdditionalSigners then
    IdentifyAdditionalSigners(ItemInfo);

  TransferCurrentFromUnselectedToActionList();
end;

procedure TfrmMultiTIUSign.TransferCurrentFromUnselectedToActionList();
var j : integer;
begin
  WebBrowser.Navigate('about:blank');
  j := lvUnSelected.ItemIndex;
  MoveItemBetweenLists(j, lvUnSelected, lbSelected);
  while j >= lvUnSelected.Items.Count do dec(j);
  lvUnSelected.ItemIndex := j;
  lvUnselected.SetFocus;
  lbUnSelectedClick(nil);
  UpdateButtonEnableStates;
end;


procedure TfrmMultiTIUSign.IdentifyAdditionalSigners(ItemInfo : TItemInfo);
//Copied and modified from TfrmNotes.IdentifyAddlSigners(NoteIEN : int64; ARefDate: TFMDateTime);
var
  //kt //codex original --> Exclusions: TStrings;   //this will be mirror of RPCBrokerV.Results
  Exclusions: TStrings; //kt //codex 11/27/26
  x, y: boolean;
  ActionSts: TActionRec;
  ARefDate: TFMDateTime;
  Success : boolean;
  SignerList : TSignerList;  //alias

begin
  x := CanChangeCosigner(ItemInfo.intIEN8925);
  ActOnDocument(ActionSts, ItemInfo.intIEN8925, 'IDENTIFY SIGNERS');
  y := ActionSts.Success;
  if x and not y then begin
    ItemInfo.AddErrMsg('Changing cosigner not supported');
    exit;
  end else if y and not x then begin
    ItemInfo.DeferredSigAction := SG_ADDITIONAL
  end else if x and y then begin
    ItemInfo.DeferredSigAction := SG_BOTH
  end else begin
    ItemInfo.AddErrMsg(ActionSts.Reason);
    ItemInfo.DeferredSigAction := 0;
    Exit;
  end;

  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   Exclusions := GetCurrentSigners(ItemInfo.intIEN8925);  //Exclusions is mirror of RPCBrokerV.Results
  //kt //codex original -->   ARefDate := 0;  //not used in this case...
  //kt //codex original -->   SignerList := ItemInfo.DeferredAdditionalSignersList;
  //kt //codex original -->   SelectAdditionalSigners(Font.Size, ItemInfo.intIEN8925, ItemInfo.DeferredSigAction, Exclusions, SignerList, CT_NOTES, ARefDate);
  Exclusions := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    GetCurrentSigners(ItemInfo.intIEN8925, Exclusions);
    ARefDate := 0;  //not used in this case...
    SignerList := ItemInfo.DeferredAdditionalSignersList;
    SelectAdditionalSigners(Font.Size, ItemInfo.intIEN8925, ItemInfo.DeferredSigAction, Exclusions, SignerList, CT_NOTES, ARefDate);
  finally
    Exclusions.Free;
  end; //kt //codex 11/27/26 -- end mod --
  if assigned(SignerList.Signers) then Success := (SignerList.Signers.Count > 0) else Success := false;
  ItemInfo.ProcessDeferredAdditonalSigners := Success;

end;

procedure TfrmMultiTIUSign.lbSelectedDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
//kt //codex added entire procedure 11/3/26
var
  DataIndex: Integer;
  ItemInfo: TItemInfo;
  ListBox: TListBox;
  IsDeletion: Boolean;
  Marker: string;
  TextLeft: Integer;
begin
  ListBox := TListBox(Control);
  ListBox.Canvas.Font.Assign(ListBox.Font);
  if odSelected in State then begin
    ListBox.Canvas.Font.Color := clHighlightText;
    ListBox.Canvas.Brush.Color := clHighlight;
  end else begin
    ListBox.Canvas.Brush.Color := ListBox.Color;
  end;
  if (Index >= 0) and (Index < ListBox.Items.Count) then begin
    IsDeletion := False;
    DataIndex := Integer(ListBox.Items.Objects[Index]);
    if Assigned(ItemInfoList) and (DataIndex >= 0) and (DataIndex < ItemInfoList.Count) then begin
      ItemInfo := TItemInfo(ItemInfoList[DataIndex]);
      if Assigned(ItemInfo) then begin
        IsDeletion := ItemInfo.DeferredToDelete;
      end;
    end;
    ListBox.Canvas.Brush.Style := bsSolid;
    ListBox.Canvas.FillRect(Rect);
    ListBox.Canvas.Brush.Style := bsClear;
    ListBox.Canvas.Font.Name := 'Segoe UI Symbol';
    ListBox.Canvas.Font.Style := [];
    if IsDeletion then begin
      Marker := 'X';
      ListBox.Canvas.Font.Color := clRed;
    end else begin
      Marker := #$2713;
      ListBox.Canvas.Font.Color := clGreen;
    end;
    TextLeft := Rect.Left + ListBox.Canvas.TextWidth('W') + 6;
    ListBox.Canvas.TextRect(Rect, Rect.Left + 2, Rect.Top, Marker);
    ListBox.Canvas.Font.Assign(ListBox.Font);
    if odSelected in State then begin
      ListBox.Canvas.Font.Color := clHighlightText;
    end;
    if IsDeletion then begin
      ListBox.Canvas.Font.Style := ListBox.Canvas.Font.Style + [fsStrikeOut];
    end;
    ListBox.Canvas.TextRect(Rect, TextLeft, Rect.Top, ListBox.Items[Index]);
    if odFocused in State then begin
      ListBox.Canvas.DrawFocusRect(Rect);
    end;
  end;
end;

procedure TfrmMultiTIUSign.btnRemoveClick(Sender: TObject);
var j : integer;
    ItemInfo : TItemInfo;
begin
  ItemInfo := SelectedItemInfoFromLB(lbSelected);
  if not assigned(ItemInfo) then exit;
  if ItemInfo.PromptToLinkToConsult then begin //clear any prior choice for linking to consult.
    ItemInfo.DeferredConsultItemIEN := 0;
    ItemInfo.DeferredConsultCompletionDesired := false;
    ItemInfo.ProcessDeferredConsultAfterSignature := false;
  end;
  ItemInfo.DeferredMoveToLoose := false;
  //ItemInfo.DeferredMoveToLooseTitle := '';
  ItemInfo.DeferredToDelete := false;
  j := lbSelected.ItemIndex;
  MoveItemBetweenLists(j, lbSelected, lvUnSelected);
  lvUnSelected.AlphaSort;
  lvUnSelected.ItemIndex := lvUnSelected.Items.Count-1;
  lvUnSelected.SetFocus;
  UpdateLabels;
end;


procedure TfrmMultiTIUSign.MoveItemBetweenLists(j : integer; CurLB:TListBox; TargetLB : TListView);
var s: string;
var
(* Date: string; *)
    i : integer;
    NewItem : TListItem;
begin
  if j < 0 then exit;
  s := CurLB.Items.Strings[j];
  i := Integer(curLB.Items.Objects[j]);
  CurLB.Items.Delete(j);
  //TargetLB.AddItem(s, pointer(i));
  NewItem := TargetLB.Items.Add;
  NewItem.Caption := piece(s,'^',1);
  NewItem.SubItems.Add(piece(s,'^',2));
  NewItem.SubItems.Add(piece(s,'^',3));
  NewItem.Data := Pointer(i);
end;

procedure TfrmMultiTIUSign.MoveItemBetweenLists(j : integer; CurLB:TListView; TargetLB : TListBox);
var s : string;
    Item : TListItem;
    i : integer;
begin
  if j < 0 then exit;
  Item := CurLB.Items.Item[j];
  s := Item.Caption+'^'+Item.SubItems[0]+'^'+Item.SubItems[1];
  i := Integer(curLB.Items[j].Data);
  CurLB.Items.Delete(j);
  TargetLB.AddItem(s, pointer(i));
end;


procedure TfrmMultiTIUSign.btnCancelClick(Sender: TObject);
begin
 //TO DO, confirm if items are in selected list.
  Self.ModalResult := mrCancel;
  Close;
end;

procedure TfrmMultiTIUSign.btnDeleteClick(Sender: TObject);
var ItemInfo : TItemInfo;
    (* Title : string; *)
    (* Suggestion : string; *)
begin
  if not (self.FormMode in [tmsmLooseDocs, tmsmLooseDocsAllPts]) then begin
    if messagedlg('Are you sure you want to delete this note?',mtConfirmation,[mbYes,mbNo],0)<>mrYes then exit;
  end;
  ItemInfo := SelectedItemInfoFromLV(lvUnSelected);
  if not assigned(ItemInfo) then exit;

  ItemInfo.DeferredToDelete := true;

  TransferCurrentFromUnselectedToActionList();
end;

procedure TfrmMultiTIUSign.btnEditNormalZoomClick(Sender: TObject);
begin
  ZoomReset;  //handle restore size
end;

procedure TfrmMultiTIUSign.btnEditZoomInClick(Sender: TObject);
begin
  ZoomIn;  //handle enlarge size
end;

procedure TfrmMultiTIUSign.btnEditZoomOutClick(Sender: TObject);
begin
  ZoomOut;  //handle shrink size
end;

procedure TfrmMultiTIUSign.btnMoveToLooseClick(Sender: TObject);
var
  ItemInfo : TItemInfo;
  //Answered : boolean;
  //Title : string;
  //Suggestion : string;
begin
  ItemInfo := SelectedItemInfoFromLV(lvUnSelected);
  if not assigned(ItemInfo) then exit;
  ItemInfo.DeferredMoveToLoose := true;
  TransferCurrentFromUnselectedToActionList();
end;


function TfrmMultiTIUSign.ProcessDeltaDocumentStatus(ItemInfo : TItemInfo; Status : string):boolean;
(* Success : boolean; *)
    (* ActionSts,DeleteSts : TActionRec; *)
    (* ImageList:TList; *)
    var
    (* i : integer; *)
    RPCResult: string;
    (* Reason: string; *)
    (* Results : boolean; *)
    (* ImageInfo : TImageInfo; *)
    (* Title : string; *)
begin
  //ItemInfo := SelectedItemInfoFromLB(lbUnSelected);
  Result := False;
  if not assigned(ItemInfo) or (Status = '') then exit;

  //Title := ItemInfo.DeferredMoveToLooseTitle;
  //Success := frmNotes.MoveTIUToLoose(ItemInfo.DFN,ItemInfo.IEN8925, Title, False);
  RPCResult := sCallV('TMG TIU CHANGE STATUS',[ItemInfo.IEN8925,Status]);
  if piece(RPCResult,'^',1)='-1' then begin
    ShowMessage(piece(RPCResult,'^',2));
  end else begin
    Result := True;
  end;
  {                   OLD LOOSE DOCUMENT METHOD... KEEPING FOR NOW
  ActOnDocument(ActionSts, StrToInt(ItemInfo.IEN8925), 'DELETE RECORD');
  if Pos(TX_ATTACHED_IMAGES_SERVER_REPLY, ActionSts.Reason) > 0 then begin
    ImageList := TList.Create;
    FillImageList(ItemInfo.IEN8925, ImageList);
    Reason := 'DeleteAll';
    //DeleteAllAttachedImages(ItemInfo., idmDelete, HtmlEditor, false); // frmImages.DeleteAll(idmDelete);  //kt 9/11,  11/29/20
    for i := 0 to ImageList.Count - 1 do begin
       ImageInfo := GetImageInfo(ImageList, i);
       RPCResult := sCallV('TMG IMAGE DELETE', [inttostr(ImageInfo.IEN),'1',Reason]);
       Results := Piece(RPCResult,'^',1)= '1';
       if Results = false then begin
         MessageDlg(Piece(RPCResult,'^',2),mtError,[mbOK],0);
       end;
    end;
    ImageList.Free;
  end;

  DeleteDocument(DeleteSts, strtoint(ItemInfo.IEN8925),'');
  if DeleteSts.Success=False then begin
    MessageDlg(DeleteSts.Reason,mtError,[mbOk],0);
    exit;
  end;
  Result := True;     }
end;


procedure TfrmMultiTIUSign.btnNextClick(Sender: TObject);
//NOTE: disabled unless next is possible.
begin
  WebBrowser.Navigate('about:blank');
  lvUnSelected.ItemIndex := lvUnSelected.ItemIndex + 1;
  lvUnSelected.SetFocus;
  lbUnSelectedClick(Sender);
end;

procedure TfrmMultiTIUSign.btnPrevClick(Sender: TObject);
//NOTE: disabled unless prev is possible.
begin
  WebBrowser.Navigate('about:blank');
  lvUnSelected.ItemIndex := lvUnSelected.ItemIndex - 1;
  lvUnSelected.SetFocus;
  lvUnSelectedClick(Sender);
end;

procedure TfrmMultiTIUSign.UpdateLabels;
begin
  if lvUnSelected.Items.Count>0 then
    lblItemsTitle.Caption := FItemsTitleName + ' Notes ('+inttostr(lvUnSelected.Items.Count)+' total)'
  else
    lblItemsTitle.Caption := FItemsTitleName + ' Notes';
  if lbSelected.Items.Count>0 then
    lblSignList.Caption := 'Action List ('+inttostr(lbSelected.Items.Count)+')'
  else
    lblSignList.Caption := 'Action List';
end;


procedure TfrmMultiTIUSign.lbSelectedClick(Sender: TObject);
begin
  DisplayFromList(lbSelected);
  UpdateLabels;
  lvUnSelected.ItemIndex := -1;
  UpdateButtonEnableStates;
end;

procedure TfrmMultiTIUSign.lbUnSelectedClick(Sender : TObject);
begin
  DisplayFromListView(lvUnSelected);
  UpdateLabels;
  lbSelected.ItemIndex := -1;
  UpdateButtonEnableStates;
end;

procedure TfrmMultiTIUSign.DisplayFromList(LB : TListBox);
var
  ItemInfo : TItemInfo;
begin
  SelectedDFN := '';
  ItemInfo := SelectedItemInfoFromLB(LB);
  if not assigned(ItemInfo) then exit;
  LoadNoteForView(ItemInfo);
  if not ItemInfo.PtRecLoaded then ItemInfo.PtRec  := GetPtIDInfo(ItemInfo.DFN);  //RPC call
  lblPatientInfo.Caption := PatientDisplayName(ItemInfo);
  PatientImage.Visible := true;
  LoadMostRecentPhotoIDThumbNail(ItemInfo.DFN,PatientImage.Picture.Bitmap);
  pnlPatientID.Color := ItemInfo.PtRec.DueColor;
  UpdateButtonEnableStates;
  SelectedDFN := ItemInfo.DFN;
end;

procedure TfrmMultiTIUSign.DisplayFromListView(LV : TListView);
var
  ItemInfo : TItemInfo;
begin
  if not lbSelected.Focused then SelectedDFN := ''; // elh added. don't reset if not focuses
  ItemInfo := SelectedItemInfoFromLV(LV);
  if not assigned(ItemInfo) then exit;
  LoadNoteForView(ItemInfo);
  if not ItemInfo.PtRecLoaded then ItemInfo.PtRec  := GetPtIDInfo(ItemInfo.DFN);  //RPC call
  lblPatientInfo.Caption := PatientDisplayName(ItemInfo);
  PatientImage.Visible := true;
  LoadMostRecentPhotoIDThumbNail(ItemInfo.DFN,PatientImage.Picture.Bitmap);
  pnlPatientID.Color := ItemInfo.PtRec.DueColor;
  UpdateButtonEnableStates;
  if not lbSelected.Focused then SelectedDFN := ItemInfo.DFN;     // elh added. don't set if not focuses
end;

function TfrmMultiTIUSign.SelectedItemInfoFromLB(LB : TListBox) : TItemInfo;
var
  i, DataIndex : integer;
begin
  Result := nil;  //default
  i := LB.ItemIndex;
  if i=-1 then exit;
  DataIndex := Integer(LB.Items.Objects[i]);
  if (DataIndex < 0) or (DataIndex >= ItemInfoList.Count) then exit;
  Result := TItemInfo(ItemInfoList[DataIndex]);
end;

function TfrmMultiTIUSign.SelectedItemInfoFromLV(LV : TListView) : TItemInfo;
var
  i, DataIndex : integer;
begin
  Result := nil;  //default
  i := LV.ItemIndex;
  if i=-1 then exit;
  DataIndex := Integer(LV.Items[i].Data);
  if (DataIndex < 0) or (DataIndex >= ItemInfoList.Count) then exit;
  Result := TItemInfo(ItemInfoList[DataIndex]);
end;

function TfrmMultiTIUSign.PatientDisplayName(ItemInfo : TItemInfo) : string;
begin
  //Could enhance later
  lblNextAppt.Caption := piece(sCallV('TMG CPRS GET NEXT APPOINTMENT',[ItemInfo.DFN,'2']),';',1);
  Result := ItemInfo.PtRec.Name + ' (' + ItemInfo.PtRec.DOB + ') ';
end;



procedure TfrmMultiTIUSign.PatientImageMouseEnter(Sender: TObject);
//var //refresh : boolean;
    //ItemInfo : TItemInfo;
begin
  //if not assigned(ItemInfo) then exit;
  if SelectedDFN = '' then exit;
  try
    if not assigned(frmPatientPhotoID) then frmPatientPhotoID:= TfrmPatientPhotoID.Create(Self);
    frmPatientPhotoID.ShowPreviewMode(SelectedDFN,Self.PatientImage,ltLeft);
  except
    //On E : exception do messagedlg('Error on Mouse Enter'+#13#10+E.Message,mtError,[mbok],0);
  end;
end;


procedure TfrmMultiTIUSign.PatientImageMouseLeave(Sender: TObject);
begin
  inherited;
  //if assigned(frmPatientPhotoID) then FreeAndNil(frmPatientPhotoID);
  try
    if assigned(frmPatientPhotoID) then frmPatientPhotoID.hide;
  except
    //On E : exception do messagedlg('Error on Mouse Leave'+#13#10+E.Message,mtError,[mbok],0);
  end;
end;

procedure TfrmMultiTIUSign.pnlCenterBottomResize(Sender: TObject);
var
  btnWidth:integer;
  numMainBtns : integer;
  LeftPos : integer;
  WorkingSpace : integer;
const
  SpaceGap = 5;
begin
  numMainBtns := 0;
  if btnDelete.Visible then inc(numMainBtns);
  if btnAddToSign.Visible then inc(numMainBtns);
  if btnMoveToLoose.Visible then inc(numMainBtns);
  WorkingSpace := pnlCenterBottom.Width - SpaceGap - btnPrev.Width - btnNext.Width - SpaceGap;
  btnWidth := round((WorkingSpace - SpaceGap*(numMainBtns+1))/numMainBtns);  //remove 1 SpaceGap for a preceeding space before each button, and 1 SpaceGap for a trailing gap
  {
          |<--------Working Space-------->|
   +---------------------------------------------+
   | +----+ +-------+ +-------+ +-------+ +----+ |
   | | Pv | | Del   | | Sign  | | Loose | | Nx | |
   | +----+ +-------+ +-------+ +-------+ +----+ |
   +---------------------------------------------+
    ^      ^         ^         ^         ^       ^    <-- each is spacing gap
  }
  LeftPos := SpaceGap;   //LeftPos will act like a cursor for where next button gets placed
  btnPrev.left := LeftPos;
  inc(LeftPos, btnPrev.Width + SpaceGap);
  btnDelete.Left := LeftPos;
  btnDelete.width := btnWidth;
  inc(LeftPos, btnWidth + SpaceGap);
  btnAddToSign.Left := LeftPos;
  btnAddToSign.width := btnWidth;
  inc(LeftPos, btnWidth + SpaceGap);
  if (btnMoveToLoose.Visible) then begin
    btnMoveToLoose.Left := LeftPos;
    btnMoveToLoose.width := btnWidth;
    inc(LeftPos, btnWidth + SpaceGap);
  end;
  btnNext.Left := LeftPos;
{
  numMainBtns := 0;
  if btnDelete.Visible then inc(numMainBtns);
  if btnAddToSign.Visible then inc(numMainBtns);
  if btnMoveToLoose.Visible then inc(numMainBtns);
  btnWidth := round((pnlCenterBottom.Width-11-btnPrev.Width-btnNext.Width-24)/numMainBtns);
  LeftPos :=
  btnPrev.left := 5;
  btnDelete.Left := 5+6+btnPrev.width;
  btnDelete.width := btnWidth;
  btnAddToSign.width := btnWidth;
  btnAddToSign.Left := btnDelete.Left+btnWidth+6;
  btnMoveToLoose.width := btnWidth;
  btnMoveToLoose.Left := btnAddToSign.Left+btnWidth+6;
  btnNext.Left := pnlCenterBottom.Width-6-btnNext.Width;
}
end;

procedure TfrmMultiTIUSign.pnlRightCanResize(Sender: TObject; var NewWidth, NewHeight: Integer; var Resize: Boolean);
begin
  if NewWidth<158 then begin
      pnlCenter.Width := pnlCenter.Width-(158-NewWidth);
      //pnlCenter.Width := self.width-(pnlLeft.Width+Splitter1.Width+Splitter2.width+(158-NewWidth));
      NewWidth := 158;
  end;
end;

procedure TfrmMultiTIUSign.LoadNoteForView(ItemInfo : TItemInfo);
//NOTE: code modified from TfrmNotes.lstNotesClick(Sender: TObject);
var
  Lines : TStringList;
  Temp : string;
  IsHTML : boolean;
begin
  Lines := TStringList.Create;
  try
    case ItemInfo.ItemType of
      tiitTIU: begin
        if ItemInfo.LocalHTMLFile = '' then begin
          StatusText('Retrieving selected progress note...');
          Screen.Cursor := crAppStart;
          LoadDocumentText(Lines, ItemInfo.intIEN8925, IsHTML);
          Screen.Cursor := crDefault;
          StatusText('');
          //kt 8/19/21 -- line below not needed, as is called at time of loading document.
          //uHTMLTools.ScanForSubs(Lines);      //Ensure download of any media encountered
          //SetDisplayToHTMLvsText(Mode,FViewNote);         NOTE: I am only supporting HTML for now...
          uHTMLTools.FixHTML(Lines);
          ItemInfo.LocalHTMLFile := UniqueFilename(CPRSCacheDir, '.html');
          Lines.SaveToFile(ItemInfo.LocalHTMLFile);
        end;
        WebBrowser.Navigate(ItemInfo.LocalHTMLFile);
      end;
      tiitRadRpt: begin
        if ItemInfo.LocalHTMLFile = '' then begin
          StatusText('Retrieving selected report...');
          with ItemInfo do rReports.LoadReportTextForDFN(Lines, DFN, RptType, RptQualifier, RptRpc, RptHSTag);
          Lines.Insert(0,'<PRE>');
          Lines.Append('</PRE>');
          temp := uHTMLTools.WrapHTML(Lines.Text);
          Screen.Cursor := crDefault;
          StatusText('');
          ItemInfo.LocalHTMLFile := UniqueFilename(CPRSCacheDir, '.html');
          Lines.Text := Temp;
          Lines.SaveToFile(ItemInfo.LocalHTMLFile);
        end;
        WebBrowser.Navigate(ItemInfo.LocalHTMLFile);
      end;
      tiitLab: begin
        if ItemInfo.LocalHTMLFile = '' then begin
          StatusText('Retrieving selected report...');
          with ItemInfo do rReports.LoadReportTextForDFN(Lines, DFN, RptType, RptQualifier, RptRpc, RptHSTag);
          Screen.Cursor := crDefault;
          StatusText('');
          ItemInfo.LocalHTMLFile := UniqueFilename(CPRSCacheDir, '.html');
          Lines.SaveToFile(ItemInfo.LocalHTMLFile);
        end;
        WebBrowser.Navigate(ItemInfo.LocalHTMLFile);
      end;
    end; {case}
  finally
    Lines.Free;
  end;
end;

procedure TfrmMultiTIUSign.lvUnSelectedChange(Sender: TObject; Item: TListItem; Change: TItemChange);
begin
  lvUnSelectedClick(Sender);
end;

procedure TfrmMultiTIUSign.lvUnSelectedClick(Sender: TObject);
begin
  DisplayFromListView(lvUnSelected);
  UpdateButtonEnableStates;
end;

procedure TfrmMultiTIUSign.lvUnSelectedColumnClick(Sender: TObject; Column: TListColumn);
begin

  if (FsortCol = Column.Index) then
     FsortAscending := not FsortAscending;

  if FsortAscending then
     FsortDirection := 'F'
  else
     FsortDirection := 'R';

  FsortCol := Column.Index;
  lvUnSelected.AlphaSort;
end;

procedure TfrmMultiTIUSign.lvUnSelectedCompare(Sender: TObject; Item1, Item2: TListItem; Data: Integer;
  var Compare: Integer);
begin
  if not(Sender is TListView) then Exit;
  if FsortAscending then
    begin
      if FsortCol = 0 then Compare := CompareStr(Item1.Caption, Item2.Caption)
      else Compare := CompareStr(Item1.SubItems[FsortCol - 1], Item2.SubItems[FsortCol - 1]);
    end
  else
    begin
      if FsortCol = 0 then Compare := CompareStr(Item2.Caption, Item1.Caption)
      else Compare := CompareStr(Item2.SubItems[FsortCol - 1], Item1.SubItems[FsortCol - 1]);
    end;
end;

procedure TfrmMultiTIUSign.lvUnSelectedResize(Sender: TObject);
begin
  //lvUnSelected.Column[2].width := lvUnSelected.Width - 175;
end;

procedure TfrmMultiTIUSign.UpdateButtonEnableStates;
begin
  btnPrev.Enabled := (lvUnSelected.ItemIndex > 0);
  btnNext.Enabled := (lvUnSelected.ItemIndex < lvUnSelected.Items.Count-1);
  btnRemove.Enabled := (lbSelected.ItemIndex > -1);
  btnSignAll.Enabled := (lbSelected.Items.Count > 0);
end;


function TfrmMultiTIUSign.UniqueFilename(FolderPath : string; FileSuffix : string) : string;
//NOTE: FolderPath must end with "\"      e.g. 'c:\myfolder\dir1\'
//NOTE: FileSuffix must begin with "."    e.g. '.html'

const SECONDS_PER_DAY = 86400;
var MyThreadID, MyProcessID : cardinal;
    index : integer;
    SecsSinceMidnight: double;
    intSecSinceMN : int64;
    IndexStr : string;
begin
  MyThreadID := windows.GetCurrentThreadID;
  MyProcessID := windows.GetCurrentProcessID;
  SecsSinceMidnight := TimeOf(Now) * SecsPerDay;
  intSecSinceMN := round(SecsSinceMidnight);
  index := 0;
  IndexStr := '';
  repeat
    Result := FolderPath + IntToHex(MyThreadID,1) + '_' + IntToHex(MyProcessID,1) + '_' + IntToHex(intSecSinceMN, 1) + IndexStr + FileSuffix;
    inc(index);
    IndexStr := '_' + IntToStr(index);
  until not FileExists(Result);
end;

procedure TfrmMultiTIUSign.btnSignAllClick(Sender: TObject);
//handle the actual signing of the documents here...
var
  count, i : integer;
  MessageStr:string;
  Index: integer;
  ItemInfo : TItemInfo;
  AllOK : boolean;
  Success : boolean;
  SuccessCt : integer;
  OkToDelete:boolean;
  DeleteCount:integer;
begin
  //Deletion verification
  DeleteCount:=0;OkToDelete:=False;count:=0;MessageStr:='';
  for i := lbSelected.Items.Count - 1 downto 0 do begin
    Index := Integer(lbSelected.Items.Objects[i]);
    ItemInfo := TItemInfo(ItemInfoList[Index]);
    if ItemInfo.DeferredToDelete=True then inc(DeleteCount)
    else inc(count);
  end;
  if DeleteCount>0 then begin
    OkToDelete := (messagedlg('You have '+inttostr(DeleteCount)+' marked to delete.'+#13#10+#13#10+'Are you sure you want to delete these?',mtconfirmation,[mbYes,mbNo],0)=mrYes);
  end;
  if count>0 then MessageStr := 'Sign '+IntToStr(count)+' Notes';
  if DeleteCount>0 then begin
     if MessageStr<>'' then MessageStr := MessageStr+' and'+#13#10;
     MessageStr := MessageStr+'Delete '+IntToStr(DeleteCount)+' Notes';
  end;
  SignatureForItem(Font.Size, 'Enter Signature Code to: '+MessageStr, 'Handle Multiple Documents', ESCode);
  if length(ESCode)=0 then exit;
  AllOK := true;
  SuccessCt := 0;
  for i := lbSelected.Items.Count - 1 downto 0 do begin
    Index := Integer(lbSelected.Items.Objects[i]);
    ItemInfo := TItemInfo(ItemInfoList[Index]);
    if (ItemInfo.DeferredToDelete=True)and(OkToDelete=False) then continue;
    Success := ProcessOne(ItemInfo, ESCode);  //error, if any, info is stored in ItemInfo.FailMsg
    AllOK := AllOK or Success;
    if Success then begin
      inc(SuccessCt);
      lbSelected.Items.Delete(i);
    end else begin
      MessageDlg('ERROR PROCESSING DOCUMENT' + CRLF + CRLF +
                 'Patient: ' + ItemInfo.PtName + CRLF +
                 'Title: ' + ItemInfo.Message + CRLF +
                 'Date: ' + ItemInfo.DateStr + CRLF +
                 'Message: ' + ItemInfo.FailMsg.Text,
                 mtError, [mbOK], 0);
    end;
  end;
  if SuccessCt > 0 then begin
    MessageDlg('Successfully processed ' + IntToStr(SuccessCt) + ' items.', mtInformation, [mbOK], 0);
  end;
  if SuccessCt = (count+DeleteCount) then self.ModalResult := mrOK;  //should effect form closure. 
end;


function TfrmMultiTIUSign.ProcessOne(ItemInfo : TItemInfo; ESCode : string) : boolean;  //result TRUE if successful sign.
var DFN,Day,Results:string;
begin
  Result := False;
  case ItemInfo.ItemType of
    tiitTIU: begin
      if ItemInfo.DeferredMoveToLoose then begin
        Result := ProcessDeltaDocumentStatus(ItemInfo, TIU_STATUS_LOOSE);
      end else if ItemInfo.DeferredToDelete then begin
        Result := DeleteOneTIU(ItemInfo);
      end else begin
        Result := SignOneTIU(ItemInfo, ESCode);
      end;
    end;
    tiitRadRpt: begin
      DeleteAlert(ItemInfo.XQAID);
      Result := True;
    end;
    tiitLab: begin
      DFN := piece(ItemInfo.XQAID,',',2);
      Day := piece(piece(ItemInfo.RptQualifier,';',2),'.',1);
      Results := sCallV('TMG CPRS LABS SEEN SET 1 DAY',[DFN,Day,inttostr(User.DUZ)]);
      DeleteAlert(ItemInfo.XQAID);
      Result := True;  //Why is this needed?
    end;
  end; {case}

end;

function TfrmMultiTIUSign.DeleteOneTIU(ItemInfo : TItemInfo): boolean;  //result TRUE if note deleted
var ActionSts:TActionRec;
    x : String;
begin
  result := false; //kt providing a default 8/30/26
  if ItemInfo.DeferredToDelete <> True then begin
      ShowMsg('NOTE: A note not set for deletion got to the Delete Function!');
      exit;
  end;
  ActOnDocument(ActionSts, ItemInfo.intIEN8925, 'DELETE RECORD');
  if Pos(TX_ATTACHED_IMAGES_SERVER_REPLY, ActionSts.Reason) > 0 then begin
      ExtDeleteAllAttachedImages(ItemInfo.IEN8925, idmDelete, nil, False);
      ActOnDocument(ActionSts, ItemInfo.intIEN8925, 'DELETE RECORD');
  end;
  if ActionSts.Success <>True then begin
      ShowMsg(ActionSts.Reason);
      exit;
  end;
  x := sCallV('TIU DELETE RECORD', [ItemInfo.intIEN8925, 'Deleted via MultiTIUSign']);
  result := Piece(x, U, 1) = '0';
end;

function TfrmMultiTIUSign.SignOneTIU(ItemInfo : TItemInfo; ESCode : string) : boolean;  //result TRUE if successful sign.
const
  SIG_COSIGN = 'COSIGNATURE';
  SIG_SIGN   = 'SIGNATURE';

var
  ActionType, SignTitle: string;
  ActionSts, SignSts: TActionRec;
  NoteLocked: Boolean;
  Msg, ErrMsg : string;
  SignerList : TSignerList;
  Signers : TStringList;

begin
  Result := false;
  if not AllowSignature(ItemInfo) then exit;

  SignTitle := TX_SIGN;
  ActionType := SIG_SIGN;
  LockDocument(ItemInfo.intIEN8925, ErrMsg);
  if ErrMsg <> '' then begin
    ItemInfo.AddErrMsg('Unable to get lock on TIU note record (#' + ItemInfo.IEN8925 + ') for signature.  ' + ErrMsg);
    Exit;
  end;
  NoteLocked := true;

  try
    ActOnDocument(ActionSts, ItemInfo.intIEN8925, ActionType);
    if not ActionSts.Success then begin
      ItemInfo.AddErrMsg(ActionSts.Reason);
      exit;
    end;
    if not AuthorSignedDocument(ItemInfo.intIEN8925) then begin
      ItemInfo.AddErrMsg('Can''t sign document because AUTHOR has not signed.');
      exit;
    end;
    SignDocument(SignSts, ItemInfo.intIEN8925, ESCode);
    if not ActionSts.Success then begin
      ItemInfo.AddErrMsg(ActionSts.Reason);
      exit;
    end;
    ItemInfo.Signed := true;
    Result := true;

    if ItemInfo.ProcessDeferredConsultAfterSignature then begin
      Msg := DoInternalLinkConsult(ItemInfo.intIEN8925, ItemInfo.DeferredConsultItemIEN,
                                   ItemInfo.DeferredConsultCompletionDesired);
      if Piece(Msg,'^',1)='-1' then begin
        ItemInfo.AddErrMsg(Piece(Msg,'^',2));
      end;
    end;

    if ItemInfo.ProcessDeferredAdditonalSigners then begin
      SignerList := ItemInfo.DeferredAdditionalSignersList;
      Signers := SignerList.Signers;
      if ItemInfo.DeferredSigAction in [SG_ADDITIONAL, SG_BOTH] then begin
        if assigned(Signers) and (Signers.Count > 0) then UpdateAdditionalSigners(ItemInfo.intIEN8925, Signers);
      end;
      if ItemInfo.DeferredSigAction in [SG_COSIGNER, SG_BOTH] then begin
        ChangeCosigner(ItemInfo.intIEN8925, SignerList.Cosigner);
      end;
    end;
  finally
    if NoteLocked then UnlockDocument(ItemInfo.intIEN8925);
  end;
end;

function TfrmMultiTIUSign.AllowSignature(ItemInfo : TItemInfo): Boolean;
//copied and modified from fNotes.
var
   RPCExists: boolean;
   RPCResult: string;
   RPCResultStr: TStringList;
begin
  Result := true;
  RPCExists := frmFrame.CheckForRPC('TMG TIU NOTE CAN BE SIGNED');
  if RPCExists=False then exit;
  RPCResultStr := TStringList.create();
  tCallV(RPCResultStr,'TMG TIU NOTE CAN BE SIGNED',[ItemInfo.DFN, ItemInfo.intIEN8925]);
  RPCResult := RPCResultStr.text;
  RPCResultStr.free;
  if piece(RPCResult,'^',1)='1' then exit;
  Result := False;
  ItemInfo.AddErrMsg(piece(RPCResult,'^',2));
end;

procedure TfrmMultiTIUSign.ZoomReset;
//copied and modified from TMGHTML2
begin
  SetZoom(100);
end;

procedure TfrmMultiTIUSign.ZoomIn;
//copied and modified from TMGHTML2
begin
  SetZoom(FZoomValue + FZoomStep);
end;

procedure TfrmMultiTIUSign.ZoomOut;
//copied and modified from TMGHTML2
begin
  SetZoom(FZoomValue - FZoomStep);
end;


procedure TfrmMultiTIUSign.SetZoom(Pct : integer);
//copied and modified from TMGHTML2
var
  pvaIn, pvaOut: OleVariant;
const
  OLECMDID_OPTICAL_ZOOM = $0000003F;
  MinZoom = 10;
  MaxZoom = 1000;
begin
  if Pct = FZoomValue then exit;
  FZoomValue := Pct;
  if FZoomValue < MinZoom then FZoomValue := MinZoom;
  if FZoomValue > MaxZoom then FZoomValue := MaxZoom;
  pvaIn := FZoomValue;
  pvaOut := #0;
  try
    WebBrowser.ControlInterface.ExecWB(OLECMDID_OPTICAL_ZOOM, OLECMDEXECOPT_DONTPROMPTUSER, pvaIn, pvaOut);
  except
    On E : exception do messagedlg('Error on setting Zoom.'+#13#10+E.Message,mtError,[mbok],0);
    //
  end;
end;



end.
