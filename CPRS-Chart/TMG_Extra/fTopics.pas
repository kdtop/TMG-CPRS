unit fTopics;

interface

uses
  Windows, Messages, Classes, Controls, ExtCtrls, Buttons, Graphics, fPage, VA508AccessibilityManager,
  Vcl.StdCtrls, Vcl.OleCtrls, SHDocVw, ORCtrls, Vcl.ComCtrls, Vcl.Menus, Vcl.Dialogs, MSHTML, Variants, ActiveX, SysUtils,
  CommCtrl, rTopics, ORDtTm, rCore, ORFn,
  System.UITypes, Vcl.ToolWin, System.ImageList, Vcl.ImgList, Vcl.BaseImageCollection, Vcl.ImageCollection, uPngGlyphButton, System.Generics.Collections,
  Vcl.Mask, Vcl.Forms;

type
  TControlCracker = class(TControl);

  TPendingTopicNoteChange = (ptncNewEntry, ptncExistingEntry, ptncTable, ptncCurated);
  TPendingTopicNoteChanges = set of TPendingTopicNoteChange;

  TTopicListItemData = class
    PropertyID: string;
    LastUsedFMDate: Double;
    TopicName: string;
    Hidden: string;
    UserData: string;
    PendingNoteChanges: TPendingTopicNoteChanges;
  end;

  TTopicDataTable = class
    Changed: Boolean;
    TableIEN: string;
    TableName: string;
    TopicPropertyID: string;
    TopicName: string;
    Lines: TStringList;
    constructor Create(const ATableName: string; const ATableIEN: string = '');
    destructor Destroy; override;
  end;

  TTopicEntryPushData = class
    PropertyID: string;
    TopicName: string;
    EntryFMDate: string;
    HTMLText: string;
    Sequence: Integer;
  end;

  TTopicNotePatch = class
    PropertyID: string;
    TopicName: string;
    HTML: string;
    ReplaceNarrative: Boolean;
    HasAppendedEntry: Boolean;
    InsertedDates: TStringList;
    constructor Create;
    destructor Destroy; override;
  end;

  TPushSyncMode = (psmNewNote, psmCurrentNote);

  TTopicSortKey = record
    ColumnIndex: Integer;
    Ascending: Boolean;
  end;

  TfrmTopics = class(TfrmPage)
    pnlTopicsLeft: TPanel;
    splTopicsLeft: TSplitter;
    pnlTopicsCenter: TPanel;
    splTopicsRight: TSplitter;
    pnlTopicsRight: TPanel;
    timTopicsLeftCollapse: TTimer;
    timHideTopicsLeftHandle: TTimer;
    timTopicsLeftAnimate: TTimer;
    timTopicsRightAnimate: TTimer;
    timSaveTopicChanges: TTimer;
    wbDisplayPrior: TWebBrowser;
    wbEnterNew: TWebBrowser;
    lvTopics: TCaptionListView;
    wbTopicData: TWebBrowser;
    pnlCenterTop: TPanel;
    pnlCenterBottom: TPanel;
    Splitter1: TSplitter;
    ToolBar: TToolBar;
    btnDelete: TSpeedButton;
    cbFontNames: TComboBox;
    cbFontSize: TComboBox;
    btnFonts: TSpeedButton;
    btnItalic: TSpeedButton;
    btnBold: TSpeedButton;
    btnUnderline: TSpeedButton;
    btnBullets: TSpeedButton;
    btnNumbers: TSpeedButton;
    btnLeftAlign: TSpeedButton;
    btnCenterAlign: TSpeedButton;
    btnRightAlign: TSpeedButton;
    btnMoreIndent: TSpeedButton;
    btnLessIndent: TSpeedButton;
    btnShiftEnter: TSpeedButton;
    btnTextColor: TSpeedButton;
    btnBackColor: TSpeedButton;
    btnImage: TSpeedButton;
    btnEditZoomOut: TSpeedButton;
    btnEditNormalZoom: TSpeedButton;
    btnEditZoomIn: TSpeedButton;
    pnlBtnHolder: TPanel;
    btnSave: TBitBtn;
    pnlRightFooter: TPanel;
    btnAddAssocTable: TBitBtn;
    ImageList1: TImageList;
    ImageCollection1: TImageCollection;
    pnlLeftBot: TPanel;
    cbShowHidden: TCheckBox;
    edtFilter: TLabeledEdit;
    btnClearFilter: TBitBtn;
    btnCancel: TBitBtn;
    btnNewFMDTEntry: TBitBtn;
    btnNewTopic: TBitBtn;
    btnPushSync: TBitBtn;
    pnlCenterMiddle: TPanel;
    Splitter2: TSplitter;
    wbShowCurated: TWebBrowser;
    pnlCenterMiddleBanner: TPanel;
    lblLastCuratedTopic: TLabel;
    btnOpenCloseCurated: TBitBtn;
    btnPrev: TBitBtn;
    btnNext: TBitBtn;
    procedure btnAddAssocTableClick(Sender: TObject);
    procedure btnPushSyncClick(Sender: TObject);
    procedure btnTopicsLeftHandleClick(Sender: TObject);
    procedure btnTopicsLeftHandleMouseEnter(Sender: TObject);
    procedure btnTopicsLeftHandleMouseLeave(Sender: TObject);
    procedure pnlTopicsLeftMouseEnter(Sender: TObject);
    procedure pnlTopicsLeftMouseLeave(Sender: TObject);
    procedure splTopicsLeftMoved(Sender: TObject);
    procedure splTopicsRightMoved(Sender: TObject);
    procedure Splitter1Moved(Sender: TObject);
    procedure Splitter2Moved(Sender: TObject);
    procedure btnOpenCloseCuratedClick(Sender: TObject);
    procedure btnOpenCloseCuratedMouseEnter(Sender: TObject);
    procedure btnOpenCloseCuratedMouseLeave(Sender: TObject);
    procedure btnClearFilterClick(Sender: TObject);
    procedure edtFilterChange(Sender: TObject);
    procedure timTopicsLeftCollapseTimer(Sender: TObject);
    procedure timHideTopicsLeftHandleTimer(Sender: TObject);
    procedure timTopicsLeftAnimateTimer(Sender: TObject);
    procedure timTopicsRightAnimateTimer(Sender: TObject);
    procedure timSaveTopicChangesTimer(Sender: TObject);
    procedure timTopicFilterTimer(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure btnNewFMDTEntryClick(Sender: TObject);
    procedure btnNewTopicClick(Sender: TObject);
    procedure btnSaveClick(Sender: TObject);
    procedure btnTopicsRightHandleClick(Sender: TObject);
    procedure btnTopicsLeftPinClick(Sender: TObject);
    procedure pnlTopicsElsewhereMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure lvTopicsClick(Sender: TObject);
    procedure TopicNavigationClick(Sender: TObject);
    procedure lvTopicsColumnClick(Sender: TObject; Column: TListColumn);
    procedure lvTopicsCompare(Sender: TObject; Item1, Item2: TListItem; Data: Integer; var Compare: Integer);
    procedure lvTopicsCustomDrawItem(Sender: TCustomListView; Item: TListItem; State: TCustomDrawState; var DefaultDraw: Boolean);
    procedure lvTopicsAdvancedCustomDrawItem(Sender: TCustomListView; Item: TListItem; State: TCustomDrawState; Stage: TCustomDrawStage; var DefaultDraw: Boolean);
    procedure lvTopicsCustomDrawSubItem(Sender: TCustomListView; Item: TListItem; SubItem: Integer; State: TCustomDrawState; var DefaultDraw: Boolean);
    procedure cbShowHiddenClick(Sender: TObject);
    procedure HideTopicsMenuItemClick(Sender: TObject);
    procedure MergeTopicsMenuItemClick(Sender: TObject);
    procedure RenameTopicMenuItemClick(Sender: TObject);
    procedure DeleteTopicMenuItemClick(Sender: TObject);
    procedure TopicListPopupMenuPopup(Sender: TObject);
    procedure wbDisplayPriorBeforeNavigate2(ASender: TObject; const pDisp: IDispatch; const URL, Flags, TargetFrameName, PostData, Headers: OleVariant; var Cancel: WordBool);
    procedure wbDisplayPriorDocumentComplete(Sender: TObject; const pDisp: IDispatch; const URL: OleVariant);
    procedure wbTopicDataBeforeNavigate2(ASender: TObject; const pDisp: IDispatch; const URL, Flags, TargetFrameName, PostData, Headers: OleVariant; var Cancel: WordBool);
    procedure wbTopicDataDocumentComplete(Sender: TObject; const pDisp: IDispatch; const URL: OleVariant);
  protected
    procedure Loaded; override;
    procedure Resize; override;
    procedure WMNotify(var Message: TWMNotify); message WM_NOTIFY;
    destructor Destroy; override;
  private
    btnTopicsLeftHandle: TPngGlyphButton;
    btnTopicsRightHandle: TPngGlyphButton;
    btnTopicsLeftPin: TPngGlyphButton;
    FTopicsLeftOpen: Boolean;
    FTopicsLeftPinned: Boolean;
    FTopicsLeftOpenWidth: Integer;
    FTopicsLeftClosedWidth: Integer;
    FTopicsLeftAnimating: Boolean;
    FTopicsLeftAnimationStartWidth: Integer;
    FTopicsLeftAnimationTargetWidth: Integer;
    FTopicsLeftAnimationStep: Integer;
    FTopicsRightOpen: Boolean;
    FTopicsRightOpenWidth: Integer;
    FTopicsRightClosedWidth: Integer;
    FTopicsRightAnimating: Boolean;
    FTopicsRightAnimationStartWidth: Integer;
    FTopicsRightAnimationTargetWidth: Integer;
    FTopicsRightAnimationStep: Integer;
    FTopicsLoaded: Boolean;
    FTopicListModel: TStringList;
    FTopicSubsetIDs: TStringList;
    FTopicSubsetActive: Boolean;
    btnShowAllTopics: TButton;
    FTopicChanges: TTopicChanges;
    FCurrentTopicEntries: TStringList;
    FTopicDataTables: TObjectList<TTopicDataTable>;
    FPendingTopicTables: TObjectDictionary<string, TTopicDataTable>;
    FPendingTopicEntries: TObjectDictionary<string, TTopicEntryPushData>;
    FModifiedTopicEntries: TObjectDictionary<string, TTopicEntryPushData>;
    FPendingTopicNoteChanges: TDictionary<string, TPendingTopicNoteChanges>;
    FPushedTopicEntries: TDictionary<string, string>;
    FNextPendingTopicEntrySequence: Integer;
    FPushSyncMode: TPushSyncMode;
    FCurrentTopicName: string;
    FCurrentTopicPropertyID: string;
    FEditingTopicEntryFMDate: string;
    FEditingOwnerName: string;
    FEditingCurated: Boolean;
    FCuratedEdits: TDictionary<string, string>;
    FCuratedMergedEntries: TDictionary<string, string>;
    FPendingCuratedEdits: TDictionary<string, string>;
    FCuratedCurrentHTML: string;
    lblEditCurated: TLabel;
    lblEditCuratedByDates: TLabel;
    FNewTopicEntry: Boolean;
    FTopicSortKeys: TList<TTopicSortKey>;
    FTopicsListViewWindowProc: TWndMethod;
    FTopicListPopupMenu: TPopupMenu;
    FShowOnlySelectedMenuItem: TMenuItem;
    FHideTopicsMenuItem: TMenuItem;
    FIndividualTopicsMenuItem: TMenuItem;
    FMergeTopicsMenuItem: TMenuItem;
    FRenameTopicMenuItem: TMenuItem;
    FDeleteTopicMenuItem: TMenuItem;
    FPendingTopicHTML: string;
    FPendingTopicEntryID: string;
    FTopicHiddenColumnWidth: Integer;
    FCuratedPaneOpen: Boolean;
    FCuratedPaneTopHeight: Integer;
    FCuratedPaneButtonHovered: Boolean;
    timTopicFilter: TTimer;
    function BuildCuratedTopicHTML(CuratedData: TStrings; const DefaultTopicName: string): string;
    function BuildTopicHTML(TopicData: TStrings; const DefaultTopicName: string): string;
    function BuildTopicDataHTML: string;
    procedure ClearTopicList;
    procedure ClearTopicEntryEditor;
    function SaveTopicEntry(ConfirmOverwrite: Boolean): Boolean;
    procedure CloseTopicsLeftWithoutDelay;
    procedure ConfigureTopicsElsewhereMouseDown(AParent: TWinControl);
    procedure DisplayTopicHTML(const HTML: string);
    procedure DisplayCuratedTopic;
    procedure EditCuratedClick(Sender: TObject);
    procedure EditCuratedByDatesClick(Sender: TObject);
    function TopicEditorActive: Boolean;
    procedure DisplayTopicDataHTML;
    function CursorOverControl(AControl: TControl): Boolean;
    function CompareTopicListItems(Item1, Item2: TListItem; ColumnIndex: Integer): Integer;
    function FindTopicSortKey(ColumnIndex: Integer): Integer;
    function TopicListCellBackgroundColor(ColumnIndex: Integer): TColor;
    function FindLatestTopicEntryID(TopicData: TStrings): string;
    function FindTopicListItemData(const PropertyID: string): TTopicListItemData;
    function FindTopicDataTable(const TableName: string): TTopicDataTable;
    function FindTopicDataTableByIEN(const TableIEN: string): TTopicDataTable;
    function HasPendingPushSync: Boolean;
    function BuildPendingTopicEntryHTML(const SelectedKeys, SelectedTableKeys, SelectedCuratedIDs, SelectedSavedKeys: TStrings;
    SavedEntries: TObjectDictionary<string, TTopicEntryPushData>; out ErrorText: string): string;
    function SyncPendingTopicEntriesToCurrentNote(const SelectedKeys, SelectedCuratedIDs, SelectedSavedKeys: TStrings; SavedEntries: TObjectDictionary<string, TTopicEntryPushData>; out ErrorText: string; ForceDiagnostic: Boolean): Boolean;
    function CurrentPushSyncMode: TPushSyncMode;
    function TopicEntryPushKey(const PropertyID, EntryFMDate: string): string;
    function TopicTablePushKey(const TopicTable: TTopicDataTable): string;
    function TopicMatchesUserDataFilter(const UserData: string): Boolean;
    procedure EditTopicUserData(ListItem: TListItem);
    procedure EditCurrentTopicEntry(const EntryFMDate: string);
    procedure DeleteCurrentTopicEntry(const EntryFMDate: string);
    procedure DeleteSelectedTopic;
    procedure DeleteTopicDataTable(const TableKey: string);
    procedure EditTopicDataTable(const TableIEN: string);
    procedure InitializeTopicListColumns;
    procedure LoadTopicDataTables(TopicEntries: TStrings);
    procedure MergeSelectedTopics;
    procedure RenameSelectedTopic;
    procedure NavigateToDocument(const DocumentIEN: string);
    procedure NormalizeTopicsLeftPaneWidths;
    procedure NormalizeTopicsRightPaneWidths;
    procedure ScrollTopicEntryIntoView(const EntryID: string);
    function TopicListColumnAt(X: Integer): Integer;
    function TopicListItemAt(X, Y: Integer; out ColumnIndex: Integer): TListItem;
    procedure QueueTopicChange(TopicData: TTopicListItemData; HiddenChanged, UserDataChanged: Boolean);
    procedure QueueTopicEntryChange(const PropertyID, EntryFMDate, Hidden, UserData: string; HiddenChanged, UserDataChanged: Boolean);
    procedure MarkTopicForNoteSync(const PropertyID: string; Change: TPendingTopicNoteChange);
    procedure ClearTopicNoteSyncChanges(Changes: TPendingTopicNoteChanges);
    procedure UpdateTopicPendingNoteChanges(const PropertyID: string);
    function TopicListCaption(TopicData: TTopicListItemData): string;
    function HasPushedTopicEntries(const PropertyID: string): Boolean;
    procedure RebuildTopicList;
    procedure ShowOnlySelectedTopics(Sender: TObject);
    procedure ShowAllTopics(Sender: TObject);
    procedure RestoreTopicListLayout;
    procedure RestartTopicSaveTimer;
    procedure SaveTopicListLayout;
    procedure SetTopicEditorFormattingEnabled(Enabled: Boolean);
    procedure SetTopicEditorEditable(Editable: Boolean);
    procedure ToggleIndividualTopics(Sender: TObject);
    procedure ToggleTopicEntryHidden(const EntryFMDate: string);
    procedure TrackAddedTopicEntry(const PropertyID, TopicName, EntryFMDate, HTMLText: string);
    procedure TrackModifiedTopicEntry(const PropertyID, TopicName, EntryFMDate, HTMLText: string);
    procedure TrackTopicTableChange(TopicTable: TTopicDataTable);
    procedure RemoveAddedTopicEntry(const PropertyID, EntryFMDate: string);
    procedure RemoveTopicTableChange(const TableIEN: string);
    procedure ClearSelectedTableChanges(const SelectedTableKeys: TStrings);
    procedure ClearSelectedCuratedChanges(const SelectedCuratedIDs: TStrings);
    procedure MergePushedEntryIntoPendingCurated(Entry: TTopicEntryPushData; const SelectedCuratedIDs: TStrings);
    procedure ClearPushedModifiedTopicEntries(const NoteDate: TFMDateTime; const SelectedKeys: TStrings);
    procedure ResetPushSyncState;
    procedure ResetPushedTopicEntries;
    procedure UpdatePushSyncButton;
    procedure ToggleTopicHidden(ListItem: TListItem);
    procedure ToggleSelectedTopicsHidden(ListItem: TListItem);
    procedure UpdateCenterPanelConstraints;
    procedure SetCuratedPaneOpen(ShouldOpen: Boolean);
    procedure UpdateOpenCloseCuratedGlyph;
    procedure HideTopicsLeftHandle;
    procedure PositionTopicsLeftHandle;
    procedure PositionTopicsLeftPin;
    procedure PositionTopicsRightHandle;
    procedure QueueTopicsLeftCollapse;
    procedure QueueHideTopicsLeftHandle;
    procedure SetTopicsLeftOpen(Value: Boolean);
    procedure SetTopicsRightOpen(Value: Boolean);
    procedure ShowTopicsLeftHandle;
    procedure splTopicsLeftMouseEnter(Sender: TObject);
    procedure splTopicsLeftMouseLeave(Sender: TObject);
    procedure UpdateTopicsLeftHandleGlyph;
    procedure UpdateTopicsLeftPinGlyph;
    procedure UpdateTopicsRightHandleGlyph;
    procedure UpdateTopicListColors;
    procedure UpdateTopicListSortIndicators;
    procedure UpdateTopicsRightColors;
    procedure UpdateTopicDataModel(TableData: TStrings);
    procedure UpdateTopicListHiddenColumn;
    procedure lvTopicsWindowProc(var Message: TMessage);
    procedure WritePendingTopicHTML;
  public
    function AllowContextChange(var WhyNot: string): Boolean; override;
    procedure ClearPtData; override;
    procedure DisplayPage; override;
    procedure HandlePushSync(ForceDiagnostic: Boolean);
    procedure RefreshTopicList;
  end;

var
  frmTopics: TfrmTopics;

implementation

{$R *.dfm}

uses
  fFrame, fNotes, fSingleNote, fEncnt, uConst, uCore, uHTMLTools, uPCE,
  uTMGOptions, fTopicTablePicker, fTopicTableEdit, fTopicSyncReview, uHTMLNoteAnalysis, System.JSON, ORSystem,
  System.RegularExpressions;

const
  TOPICS_PANE_ANIMATION_STEPS = 3;
  TOPICS_PANE_ANIMATION_TIMESLICE_MS = 25;
  TOPICS_LEFT_COLLAPSE_DELAY_MS = 500;
  TOPICS_LEFT_COLLAPSE_RIGHT_DISTANCE = 100;
  TOPICS_LEFT_PANE_MINIMUM_WIDTH_GAP = 50;
  TOPICS_RIGHT_PANE_MINIMUM_WIDTH_GAP = 50;
  TOPICS_LEFT_OPEN_SIZE_KEY = 'frmTopics.LeftPaneOpenSize';
  TOPICS_LEFT_CLOSED_SIZE_KEY = 'frmTopics.LeftPaneClosedSize';
  TOPICS_RIGHT_OPEN_SIZE_KEY = 'frmTopics.RightPaneOpenSize';
  TOPICS_RIGHT_CLOSED_SIZE_KEY = 'frmTopics.RightPaneClosedSize';
  TOPICS_RIGHT_OPEN_KEY = 'frmTopics.RightPaneOpen';
  TOPICS_CENTER_TOP_HEIGHT_KEY = 'frmTopics.CenterTopHeight';
  TOPICS_CENTER_MIDDLE_OPEN_KEY = 'frmTopics.CenterMiddleOpen';
  TOPICS_CENTER_MIDDLE_MINIMUM_HEIGHT = 100;
  TOPICS_CENTER_MIDDLE_COLLAPSED_BROWSER_HEIGHT = 5;
  TOPICS_SHOW_HIDDEN_KEY = 'frmTopics.ShowHidden';
  TOPICS_LIST_COLUMN_WIDTH_KEY_PREFIX = 'frmTopics.ListColumnWidth';
  TOPICS_LIST_SORT_KEY = 'frmTopics.ListSort';
  TOPICS_IMAGE_PIN_DOWN_BLUE = 0;
  TOPICS_IMAGE_PIN_UP_BLUE = 1;
  TOPICS_IMAGE_ARROW_LEFT = 2;
  TOPICS_IMAGE_ARROW_RIGHT = 3;
  TOPICS_IMAGE_PIN_DOWN_RED = 4;
  TOPIC_SORT_ASCENDING_GLYPH = #9650;
  TOPIC_SORT_DESCENDING_GLYPH = #9660;
  TOPIC_PENDING_SYNC_GLYPH = #$2022;
  TOPIC_HIDDEN_COLUMN = 3;
  TOPIC_HIDDEN_SUBITEM = 2;
  TOPIC_USER_DATA_COLUMN = 2;
  TOPIC_USER_DATA_SUBITEM = 1;
  TOPIC_HIDDEN_COLUMN_WIDTH = 50;
  TOPIC_SAVE_DELAY_MS = 2000;
  TOPIC_FILTER_DELAY_MS = 200;
  TOPIC_COLUMN_CAPTIONS: array[0..3] of string = ('Topic', 'Last Used', 'User Data', 'Hidden');

function NormalizeTopicHidden(const Hidden: string): string;
begin
  if SameText(Hidden, 'Y') or SameText(Hidden, 'YES') then begin
    Result := 'YES'
  end else begin
    Result := Hidden;
  end;
end;

constructor TTopicDataTable.Create(const ATableName: string; const ATableIEN: string);
begin
  inherited Create;
  Changed := False;
  TableIEN := ATableIEN;
  TableName := ATableName;
  Lines := TStringList.Create;
end;

destructor TTopicDataTable.Destroy;
begin
  Lines.Free;
  inherited;
end;

constructor TTopicNotePatch.Create;
begin
  inherited Create;
  InsertedDates := TStringList.Create;
  InsertedDates.CaseSensitive := False;
  InsertedDates.Duplicates := dupIgnore;
  InsertedDates.Sorted := True;
end;

destructor TTopicNotePatch.Destroy;
begin
  InsertedDates.Free;
  inherited;
end;

function EntryActionKey(const Row: string): string;
begin
  Result := Piece(Row, '^', 2);
  if Piece(Row, '^', 7) <> '' then begin
    Result := Result + '~' + Piece(Row, '^', 7) + '~' + Piece(Row, '^', 6);
  end;
end;

function MemberName(Rows: TStrings; const Owner: string): string;
var
  Index: Integer;
begin
  Result := Owner;
  for Index := 0 to Rows.Count - 1 do begin
    if (Piece(Rows[Index], '^', 1) = 'MEMBER') and (Piece(Rows[Index], '^', 2) = Owner) then begin
      Result := Piece(Rows[Index], '^', 4);
      Exit;
    end;
  end;
end;

function EntryOwner(const Key, DefaultOwner: string): string;
begin
  Result := Piece(Key, '~', 3);
  if Result = '' then begin
    Result := DefaultOwner;
  end;
end;

function TfrmTopics.TopicEntryPushKey(const PropertyID, EntryFMDate: string): string;
begin
  Result := PropertyID + '^' + EntryFMDate;
end;

function TfrmTopics.TopicTablePushKey(const TopicTable: TTopicDataTable): string;
begin
  if TopicTable.TableIEN <> '' then begin
    Result := 'IEN:' + TopicTable.TableIEN;
  end else begin
    Result := 'NAME:' + UpperCase(TopicTable.TableName);
  end;
end;

function TfrmTopics.FindTopicListItemData(const PropertyID: string): TTopicListItemData;
var
  Index: Integer;
begin
  Result := nil;
  for Index := 0 to FTopicListModel.Count - 1 do begin
    if TTopicListItemData(FTopicListModel.Objects[Index]).PropertyID = PropertyID then begin
      Result := TTopicListItemData(FTopicListModel.Objects[Index]);
      Exit;
    end;
  end;
end;

procedure TfrmTopics.MarkTopicForNoteSync(const PropertyID: string; Change: TPendingTopicNoteChange);
var
  Changes: TPendingTopicNoteChanges;
  TopicData: TTopicListItemData;
begin
  if PropertyID = '' then begin
    Exit;
  end;
  FPendingTopicNoteChanges.TryGetValue(PropertyID, Changes);
  Include(Changes, Change);
  FPendingTopicNoteChanges.AddOrSetValue(PropertyID, Changes);
  TopicData := FindTopicListItemData(PropertyID);
  if Assigned(TopicData) then begin
    TopicData.PendingNoteChanges := Changes;
  end;
  RebuildTopicList;
end;

procedure TfrmTopics.ClearTopicNoteSyncChanges(Changes: TPendingTopicNoteChanges);
var
  Index: Integer;
  KeyList: TStringList;
  PendingChanges: TPendingTopicNoteChanges;
  Pair: TPair<string, TPendingTopicNoteChanges>;
  TopicData: TTopicListItemData;
begin
  KeyList := TStringList.Create;
  try
    for Pair in FPendingTopicNoteChanges do begin
      KeyList.Add(Pair.Key);
    end;
    for Index := 0 to KeyList.Count - 1 do begin
      PendingChanges := FPendingTopicNoteChanges[KeyList[Index]] - Changes;
      if PendingChanges = [] then begin
        FPendingTopicNoteChanges.Remove(KeyList[Index]);
      end else begin
        FPendingTopicNoteChanges[KeyList[Index]] := PendingChanges;
      end;
    end;
  finally
    KeyList.Free;
  end;
  for Index := 0 to FTopicListModel.Count - 1 do begin
    TopicData := TTopicListItemData(FTopicListModel.Objects[Index]);
    if not FPendingTopicNoteChanges.TryGetValue(TopicData.PropertyID, TopicData.PendingNoteChanges) then begin
      TopicData.PendingNoteChanges := [];
    end;
  end;
  RebuildTopicList;
end;

procedure TfrmTopics.UpdateTopicPendingNoteChanges(const PropertyID: string);
var
  Changes: TPendingTopicNoteChanges;
  TopicData: TTopicListItemData;
begin
  TopicData := FindTopicListItemData(PropertyID);
  if not Assigned(TopicData) then begin
    Exit;
  end;
  if FPendingTopicNoteChanges.TryGetValue(PropertyID, Changes) then begin
    TopicData.PendingNoteChanges := Changes;
  end else begin
    TopicData.PendingNoteChanges := [];
  end;
end;

function TfrmTopics.CurrentPushSyncMode: TPushSyncMode;
begin
  if Assigned(frmNotes) and frmNotes.InEditMode and
     (frmNotes.HTMLEditMode = emHTML) then begin
    Result := psmCurrentNote;
  end else begin
    Result := psmNewNote;
  end;
end;

function PrepareHTMLForInlineJoin(const HTML: string): string;
// Remove terminal editor breaks from the copied fragment, retaining inline formatting.
// A final simple paragraph or div becomes a span so the next entry can share its line.
var
  Suffix, Tag, UpperTag, BlockName, OpeningTag, InnerHTML: string;
  TagStart, SearchEnd, OpeningStart, OpeningEnd, BlockDepth: Integer;
  Converted: Boolean;
begin
  Result := HTML;
  Suffix := '';
  while Result <> '' do begin
    while (Result <> '') and CharInSet(Result[Length(Result)], [' ', #9, #10, #13, #160]) do begin
      Delete(Result, Length(Result), 1);
    end;
    if SameText(Copy(Result, Length(Result) - 5, 6), '&nbsp;') then begin
      Delete(Result, Length(Result) - 5, 6);
      Continue;
    end;
    if SameText(Copy(Result, Length(Result) - 5, 6), '&#160;') then begin
      Delete(Result, Length(Result) - 5, 6);
      Continue;
    end;
    if SameText(Copy(Result, Length(Result) - 5, 6), '&#xA0;') then begin
      Delete(Result, Length(Result) - 5, 6);
      Continue;
    end;
    if (Result = '') or (Result[Length(Result)] <> '>') then begin
      Break;
    end;
    TagStart := LastDelimiter('<', Result);
    if TagStart = 0 then begin
      Break;
    end;
    Tag := Copy(Result, TagStart, MaxInt);
    UpperTag := UpperCase(Trim(Tag));
    if (UpperTag = '<BR>') or (UpperTag = '<BR/>') or (UpperTag = '<BR />') then begin
      Delete(Result, TagStart, MaxInt);
      Continue;
    end;
    BlockName := '';
    if UpperTag = '</P>' then begin
      BlockName := 'P';
    end else if UpperTag = '</DIV>' then begin
      BlockName := 'DIV';
    end;
    if BlockName <> '' then begin
      Converted := False;
      BlockDepth := 1;
      SearchEnd := TagStart - 1;
      while SearchEnd > 0 do begin
        OpeningStart := LastDelimiter('<', Copy(Result, 1, SearchEnd));
        if OpeningStart = 0 then begin
          Break;
        end;
        OpeningEnd := Pos('>', Copy(Result, OpeningStart, SearchEnd - OpeningStart + 1));
        if OpeningEnd = 0 then begin
          Break;
        end;
        OpeningEnd := OpeningStart + OpeningEnd - 1;
        OpeningTag := Copy(Result, OpeningStart, OpeningEnd - OpeningStart + 1);
        UpperTag := UpperCase(OpeningTag);
        if UpperTag = '</' + BlockName + '>' then begin
          Inc(BlockDepth);
        end else if (Copy(UpperTag, 1, Length(BlockName) + 1) = '<' + BlockName) and
           (Length(UpperTag) > Length(BlockName) + 1) and
           CharInSet(UpperTag[Length(BlockName) + 2], [' ', #9, #10, #13, '>']) then begin
          Dec(BlockDepth);
          if BlockDepth = 0 then begin
            InnerHTML := Copy(Result, OpeningEnd + 1, TagStart - OpeningEnd - 1);
            if (Pos('<DIV', UpperCase(InnerHTML)) > 0) or (Pos('<P', UpperCase(InnerHTML)) > 0) then begin
              InnerHTML := PrepareHTMLForInlineJoin(InnerHTML);
            end;
            if (Pos('<DIV', UpperCase(InnerHTML)) = 0) and (Pos('<P', UpperCase(InnerHTML)) = 0) then begin
              Result := Copy(Result, 1, OpeningStart - 1) + '<SPAN' +
                Copy(OpeningTag, Length(BlockName) + 2, MaxInt) + InnerHTML + '</SPAN>';
              Converted := True;
            end;
            Break;
          end;
        end;
        SearchEnd := OpeningStart - 1;
      end;
      if Converted then begin
        Continue;
      end;
      Break;
    end;
    if (UpperTag = '</I>') or (UpperTag = '</B>') or (UpperTag = '</U>') or
       (UpperTag = '</EM>') or (UpperTag = '</STRONG>') or (UpperTag = '</SPAN>') or
       (UpperTag = '</FONT>') or (UpperTag = '</A>') then begin
      Suffix := Tag + Suffix;
      Delete(Result, TagStart, MaxInt);
      Continue;
    end;
    Break;
  end;
  Result := Result + Suffix;
end;

function TopicNarrativeForNote(const HTML: string): string;
const
  TagPattern = '<(/?)([A-Za-z][A-Za-z0-9]*)\b((?:[^<>"'']++|"[^"]*"|''[^'']*'')*)>';
  WhiteSpacePattern = '^(?:[\s\xA0]|&nbsp;|&#160;|&#xA0;)*$';
var
  Output: TStringBuilder;
  Tag: TMatch;
  TagName: string;
  Position, PendingBreaks: Integer;
  HasText, PendingBlockBreak: Boolean;

  procedure FlushBreaks;
  begin
    if HasText then begin
      if PendingBlockBreak and (PendingBreaks = 0) then begin
        Inc(PendingBreaks);
      end;
      while PendingBreaks > 0 do begin
        Output.Append('<BR>');
        Dec(PendingBreaks);
      end;
    end;
    HasText := True;
    PendingBreaks := 0;
    PendingBlockBreak := False;
  end;

  procedure AppendText(const Text: string);
  begin
    if not TRegEx.IsMatch(Text, WhiteSpacePattern, [roIgnoreCase]) then begin
      FlushBreaks;
    end;
    Output.Append(Text);
  end;

begin
  Output := TStringBuilder.Create;
  try
    Position := 1;
    PendingBreaks := 0;
    HasText := False;
    PendingBlockBreak := False;
    Tag := TRegEx.Match(HTML, TagPattern);
    while Tag.Success do begin
      AppendText(Copy(HTML, Position, Tag.Index - Position));
      Position := Tag.Index + Tag.Length;
      TagName := UpperCase(Tag.Groups[2].Value);
      if TagName = 'BR' then begin
        Inc(PendingBreaks);
      end else if (TagName = 'P') or (TagName = 'DIV') then begin
        // Keep internal paragraph breaks without introducing a block at either join.
        PendingBlockBreak := True;
        if Tag.Groups[1].Value = '/' then begin
          Output.Append('</SPAN>');
        end else begin
          Output.Append('<SPAN' + Tag.Groups[3].Value + '>');
        end;
      end else begin
        if (TagName = 'IMG') or (TagName = 'HR') then begin
          FlushBreaks;
        end;
        Output.Append(Tag.Value);
      end;
      Tag := Tag.NextMatch;
    end;
    AppendText(Copy(HTML, Position, MaxInt));
    Result := PrepareHTMLForInlineJoin(Output.ToString);
  finally
    Output.Free;
  end;
end;

function TopicTableRowIsBlank(const Line: string): Boolean;
begin
  if Trim(Line) = '' then begin
    Exit(True);
  end;
  Result := Trim(StringReplace(HTMLDecode(Line), #$00A0, ' ', [rfReplaceAll])) = '';
end;

procedure GetTopicTableContentBounds(const Lines: TStrings; out FirstLine, LastLine: Integer);
begin
  FirstLine := 0;
  LastLine := Lines.Count - 1;
  while FirstLine <= LastLine do begin
    if not TopicTableRowIsBlank(Lines[FirstLine]) then begin
      Break;
    end;
    Inc(FirstLine);
  end;
  while LastLine >= FirstLine do begin
    if not TopicTableRowIsBlank(Lines[LastLine]) then begin
      Break;
    end;
    Dec(LastLine);
  end;
end;

procedure TrimTopicTableEdges(Lines: TStrings);
var
  FirstLine, LastLine, Index: Integer;
begin
  GetTopicTableContentBounds(Lines, FirstLine, LastLine);
  for Index := Lines.Count - 1 downto LastLine + 1 do begin
    Lines.Delete(Index);
  end;
  for Index := FirstLine - 1 downto 0 do begin
    Lines.Delete(Index);
  end;
end;

procedure GetTopicTableBodyBounds(const Lines: TStrings; out FirstLine, LastLine: Integer);
const
  HeaderSpace = '(?:\s|\xA0|&nbsp;|&#160;|&#xA0;)*';
  HeaderPattern = '^' + HeaderSpace + '-{2,}' + HeaderSpace + '\[[^\]\r\n]+\]' +
    HeaderSpace + '-{5,}' + HeaderSpace + '$';
begin
  GetTopicTableContentBounds(Lines, FirstLine, LastLine);
  // Some VistA table generators return their printed header as the first row.
  // The note builder writes the header from the linked table definition.
  while FirstLine <= LastLine do begin
    if not TopicTableRowIsBlank(Lines[FirstLine]) and
       not TRegEx.IsMatch(StripHTMLTags(Lines[FirstLine]), HeaderPattern, [roIgnoreCase]) then begin
      Break;
    end;
    Inc(FirstLine);
  end;
end;

function TopicTableValidationError(TopicTable: TTopicDataTable): string;
var
  FirstLine, LastLine, Index: Integer;
begin
  Result := '';
  GetTopicTableBodyBounds(TopicTable.Lines, FirstLine, LastLine);
  for Index := FirstLine to LastLine do begin
    if TopicTableRowIsBlank(TopicTable.Lines[Index]) then begin
      Result := Format('Table "%s" contains a blank line at line %d. ' +
        'Remove it before pushing because blank lines mark the end of a note table.',
        [TopicTable.TableName, Index + 1]);
      Exit;
    end;
  end;
end;

function TopicTableHTML(TopicTable: TTopicDataTable): string;
var
  FirstLine, LastLine, Index: Integer;
  Modified: Boolean;
begin
  Modified := False;
  Result := '-- [' + HTMLEncode(TopicTable.TableName, Modified) + '] ---------';
  GetTopicTableBodyBounds(TopicTable.Lines, FirstLine, LastLine);
  for Index := FirstLine to LastLine do begin
    Result := Result + '<BR>' + StringReplace(TopicTable.Lines[Index], ' ', '&nbsp;', [rfReplaceAll]);
  end;
end;

function RemoveCuratedNoteTables(const HTML: string): string; forward;

function TfrmTopics.BuildPendingTopicEntryHTML(const SelectedKeys, SelectedTableKeys, SelectedCuratedIDs, SelectedSavedKeys: TStrings;
    SavedEntries: TObjectDictionary<string, TTopicEntryPushData>; out ErrorText: string): string;
var
  EntryDate: TFMDateTime;
  EntryDateText, PropertyID, TopicName, Content, MergedEntries, Status, LinkedHTML: string;
  EntryIndex, NextIndex, GroupIndex, CuratedIndex: Integer;
  EntryList: TList<TTopicEntryPushData>;
  HTMLLines, GroupIDs, GroupNames, CuratedData: TStringList;
  Modified, UseAsteriskStyle, HasFollowingText, HasCuratedHistory: Boolean;
  Pair: TPair<string, TTopicEntryPushData>;
  TablePair: TPair<string, TTopicDataTable>;
  TempEntry: TTopicEntryPushData;
  TopicData: TTopicListItemData;

  function LinkedTableHTML(const APropertyID, ATopicName: string; out TableHTML: string): Boolean;
  var
    TopicInfo, TableInfo, LinkedNames: TStringList;
    TopicIndex, PieceIndex, LineIndex: Integer;
    Name, TableID, TableSpec, TableStatus: string;
    CurrentTable, SelectedTable: TTopicDataTable;
    PendingPair: TPair<string, TTopicDataTable>;
    FoundHeader, FoundTopic: Boolean;
  begin
    Result := False;
    TableHTML := '';
    TopicInfo := TStringList.Create;
    TableInfo := TStringList.Create;
    LinkedNames := TStringList.Create;
    try
      LinkedNames.CaseSensitive := False;
      TableStatus := Get1Topic(TopicInfo, APropertyID, 9999999, 9999999, True);
      if Piece(TableStatus, '^', 1) <> '1' then begin
        ErrorText := 'Unable to retrieve linked tables for "' + ATopicName + '". ' + Piece(TableStatus, '^', 2);
        Exit;
      end;
      FoundTopic := False;
      for TopicIndex := 0 to TopicInfo.Count - 1 do begin
        if Piece(TopicInfo[TopicIndex], '^', 1) = '0' then begin
          FoundTopic := True;
        end;
      end;
      if not FoundTopic then begin
        ErrorText := 'Topic information was not returned for "' + ATopicName + '".';
        Exit;
      end;
      for TopicIndex := 0 to TopicInfo.Count - 1 do begin
        if Piece(TopicInfo[TopicIndex], '^', 1) <> '0.5' then begin
          Continue;
        end;
        for PieceIndex := 2 to NumPieces(TopicInfo[TopicIndex], '^') do begin
          TableSpec := Piece(TopicInfo[TopicIndex], '^', PieceIndex);
          TableID := Piece(TableSpec, ';', 1);
          Name := Piece(TableSpec, ';', 2);
          if (StrToIntDef(TableID, 0) <= 0) or (Name = '') then begin
            ErrorText := 'Invalid linked table information for "' + ATopicName + '".';
            Exit;
          end;
          if LinkedNames.IndexOf(Name) >= 0 then begin
            Continue;
          end;
          LinkedNames.Add(Name);
          SelectedTable := nil;
          for PendingPair in FPendingTopicTables do begin
            if (SelectedTableKeys.IndexOf(PendingPair.Key) >= 0) and
               (PendingPair.Value.TopicPropertyID = APropertyID) and
               ((PendingPair.Value.TableIEN = TableID) or SameText(PendingPair.Value.TableName, Name)) then begin
              SelectedTable := PendingPair.Value;
              Break;
            end;
          end;
          CurrentTable := TTopicDataTable.Create(Name, TableID);
          try
            if Assigned(SelectedTable) then begin
              CurrentTable.Lines.Assign(SelectedTable.Lines);
            end else begin
              TableInfo.Clear;
              TableStatus := GetTopicTablesAsData(TableInfo, Name);
              if Piece(TableStatus, '^', 1) <> '1' then begin
                ErrorText := 'Unable to retrieve table "' + Name + '". ' + Piece(TableStatus, '^', 2);
                Exit;
              end;
              FoundHeader := False;
              for LineIndex := 0 to TableInfo.Count - 1 do begin
                if Piece(TableInfo[LineIndex], '^', 1) = '1' then begin
                  FoundHeader := SameText(Copy(TableInfo[LineIndex], 3, MaxInt), Name);
                end else if FoundHeader and (Piece(TableInfo[LineIndex], '^', 1) = '2') then begin
                  CurrentTable.Lines.Add(Copy(TableInfo[LineIndex], 3, MaxInt));
                end;
              end;
              if not FoundHeader then begin
                ErrorText := 'Table "' + Name + '" was not returned by the server.';
                Exit;
              end;
            end;
            ErrorText := TopicTableValidationError(CurrentTable);
            if ErrorText <> '' then begin
              Exit;
            end;
            TableHTML := TableHTML + '<BR><BR>' + TopicTableHTML(CurrentTable);
          finally
            CurrentTable.Free;
          end;
        end;
      end;
      for PendingPair in FPendingTopicTables do begin
        if (SelectedTableKeys.IndexOf(PendingPair.Key) >= 0) and
           (PendingPair.Value.TopicPropertyID = APropertyID) and
           (LinkedNames.IndexOf(PendingPair.Value.TableName) < 0) then begin
          TableHTML := TableHTML + '<BR><BR>' + TopicTableHTML(PendingPair.Value);
        end;
      end;
      Result := True;
    finally
      LinkedNames.Free;
      TableInfo.Free;
      TopicInfo.Free;
    end;
  end;

begin
  Result := '';
  ErrorText := '';
  EntryList := TList<TTopicEntryPushData>.Create;
  HTMLLines := TStringList.Create;
  GroupIDs := TStringList.Create;
  GroupNames := TStringList.Create;
  CuratedData := TStringList.Create;
  try
    for Pair in FPendingTopicEntries do begin
      if SelectedKeys.IndexOf(Pair.Key) >= 0 then begin
        EntryList.Add(Pair.Value);
      end;
    end;
    for Pair in SavedEntries do begin
      if SelectedSavedKeys.IndexOf(Pair.Key) >= 0 then begin
        EntryList.Add(Pair.Value);
      end;
    end;
    for EntryIndex := 0 to EntryList.Count - 2 do begin
      for NextIndex := EntryIndex + 1 to EntryList.Count - 1 do begin
        if EntryList[NextIndex].Sequence < EntryList[EntryIndex].Sequence then begin
          TempEntry := EntryList[EntryIndex];
          EntryList[EntryIndex] := EntryList[NextIndex];
          EntryList[NextIndex] := TempEntry;
        end;
      end;
    end;
    for EntryIndex := 0 to EntryList.Count - 1 do begin
      if GroupIDs.IndexOf(EntryList[EntryIndex].PropertyID) < 0 then begin
        GroupIDs.Add(EntryList[EntryIndex].PropertyID);
        GroupNames.Add(EntryList[EntryIndex].TopicName);
      end;
    end;
    for TablePair in FPendingTopicTables do begin
      if (SelectedTableKeys.IndexOf(TablePair.Key) >= 0) and
         (GroupIDs.IndexOf(TablePair.Value.TopicPropertyID) < 0) then begin
        GroupIDs.Add(TablePair.Value.TopicPropertyID);
        GroupNames.Add(TablePair.Value.TopicName);
      end;
    end;
    for GroupIndex := 0 to SelectedCuratedIDs.Count - 1 do begin
      PropertyID := SelectedCuratedIDs[GroupIndex];
      if GroupIDs.IndexOf(PropertyID) < 0 then begin
        TopicData := FindTopicListItemData(PropertyID);
        if not Assigned(TopicData) then begin
          ErrorText := 'A selected curated topic is no longer available.';
          Exit;
        end;
        GroupIDs.Add(PropertyID);
        GroupNames.Add(TopicData.TopicName);
      end;
    end;
    if GroupIDs.Count = 0 then begin
      Exit;
    end;
    UseAsteriskStyle := Pos('MARCIA', UpperCase(User.Name)) > 0;
    if not UseAsteriskStyle then begin
      HTMLLines.Add('<UL>');
    end;
    for GroupIndex := 0 to GroupIDs.Count - 1 do begin
      PropertyID := GroupIDs[GroupIndex];
      TopicName := GroupNames[GroupIndex];
      Modified := False;
      Content := '';
      MergedEntries := '';
      HasCuratedHistory := False;
      if SelectedCuratedIDs.IndexOf(PropertyID) >= 0 then begin
        if not FCuratedEdits.TryGetValue(Patient.DFN + '^' + PropertyID, Content) then begin
          ErrorText := 'The curated edit for "' + TopicName + '" is no longer available.';
          Exit;
        end;
      end else begin
        CuratedData.Clear;
        Status := GetCuratedTopic(CuratedData, PropertyID);
        if Piece(Status, '^', 1) <> '1' then begin
          ErrorText := 'Unable to retrieve curated text for "' + TopicName + '". ' + Piece(Status, '^', 2);
          Exit;
        end;
        for CuratedIndex := 0 to CuratedData.Count - 1 do begin
          if Piece(CuratedData[CuratedIndex], '^', 1) = '2' then begin
            if HasCuratedHistory then begin
              Content := Content + ' ';
            end;
            Content := Content + Copy(CuratedData[CuratedIndex], 3, MaxInt);
            HasCuratedHistory := True;
          end;
        end;
      end;
      Content := RemoveCuratedNoteTables(Content);
      HasCuratedHistory := Trim(Content) <> '';
      if HasCuratedHistory then begin
        MergedEntries := '';
        HasFollowingText := False;
        if SelectedCuratedIDs.IndexOf(PropertyID) >= 0 then begin
          HasFollowingText := FCuratedMergedEntries.TryGetValue(Patient.DFN + '^' + PropertyID, MergedEntries);
        end;
        if not HasFollowingText then begin
          for EntryIndex := 0 to EntryList.Count - 1 do begin
            if EntryList[EntryIndex].PropertyID = PropertyID then begin
              HasFollowingText := True;
              Break;
            end;
          end;
        end;
        if HasFollowingText then begin
          Content := TopicNarrativeForNote(Content);
        end;
        Content := '<I>' + Content + '</I>';
        if MergedEntries <> '' then begin
          Content := Content + MergedEntries;
        end;
      end;
      for EntryIndex := 0 to EntryList.Count - 1 do begin
        if EntryList[EntryIndex].PropertyID <> PropertyID then begin
          Continue;
        end;
        EntryDate := MakeFMDateTime(Piece(EntryList[EntryIndex].EntryFMDate, '~', 1));
        if EntryDate > 0 then begin
          EntryDateText := FormatDateTime('m/d/yy', FMDateTimeToDateTime(EntryDate));
        end else begin
          EntryDateText := EntryList[EntryIndex].EntryFMDate;
        end;
        if Content <> '' then begin
          if HasCuratedHistory then begin
            Content := PrepareHTMLForInlineJoin(Content) + '&nbsp;';
          end else begin
            Content := Content + '<BR>';
          end;
        end;
        Content := Content + '<span style="font-style:normal">' + EntryDateText + ': ' +
          TopicNarrativeForNote(EntryList[EntryIndex].HTMLText) + '</span>';
      end;
      if not LinkedTableHTML(PropertyID, TopicName, LinkedHTML) then begin
        Exit;
      end;
      Content := Content + LinkedHTML;
      if UseAsteriskStyle then begin
        HTMLLines.Add('<P>&nbsp;&nbsp;&nbsp;&nbsp;* <U>' + HTMLEncode(TopicName, Modified) +
          '</U>: ' + Content + '<BR></P>');
      end else begin
        HTMLLines.Add('<LI><U>' + HTMLEncode(TopicName, Modified) +
          '</U>: ' + Content + '<BR></LI>');
      end;
    end;
    if not UseAsteriskStyle then begin
      HTMLLines.Add('</UL>');
    end;
    Result := HTMLLines.Text;
  finally
    CuratedData.Free;
    GroupNames.Free;
    GroupIDs.Free;
    HTMLLines.Free;
    EntryList.Free;
  end;
end;

function TfrmTopics.SyncPendingTopicEntriesToCurrentNote(const SelectedKeys, SelectedCuratedIDs, SelectedSavedKeys: TStrings; SavedEntries: TObjectDictionary<string, TTopicEntryPushData>; out ErrorText: string; ForceDiagnostic: Boolean): Boolean;
var
  Analysis: TJSONObject;
  DateAnalysis: TJSONObject;
  EntryDate: TFMDateTime;
  EntryDateText: string;
  PushedPropertyID: string;
  PushedEntryDate: string;
  EntryIndex: Integer;
  EntryList: TList<TTopicEntryPushData>;
  OneEntry: TTopicEntryPushData;
  HTMLFragments: TStringList;
  HPI: TJSONObject;
  Index: Integer;
  NextIndex: Integer;
  NoteDate: TFMDateTime;
  NoteHTML: string;
  Patch: TTopicNotePatch;
  PatchList: TObjectList<TTopicNotePatch>;
  Pair: TPair<string, TTopicEntryPushData>;
  RequiresDate: Boolean;
  TempEntry: TTopicEntryPushData;
  Topic: TJSONObject;
  Topics: TJSONArray;
  TopicNames: TStringList;
  ReplaceFlags: TStringList;
  CuratedHTML, MergedEntries, EntryPrefix: string;
  CuratedTopicData: TTopicListItemData;
  Modified: Boolean;
  CaptureFailure: Boolean;
  AttemptTime: TDateTime;

  function JSONText(AObject: TJSONObject; const Name: string): string;
  var
    Value: TJSONValue;
  begin
    Result := '';
    if not Assigned(AObject) then begin
      Exit;
    end;
    Value := AObject.GetValue(Name);
    if Assigned(Value) then begin
      Result := Value.Value;
    end;
  end;

  function CanonicalTopicName(const TopicName: string): string;
  var
    CharacterIndex: Integer;
  begin
    Result := '';
    for CharacterIndex := 1 to Length(TopicName) do begin
      case TopicName[CharacterIndex] of
        ' ', #9, #10, #13, #160, #$200B, #$FEFF: begin
          // Ignore visible and invisible spacing characters.
        end;
        '-', #$2010, #$2011, #$2012, #$2013, #$2014, #$2212: begin
          Result := Result + '-';
        end;
      else
        Result := Result + UpperCase(TopicName[CharacterIndex]);
      end;
    end;
  end;

  function FindTopic(AAnalysis: TJSONObject; const TopicName: string): TJSONObject;
  var
    Topics: TJSONArray;
    TopicIndex: Integer;
    AnalyzedTopicName: string;
  begin
    Result := nil;
    if not Assigned(AAnalysis) then begin
      Exit;
    end;
    Topics := AAnalysis.GetValue('topics') as TJSONArray;
    if not Assigned(Topics) then begin
      Exit;
    end;
    for TopicIndex := 0 to Topics.Count - 1 do begin
      AnalyzedTopicName := CanonicalTopicName(JSONText(
        Topics.Items[TopicIndex] as TJSONObject, 'name'));
      if AnalyzedTopicName = CanonicalTopicName(TopicName) then begin
        Result := Topics.Items[TopicIndex] as TJSONObject;
        Exit;
      end;
    end;
  end;

  function FindPatch(const PropertyID: string): TTopicNotePatch;
  var
    ExistingPatchIndex: Integer;
  begin
    Result := nil;
    for ExistingPatchIndex := 0 to PatchList.Count - 1 do begin
      if PatchList[ExistingPatchIndex].PropertyID = PropertyID then begin
        Result := PatchList[ExistingPatchIndex];
        Exit;
      end;
    end;
  end;

  procedure AddOrReplaceEntry(Entry: TTopicEntryPushData);
  var
    ExistingEntryIndex: Integer;
  begin
    for ExistingEntryIndex := 0 to EntryList.Count - 1 do begin
      if (EntryList[ExistingEntryIndex].PropertyID = Entry.PropertyID) and
         (EntryList[ExistingEntryIndex].EntryFMDate = Entry.EntryFMDate) then begin
        EntryList[ExistingEntryIndex] := Entry;
        Exit;
      end;
    end;
    EntryList.Add(Entry);
  end;

  function RecognizedTopicNames(AAnalysis: TJSONObject): string;
  var
    RecognizedTopics: TJSONArray;
    TopicIndex: Integer;
  begin
    Result := '';
    if not Assigned(AAnalysis) then begin
      Exit;
    end;
    RecognizedTopics := AAnalysis.GetValue('topics') as TJSONArray;
    if not Assigned(RecognizedTopics) then begin
      Exit;
    end;
    for TopicIndex := 0 to RecognizedTopics.Count - 1 do begin
      if Result <> '' then begin
        Result := Result + ', ';
      end;
      Result := Result + JSONText(RecognizedTopics.Items[TopicIndex] as TJSONObject,
        'name');
    end;
    if Result = '' then begin
      Result := '(none)';
    end;
  end;

  procedure OfferDiagnosticSnapshot;
  var
    Diagnostic: TStringList;
    Entry: TTopicEntryPushData;
    TopicData: TTopicListItemData;
    Value, SnapshotID, Status, Prefix: string;
    I: Integer;

    procedure AddSection(const Name, Content: string);
    var
      Index: Integer;
      Ch: string;
      ByteText: AnsiString;
      Line: string;
    begin
      // A FIELD line starts each section; + lines continue its value. Backslash,
      // CR/LF and characters unavailable in the Windows code page are escaped.
      Diagnostic.Add('FIELD ' + Name);
      Line := '+';
      for Index := 1 to Length(Content) do begin
        Ch := Content[Index];
        case Ord(Content[Index]) of
          92: Ch := '\\';
          13: Ch := '\r';
          10: Ch := '\n';
          0..9, 11..12, 14..31, 127: Ch := '\u' + IntToHex(Ord(Content[Index]), 4);
        else
          ByteText := AnsiString(Ch);
          if (Length(ByteText) <> 1) or (string(ByteText) <> Ch) then begin
            Ch := '\u' + IntToHex(Ord(Content[Index]), 4);
          end else begin
            Ch := string(ByteText);
          end;
        end;
        if Length(Line) + Length(Ch) > 200 then begin
          Diagnostic.Add(Line);
          Line := '+';
        end;
        Line := Line + Ch;
      end;
      Diagnostic.Add(Line);
    end;

  begin
    Diagnostic := TStringList.Create;
    try
      Diagnostic.Add('TOPIC SYNC DIAGNOSTIC TEXT-SECTIONS-V1');
      Diagnostic.Add('FORMAT: FIELD header, + continuation; escapes: \\, \r, \n, \uXXXX');
      AddSection('attemptLocalTime', FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz', AttemptTime));
      AddSection('failureLocalTime', FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz', Now));
      AddSection('patientDFN', Patient.DFN);
      AddSection('userDUZ', IntToStr(User.DUZ));
      AddSection('noteIEN', IntToStr(frmNotes.ActiveEditIEN));
      AddSection('noteFMDateTime', FloatToStr(NoteDate));
      AddSection('executable', Application.ExeName);
      AddSection('clientVersion', ClientVersion(Application.ExeName));
      AddSection('error', ErrorText);
      AddSection('preAttemptEditorHTML', NoteHTML);
      HPI := Analysis.GetValue('hpi') as TJSONObject;
      AddSection('hpiFound', JSONText(HPI, 'found'));
      AddSection('recognizedTopicNames', RecognizedTopicNames(Analysis));
      for I := 0 to SelectedKeys.Count - 1 do begin
        Prefix := 'entry.' + IntToStr(I + 1) + '.';
        Entry := nil;
        if not FModifiedTopicEntries.TryGetValue(SelectedKeys[I], Entry) then begin
          FPendingTopicEntries.TryGetValue(SelectedKeys[I], Entry);
        end;
        AddSection(Prefix + 'key', SelectedKeys[I]);
        if Assigned(Entry) then begin
          AddSection(Prefix + 'propertyID', Entry.PropertyID);
          AddSection(Prefix + 'topicName', Entry.TopicName);
          AddSection(Prefix + 'entryFMDate', Entry.EntryFMDate);
          AddSection(Prefix + 'html', Entry.HTMLText);
          AddSection(Prefix + 'sequence', IntToStr(Entry.Sequence));
        end;
      end;
      for I := 0 to SelectedSavedKeys.Count - 1 do begin
        Prefix := 'savedEntry.' + IntToStr(I + 1) + '.';
        Entry := nil;
        SavedEntries.TryGetValue(SelectedSavedKeys[I], Entry);
        AddSection(Prefix + 'key', SelectedSavedKeys[I]);
        if Assigned(Entry) then begin
          AddSection(Prefix + 'propertyID', Entry.PropertyID);
          AddSection(Prefix + 'topicName', Entry.TopicName);
          AddSection(Prefix + 'entryFMDate', Entry.EntryFMDate);
          AddSection(Prefix + 'html', Entry.HTMLText);
        end;
      end;
      for I := 0 to SelectedCuratedIDs.Count - 1 do begin
        Prefix := 'curated.' + IntToStr(I + 1) + '.';
        AddSection(Prefix + 'propertyID', SelectedCuratedIDs[I]);
        TopicData := FindTopicListItemData(SelectedCuratedIDs[I]);
        if Assigned(TopicData) then begin
          AddSection(Prefix + 'topicName', TopicData.TopicName);
        end;
        if FCuratedEdits.TryGetValue(Patient.DFN + '^' + SelectedCuratedIDs[I], Value) then begin
          AddSection(Prefix + 'html', Value);
        end;
        if FCuratedMergedEntries.TryGetValue(Patient.DFN + '^' + SelectedCuratedIDs[I], Value) then begin
          AddSection(Prefix + 'mergedEntriesHTML', Value);
        end;
      end;
      for I := 0 to PatchList.Count - 1 do begin
        Prefix := 'patch.' + IntToStr(I + 1) + '.';
        AddSection(Prefix + 'propertyID', PatchList[I].PropertyID);
        AddSection(Prefix + 'topicName', PatchList[I].TopicName);
        AddSection(Prefix + 'html', PatchList[I].HTML);
        AddSection(Prefix + 'replaceNarrative', BoolToStr(PatchList[I].ReplaceNarrative, True));
      end;
      if MessageDlg(ErrorText + sLineBreak + sLineBreak +
        'Save a diagnostic snapshot containing the current note and selected topic changes on the server?',
        mtError, [mbYes, mbNo], 0) <> mrYes then begin
        Exit;
      end;
      try
        Status := SaveTopicDiagnostic(Diagnostic, SnapshotID);
        if Status = '1^OK' then begin
          MessageDlg('Diagnostic snapshot saved. Identifier: ' + SnapshotID, mtInformation, [mbOK], 0);
        end else begin
          MessageDlg('The diagnostic snapshot could not be saved: ' + Status, mtError, [mbOK], 0);
        end;
      except
        on E: Exception do begin
          MessageDlg('The diagnostic snapshot could not be saved: ' + E.Message, mtError, [mbOK], 0);
        end;
      end;
    finally
      Diagnostic.Free;
    end;
  end;

begin
  Result := False;
  ErrorText := '';
  CaptureFailure := False;
  AttemptTime := Now;
  if (SelectedKeys.Count = 0) and (SelectedSavedKeys.Count = 0) and
     (SelectedCuratedIDs.Count = 0) then begin
    ErrorText := 'There are no selected topic changes to sync to the current note.';
    Exit;
  end;
  if not Assigned(frmNotes) then begin
    ErrorText := 'The Notes window is not available.';
    Exit;
  end;
  NoteDate := frmNotes.ActiveEditDateTime;
  if NoteDate <= 0 then begin
    ErrorText := 'The active note does not have a valid date and time.';
    Exit;
  end;
  if not frmNotes.GetActiveEditorHTML(NoteHTML, ErrorText) then begin
    Exit;
  end;

  Analysis := AnalyzeHTMLNote(NoteHTML, FMDateTimeToDateTime(frmNotes.ActiveEditDateTime));
  EntryList := TList<TTopicEntryPushData>.Create;
  PatchList := TObjectList<TTopicNotePatch>.Create(True);
  try
    HPI := Analysis.GetValue('hpi') as TJSONObject;
    if not SameText(JSONText(HPI, 'found'), 'true') then begin
      CaptureFailure := True;
      ErrorText := 'The current note does not contain an HPI topic insertion target.' +
        sLineBreak + 'Add or load the HPI topic list before syncing.';
      Exit;
    end;
    Topics := Analysis.GetValue('topics') as TJSONArray;
    if (not Assigned(Topics)) or (Topics.Count = 0) then begin
      CaptureFailure := True;
      ErrorText := 'The current note contains no HPI topic insertion targets.' +
        sLineBreak + 'Add or load the HPI topic list before syncing.';
      Exit;
    end;
    for Index := 0 to SelectedCuratedIDs.Count - 1 do begin
      CuratedTopicData := FindTopicListItemData(SelectedCuratedIDs[Index]);
      if not Assigned(CuratedTopicData) or
         not FCuratedEdits.TryGetValue(Patient.DFN + '^' + SelectedCuratedIDs[Index], CuratedHTML) then begin
        ErrorText := 'A selected curated change is no longer available.';
        Exit;
      end;
      Topic := FindTopic(Analysis, CuratedTopicData.TopicName);
      if not Assigned(Topic) then begin
        CaptureFailure := True;
        ErrorText := 'The topic "' + CuratedTopicData.TopicName +
          '" was not recognized in the HPI of the current note.' + sLineBreak +
          'Recognized HPI topics: ' + RecognizedTopicNames(Analysis);
        Exit;
      end;
      Patch := TTopicNotePatch.Create;
      Patch.PropertyID := SelectedCuratedIDs[Index];
      Patch.TopicName := CuratedTopicData.TopicName;
      Patch.ReplaceNarrative := True;
      Patch.HTML := '&nbsp;<I>' + TopicNarrativeForNote(CuratedHTML) + '</I>';
      if FCuratedMergedEntries.TryGetValue(Patient.DFN + '^' + Patch.PropertyID, MergedEntries) then begin
        Patch.HTML := PrepareHTMLForInlineJoin(Patch.HTML) + MergedEntries;
      end;
      PatchList.Add(Patch);
    end;
    for Pair in FPendingTopicEntries do begin
      if SelectedKeys.IndexOf(Pair.Key) >= 0 then begin
        AddOrReplaceEntry(Pair.Value);
      end;
    end;
    for Pair in FModifiedTopicEntries do begin
      EntryDate := MakeFMDateTime(Piece(Pair.Value.EntryFMDate, '~', 1));
      if (SelectedKeys.IndexOf(Pair.Key) >= 0) and (EntryDate > 0) and
        (Trunc(FMDateTimeToDateTime(EntryDate)) = Trunc(FMDateTimeToDateTime(NoteDate))) then begin
        AddOrReplaceEntry(Pair.Value);
      end;
    end;
    for Pair in SavedEntries do begin
      if SelectedSavedKeys.IndexOf(Pair.Key) >= 0 then begin
        AddOrReplaceEntry(Pair.Value);
      end;
    end;
    if (EntryList.Count = 0) and (PatchList.Count = 0) then begin
      ErrorText := 'There are no selected topic changes eligible for this note.';
      Exit;
    end;
    for EntryIndex := 0 to EntryList.Count - 2 do begin
      for NextIndex := EntryIndex + 1 to EntryList.Count - 1 do begin
        if EntryList[NextIndex].Sequence < EntryList[EntryIndex].Sequence then begin
          TempEntry := EntryList[EntryIndex];
          EntryList[EntryIndex] := EntryList[NextIndex];
          EntryList[NextIndex] := TempEntry;
        end;
      end;
    end;
    for EntryIndex := 0 to EntryList.Count - 1 do begin
      OneEntry := EntryList[EntryIndex];  //for easier view during debugging.
      if Trim(EntryList[EntryIndex].HTMLText) = '' then begin
        ErrorText := 'A pending topic entry has no text to insert.';
        Exit;
      end;
      EntryDate := MakeFMDateTime(Piece(EntryList[EntryIndex].EntryFMDate, '~', 1));
      if EntryDate <= 0 then begin
        ErrorText := 'A pending topic entry has an invalid FileMan date.';
        Exit;
      end;
      Patch := FindPatch(EntryList[EntryIndex].PropertyID);
      if not Assigned(Patch) then begin
        Topic := FindTopic(Analysis, EntryList[EntryIndex].TopicName);
        if not Assigned(Topic) then begin
          CaptureFailure := True;
          ErrorText := 'The topic "' + EntryList[EntryIndex].TopicName +
            '" was not recognized in the HPI of the current note.' + sLineBreak +
            'Recognized HPI topics: ' + RecognizedTopicNames(Analysis);
          Exit;
        end;
        Patch := TTopicNotePatch.Create;
        Patch.PropertyID := EntryList[EntryIndex].PropertyID;
        Patch.TopicName := EntryList[EntryIndex].TopicName;
        if StrToIntDef(JSONText(Topic, 'insertionOffset'), -1) < 0 then begin
          Patch.Free;
          ErrorText := 'The insertion point for topic "' + EntryList[EntryIndex].TopicName +
            '" could not be determined.';
          Exit;
        end;
        PatchList.Add(Patch);
      end;
      if Patch.ReplaceNarrative then begin
        Modified := False;
        DateAnalysis := AnalyzeHTMLNote('HISTORY OF PRESENT ILLNESS (HPI):<BR><UL><LI><U>' +
          HTMLEncode(Patch.TopicName, Modified) + '</U>: ' + Patch.HTML +
          '</LI></UL>PAST MEDICAL HISTORY (PMH)', FMDateTimeToDateTime(EntryDate));
      end else begin
        DateAnalysis := AnalyzeHTMLNote(NoteHTML, FMDateTimeToDateTime(EntryDate));
      end;
      try
        Topic := FindTopic(DateAnalysis, EntryList[EntryIndex].TopicName);
        if not Assigned(Topic) then begin
          ErrorText := 'The dated insertion point for topic "' + EntryList[EntryIndex].TopicName +
            '" could not be determined.';
          Exit;
        end;
        RequiresDate := SameText(JSONText(Topic, 'requiresAsOfDate'), 'true');
        if Patch.ReplaceNarrative then begin
          RequiresDate := True;
        end;
      finally
        DateAnalysis.Free;
      end;
      EntryDateText := FormatDateTime('m/d/yy', FMDateTimeToDateTime(EntryDate));
      if Patch.HTML = '' then begin
        Patch.HTML := '&nbsp;';
      end else if Patch.ReplaceNarrative then begin
        Patch.HTML := PrepareHTMLForInlineJoin(Patch.HTML) + '&nbsp;';
      end;
      EntryPrefix := '';
      if RequiresDate and (Patch.InsertedDates.IndexOf(EntryDateText) < 0) then begin
        EntryPrefix := EntryDateText + ': ';
        Patch.InsertedDates.Add(EntryDateText);
      end;
      Patch.HTML := Patch.HTML + '<span style="font-style:normal">' + EntryPrefix +
        TopicNarrativeForNote(EntryList[EntryIndex].HTMLText) + '</span>';
      if Patch.ReplaceNarrative then begin
        Patch.HasAppendedEntry := True;
      end else begin
        Patch.HTML := Patch.HTML + '<BR><BR>';
      end;
    end;
    for Index := 0 to PatchList.Count - 1 do begin
      if PatchList[Index].ReplaceNarrative and PatchList[Index].HasAppendedEntry then begin
        PatchList[Index].HTML := PatchList[Index].HTML + '<BR><BR>';
      end;
    end;
    TopicNames := TStringList.Create;
    HTMLFragments := TStringList.Create;
    ReplaceFlags := TStringList.Create;
    try
      for Index := 0 to PatchList.Count - 1 do begin
        TopicNames.Add(PatchList[Index].TopicName);
        HTMLFragments.Add(PatchList[Index].HTML);
        ReplaceFlags.Add(BoolToStr(PatchList[Index].ReplaceNarrative, True));
      end;
      if not frmNotes.InsertHTMLAtTopicEnds(TopicNames, HTMLFragments, ReplaceFlags, ErrorText) then begin
        CaptureFailure := True;
        Exit;
      end;
      if ForceDiagnostic then begin
        ErrorText := 'The selected topic text was inserted successfully. Diagnostic capture was requested.';
        try
          OfferDiagnosticSnapshot;
        except
          on E: Exception do begin
            MessageDlg('The diagnostic snapshot could not be prepared: ' + E.Message, mtError, [mbOK], 0);
          end;
        end;
        ErrorText := '';
      end;
      for Index := 0 to EntryList.Count - 1 do begin
        MergePushedEntryIntoPendingCurated(EntryList[Index], SelectedCuratedIDs);
        FPushedTopicEntries.AddOrSetValue(TopicEntryPushKey(EntryList[Index].PropertyID,
          EntryList[Index].EntryFMDate), EntryList[Index].PropertyID);
      end;
      for Index := 0 to EntryList.Count - 1 do begin
        PushedPropertyID := EntryList[Index].PropertyID;
        PushedEntryDate := EntryList[Index].EntryFMDate;
        RemoveAddedTopicEntry(PushedPropertyID, PushedEntryDate);
      end;
      ClearPushedModifiedTopicEntries(NoteDate, SelectedKeys);
      ClearSelectedCuratedChanges(SelectedCuratedIDs);
      if FCurrentTopicPropertyID <> '' then begin
        DisplayCuratedTopic;
      end;
      Result := True;
    finally
      ReplaceFlags.Free;
      HTMLFragments.Free;
      TopicNames.Free;
    end;
  finally
    if CaptureFailure then begin
      try
        OfferDiagnosticSnapshot;
        ErrorText := '';
      except
        on E: Exception do begin
          MessageDlg('The diagnostic snapshot could not be prepared: ' + E.Message, mtError, [mbOK], 0);
        end;
      end;
    end;
    PatchList.Free;
    EntryList.Free;
    Analysis.Free;
  end;
end;

function TfrmTopics.TopicEditorActive: Boolean;
begin
  Result := (FEditingTopicEntryFMDate <> '') or FEditingCurated;
end;

function TfrmTopics.HasPendingPushSync: Boolean;
begin
  Result := FPendingTopicNoteChanges.Count > 0;
end;

procedure TfrmTopics.UpdatePushSyncButton;
begin
  FPushSyncMode := CurrentPushSyncMode;
  case FPushSyncMode of
    psmNewNote: btnPushSync.Caption := 'Push to New Note';
    psmCurrentNote: btnPushSync.Caption := 'Sync to Current Note';
  end;
  btnPushSync.Enabled := True;
end;

procedure TfrmTopics.TrackTopicTableChange(TopicTable: TTopicDataTable);
var
  PendingTable: TTopicDataTable;
  PushKey: string;
begin
  if not Assigned(TopicTable) then begin
    Exit;
  end;
  PushKey := TopicTablePushKey(TopicTable);
  if not FPendingTopicTables.TryGetValue(PushKey, PendingTable) then begin
    PendingTable := TTopicDataTable.Create(TopicTable.TableName, TopicTable.TableIEN);
    FPendingTopicTables.Add(PushKey, PendingTable);
  end;
  PendingTable.TableName := TopicTable.TableName;
  PendingTable.TableIEN := TopicTable.TableIEN;
  PendingTable.TopicPropertyID := FCurrentTopicPropertyID;
  PendingTable.TopicName := FCurrentTopicName;
  PendingTable.Lines.Assign(TopicTable.Lines);
  PendingTable.Changed := True;
  TopicTable.Changed := True;
  MarkTopicForNoteSync(FCurrentTopicPropertyID, ptncTable);
  UpdatePushSyncButton;
end;

procedure TfrmTopics.TrackAddedTopicEntry(const PropertyID, TopicName, EntryFMDate,
  HTMLText: string);
var
  PendingEntry: TTopicEntryPushData;
  PushKey: string;
begin
  PushKey := TopicEntryPushKey(PropertyID, EntryFMDate);
  if not FPendingTopicEntries.TryGetValue(PushKey, PendingEntry) then begin
    PendingEntry := TTopicEntryPushData.Create;
    PendingEntry.Sequence := FNextPendingTopicEntrySequence;
    Inc(FNextPendingTopicEntrySequence);
    FPendingTopicEntries.Add(PushKey, PendingEntry);
  end;
  PendingEntry.PropertyID := PropertyID;
  PendingEntry.TopicName := TopicName;
  PendingEntry.EntryFMDate := EntryFMDate;
  PendingEntry.HTMLText := HTMLText;
  MarkTopicForNoteSync(PropertyID, ptncNewEntry);
  UpdatePushSyncButton;
end;

procedure TfrmTopics.TrackModifiedTopicEntry(const PropertyID, TopicName, EntryFMDate,
  HTMLText: string);
var
  PendingEntry: TTopicEntryPushData;
  PushKey: string;
begin
  PushKey := TopicEntryPushKey(PropertyID, EntryFMDate);
  if FPendingTopicEntries.TryGetValue(PushKey, PendingEntry) then begin
    PendingEntry.TopicName := TopicName;
    PendingEntry.HTMLText := HTMLText;
  end;
  if not FModifiedTopicEntries.TryGetValue(PushKey, PendingEntry) then begin
    PendingEntry := TTopicEntryPushData.Create;
    PendingEntry.Sequence := FNextPendingTopicEntrySequence;
    Inc(FNextPendingTopicEntrySequence);
    FModifiedTopicEntries.Add(PushKey, PendingEntry);
  end;
  PendingEntry.PropertyID := PropertyID;
  PendingEntry.TopicName := TopicName;
  PendingEntry.EntryFMDate := EntryFMDate;
  PendingEntry.HTMLText := HTMLText;
  MarkTopicForNoteSync(PropertyID, ptncExistingEntry);
  UpdatePushSyncButton;
end;

procedure TfrmTopics.RemoveTopicTableChange(const TableIEN: string);
var
  PendingTable: TTopicDataTable;
  PushKey: string;
begin
  PushKey := 'IEN:' + TableIEN;
  if FPendingTopicTables.TryGetValue(PushKey, PendingTable) then begin
    FPendingTopicTables.Remove(PushKey);
  end;
  MarkTopicForNoteSync(FCurrentTopicPropertyID, ptncTable);
  UpdatePushSyncButton;
end;

procedure TfrmTopics.MergePushedEntryIntoPendingCurated(Entry: TTopicEntryPushData;
  const SelectedCuratedIDs: TStrings);
var
  CacheKey, MergedEntries, DateText: string;
  EntryDate: TFMDateTime;
begin
  if not Assigned(Entry) or (SelectedCuratedIDs.IndexOf(Entry.PropertyID) >= 0) then begin
    Exit;
  end;
  CacheKey := Patient.DFN + '^' + Entry.PropertyID;
  if not FPendingCuratedEdits.ContainsKey(CacheKey) then begin
    Exit;
  end;
  if not FCuratedMergedEntries.TryGetValue(CacheKey, MergedEntries) then begin
    MergedEntries := '';
  end;
  EntryDate := MakeFMDateTime(Piece(Entry.EntryFMDate, '~', 1));
  if EntryDate > 0 then begin
    DateText := FormatDateTime('m/d/yy', FMDateTimeToDateTime(EntryDate));
  end else begin
    DateText := Entry.EntryFMDate;
  end;
  MergedEntries := PrepareHTMLForInlineJoin(MergedEntries) + '&nbsp;<span style="font-style:normal">' +
    DateText + ': ' + TopicNarrativeForNote(Entry.HTMLText) + '</span>';
  FCuratedMergedEntries.AddOrSetValue(CacheKey, MergedEntries);
end;

procedure TfrmTopics.ClearSelectedCuratedChanges(const SelectedCuratedIDs: TStrings);
var
  Index: Integer;
  PropertyID: string;
  Changes: TPendingTopicNoteChanges;
begin
  for Index := 0 to SelectedCuratedIDs.Count - 1 do begin
    PropertyID := SelectedCuratedIDs[Index];
    FPendingCuratedEdits.Remove(Patient.DFN + '^' + PropertyID);
    FCuratedMergedEntries.Remove(Patient.DFN + '^' + PropertyID);
    FPushedTopicEntries.AddOrSetValue('CURATED:' + PropertyID, PropertyID);
    if FPendingTopicNoteChanges.TryGetValue(PropertyID, Changes) then begin
      Exclude(Changes, ptncCurated);
      if Changes = [] then begin
        FPendingTopicNoteChanges.Remove(PropertyID);
      end else begin
        FPendingTopicNoteChanges[PropertyID] := Changes;
      end;
      UpdateTopicPendingNoteChanges(PropertyID);
    end;
  end;
  RebuildTopicList;
  UpdatePushSyncButton;
end;

procedure TfrmTopics.ClearSelectedTableChanges(const SelectedTableKeys: TStrings);
var
  Index: Integer;
  Pair: TPair<string, TTopicDataTable>;
  Table: TTopicDataTable;
  PropertyIDs: TStringList;
  PropertyID: string;
  PendingChanges: TPendingTopicNoteChanges;
  HasRemaining: Boolean;
begin
  PropertyIDs := TStringList.Create;
  try
    PropertyIDs.Sorted := True;
    PropertyIDs.Duplicates := dupIgnore;
    for Index := 0 to SelectedTableKeys.Count - 1 do begin
      if FPendingTopicTables.TryGetValue(SelectedTableKeys[Index], Table) then begin
        PropertyIDs.Add(Table.TopicPropertyID);
        FPendingTopicTables.Remove(SelectedTableKeys[Index]);
      end;
    end;
    for Index := 0 to PropertyIDs.Count - 1 do begin
      PropertyID := PropertyIDs[Index];
      HasRemaining := False;
      for Pair in FPendingTopicTables do begin
        if Pair.Value.TopicPropertyID = PropertyID then begin
          HasRemaining := True;
          Break;
        end;
      end;
      if not HasRemaining and FPendingTopicNoteChanges.TryGetValue(PropertyID, PendingChanges) then begin
        Exclude(PendingChanges, ptncTable);
        if PendingChanges = [] then begin
          FPendingTopicNoteChanges.Remove(PropertyID);
        end else begin
          FPendingTopicNoteChanges[PropertyID] := PendingChanges;
        end;
        UpdateTopicPendingNoteChanges(PropertyID);
      end;
    end;
    for Index := 0 to FTopicDataTables.Count - 1 do begin
      if SelectedTableKeys.IndexOf(TopicTablePushKey(FTopicDataTables[Index])) >= 0 then begin
        FTopicDataTables[Index].Changed := False;
      end;
    end;
    RebuildTopicList;
    UpdatePushSyncButton;
  finally
    PropertyIDs.Free;
  end;
end;

procedure TfrmTopics.RemoveAddedTopicEntry(const PropertyID, EntryFMDate: string);
var
  HasAnotherPendingEntry: Boolean;
  PendingChanges: TPendingTopicNoteChanges;
  Pair: TPair<string, TTopicEntryPushData>;
  PushKey: string;
begin
  PushKey := TopicEntryPushKey(PropertyID, EntryFMDate);
  FPendingTopicEntries.Remove(PushKey);
  HasAnotherPendingEntry := False;
  for Pair in FPendingTopicEntries do begin
    if Pair.Value.PropertyID = PropertyID then begin
      HasAnotherPendingEntry := True;
      Break;
    end;
  end;
  if not HasAnotherPendingEntry then begin
    if FPendingTopicNoteChanges.TryGetValue(PropertyID, PendingChanges) then begin
      Exclude(PendingChanges, ptncNewEntry);
      if PendingChanges = [] then begin
        FPendingTopicNoteChanges.Remove(PropertyID);
      end else begin
        FPendingTopicNoteChanges[PropertyID] := PendingChanges;
      end;
      UpdateTopicPendingNoteChanges(PropertyID);
      RebuildTopicList;
    end;
  end;
  UpdatePushSyncButton;
end;

procedure TfrmTopics.ClearPushedModifiedTopicEntries(const NoteDate: TFMDateTime; const SelectedKeys: TStrings);
var
  AffectedPropertyIDs: TStringList;
  EntryDate: TFMDateTime;
  HasRemainingModifiedEntry: Boolean;
  Index: Integer;
  Pair: TPair<string, TTopicEntryPushData>;
  PendingChanges: TPendingTopicNoteChanges;
  PushedKeys: TStringList;
begin
  PushedKeys := TStringList.Create;
  AffectedPropertyIDs := TStringList.Create;
  try
    AffectedPropertyIDs.Sorted := True;
    AffectedPropertyIDs.Duplicates := dupIgnore;
    for Pair in FModifiedTopicEntries do begin
      EntryDate := MakeFMDateTime(Piece(Pair.Value.EntryFMDate, '~', 1));
      if (SelectedKeys.IndexOf(Pair.Key) >= 0) and (EntryDate > 0) and
        (Trunc(FMDateTimeToDateTime(EntryDate)) = Trunc(FMDateTimeToDateTime(NoteDate))) then begin
        PushedKeys.Add(Pair.Key);
        AffectedPropertyIDs.Add(Pair.Value.PropertyID);
      end;
    end;
    for Index := 0 to PushedKeys.Count - 1 do begin
      FModifiedTopicEntries.Remove(PushedKeys[Index]);
    end;
    for Index := 0 to AffectedPropertyIDs.Count - 1 do begin
      HasRemainingModifiedEntry := False;
      for Pair in FModifiedTopicEntries do begin
        if Pair.Value.PropertyID = AffectedPropertyIDs[Index] then begin
          HasRemainingModifiedEntry := True;
          Break;
        end;
      end;
      if not HasRemainingModifiedEntry and
         FPendingTopicNoteChanges.TryGetValue(AffectedPropertyIDs[Index], PendingChanges) then begin
        Exclude(PendingChanges, ptncExistingEntry);
        if PendingChanges = [] then begin
          FPendingTopicNoteChanges.Remove(AffectedPropertyIDs[Index]);
        end else begin
          FPendingTopicNoteChanges[AffectedPropertyIDs[Index]] := PendingChanges;
        end;
        UpdateTopicPendingNoteChanges(AffectedPropertyIDs[Index]);
      end;
    end;
    if PushedKeys.Count > 0 then begin
      RebuildTopicList;
    end;
  finally
    AffectedPropertyIDs.Free;
    PushedKeys.Free;
  end;
  UpdatePushSyncButton;
end;

procedure TfrmTopics.ResetPushSyncState;
var
  Index: Integer;
begin
  FPendingTopicTables.Clear;
  FPendingTopicEntries.Clear;
  FModifiedTopicEntries.Clear;
  ClearTopicNoteSyncChanges([ptncNewEntry, ptncExistingEntry, ptncTable]);
  for Index := 0 to FTopicDataTables.Count - 1 do begin
    FTopicDataTables[Index].Changed := False;
  end;
  UpdatePushSyncButton;
end;

procedure TfrmTopics.ResetPushedTopicEntries;
begin
  FPendingTopicEntries.Clear;
  ClearTopicNoteSyncChanges([ptncNewEntry]);
  UpdatePushSyncButton;
end;

procedure TfrmTopics.btnPushSyncClick(Sender: TObject);
var
  ForceDiagnostic: Boolean;
begin
  ForceDiagnostic := (GetKeyState(VK_CONTROL) < 0);
  if TopicEditorActive then begin
    if MessageDlg('Save the current editor text before continuing to sync?' + sLineBreak + sLineBreak +
      'Choose No to return to the editor without syncing.', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then begin
      Exit;
    end;
    if not SaveTopicEntry(False) then begin
      Exit;
    end;
  end;
  HandlePushSync(ForceDiagnostic);
end;

procedure TfrmTopics.HandlePushSync(ForceDiagnostic: Boolean);
var
  ErrorText, TopicHTML, Preview, Key, PropertyID, EntryDateText, Owner, OwnerName: string;
  Pair: TPair<string, TTopicEntryPushData>;
  TablePair: TPair<string, TTopicDataTable>;
  Entry: TTopicEntryPushData;
  Table: TTopicDataTable;
  EntryDate, NoteDate: TFMDateTime;
  Names, Previews, Keys, SelectedIndices, SelectedKeys, SelectedTableKeys: TStringList;
  TableTopics, TableNames, TableHTML, SelectedCuratedIDs: TStringList;
  CuratedPair: TPair<string, TPendingTopicNoteChanges>;
  TopicData: TTopicListItemData;
  CuratedHTML: string;
  Index, RowIndex: Integer;
  TextPushed: Boolean;
  SavedEntries: TObjectDictionary<string, TTopicEntryPushData>;
  SavedKeys, UncheckedRows, TopicLines, EntryLines: TStringList;
  TopicIndex, DataIndex, Sequence: Integer;
  SavedKey, Status: string;
  SameEntry: Boolean;
  SavedEntry: TTopicEntryPushData;

  procedure AddEntryRow(const EntryKey: string; AEntry: TTopicEntryPushData);
  var
    Row: Integer;
    TextPreview: string;
  begin
    Key := 'E:' + EntryKey;
    Row := Keys.IndexOf(Key);
    TextPreview := AEntry.HTMLText;
    if TextPreview <> '' then begin
      TextPreview := StripHTMLTags(TextPreview);
    end;
    TextPreview := StringReplace(TextPreview, #13, ' ', [rfReplaceAll]);
    TextPreview := StringReplace(TextPreview, #10, ' ', [rfReplaceAll]);
    TextPreview := Trim(TextPreview);
    if Length(TextPreview) > 180 then begin
      TextPreview := Copy(TextPreview, 1, 177) + '...';
    end;
    if Row < 0 then begin
      Keys.Add(Key);
      Names.Add(AEntry.TopicName);
      Previews.Add(TextPreview);
    end else begin
      Names[Row] := AEntry.TopicName;
      Previews[Row] := TextPreview;
    end;
  end;

begin
  UpdatePushSyncButton;
  if ForceDiagnostic and (FPushSyncMode <> psmCurrentNote) then begin
    MessageDlg('Diagnostic testing requires a current note open for syncing.', mtInformation, [mbOK], 0);
    Exit;
  end;
  Names := TStringList.Create;
  Previews := TStringList.Create;
  Keys := TStringList.Create;
  SelectedIndices := TStringList.Create;
  SelectedKeys := TStringList.Create;
  SelectedTableKeys := TStringList.Create;
  SelectedCuratedIDs := TStringList.Create;
  TableTopics := TStringList.Create;
  TableNames := TStringList.Create;
  TableHTML := TStringList.Create;
  SavedEntries := TObjectDictionary<string, TTopicEntryPushData>.Create([doOwnsValues]);
  SavedKeys := TStringList.Create;
  UncheckedRows := TStringList.Create;
  TopicLines := TStringList.Create;
  EntryLines := TStringList.Create;
  try
    if FPushSyncMode = psmCurrentNote then begin
      NoteDate := frmNotes.ActiveEditDateTime;
      if NoteDate <= 0 then begin
        MessageDlg('The active note does not have a valid date and time.', mtError, [mbOK], 0);
        Exit;
      end;
    end else begin
      NoteDate := FMToday;
      if NoteDate <= 0 then begin
        MessageDlg('Could not determine today''s date to retrieve saved topic entries.', mtError, [mbOK], 0);
        Exit;
      end;
    end;
    Sequence := FNextPendingTopicEntrySequence;
    for TopicIndex := 0 to FTopicListModel.Count - 1 do begin
      TopicData := TTopicListItemData(FTopicListModel.Objects[TopicIndex]);
      TopicLines.Clear;
      Status := Get1Topic(TopicLines, TopicData.PropertyID, Trunc(NoteDate), Trunc(NoteDate) + 0.99999999, FIndividualTopicsMenuItem.Checked);
      if Piece(Status, '^', 1) <> '1' then begin
        MessageDlg('Could not retrieve saved entries for "' + TopicData.TopicName + '".' + sLineBreak + Piece(Status, '^', 2), mtError, [mbOK], 0);
        Exit;
      end;
      DataIndex := 0;
      while DataIndex < TopicLines.Count do begin
        if Piece(TopicLines[DataIndex], '^', 1) <> '1' then begin
          Inc(DataIndex);
          Continue;
        end;
        EntryDateText := EntryActionKey(TopicLines[DataIndex]);
        Owner := EntryOwner(EntryDateText, TopicData.PropertyID);
        OwnerName := Piece(TopicLines[DataIndex], '^', 8);
        if OwnerName = '' then begin
          OwnerName := TopicData.TopicName;
        end;
        EntryDate := MakeFMDateTime(Piece(EntryDateText, '~', 1));
        EntryLines.Clear;
        Inc(DataIndex);
        while (DataIndex < TopicLines.Count) and (Piece(TopicLines[DataIndex], '^', 1) = '2') do begin
          EntryLines.Add(Copy(TopicLines[DataIndex], 3, MaxInt));
          Inc(DataIndex);
        end;
        if (EntryDate <= 0) or (Trunc(EntryDate) <> Trunc(NoteDate)) then begin
          Continue;
        end;
        SameEntry := False;
        for Pair in FPendingTopicEntries do begin
          if (Pair.Value.PropertyID = Owner) and
             (Pair.Value.EntryFMDate = EntryDateText) then begin
            SameEntry := True;
            Break;
          end;
        end;
        if (FPushSyncMode = psmCurrentNote) and not SameEntry then begin
          for Pair in FModifiedTopicEntries do begin
            if (Pair.Value.PropertyID = Owner) and
               (Pair.Value.EntryFMDate = EntryDateText) then begin
              SameEntry := True;
              Break;
            end;
          end;
        end;
        if SameEntry then begin
          Continue;
        end;
        SavedKey := TopicEntryPushKey(Owner, EntryDateText);
        if SavedEntries.ContainsKey(SavedKey) then begin
          MessageDlg('Multiple saved entries have the same topic and exact date/time. They cannot be distinguished for syncing.', mtError, [mbOK], 0);
          Exit;
        end;
        SavedEntry := TTopicEntryPushData.Create;
        SavedEntry.PropertyID := Owner;
        SavedEntry.TopicName := OwnerName;
        SavedEntry.EntryFMDate := EntryDateText;
        SavedEntry.Sequence := Sequence;
        Inc(Sequence);
        if IsHTML(EntryLines) then begin
          SavedEntry.HTMLText := EntryLines.Text;
        end else begin
          SavedEntry.HTMLText := Text2HTML(EntryLines);
        end;
        SavedEntries.Add(SavedKey, SavedEntry);
      end;
    end;
    for Pair in FPendingTopicEntries do begin
      AddEntryRow(Pair.Key, Pair.Value);
    end;
    if FPushSyncMode = psmCurrentNote then begin
      for Pair in FModifiedTopicEntries do begin
        EntryDate := MakeFMDateTime(Piece(Pair.Value.EntryFMDate, '~', 1));
        if (NoteDate > 0) and (EntryDate > 0) and
           (Trunc(FMDateTimeToDateTime(EntryDate)) = Trunc(FMDateTimeToDateTime(NoteDate))) then begin
          AddEntryRow(Pair.Key, Pair.Value);
        end;
      end;
    end;
    for Pair in SavedEntries do begin
      Keys.Add('S:' + Pair.Key);
      Names.Add(Pair.Value.TopicName);
      Preview := Trim(StripHTMLTags(Pair.Value.HTMLText));
      Preview := StringReplace(Preview, #13, ' ', [rfReplaceAll]);
      Preview := StringReplace(Preview, #10, ' ', [rfReplaceAll]);
      if Length(Preview) > 140 then begin
        Preview := Copy(Preview, 1, 137) + '...';
      end;
      Previews.Add(Preview);
      UncheckedRows.Add(IntToStr(Keys.Count - 1));
    end;
    for CuratedPair in FPendingTopicNoteChanges do begin
      if ptncCurated in CuratedPair.Value then begin
        TopicData := FindTopicListItemData(CuratedPair.Key);
        if not Assigned(TopicData) or
           not FCuratedEdits.TryGetValue(Patient.DFN + '^' + CuratedPair.Key, CuratedHTML) then begin
          MessageDlg('A pending curated change is no longer available.', mtError, [mbOK], 0);
          Exit;
        end;
        Keys.Add('C:' + CuratedPair.Key);
        Names.Add(TopicData.TopicName);
        Preview := CuratedHTML;
        if Preview <> '' then begin
          Preview := StripHTMLTags(Preview);
        end;
        Preview := StringReplace(Preview, #13, ' ', [rfReplaceAll]);
        Preview := StringReplace(Preview, #10, ' ', [rfReplaceAll]);
        Preview := Trim(Preview);
        if Length(Preview) > 160 then begin
          Preview := Copy(Preview, 1, 157) + '...';
        end;
        Previews.Add('(Curated) ' + Preview);
      end;
    end;
    for TablePair in FPendingTopicTables do begin
      Keys.Add('T:' + TablePair.Key);
      Names.Add('Table: ' + TablePair.Value.TableName);
      Preview := '(Table Text)';
      Preview := StringReplace(Preview, #13, ' ', [rfReplaceAll]);
      Preview := StringReplace(Preview, #10, ' ', [rfReplaceAll]);
      if Length(Preview) > 180 then begin
        Preview := Copy(Preview, 1, 177) + '...';
      end;
      Previews.Add(Preview);
    end;
    if Keys.Count = 0 then begin
      MessageDlg('There are no eligible topic entries or edited tables to push.', mtInformation, [mbOK], 0);
      Exit;
    end;
    if not ReviewTopicSyncChanges(Self, Names, Previews, SelectedIndices, UncheckedRows) then begin
      Exit;
    end;
    for Index := 0 to SelectedIndices.Count - 1 do begin
      RowIndex := StrToIntDef(SelectedIndices[Index], -1);
      if (RowIndex < 0) or (RowIndex >= Keys.Count) then begin
        Continue;
      end;
      Key := Keys[RowIndex];
      if Copy(Key, 1, 2) = 'E:' then begin
        SelectedKeys.Add(Copy(Key, 3, MaxInt));
      end else if Copy(Key, 1, 2) = 'S:' then begin
        SavedKeys.Add(Copy(Key, 3, MaxInt));
      end else if Copy(Key, 1, 2) = 'C:' then begin
        SelectedCuratedIDs.Add(Copy(Key, 3, MaxInt));
      end else if Copy(Key, 1, 2) = 'T:' then begin
        SelectedTableKeys.Add(Copy(Key, 3, MaxInt));
      end;
    end;
    if ForceDiagnostic and (SelectedKeys.Count = 0) and (SavedKeys.Count = 0) and (SelectedCuratedIDs.Count = 0) then begin
      MessageDlg('Select at least one topic entry or curated edit for the diagnostic test.', mtInformation, [mbOK], 0);
      Exit;
    end;
    for Index := 0 to SelectedTableKeys.Count - 1 do begin
      if not FPendingTopicTables.TryGetValue(SelectedTableKeys[Index], Table) then begin
        MessageDlg('An edited table is no longer available. Please review the changes again.', mtError, [mbOK], 0);
        Exit;
      end;
      if (Table.TopicPropertyID = '') or (Table.TopicName = '') then begin
        MessageDlg('The associated topic for table "' + Table.TableName + '" is not available.', mtError, [mbOK], 0);
        Exit;
      end;
      ErrorText := TopicTableValidationError(Table);
      if ErrorText <> '' then begin
        MessageDlg(ErrorText, mtWarning, [mbOK], 0);
        Exit;
      end;
      TableTopics.Add(Table.TopicName);
      TableNames.Add(Table.TableName);
      TableHTML.Add(TopicTableHTML(Table));
    end;
    case FPushSyncMode of
      psmNewNote: begin
        TopicHTML := BuildPendingTopicEntryHTML(SelectedKeys, SelectedTableKeys, SelectedCuratedIDs,
          SavedKeys, SavedEntries, ErrorText);
        if TopicHTML = '' then begin
          if ErrorText <> '' then begin
            MessageDlg(ErrorText, mtError, [mbOK], 0);
            Exit;
          end;
          MessageDlg('There are no selected changes to push to a new note.', mtInformation, [mbOK], 0);
          Exit;
        end;
        if Assigned(frmSingleNote) then begin
          MessageDlg('A Single Note window is already open.' + sLineBreak +
            'Close it before pushing topics to a new note.', mtWarning, [mbOK], 0);
          frmSingleNote.BringToFront;
          Exit;
        end;
        CreateSingleNote(snmNurse);
        if not Assigned(frmSingleNote) then begin
          Exit;
        end;
        if not frmSingleNote.InsertCarryForwardTopics(TopicHTML) then begin
          MessageDlg('The Carry Forward area could not be created in the new note.', mtError, [mbOK], 0);
          Exit;
        end;
        for Index := 0 to SelectedKeys.Count - 1 do begin
          if FPendingTopicEntries.TryGetValue(SelectedKeys[Index], Entry) then begin
            MergePushedEntryIntoPendingCurated(Entry, SelectedCuratedIDs);
            PropertyID := Entry.PropertyID;
            EntryDateText := Entry.EntryFMDate;
            FPushedTopicEntries.AddOrSetValue(SelectedKeys[Index], PropertyID);
            RemoveAddedTopicEntry(PropertyID, EntryDateText);
          end;
        end;
        for Index := 0 to SavedKeys.Count - 1 do begin
          if SavedEntries.TryGetValue(SavedKeys[Index], Entry) then begin
            MergePushedEntryIntoPendingCurated(Entry, SelectedCuratedIDs);
            FPushedTopicEntries.AddOrSetValue(SavedKeys[Index], Entry.PropertyID);
          end;
        end;
        ClearPushedModifiedTopicEntries(NoteDate, SavedKeys);
        ClearSelectedCuratedChanges(SelectedCuratedIDs);
        ClearSelectedTableChanges(SelectedTableKeys);
        if FCurrentTopicPropertyID <> '' then begin
          DisplayCuratedTopic;
        end;
      end;
      psmCurrentNote: begin
        TextPushed := False;
        if (SelectedKeys.Count > 0) or (SavedKeys.Count > 0) or (SelectedCuratedIDs.Count > 0) then begin
          if not SyncPendingTopicEntriesToCurrentNote(SelectedKeys, SelectedCuratedIDs, SavedKeys, SavedEntries, ErrorText, ForceDiagnostic) then begin
            if ErrorText <> '' then begin
              MessageDlg(ErrorText, mtError, [mbOK], 0);
            end;
            Exit;
          end;
          TextPushed := True;
        end;
        if SelectedTableKeys.Count > 0 then begin
          if not frmNotes.SyncTopicTables(TableTopics, TableNames, TableHTML, ErrorText) then begin
            if TextPushed then begin
              ErrorText := 'The selected topic entries were inserted, but the tables were not synced.' + sLineBreak + sLineBreak + ErrorText;
            end;
            MessageDlg(ErrorText, mtError, [mbOK], 0);
            Exit;
          end;
          ClearSelectedTableChanges(SelectedTableKeys);
        end;
        MessageDlg('The selected changes were synced to the current note.', mtInformation, [mbOK], 0);
      end;
    end;
  finally
    EntryLines.Free;
    TopicLines.Free;
    UncheckedRows.Free;
    SavedKeys.Free;
    SavedEntries.Free;
    TableHTML.Free;
    TableNames.Free;
    TableTopics.Free;
    SelectedTableKeys.Free;
    SelectedCuratedIDs.Free;
    SelectedKeys.Free;
    SelectedIndices.Free;
    Keys.Free;
    Previews.Free;
    Names.Free;
  end;
end;

procedure TfrmTopics.Loaded;
var
  SavedTopicsLeftOpenWidth: Integer;
  SavedTopicsLeftClosedWidth: Integer;
  SavedTopicsRightOpenWidth: Integer;
  SavedTopicsRightClosedWidth: Integer;
begin
  inherited;
  btnTopicsLeftHandle := TPngGlyphButton.Create(Self);
  btnTopicsLeftHandle.Name := 'btnTopicsLeftHandle';
  btnTopicsLeftHandle.Parent := Self;
  btnTopicsLeftHandle.Visible := False;
  btnTopicsLeftHandle.OnClick := btnTopicsLeftHandleClick;
  btnTopicsLeftHandle.OnMouseEnter := btnTopicsLeftHandleMouseEnter;
  btnTopicsLeftHandle.OnMouseLeave := btnTopicsLeftHandleMouseLeave;
  btnTopicsRightHandle := TPngGlyphButton.Create(Self);
  btnTopicsRightHandle.Name := 'btnTopicsRightHandle';
  btnTopicsRightHandle.Parent := Self;
  btnTopicsRightHandle.OnClick := btnTopicsRightHandleClick;
  btnTopicsLeftPin := TPngGlyphButton.Create(Self);
  btnTopicsLeftPin.Name := 'btnTopicsLeftPin';
  btnTopicsLeftPin.Parent := Self;
  btnTopicsLeftPin.OnClick := btnTopicsLeftPinClick;
  FTopicListModel := TStringList.Create;
  FTopicListModel.OwnsObjects := True;
  FTopicSubsetIDs := TStringList.Create;
  FTopicSubsetIDs.Sorted := True;
  FTopicSubsetIDs.Duplicates := dupIgnore;
  FTopicSubsetActive := False;
  btnShowAllTopics := TButton.Create(Self);
  btnShowAllTopics.Parent := pnlLeftBot;
  btnShowAllTopics.SetBounds(160, 40, 75, 23);
  btnShowAllTopics.Caption := 'Show all';
  btnShowAllTopics.Visible := False;
  btnShowAllTopics.OnClick := ShowAllTopics;
  FTopicChanges := TTopicChanges.Create([doOwnsValues]);
  FCurrentTopicEntries := TStringList.Create;
  FTopicDataTables := TObjectList<TTopicDataTable>.Create(True);
  FPendingTopicTables := TObjectDictionary<string, TTopicDataTable>.Create([doOwnsValues]);
  FPendingTopicEntries := TObjectDictionary<string, TTopicEntryPushData>.Create([doOwnsValues]);
  FModifiedTopicEntries := TObjectDictionary<string, TTopicEntryPushData>.Create([doOwnsValues]);
  FPendingTopicNoteChanges := TDictionary<string, TPendingTopicNoteChanges>.Create;
  FCuratedEdits := TDictionary<string, string>.Create;
  FCuratedMergedEntries := TDictionary<string, string>.Create;
  FPendingCuratedEdits := TDictionary<string, string>.Create;
  FPushedTopicEntries := TDictionary<string, string>.Create;
  FNextPendingTopicEntrySequence := 0;
  FPushSyncMode := psmNewNote;
  FTopicSortKeys := TList<TTopicSortKey>.Create;
  InitializeTopicListColumns;
  FTopicListPopupMenu := TPopupMenu.Create(Self);
  FTopicListPopupMenu.OnPopup := TopicListPopupMenuPopup;
  FShowOnlySelectedMenuItem := TMenuItem.Create(FTopicListPopupMenu);
  FShowOnlySelectedMenuItem.Caption := 'Show only selected';
  FShowOnlySelectedMenuItem.OnClick := ShowOnlySelectedTopics;
  FTopicListPopupMenu.Items.Add(FShowOnlySelectedMenuItem);
  FRenameTopicMenuItem := TMenuItem.Create(FTopicListPopupMenu);
  FRenameTopicMenuItem.Caption := 'Rename topic';
  FRenameTopicMenuItem.OnClick := RenameTopicMenuItemClick;
  FTopicListPopupMenu.Items.Add(FRenameTopicMenuItem);
  FDeleteTopicMenuItem := TMenuItem.Create(FTopicListPopupMenu);
  FDeleteTopicMenuItem.Caption := 'Delete topic';
  FDeleteTopicMenuItem.OnClick := DeleteTopicMenuItemClick;
  FTopicListPopupMenu.Items.Add(FDeleteTopicMenuItem);
  FHideTopicsMenuItem := TMenuItem.Create(FTopicListPopupMenu);
  FHideTopicsMenuItem.OnClick := HideTopicsMenuItemClick;
  FTopicListPopupMenu.Items.Add(FHideTopicsMenuItem);
  FIndividualTopicsMenuItem := TMenuItem.Create(FTopicListPopupMenu);
  FIndividualTopicsMenuItem.Caption := 'Show topics individually';
  FIndividualTopicsMenuItem.OnClick := ToggleIndividualTopics;
  FTopicListPopupMenu.Items.Add(FIndividualTopicsMenuItem);
  FMergeTopicsMenuItem := TMenuItem.Create(FTopicListPopupMenu);
  FMergeTopicsMenuItem.Caption := 'Link Topics';
  FMergeTopicsMenuItem.OnClick := MergeTopicsMenuItemClick;
  FTopicListPopupMenu.Items.Add(FMergeTopicsMenuItem);
  timTopicFilter := TTimer.Create(Self);
  timTopicFilter.Interval := TOPIC_FILTER_DELAY_MS;
  timTopicFilter.OnTimer := timTopicFilterTimer;
  edtFilter.OnChange := edtFilterChange;
  btnClearFilter.OnClick := btnClearFilterClick;
  btnClearFilter.Enabled := edtFilter.Text <> '';
  cbShowHidden.Checked := uTMGOptions.ReadBool(TOPICS_SHOW_HIDDEN_KEY, False);
  cbShowHidden.OnClick := cbShowHiddenClick;
  lvTopics.MultiSelect := True;
  FTopicsLeftOpenWidth := uTMGOptions.ReadInteger(TOPICS_LEFT_OPEN_SIZE_KEY, pnlTopicsLeft.Width);
  FTopicsLeftClosedWidth := uTMGOptions.ReadInteger(TOPICS_LEFT_CLOSED_SIZE_KEY, splTopicsLeft.MinSize);
  SavedTopicsLeftOpenWidth := FTopicsLeftOpenWidth;
  SavedTopicsLeftClosedWidth := FTopicsLeftClosedWidth;
  NormalizeTopicsLeftPaneWidths;
  FTopicsLeftOpen := False;
  pnlTopicsLeft.Width := FTopicsLeftClosedWidth;
  FTopicsRightOpenWidth := uTMGOptions.ReadInteger(TOPICS_RIGHT_OPEN_SIZE_KEY, pnlTopicsRight.Width);
  FTopicsRightClosedWidth := uTMGOptions.ReadInteger(TOPICS_RIGHT_CLOSED_SIZE_KEY, splTopicsRight.MinSize);
  SavedTopicsRightOpenWidth := FTopicsRightOpenWidth;
  SavedTopicsRightClosedWidth := FTopicsRightClosedWidth;
  NormalizeTopicsRightPaneWidths;
  pnlTopicsRight.Constraints.MinWidth := FTopicsRightClosedWidth;
  FTopicsRightOpen := uTMGOptions.ReadBool(TOPICS_RIGHT_OPEN_KEY, True);
  if FTopicsRightOpen then begin
    pnlTopicsRight.Width := FTopicsRightOpenWidth;
  end else begin
    pnlTopicsRight.Width := FTopicsRightClosedWidth;
  end;
  FCuratedPaneOpen := True;
  FCuratedPaneButtonHovered := False;
  UpdateCenterPanelConstraints;
  pnlCenterTop.Height := uTMGOptions.ReadInteger(TOPICS_CENTER_TOP_HEIGHT_KEY, pnlCenterTop.Height);
  UpdateCenterPanelConstraints;
  FCuratedPaneTopHeight := pnlCenterTop.Height;
  FCuratedPaneOpen := uTMGOptions.ReadBool(TOPICS_CENTER_MIDDLE_OPEN_KEY, True);
  UpdateCenterPanelConstraints;
  Splitter1.OnMoved := Splitter1Moved;
  Splitter2.OnMoved := Splitter2Moved;
  lblLastCuratedTopic.Width := pnlCenterMiddleBanner.ClientWidth - 200;
  lblEditCurated := TLabel.Create(Self);
  lblEditCurated.Parent := pnlCenterMiddleBanner;
  lblEditCurated.Caption := 'Edit';
  lblEditCurated.Font.Color := clBlue;
  lblEditCurated.Font.Style := [fsUnderline];
  lblEditCurated.Cursor := crHandPoint;
  lblEditCurated.Left := pnlCenterMiddleBanner.ClientWidth - 160;
  lblEditCurated.Top := 6;
  lblEditCurated.Anchors := [akTop, akRight];
  lblEditCurated.OnClick := EditCuratedClick;
  lblEditCuratedByDates := TLabel.Create(Self);
  lblEditCuratedByDates.Parent := pnlCenterMiddleBanner;
  lblEditCuratedByDates.Caption := 'Edit By Dates';
  lblEditCuratedByDates.Font.Color := clBlue;
  lblEditCuratedByDates.Font.Style := [fsUnderline];
  lblEditCuratedByDates.Cursor := crHandPoint;
  lblEditCuratedByDates.Left := pnlCenterMiddleBanner.ClientWidth - 125;
  lblEditCuratedByDates.Top := 6;
  lblEditCuratedByDates.Anchors := [akTop, akRight];
  lblEditCuratedByDates.OnClick := EditCuratedByDatesClick;
  btnOpenCloseCurated.OnClick := btnOpenCloseCuratedClick;
  btnOpenCloseCurated.OnMouseEnter := btnOpenCloseCuratedMouseEnter;
  btnOpenCloseCurated.OnMouseLeave := btnOpenCloseCuratedMouseLeave;
  UpdateOpenCloseCuratedGlyph;
  timTopicsLeftCollapse.Interval := TOPICS_LEFT_COLLAPSE_DELAY_MS;
  timTopicsLeftAnimate.Interval := TOPICS_PANE_ANIMATION_TIMESLICE_MS;
  timTopicsRightAnimate.Interval := TOPICS_PANE_ANIMATION_TIMESLICE_MS;
  timSaveTopicChanges.Interval := TOPIC_SAVE_DELAY_MS;
  TControlCracker(splTopicsLeft).OnMouseEnter := splTopicsLeftMouseEnter;
  TControlCracker(splTopicsLeft).OnMouseLeave := splTopicsLeftMouseLeave;
  TControlCracker(lvTopics).OnMouseEnter := pnlTopicsLeftMouseEnter;
  TControlCracker(lvTopics).OnMouseLeave := pnlTopicsLeftMouseLeave;
  ConfigureTopicsElsewhereMouseDown(pnlTopicsCenter);
  ConfigureTopicsElsewhereMouseDown(pnlTopicsRight);
  lvTopics.OnClick := lvTopicsClick;
  btnPrev.OnClick := TopicNavigationClick;
  btnNext.OnClick := TopicNavigationClick;
  FTopicsListViewWindowProc := lvTopics.WindowProc;
  lvTopics.WindowProc := lvTopicsWindowProc;
  lvTopics.OnColumnClick := lvTopicsColumnClick;
  lvTopics.OnCompare := lvTopicsCompare;
  lvTopics.OnCustomDrawItem := lvTopicsCustomDrawItem;
  lvTopics.OnAdvancedCustomDrawItem := lvTopicsAdvancedCustomDrawItem;
  lvTopics.OnCustomDrawSubItem := lvTopicsCustomDrawSubItem;
  UpdateTopicListColors;
  RestoreTopicListLayout;
  UpdateTopicListSortIndicators;
  wbDisplayPrior.OnBeforeNavigate2 := wbDisplayPriorBeforeNavigate2;
  wbDisplayPrior.OnDocumentComplete := wbDisplayPriorDocumentComplete;
  wbTopicData.OnBeforeNavigate2 := wbTopicDataBeforeNavigate2;
  wbTopicData.OnDocumentComplete := wbTopicDataDocumentComplete;
  WBLoadHTML(wbShowCurated, '<html><body></body></html>');
  WBLoadHTML(wbTopicData, '<html><body></body></html>');
  UpdateTopicsLeftHandleGlyph;
  UpdateTopicsRightHandleGlyph;
  UpdateTopicsLeftPinGlyph;
  UpdateTopicsRightColors;
  WBLoadHTML(wbEnterNew, '<html><body></body></html>');
  SetTopicEditorEditable(False);
  UpdatePushSyncButton;
  btnAddAssocTable.Enabled := False;
  btnNewTopic.Enabled := Patient.DFN <> '';
  PositionTopicsLeftHandle;
  PositionTopicsRightHandle;
  FTopicsLoaded := True;
  if (FTopicsLeftOpenWidth <> SavedTopicsLeftOpenWidth) or (FTopicsLeftClosedWidth <> SavedTopicsLeftClosedWidth) then begin
    uTMGOptions.WriteInteger(TOPICS_LEFT_OPEN_SIZE_KEY, FTopicsLeftOpenWidth);
    uTMGOptions.WriteInteger(TOPICS_LEFT_CLOSED_SIZE_KEY, FTopicsLeftClosedWidth);
  end;
  if (FTopicsRightOpenWidth <> SavedTopicsRightOpenWidth) or (FTopicsRightClosedWidth <> SavedTopicsRightClosedWidth) then begin
    uTMGOptions.WriteInteger(TOPICS_RIGHT_OPEN_SIZE_KEY, FTopicsRightOpenWidth);
    uTMGOptions.WriteInteger(TOPICS_RIGHT_CLOSED_SIZE_KEY, FTopicsRightClosedWidth);
  end;
  Resize;
end;

procedure TfrmTopics.Resize;
begin
  inherited;
  if (not FTopicsLoaded) or (csDestroying in ComponentState) then begin
    Exit;
  end;
  UpdateCenterPanelConstraints;
  PositionTopicsLeftHandle;
  PositionTopicsRightHandle;
  PositionTopicsLeftPin;
end;

procedure TfrmTopics.WMNotify(var Message: TWMNotify);
begin
  inherited;
  if (Message.NMHdr <> nil) and (Message.NMHdr^.hwndFrom = lvTopics.Handle) and (Message.NMHdr^.code = -121) then begin
    if cbShowHidden.Checked then begin
      FTopicHiddenColumnWidth := lvTopics.Columns[TOPIC_HIDDEN_COLUMN].Width;
    end;
    SaveTopicListLayout;
  end;
end;

destructor TfrmTopics.Destroy;
begin
  if Assigned(lvTopics) then begin
    if Assigned(FTopicsListViewWindowProc) then begin
      lvTopics.WindowProc := FTopicsListViewWindowProc;
    end;
    ClearTopicList;
  end;
  if Assigned(timSaveTopicChanges) then begin
    timSaveTopicChanges.Enabled := False;
  end;
  FTopicListModel.Free;
  FTopicSubsetIDs.Free;
  FTopicChanges.Free;
  FCurrentTopicEntries.Free;
  FTopicDataTables.Free;
  FPendingTopicTables.Free;
  FPendingTopicEntries.Free;
  FModifiedTopicEntries.Free;
  FPendingTopicNoteChanges.Free;
  FCuratedEdits.Free;
  FCuratedMergedEntries.Free;
  FPendingCuratedEdits.Free;
  FPushedTopicEntries.Free;
  FTopicSortKeys.Free;
  inherited;
end;

function TfrmTopics.AllowContextChange(var WhyNot: string): Boolean;
begin
  Result := inherited AllowContextChange(WhyNot);
  if not Result then begin
    Exit;
  end;
  if TopicEditorActive then begin
    Result := MessageDlg('Topic text is being edited.' + sLineBreak + sLineBreak +
      'Discard its changes and change patients?', mtConfirmation, [mbYes, mbNo], 0) = mrYes;
    if not Result then begin
      WhyNot := 'Topic text is being edited.';
    end;
  end;
end;

procedure TfrmTopics.ClearPtData;
begin
  inherited;
  timSaveTopicChanges.Enabled := False;
  if Assigned(timTopicFilter) then begin
    timTopicFilter.Enabled := False;
  end;
  edtFilter.Text := '';
  btnClearFilter.Enabled := False;
  ClearTopicList;
  FTopicListModel.Clear;
  FTopicSubsetIDs.Clear;
  FTopicSubsetActive := False;
  btnShowAllTopics.Visible := False;
  FTopicChanges.Clear;
  FCurrentTopicEntries.Clear;
  FTopicDataTables.Clear;
  FPendingTopicTables.Clear;
  FPendingTopicEntries.Clear;
  FModifiedTopicEntries.Clear;
  FPendingTopicNoteChanges.Clear;
  FCuratedCurrentHTML := '';
  FPushedTopicEntries.Clear;
  FNextPendingTopicEntrySequence := 0;
  FCurrentTopicName := '';
  FCurrentTopicPropertyID := '';
  FPendingTopicHTML := '';
  FPendingTopicEntryID := '';
  ClearTopicEntryEditor;
  btnAddAssocTable.Enabled := False;
  wbDisplayPrior.Navigate('about:blank');
  wbShowCurated.Navigate('about:blank');
  DisplayTopicDataHTML;
  UpdatePushSyncButton;
end;

procedure TfrmTopics.ClearTopicList;
begin
  lvTopics.Items.Clear;
end;

procedure TfrmTopics.ClearTopicEntryEditor;
var
  WebDocument: IHTMLDocument2;
begin
  FEditingTopicEntryFMDate := '';
  FEditingCurated := False;
  lblEditCurated.Enabled := True;
  lblEditCuratedByDates.Enabled := True;
  FNewTopicEntry := False;
  btnCancel.Enabled := False;
  btnSave.Enabled := False;
  btnNewFMDTEntry.Enabled := FCurrentTopicPropertyID <> '';
  btnNewTopic.Enabled := Patient.DFN <> '';
  SetTopicEditorEditable(False);
  UpdatePushSyncButton;
  if not Assigned(wbEnterNew.Document) then begin
    Exit;
  end;
  WebDocument := wbEnterNew.Document as IHTMLDocument2;
  if (WebDocument <> nil) and (WebDocument.body <> nil) then begin
    WebDocument.body.innerHTML := '';
  end;
end;

procedure TfrmTopics.RebuildTopicList;
var
  CurrentTopicItem: TListItem;
  Index: Integer;
  ListItem: TListItem;
  SelectedPropertyIDs: TStringList;
  TopicData: TTopicListItemData;
  KeepCurrent: Boolean;
begin
  SelectedPropertyIDs := TStringList.Create;
  try
    for Index := 0 to lvTopics.Items.Count - 1 do begin
      if lvTopics.Items[Index].Selected and (lvTopics.Items[Index].Data <> nil) then begin
        SelectedPropertyIDs.Add(TTopicListItemData(lvTopics.Items[Index].Data).PropertyID);
      end;
    end;
    CurrentTopicItem := nil;
    lvTopics.Items.BeginUpdate;
    try
      ClearTopicList;
      for Index := 0 to FTopicListModel.Count - 1 do begin
        TopicData := TTopicListItemData(FTopicListModel.Objects[Index]);
        KeepCurrent := TopicEditorActive and (TopicData.PropertyID = FCurrentTopicPropertyID);
        if not KeepCurrent and FTopicSubsetActive and (FTopicSubsetIDs.IndexOf(TopicData.PropertyID) < 0) then begin
          Continue;
        end;
        TopicData.Hidden := NormalizeTopicHidden(TopicData.Hidden);
        if not KeepCurrent and (not cbShowHidden.Checked) and (TopicData.Hidden = 'YES') then begin
          Continue;
        end;
        if not KeepCurrent and not TopicMatchesUserDataFilter(TopicData.UserData) then begin
          Continue;
        end;
        ListItem := lvTopics.Items.Add;
        ListItem.Data := TopicData;
        ListItem.Caption := TopicListCaption(TopicData);
        if TopicData.LastUsedFMDate > 0 then begin
          ListItem.SubItems.Add(FormatFMDateTime('mm/dd/yy', TopicData.LastUsedFMDate))
        end else begin
          ListItem.SubItems.Add('');
        end;
        ListItem.SubItems.Add(TopicData.UserData);
        ListItem.SubItems.Add(TopicData.Hidden);
        ListItem.Selected := SelectedPropertyIDs.IndexOf(TopicData.PropertyID) >= 0;
        if TopicData.PropertyID = FCurrentTopicPropertyID then begin
          CurrentTopicItem := ListItem;
        end;
      end;
      lvTopics.CustomSort(nil, 0);
      if CurrentTopicItem <> nil then begin
        CurrentTopicItem.Selected := True;
        CurrentTopicItem.Focused := True;
      end;
    finally
      lvTopics.Items.EndUpdate;
    end;
    if (FCurrentTopicPropertyID <> '') and (CurrentTopicItem = nil) then begin
      FCurrentTopicEntries.Clear;
      FTopicDataTables.Clear;
      FCurrentTopicName := '';
      FCurrentTopicPropertyID := '';
      FPendingTopicHTML := '';
      FPendingTopicEntryID := '';
      wbDisplayPrior.Navigate('about:blank');
      wbShowCurated.Navigate('about:blank');
      btnAddAssocTable.Enabled := False;
      DisplayTopicDataHTML;
    end;
  finally
    SelectedPropertyIDs.Free;
  end;
end;

procedure TfrmTopics.ShowOnlySelectedTopics(Sender: TObject);
var
  Index: Integer;
  SelectedIDs: TStringList;
  TopicData: TTopicListItemData;
begin
  SelectedIDs := TStringList.Create;
  try
    SelectedIDs.Sorted := True;
    SelectedIDs.Duplicates := dupIgnore;
    for Index := 0 to lvTopics.Items.Count - 1 do begin
      if lvTopics.Items[Index].Selected and (lvTopics.Items[Index].Data <> nil) then begin
        TopicData := TTopicListItemData(lvTopics.Items[Index].Data);
        SelectedIDs.Add(TopicData.PropertyID);
      end;
    end;
    if SelectedIDs.Count = 0 then begin
      Exit;
    end;
    if (FCurrentTopicPropertyID <> '') and
       (SelectedIDs.IndexOf(FCurrentTopicPropertyID) < 0) and
       TopicEditorActive then begin
      if MessageDlg('Discard the current editor changes?', mtConfirmation,
        [mbYes, mbNo], 0) <> mrYes then begin
        Exit;
      end;
      ClearTopicEntryEditor;
    end;
    FTopicSubsetIDs.Assign(SelectedIDs);
    FTopicSubsetActive := True;
    btnShowAllTopics.Visible := True;
    RebuildTopicList;
    if (FCurrentTopicPropertyID = '') and (lvTopics.Items.Count > 0) then begin
      for Index := 0 to lvTopics.Items.Count - 1 do begin
        lvTopics.Items[Index].Selected := False;
      end;
      lvTopics.Items[0].Selected := True;
      lvTopics.Items[0].Focused := True;
      lvTopicsClick(lvTopics);
    end;
  finally
    SelectedIDs.Free;
  end;
end;

procedure TfrmTopics.ShowAllTopics(Sender: TObject);
begin
  FTopicSubsetActive := False;
  FTopicSubsetIDs.Clear;
  btnShowAllTopics.Visible := False;
  RebuildTopicList;
end;

procedure TfrmTopics.RestoreTopicListLayout;
var
  ColumnIndex: Integer;
  SortKey: TTopicSortKey;
  SortKeyText: string;
  SortKeyValues: TStringList;
  ValueIndex: Integer;
begin
  for ColumnIndex := 0 to lvTopics.Columns.Count - 1 do begin
    if ColumnIndex = TOPIC_HIDDEN_COLUMN then begin
      FTopicHiddenColumnWidth := uTMGOptions.ReadInteger(TOPICS_LIST_COLUMN_WIDTH_KEY_PREFIX + IntToStr(ColumnIndex), lvTopics.Columns[ColumnIndex].Width);
      lvTopics.Columns[ColumnIndex].Width := FTopicHiddenColumnWidth;
    end else begin
      lvTopics.Columns[ColumnIndex].Width := uTMGOptions.ReadInteger(TOPICS_LIST_COLUMN_WIDTH_KEY_PREFIX + IntToStr(ColumnIndex), lvTopics.Columns[ColumnIndex].Width);
    end;
  end;
  FTopicSortKeys.Clear;
  SortKeyValues := TStringList.Create;
  try
    SortKeyValues.StrictDelimiter := True;
    SortKeyValues.Delimiter := ';';
    SortKeyText := uTMGOptions.ReadString(TOPICS_LIST_SORT_KEY, '');
    if SortKeyText <> '' then begin
      SortKeyValues.DelimitedText := SortKeyText;
    end;
    for ValueIndex := 0 to SortKeyValues.Count - 1 do begin
      SortKey.ColumnIndex := StrToIntDef(Piece(SortKeyValues[ValueIndex], ',', 1), -1);
      SortKey.Ascending := SameText(Piece(SortKeyValues[ValueIndex], ',', 2), 'A');
      if (SortKey.ColumnIndex >= 0) and (SortKey.ColumnIndex < lvTopics.Columns.Count) and (FindTopicSortKey(SortKey.ColumnIndex) < 0) then begin
        FTopicSortKeys.Add(SortKey);
      end;
    end;
  finally
    SortKeyValues.Free;
  end;
  if FTopicSortKeys.Count = 0 then begin
    SortKey.ColumnIndex := 0;
    SortKey.Ascending := True;
    FTopicSortKeys.Add(SortKey);
  end;
  UpdateTopicListHiddenColumn;
end;

procedure TfrmTopics.SaveTopicListLayout;
var
  ColumnIndex: Integer;
  SortKey: TTopicSortKey;
  SortKeyIndex: Integer;
  SortKeyValues: TStringList;
begin
  if not FTopicsLoaded then begin
    Exit;
  end;
  for ColumnIndex := 0 to lvTopics.Columns.Count - 1 do begin
    if ColumnIndex = TOPIC_HIDDEN_COLUMN then begin
      uTMGOptions.WriteInteger(TOPICS_LIST_COLUMN_WIDTH_KEY_PREFIX + IntToStr(ColumnIndex), FTopicHiddenColumnWidth)
    end else begin
      uTMGOptions.WriteInteger(TOPICS_LIST_COLUMN_WIDTH_KEY_PREFIX + IntToStr(ColumnIndex), lvTopics.Columns[ColumnIndex].Width);
    end;
  end;
  SortKeyValues := TStringList.Create;
  try
    SortKeyValues.StrictDelimiter := True;
    SortKeyValues.Delimiter := ';';
    for SortKeyIndex := 0 to FTopicSortKeys.Count - 1 do begin
      SortKey := FTopicSortKeys[SortKeyIndex];
      if SortKey.Ascending then begin
        SortKeyValues.Add(IntToStr(SortKey.ColumnIndex) + ',A')
      end else begin
        SortKeyValues.Add(IntToStr(SortKey.ColumnIndex) + ',D');
      end;
    end;
    uTMGOptions.WriteString(TOPICS_LIST_SORT_KEY, SortKeyValues.DelimitedText);
  finally
    SortKeyValues.Free;
  end;
end;

function TfrmTopics.TopicMatchesUserDataFilter(const UserData: string): Boolean;
var
  FilterWords: TStringList;
  Index: Integer;
  UpperUserData: string;
begin
  Result := True;
  if Trim(edtFilter.Text) = '' then begin
    Exit;
  end;
  FilterWords := TStringList.Create;
  try
    ExtractStrings([' '], [], PChar(edtFilter.Text), FilterWords);
    UpperUserData := UpperCase(UserData);
    for Index := 0 to FilterWords.Count - 1 do begin
      if Pos(UpperCase(FilterWords[Index]), UpperUserData) = 0 then begin
        Result := False;
        Exit;
      end;
    end;
  finally
    FilterWords.Free;
  end;
end;

procedure TfrmTopics.DisplayPage;
begin
  inherited DisplayPage;
  UpdatePushSyncButton;
  if InitPatient then begin
    RefreshTopicList;
  end;
end;

function TfrmTopics.HasPushedTopicEntries(const PropertyID: string): Boolean;
var
  Pair: TPair<string, string>;
begin
  Result := False;
  for Pair in FPushedTopicEntries do begin
    if Pair.Value = PropertyID then begin
      Result := True;
      Exit;
    end;
  end;
end;

function TfrmTopics.TopicListCaption(TopicData: TTopicListItemData): string;
begin
  Result := TopicData.TopicName;
  if (TopicData.PendingNoteChanges <> []) or HasPushedTopicEntries(TopicData.PropertyID) then begin
    Result := TOPIC_PENDING_SYNC_GLYPH + ' ' + Result;
  end;
end;

procedure TfrmTopics.InitializeTopicListColumns;
var
  Column: TListColumn;
begin
  lvTopics.ViewStyle := vsReport;
  if lvTopics.Columns.Count > 0 then begin
    Exit;
  end;

  Column := lvTopics.Columns.Add;
  Column.Caption := 'Topic';
  Column.Width := 130;
  Column := lvTopics.Columns.Add;
  Column.Caption := 'Last Used';
  Column.Width := 65;
  Column := lvTopics.Columns.Add;
  Column.Caption := 'User Data';
  Column.Width := 90;
  Column := lvTopics.Columns.Add;
  Column.Caption := 'Hidden';
  Column.Width := TOPIC_HIDDEN_COLUMN_WIDTH;
end;

procedure TfrmTopics.cbShowHiddenClick(Sender: TObject);
begin
  uTMGOptions.WriteBool(TOPICS_SHOW_HIDDEN_KEY, cbShowHidden.Checked);
  UpdateTopicListHiddenColumn;
  SaveTopicListLayout;
  RebuildTopicList;
end;

procedure TfrmTopics.btnClearFilterClick(Sender: TObject);
begin
  edtFilter.Text := '';
  edtFilter.SetFocus;
end;

procedure TfrmTopics.edtFilterChange(Sender: TObject);
begin
  btnClearFilter.Enabled := edtFilter.Text <> '';
  timTopicFilter.Enabled := False;
  timTopicFilter.Enabled := True;
end;

procedure TfrmTopics.timTopicFilterTimer(Sender: TObject);
begin
  timTopicFilter.Enabled := False;
  RebuildTopicList;
end;

procedure TfrmTopics.EditTopicUserData(ListItem: TListItem);
var
  ApplyToSelection: Boolean;
  CurrentUserData: string;
  HasChanged: Boolean;
  Index: Integer;
  NewUserData: string;
  SelectedCount: Integer;
  TopicData: TTopicListItemData;
  function FindModelTopicData(const PropertyID: string): TTopicListItemData;
  var
    ModelIndex: Integer;
  begin
    Result := nil;
    for ModelIndex := 0 to FTopicListModel.Count - 1 do begin
      if TTopicListItemData(FTopicListModel.Objects[ModelIndex]).PropertyID = PropertyID then begin
        Result := TTopicListItemData(FTopicListModel.Objects[ModelIndex]);
        Exit;
      end;
    end;
  end;
  procedure ApplyUserData(AListItem: TListItem);
  var
    ATopicData: TTopicListItemData;
    ModelTopicData: TTopicListItemData;
  begin
    if AListItem.Data = nil then begin
      Exit;
    end;
    ATopicData := TTopicListItemData(AListItem.Data);
    ModelTopicData := FindModelTopicData(ATopicData.PropertyID);
    if ModelTopicData <> nil then begin
      ATopicData := ModelTopicData;
    end;
    if ATopicData.UserData = NewUserData then begin
      Exit;
    end;
    ATopicData.UserData := NewUserData;
    AListItem.Data := ATopicData;
    while AListItem.SubItems.Count <= TOPIC_USER_DATA_SUBITEM do begin
      AListItem.SubItems.Add('');
    end;
    AListItem.SubItems[TOPIC_USER_DATA_SUBITEM] := ATopicData.UserData;
    QueueTopicChange(ATopicData, False, True);
    HasChanged := True;
  end;
begin
  if (ListItem = nil) or (ListItem.Data = nil) then begin
    Exit;
  end;
  SelectedCount := 0;
  for Index := 0 to lvTopics.Items.Count - 1 do begin
    if lvTopics.Items[Index].Selected then begin
      Inc(SelectedCount);
    end;
  end;
  ApplyToSelection := ListItem.Selected and (SelectedCount > 1);
  TopicData := FindModelTopicData(TTopicListItemData(ListItem.Data).PropertyID);
  if TopicData = nil then begin
    TopicData := TTopicListItemData(ListItem.Data);
  end;
  CurrentUserData := TopicData.UserData;
  if ApplyToSelection then begin
    for Index := 0 to lvTopics.Items.Count - 1 do begin
      if lvTopics.Items[Index].Selected and (lvTopics.Items[Index].Data <> nil) then begin
        TopicData := TTopicListItemData(lvTopics.Items[Index].Data);
        if TopicData.UserData <> CurrentUserData then begin
          MessageDlg('Selected topics have mixed User Data values and cannot be edited together.', mtInformation, [mbOK], 0);
          Exit;
        end;
      end;
    end;
  end;
  NewUserData := CurrentUserData;
  if not InputQuery('Edit Topic User Data', 'User Data:', NewUserData) then begin
    Exit;
  end;
  if Length(NewUserData) > 64 then begin
    MessageDlg('User Data is limited to 64 characters.', mtInformation, [mbOK], 0);
    Exit;
  end;
  HasChanged := False;
  lvTopics.Items.BeginUpdate;
  try
    if ApplyToSelection then begin
      for Index := 0 to lvTopics.Items.Count - 1 do begin
        if lvTopics.Items[Index].Selected then begin
          ApplyUserData(lvTopics.Items[Index]);
        end;
      end;
    end else begin
      ApplyUserData(ListItem);
    end;
  finally
    lvTopics.Items.EndUpdate;
  end;
  if HasChanged then begin
    RebuildTopicList;
  end;
end;

procedure TfrmTopics.HideTopicsMenuItemClick(Sender: TObject);
var
  Index: Integer;
  ListItem: TListItem;
  TopicData: TTopicListItemData;
begin
  lvTopics.Items.BeginUpdate;
  try
    for Index := 0 to lvTopics.Items.Count - 1 do begin
      ListItem := lvTopics.Items[Index];
      if not ListItem.Selected or (ListItem.Data = nil) then begin
        Continue;
      end;
      TopicData := TTopicListItemData(ListItem.Data);
      TopicData.Hidden := NormalizeTopicHidden(TopicData.Hidden);
      if TopicData.Hidden <> 'YES' then begin
        ToggleTopicHidden(ListItem);
      end;
    end;
  finally
    lvTopics.Items.EndUpdate;
  end;
  RebuildTopicList;
end;

procedure TfrmTopics.MergeTopicsMenuItemClick(Sender: TObject);
begin
  MergeSelectedTopics;
end;

procedure TfrmTopics.RenameTopicMenuItemClick(Sender: TObject);
begin
  RenameSelectedTopic;
end;

procedure TfrmTopics.DeleteTopicMenuItemClick(Sender: TObject);
begin
  DeleteSelectedTopic;
end;

procedure TfrmTopics.DeleteSelectedTopic;
var
  ListItem: TListItem;
  Status: string;
  TopicData: TTopicListItemData;
begin
  ListItem := lvTopics.Selected;
  if (ListItem = nil) or (ListItem.Data = nil) then begin
    Exit;
  end;
  TopicData := TTopicListItemData(ListItem.Data);
  if MessageDlg('Delete topic ''' + TopicData.TopicName + '''?' + sLineBreak + sLineBreak +
    'This cannot be undone!', mtWarning, [mbYes, mbNo], 0) <> mrYes then begin
    Exit;
  end;
  Status := DeleteTopic(TopicData.PropertyID);
  if Piece(Status, '^', 1) <> '1' then begin
    MessageDlg('The topic could not be deleted.' + sLineBreak + Piece(Status, '^', 2), mtError, [mbOK], 0);
    Exit;
  end;
  FTopicChanges.Remove(TopicData.PropertyID);
  FCuratedEdits.Remove(Patient.DFN + '^' + TopicData.PropertyID);
  FCuratedMergedEntries.Remove(Patient.DFN + '^' + TopicData.PropertyID);
  FPendingCuratedEdits.Remove(Patient.DFN + '^' + TopicData.PropertyID);
  FPushedTopicEntries.Remove('CURATED:' + TopicData.PropertyID);
  FPendingTopicNoteChanges.Remove(TopicData.PropertyID);
  if FTopicChanges.Count = 0 then begin
    timSaveTopicChanges.Enabled := False;
  end;
  RefreshTopicList;
end;

procedure TfrmTopics.RenameSelectedTopic;
var
  Index: Integer;
  ListItem: TListItem;
  NewTopicName: string;
  Status: string;
  TopicData: TTopicListItemData;
begin
  ListItem := lvTopics.Selected;
  if (ListItem = nil) or (ListItem.Data = nil) then begin
    Exit;
  end;
  TopicData := TTopicListItemData(ListItem.Data);
  NewTopicName := TopicData.TopicName;
  if not InputQuery('Rename Topic', 'Topic name:', NewTopicName) then begin
    Exit;
  end;
  NewTopicName := Trim(NewTopicName);
  if NewTopicName = '' then begin
    MessageDlg('A topic name is required.', mtInformation, [mbOK], 0);
    Exit;
  end;
  if Pos('^', NewTopicName) > 0 then begin
    MessageDlg('A topic name cannot contain ^.', mtInformation, [mbOK], 0);
    Exit;
  end;
  if Length(NewTopicName) > 180 then begin
    MessageDlg('A topic name is limited to 180 characters.', mtInformation, [mbOK], 0);
    Exit;
  end;
  if NewTopicName = TopicData.TopicName then begin
    Exit;
  end;
  Status := RenameTopic(TopicData.PropertyID, NewTopicName);
  if Piece(Status, '^', 1) <> '1' then begin
    MessageDlg('The topic could not be renamed.' + sLineBreak + Piece(Status, '^', 2), mtError, [mbOK], 0);
    Exit;
  end;
  TopicData.TopicName := NewTopicName;
  ListItem.Caption := NewTopicName;
  for Index := 0 to FTopicListModel.Count - 1 do begin
    if FTopicListModel.Objects[Index] = TopicData then begin
      FTopicListModel.Strings[Index] := NewTopicName;
      Break;
    end;
  end;
  if FCurrentTopicPropertyID = TopicData.PropertyID then begin
    FCurrentTopicName := NewTopicName;
    DisplayTopicHTML(BuildTopicHTML(FCurrentTopicEntries, FCurrentTopicName));
  end;
  RebuildTopicList;
end;

procedure TfrmTopics.MergeSelectedTopics;
var
  CancelButton: TButton;
  DestinationItem: TListItem;
  DestinationTopicData: TTopicListItemData;
  Dialog: TForm;
  Index: Integer;
  ListBox: TListBox;
  OKButton: TButton;
  PromptLabel: TLabel;
  SourcePropertyIDs: TStringList;
  Status: string;
  TopicData: TTopicListItemData;
begin
  if TopicEditorActive then begin
    if not SaveTopicEntry(True) then begin
      Exit;
    end;
  end;
  Dialog := TForm.Create(Self);
  try
    Dialog.BorderStyle := bsDialog;
    Dialog.Caption := 'Link Topics';
    Dialog.ClientHeight := 275;
    Dialog.ClientWidth := 420;
    Dialog.Position := poOwnerFormCenter;

    PromptLabel := TLabel.Create(Dialog);
    PromptLabel.Parent := Dialog;
    PromptLabel.AutoSize := False;
    PromptLabel.SetBounds(12, 12, 396, 38);
    PromptLabel.Caption := 'Select the destination topic. The other selected topics will link to it.';
    PromptLabel.WordWrap := True;

    ListBox := TListBox.Create(Dialog);
    ListBox.Parent := Dialog;
    ListBox.SetBounds(12, 58, 396, 165);
    ListBox.MultiSelect := False;
    for Index := 0 to lvTopics.Items.Count - 1 do begin
      if lvTopics.Items[Index].Selected and (lvTopics.Items[Index].Data <> nil) then begin
        TopicData := TTopicListItemData(lvTopics.Items[Index].Data);
        ListBox.Items.AddObject(TopicData.TopicName, lvTopics.Items[Index]);
      end;
    end;
    if ListBox.Items.Count < 2 then begin
      Exit;
    end;
    ListBox.ItemIndex := 0;

    OKButton := TButton.Create(Dialog);
    OKButton.Parent := Dialog;
    OKButton.Caption := 'OK';
    OKButton.Default := True;
    OKButton.ModalResult := mrOK;
    OKButton.SetBounds(236, 235, 80, 28);

    CancelButton := TButton.Create(Dialog);
    CancelButton.Parent := Dialog;
    CancelButton.Caption := 'Cancel';
    CancelButton.Cancel := True;
    CancelButton.ModalResult := mrCancel;
    CancelButton.SetBounds(328, 235, 80, 28);

    if Dialog.ShowModal <> mrOK then begin
      Exit;
    end;
    if ListBox.ItemIndex < 0 then begin
      Exit;
    end;
    DestinationItem := TListItem(ListBox.Items.Objects[ListBox.ItemIndex]);
    if DestinationItem.Data = nil then begin
      Exit;
    end;
    DestinationTopicData := TTopicListItemData(DestinationItem.Data);

    SourcePropertyIDs := TStringList.Create;
    try
      for Index := 0 to lvTopics.Items.Count - 1 do begin
        if lvTopics.Items[Index].Selected and (lvTopics.Items[Index] <> DestinationItem) and (lvTopics.Items[Index].Data <> nil) then begin
          TopicData := TTopicListItemData(lvTopics.Items[Index].Data);
          SourcePropertyIDs.Add(TopicData.PropertyID);
        end;
      end;
      if SourcePropertyIDs.Count = 0 then begin
        Exit;
      end;
      if MessageDlg(Format('Link %d topic(s) to ''%s''?',
        [SourcePropertyIDs.Count, DestinationTopicData.TopicName]), mtWarning, [mbOK, mbCancel], 0) <> mrOK then begin
        Exit;
      end;

      timSaveTopicChanges.Enabled := False;
      if FTopicChanges.Count > 0 then begin
        Status := SaveTopicChanges(FTopicChanges);
        if Piece(Status, '^', 1) <> '1' then begin
          MessageDlg('Pending topic changes could not be saved. The merge was not performed.' + sLineBreak + Piece(Status, '^', 2), mtError, [mbOK], 0);
          Exit;
        end;
        FTopicChanges.Clear;
      end;

      if SourcePropertyIDs.Count = 1 then begin
        Status := MergeTopics(SourcePropertyIDs[0], DestinationTopicData.PropertyID);
      end else begin
        Status := MergeTopics(SourcePropertyIDs, DestinationTopicData.PropertyID);
      end;
      if Piece(Status, '^', 1) = '1' then begin
        RefreshTopicList;
      end else begin
        MessageDlg('The topics could not be merged.' + sLineBreak + Piece(Status, '^', 2), mtError, [mbOK], 0);
      end;
    finally
      SourcePropertyIDs.Free;
    end;
  finally
    Dialog.Free;
  end;
end;

procedure TfrmTopics.ToggleIndividualTopics(Sender: TObject);
begin
  if TopicEditorActive then begin
    if not SaveTopicEntry(True) then begin
      Exit;
    end;
  end;
  FIndividualTopicsMenuItem.Checked := not FIndividualTopicsMenuItem.Checked;
  RefreshTopicList;
end;

procedure TfrmTopics.TopicListPopupMenuPopup(Sender: TObject);
var
  HasTopicToHide: Boolean;
  Index: Integer;
  SelectedCount: Integer;
  TopicData: TTopicListItemData;
begin
  HasTopicToHide := False;
  SelectedCount := 0;
  for Index := 0 to lvTopics.Items.Count - 1 do begin
    if lvTopics.Items[Index].Selected then begin
      Inc(SelectedCount);
      if lvTopics.Items[Index].Data <> nil then begin
        TopicData := TTopicListItemData(lvTopics.Items[Index].Data);
        TopicData.Hidden := NormalizeTopicHidden(TopicData.Hidden);
        if TopicData.Hidden <> 'YES' then begin
          HasTopicToHide := True;
        end;
      end;
    end;
  end;
  FShowOnlySelectedMenuItem.Enabled := SelectedCount > 0;
  if SelectedCount = 1 then begin
    FHideTopicsMenuItem.Caption := 'Hide topic'
  end else begin
    FHideTopicsMenuItem.Caption := 'Hide selected topics';
  end;
  FHideTopicsMenuItem.Enabled := HasTopicToHide;
  FHideTopicsMenuItem.Visible := not cbShowHidden.Checked;
  FRenameTopicMenuItem.Visible := SelectedCount = 1;
  FRenameTopicMenuItem.Enabled := SelectedCount = 1;
  FDeleteTopicMenuItem.Visible := SelectedCount = 1;
  FDeleteTopicMenuItem.Enabled := SelectedCount = 1;
  FMergeTopicsMenuItem.Visible := SelectedCount > 1;
  FMergeTopicsMenuItem.Enabled := SelectedCount > 1;
end;

procedure TfrmTopics.UpdateTopicListHiddenColumn;
begin
  if lvTopics.Columns.Count <= TOPIC_HIDDEN_COLUMN then begin
    Exit;
  end;
  if cbShowHidden.Checked then begin
    lvTopics.Columns[TOPIC_HIDDEN_COLUMN].Width := FTopicHiddenColumnWidth
  end else begin
    if lvTopics.Columns[TOPIC_HIDDEN_COLUMN].Width > 0 then begin
      FTopicHiddenColumnWidth := lvTopics.Columns[TOPIC_HIDDEN_COLUMN].Width;
    end;
    lvTopics.Columns[TOPIC_HIDDEN_COLUMN].Width := 0;
  end;
  if Assigned(FTopicListPopupMenu) then begin
    lvTopics.PopupMenu := FTopicListPopupMenu;
  end;
end;

procedure TfrmTopics.RefreshTopicList;
var
  TopicListData: TStringList;
  TopicData: TTopicListItemData;
  ListItem: TListItem;
  Index: Integer;
  Status: string;
begin
  ClearTopicList;
  FTopicListModel.Clear;
  FCurrentTopicEntries.Clear;
  FTopicDataTables.Clear;
  FCurrentTopicName := '';
  FCurrentTopicPropertyID := '';
  FPendingTopicHTML := '';
  FPendingTopicEntryID := '';
  ClearTopicEntryEditor;
  btnAddAssocTable.Enabled := False;
  wbDisplayPrior.Navigate('about:blank');
  wbShowCurated.Navigate('about:blank');
  DisplayTopicDataHTML;
  if Patient.DFN = '' then begin
    Exit;
  end;

  TopicListData := TStringList.Create;
  try
    Status := TopicList(TopicListData, 0, 9999999, FIndividualTopicsMenuItem.Checked);
    if Piece(Status, '^', 1) <> '1' then begin
      Exit;
    end;

    lvTopics.Items.BeginUpdate;
    try
      for Index := 0 to TopicListData.Count - 1 do begin
        TopicData := TTopicListItemData.Create;
        TopicData.PropertyID := Piece(TopicListData[Index], '^', 1);
        TopicData.LastUsedFMDate := MakeFMDateTime(Piece(TopicListData[Index], '^', 2));
        TopicData.TopicName := Piece(TopicListData[Index], '^', 3);
        TopicData.Hidden := NormalizeTopicHidden(Piece(TopicListData[Index], '^', 4));
        TopicData.UserData := Piece(TopicListData[Index], '^', 5);
        if not FPendingTopicNoteChanges.TryGetValue(TopicData.PropertyID, TopicData.PendingNoteChanges) then begin
          TopicData.PendingNoteChanges := [];
        end;
        if FPendingCuratedEdits.ContainsKey(Patient.DFN + '^' + TopicData.PropertyID) then begin
          Include(TopicData.PendingNoteChanges, ptncCurated);
          FPendingTopicNoteChanges.AddOrSetValue(TopicData.PropertyID, TopicData.PendingNoteChanges);
        end;
        FTopicListModel.AddObject(TopicData.TopicName, TopicData);
        ListItem := lvTopics.Items.Add;
        ListItem.Data := TopicData;
        ListItem.Caption := TopicListCaption(TopicData);
        if TopicData.LastUsedFMDate > 0 then begin
          ListItem.SubItems.Add(FormatFMDateTime('mm/dd/yy', TopicData.LastUsedFMDate))
        end else begin
          ListItem.SubItems.Add('');
        end;
        ListItem.SubItems.Add(TopicData.UserData);
        ListItem.SubItems.Add(TopicData.Hidden);
      end;
    finally
      lvTopics.Items.EndUpdate;
    end;
    lvTopics.CustomSort(nil, 0);
    RebuildTopicList;
    UpdatePushSyncButton;
    if lvTopics.Items.Count > 0 then begin
      lvTopics.Items[0].Selected := True;
      lvTopics.Items[0].Focused := True;
      lvTopicsClick(lvTopics);
    end;
  finally
    TopicListData.Free;
  end;
end;

function TfrmTopics.FindTopicSortKey(ColumnIndex: Integer): Integer;
var
  SortKeyIndex: Integer;
begin
  Result := -1;
  for SortKeyIndex := 0 to FTopicSortKeys.Count - 1 do begin
    if FTopicSortKeys[SortKeyIndex].ColumnIndex = ColumnIndex then begin
      Result := SortKeyIndex;
      Exit;
    end;
  end;
end;

function TfrmTopics.CompareTopicListItems(Item1, Item2: TListItem; ColumnIndex: Integer): Integer;
var
  TopicData1: TTopicListItemData;
  TopicData2: TTopicListItemData;
begin
  if ColumnIndex = 0 then begin
    TopicData1 := TTopicListItemData(Item1.Data);
    TopicData2 := TTopicListItemData(Item2.Data);
    Result := CompareText(TopicData1.TopicName, TopicData2.TopicName);
  end else begin
    if ColumnIndex = 1 then begin
      TopicData1 := TTopicListItemData(Item1.Data);
      TopicData2 := TTopicListItemData(Item2.Data);
      if TopicData1.LastUsedFMDate < TopicData2.LastUsedFMDate then begin
        Result := -1;
      end else begin
        if TopicData1.LastUsedFMDate > TopicData2.LastUsedFMDate then begin
          Result := 1;
        end else begin
          Result := 0;
        end;
      end;
    end else begin
      Result := CompareText(Item1.SubItems[ColumnIndex - 1], Item2.SubItems[ColumnIndex - 1]);
    end;
  end;
end;

procedure TfrmTopics.lvTopicsColumnClick(Sender: TObject; Column: TListColumn);
var
  SortKey: TTopicSortKey;
  SortKeyIndex: Integer;
begin
  SortKeyIndex := FindTopicSortKey(Column.Index);
  if GetKeyState(VK_CONTROL) < 0 then begin
    if SortKeyIndex >= 0 then begin
      SortKey := FTopicSortKeys[SortKeyIndex];
      SortKey.Ascending := not SortKey.Ascending;
      FTopicSortKeys[SortKeyIndex] := SortKey;
    end else begin
      SortKey.ColumnIndex := Column.Index;
      SortKey.Ascending := True;
      FTopicSortKeys.Add(SortKey);
    end;
  end else begin
    if (SortKeyIndex = 0) and (FTopicSortKeys.Count = 1) then begin
      SortKey := FTopicSortKeys[0];
      SortKey.Ascending := not SortKey.Ascending;
      FTopicSortKeys[0] := SortKey;
    end else begin
      FTopicSortKeys.Clear;
      SortKey.ColumnIndex := Column.Index;
      SortKey.Ascending := True;
      FTopicSortKeys.Add(SortKey);
    end;
  end;
  lvTopics.CustomSort(nil, 0);
  UpdateTopicListSortIndicators;
  SaveTopicListLayout;
end;

procedure TfrmTopics.lvTopicsCustomDrawItem(Sender: TCustomListView; Item: TListItem; State: TCustomDrawState; var DefaultDraw: Boolean);
begin
  if cdsSelected in State then begin
    Sender.Canvas.Brush.Color := RGB(214, 232, 246);
    Sender.Canvas.Font.Color := clNavy;
  end else begin
    Sender.Canvas.Brush.Color := TopicListCellBackgroundColor(0);
    Sender.Canvas.Font.Color := clWindowText;
  end;
  Sender.Canvas.Brush.Color := Sender.Canvas.Brush.Color + 1;
  Sender.Canvas.Brush.Color := Sender.Canvas.Brush.Color - 1;
end;

procedure TfrmTopics.lvTopicsAdvancedCustomDrawItem(Sender: TCustomListView; Item: TListItem; State: TCustomDrawState; Stage: TCustomDrawStage; var DefaultDraw: Boolean);
var
  TopicData: TTopicListItemData;
  BulletRect: TRect;
  SavedDC: Integer;
  BulletText: string;
begin
  if (Stage <> cdPostPaint) or (Item.Data = nil) then begin
    Exit;
  end;
  TopicData := TTopicListItemData(Item.Data);
  if (TopicData.PendingNoteChanges = []) and not HasPushedTopicEntries(TopicData.PropertyID) then begin
    Exit;
  end;
  BulletRect := Item.DisplayRect(drLabel);
  if (BulletRect.Right <= BulletRect.Left) or (BulletRect.Bottom <= BulletRect.Top) then begin
    Exit;
  end;
  SavedDC := SaveDC(Sender.Canvas.Handle);
  try
    Sender.Canvas.Font.Assign(lvTopics.Font);
    if cdsSelected in State then begin
      Sender.Canvas.Brush.Color := RGB(214, 232, 246);
    end else begin
      Sender.Canvas.Brush.Color := TopicListCellBackgroundColor(0);
    end;
    if TopicData.PendingNoteChanges <> [] then begin
      Sender.Canvas.Font.Color := RGB(35, 100, 190);
    end else begin
      Sender.Canvas.Font.Color := RGB(30, 140, 65);
    end;
    Inc(BulletRect.Left, 2);
    BulletRect.Right := BulletRect.Left + Sender.Canvas.TextWidth(TOPIC_PENDING_SYNC_GLYPH) + 1;
    Sender.Canvas.FillRect(BulletRect);
    SetBkMode(Sender.Canvas.Handle, TRANSPARENT);
    BulletText := TOPIC_PENDING_SYNC_GLYPH;
    DrawTextW(Sender.Canvas.Handle, PWideChar(BulletText), Length(BulletText), BulletRect,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
  finally
    RestoreDC(Sender.Canvas.Handle, SavedDC);
  end;
end;

procedure TfrmTopics.lvTopicsCustomDrawSubItem(Sender: TCustomListView; Item: TListItem; SubItem: Integer; State: TCustomDrawState; var DefaultDraw: Boolean);
begin
  if cdsSelected in State then begin
    Sender.Canvas.Brush.Color := RGB(214, 232, 246);
    Sender.Canvas.Font.Color := clNavy;
  end else begin
    Sender.Canvas.Brush.Color := TopicListCellBackgroundColor(SubItem);
    Sender.Canvas.Font.Color := clWindowText;
  end;
  Sender.Canvas.Brush.Color := Sender.Canvas.Brush.Color + 1;
  Sender.Canvas.Brush.Color := Sender.Canvas.Brush.Color - 1;
end;

function TfrmTopics.TopicListCellBackgroundColor(ColumnIndex: Integer): TColor;
begin
  if FindTopicSortKey(ColumnIndex) >= 0 then begin
    Result := RGB(232, 242, 252);
  end else if FTopicsLeftOpen then begin
    Result := clWhite;
  end else begin
    Result := clCream;
  end;
end;

procedure TfrmTopics.UpdateTopicsRightColors;
var
  WebDocument: IHTMLDocument2;
begin
  if FTopicsRightOpen then begin
    pnlTopicsRight.Color := clWhite;
    pnlRightFooter.Color := clWhite;
  end else begin
    pnlTopicsRight.Color := clCream;
    pnlRightFooter.Color := clCream;
  end;
  if not Assigned(wbTopicData.Document) then begin
    Exit;
  end;
  WebDocument := wbTopicData.Document as IHTMLDocument2;
  if (WebDocument = nil) or (WebDocument.body = nil) then begin
    Exit;
  end;
  if FTopicsRightOpen then begin
    WebDocument.body.style.backgroundColor := '#FFFFFF';
  end else begin
    WebDocument.body.style.backgroundColor := '#FFFBF0';
  end;
end;

procedure TfrmTopics.UpdateTopicListColors;
begin
  if FTopicsLeftOpen then begin
    lvTopics.Color := clWhite;
  end else begin
    lvTopics.Color := clCream;
  end;
  lvTopics.Invalidate;
end;

procedure TfrmTopics.UpdateTopicListSortIndicators;
var
  ColumnIndex: Integer;
  SortGlyph: string;
  SortKey: TTopicSortKey;
  SortKeyIndex: Integer;
begin
  for ColumnIndex := 0 to lvTopics.Columns.Count - 1 do begin
    lvTopics.Columns[ColumnIndex].Caption := TOPIC_COLUMN_CAPTIONS[ColumnIndex];
    SortKeyIndex := FindTopicSortKey(ColumnIndex);
    if SortKeyIndex >= 0 then begin
      SortKey := FTopicSortKeys[SortKeyIndex];
      if SortKey.Ascending then begin
        SortGlyph := TOPIC_SORT_ASCENDING_GLYPH
      end else begin
        SortGlyph := TOPIC_SORT_DESCENDING_GLYPH;
      end;
      lvTopics.Columns[ColumnIndex].Caption := IntToStr(SortKeyIndex + 1) + SortGlyph + ' ' + lvTopics.Columns[ColumnIndex].Caption;
    end;
  end;
  lvTopics.Invalidate;
end;

procedure TfrmTopics.lvTopicsCompare(Sender: TObject; Item1, Item2: TListItem; Data: Integer; var Compare: Integer);
var
  SortKey: TTopicSortKey;
  SortKeyIndex: Integer;
begin
  Compare := 0;
  for SortKeyIndex := 0 to FTopicSortKeys.Count - 1 do begin
    SortKey := FTopicSortKeys[SortKeyIndex];
    Compare := CompareTopicListItems(Item1, Item2, SortKey.ColumnIndex);
    if not SortKey.Ascending then begin
      Compare := -Compare;
    end;
    if Compare <> 0 then begin
      Exit;
    end;
  end;
  Compare := CompareText(TTopicListItemData(Item1.Data).PropertyID, TTopicListItemData(Item2.Data).PropertyID);
end;

function TfrmTopics.TopicListColumnAt(X: Integer): Integer;
var
  ColumnIndex: Integer;
  ColumnLeft: Integer;
begin
  Result := -1;
  ColumnLeft := 0;
  X := X + GetScrollPos(lvTopics.Handle, SB_HORZ);
  for ColumnIndex := 0 to lvTopics.Columns.Count - 1 do begin
    if (X >= ColumnLeft) and (X < ColumnLeft + lvTopics.Columns[ColumnIndex].Width) then begin
      Result := ColumnIndex;
      Exit;
    end;
    Inc(ColumnLeft, lvTopics.Columns[ColumnIndex].Width);
  end;
end;

function TfrmTopics.TopicListItemAt(X, Y: Integer; out ColumnIndex: Integer): TListItem;
var
  HitTest: TLVHitTestInfo;
begin
  Result := nil;
  ColumnIndex := -1;
  FillChar(HitTest, SizeOf(HitTest), 0);
  HitTest.pt := Point(X, Y);
  if ListView_SubItemHitTest(lvTopics.Handle, @HitTest) < 0 then begin
    Exit;
  end;
  if (HitTest.iItem < 0) or (HitTest.iItem >= lvTopics.Items.Count) then begin
    Exit;
  end;
  Result := lvTopics.Items[HitTest.iItem];
  ColumnIndex := HitTest.iSubItem;
end;

procedure TfrmTopics.QueueTopicChange(TopicData: TTopicListItemData; HiddenChanged, UserDataChanged: Boolean);
var
  TopicChange: TTopicChange;
begin
  if (TopicData = nil) or ((not HiddenChanged) and (not UserDataChanged)) then begin
    Exit;
  end;
  if not FTopicChanges.TryGetValue(TopicData.PropertyID, TopicChange) then begin
    TopicChange := TTopicChange.Create;
    TopicChange.PropertyID := TopicData.PropertyID;
    FTopicChanges.Add(TopicData.PropertyID, TopicChange);
  end;
  if HiddenChanged then begin
    TopicChange.HiddenChanged := True;
    TopicChange.Hidden := TopicData.Hidden;
  end;
  if UserDataChanged then begin
    TopicChange.UserDataChanged := True;
    TopicChange.UserData := TopicData.UserData;
  end;
  RestartTopicSaveTimer;
end;

procedure TfrmTopics.QueueTopicEntryChange(const PropertyID, EntryFMDate, Hidden, UserData: string; HiddenChanged, UserDataChanged: Boolean);
var
  TopicChange: TTopicChange;
  EntryChange: TTopicEntryChange;
begin
  if (PropertyID = '') or (EntryFMDate = '') or ((not HiddenChanged) and (not UserDataChanged)) then begin
    Exit;
  end;
  if not FTopicChanges.TryGetValue(PropertyID, TopicChange) then begin
    TopicChange := TTopicChange.Create;
    TopicChange.PropertyID := PropertyID;
    FTopicChanges.Add(PropertyID, TopicChange);
  end;
  if not TopicChange.EntryChanges.TryGetValue(EntryFMDate, EntryChange) then begin
    EntryChange := TTopicEntryChange.Create;
    TopicChange.EntryChanges.Add(EntryFMDate, EntryChange);
  end;
  if HiddenChanged then begin
    EntryChange.HiddenChanged := True;
    EntryChange.Hidden := Hidden;
  end;
  if UserDataChanged then begin
    EntryChange.UserDataChanged := True;
    EntryChange.UserData := UserData;
  end;
  RestartTopicSaveTimer;
end;

procedure TfrmTopics.RestartTopicSaveTimer;
begin
  if FTopicChanges.Count = 0 then begin
    Exit;
  end;
  timSaveTopicChanges.Enabled := False;
  timSaveTopicChanges.Enabled := True;
end;

procedure TfrmTopics.ToggleTopicHidden(ListItem: TListItem);
var
  TopicData: TTopicListItemData;
begin
  if ListItem.Data = nil then begin
    Exit;
  end;
  TopicData := TTopicListItemData(ListItem.Data);
  TopicData.Hidden := NormalizeTopicHidden(TopicData.Hidden);
  if TopicData.Hidden = 'YES' then begin
    TopicData.Hidden := ''
  end else begin
    TopicData.Hidden := 'YES';
  end;
  while ListItem.SubItems.Count <= TOPIC_HIDDEN_SUBITEM do begin
    ListItem.SubItems.Add('');
  end;
  ListItem.SubItems[TOPIC_HIDDEN_SUBITEM] := TopicData.Hidden;
  QueueTopicChange(TopicData, True, False);
end;

procedure TfrmTopics.ToggleSelectedTopicsHidden(ListItem: TListItem);
var
  Index: Integer;
  SelectedCount: Integer;
  TargetHidden: string;
  TopicData: TTopicListItemData;
begin
  if (ListItem = nil) or (ListItem.Data = nil) then begin
    Exit;
  end;
  SelectedCount := 0;
  for Index := 0 to lvTopics.Items.Count - 1 do begin
    if lvTopics.Items[Index].Selected then begin
      Inc(SelectedCount);
    end;
  end;
  if (SelectedCount <= 1) or not ListItem.Selected then begin
    ToggleTopicHidden(ListItem);
    RebuildTopicList;
    Exit;
  end;
  TopicData := TTopicListItemData(ListItem.Data);
  TopicData.Hidden := NormalizeTopicHidden(TopicData.Hidden);
  if TopicData.Hidden = 'YES' then begin
    TargetHidden := ''
  end else begin
    TargetHidden := 'YES';
  end;
  lvTopics.Items.BeginUpdate;
  try
    for Index := 0 to lvTopics.Items.Count - 1 do begin
      if lvTopics.Items[Index].Selected and (lvTopics.Items[Index].Data <> nil) then begin
        TopicData := TTopicListItemData(lvTopics.Items[Index].Data);
        TopicData.Hidden := NormalizeTopicHidden(TopicData.Hidden);
        if TopicData.Hidden = TargetHidden then begin
          Continue;
        end;
        TopicData.Hidden := TargetHidden;
        while lvTopics.Items[Index].SubItems.Count <= TOPIC_HIDDEN_SUBITEM do begin
          lvTopics.Items[Index].SubItems.Add('');
        end;
        lvTopics.Items[Index].SubItems[TOPIC_HIDDEN_SUBITEM] := TopicData.Hidden;
        QueueTopicChange(TopicData, True, False);
      end;
    end;
  finally
    lvTopics.Items.EndUpdate;
  end;
  RebuildTopicList;
end;

procedure TfrmTopics.ToggleTopicEntryHidden(const EntryFMDate: string);
var
  EntryHidden: string;
  Index: Integer;
  temp : string;
begin
  if (FCurrentTopicPropertyID = '') or (EntryFMDate = '') then begin
    Exit;
  end;
  for Index := 0 to FCurrentTopicEntries.Count - 1 do begin
    if (Piece(FCurrentTopicEntries[Index], '^', 1) = '1') and (EntryActionKey(FCurrentTopicEntries[Index]) = EntryFMDate) then begin
      EntryHidden := Piece(FCurrentTopicEntries[Index], '^', 4);
      if EntryHidden <> '' then begin
        EntryHidden := ''
      end else begin
        EntryHidden := 'YES';
      end;
      temp := FCurrentTopicEntries[Index];
      SetPiece(temp, '^', 4, EntryHidden);
      FCurrentTopicEntries[Index] := temp;
      QueueTopicEntryChange(EntryOwner(EntryFMDate, FCurrentTopicPropertyID), Pieces(EntryFMDate, '~', 1, 2), EntryHidden, Piece(FCurrentTopicEntries[Index], '^', 5), True, False);
      DisplayTopicHTML(BuildTopicHTML(FCurrentTopicEntries, FCurrentTopicName));
      Exit;
    end;
  end;
end;

procedure TfrmTopics.SetTopicEditorFormattingEnabled(Enabled: Boolean);
begin
  btnDelete.Enabled := Enabled;
  cbFontNames.Enabled := Enabled;
  cbFontSize.Enabled := Enabled;
  btnFonts.Enabled := Enabled;
  btnItalic.Enabled := Enabled;
  btnBold.Enabled := Enabled;
  btnUnderline.Enabled := Enabled;
  btnBullets.Enabled := Enabled;
  btnNumbers.Enabled := Enabled;
  btnLeftAlign.Enabled := Enabled;
  btnCenterAlign.Enabled := Enabled;
  btnRightAlign.Enabled := Enabled;
  btnMoreIndent.Enabled := Enabled;
  btnLessIndent.Enabled := Enabled;
  btnShiftEnter.Enabled := Enabled;
  btnTextColor.Enabled := Enabled;
  btnBackColor.Enabled := Enabled;
  btnImage.Enabled := Enabled;
end;

procedure TfrmTopics.SetTopicEditorEditable(Editable: Boolean);
var
  WebDocument: IHTMLDocument2;
begin
  SetTopicEditorFormattingEnabled(Editable);
  if not Assigned(wbEnterNew.Document) then begin
    Exit;
  end;
  WebDocument := wbEnterNew.Document as IHTMLDocument2;
  if (WebDocument = nil) or (WebDocument.body = nil) then begin
    Exit;
  end;
  if Editable then begin
    WebDocument.body.setAttribute('contentEditable', 'true', 0);
    WebDocument.body.style.backgroundColor := '#FFFFFF';
    WebDocument.execCommand('RespectVisibilityInDesign', False, True);
  end else begin
    WebDocument.body.setAttribute('contentEditable', 'false', 0);
    WebDocument.body.style.backgroundColor := '#FFFBF0';
  end;
end;

procedure TfrmTopics.EditCurrentTopicEntry(const EntryFMDate: string);
var
  EntryStartIndex: Integer;
  EntryText: TStringList;
  Index: Integer;
  temp : string;
begin
  if (FCurrentTopicPropertyID = '') or (EntryFMDate = '') then begin
    Exit;
  end;
  if TopicEditorActive then begin
    if (not FEditingCurated) and (FEditingTopicEntryFMDate = EntryFMDate) then begin
      Exit;
    end;
    if MessageDlg('Discard the current editor changes?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then begin
      Exit;
    end;
    ClearTopicEntryEditor;
  end;
  EntryStartIndex := -1;
  for Index := 0 to FCurrentTopicEntries.Count - 1 do begin
    if (Piece(FCurrentTopicEntries[Index], '^', 1) = '1') and (EntryActionKey(FCurrentTopicEntries[Index]) = EntryFMDate) then begin
      EntryStartIndex := Index;
      Break;
    end;
  end;
  if EntryStartIndex < 0 then begin
    Exit;
  end;
  EntryText := TStringList.Create;
  try
    Index := EntryStartIndex + 1;
    while (Index < FCurrentTopicEntries.Count) and (Piece(FCurrentTopicEntries[Index], '^', 1) = '2') do begin
      temp := FCurrentTopicEntries[Index];
      temp  := Copy(temp, 3, MaxInt);
      EntryText.Add(temp);
      //EntryText.Add(Copy(FCurrentTopicEntries[Index], 3, MaxInt));
      Inc(Index);
    end;
    if IsHTML(EntryText) then begin
      WBLoadHTML(wbEnterNew, EntryText.Text);
    end else begin
      WBLoadHTML(wbEnterNew, Text2HTML(EntryText));
    end;
    SetTopicEditorEditable(True);
    FEditingTopicEntryFMDate := EntryFMDate;
    FEditingOwnerName := Piece(FCurrentTopicEntries[EntryStartIndex], '^', 8);
    if FEditingOwnerName = '' then begin
      FEditingOwnerName := FCurrentTopicName;
    end;
    FNewTopicEntry := False;
    UpdatePushSyncButton;
    btnCancel.Enabled := True;
    btnSave.Enabled := True;
    btnNewFMDTEntry.Enabled := False;
    btnNewTopic.Enabled := False;
    wbEnterNew.SetFocus;
    if Assigned(wbEnterNew.Document) and
       Assigned((wbEnterNew.Document as IHTMLDocument2).body) then begin
      ((wbEnterNew.Document as IHTMLDocument2).body as IHTMLElement2).focus;
    end;
  finally
    EntryText.Free;
  end;
end;

procedure TfrmTopics.btnCancelClick(Sender: TObject);
begin
  ClearTopicEntryEditor;
end;

procedure TfrmTopics.btnNewFMDTEntryClick(Sender: TObject);
var
  EntryDate: TFMDateTime;
  Index: Integer;
begin
  if FCurrentTopicPropertyID = '' then begin
    Exit;
  end;
  if TopicEditorActive and
     (MessageDlg('Discard the current editor changes?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes) then begin
    Exit;
  end;
  if Assigned(frmNotes) and frmNotes.InEditMode then begin
    EntryDate := frmNotes.ActiveEditDateTime;
    if EntryDate <= 0 then begin
      MessageDlg('The active note does not have a valid date and time.', mtError, [mbOK], 0);
      Exit;
    end;
  end else begin
    if Encounter.NeedVisitWVerification then begin
      UpdateVisit(Font.Size);
      frmFrame.DisplayEncounterText;
    end;
    if Encounter.NeedVisit then begin
      InfoBox(TX_NEED_VISIT, TX_NO_VISIT, MB_OK or MB_ICONWARNING);
      Exit;
    end;
    EntryDate := Encounter.DateTime;
    if EntryDate <= 0 then begin
      MessageDlg('The current visit does not have a valid date and time.', mtError, [mbOK], 0);
      Exit;
    end;
  end;
  for Index := 0 to FCurrentTopicEntries.Count - 1 do begin
    if (Piece(FCurrentTopicEntries[Index], '^', 1) = '1') and
       (EntryOwner(EntryActionKey(FCurrentTopicEntries[Index]), FCurrentTopicPropertyID) = FCurrentTopicPropertyID) and
       (MakeFMDateTime(Piece(FCurrentTopicEntries[Index], '^', 2)) = EntryDate) then begin
      MessageDlg('This topic already has an entry at the selected date and time.', mtError, [mbOK], 0);
      Exit;
    end;
  end;
  ClearTopicEntryEditor;
  WBLoadHTML(wbEnterNew, '<html><body></body></html>');
  FEditingTopicEntryFMDate := FloatToStr(EntryDate);
  FNewTopicEntry := True;
  UpdatePushSyncButton;
  SetTopicEditorEditable(True);
  btnCancel.Enabled := True;
  btnSave.Enabled := True;
  btnNewFMDTEntry.Enabled := False;
  btnNewTopic.Enabled := False;
  wbEnterNew.SetFocus;
  if Assigned(wbEnterNew.Document) and
     Assigned((wbEnterNew.Document as IHTMLDocument2).body) then begin
    ((wbEnterNew.Document as IHTMLDocument2).body as IHTMLElement2).focus;
  end;
end;

procedure TfrmTopics.btnNewTopicClick(Sender: TObject);
var
  Index: Integer;
  ListItem: TListItem;
  NewTopicName: string;
  NewTopicPropertyID: string;
  Status: string;
begin
  if (Patient.DFN = '') or TopicEditorActive then begin
    Exit;
  end;
  NewTopicName := '';
  if not InputQuery('New Topic', 'Topic name:', NewTopicName) then begin
    Exit;
  end;
  NewTopicName := Trim(NewTopicName);
  if NewTopicName = '' then begin
    MessageDlg('A topic name is required.', mtInformation, [mbOK], 0);
    Exit;
  end;
  if Pos('^', NewTopicName) > 0 then begin
    MessageDlg('A topic name cannot contain ^.', mtInformation, [mbOK], 0);
    Exit;
  end;
  if Length(NewTopicName) > 180 then begin
    MessageDlg('A topic name is limited to 180 characters.', mtInformation, [mbOK], 0);
    Exit;
  end;
  for Index := 0 to FTopicListModel.Count - 1 do begin
    if SameText(FTopicListModel.Strings[Index], NewTopicName) then begin
      MessageDlg('A topic with this name already exists.', mtInformation, [mbOK], 0);
      Exit;
    end;
  end;
  Status := AddTopic(NewTopicName);
  if Piece(Status, '^', 1) <> '1' then begin
    MessageDlg('The topic could not be created.' + sLineBreak + Piece(Status, '^', 2), mtError, [mbOK], 0);
    Exit;
  end;
  NewTopicPropertyID := Piece(Status, '^', 2);
  if NewTopicPropertyID = '' then begin
    MessageDlg('The topic was created, but its identifier was not returned.', mtError, [mbOK], 0);
    Exit;
  end;
  if edtFilter.Text <> '' then begin
    edtFilter.Text := '';
    timTopicFilter.Enabled := False;
  end;
  if FTopicSubsetActive then begin
    FTopicSubsetIDs.Add(NewTopicPropertyID);
  end;
  RefreshTopicList;
  ListItem := nil;
  for Index := 0 to lvTopics.Items.Count - 1 do begin
    if (lvTopics.Items[Index].Data <> nil) and
       (TTopicListItemData(lvTopics.Items[Index].Data).PropertyID = NewTopicPropertyID) then begin
      ListItem := lvTopics.Items[Index];
      Break;
    end;
  end;
  if ListItem = nil then begin
    MessageDlg('The topic was created, but could not be located in the topic list.', mtError, [mbOK], 0);
    Exit;
  end;
  for Index := 0 to lvTopics.Items.Count - 1 do begin
    lvTopics.Items[Index].Selected := False;
  end;
  ListItem.Selected := True;
  ListItem.Focused := True;
  lvTopicsClick(nil);
  if MessageDlg('Add a new entry to this topic now?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then begin
    btnNewFMDTEntryClick(btnNewFMDTEntry);
  end;
end;

procedure TfrmTopics.btnSaveClick(Sender: TObject);
begin
  SaveTopicEntry(True);
end;

function TfrmTopics.SaveTopicEntry(ConfirmOverwrite: Boolean): Boolean;
var
  EntryDate: TFMDateTime;
  EntryHTML: string;
  EntryText: TStringList;
  Status: string;
  WasNewEntry: Boolean;
begin
  Result := False;
  if FCurrentTopicPropertyID = '' then begin
    Exit;
  end;
  if FEditingCurated then begin
    FCuratedEdits.AddOrSetValue(Patient.DFN + '^' + FCurrentTopicPropertyID, GetWebBrowserHTML(wbEnterNew));
    FPendingCuratedEdits.AddOrSetValue(Patient.DFN + '^' + FCurrentTopicPropertyID, FCurrentTopicName);
    MarkTopicForNoteSync(FCurrentTopicPropertyID, ptncCurated);
    ClearTopicEntryEditor;
    DisplayCuratedTopic;
    Result := True;
    Exit;
  end;
  if FEditingTopicEntryFMDate = '' then begin
    Exit;
  end;
  if ConfirmOverwrite and (not FNewTopicEntry) and
     (MessageDlg('Overwrite the existing topic entry text?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes) then begin
    Exit;
  end;
  EntryDate := MakeFMDateTime(Piece(FEditingTopicEntryFMDate, '~', 1));
  if EntryDate <= 0 then begin
    MessageDlg('The topic entry has an invalid FileMan date and cannot be saved.', mtError, [mbOK], 0);
    Exit;
  end;
  WasNewEntry := FNewTopicEntry;
  EntryHTML := '';
  EntryText := TStringList.Create;
  try
    EntryText.Text := GetWebBrowserHTML(wbEnterNew);
    EntryHTML := EntryText.Text;
    if WasNewEntry then begin
      Status := Add1TopicEntry(FCurrentTopicPropertyID, EntryDate, EntryText);
    end else begin
      Status := Set1TopicEntryText(EntryOwner(FEditingTopicEntryFMDate, FCurrentTopicPropertyID), EntryDate, EntryText, Piece(FEditingTopicEntryFMDate, '~', 2));
    end;
  finally
    EntryText.Free;
  end;
  if Piece(Status, '^', 1) <> '1' then begin
    MessageDlg('The topic entry could not be saved.' + sLineBreak + Piece(Status, '^', 2), mtError, [mbOK], 0);
    Exit;
  end;
  if WasNewEntry then begin
    if StrToIntDef(Piece(Status, '^', 3), 0) > 0 then begin
      FEditingTopicEntryFMDate := FEditingTopicEntryFMDate + '~' + Piece(Status, '^', 3) + '~' + FCurrentTopicPropertyID;
    end;
    TrackAddedTopicEntry(FCurrentTopicPropertyID, FCurrentTopicName,
      FEditingTopicEntryFMDate, EntryHTML);
  end else begin
    TrackModifiedTopicEntry(EntryOwner(FEditingTopicEntryFMDate, FCurrentTopicPropertyID), FEditingOwnerName,
      FEditingTopicEntryFMDate, EntryHTML);
  end;
  ClearTopicEntryEditor;
  lvTopicsClick(nil);
  Result := True;
end;

procedure TfrmTopics.DeleteCurrentTopicEntry(const EntryFMDate: string);
var
  Owner: string;
  EntryDate: TFMDateTime;
  EntryStartIndex: Integer;
  Index: Integer;
  Status: string;
  TopicChange: TTopicChange;
  Pair: TPair<string, TTopicEntryPushData>;
  PendingChanges: TPendingTopicNoteChanges;
  HasRemainingModifiedEntry: Boolean;
begin
  if (FCurrentTopicPropertyID = '') or (EntryFMDate = '') then begin
    Exit;
  end;
  EntryStartIndex := -1;
  for Index := 0 to FCurrentTopicEntries.Count - 1 do begin
    if (Piece(FCurrentTopicEntries[Index], '^', 1) = '1') and (EntryActionKey(FCurrentTopicEntries[Index]) = EntryFMDate) then begin
      EntryStartIndex := Index;
      Break;
    end;
  end;
  if EntryStartIndex < 0 then begin
    Exit;
  end;
  if MessageDlg('Delete this topic entry?' + sLineBreak + sLineBreak + 'This cannot be undone!', mtWarning, [mbYes, mbNo], 0) <> mrYes then begin
    Exit;
  end;
  EntryDate := MakeFMDateTime(Piece(EntryFMDate, '~', 1));
  if EntryDate <= 0 then begin
    MessageDlg('The topic entry has an invalid FileMan date and cannot be deleted.', mtError, [mbOK], 0);
    Exit;
  end;
  Owner := EntryOwner(EntryFMDate, FCurrentTopicPropertyID);
  Status := Delete1TopicEntry(Owner, EntryDate, Piece(EntryFMDate, '~', 2));
  if Piece(Status, '^', 1) <> '1' then begin
    MessageDlg('The topic entry could not be deleted.' + sLineBreak + Piece(Status, '^', 2), mtError, [mbOK], 0);
    Exit;
  end;
  RemoveAddedTopicEntry(Owner, EntryFMDate);
  FModifiedTopicEntries.Remove(TopicEntryPushKey(Owner, EntryFMDate));
  FPushedTopicEntries.Remove(TopicEntryPushKey(Owner, EntryFMDate));
  HasRemainingModifiedEntry := False;
  for Pair in FModifiedTopicEntries do begin
    if Pair.Value.PropertyID = Owner then begin
      HasRemainingModifiedEntry := True;
      Break;
    end;
  end;
  if not HasRemainingModifiedEntry and
     FPendingTopicNoteChanges.TryGetValue(Owner, PendingChanges) then begin
    Exclude(PendingChanges, ptncExistingEntry);
    if PendingChanges = [] then begin
      FPendingTopicNoteChanges.Remove(Owner);
    end else begin
      FPendingTopicNoteChanges[Owner] := PendingChanges;
    end;
    UpdateTopicPendingNoteChanges(Owner);
  end;
  RebuildTopicList;
  UpdatePushSyncButton;
  if FTopicChanges.TryGetValue(Owner, TopicChange) then begin
    TopicChange.EntryChanges.Remove(Pieces(EntryFMDate, '~', 1, 2));
    if (not TopicChange.HiddenChanged) and (not TopicChange.UserDataChanged) and (TopicChange.EntryChanges.Count = 0) then begin
      FTopicChanges.Remove(Owner);
    end;
  end;
  Index := EntryStartIndex + 1;
  while (Index < FCurrentTopicEntries.Count) and (Piece(FCurrentTopicEntries[Index], '^', 1) = '2') do begin
    FCurrentTopicEntries.Delete(Index);
  end;
  FCurrentTopicEntries.Delete(EntryStartIndex);
  if FTopicChanges.Count = 0 then begin
    timSaveTopicChanges.Enabled := False;
  end;
  if FEditingTopicEntryFMDate = EntryFMDate then begin
    ClearTopicEntryEditor;
  end;
  FPendingTopicEntryID := '';
  DisplayTopicHTML(BuildTopicHTML(FCurrentTopicEntries, FCurrentTopicName));
end;

procedure TfrmTopics.timSaveTopicChangesTimer(Sender: TObject);
var
  Status: string;
begin
  timSaveTopicChanges.Enabled := False;
  if FTopicChanges.Count = 0 then begin
    Exit;
  end;
  Status := SaveTopicChanges(FTopicChanges);
  if Piece(Status, '^', 1) = '1' then begin
    FTopicChanges.Clear;
  end;
end;

procedure TfrmTopics.lvTopicsWindowProc(var Message: TMessage);
//Using message handler because a native Windows TListView processes its left-button message to select the row before a normal
//  OnMouseDown/OnClick approach can reliably stop it. Intercepting the message lets Hidden toggle while preventing selection.

var
  ColumnIndex: Integer;
  ListItem: TListItem;
  Index: Integer;
  X: Integer;
  Y: Integer;
begin
  if (Message.Msg = WM_NOTIFY) and (Message.LParam <> 0) and (PNMHdr(Message.LParam)^.code = HDN_ENDTRACK) then begin
    FTopicsListViewWindowProc(Message);
    if cbShowHidden.Checked then begin
      FTopicHiddenColumnWidth := lvTopics.Columns[TOPIC_HIDDEN_COLUMN].Width;
    end;
    SaveTopicListLayout;
    Exit;
  end;
  if (Message.Msg = WM_LBUTTONDOWN) or (Message.Msg = WM_LBUTTONDBLCLK) then begin
    X := SmallInt(LoWord(Message.LParam));
    Y := SmallInt(HiWord(Message.LParam));
    ListItem := TopicListItemAt(X, Y, ColumnIndex);
    if ListItem <> nil then begin
      if ColumnIndex = TOPIC_USER_DATA_COLUMN then begin
        EditTopicUserData(ListItem);
        Exit;
      end;
      if ColumnIndex = TOPIC_HIDDEN_COLUMN then begin
        ToggleSelectedTopicsHidden(ListItem);
        Exit;
      end;
    end;
    FTopicsListViewWindowProc(Message);
    if (ListItem <> nil) and (ColumnIndex = 1) and not ListItem.Selected then begin
      for Index := 0 to lvTopics.Items.Count - 1 do begin
        lvTopics.Items[Index].Selected := False;
      end;
      ListItem.Selected := True;
      ListItem.Focused := True;
      lvTopicsClick(lvTopics);
    end;
    Exit;
  end;
  if Message.Msg = WM_RBUTTONDOWN then begin
    X := SmallInt(LoWord(Message.LParam));
    Y := SmallInt(HiWord(Message.LParam));
    ListItem := TopicListItemAt(X, Y, ColumnIndex);
    if (ListItem <> nil) and not ListItem.Selected then begin
      for Index := 0 to lvTopics.Items.Count - 1 do begin
        lvTopics.Items[Index].Selected := False;
      end;
      ListItem.Selected := True;
      ListItem.Focused := True;
    end;
  end;
  FTopicsListViewWindowProc(Message);
end;

function TfrmTopics.BuildTopicHTML(TopicData: TStrings; const DefaultTopicName: string): string;
var
  HTMLLines: TStringList;
  DateText: string;
  EntryDate: TFMDateTime;
  EntryFMDate: string;
  EntryHidden: string;
  EntryIEN: string;
  EntryToggleText: string;
  EntryUserData: string;
  EntryOpen: Boolean;
  EntryTextOpen: Boolean;
  EntryCount: Integer;
  Index: Integer;
  Modified: Boolean;
  TopicName: string;
  TopicUserData: string;
  TOCDateText: string;
  TOCLines: TStringList;
begin
  TopicName := DefaultTopicName;
  EntryTextOpen := false;
  TopicUserData := '';
  for Index := 0 to TopicData.Count - 1 do begin
    if Piece(TopicData[Index], '^', 1) = '0' then begin
      TopicName := Piece(TopicData[Index], '^', 2);
      TopicUserData := Piece(TopicData[Index], '^', 4);
      Break;
    end;
  end;

  HTMLLines := TStringList.Create;
  TOCLines := nil;
  try
    TOCLines := TStringList.Create;
    HTMLLines.Add('<!DOCTYPE html>');
    HTMLLines.Add('<html><head><style>');
    HTMLLines.Add('body { font-family: Segoe UI, Tahoma, Arial, sans-serif; height: 100%; margin: 0; overflow: hidden; color: #202020; background: #ffffff; }');
    HTMLLines.Add('.topic-header { background: #ffffff; border-bottom: 1px solid #c9d8e6; height: 26px; left: 132px; overflow: hidden; padding: 8px 12px; position: absolute; right: 0; top: 0; white-space: nowrap; }');
    HTMLLines.Add('.topic-content { bottom: 0; left: 132px; overflow: auto; padding: 12px; position: absolute; right: 0; top: 43px; }');
    HTMLLines.Add('.topic-toc { background: #f5f9fc; border-right: 1px solid #c9d8e6; bottom: 0; display: block; left: 0; overflow-y: auto; padding: 9px 6px; position: absolute; top: 0; width: 120px; }');
    HTMLLines.Add('.toc-title { color: #1f4e79; font-size: 11px; font-weight: bold; margin: 0 3px 6px 3px; text-transform: uppercase; }');
    HTMLLines.Add('.topic-toc a { border-radius: 3px; color: #1f4e79; display: block; font-size: 12px; padding: 4px 3px; text-decoration: none; }');
    HTMLLines.Add('.topic-toc a:hover { background: #dcecf7; }');
    HTMLLines.Add('.toc-empty { color: #666666; font-size: 11px; font-style: italic; padding: 3px; }');
    HTMLLines.Add('h1 { color: #1f4e79; font-size: 18px; line-height: 26px; margin: 0; overflow: hidden; text-overflow: ellipsis; }');
    HTMLLines.Add('.topic-delete { color: #a00000; float: right; font-size: 11px; font-weight: normal; line-height: 26px; margin-left: 12px; text-decoration: underline; }');
    HTMLLines.Add('.topic-meta { color: #555555; font-size: 12px; margin-bottom: 14px; }');
    HTMLLines.Add('.topic-meta span, .entry-meta span { margin-right: 14px; }');
    HTMLLines.Add('.topic-entry { border: 1px solid #c9d8e6; border-radius: 4px; margin: 0 0 10px 0; overflow: hidden; }');
    HTMLLines.Add('.entry-heading { background: #eaf3fa; padding: 7px 9px; color: #1f4e79; font-weight: bold; }');
    HTMLLines.Add('.document-link { color: #1f4e79; text-decoration: none; }');
    HTMLLines.Add('.entry-hidden-toggle { color: #1f4e79; float: right; font-size: 11px; font-weight: normal; margin-right: 12px; text-decoration: underline; }');
    HTMLLines.Add('.entry-delete { color: #a00000; float: right; font-size: 11px; font-weight: normal; margin-right: 12px; text-decoration: underline; }');
    HTMLLines.Add('.entry-edit { color: #1f4e79; float: right; font-size: 11px; font-weight: normal; text-decoration: underline; }');
    HTMLLines.Add('.entry-meta { background: #f7fafc; border-top: 1px solid #dce8f1; color: #555555; font-size: 11px; padding: 4px 9px; }');
    HTMLLines.Add('.entry-text { min-height: 1em; padding: 9px; white-space: pre-wrap; font-family: Consolas, Courier New, monospace; font-size: 12px; }');
    HTMLLines.Add('.empty { color: #666666; font-style: italic; }');
    HTMLLines.Add('.topic-bottom-spacer { height: 48px; }');
    HTMLLines.Add('</style></head><body><div class="topic-header"><a class="topic-delete" href="about:TopicDelete">Delete Entire Topic</a><h1>' + HTMLEncode(TopicName, Modified) + '</h1></div><div class="topic-content">');
    for Index := 0 to TopicData.Count - 1 do begin
      if (Piece(TopicData[Index], '^', 1) = 'MEMBER') and (Piece(TopicData[Index], '^', 3) <> '') then begin
        HTMLLines.Add('<div>' + HTMLEncode(Piece(TopicData[Index], '^', 4), Modified) +
          ' <a href="about:TopicUnlink^' + Piece(TopicData[Index], '^', 2) + '~' +
          Piece(TopicData[Index], '^', 3) + '">Unlink</a></div>');
      end;
    end;
    TOCLines.Add('<div class="topic-toc"><div class="toc-title">Entries</div>');
    if TopicUserData <> '' then begin
      HTMLLines.Add('<div class="topic-meta">');
      if TopicUserData <> '' then begin
        HTMLLines.Add('<span>User data: ' + HTMLEncode(TopicUserData, Modified) + '</span>');
      end;
      HTMLLines.Add('</div>');
    end;

    EntryOpen := False;
    EntryCount := 0;
    for Index := 0 to TopicData.Count - 1 do begin
      if Piece(TopicData[Index], '^', 1) = '1' then begin
        if EntryOpen then begin
          if EntryTextOpen then begin
            HTMLLines.Add('</div>');
          end;
          HTMLLines.Add('</div>');
        end;
        EntryFMDate := EntryActionKey(TopicData[Index]);
        EntryDate := MakeFMDateTime(Piece(EntryFMDate, '~', 1));
        if EntryDate > 0 then begin
          DateText := FormatDateTime('mmmm d, yyyy h:nn am/pm', FMDateTimeToDateTime(EntryDate));
        end else begin
          DateText := Piece(TopicData[Index], '^', 2);
        end;
        if EntryDate > 0 then begin
          TOCDateText := FormatFMDateTime('mm/dd/yy', EntryDate)
        end else begin
          TOCDateText := '(No date)';
        end;
        EntryIEN := Piece(TopicData[Index], '^', 3);
        EntryHidden := Piece(TopicData[Index], '^', 4);
        EntryUserData := Piece(TopicData[Index], '^', 5);
        Inc(EntryCount);
        TOCLines.Add('<a href="about:TopicEntry^topic-entry-' + IntToStr(EntryCount) + '">' + HTMLEncode(TOCDateText, Modified) + '</a>');
        HTMLLines.Add('<div class="topic-entry" id="topic-entry-' + IntToStr(EntryCount) + '">');
        HTMLLines.Add('<div class="entry-heading">');
        if EntryIEN <> '' then begin
          HTMLLines.Add('<a class="document-link" href="about:TopicDocument^' + HTMLEncode(EntryIEN, Modified) + '">' + HTMLEncode(DateText, Modified) + '</a>');
        end else begin
          HTMLLines.Add(HTMLEncode(DateText, Modified));
        end;
        if (Piece(TopicData[Index], '^', 8) <> '') and (Piece(TopicData[Index], '^', 6) <> FCurrentTopicPropertyID) then begin
          HTMLLines.Add(' (' + HTMLEncode(Piece(TopicData[Index], '^', 8), Modified) + ')');
        end;
        if EntryHidden <> '' then begin
          EntryToggleText := 'Show'
        end else begin
          EntryToggleText := 'Hide';
        end;
        HTMLLines.Add('<a class="entry-edit" href="about:TopicEntryEdit^' + HTMLEncode(EntryFMDate, Modified) + '">Edit</a>');
        HTMLLines.Add('<a class="entry-delete" href="about:TopicEntryDelete^' + HTMLEncode(EntryFMDate, Modified) + '">Delete</a>');
        HTMLLines.Add('<a class="entry-hidden-toggle" href="about:TopicEntryHidden^' + HTMLEncode(EntryFMDate, Modified) + '">' + EntryToggleText + '</a>');
        HTMLLines.Add('</div>');
        if (EntryHidden <> '') or (EntryUserData <> '') then begin
          HTMLLines.Add('<div class="entry-meta">');
          if EntryHidden <> '' then begin
            HTMLLines.Add('<span>(Hidden...)</span>');
          end;
          if EntryUserData <> '' then begin
            HTMLLines.Add('<span>User data: ' + HTMLEncode(EntryUserData, Modified) + '</span>');
          end;
          HTMLLines.Add('</div>');
        end;
        EntryTextOpen := EntryHidden = '';
        if EntryTextOpen then begin
          HTMLLines.Add('<div class="entry-text">');
        end;
        EntryOpen := True;
      end else begin
        if (Piece(TopicData[Index], '^', 1) = '2') and EntryTextOpen then begin
          HTMLLines.Add(Copy(TopicData[Index], 3, MaxInt));
        end;
      end;
    end;
    if EntryOpen then begin
      if EntryTextOpen then begin
        HTMLLines.Add('</div>');
      end;
      HTMLLines.Add('</div>');
    end;
    if EntryCount = 0 then begin
      HTMLLines.Add('<p class="empty">No entries are recorded for this topic.</p>');
    end;
    HTMLLines.Add('<div class="topic-bottom-spacer"></div>');
    if EntryCount = 0 then begin
      TOCLines.Add('<div class="toc-empty">None</div>');
    end;
    TOCLines.Add('</div>');
    HTMLLines.Add('</div>');
    HTMLLines.AddStrings(TOCLines);
    HTMLLines.Add('</body></html>');
    Result := HTMLLines.Text;
  finally
    TOCLines.Free;
    HTMLLines.Free;
  end;
end;

function RemoveCuratedNoteTables(const HTML: string): string;
var
  Analysis: TJSONObject;
  Tables: TJSONArray;
  TableInfo: TJSONObject;
  Index, StartOffset, EndOffset: Integer;
begin
  Result := StringReplace(HTML, '--&nbsp;[', '-- [', [rfReplaceAll, rfIgnoreCase]);
  Analysis := AnalyzeHTMLNote(Result);
  try
    Tables := Analysis.GetValue('tables') as TJSONArray;
    if Assigned(Tables) then begin
      for Index := Tables.Count - 1 downto 0 do begin
        TableInfo := Tables.Items[Index] as TJSONObject;
        StartOffset := StrToIntDef(TableInfo.GetValue('startOffset').Value, -1);
        EndOffset := StrToIntDef(TableInfo.GetValue('endOffset').Value, -1);
        if (StartOffset >= 0) and (EndOffset > StartOffset) and (EndOffset <= Length(Result)) then begin
          Delete(Result, StartOffset + 1, EndOffset - StartOffset);
        end;
      end;
    end;
  finally
    Analysis.Free;
  end;
end;

function TfrmTopics.BuildCuratedTopicHTML(CuratedData: TStrings; const DefaultTopicName: string): string;
var
  CuratedDate: TFMDateTime;
  CuratedDateText: string;
  CuratedText: string;
  HTMLLines: TStringList;
  FirstText: Boolean;
  Index: Integer;
  Modified: Boolean;
  TopicName: string;
  HasText: Boolean;
  MemberIndex, LineIndex: Integer;
  Owner, MemberText, SourceDate, SourceNote, Status: string;
  MemberData: TStringList;
begin
  TopicName := DefaultTopicName;
  CuratedDateText := '';
  HasText := False;
  for Index := 0 to CuratedData.Count - 1 do begin
    if Piece(CuratedData[Index], '^', 1) = '0' then begin
      TopicName := Piece(CuratedData[Index], '^', 2);
      CuratedDate := MakeFMDateTime(Piece(CuratedData[Index], '^', 4));
      if CuratedDate > 0 then begin
        CuratedDateText := FormatDateTime('mmmm d, yyyy h:nn am/pm', FMDateTimeToDateTime(CuratedDate));
      end;
    end else if Piece(CuratedData[Index], '^', 1) = '2' then begin
      HasText := True;
    end;
  end;
  HTMLLines := TStringList.Create;
  try
    HTMLLines.Add('<!DOCTYPE html>');
    HTMLLines.Add('<html><head><style>');
    HTMLLines.Add('body { color: #202020; font-family: Segoe UI, Tahoma, Arial, sans-serif; margin: 0; padding: 8px; }');
    HTMLLines.Add('.curated-meta { color: #555555; font-size: 12px; margin: 16px 0 0 0; }');
    HTMLLines.Add('.curated-text { font-family: Segoe UI, Tahoma, Arial, sans-serif; font-size: 12px; font-style: italic; white-space: pre-wrap; word-break: break-word; }');
    HTMLLines.Add('.empty { color: #666666; font-style: italic; margin: 4px 0; }');
    HTMLLines.Add('</style></head><body>');
    if HasText then begin
      HTMLLines.Add('<div class="curated-text" id="curated-content">');
      CuratedText := '';
      FirstText := True;
      for Index := 0 to CuratedData.Count - 1 do begin
        if Piece(CuratedData[Index], '^', 1) = '2' then begin
          if not FirstText then begin
            CuratedText := CuratedText + ' ';
          end;
          CuratedText := CuratedText + Copy(CuratedData[Index], 3, MaxInt);
          FirstText := False;
        end;
      end;
      HTMLLines.Add(RemoveCuratedNoteTables(CuratedText));
      HTMLLines.Add('</div>');
    end else begin
      HTMLLines.Add('<p class="empty">No curated text is cached yet for ' + HTMLEncode(TopicName, Modified) + '.</p>');
    end;
    if (CuratedDateText <> '') and
       not FCuratedEdits.ContainsKey(Patient.DFN + '^' + FCurrentTopicPropertyID) then begin
      HTMLLines.Add('<div class="curated-meta">Curated from the progress note dated ' + HTMLEncode(CuratedDateText, Modified) + '.</div>');
    end;
    MemberData := TStringList.Create;
    try
      for MemberIndex := 0 to FCurrentTopicEntries.Count - 1 do begin
        if Piece(FCurrentTopicEntries[MemberIndex], '^', 1) <> 'MEMBER' then begin
          Continue;
        end;
        Owner := Piece(FCurrentTopicEntries[MemberIndex], '^', 2);
        if Owner = FCurrentTopicPropertyID then begin
          Continue;
        end;
        HTMLLines.Add('<h4>' + HTMLEncode(MemberName(FCurrentTopicEntries, Owner), Modified) + '</h4>');
        MemberData.Clear;
        Status := GetCuratedTopic(MemberData, Owner);
        if Piece(Status, '^', 1) <> '1' then begin
          HTMLLines.Add('<p>' + HTMLEncode(Piece(Status, '^', 2), Modified) + '</p>');
          Continue;
        end;
        MemberText := '';
        SourceDate := '';
        SourceNote := '';
        for LineIndex := 0 to MemberData.Count - 1 do begin
          if Piece(MemberData[LineIndex], '^', 1) = '0' then begin
            SourceNote := Piece(MemberData[LineIndex], '^', 3);
            SourceDate := Piece(MemberData[LineIndex], '^', 4);
          end else if Piece(MemberData[LineIndex], '^', 1) = '2' then begin
            MemberText := MemberText + ' ' + Copy(MemberData[LineIndex], 3, MaxInt);
          end;
        end;
        if FCuratedEdits.ContainsKey(Patient.DFN + '^' + Owner) then begin
          MemberText := FCuratedEdits[Patient.DFN + '^' + Owner];
        end else if MakeFMDateTime(SourceDate) > 0 then begin
          HTMLLines.Add('<div class="curated-meta">' + FormatFMDateTime('mm/dd/yy', MakeFMDateTime(SourceDate)) +
            ' (TIU ' + HTMLEncode(SourceNote, Modified) + ')</div>');
        end;
        if Trim(MemberText) = '' then begin
          HTMLLines.Add('<p class="empty">No cached curated text.</p>');
        end else begin
          HTMLLines.Add('<div class="curated-text">' + RemoveCuratedNoteTables(MemberText) + '</div>');
        end;
      end;
    finally
      MemberData.Free;
    end;
    HTMLLines.Add('</body></html>');
    Result := HTMLLines.Text;
  finally
    HTMLLines.Free;
  end;
end;

procedure TfrmTopics.DisplayTopicHTML(const HTML: string);
begin
  FPendingTopicHTML := HTML;
  WritePendingTopicHTML;
end;

procedure TfrmTopics.EditCuratedClick(Sender: TObject);
var
  WebDocument: IHTMLDocument2;
begin
  if (FCurrentTopicPropertyID = '') or FEditingCurated then begin
    Exit;
  end;
  if TopicEditorActive then begin
    if MessageDlg('Discard the current editor changes?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then begin
      Exit;
    end;
  end;
  ClearTopicEntryEditor;
  WBLoadHTML(wbEnterNew, '<html><body>' + FCuratedCurrentHTML + '</body></html>');
  FEditingCurated := True;
  lblEditCurated.Enabled := False;
  lblEditCuratedByDates.Enabled := False;
  SetTopicEditorEditable(True);
  btnCancel.Enabled := True;
  btnSave.Enabled := True;
  btnNewFMDTEntry.Enabled := False;
  btnNewTopic.Enabled := False;
  UpdatePushSyncButton;
  wbEnterNew.SetFocus;
  if Supports(wbEnterNew.Document, IHTMLDocument2, WebDocument) and Assigned(WebDocument.body) then begin
    (WebDocument.body as IHTMLElement2).focus;
  end;
end;

function CuratedDateAt(const Text: string; StartPos: Integer): Boolean;
var
  Posn, Part, Digits, MaxDigits: Integer;
begin
  Result := False;
  if (StartPos > 1) and CharInSet(Text[StartPos - 1], ['0'..'9', '/']) then begin
    Exit;
  end;
  Posn := StartPos;
  for Part := 1 to 3 do begin
    MaxDigits := 2;
    if Part = 3 then begin
      MaxDigits := 4;
    end;
    Digits := 0;
    while (Posn <= Length(Text)) and CharInSet(Text[Posn], ['0'..'9']) do begin
      Inc(Digits);
      Inc(Posn);
    end;
    if (Digits = 0) or (Digits > MaxDigits) then begin
      Exit;
    end;
    if Part < 3 then begin
      if (Posn > Length(Text)) or (Text[Posn] <> '/') then begin
        Exit;
      end;
      Inc(Posn);
    end;
  end;
  if (Posn <= Length(Text)) and CharInSet(Text[Posn], ['0'..'9', '/']) then begin
    Exit;
  end;
  Result := True;
end;

function EditCuratedDatesDialog(AOwner: TComponent; const TopicName, PlainText: string;
  out EditedHTML: string): Boolean;
var
  Dialog: TForm;
  Scroll: TScrollBox;
  Footer, Row: TPanel;
  CheckBox: TCheckBox;
  Memo: TMemo;
  Button: TButton;
  Sections: TStringList;
  Checks: TList<TCheckBox>;
  Memos: TList<TMemo>;
  Index, StartPos, MatchPos, RowTop, RowHeight, LineCount: Integer;
  Segment, Encoded: string;
  Modified: Boolean;
begin
  Result := False;
  EditedHTML := '';
  Sections := TStringList.Create;
  Checks := TList<TCheckBox>.Create;
  Memos := TList<TMemo>.Create;
  Dialog := TForm.CreateNew(AOwner);
  try
    StartPos := 1;
    for MatchPos := 1 to Length(PlainText) do begin
      if CharInSet(PlainText[MatchPos], ['0'..'9']) and CuratedDateAt(PlainText, MatchPos) then begin
        Segment := Trim(Copy(PlainText, StartPos, MatchPos - StartPos));
        if Segment <> '' then begin
          Sections.Add(Segment);
        end;
        StartPos := MatchPos;
      end;
    end;
    Segment := Trim(Copy(PlainText, StartPos, MaxInt));
    if Segment <> '' then begin
      Sections.Add(Segment);
    end;
    if Sections.Count = 0 then begin
      Sections.Add('');
    end;

    Dialog.Caption := 'Edit ' + TopicName + ' By Dates';
    Dialog.Position := poScreenCenter;
    Dialog.Width := 760;
    Dialog.Height := 600;
    Dialog.Constraints.MinWidth := 400;
    Dialog.Constraints.MinHeight := 300;
    Footer := TPanel.Create(Dialog);
    Footer.Parent := Dialog;
    Footer.Align := alBottom;
    Footer.Height := 50;
    Footer.BevelOuter := bvNone;
    Button := TButton.Create(Dialog);
    Button.Parent := Footer;
    Button.Caption := 'OK';
    Button.ModalResult := mrOK;
    Button.Default := True;
    Button.SetBounds(Footer.ClientWidth - 180, 10, 75, 28);
    Button.Anchors := [akTop, akRight];
    Button := TButton.Create(Dialog);
    Button.Parent := Footer;
    Button.Caption := 'Cancel';
    Button.ModalResult := mrCancel;
    Button.Cancel := True;
    Button.SetBounds(Footer.ClientWidth - 95, 10, 75, 28);
    Button.Anchors := [akTop, akRight];
    Scroll := TScrollBox.Create(Dialog);
    Scroll.Parent := Dialog;
    Scroll.Align := alClient;
    Scroll.HorzScrollBar.Visible := False;
    Scroll.AutoScroll := True;
    RowTop := 8;
    for Index := 0 to Sections.Count - 1 do begin
      RowHeight := 34;
      Row := TPanel.Create(Dialog);
      Row.Parent := Scroll;
      Row.BevelOuter := bvNone;
      Row.SetBounds(8, RowTop, Scroll.ClientWidth - 30, RowHeight);
      Row.Anchors := [akLeft, akTop, akRight];
      CheckBox := TCheckBox.Create(Dialog);
      CheckBox.Parent := Row;
      CheckBox.SetBounds(4, 8, 20, 20);
      CheckBox.Checked := True;
      Checks.Add(CheckBox);
      Memo := TMemo.Create(Dialog);
      Memo.Parent := Row;
      Memo.SetBounds(28, 2, Row.ClientWidth - 32, RowHeight - 8);
      Memo.ScrollBars := ssVertical;
      Memo.WordWrap := True;
      Memo.Text := Sections[Index];
      LineCount := SendMessage(Memo.Handle, EM_GETLINECOUNT, 0, 0);
      Dialog.Canvas.Font.Assign(Memo.Font);
      RowHeight := LineCount * Dialog.Canvas.TextHeight('Wg') + 18;
      if RowHeight < 34 then begin
        RowHeight := 34;
      end;
      if RowHeight > 220 then begin
        RowHeight := 220;
      end;
      Row.Height := RowHeight;
      Memo.Height := RowHeight - 8;
      Memo.Anchors := [akLeft, akTop, akRight, akBottom];
      Memos.Add(Memo);
      Inc(RowTop, RowHeight);
    end;
    if Dialog.ShowModal <> mrOK then begin
      Exit;
    end;
    for Index := 0 to Memos.Count - 1 do begin
      if Checks[Index].Checked then begin
        Segment := Trim(Memos[Index].Text);
        if Segment <> '' then begin
          Encoded := HTMLEncode(Segment, Modified);
          Encoded := StringReplace(Encoded, #13#10, '<br>', [rfReplaceAll]);
          Encoded := StringReplace(Encoded, #13, '<br>', [rfReplaceAll]);
          Encoded := StringReplace(Encoded, #10, '<br>', [rfReplaceAll]);
          if EditedHTML <> '' then begin
            EditedHTML := EditedHTML + ' ';
          end;
          EditedHTML := EditedHTML + Encoded;
        end;
      end;
    end;
    Result := True;
  finally
    Dialog.Free;
    Memos.Free;
    Checks.Free;
    Sections.Free;
  end;
end;

procedure TfrmTopics.EditCuratedByDatesClick(Sender: TObject);
var
  WebDocument: IHTMLDocument2;
  CuratedElement: IHTMLElement;
  EditedHTML, CacheKey: string;
begin
  if (FCurrentTopicPropertyID = '') or FEditingCurated then begin
    Exit;
  end;
  if not Supports(wbShowCurated.Document, IHTMLDocument2, WebDocument) then begin
    Exit;
  end;
  CuratedElement := (WebDocument as IHTMLDocument3).getElementById('curated-content');
  if not Assigned(CuratedElement) then begin
    Exit;
  end;
  if not EditCuratedDatesDialog(Self, FCurrentTopicName, CuratedElement.innerText, EditedHTML) then begin
    Exit;
  end;
  if TopicEditorActive then begin
    if MessageDlg('Discard the current editor changes?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then begin
      Exit;
    end;
    ClearTopicEntryEditor;
  end;
  CacheKey := Patient.DFN + '^' + FCurrentTopicPropertyID;
  FCuratedEdits.AddOrSetValue(CacheKey, EditedHTML);
  FPendingCuratedEdits.AddOrSetValue(CacheKey, FCurrentTopicName);
  MarkTopicForNoteSync(FCurrentTopicPropertyID, ptncCurated);
  DisplayCuratedTopic;
end;

procedure TfrmTopics.DisplayCuratedTopic;
var
  CuratedData: TStringList;
  Status: string;
  SavedHTML: string;
  Index: Integer;
  CuratedElement: IHTMLElement;
  WebDocument: IHTMLDocument2;
  Body: IHTMLElement2;
  Tables: IHTMLElementCollection;
  TableNode: IHTMLDOMNode;
begin
  CuratedData := TStringList.Create;
  try
    Status := GetCuratedTopic(CuratedData, FCurrentTopicPropertyID);
    if Piece(Status, '^', 1) <> '1' then begin
      CuratedData.Clear;
    end;
    if FCuratedEdits.TryGetValue(Patient.DFN + '^' + FCurrentTopicPropertyID, SavedHTML) then begin
      for Index := CuratedData.Count - 1 downto 0 do begin
        if Piece(CuratedData[Index], '^', 1) = '2' then begin
          CuratedData.Delete(Index);
        end;
      end;
      CuratedData.Add('2^' + SavedHTML);
    end;
    FCuratedCurrentHTML := '';
    WBLoadHTML(wbShowCurated, BuildCuratedTopicHTML(CuratedData, FCurrentTopicName));
    if Supports(wbShowCurated.Document, IHTMLDocument2, WebDocument) and
       Supports(WebDocument.body, IHTMLElement2, Body) then begin
      Tables := Body.getElementsByTagName('table');
      while Tables.length > 0 do begin
        TableNode := Tables.item(0, EmptyParam) as IHTMLDOMNode;
        TableNode.parentNode.removeChild(TableNode);
      end;
      FCuratedCurrentHTML := '';
      CuratedElement := (WebDocument as IHTMLDocument3).getElementById('curated-content');
      if Assigned(CuratedElement) then begin
        FCuratedCurrentHTML := CuratedElement.innerHTML;
      end;
    end;
  finally
    CuratedData.Free;
  end;
end;

function TfrmTopics.BuildTopicDataHTML: string;
var
  Row, Part: Integer;
  Spec, Owner, LabelText: string;
  HasOwner: Boolean;
  HTMLLines: TStringList;
  Index: Integer;
  LineIndex: Integer;
  Modified: Boolean;
  TableData: TTopicDataTable;
begin
  HTMLLines := TStringList.Create;
  try
    HTMLLines.Add('<!DOCTYPE html>');
    HTMLLines.Add('<html><head><style>');
    HTMLLines.Add('body { color: #202020; font-family: Segoe UI, Tahoma, Arial, sans-serif; margin: 0; padding: 8px; }');
    HTMLLines.Add('.related-data-table-container { margin: 0 0 8px 0; overflow-x: auto; overflow-y: hidden; }');
    HTMLLines.Add('.related-data-table { border: 1px solid #9fbad0; border-collapse: separate; border-radius: 4px; border-spacing: 0; margin: 0; min-width: 100%; }');
    HTMLLines.Add('.related-data-table th { background: #2f75b5; color: #ffffff; font-size: 12px; line-height: 1.15; padding: 5px 8px; text-align: left; }');
    HTMLLines.Add('.table-delete { color: #ffffff; font-size: 11px; font-weight: normal; margin-left: 12px; text-decoration: underline; }');
    HTMLLines.Add('.table-edit { color: #ffffff; font-size: 11px; font-weight: normal; margin-left: 12px; text-decoration: underline; }');
    HTMLLines.Add('.related-data-table td { font-family: Consolas, Courier New, monospace; font-size: 12px; line-height: 1.1; padding: 1px 8px; white-space: pre; word-break: normal; }');
    HTMLLines.Add('.table-bottom-spacer td { height: 14px; padding: 0; }');
    HTMLLines.Add('.no-data { color: #666666; font-family: Segoe UI, Tahoma, Arial, sans-serif !important; font-style: italic; }');
    HTMLLines.Add('.empty { color: #666666; font-style: italic; margin: 4px; }');
    HTMLLines.Add('</style></head><body>');
    if FTopicDataTables.Count = 0 then begin
      HTMLLines.Add('<p class="empty">No related data tables have been added.</p>');
    end else begin
      for Index := 0 to FTopicDataTables.Count - 1 do begin
        TableData := FTopicDataTables[Index];
        HTMLLines.Add('<div class="related-data-table-container"><table class="related-data-table"><thead><tr><th>');
        HTMLLines.Add(HTMLEncode(TableData.TableName, Modified));
        if TableData.TableIEN <> '' then begin
          HTMLLines.Add('<a class="table-edit" href="about:TopicTableEdit^' + HTMLEncode(TableData.TableIEN, Modified) + '">Edit</a>');
          HasOwner := False;
          for Row := 0 to FCurrentTopicEntries.Count - 1 do begin
            if Piece(FCurrentTopicEntries[Row], '^', 1) <> '0.5' then begin
              Continue;
            end;
            for Part := 2 to NumPieces(FCurrentTopicEntries[Row], '^') do begin
              Spec := Piece(FCurrentTopicEntries[Row], '^', Part);
              if Piece(Spec, ';', 1) <> TableData.TableIEN then begin
                Continue;
              end;
              Owner := Piece(Spec, ';', 3);
              if Owner = '' then begin
                Owner := FCurrentTopicPropertyID;
              end;
              LabelText := 'Remove';
              if Owner <> FCurrentTopicPropertyID then begin
                LabelText := 'Remove from ' + MemberName(FCurrentTopicEntries, Owner);
              end;
              HTMLLines.Add('<a class="table-delete" href="about:TopicTableDelete^' + TableData.TableIEN + '~' + Owner + '">' +
                HTMLEncode(LabelText, Modified) + '</a>');
              HasOwner := True;
            end;
          end;
          if not HasOwner then begin
            HTMLLines.Add('<a class="table-delete" href="about:TopicTableDelete^' + TableData.TableIEN + '">Remove</a>');
          end;
        end;
        HTMLLines.Add('</th></tr></thead><tbody>');
        if TableData.Lines.Count = 0 then begin
          HTMLLines.Add('<tr><td class="no-data">No data found for this table.</td></tr>');
        end else begin
          for LineIndex := 0 to TableData.Lines.Count - 1 do begin
            HTMLLines.Add('<tr><td>' + TableData.Lines[LineIndex] + '</td></tr>');
          end;
        end;
        HTMLLines.Add('<tr class="table-bottom-spacer"><td>&nbsp;</td></tr>');
        HTMLLines.Add('</tbody></table></div>');
      end;
    end;
    HTMLLines.Add('</body></html>');
    Result := HTMLLines.Text;
  finally
    HTMLLines.Free;
  end;
end;

procedure TfrmTopics.DisplayTopicDataHTML;
begin
  WBLoadHTML(wbTopicData, BuildTopicDataHTML);
end;

function TfrmTopics.FindTopicDataTable(const TableName: string): TTopicDataTable;
var
  Index: Integer;
begin
  Result := nil;
  for Index := 0 to FTopicDataTables.Count - 1 do begin
    if SameText(FTopicDataTables[Index].TableName, TableName) then begin
      Result := FTopicDataTables[Index];
      Exit;
    end;
  end;
end;

function TfrmTopics.FindTopicDataTableByIEN(const TableIEN: string): TTopicDataTable;
var
  Index: Integer;
begin
  Result := nil;
  for Index := 0 to FTopicDataTables.Count - 1 do begin
    if FTopicDataTables[Index].TableIEN = TableIEN then begin
      Result := FTopicDataTables[Index];
      Exit;
    end;
  end;
end;

procedure TfrmTopics.UpdateTopicDataModel(TableData: TStrings);
var
  CurrentTable: TTopicDataTable;
  Index: Integer;
  RowType: string;
  TableName: string;
begin
  CurrentTable := nil;
  for Index := 0 to TableData.Count - 1 do begin
    RowType := Piece(TableData[Index], '^', 1);
    if RowType = '1' then begin
      TableName := Copy(TableData[Index], 3, MaxInt);
      CurrentTable := FindTopicDataTable(TableName);
      if CurrentTable = nil then begin
        CurrentTable := TTopicDataTable.Create(TableName);
        FTopicDataTables.Add(CurrentTable);
      end else begin
        CurrentTable.Lines.Clear;
      end;
    end else if (RowType = '2') and Assigned(CurrentTable) then begin
      CurrentTable.Lines.Add(Copy(TableData[Index], 3, MaxInt));
    end;
  end;
  for CurrentTable in FTopicDataTables do begin
    TrimTopicTableEdges(CurrentTable.Lines);
  end;
end;

procedure TfrmTopics.DeleteTopicDataTable(const TableKey: string);
var
  TableIEN, Owner, ErrorText: string;
  Reply: TStringList;
  Status: string;
begin
  TableIEN := Piece(TableKey, '~', 1);
  Owner := Piece(TableKey, '~', 2);
  if Owner = '' then begin
    Owner := FCurrentTopicPropertyID;
  end;
  if (FCurrentTopicPropertyID = '') or (TableIEN = '') then begin
    Exit;
  end;
  if MessageDlg('Remove associated table from ' + MemberName(FCurrentTopicEntries, Owner) + '?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then begin
    Exit;
  end;
  Status := SetTopicLinkedTables(Owner, '@' + TableIEN);
  if Piece(Status, '^', 1) <> '1' then begin
    ErrorText := Piece(Status, '^', 2);
    if ErrorText = '' then begin
      ErrorText := 'The associated table could not be removed from this topic.';
    end;
    MessageDlg(ErrorText, mtError, [mbOK], 0);
    Exit;
  end;
  Reply := TStringList.Create;
  try
    Status := Get1Topic(Reply, FCurrentTopicPropertyID, 0, 9999999, FIndividualTopicsMenuItem.Checked);
    if Piece(Status, '^', 1) <> '1' then begin
      MessageDlg('Table link removed. Refresh to reload the topic.', mtWarning, [mbOK], 0);
      Exit;
    end;
    FCurrentTopicEntries.Assign(Reply);
    LoadTopicDataTables(Reply);
    if FindTopicDataTableByIEN(TableIEN) = nil then begin
      RemoveTopicTableChange(TableIEN);
    end;
  finally
    Reply.Free;
  end;
end;

procedure TfrmTopics.EditTopicDataTable(const TableIEN: string);
var
  EditedLines: TStringList;
  Editor: TfrmTopicTableEdit;
  ErrorText: string;
  Status: string;
  TopicTable: TTopicDataTable;
begin
  TopicTable := FindTopicDataTableByIEN(TableIEN);
  if not Assigned(TopicTable) then begin
    Exit;
  end;
  Editor := TfrmTopicTableEdit.Create(Self, TopicTable.TableName, TopicTable.Lines);
  EditedLines := TStringList.Create;
  try
    if Editor.ShowModal = mrOk then begin
      Editor.CopyEditedLines(EditedLines);
      TrimTopicTableEdges(EditedLines);
      Status := SetTopicTableData(TableIEN, EditedLines);
      if Piece(Status, '^', 1) = '1' then begin
        TopicTable.Lines.Assign(EditedLines);
        TrackTopicTableChange(TopicTable);
        DisplayTopicDataHTML;
      end else begin
        ErrorText := Piece(Status, '^', 2);
        if ErrorText = '' then begin
          ErrorText := 'The edited table could not be saved.';
        end;
        MessageDlg(ErrorText, mtError, [mbOK], 0);
      end;
    end;
  finally
    EditedLines.Free;
    Editor.Free;
  end;
end;

procedure TfrmTopics.LoadTopicDataTables(TopicEntries: TStrings);
var
  Index: Integer;
  Params: string;
  Status: string;
  TableData: TStringList;
  TopicTable: TTopicDataTable;
  TableIndex: Integer;
  TableIEN: string;
  TableInfo: string;
  TableName: string;
  TableNames: TStringList;
begin
  FTopicDataTables.Clear;
  if not Assigned(TopicEntries) then begin
    DisplayTopicDataHTML;
    Exit;
  end;
  TableNames := TStringList.Create;
  TableData := TStringList.Create;
  try
    TableNames.CaseSensitive := False;
    TableNames.Duplicates := dupIgnore;
    TableNames.Sorted := True;
    for Index := 0 to TopicEntries.Count - 1 do begin
      if Piece(TopicEntries[Index], '^', 1) = '0.5' then begin
        for TableIndex := 2 to NumPieces(TopicEntries[Index], '^') do begin
          TableInfo := Piece(TopicEntries[Index], '^', TableIndex);
          TableIEN := Piece(TableInfo, ';', 1);
          TableName := Piece(TableInfo, ';', 2);
          if (StrToIntDef(TableIEN, 0) > 0) and (TableName <> '') then begin
            TableNames.Add(TableIEN + '^' + TableName);
          end;
        end;
      end;
    end;
    Params := '';
    for Index := 0 to TableNames.Count - 1 do begin
      if Params <> '' then begin
        Params := Params + '^';
      end;
      Params := Params + Piece(TableNames[Index], '^', 2);
    end;
    if Params <> '' then begin
      Status := GetTopicTablesAsData(TableData, Params);
      if Piece(Status, '^', 1) = '1' then begin
        UpdateTopicDataModel(TableData);
        for Index := 0 to TableNames.Count - 1 do begin
          TopicTable := FindTopicDataTable(Piece(TableNames[Index], '^', 2));
          if Assigned(TopicTable) then begin
            TopicTable.TableIEN := Piece(TableNames[Index], '^', 1);
          end;
        end;
      end;
    end;
  finally
    TableData.Free;
    TableNames.Free;
  end;
  DisplayTopicDataHTML;
end;

procedure TfrmTopics.btnAddAssocTableClick(Sender: TObject);
var
  AvailableTables: TStringList;
  ErrorText: string;
  Index: Integer;
  Picker: TfrmTopicTablePicker;
  SelectedTable: string;
  SelectedTableIEN: string;
  Status: string;
  TableData: TStringList;
  TopicTable: TTopicDataTable;
  TableIENs: TStringList;
  TableName: string;
begin
  if (Patient.DFN = '') or (FCurrentTopicPropertyID = '') then begin
    Exit;
  end;

  AvailableTables := TStringList.Create;
  TableIENs := TStringList.Create;
  try
    Status := ListTopicTables(AvailableTables);
    if Piece(Status, '^', 1) <> '1' then begin
      ErrorText := Piece(Status, '^', 2);
      if ErrorText = '' then begin
        ErrorText := 'The available tables could not be retrieved.';
      end;
      MessageDlg(ErrorText, mtError, [mbOK], 0);
      Exit;
    end;

    AvailableTables.Sorted := False;
    AvailableTables.CaseSensitive := False;
    for Index := AvailableTables.Count - 1 downto 0 do begin
      TableName := Piece(AvailableTables[Index], '^', 1);
      SelectedTableIEN := Piece(AvailableTables[Index], '^', 2);
      if (TableName = '') or (SelectedTableIEN = '') then begin
        AvailableTables.Delete(Index)
      end else begin
        TableIENs.Add(AvailableTables[Index]);
        AvailableTables[Index] := TableName;
      end;
    end;
    AvailableTables.Duplicates := dupIgnore;
    AvailableTables.Sorted := True;
    if AvailableTables.Count = 0 then begin
      MessageDlg('No related-data tables are available.', mtInformation, [mbOK], 0);
      Exit;
    end;

    Picker := TfrmTopicTablePicker.Create(Self, AvailableTables);
    try
      SelectedTable := '';
      if Picker.ShowModal = mrOk then begin
        SelectedTable := Picker.SelectedTable;
      end;
    finally
      Picker.Free;
    end;

    if SelectedTable = '' then begin
      Exit;
    end;
    SelectedTableIEN := '';
    for Index := 0 to TableIENs.Count - 1 do begin
      if SameText(Piece(TableIENs[Index], '^', 1), SelectedTable) then begin
        SelectedTableIEN := Piece(TableIENs[Index], '^', 2);
        Break;
      end;
    end;
    if SelectedTableIEN = '' then begin
      MessageDlg('The selected table has no file 22708 identifier.', mtError, [mbOK], 0);
      Exit;
    end;
    Status := SetTopicLinkedTables(FCurrentTopicPropertyID, SelectedTableIEN);
    if Piece(Status, '^', 1) <> '1' then begin
      ErrorText := Piece(Status, '^', 2);
      if ErrorText = '' then begin
        ErrorText := 'The selected table could not be associated with this topic.';
      end;
      MessageDlg(ErrorText, mtError, [mbOK], 0);
      Exit;
    end;

    if FCurrentTopicEntries.IndexOf('0.5^' + SelectedTableIEN + ';' + SelectedTable + ';' + FCurrentTopicPropertyID) < 0 then begin
      FCurrentTopicEntries.Add('0.5^' + SelectedTableIEN + ';' + SelectedTable + ';' + FCurrentTopicPropertyID);
    end;
    TableData := TStringList.Create;
    try
      Status := GetTopicTablesAsData(TableData, SelectedTable);
      if Piece(Status, '^', 1) <> '1' then begin
        ErrorText := Piece(Status, '^', 2);
        if ErrorText = '' then begin
          ErrorText := 'The selected table could not be retrieved.';
        end;
        MessageDlg(ErrorText, mtError, [mbOK], 0);
        Exit;
      end;
      UpdateTopicDataModel(TableData);
      TopicTable := FindTopicDataTable(SelectedTable);
      if Assigned(TopicTable) then begin
        TopicTable.TableIEN := SelectedTableIEN;
      end;
      MarkTopicForNoteSync(FCurrentTopicPropertyID, ptncTable);
      UpdatePushSyncButton;
      DisplayTopicDataHTML;
    finally
      TableData.Free;
    end;
  finally
    TableIENs.Free;
    AvailableTables.Free;
  end;
end;

function TfrmTopics.FindLatestTopicEntryID(TopicData: TStrings): string;
var
  EntryCount: Integer;
  EntryDate: TFMDateTime;
  Index: Integer;
  LatestDate: TFMDateTime;
begin
  Result := '';
  EntryCount := 0;
  LatestDate := 0;
  for Index := 0 to TopicData.Count - 1 do begin
    if Piece(TopicData[Index], '^', 1) = '1' then begin
      Inc(EntryCount);
      EntryDate := MakeFMDateTime(Piece(TopicData[Index], '^', 2));
      if EntryDate > LatestDate then begin
        LatestDate := EntryDate;
        Result := 'topic-entry-' + IntToStr(EntryCount);
      end;
    end;
  end;
end;

procedure TfrmTopics.WritePendingTopicHTML;
var
  HTML: string;
  WebDoc: IHTMLDocument2;
  V: Variant;
begin
  if FPendingTopicHTML = '' then begin
    Exit;
  end;
  if not Assigned(wbDisplayPrior.Document) then begin
    wbDisplayPrior.Navigate('about:blank');
    Exit;
  end;
  HTML := FPendingTopicHTML;
  FPendingTopicHTML := '';
  WebDoc := wbDisplayPrior.Document as IHTMLDocument2;
  V := VarArrayCreate([0, 0], varVariant);
  V[0] := HTML;
  WebDoc.write(PSafeArray(TVarData(V).VArray));
  WebDoc.close;
  if FPendingTopicEntryID <> '' then begin
    ScrollTopicEntryIntoView(FPendingTopicEntryID);
    FPendingTopicEntryID := '';
  end;
end;

procedure TfrmTopics.TopicNavigationClick(Sender: TObject);
var
  CurrentIndex: Integer;
  Index: Integer;
  TargetIndex: Integer;
  TargetItem: TListItem;
begin
  if (Patient.DFN = '') or (lvTopics.Items.Count = 0) then begin
    Exit;
  end;
  CurrentIndex := -1;
  for Index := 0 to lvTopics.Items.Count - 1 do begin
    if (lvTopics.Items[Index].Data <> nil) and
       (TTopicListItemData(lvTopics.Items[Index].Data).PropertyID = FCurrentTopicPropertyID) then begin
      CurrentIndex := Index;
      Break;
    end;
  end;
  if Sender = btnPrev then begin
    if CurrentIndex < 0 then begin
      TargetIndex := lvTopics.Items.Count - 1;
    end else begin
      TargetIndex := CurrentIndex - 1;
    end;
  end else if Sender = btnNext then begin
    if CurrentIndex < 0 then begin
      TargetIndex := 0;
    end else begin
      TargetIndex := CurrentIndex + 1;
    end;
  end else begin
    Exit;
  end;
  if (TargetIndex < 0) or (TargetIndex >= lvTopics.Items.Count) then begin
    Exit;
  end;
  TargetItem := lvTopics.Items[TargetIndex];
  for Index := 0 to lvTopics.Items.Count - 1 do begin
    lvTopics.Items[Index].Selected := False;
  end;
  TargetItem.Selected := True;
  TargetItem.Focused := True;
  TargetItem.MakeVisible(False);
  lvTopicsClick(lvTopics);
end;

procedure TfrmTopics.lvTopicsClick(Sender: TObject);
var
  RestoreIndex: Integer;
  ErrorText: string;
  ListItem: TListItem;
  Status, TargetPropertyID, PreviousPropertyID: string;
  TopicData: TTopicListItemData;
  Modified: Boolean;
begin
  if Patient.DFN = '' then begin
    Exit;
  end;
  ListItem := lvTopics.Selected;
  if TopicEditorActive then begin
    if (ListItem = nil) or (ListItem.Data = nil) or
       (TTopicListItemData(ListItem.Data).PropertyID = FCurrentTopicPropertyID) then begin
      Exit;
    end;
    TargetPropertyID := TTopicListItemData(ListItem.Data).PropertyID;
    PreviousPropertyID := FCurrentTopicPropertyID;
    ListItem.Selected := False;
    for RestoreIndex := 0 to lvTopics.Items.Count - 1 do begin
      if (lvTopics.Items[RestoreIndex].Data <> nil) and
         (TTopicListItemData(lvTopics.Items[RestoreIndex].Data).PropertyID = PreviousPropertyID) then begin
        lvTopics.Items[RestoreIndex].Selected := True;
        lvTopics.Items[RestoreIndex].Focused := True;
        Break;
      end;
    end;
    if MessageDlg('Save the current editor text and change topics?' + sLineBreak + sLineBreak +
      'Choose No to keep editing the current topic.', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then begin
      Exit;
    end;
    if not SaveTopicEntry(False) then begin
      Exit;
    end;
    ListItem := nil;
    for RestoreIndex := 0 to lvTopics.Items.Count - 1 do begin
      if (lvTopics.Items[RestoreIndex].Data <> nil) and
         (TTopicListItemData(lvTopics.Items[RestoreIndex].Data).PropertyID = TargetPropertyID) then begin
        ListItem := lvTopics.Items[RestoreIndex];
        ListItem.Selected := True;
        ListItem.Focused := True;
        Break;
      end;
    end;
    if not Assigned(ListItem) then begin
      Exit;
    end;
  end;
  if (ListItem = nil) or (ListItem.Data = nil) then begin
    FCurrentTopicEntries.Clear;
    FTopicDataTables.Clear;
    FCurrentTopicName := '';
    FCurrentTopicPropertyID := '';
    FPendingTopicEntryID := '';
    ClearTopicEntryEditor;
    btnAddAssocTable.Enabled := False;
    wbDisplayPrior.Navigate('about:blank');
    wbShowCurated.Navigate('about:blank');
    DisplayTopicDataHTML;
    Exit;
  end;
  ClearTopicEntryEditor;
  TopicData := TTopicListItemData(ListItem.Data);
  if TopicData.PropertyID <> FCurrentTopicPropertyID then begin
    FTopicDataTables.Clear;
    DisplayTopicDataHTML;
  end;
  FCurrentTopicEntries.Clear;
  FCurrentTopicName := '';
  FCurrentTopicPropertyID := '';
  FPendingTopicEntryID := '';
  btnNewFMDTEntry.Enabled := False;
  btnAddAssocTable.Enabled := False;
  Status := Get1Topic(FCurrentTopicEntries, TopicData.PropertyID, 0, 9999999, FIndividualTopicsMenuItem.Checked);
  if Piece(Status, '^', 1) = '1' then begin
    FCurrentTopicName := TopicData.TopicName;
    FCurrentTopicPropertyID := TopicData.PropertyID;
    btnNewFMDTEntry.Enabled := True;
    btnAddAssocTable.Enabled := True;
    LoadTopicDataTables(FCurrentTopicEntries);
    FPendingTopicEntryID := FindLatestTopicEntryID(FCurrentTopicEntries);
    DisplayTopicHTML(BuildTopicHTML(FCurrentTopicEntries, FCurrentTopicName));
    DisplayCuratedTopic;
  end else begin
    ErrorText := Piece(Status, '^', 2);
    if ErrorText = '' then begin
      ErrorText := 'The topic could not be retrieved.';
    end;
    DisplayTopicHTML('<html><body><h1>' + HTMLEncode(ListItem.Caption, Modified) + '</h1><p>' +
      HTMLEncode(ErrorText, Modified) + '</p></body></html>');
    wbShowCurated.Navigate('about:blank');
  end;
end;

procedure TfrmTopics.wbDisplayPriorDocumentComplete(Sender: TObject; const pDisp: IDispatch; const URL: OleVariant);
begin
  WritePendingTopicHTML;
end;

procedure TfrmTopics.wbTopicDataDocumentComplete(Sender: TObject; const pDisp: IDispatch; const URL: OleVariant);
begin
  UpdateTopicsRightColors;
end;

procedure TfrmTopics.wbTopicDataBeforeNavigate2(ASender: TObject; const pDisp: IDispatch; const URL, Flags, TargetFrameName, PostData, Headers: OleVariant; var Cancel: WordBool);
var
  ActionName: string;
  ActionParam: string;
  ActionURL: string;
begin
  ActionURL := URL;
  ActionURL := StringReplace(ActionURL, '%5E', '^', [rfReplaceAll, rfIgnoreCase]);
  ActionName := Piece(Piece(ActionURL, '^', 1), ':', 2);
  ActionParam := Piece(ActionURL, '^', 2);
  if ActionName = 'TopicTableDelete' then begin
    Cancel := True;
    DeleteTopicDataTable(ActionParam);
  end;
  if ActionName = 'TopicTableEdit' then begin
    Cancel := True;
    EditTopicDataTable(ActionParam);
  end;
end;

procedure TfrmTopics.wbDisplayPriorBeforeNavigate2(ASender: TObject; const pDisp: IDispatch; const URL, Flags, TargetFrameName, PostData, Headers: OleVariant; var Cancel: WordBool);
var
  ActionName: string;
  ActionParam: string;
  ActionURL: string;
begin
  ActionURL := URL;
  ActionURL := StringReplace(ActionURL, '%5E', '^', [rfReplaceAll, rfIgnoreCase]);
  ActionName := Piece(Piece(ActionURL, '^', 1), ':', 2);
  ActionParam := Piece(ActionURL, '^', 2);
  if ActionName = 'TopicUnlink' then begin
    Cancel := True;
    if MessageDlg('Unlink this topic from its destination?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then begin
      if TopicEditorActive then begin
        if not SaveTopicEntry(True) then begin
          Exit;
        end;
      end;
      ActionURL := UnlinkTopic(Piece(ActionParam, '~', 1), Piece(ActionParam, '~', 2));
      if Piece(ActionURL, '^', 1) = '1' then begin
        RefreshTopicList;
      end else begin
        MessageDlg(Piece(ActionURL, '^', 2), mtError, [mbOK], 0);
      end;
    end;
    Exit;
  end;
  if ActionName = 'TopicDocument' then begin
    Cancel := True;
    NavigateToDocument(ActionParam);
  end;
  if ActionName = 'TopicEntry' then begin
    Cancel := True;
    ScrollTopicEntryIntoView(ActionParam);
  end;
  if ActionName = 'TopicEntryHidden' then begin
    Cancel := True;
    ToggleTopicEntryHidden(ActionParam);
  end;
  if ActionName = 'TopicEntryEdit' then begin
    Cancel := True;
    EditCurrentTopicEntry(ActionParam);
  end;
  if ActionName = 'TopicEntryDelete' then begin
    Cancel := True;
    DeleteCurrentTopicEntry(ActionParam);
  end;
  if ActionName = 'TopicDelete' then begin
    Cancel := True;
    DeleteSelectedTopic;
  end;
end;

procedure TfrmTopics.NavigateToDocument(const DocumentIEN: string);
begin
  // Future Topics document navigation will be implemented here.
end;

procedure TfrmTopics.ScrollTopicEntryIntoView(const EntryID: string);
var
  Document: IHTMLDocument3;
  EntryElement: IHTMLElement;
begin
  if not Assigned(wbDisplayPrior.Document) then begin
    Exit;
  end;
  Document := wbDisplayPrior.Document as IHTMLDocument3;
  if not Assigned(Document) then begin
    Exit;
  end;
  EntryElement := Document.getElementById(EntryID);
  if Assigned(EntryElement) then begin
    EntryElement.scrollIntoView(True);
  end;
end;

function TfrmTopics.CursorOverControl(AControl: TControl): Boolean;
var
  CursorPos: TPoint;
begin
  GetCursorPos(CursorPos);
  CursorPos := AControl.Parent.ScreenToClient(CursorPos);
  Result := PtInRect(AControl.BoundsRect, CursorPos);
end;

procedure TfrmTopics.ConfigureTopicsElsewhereMouseDown(AParent: TWinControl);
var
  Child: TControl;
  Index: Integer;
begin
  TControlCracker(AParent).OnMouseDown := pnlTopicsElsewhereMouseDown;
  for Index := 0 to AParent.ControlCount - 1 do begin
    Child := AParent.Controls[Index];
    if Child is TWinControl then begin
      ConfigureTopicsElsewhereMouseDown(TWinControl(Child));
    end else begin
      TControlCracker(Child).OnMouseDown := pnlTopicsElsewhereMouseDown;
    end;
  end;
end;

procedure TfrmTopics.CloseTopicsLeftWithoutDelay;
begin
  timTopicsLeftCollapse.Enabled := False;
  if FTopicsLeftPinned then begin
    Exit;
  end;
  SetTopicsLeftOpen(False);
end;

procedure TfrmTopics.HideTopicsLeftHandle;
begin
  timHideTopicsLeftHandle.Enabled := False;
  btnTopicsLeftHandle.Visible := False;
  splTopicsLeft.Color := clBtnFace;
end;

procedure TfrmTopics.PositionTopicsLeftHandle;
begin
  btnTopicsLeftHandle.Left := splTopicsLeft.Left - (btnTopicsLeftHandle.Width div 2) + (splTopicsLeft.Width div 2);
  btnTopicsLeftHandle.Top := (pnlTopicsLeft.Height - btnTopicsLeftHandle.Height) div 2;
  btnTopicsLeftHandle.BringToFront;
  PositionTopicsLeftPin;
end;

procedure TfrmTopics.PositionTopicsLeftPin;
begin
  btnTopicsLeftPin.Left := splTopicsLeft.Left - (btnTopicsLeftPin.Width div 2) + (splTopicsLeft.Width div 2);
  btnTopicsLeftPin.Top := splTopicsLeft.Top + splTopicsLeft.Height - btnTopicsLeftPin.Height;
  btnTopicsLeftPin.BringToFront;
end;

procedure TfrmTopics.PositionTopicsRightHandle;
begin
  btnTopicsRightHandle.Left := splTopicsRight.Left - (btnTopicsRightHandle.Width div 2) + (splTopicsRight.Width div 2);
  btnTopicsRightHandle.Top := (pnlTopicsRight.Height - btnTopicsRightHandle.Height) div 2;
  btnTopicsRightHandle.BringToFront;
end;

procedure TfrmTopics.QueueTopicsLeftCollapse;
begin
  if FTopicsLeftPinned then begin
    Exit;
  end;
  timTopicsLeftCollapse.Enabled := False;
  timTopicsLeftCollapse.Enabled := True;
end;

procedure TfrmTopics.NormalizeTopicsLeftPaneWidths;
begin
  if FTopicsLeftOpenWidth < splTopicsLeft.MinSize + TOPICS_LEFT_PANE_MINIMUM_WIDTH_GAP then begin
    FTopicsLeftOpenWidth := splTopicsLeft.MinSize + TOPICS_LEFT_PANE_MINIMUM_WIDTH_GAP;
  end;
  if FTopicsLeftClosedWidth < splTopicsLeft.MinSize then begin
    FTopicsLeftClosedWidth := splTopicsLeft.MinSize;
  end;
  if FTopicsLeftClosedWidth > FTopicsLeftOpenWidth - TOPICS_LEFT_PANE_MINIMUM_WIDTH_GAP then begin
    FTopicsLeftClosedWidth := FTopicsLeftOpenWidth - TOPICS_LEFT_PANE_MINIMUM_WIDTH_GAP;
  end;
end;

procedure TfrmTopics.NormalizeTopicsRightPaneWidths;
begin
  if FTopicsRightOpenWidth < splTopicsRight.MinSize + TOPICS_RIGHT_PANE_MINIMUM_WIDTH_GAP then begin
    FTopicsRightOpenWidth := splTopicsRight.MinSize + TOPICS_RIGHT_PANE_MINIMUM_WIDTH_GAP;
  end;
  if FTopicsRightClosedWidth < splTopicsRight.MinSize then begin
    FTopicsRightClosedWidth := splTopicsRight.MinSize;
  end;
  if FTopicsRightClosedWidth > FTopicsRightOpenWidth - TOPICS_RIGHT_PANE_MINIMUM_WIDTH_GAP then begin
    FTopicsRightClosedWidth := FTopicsRightOpenWidth - TOPICS_RIGHT_PANE_MINIMUM_WIDTH_GAP;
  end;
end;

procedure TfrmTopics.QueueHideTopicsLeftHandle;
begin
  if FTopicsLeftPinned then begin
    Exit;
  end;
  timHideTopicsLeftHandle.Enabled := False;
  timHideTopicsLeftHandle.Enabled := True;
end;

procedure TfrmTopics.SetTopicsLeftOpen(Value: Boolean);
begin
  if FTopicsLeftOpen = Value then begin
    Exit;
  end;
  FTopicsLeftOpen := Value;
  UpdateTopicListColors;
  FTopicsLeftAnimationStartWidth := pnlTopicsLeft.Width;
  if FTopicsLeftOpen then begin
    FTopicsLeftAnimationTargetWidth := FTopicsLeftOpenWidth;
  end else begin
    FTopicsLeftAnimationTargetWidth := FTopicsLeftClosedWidth;
  end;
  FTopicsLeftAnimationStep := 0;
  FTopicsLeftAnimating := FTopicsLeftAnimationStartWidth <> FTopicsLeftAnimationTargetWidth;
  UpdateTopicsLeftHandleGlyph;
  PositionTopicsLeftHandle;
  timTopicsLeftAnimate.Enabled := FTopicsLeftAnimating;
end;

procedure TfrmTopics.SetTopicsRightOpen(Value: Boolean);
begin
  if FTopicsRightOpen = Value then begin
    Exit;
  end;
  NormalizeTopicsRightPaneWidths;
  pnlTopicsRight.Constraints.MinWidth := FTopicsRightClosedWidth;
  FTopicsRightOpen := Value;
  if FTopicsLoaded then begin
    uTMGOptions.WriteBool(TOPICS_RIGHT_OPEN_KEY, FTopicsRightOpen);
  end;
  UpdateTopicsRightColors;
  FTopicsRightAnimationStartWidth := pnlTopicsRight.Width;
  if FTopicsRightOpen then begin
    FTopicsRightAnimationTargetWidth := FTopicsRightOpenWidth;
  end else begin
    FTopicsRightAnimationTargetWidth := FTopicsRightClosedWidth;
  end;
  FTopicsRightAnimationStep := 0;
  FTopicsRightAnimating := FTopicsRightAnimationStartWidth <> FTopicsRightAnimationTargetWidth;
  UpdateTopicsRightHandleGlyph;
  PositionTopicsRightHandle;
  timTopicsRightAnimate.Enabled := FTopicsRightAnimating;
end;

procedure TfrmTopics.ShowTopicsLeftHandle;
begin
  timHideTopicsLeftHandle.Enabled := False;
  PositionTopicsLeftHandle;
  UpdateTopicsLeftHandleGlyph;
  btnTopicsLeftHandle.Visible := True;
  splTopicsLeft.Color := clSkyBlue;
end;

procedure TfrmTopics.splTopicsLeftMoved(Sender: TObject);
begin
  if FTopicsLeftAnimating then begin
    Exit;
  end;
  if FTopicsLeftOpen then begin
    FTopicsLeftOpenWidth := pnlTopicsLeft.Width;
  end else begin
    FTopicsLeftClosedWidth := pnlTopicsLeft.Width;
  end;
  NormalizeTopicsLeftPaneWidths;
  if FTopicsLeftOpen and (pnlTopicsLeft.Width <> FTopicsLeftOpenWidth) then begin
    pnlTopicsLeft.Width := FTopicsLeftOpenWidth;
  end;
  if FTopicsLoaded then begin
    uTMGOptions.WriteInteger(TOPICS_LEFT_OPEN_SIZE_KEY, FTopicsLeftOpenWidth);
    uTMGOptions.WriteInteger(TOPICS_LEFT_CLOSED_SIZE_KEY, FTopicsLeftClosedWidth);
  end;
  PositionTopicsLeftHandle;
end;

procedure TfrmTopics.splTopicsRightMoved(Sender: TObject);
begin
  if FTopicsRightAnimating then begin
    Exit;
  end;
  if FTopicsRightOpen then begin
    FTopicsRightOpenWidth := pnlTopicsRight.Width;
  end else begin
    FTopicsRightClosedWidth := pnlTopicsRight.Width;
  end;
  NormalizeTopicsRightPaneWidths;
  pnlTopicsRight.Constraints.MinWidth := FTopicsRightClosedWidth;
  if FTopicsRightOpen then begin
    if pnlTopicsRight.Width <> FTopicsRightOpenWidth then begin
      pnlTopicsRight.Width := FTopicsRightOpenWidth;
    end;
  end else begin
    if pnlTopicsRight.Width <> FTopicsRightClosedWidth then begin
      pnlTopicsRight.Width := FTopicsRightClosedWidth;
    end;
  end;
  if FTopicsLoaded then begin
    uTMGOptions.WriteInteger(TOPICS_RIGHT_OPEN_SIZE_KEY, FTopicsRightOpenWidth);
    uTMGOptions.WriteInteger(TOPICS_RIGHT_CLOSED_SIZE_KEY, FTopicsRightClosedWidth);
  end;
  PositionTopicsRightHandle;
end;

procedure TfrmTopics.Splitter1Moved(Sender: TObject);
begin
  UpdateCenterPanelConstraints;
  if (not FTopicsLoaded) or (not FCuratedPaneOpen) then begin
    Exit;
  end;
  uTMGOptions.WriteInteger(TOPICS_CENTER_TOP_HEIGHT_KEY, pnlCenterTop.Height);
end;

procedure TfrmTopics.Splitter2Moved(Sender: TObject);
begin
  UpdateCenterPanelConstraints;
end;

procedure TfrmTopics.UpdateCenterPanelConstraints;
var
  MaximumBottomHeight: Integer;
  MaximumTopHeight: Integer;
  MinimumMiddleHeight: Integer;
begin
  if FCuratedPaneOpen then begin
    MinimumMiddleHeight := TOPICS_CENTER_MIDDLE_MINIMUM_HEIGHT;
  end else begin
    MinimumMiddleHeight := pnlCenterMiddleBanner.Height + TOPICS_CENTER_MIDDLE_COLLAPSED_BROWSER_HEIGHT;
  end;
  pnlCenterMiddle.Constraints.MinHeight := MinimumMiddleHeight;
  MaximumTopHeight := pnlTopicsCenter.ClientHeight - pnlCenterBottom.Height -
    Splitter1.Height - Splitter2.Height - MinimumMiddleHeight;
  if MaximumTopHeight < 1 then begin
    MaximumTopHeight := 1;
  end;
  if not FCuratedPaneOpen then begin
    pnlCenterTop.Height := MaximumTopHeight;
  end else if pnlCenterTop.Height > MaximumTopHeight then begin
    pnlCenterTop.Height := MaximumTopHeight;
  end;
  MaximumBottomHeight := pnlTopicsCenter.ClientHeight - pnlCenterTop.Height -
    Splitter1.Height - Splitter2.Height - MinimumMiddleHeight;
  if MaximumBottomHeight < 1 then begin
    MaximumBottomHeight := 1;
  end;
  if pnlCenterBottom.Height > MaximumBottomHeight then begin
    pnlCenterBottom.Height := MaximumBottomHeight;
  end;
end;

procedure TfrmTopics.SetCuratedPaneOpen(ShouldOpen: Boolean);
begin
  if FCuratedPaneOpen = ShouldOpen then begin
    Exit;
  end;
  if not ShouldOpen then begin
    FCuratedPaneTopHeight := pnlCenterTop.Height;
  end;
  FCuratedPaneOpen := ShouldOpen;
  if FCuratedPaneOpen then begin
    pnlCenterTop.Height := FCuratedPaneTopHeight;
  end;
  UpdateCenterPanelConstraints;
  UpdateOpenCloseCuratedGlyph;
  if FTopicsLoaded then begin
    uTMGOptions.WriteBool(TOPICS_CENTER_MIDDLE_OPEN_KEY, FCuratedPaneOpen);
  end;
end;

procedure TfrmTopics.UpdateOpenCloseCuratedGlyph;
begin
  if FCuratedPaneOpen then begin
    if FCuratedPaneButtonHovered then begin
      btnOpenCloseCurated.ImageIndex := 1;
    end else begin
      btnOpenCloseCurated.ImageIndex := 0;
    end;
  end else begin
    if FCuratedPaneButtonHovered then begin
      btnOpenCloseCurated.ImageIndex := 3;
    end else begin
      btnOpenCloseCurated.ImageIndex := 2;
    end;
  end;
end;

procedure TfrmTopics.btnOpenCloseCuratedClick(Sender: TObject);
begin
  SetCuratedPaneOpen(not FCuratedPaneOpen);
end;

procedure TfrmTopics.btnOpenCloseCuratedMouseEnter(Sender: TObject);
begin
  FCuratedPaneButtonHovered := True;
  UpdateOpenCloseCuratedGlyph;
end;

procedure TfrmTopics.btnOpenCloseCuratedMouseLeave(Sender: TObject);
begin
  FCuratedPaneButtonHovered := False;
  UpdateOpenCloseCuratedGlyph;
end;

procedure TfrmTopics.pnlTopicsLeftMouseEnter(Sender: TObject);
begin
  if FTopicsLeftPinned then begin
    Exit;
  end;
  timTopicsLeftCollapse.Enabled := False;
  SetTopicsLeftOpen(True);
end;

procedure TfrmTopics.pnlTopicsLeftMouseLeave(Sender: TObject);
begin
  if FTopicsLeftPinned then begin
    Exit;
  end;
  QueueTopicsLeftCollapse;
end;

procedure TfrmTopics.splTopicsLeftMouseEnter(Sender: TObject);
begin
  if FTopicsLeftPinned then begin
    Exit;
  end;
  timTopicsLeftCollapse.Enabled := False;
  ShowTopicsLeftHandle;
end;

procedure TfrmTopics.splTopicsLeftMouseLeave(Sender: TObject);
begin
  if FTopicsLeftPinned then begin
    Exit;
  end;
  QueueTopicsLeftCollapse;
  QueueHideTopicsLeftHandle;
end;

procedure TfrmTopics.btnTopicsLeftHandleClick(Sender: TObject);
begin
  if FTopicsLeftPinned then begin
    Exit;
  end;
  SetTopicsLeftOpen(not FTopicsLeftOpen);
  ShowTopicsLeftHandle;
end;

procedure TfrmTopics.btnTopicsRightHandleClick(Sender: TObject);
begin
  SetTopicsRightOpen(not FTopicsRightOpen);
end;

procedure TfrmTopics.btnTopicsLeftPinClick(Sender: TObject);
begin
  FTopicsLeftPinned := not FTopicsLeftPinned;
  timTopicsLeftCollapse.Enabled := False;
  timHideTopicsLeftHandle.Enabled := False;
  if FTopicsLeftPinned then begin
    timTopicsLeftAnimate.Enabled := False;
    if FTopicsLeftAnimating then begin
      pnlTopicsLeft.Width := FTopicsLeftAnimationTargetWidth;
    end;
    FTopicsLeftAnimating := False;
    PositionTopicsLeftHandle;
    HideTopicsLeftHandle;
  end;
  UpdateTopicsLeftPinGlyph;
end;

procedure TfrmTopics.btnTopicsLeftHandleMouseEnter(Sender: TObject);
begin
  if FTopicsLeftPinned then begin
    Exit;
  end;
  timTopicsLeftCollapse.Enabled := False;
  timHideTopicsLeftHandle.Enabled := False;
  splTopicsLeft.Color := clSkyBlue;
end;

procedure TfrmTopics.btnTopicsLeftHandleMouseLeave(Sender: TObject);
begin
  if FTopicsLeftPinned then begin
    Exit;
  end;
  QueueTopicsLeftCollapse;
  QueueHideTopicsLeftHandle;
end;

procedure TfrmTopics.timTopicsLeftCollapseTimer(Sender: TObject);
var
  MousePosition: TPoint;
begin
  if FTopicsLeftPinned then begin
    timTopicsLeftCollapse.Enabled := False;
    Exit;
  end;
  if GetCapture <> 0 then begin
    Exit;
  end;
  if CursorOverControl(pnlTopicsLeft) or CursorOverControl(splTopicsLeft) or CursorOverControl(btnTopicsLeftHandle) or CursorOverControl(btnTopicsLeftPin) then begin
    Exit;
  end;
  MousePosition := ScreenToClient(Mouse.CursorPos);
  if MousePosition.X < splTopicsLeft.Left + splTopicsLeft.Width + TOPICS_LEFT_COLLAPSE_RIGHT_DISTANCE then begin
    Exit;
  end;
  timTopicsLeftCollapse.Enabled := False;
  SetTopicsLeftOpen(False);
end;

procedure TfrmTopics.timTopicsLeftAnimateTimer(Sender: TObject);
begin
  Inc(FTopicsLeftAnimationStep);
  pnlTopicsLeft.Width := FTopicsLeftAnimationStartWidth +
    ((FTopicsLeftAnimationTargetWidth - FTopicsLeftAnimationStartWidth) * FTopicsLeftAnimationStep div TOPICS_PANE_ANIMATION_STEPS);
  PositionTopicsLeftHandle;
  if FTopicsLeftAnimationStep >= TOPICS_PANE_ANIMATION_STEPS then begin
    pnlTopicsLeft.Width := FTopicsLeftAnimationTargetWidth;
    FTopicsLeftAnimating := False;
    timTopicsLeftAnimate.Enabled := False;
    PositionTopicsLeftHandle;
  end;
end;

procedure TfrmTopics.timTopicsRightAnimateTimer(Sender: TObject);
begin
  Inc(FTopicsRightAnimationStep);
  pnlTopicsRight.Width := FTopicsRightAnimationStartWidth +
    ((FTopicsRightAnimationTargetWidth - FTopicsRightAnimationStartWidth) * FTopicsRightAnimationStep div TOPICS_PANE_ANIMATION_STEPS);
  PositionTopicsRightHandle;
  if FTopicsRightAnimationStep >= TOPICS_PANE_ANIMATION_STEPS then begin
    pnlTopicsRight.Width := FTopicsRightAnimationTargetWidth;
    FTopicsRightAnimating := False;
    timTopicsRightAnimate.Enabled := False;
    PositionTopicsRightHandle;
  end;
end;

procedure TfrmTopics.timHideTopicsLeftHandleTimer(Sender: TObject);
begin
  if CursorOverControl(splTopicsLeft) or CursorOverControl(btnTopicsLeftHandle) then begin
    Exit;
  end;
  HideTopicsLeftHandle;
end;

procedure TfrmTopics.UpdateTopicsLeftHandleGlyph;
var
  Bitmap: TBitmap;
  ImageIndex: Integer;
begin
  if FTopicsLeftOpen then begin
    ImageIndex := 1;
  end else begin
    ImageIndex := 0;
  end;
  if FTopicsLeftOpen then begin
    btnTopicsLeftHandle.LoadGlyph(ImageCollection1, TOPICS_IMAGE_ARROW_LEFT);
  end else begin
    btnTopicsLeftHandle.LoadGlyph(ImageCollection1, TOPICS_IMAGE_ARROW_RIGHT);
  end;
  Bitmap := TBitmap.Create;
  try
    Bitmap.SetSize(TfrmFrame(Owner).ImageListSplitterHandle.Width, TfrmFrame(Owner).ImageListSplitterHandle.Height);
    TfrmFrame(Owner).ImageListSplitterHandle.GetBitmap(ImageIndex, Bitmap);
  finally
    Bitmap.Free;
  end;
end;

procedure TfrmTopics.UpdateTopicsLeftPinGlyph;
begin
  if FTopicsLeftPinned then begin
    btnTopicsLeftPin.LoadGlyph(ImageCollection1, TOPICS_IMAGE_PIN_DOWN_RED);
  end else begin
    btnTopicsLeftPin.LoadGlyph(ImageCollection1, TOPICS_IMAGE_PIN_UP_BLUE);
  end;
end;

procedure TfrmTopics.UpdateTopicsRightHandleGlyph;
var
  Bitmap: TBitmap;
  ImageIndex: Integer;
begin
  if FTopicsRightOpen then begin
    ImageIndex := 0;
  end else begin
    ImageIndex := 1;
  end;
  if FTopicsRightOpen then begin
    btnTopicsRightHandle.LoadGlyph(ImageCollection1, TOPICS_IMAGE_ARROW_RIGHT);
  end else begin
    btnTopicsRightHandle.LoadGlyph(ImageCollection1, TOPICS_IMAGE_ARROW_LEFT);
  end;
  Bitmap := TBitmap.Create;
  try
    Bitmap.SetSize(TfrmFrame(Owner).ImageListSplitterHandle.Width, TfrmFrame(Owner).ImageListSplitterHandle.Height);
    TfrmFrame(Owner).ImageListSplitterHandle.GetBitmap(ImageIndex, Bitmap);
  finally
    Bitmap.Free;
  end;
end;

procedure TfrmTopics.pnlTopicsElsewhereMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  CloseTopicsLeftWithoutDelay;
end;

end.
