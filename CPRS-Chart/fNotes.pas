unit fNotes;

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


{$O-}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  fHSplit, StdCtrls, ExtCtrls, Menus, ComCtrls, ORCtrls, ORFn, uConst, ORDtTm,
  uPCE, ORClasses, fDrawers, ImgList, rTIU, uTIU, uDocTree, fRptBox, fPrintList,
  fNoteST, ORNet, fNoteSTStop, fBase508Form, VA508AccessibilityManager,
  SHDocVw,                                            //kt 9/11
  buttons,                                            //kt 9/11
  TMGHTML2,Trpcb,                                     //kt 9/11
  WinMsgLog,                                          //kt 8/16
//kt //codex original -->   uNoteComponents,                                    //kt 4/15
  uTRecStrList,                                       //kt //codex 8/14/26
  Vcl.Imaging.pngimage,                               //kt 12/28/21 //kt //codex 11/29/26
  rFileTransferU, uImages,ShellApi,                   //kt 10/27/20
  System.UITypes,                                     //kt 7/30/26
  System.Types,                                       //kt 7/30/26
  TMG_WIA_TLB,
  fNotesLoading, //tmg   5/6/22
  MSHTML,  //tmg
  fNoteTOC, //tmg 1/23/24
  OleCtrls, ToolWin, VA508ImageListLabeler, System.ImageList;

type
  TEditModes = (emNone,emText,emHTML);                //kt 9/11
  TViewModes = (vmEdit,vmView,vmText,vmHTML);         //kt 9/11
  TViewModeSet = Set of TViewModes;                   //kt 9/11
  TEncViewModes = (emExpand,emShort);                 //5/15/25
  THandleLooseDoc = (hlMoveToScan,hlDelete,hlMoveToTIU);
  TNoteVerbs = (nvNone,nvNoteSelect);
  TTOCLocation = (toclInside,toclOutside);
  TNoteMedicationChange = record //kt //codex 12/21/26
    BeforeText, AfterText: string; //kt //codex 12/21/26
    OriginalLine, EditedLine: Integer; //kt //codex 12/21/26
  end; //kt //codex 12/21/26

  TNoteMedicationUpdate = record //kt //codex 12/21/26
    //kt //codex original --> Table, Row: IHTMLElement;
    TableID, Text: string; //kt //codex 12/21/26
    RowIndex: Integer; //kt //codex 12/21/26
    RemoveRow: Boolean; //kt //codex 12/21/26
  end; //kt //codex 12/21/26

  TEditableNoteTable = record //kt //codex 12/20/26 -- begin mod --
    ID: string;
    Name: string;
  end; //kt //codex 12/20/26 -- end mod --

const
  vmHTML_MODE : array [false..true] of TViewModes = (vmText,vmHTML); //kt 9/11
  emHTML_MODE : array [false..true] of TEditModes = (emText,emHTML); //kt 9/11

  //kt
  HTML_TARGET_DX   = 'DX_Target';
  HTML_TARGET_MDM  = 'MDM_Target';
  HTML_TARGET_LABS = 'lab_target';
  HTML_TARGET_PROCS = 'PROC_target';


type
  TfrmNotes = class(TfrmHSplit)
    mnuNotes: TMainMenu;
    mnuView: TMenuItem;
    mnuViewChart: TMenuItem;
    mnuChartReports: TMenuItem;
    mnuChartLabs: TMenuItem;
    mnuChartDCSumm: TMenuItem;
    mnuChartCslts: TMenuItem;
    mnuChartNotes: TMenuItem;
    mnuChartOrders: TMenuItem;
    mnuChartMeds: TMenuItem;
    mnuChartProbs: TMenuItem;
    mnuChartCover: TMenuItem;
    Z1: TMenuItem;
    mnuViewDetail: TMenuItem;
    mnuAct: TMenuItem;
    mnuActNew: TMenuItem;
    Z2: TMenuItem;
    mnuActSave: TMenuItem;
    mnuActDelete: TMenuItem;
    mnuActEdit: TMenuItem;
    mnuActSign: TMenuItem;
    mnuActAddend: TMenuItem;
    lblNotes: TOROffsetLabel;
    pnlRead: TPanel;
    lblTitle: TOROffsetLabel;
    memNote: TRichEdit;
    pnlWrite: TPanel;
    memNewNote: TRichEdit;
    Z3: TMenuItem;
    mnuViewAll: TMenuItem;
    mnuViewByAuthor: TMenuItem;
    mnuViewByDate: TMenuItem;
    mnuViewUncosigned: TMenuItem;
    mnuViewUnsigned: TMenuItem;
    mnuActSignList: TMenuItem;
    cmdNewNote: TORAlignButton;
    cmdPCE: TORAlignButton;
    lblSpace1: TLabel;
    popNoteMemo: TPopupMenu;
    popNoteMemoCut: TMenuItem;
    popNoteMemoCopy: TMenuItem;
    popNoteMemoPaste: TMenuItem;
    popNoteTablesToHTML: TMenuItem; //kt //codex 12/14/26
    popNoteTablesToText: TMenuItem; //kt //codex 12/14/26
    Z10: TMenuItem;
    popNoteMemoSignList: TMenuItem;
    popNoteMemoDelete: TMenuItem;
    popNoteMemoEdit: TMenuItem;
    popNoteMemoSave: TMenuItem;
    popNoteMemoSign: TMenuItem;
    popNoteList: TPopupMenu;
    popNoteListAll: TMenuItem;
    popNoteListByAuthor: TMenuItem;
    popNoteListByDate: TMenuItem;
    popNoteListUncosigned: TMenuItem;
    popNoteListUnsigned: TMenuItem;
    sptVert: TSplitter;
    memPCEShow: TRichEdit;
    mnuActIdentifyAddlSigners: TMenuItem;
    popNoteMemoAddlSign: TMenuItem;
    Z11: TMenuItem;
    popNoteMemoSpell: TMenuItem;
    popNoteMemoGrammar: TMenuItem;
    mnuViewCustom: TMenuItem;
    N1: TMenuItem;
    mnuViewSaveAsDefault: TMenuItem;
    ReturntoDefault1: TMenuItem;
    pnlDrawers: TPanel;
    splDrawers: TSplitter;
    popNoteMemoTemplate: TMenuItem;
    Z12: TMenuItem;
    mnuOptions: TMenuItem;
    mnuEditTemplates: TMenuItem;
    mnuNewTemplate: TMenuItem;
    N2: TMenuItem;
    mnuEditSharedTemplates: TMenuItem;
    mnuNewSharedTemplate: TMenuItem;
    popNoteMemoAddend: TMenuItem;
    pnlFields: TPanel;
    lblNewTitle: TStaticText;
    lblRefDate: TStaticText;
    lblAuthor: TStaticText;
    lblVisit: TStaticText;
    lblCosigner: TStaticText;
    cmdChange: TButton;
    lblSubject: TStaticText;
    txtSubject: TCaptionEdit;
    timAutoSave: TTimer;
    popNoteMemoPaste2: TMenuItem;
    popNoteMemoReformat: TMenuItem;
    Z4: TMenuItem;
    mnuActChange: TMenuItem;
    mnuActLoadBoiler: TMenuItem;
    bvlNewTitle: TBevel;
    popNoteMemoSaveContinue: TMenuItem;
    N3: TMenuItem;
    mnuEditDialgFields: TMenuItem;
    tvNotes: TORTreeView;
    sptList: TSplitter;
    N4: TMenuItem;
    popNoteListExpandSelected: TMenuItem;
    popNoteListExpandAll: TMenuItem;
    popNoteListCollapseSelected: TMenuItem;
    popNoteListCollapseAll: TMenuItem;
    popNoteListCustom: TMenuItem;
    mnuActDetachFromIDParent: TMenuItem;
    N5: TMenuItem;
    popNoteListDetachFromIDParent: TMenuItem;
    popNoteListAddIDEntry: TMenuItem;
    mnuActAddIDEntry: TMenuItem;
    mnuIconLegend: TMenuItem;
    N6: TMenuItem;
    popNoteMemoFind: TMenuItem;
    dlgFindText: TFindDialog;
    dlgReplaceText: TReplaceDialog;
    popNoteMemoReplace: TMenuItem;
    N7: TMenuItem;
    mnuChartSurgery: TMenuItem;
    mnuActAttachtoIDParent: TMenuItem;
    popNoteListAttachtoIDParent: TMenuItem;
    N8: TMenuItem;
    popNoteMemoPreview: TMenuItem;
    popNoteMemoInsTemplate: TMenuItem;
    popNoteMemoEncounter: TMenuItem;
    mnuSearchForText: TMenuItem;
    popSearchForText: TMenuItem;
    mnuViewInformation: TMenuItem;
    mnuViewDemo: TMenuItem;
    mnuViewVisits: TMenuItem;
    mnuViewPrimaryCare: TMenuItem;
    mnuViewMyHealtheVet: TMenuItem;
    mnuInsurance: TMenuItem;
    mnuViewFlags: TMenuItem;
    mnuViewReminders: TMenuItem;
    mnuViewRemoteData: TMenuItem;
    mnuViewPostings: TMenuItem;
    popNoteMemoViewCslt: TMenuItem;
    mnuEncounter: TMenuItem;
    imgLblNotes: TVA508ImageListLabeler;
    imgLblImages: TVA508ImageListLabeler;
    mnuSearchNotes: TMenuItem;
    popNoteMemoProcess: TMenuItem;
    pnlTop: TPanel;
    popNoteMemoLinkToConsult: TMenuItem;
    btnHideTitle: TSpeedButton;
    btnAddHide: TSpeedButton;
    AddUniversalImage: TMenuItem;
    btnZoomOut: TSpeedButton;
    btnEditZoomIn: TSpeedButton;
    btnEditNormalZoom: TSpeedButton;
    btnEditZoomOut: TSpeedButton;
    mnuQuickSearchTemplates: TMenuItem;
    N9: TMenuItem;
    mnuHideTitle: TMenuItem;
//kt //codex original -->     popAddComponent: TMenuItem;
    pnlHtmlViewer: TPanel;                           //kt 9/11
    pnlTextWrite: TPanel;                            //kt 9/11
    popNoteMemoHTMLFormat: TMenuItem;                //kt 9/11
    pnlHTMLWrite: TPanel;                            //kt 9/11
    pnlHTMLEdit: TPanel;                             //kt 9/11
    ToolBar: TToolBar;                               //kt 9/11
    btnSignEditedNote: TSpeedButton; //kt //codex 12/4/26
    cbFontNames: TComboBox;                          //kt 9/11
    cbFontSize: TComboBox;                           //kt 9/11
    btnFonts: TSpeedButton;                          //kt 9/11
    btnItalic: TSpeedButton;                         //kt 9/11
    btnBold: TSpeedButton;                           //kt 9/11
    btnUnderline: TSpeedButton;                      //kt 9/11
    btnBullets: TSpeedButton;                        //kt 9/11
    btnNumbers: TSpeedButton;                        //kt 9/11
    btnLeftAlign: TSpeedButton;                      //kt 9/11
    btnCenterAlign: TSpeedButton;                    //kt 9/11
    btnRightAlign: TSpeedButton;                     //kt 9/11
    btnMoreIndent: TSpeedButton;                     //kt 9/11
    btnLessIndent: TSpeedButton;                     //kt 9/11
    btnTextColor: TSpeedButton;                      //kt 9/11
    btnBackColor: TSpeedButton;                      //kt 9/11
    btnImage: TSpeedButton;                          //kt 9/11
    popupAddImage: TPopupMenu;                       //kt 9/11
    mnuSelectExistingImage: TMenuItem;               //kt 9/11
    mnuAddNewImage: TMenuItem;                       //kt 9/11
    pnlSort: TPanel;	                               //kt 3/14
    btnSortAuthor: TSpeedButton;                     //kt 3/14
    btnSortLocation: TSpeedButton;                   //kt 3/14
    btnSortTitle: TSpeedButton;                      //kt 3/14
    btnSortDate: TSpeedButton;                       //kt 3/14
    btnSortNone: TSpeedButton;                       //kt 3/14
    pnlHtmlView: TPanel;                             //kt 6/14
    lblZoom: TLabel;                                 //kt 6/14
    btnZoomIn: TSpeedButton;                         //kt 6/14
    btnZoomNormal: TSpeedButton;                     //kt 6/14
    pnlVewToolBar: TPanel;                           //kt
    btnDelete: TSpeedButton;                         //kt
    popNoteMemoViewHTMLSource: TMenuItem;            //kt
    popEditEncounterElementsMenu: TPopupMenu;        //kt
    popEditEncounterElements: TMenuItem;
    btnSearchNotes: TSpeedButton;
    ViewWindowsMessages1: TMenuItem;
    btnSave: TBitBtn;
    btnAdminDocs: TSpeedButton;
    btnShiftEnter: TSpeedButton;
    popNotePasteHTML: TMenuItem;
    popNoteMacro: TMenuItem;
    N10: TMenuItem;
    mnuLooseInChartDelete: TMenuItem;
    mnuLooseInChartMoveScanned: TMenuItem;
    mnuLooseInChartMoveTIU: TMenuItem;
    mnuLaunchMDM: TMenuItem;
    mnuLooseDelete: TMenuItem;
    mnuLooseDocToScanned: TMenuItem;
    mnuLooseDocToTIUNote: TMenuItem;
    popNoteViewInBrowser: TMenuItem;
    popNoteOpenSnapshot: TMenuItem; //kt //codex 11/20/26
    mnuMoveToLoose: TMenuItem;
    popNoteViewInBrowser2: TMenuItem;
    mnuViewThisScanInBrowser: TMenuItem;
    btnRotateCW: TSpeedButton;
    btnRotateCCW: TSpeedButton;
    Label1: TLabel;
    mnuViewLast100: TMenuItem;
    mnuLooseDocHandler: TMenuItem;
    mnuLaunchEncounter: TMenuItem;
    mnuSetToLooseNote: TMenuItem;
    mnuSetToUnsignedNote: TMenuItem;
    mnuChartSetToLooseNote: TMenuItem;
    mnuChartSetToUnsignedNote: TMenuItem;
    ViewThisToc: TMenuItem;
    TOCImages: TImageList;
    btnOpenTOC: TSpeedButton;
    btnOpenTOC2: TSpeedButton;
    timRunMDM: TTimer;
//kt //codex original -->     btnOpenEnc: TSpeedButton; //kt //codex 11/23/26
    btnOpenEnc: TBitBtn; //kt //codex 11/23/26
    MultiLooseDocHandler: TMenuItem;
    btnSignDocument: TSpeedButton;
    btnDelDocument: TSpeedButton;
    btnSaveDocument: TSpeedButton;
    btnAddendDocument: TSpeedButton;
    btnEditDocument: TSpeedButton;
    btnAddSigner: TSpeedButton; //kt //codex 11/21/26
    procedure sptVertMoved(Sender: TObject);
    procedure btnOpenEncClick(Sender: TObject);
    procedure memPCEShowResizeRequest(Sender: TObject; Rect: TRect);
    procedure timRunMDMTimer(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure btnOpenTOCClick(Sender: TObject);
    procedure ViewThisTocClick(Sender: TObject);
    procedure mnuChartSetToUnsignedNoteClick(Sender: TObject);
    procedure mnuChartSetToLooseNoteClick(Sender: TObject);
    procedure mnuSetToUnsignedNoteClick(Sender: TObject);
    procedure mnuSetToLooseNoteClick(Sender: TObject);
    procedure tvNotesChanging(Sender: TObject; Node: TTreeNode; var AllowChange: Boolean); //kt 5/23/23
    procedure mnuLaunchEncounterClick(Sender: TObject);   //kt 4/23
    procedure mnuLooseDocHandlerClick(Sender: TObject);
    procedure mnuViewLast100Click(Sender: TObject);
    procedure btnRotateCCWClick(Sender: TObject);
    procedure btnRotateCWClick(Sender: TObject);
    procedure popNoteViewInBrowser2Click(Sender: TObject);
    procedure mnuMoveToLooseClick(Sender: TObject);
    procedure popNoteViewInBrowserClick(Sender: TObject);
    procedure popNoteOpenSnapshotClick(Sender: TObject); //kt //codex 11/20/26
    procedure mnuLooseInChartMoveTIUClick(Sender: TObject);
    procedure mnuLooseInChartMoveScannedClick(Sender: TObject);
    procedure mnuActClick(Sender: TObject);
    procedure mnuLaunchMDMClick(Sender: TObject);
    procedure mnuLooseInChartDeleteClick(Sender: TObject);
    procedure popNotePasteHTMLClick(Sender: TObject);
    procedure btnShiftEnterClick(Sender: TObject);
    procedure btnLineFeedClick(Sender: TObject);
    procedure btnAdminDocsClick(Sender: TObject);
    procedure chkHideAdminClick(Sender: TObject);
    procedure btnSaveClick(Sender: TObject);
    procedure ViewWindowsMessages1Click(Sender: TObject);
    procedure popEditEncounterElementsClick(Sender: TObject);   //kt added 5/16/16
    procedure popNoteMemoViewHTMLSourceClick(Sender: TObject);  //kt added 3/16
    procedure btnEditZoomOutClick(Sender: TObject);
    procedure btnEditZoomNormalClick(Sender: TObject);
    procedure btnEditZoomInClick(Sender: TObject);
    procedure tvNotesCustomDrawItem(Sender: TCustomTreeView; Node: TTreeNode; State: TCustomDrawState; var DefaultDraw: Boolean);  //kt 6/15
//kt //codex original -->     procedure popAddComponentClick(Sender: TObject);
    procedure mnuHideTitleClick(Sender: TObject);
    procedure mnuQuickSearchTemplatesClick(Sender: TObject);
    procedure btnZoomInClick(Sender: TObject);
    procedure btnZoomNormalClick(Sender: TObject);
    procedure btnZoomOutClick(Sender: TObject);
    procedure AddUniversalImageClick(Sender: TObject);
    procedure btnAddHideClick(Sender: TObject);
    procedure btnHideTitleClick(Sender: TObject);
    procedure popNoteMemoProcessClick(Sender: TObject);
    procedure mnuChartTabClick(Sender: TObject);
    procedure pnlRightResize(Sender: TObject);
    procedure cmdNewNoteClick(Sender: TObject);
    procedure mnuActNewClick(Sender: TObject);
    procedure mnuActAddIDEntryClick(Sender: TObject);
    procedure mnuActSaveClick(Sender: TObject);
    procedure NoteToolbarActionClick(Sender: TObject); //kt //codex 11/21/26
    procedure mnuViewClick(Sender: TObject);
    procedure mnuActAddendClick(Sender: TObject);
    procedure mnuActDetachFromIDParentClick(Sender: TObject);
    procedure mnuActSignListClick(Sender: TObject);
    procedure mnuActDeleteClick(Sender: TObject);
    procedure mnuActEditClick(Sender: TObject);
    procedure mnuActSignClick(Sender: TObject);
    procedure cmdPCEClick(Sender: TObject);
    procedure popNoteMemoCutClick(Sender: TObject);
    procedure popNoteMemoCopyClick(Sender: TObject);
    procedure popNoteMemoPasteClick(Sender: TObject);
    procedure popNoteMemoPopup(Sender: TObject);
    procedure popNoteConvertTablesClick(Sender: TObject); //kt //codex 12/14/26
    procedure pnlWriteResize(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure mnuViewDetailClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure mnuActIdentifyAddlSignersClick(Sender: TObject);
    procedure popNoteMemoAddlSignClick(Sender: TObject);
    procedure popNoteMemoSpellClick(Sender: TObject);
    procedure popNoteMemoGrammarClick(Sender: TObject);
    procedure mnuViewSaveAsDefaultClick(Sender: TObject);
    procedure mnuViewReturntoDefaultClick(Sender: TObject);
    procedure popNoteMemoTemplateClick(Sender: TObject);
    procedure mnuEditTemplatesClick(Sender: TObject);
    procedure mnuNewTemplateClick(Sender: TObject);
    procedure mnuEditSharedTemplatesClick(Sender: TObject);
    procedure mnuNewSharedTemplateClick(Sender: TObject);
    procedure mnuOptionsClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure cmdChangeClick(Sender: TObject);
    procedure pnlFieldsResize(Sender: TObject);
    procedure timAutoSaveTimer(Sender: TObject);
    procedure memNewNoteChange(Sender: TObject);
    procedure popNoteMemoReformatClick(Sender: TObject);
    procedure mnuActChangeClick(Sender: TObject);
    procedure mnuActLoadBoilerClick(Sender: TObject);
    procedure popNoteMemoSaveContinueClick(Sender: TObject);
    procedure mnuEditDialgFieldsClick(Sender: TObject);
    procedure tvNotesChange(Sender: TObject; Node: TTreeNode);
    procedure tvNotesCollapsed(Sender: TObject; Node: TTreeNode);
    procedure tvNotesExpanded(Sender: TObject; Node: TTreeNode);
    procedure tvNotesStartDrag(Sender: TObject;
      var DragObject: TDragObject);
    procedure tvNotesDragDrop(Sender, Source: TObject; X, Y: Integer);
    procedure tvNotesDragOver(Sender, Source: TObject; X, Y: Integer;
      State: TDragState; var Accept: Boolean);
    procedure popNoteListExpandAllClick(Sender: TObject);
    procedure popNoteListCollapseAllClick(Sender: TObject);
    procedure popNoteListExpandSelectedClick(Sender: TObject);
    procedure popNoteListCollapseSelectedClick(Sender: TObject);
    procedure popNoteListPopup(Sender: TObject);
    procedure mnuIconLegendClick(Sender: TObject);
    procedure popNoteMemoFindClick(Sender: TObject);
    procedure dlgFindTextFind(Sender: TObject);
    procedure popNoteMemoReplaceClick(Sender: TObject);
    procedure dlgReplaceTextReplace(Sender: TObject);
    procedure dlgReplaceTextFind(Sender: TObject);
    procedure mnuActAttachtoIDParentClick(Sender: TObject);
    procedure memNewNoteKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure sptHorzCanResize(Sender: TObject; var NewSize: Integer; var Accept: Boolean);
    procedure popNoteMemoInsTemplateClick(Sender: TObject);
    procedure popNoteMemoPreviewClick(Sender: TObject);
    procedure tvNotesExit(Sender: TObject);
    procedure pnlReadExit(Sender: TObject);
    procedure cmdNewNoteExit(Sender: TObject);
    procedure FormHide(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure memNewNoteKeyPress(Sender: TObject; var Key: Char);
    procedure memNewNoteKeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure memPCEShowExit(Sender: TObject);
    procedure cmdChangeExit(Sender: TObject);
    procedure cmdPCEExit(Sender: TObject);
    procedure ViewInfo(Sender: TObject);
    procedure mnuViewInformationClick(Sender: TObject);
    procedure popNoteMemoViewCsltClick(Sender: TObject);
    procedure btnBackColorClick(Sender: TObject);                      //kt 9/11
    procedure btnBoldClick(Sender: TObject);                           //kt 9/11
    procedure btnBulletsClick(Sender: TObject);                        //kt 9/11
    procedure btnCenterAlignClick(Sender: TObject);                    //kt 9/11
    procedure btnFontsClick(Sender: TObject);                          //kt 9/11
    procedure btnItalicClick(Sender: TObject);                         //kt 9/11
    procedure btnLeftAlignClick(Sender: TObject);                      //kt 9/11
    procedure btnLessIndentClick(Sender: TObject);                     //kt 9/11
    procedure btnMoreIndentClick(Sender: TObject);                     //kt 9/11
    procedure btnNumbersClick(Sender: TObject);                        //kt 9/11
    procedure btnRightAlignClick(Sender: TObject);                     //kt 9/11
    procedure btnTextColorClick(Sender: TObject);                      //kt 9/11
    procedure btnUnderlineClick(Sender: TObject);                      //kt 9/11
    procedure cbFontNamesChange(Sender: TObject);                      //kt 9/11
    procedure cbFontSizeChange(Sender: TObject);                       //kt 9/11
    procedure btnImageClick(Sender: TObject);                          //kt 9/11
    procedure popNoteMemoHTMLFormatClick(Sender: TObject);             //kt 9/11
    procedure mnuAddNewImageClick(Sender: TObject);                    //kt 9/11
    procedure mnuSelectExistingImageClick(Sender: TObject);            //kt 9/11
    procedure mnuSearchNotesClick(Sender: TObject);                    //kt 9/11
    procedure popNoteMemoLinkToConsultClick(Sender: TObject);          //kt 3/14
    procedure btnSortDateClick(Sender: TObject);                       //kt 3/14
    procedure btnSortNoneClick(Sender: TObject);                       //kt 3/14
    procedure btnSortLocationClick(Sender: TObject);                   //kt 3/14
    procedure btnSortAuthorClick(Sender: TObject);                     //kt 3/14
    procedure btnSortTitleClick(Sender: TObject);                      //kt 3/14
    procedure lblNotesClick(Sender: TObject);                          //kt 5/14
    procedure tvNotesDblClick(Sender: TObject);                        //kt 4/15
  private
    //kt //codex original --> FClearingForPatientClose: Boolean; //kt //codex 11/16/26
    FNavigatingTab : Boolean; //Currently Using tab to navigate
    FEditingIndex: Integer;                      // index of note being currently edited
    FEditableNoteTables: TArray<TEditableNoteTable>; //kt //codex 12/20/26
    FChanged: Boolean;                           // true if any text has changed in the note
    FEditCtrl: TCustomEdit;
    FSilent: Boolean;
    FCurrentContext: TTIUContext;
    FDefaultContext: TTIUContext;
    FOrderID: string;
    FImageFlag: TBitmap;
    FEditNote: TEditNoteRec;
    FNoteData: TRecStrList;                       //kt //codex 8/14/26
    FVerifyNoteTitle: Integer;
    FDocList: TStringList;
    FConfirmed: boolean;
    FLastNoteID: string;
    FNewIDChild: boolean;
    FPCEButtonStateIsEditing: boolean;     //kt -- was FEditingNotePCEObj
    FDeleted: boolean;
    FOldFramePnlPatientExit: TNotifyEvent;
    FOldDrawerPnlTemplatesButtonExit: TNotifyEvent;
    FOldDrawerPnlEncounterButtonExit: TNotifyEvent;
    FOldDrawerEdtSearchExit: TNotifyEvent;
    FStarting: boolean;
    FViewNote : TStringList;                        //kt 9/11
    FWarmedUp : boolean;                            //kt 9/11
    LastAuthor: Int64;                              //kt 9/11
    LastAuthorName : string;                        //kt 9/11
    FHTMLEditMode : TEditModes;                     //kt 9/11 This is the mode of the note being edited (even if not actively displayed)
    FViewMode : TViewModeSet;                       //kt 9/11 This is the status of the display
    FSortBtnGroupBy : string;                       //kt 3/14
    FSortBtnGroupManualChange : boolean;            //kt 3/14
    FNotesToHide : TStringList;                     //kt 5/14
    FHideTitleBusy : boolean;                       //kt 5/14
    //FHTMLZoomValue : integer;                     //kt 6/14 NOTE: 100 is normal
    TVDblClickPending : boolean;                    //kt 5/15
    TVChangePending : boolean;                      //kt 5/15
    TMGDebugEditLines : boolean;                    //kt 4/16
    FDesiredPCEInitialPageEditIndex : byte;         //kt 5/16
    frmWinMessageLog: TfrmWinMessageLog;            //kt 8/16 -- debugging tool
    clTMGHighlight : TColor;                        //elh 8/4/16
    clTMGHospitalColor : TColor;                    //elh 4/30/19
    boolAutosaving : Boolean;                       //elh 11/18/16
    CallBackProcs : TNotifyPCEEventList;            //kt 5/11/23  This will serve as a callback stack to achieve a pseudo-closure for a non-modal process
    InitialMDM : Boolean;                           //elh 1/23/25
    EncViewMode : TEncViewModes;                    //elh 5/15/25
    function FindMedicationTable(FinalTable: Boolean): string; //kt //codex 12/21/26
    function PrepareLinkedMedicationRows(const DFN: string; Links, Medications: TStrings; //kt //codex 12/29/26
      var Updates: TArray<TNoteMedicationUpdate>): string; //kt //codex 12/29/26
    function PrepareMedicationUpdates(const SourceID: string; Links: TStrings; //kt //codex 12/21/26
      const Changes: TArray<TNoteMedicationChange>; FinalOnly: Boolean; //kt //codex 12/21/26
      out Updates: TArray<TNoteMedicationUpdate>): string; //kt //codex 12/21/26
    procedure ApplyMedicationUpdates(const Updates: TArray<TNoteMedicationUpdate>); //kt //codex 12/21/26
    procedure HandleInsertDate(Sender: TObject);    //kt
    procedure HandleHTMLObjPaste(Sender : TObject; var AllowPaste : boolean); //kt 8/16
    function GetClipHTMLText(var szText:string):Boolean;
    procedure frmFramePnlPatientExit(Sender: TObject);
    procedure frmDrawerPnlTemplatesButtonExit(Sender: TObject);
    procedure frmDrawerPnlEncounterButtonExit(Sender: TObject);
    procedure frmDrawerEdtSearchExit(Sender: TObject);
    procedure ClearEditControls;
    procedure DoAutoSave(Suppress: integer = 1);
    function GetTitleText(AnIndex: Integer): string;
    procedure InsertAddendum;
    procedure InsertNewNote(IsIDChild: boolean; AnIDParent: integer);
    function LacksRequiredForCreate: Boolean;
    //kt //codex original --> procedure LoadForEdit;
    function LoadForEdit(OfferTakeover: Boolean): Boolean; //kt //codex 11/30/26
    function LockConsultRequest(AConsult: Integer): Boolean;
    function LockConsultRequestAndNote(AnIEN: Int64; OfferTakeover: Boolean = False): Boolean; //kt //codex 11/30/26
    function TryLockConsultRequestAndNote(AnIEN: Int64; out LockMsg: string; //kt //codex 11/30/26
      out LockedByAnotherSession: Boolean): Boolean; //kt //codex 11/30/26
    procedure RemovePCEFromChanges(IEN: Int64; AVisitStr: string = '');
    procedure SaveEditedNote(var Saved: Boolean; AltMode : boolean = false);  //kt added AltMode param  4/7/23
    procedure SetEditingIndex(const Value: Integer);
    procedure SetSubjectVisible(ShouldShow: Boolean);
    procedure ShowPCEControls(ShouldShow: Boolean);
    function StartNewEdit(NewNoteType: integer): Boolean;
    procedure UnlockConsultRequest(ANote: Int64; AConsult: Integer = 0);
    procedure ProcessNotifications;
    procedure SetViewContext(AContext: TTIUContext);
    function GetDrawers: TFrmDrawers;
    function CanFinishReminder: boolean;
    procedure DisplayPCE;
    function VerifyNoteTitle: Boolean;
    function NoteRecordAt(AnIndex: Integer): string;
    function NoteIDAt(AnIndex: Integer): string;
    function NoteIENAt(AnIndex: Integer): Int64;
    function NoteCount: Integer;                                                        //kt //codex 8/18/26
    function NoteIndexOfIEN(AnIEN: Int64): Integer;                                     //kt //codex 8/17/26
    procedure UpdateNoteRecordAt(AnIndex: Integer; const Value: string);
    procedure ClearNoteRecords;
    procedure AddNoteRecord(const Value: string);
    procedure InsertNoteRecord(AnIndex: Integer; const Value: string);
    procedure SetSelectedNoteIndex(AnIndex: Integer);
    function SelectedNoteIndex: Integer;
    function SelectedNoteRecord: string;
    function SelectedNoteID: string;
    function SelectedNoteIEN: Int64;
    function SelectAndDisplayNoteByID(const NoteID: string): Boolean;                  //kt //codex 8/17/26
    function SelectTreeNodeByID(const NoteID: string; ExpandSelection: Boolean = False): TORTreeNode; //kt //codex 8/17/26
    function SelectAndActivateTreeNodeByID(const NoteID: string; ExpandSelection: Boolean = False): Boolean; //kt //codex 8/17/26
    procedure ActivateSelectedTreeNode;                                                //kt //codex 8/17/26
    procedure DisplaySelectedNote;                                                    //kt //codex 8/17/26
    //  added for treeview
    //moved to public  procedure LoadNotes;
    //moved to public procedure UpdateTreeView(DocList: TStringList; Tree: TORTreeView);
    procedure  EnableDisableIDNotes;
    procedure ShowPCEButtons(Editing: boolean);
    procedure DoAttachIDChild(AChild, AParent: TORTreeNode);
    function SetNoteTreeLabel(AContext: TTIUContext): string;
    procedure UpdateNoteAuthor(DocInfo: string);
    procedure SetHTMLEditMode(HTMLEditMode : boolean; Quiet : Boolean=false);           //kt 9/11
    procedure ToggleHTMLEditMode;                                                       //kt 9/11
    procedure BroadcastImages(Note: TStrings);                                          //kt 9/11
    procedure ProperRepaint(Editing : Boolean);                                         //kt 9/11
    procedure SetEditorFocus;                                                           //kt 9/11
    function  EditorHasText : boolean;                                                  //kt 9/11
    procedure InsertNamedImage(FName: string);                                          //kt 9/11
    //kt 8/19/21 function HTMLResize(ImageFName:string) : string;                       //kt 9/11
    function ProcessNote(Lines : TStrings;NoteIEN: String): TStrings;                   //kt 4/13
    //kt //codex original --> function ViewTOC(Lines : TStringList): TStrings;                                    //TMG 1/23/24
    procedure SortBtnGroupClick(GroupBy : string);                                      //kt 3/14
    procedure SetSortBtnGroupDisplay(GroupBy : string);                                 //kt 3/14
    procedure DoHideTitle;                                                              //kt 5/14
    procedure FilterTitlesForHidden(TitlesList : TStringList; var HiddenCount:integer); //kt 5/14
    procedure FilterTitlesForAdmin(TitlesList : TStringList; var HiddenCount:integer);  //kt 1/17
    procedure ResetHideButton;                                                          //kt 5/14
    //procedure SetZoom(Pct : integer);                                                 //kt 6/14
    procedure AutoEditCurrent;                                                          //kt 5/15
    function SelectNoteIDViaModel(const NoteID: string): Integer;                       //kt //codex 8/14/26
    function  ChildDepth(AParent, Node : TORTreeNode) : integer;                        //kt 5/15
    function IsNonSelectableGroupNode(Node: TTreeNode): Boolean;                        //kt //codex 8/14/26
    function GetFirstSelectableNoteNode(StartNode: TTreeNode): TORTreeNode;             //kt //codex 8/14/26
//kt //codex original -->     function IsChildOfUnsigned(Node : TORTreeNode;                                      //kt 5/15
//kt //codex original -->                       UnsignedDocsNode: TORTreeNode = nil) : boolean; overload;         //kt 5/15
//kt //codex original -->     function IsChildOfUnsigned(IEN: int64;                                              //kt 5/15
//kt //codex original -->                       UnsignedDocsNode: TORTreeNode = nil) : boolean; overload;         //kt 5/15
//kt //codex original -->     function HasComponents(Node : TORTreeNode) : boolean; overload;                     //kt 5/15
//kt //codex original -->     function HasComponents(IEN: int64) : boolean; overload;                             //kt 5/15
    procedure TVNotesChangeForEdit(Node : TTreeNode);                                   //kt 5/15
//kt //codex original -->     function InsertComponent(ParentData : string; Subject : string;
//kt //codex original -->                              Lines : TStrings = nil) : string;                          //kt 5/15
//kt //codex original -->     function InsertChildDoc(DocumentType : integer;
//kt //codex original -->                             ParentData : string; DocSubject : string =  '';
//kt //codex original -->                             Lines : TStrings = nil) : string;                           //kt 5/15
    function GetEditorHTMLText : string;
    function TryGetEditorHTMLForSave(out HTML, ErrorText: string): Boolean; //kt //codex 12/20/26
    procedure RunMacro(Sender:TObject);                                                 //kt 3/16
    procedure HandleLooseDocument(LooseDocHandler:THandleLooseDoc);                     //kt 1/21
    procedure WebBrowserBeforeNavigate2(ASender: TObject; const pDisp: IDispatch; const URL, Flags, TargetFrameName, PostData, Headers: OleVariant; var Cancel: WordBool);  //TMG  4/12/22
    function FindEditableNoteTable(const HeadingID: string; out Heading: IHTMLElement): IHTMLElement; //kt //codex 12/14/26
    procedure HandleNoteTableAction(const HeadingID: string; DeleteTable: Boolean); //kt //codex 12/14/26
    function SaveNoteTableRows(const DFN, TableHeading: string; NoteIEN: Int64; //kt //codex 12/20/26
      //kt //codex original --> Changes, Updates: TStrings): string; //kt //codex 12/20/26
      //kt //codex original --> Original, Edited, Updates: TStrings): string; //kt //codex 12/23/26
      Original, Edited, SharedRows, SavedIENS, Updates: TStrings): string; //kt //codex 12/24/26
    procedure HtmlEditorClick(Sender: TObject);                                         //kt 5/22
    procedure HandleMDMClosure(Sender: TObject);                                        //kt 1/21
    procedure DoDeleteDocument(DataString : string; ItemIndex : integer; NoPrompt : boolean = false);  //kt 5/15
//kt //codex original -->     function DeleteNodeAndDocAndComps(ANode : TORTreeNode) : boolean;                   //kt 5/15
    property EditingIndex: Integer read FEditingIndex write SetEditingIndex;
    procedure UpdateEncounterInfo(AEditPCEObj, AShowPCEObj : TPCEData);                 //kt 5/11/23
    procedure UpdateEncounterInfoNonModal(AEditPCEObj, AShowPCEObj : TPCEData;
                                          CallBackProcs : TNotifyPCEEventList);         //kt 5/11/23
    procedure ChangeStatus(Status:string);                                              //7/18/23
    procedure AdjustEncButton;                                                          //5/15/25
    function IsMemoEncTooShort:boolean;                                                 //5/15/25
    procedure SetEncIcon;                                                               //5/15/25
    procedure HandleSortBy(GroupBy : string);

  public
    HtmlEditor : THtmlObj;                                                              //kt 9/11
    HtmlViewer : THtmlObj;                                                              //kt 9/11
    TMGForceSaveSwitchEdit : boolean;                                                   //kt 4/15
    frmNotesLoading : TfrmNotesLoading;                                                 //tmg 5/22
    MinDocsForProgressBar : integer;                                                    //tmg 5/22
    FromSingleNote : boolean;                                                           //ELH  10/13/23
    FetchedFileName : string;
    TOCLocation : TTOCLocation;             //TMG 2/19/24
    frmNoteTOC: TfrmNoteTOC;    //1/30/24
    FLoadingNotes: boolean;   //6/9/26 ELH added to limit user interruptions
    procedure IndexEditableNoteTables; //kt //codex 12/20/26
    function ReadMedicationTable(FinalTable: Boolean; Lines: TStrings): Boolean; //kt //codex 12/21/26
    procedure EditMedicationTable(const DFN: string; NoteIEN: Int64; FinalTable: Boolean); //kt //codex 12/21/26
    function FormatInsertedNoteTables(const HTML: string): string; //kt //codex 12/20/26
    procedure FormatPastedMedicationTables(const TemplateHTML: string); //kt //codex 12/21/26
    function ActiveTableEditIEN: Int64; //kt //codex 12/20/26
    function ApplyTableDataLinks(const DFN: string; NoteIEN: Int64; Links: TStrings; //kt //codex 12/20/26
      out ErrorText: string; const ExcludeTableID: string = ''): Boolean; //kt //codex 12/20/26
    function SetClipText(szText:string):Boolean;
    procedure SaveCurrentNote(var Saved: Boolean; AltMode : boolean = false);           //kt moved from private to public.  //kt added AltMode Param 4/7/23
    function CanReleaseEditedNote(const DFN: string; NoteIEN: Int64): Boolean; //kt //codex 11/29/26
    function ReleaseEditedNote(const DFN: string; NoteIEN: Int64): Boolean; //kt //codex 11/29/26
    function InsertText(TextToInsert:string):string;                                    //kt
    procedure UpdateTreeView(DocList: TStringList; Tree: TORTreeView);                  //kt moved from private 5/15
    procedure ReloadNotes;                                                              //kt added 4/15
    procedure InsertSavedQuickNote(const DFN: string; NoteIEN: Int64; Signed: Boolean); //kt //codex 12/7/26
    function AllowSignature(ContextChanging : boolean=false): Boolean;                  //VEFA 2/8/15  //kt 4/9/23
    //procedure TMG_CMDialogKey(var AMessage: TMessage); message CM_DIALOGKEY;          //kt 9/2016
    //kt //codex original --> procedure LoadNotes;
    procedure LoadNotes(PreferredNoteIEN: Int64 = 0; ActivateSelection: Boolean = True); //kt //codex 9/8/26
    procedure cmdPCEClickNonModal(Sender: TObject);                                     //kt 5/11/23
    function ActiveEditOf(AnIEN: Int64; ARequest: integer): Boolean;
    function AllowContextChange(var WhyNot: string): Boolean; override;
    procedure ClearPtData; override;
    //kt //codex original --> procedure ClearPtDataForClose; //kt //codex 11/16/26
    procedure InitializePatientData; //kt //codex 11/16/26
    procedure DisplayPage; override;
    procedure RequestPrint; override;
    procedure RequestMultiplePrint(AForm: TfrmPrintList);
    procedure SetFontSize(NewFontSize: Integer); override;
    procedure SaveSignItem(const ItemID, ESCode: string);
    procedure AssignRemForm;
    procedure LstNotesToPrint;
    procedure UpdateFormForInput;
    procedure RefreshImages();
    function  GetCurrentNoteID : string;                                                //kt 8/14/26
    function  ActiveEditIEN : Int64;                                                    //kt 9/11
    function  GetCurrentNoteIEN : string;                                               //kt 6/16   //This is IEN for note that has been selected in the TreeView
    function  GetSelectedNoteFMDateTime : TFMDateTime;                                  //kt 4/3
    function GetActiveEditorHTML(out HTML, ErrorText: string): Boolean;
    //kt //codex added entire function 10/27/26
    //kt //codex original --> function InsertHTMLAtTopicEnds(const TopicNames, HTMLFragments: TStrings; out ErrorText: string): Boolean;
    function InsertHTMLAtTopicEnds(const TopicNames, HTMLFragments, ReplaceFlags: TStrings; out ErrorText: string): Boolean; //kt //codex 11/3/26
    //kt //codex added entire function 10/27/26
    function SyncTopicTables(const TopicNames, TableNames, TableHTML: TStrings; out ErrorText: string): Boolean; //kt //codex 11/3/26
    function ActiveEditDateTime: TFMDateTime;                                           //kt //codex added entire function 10/27/26
    procedure SetDisplayToHTMLvsText(Mode :TViewModeSet; Lines : TStrings; ActivateOnly : boolean=False); //kt 9/11
    constructor Create(AOwner: TComponent); override;                                   //kt 9/11
    destructor Destroy; override;                                                       //kt 9/11
    procedure ExternalSign;                                                             //kt 9/11
    //kt 8/19/21 function  GetInsertHTMLName(Name: string; PropSL : TStringList = nil): string; //kt 9/11, 8/10/12
    function  GetNamedTemplateImageHTML(Name: string): string;                          //kt 9/11
    procedure ChangeToNote(IEN : String; ADFN : String = '-1');                         //kt 9/11
    function  HandleMacro(MacroName : string) : string;                                 //kt 10/14
    function  ResolveMacro(MacroName: string; Lines : TStrings): string;                //kt 10/14
    function  GetNodeByIEN(ATree : TORTreeView; IEN:String): TORTreeNode;               //kt 5/15
    procedure AddAddendum;                                                              //kt 4/15
//kt //codex original -->     function  AddComponent(ParentData : string; Subject : string = '';
//kt //codex original -->                           Lines : TStrings = nil) : string;                             //kt 4/15
//kt //codex original -->     function AddComponentAndSelect(ParentData : string; Subject : string = '';
//kt //codex original -->                                    Lines : TStrings = nil) : string;                    //kt 5/15
    procedure ContextChangeCancelled; override;                                         //kt 4/15
    function tvIndexOfIEN(IEN : string) : integer;                                      //kt 4/15
    function tvIndexOfNode(Node : TORTreeNode) : integer;                               //kt 4/15
    procedure IdentifyAddlSigners(NoteIEN : int64; ARefDate: TFMDateTime);              //kt 2/17
    function WMReplaceHTMLText(TagToReplace,ReplacementText:string;ReplaceAll: boolean = True):string;        //kt 5/9/19
    function MoveTIUToLoose(DFN,TIUIEN,Title: string; AskReTitle : boolean = true):boolean;  //kt 3/2/21
    procedure CheckForLock();                                                           //kt 11/21
    procedure RotateAllImages(TIUIEN:string;Degrees:integer;var HTML:string);           //kt 12/21
    procedure RotateImage(FileName,NewFileName:string;Degrees: integer);                //kt 12/21
    procedure RotateImagesInOneNote(Degrees:integer);                                   //kt 12/21
    procedure InsertTargetGrid(TargetName : string; SL : TStringList; var SendErrors,UnpastedHTML:string);                  //kt 3/23, 4/23
    procedure InsertMDMGrid(HTMLTable : TStringList; var SendErrors,UnpastedHTML:string);                                   //kt 3/23
    procedure InsertLabOrderTextBox(HTMLTable : TStringList;var SendErrors,UnpastedHTML:string);                           //kt 4/23
    procedure InsertDxGrid(HTMLTable : TStringList; var SendErrors,UnpastedHTML:string);                                    //kt 4/23
    procedure InsertProcsGrid(HTMLTable : TStringList; var SendErrors,UnpastedHTML:string); //kt 5/23
    function EditingNoteSelected : boolean;                                             //kt 4/23  True if current note selected is also the note currently being edited.
    function EditingNoteActive : boolean;                                               //kt 4/23  True if there currently is a note begin edited, even if user doesn't currently have it selected.
    procedure SelectCurrentEditNote;                                                    //kt 5/23
    procedure SelectNoteByIEN(NoteIEN : int64);                                         //kt 5/23
    function NonModalEncounterDialogActive(Warn : boolean = true) : boolean;                                   //kt 5/23/23
    property  OrderID: string read FOrderID;
    property  ViewMode :TViewModeSet read FViewMode;                                    //kt 9/11
    procedure JumpToText(TextToFind:string);   //1/30/24
    function JumpToTable(const TableName: string): Boolean; //kt //codex 12/20/26
    function RefreshTOC():string;
    procedure SetTOCButtonStatus(ImageNum:integer);    //2/1/24
    function PreFetchThisTOC():string;   //2/8/24
    function InEditMode:boolean;  //TMG added 6/20/24
  published
    property Drawers: TFrmDrawers read GetDrawers; // Keep Drawers published
    property HTMLEditMode: TEditModes read FHTMLEditMode;
  end;

var
  frmNotes: TfrmNotes;
  SearchTextStopFlag: Boolean;   // Text Search CQ: HDS00002856
  TMGForcePlainTextEditMode: boolean;                                                   //kt 12/27/12
  PrefetchTOC : boolean;
  AutoOpenTOC : boolean;


implementation

{$R *.DFM}

uses fFrame, fVisit, fEncnt, rCore, uCore, fNoteBA, fNoteBD, fSignItem, fEncounterFrame,
     rPCE, Clipbrd, fNoteCslt, fNotePrt, rVitals, fAddlSigners, fNoteDR, fConsults, uSpell,
     fTIUView, fTemplateEditor, uReminders, fReminderDialog, uOrders, rConsults, fReminderTree,
     fNoteProps, fNotesBP, fTemplateFieldEditor, dShared, rTemplates,
     FIconLegend, fPCEEdit, fNoteIDParents, rSurgery, uSurgery, uTemplates,
     fOptionsNotes, fImagePickExisting, fImagesMultiUse, StrUtils, uHTMLTools, fMemoEdit, fTMGPrintList , //kt
     fUploadImages, fPtDocSearch, uTMGOptions, fImages, fConsultLink, uTMGUtil, uHTMLTemplateFields,  //kt
     fTemplateDialog, DateUtils, uInit, uVA508CPRSCompatibility, VA508AccessibilityRouter,
     fNoteSelector,   //tmg  5/22/22
     MDMHelper,       //kt 12/21/20
     fMultiTIUSign,    //6/5/26
//kt //codex original -->      VAUtils;
     //kt //codex original --> VAUtils, uHTMLNoteAnalysis, System.JSON, uTMGMsg; //kt //codex 11/30/26
     VAUtils, uHTMLNoteAnalysis, System.JSON, System.Variants, uTMGMsg, fTopicTableEdit, rTableData, fMedChangeDestination; //kt //codex 12/21/26

const

  NT_NEW_NOTE = -10;                             // Holder IEN for a new note
  NT_ADDENDUM = -20;                             // Holder IEN for a new addendum

  NT_ACT_NEW_NOTE  = 2;
  NT_ACT_ADDENDUM  = 3;
  NT_ACT_EDIT_NOTE = 4;
  NT_ACT_ID_ENTRY  = 5;

  VIEW_ACTIVATE_ONLY = true; //kt 9/11
  DEFAULT_HTML_EDIT_MODE = 'Edit-in-HTML default mode';       //kt 9/11

var
  uPCEShow : TPCEData;  //PCE data that is non-editable, for display only.
  uPCEEdit : TPCEData;  //PCE data for note being edited (when relevant)
  ViewContext: Integer;
  frmDrawers: TfrmDrawers;
  uTIUContext: TTIUContext;
  ColumnToSort: Integer;
  ColumnSortForward: Boolean;
  uChanging: Boolean;
  TMGLoadingForEdit : boolean;  //kt added 11/15
  uIDNotesActive: Boolean;
  NoteTotal: string;

constructor TfrmNotes.Create(AOwner: TComponent);
//kt Added function 9/11
begin
  inherited Create(AOwner);
  FViewNote := TStringList.Create;
  FNoteData := TRecStrList.Create; //kt //codex 8/14/26
  TMGLoadingForEdit := false;
  MinDocsForProgressBar := uTMGOptions.ReadInteger('Threshold For TIU ProgressBar',100);
end;

destructor TfrmNotes.Destroy;
//kt Added function 9/11
begin
  FViewNote.Free;
  FNoteData.Free; //kt //codex 8/14/26
  FEditNote.Lines.Free;
  inherited Destroy;
end;
 //NoteTotal: string;


{ TPage common methods --------------------------------------------------------------------- }
procedure TfrmNotes.ContextChangeCancelled;
//kt added entire function 4/27/15
begin
  LoadNotes;
end;

function TfrmNotes.AllowContextChange(var WhyNot: string): Boolean;
var AfrmTemplateDialog : TfrmTemplateDialog; //kt 3/16
begin
  dlgFindText.CloseDialog;
  if assigned(frmNoteTOC) then begin
    frmNoteTOC.AnimateClose := False;
    SetTOCButtonStatus(1);
  end;
  Result := inherited AllowContextChange(WhyNot);  // sets result = true
  if FLoadingNotes then begin    //ELH  6/9/26
    Result := False;
    WhyNot := 'Please wait until note loading is done.';
  end;

  if Screen.ActiveForm is TfrmTemplateDialog then begin
    AfrmTemplateDialog := TfrmTemplateDialog(Screen.ActiveForm);
    //if (fsModal in frmTemplateDialog.FormState) then
    case BOOLCHAR[frmFrame.CCOWContextChanging] of
      '1': begin
             WhyNot := 'A template in progress will be aborted.  ';
             Result := False;
           end;
      '0': begin
             if WhyNot = 'COMMIT' then begin
                 FSilent := True;
                 //kt 3/16 original --> frmTemplateDialog.Silent := True;
                 AfrmTemplateDialog.Silent := True;
                 //kt 3/16 original --> frmTemplateDialog.ModalResult := mrCancel;
                 AfrmTemplateDialog.ModalResult := mrCancel;
               end;
           end;
    end; //case
  end; //kt
  if Assigned(frmRemDlg) then begin
    case BOOLCHAR[frmFrame.CCOWContextChanging] of
      '1': begin
             WhyNot := 'All current reminder processing information will be discarded.  ';
             Result := False;
           end;
      '0': begin
             if WhyNot = 'COMMIT' then begin
                 FSilent := True;
                 frmRemDlg.Silent := True;
                 frmRemDlg.btnCancelClick(Self);
               end;
             //agp fix for a problem with reminders not clearing out when switching patients
             if WhyNot = '' then begin
                 frmRemDlg.btnCancelClick(Self);
                 if assigned(frmRemDlg) then begin
                     result := false;
                     exit;
                   end;
                end;
           end;
    end; //case
  end;  //kt
  if EditingNoteActive then begin
    case BOOLCHAR[frmFrame.CCOWContextChanging] of
      '1': begin
             //kt if memNewNote.GetTextLen > 0 then
             if EditorHasText then   //kt 9/11
               WhyNot := WhyNot + 'A note in progress will be saved as unsigned.  '
             else
               WhyNot := WhyNot + 'An empty note in progress will be deleted.  ';
             Result := False;
           end;
      '0': begin
             if WhyNot = 'COMMIT' then FSilent := True;
             SaveCurrentNote(Result, true); //kt added 2nd param to speed up process
           end;
    end; //case
  end; //kt
  if Assigned(frmEncounterFrame) then begin
    if Screen.ActiveForm = frmEncounterFrame then
    //if (fsModal in frmEncounterFrame.FormState) then
    case BOOLCHAR[frmFrame.CCOWContextChanging] of
      '1': begin
             WhyNot := WhyNot + 'Encounter information being edited will not be saved';
             Result := False;
           end;
      '0': begin
             if WhyNot = 'COMMIT' then begin
                 FSilent := True;
                 frmEncounterFrame.Abort := False;
                 frmEncounterFrame.Cancel := True;
               end;
           end;
    end;  //case
  end;  //kt
end;

procedure TfrmNotes.LstNotesToPrint;
var
  AParentID: string;
  SavedDocID: string;
  Saved: boolean;
  UseCustomTMGMultiPrinting : boolean;
begin
  inherited;
  if not uIDNotesActive then exit;
  //original -->   if lstNotes.ItemIEN = 0 then exit;
  if SelectedNoteIEN = 0 then exit;
  //original -->   SavedDocID := lstNotes.ItemID;
  SavedDocID := SelectedNoteID;
  //kt if EditingIndex <> -1 then begin
  if EditingNoteActive then begin  //kt
    SaveCurrentNote(Saved);
    if not Saved then Exit;
    LoadNotes;
    SelectTreeNodeByID(SavedDocID);  //kt //codex 8/17/26
  end;
  if tvNotes.Selected = nil then exit;
  UseCustomTMGMultiPrinting := true;  //kt 7/18  Changed to enable new functionality.
  if UseCustomTMGMultiPrinting then begin
    AParentID := fTMGPrintList.SelectAndPrintFromTV(tvNotes, CT_NOTES)  //kt 7/23/18
  end else begin
    AParentID := frmPrintList.SelectParentFromList(tvNotes,CT_NOTES);
  end;
  if AParentID = '' then exit;
  SelectTreeNodeByID(AParentID);  //kt //codex 8/17/26
end;

procedure TfrmNotes.ClearPtData;
{ clear all controls that contain patient specific information }
begin
  inherited ClearPtData;
  //kt //codex original --> btnSignDocument.Visible := False; //kt //codex 11/19/26
  ClearEditControls;
  uChanging := True;
  tvNotes.Items.BeginUpdate;
  KilldocTreeObjects(tvNotes);
  tvNotes.Items.Clear;
  tvNotes.Items.EndUpdate;
  uChanging := False;
  ClearNoteRecords;
  memNote.Clear;
  HTMLViewer.Clear;
  HTMLEditor.Clear;
  FWarmedUp := false;
  SetDisplayToHTMLvsText([vmText,vmView], nil, VIEW_ACTIVATE_ONLY);
  ResetHideButton;
  GLOBAL_HTMLTemplateDialogsMgr.Clear;
  memPCEShow.Clear;
  uPCEShow.Clear;
  uPCEEdit.Clear;
  frmDrawers.ClearPtData;
  //kt //codex original --> frmDrawers.ResetTemplates;
  //kt //codex original --> NoteTotal := sCallV('ORCNOTE GET TOTAL', [Patient.DFN]);
//kt //codex original -->   if FClearingForPatientClose then begin //kt //codex 11/16/26
//kt //codex original -->     NoteTotal := ''; //kt //codex 11/16/26
//kt //codex original -->   end else begin //kt //codex 11/16/26
//kt //codex original -->     frmDrawers.ResetTemplates; //kt //codex 11/16/26
//kt //codex original -->     NoteTotal := sCallV('ORCNOTE GET TOTAL', [Patient.DFN]); //kt //codex 11/16/26
//kt //codex original -->   end; //kt //codex 11/16/26
//kt //codex original --> end;
//kt //codex original -->
//kt //codex original --> procedure TfrmNotes.ClearPtDataForClose;
//kt //codex original --> //kt //codex added entire procedure 11/16/26
//kt //codex original --> begin
//kt //codex original -->   FClearingForPatientClose := True;
//kt //codex original -->   try
//kt //codex original -->     ClearPtData;
//kt //codex original -->   finally
//kt //codex original -->     FClearingForPatientClose := False;
//kt //codex original -->   end;
//kt //codex original --> end;
  NoteTotal := ''; //kt //codex 11/16/26
end;

procedure TfrmNotes.InitializePatientData;
//kt //codex added entire procedure 11/16/26
begin
  frmDrawers.ResetTemplates;
  if Patient.DFN <> '' then begin
    NoteTotal := sCallV('ORCNOTE GET TOTAL', [Patient.DFN]);
  end;
end;

procedure TfrmNotes.DisplayPage;
{ causes page to be visible and conditionally executes initialization code }
begin
  inherited DisplayPage;
  frmFrame.ShowHideChartTabMenus(mnuViewChart);
  frmFrame.mnuFilePrint.Tag := CT_NOTES;
  frmFrame.mnuFilePrint.Enabled := True;
  frmFrame.mnuFilePrintSetup.Enabled := True;
  frmFrame.mnuFilePrintSelectedItems.Enabled := True;
  if InitPage then begin
    EnableDisableIDNotes;
    FDefaultContext := GetCurrentTIUContext;
    FCurrentContext := FDefaultContext;
    popNoteMemoSpell.Visible   := SpellCheckAvailable;
    popNoteMemoGrammar.Visible := popNoteMemoSpell.Visible;
    Z11.Visible                := popNoteMemoSpell.Visible;
    timAutoSave.Interval := User.AutoSave * 1000;  // convert seconds to milliseconds
    SetEqualTabStops(memNewNote);
  end;
  // to indent the right margin need to set Paragraph.RightIndent for each paragraph?
  if InitPatient and not (CallingContext = CC_NOTIFICATION) then begin
    SetViewContext(FDefaultContext);
  end;
  case CallingContext of
    CC_INIT_PATIENT:  if not InitPatient then begin
                        SetViewContext(FDefaultContext);
                      end;
    CC_NOTIFICATION:  ProcessNotifications;
  end;
end;

procedure TfrmNotes.RequestPrint;
var
  Saved: Boolean;
  SelectedIEN: Int64;
  SelectedRecord: string;
begin
  if EditingNoteSelected then begin
    SaveCurrentNote(Saved);
    if not Saved then Exit;
  end;
  SelectedIEN := SelectedNoteIEN;
  SelectedRecord := SelectedNoteRecord;
  if SelectedIEN > 0 then
    PrintNote(SelectedIEN, MakeNoteDisplayText(SelectedRecord))
  else begin
    if SelectedIEN = 0 then InfoBox(TX_NONOTE, TX_NONOTE_CAP, MB_OK);
    if SelectedIEN < 0 then InfoBox(TX_NOPRT_NEW, TX_NOPRT_NEW_CAP, MB_OK);
  end;
end;

{for printing multiple notes}
procedure TfrmNotes.RequestMultiplePrint(AForm: TfrmPrintList);
var
  NoteIEN: int64;
  i: integer;
begin
  with AForm.lbIDParents do begin
    for i := 0 to Items.Count - 1 do begin
       if Selected[i] then begin
         AForm.lbIDParents.ItemIndex := i;
         NoteIEN := ItemIEN;  //StrToInt64def(Piece(TStringList(Items.Objects[i])[0],U,1),0);
         if NoteIEN > 0 then PrintNote(NoteIEN, DisplayText[i], TRUE) else begin
           if NoteIEN = 0 then InfoBox(TX_NONOTE, TX_NONOTE_CAP, MB_OK);
           if NoteIEN < 0 then InfoBox(TX_NOPRT_NEW, TX_NOPRT_NEW_CAP, MB_OK);
         end;
        end; {if selected}
     end; {for}
  end; {with}
end;

procedure TfrmNotes.SetFontSize(NewFontSize: Integer);
{ adjusts the font size of any controls that don't have ParentFont = True }
begin
  inherited SetFontSize(NewFontSize);
  frmDrawers.Font.Size  := NewFontSize;
  SetEqualTabStops(memNewNote);
  pnlWriteResize(Self);
end;

procedure TfrmNotes.mnuChartSetToLooseNoteClick(Sender: TObject);
begin
  inherited;
  ChangeStatus('LOOSE');
end;

procedure TfrmNotes.mnuChartSetToUnsignedNoteClick(Sender: TObject);
begin
  inherited;
  ChangeStatus('UNSIGNED');
end;

procedure TfrmNotes.mnuChartTabClick(Sender: TObject);
{ reroute to Chart Tab menu of the parent form: frmFrame }
begin
  inherited;
  frmFrame.mnuChartTabClick(Sender);
end;

{ General procedures ----------------------------------------------------------------------- }

procedure TfrmNotes.ClearEditControls;
{ resets controls used for entering a new progress note }
begin
  with FEditNote do
  begin
    DocType      := 0;
    Title        := 0;
    TitleName    := '';
    DateTime     := 0;
    Author       := 0;
    AuthorName   := '';
    Cosigner     := 0;
    CosignerName := '';
    Subject      := '';
    Location     := 0;
    LocationName := '';
    PkgIEN       := 0;
    PkgPtr       := '';
    PkgRef       := '';
    NeedCPT      := False;
    Addend       := 0;
//kt //codex original -->     IsComponent  := false;  //kt added
    {LastCosigner & LastCosignerName aren't cleared because they're used as default for next note.}
    if Assigned (Lines) then Lines.Clear;
    PRF_IEN := 0;
    ActionIEN := '';
  end;
  // clear the editing controls (also clear the new labels?)
  txtSubject.Text := '';
  SearchTextStopFlag := false;
  if memNewNote <> nil then memNewNote.Clear; //CQ7012 Added test for nil
  HTMLEditor.Clear;
  HTMLViewer.Clear;
  FHTMLEditMode := emNone;
  timAutoSave.Enabled := False;
  // clear the PCE object for editing
  uPCEEdit.Clear;
  // set the tracking variables to initial state
  EditingIndex := -1;
  FChanged := False;
end;

procedure TfrmNotes.AdjustEncButton;
begin
    btnOpenEnc.Top := memPCEShow.Top+2;
    btnOpenEnc.Left := memPCEShow.Left + memPCEShow.Width - btnOpenEnc.Width - 15; //kt //codex 11/23/26
end;

function TfrmNotes.IsMemoEncTooShort:boolean;
var VisibleLines: integer;
begin
    VisibleLines := memPCEShow.ClientHeight div Abs(memPCEShow.Font.Height);
    result := memPCEShow.Lines.Count > VisibleLines;
    if result then EncViewMode:= emShort
    else EncViewMode:=emExpand;
end;

procedure TfrmNotes.SetEncIcon;
var
  Bitmap:TBitMap;
  ImageIndex:integer;
begin
  ImageIndex := strtoint(IfThen(IsMemoEncTooShort,'0','1'));
  Bitmap := TBitmap.create;
  try
    TOCImages.GetBitmap(ImageIndex, Bitmap);
//kt //codex original -->     Bitmap.SaveToFile('P:\vista\TMGCPRS_v30A_Delphi12\killthis-extracted.bmp');  //remove later!
    btnOpenEnc.Glyph.Assign(Bitmap);
//kt //codex original -->     btnOpenEnc.Glyph.SaveToFile('P:\vista\TMGCPRS_v30A_Delphi12\killthis-extracted-glyph.bmp');  //remove later!
  finally
    Bitmap.free;
  end;
  btnOpenEnc.Repaint;
end;

procedure TfrmNotes.ShowPCEControls(ShouldShow: Boolean);
begin
  sptVert.Visible    := ShouldShow;
  memPCEShow.Visible := ShouldShow;
  if(ShouldShow) then
    sptVert.Top := memPCEShow.Top - sptVert.Height;
  if (vmHTML in FViewMode) then begin
    HTMLViewer.Invalidate;
  end else begin
  memNote.Invalidate;
  end;
  Application.ProcessMessages;
  btnOpenEnc.Visible := ShouldShow;
  if ShouldShow then begin  //5/15/25
    memPCEShow.height := 45;
    AdjustEncButton;
  end;
end;

procedure TfrmNotes.DisplayPCE;
{ displays PCE information if appropriate & enables/disabled editing of PCE data }
var
  EnableList, ShowList: TDrawers;
  VitalStr:   TStringlist;
  NoPCE:      boolean;
  ActionSts: TActionRec;
  AnIEN: integer;
begin
  memPCEShow.Clear;
  if EditingNoteSelected then begin
    uPCEEdit.AddStrData(memPCEShow.Lines);
    NoPCE := (memPCEShow.Lines.Count = 0);
    VitalStr  := TStringList.create;
    try
      GetVitalsFromDate(VitalStr, uPCEEdit);
      uPCEEdit.AddVitalData(VitalStr, memPCEShow.Lines);
    finally
      VitalStr.free;
    end;
    ShowPCEButtons(TRUE);
    ShowPCEControls(cmdPCE.Enabled or (memPCEShow.Lines.Count > 0));
    if(NoPCE and memPCEShow.Visible) then
      memPCEShow.Lines.Insert(0, TX_NOPCE);
    memPCEShow.SelStart := 0;
    SendMessage(memPCEShow.Handle, EM_LINESCROLL, 0, -SendMessage(memPCEShow.Handle, EM_GETFIRSTVISIBLELINE, 0, 0)); //kt //codex 11/23/26

    if(InteractiveRemindersActive) then begin
      if(GetReminderStatus = rsNone) then begin
        EnableList := [odTemplates]
      end else begin
        if FutureEncounter(uPCEEdit) then begin
          EnableList := [odTemplates];
          ShowList := [odTemplates];
        end else begin
          EnableList := [odTemplates, odReminders];
          ShowList := [odTemplates, odReminders];
        end;
      end;
    end else begin
      EnableList := [odTemplates];
      ShowList := [odTemplates];
    end;

    if AtFPGLoc() then begin
      ShowList := ShowList + [odProblems]; EnableList := EnableList + [odProblems]; //kt added 6/15
    end;
    frmDrawers.DisplayDrawers(TRUE, EnableList, ShowList);
  end else begin  //i.e. NOT editing (lstNotes.ItemIndex <> EditingIndex)
    ShowPCEButtons(FALSE);
    frmDrawers.DisplayDrawers(TRUE, [odTemplates], [odTemplates]);
    AnIEN := SelectedNoteIEN;
    ActOnDocument(ActionSts, AnIEN, 'VIEW');
    if ActionSts.Success then begin
      StatusText('Retrieving encounter information...');
      uPCEShow.NoteDateTime := GetSelectedNoteFMDateTime; //kt MakeFMDateTime(Piece(lstNotes.Items[lstNotes.ItemIndex], U, 3));  //uPCEShow.NoteDateTime
      uPCEShow.PCEForNote(AnIEN, uPCEEdit);  //uPCEShow.PCEForNote
      uPCEShow.AddStrData(memPCEShow.Lines); //uPCEShow.AddStrData
      NoPCE := (memPCEShow.Lines.Count = 0);
      VitalStr  := TStringList.create;
      try
        GetVitalsFromNote(VitalStr, uPCEShow, AnIEN);
        uPCEShow.AddVitalData(VitalStr, memPCEShow.Lines); //uPCEShow.AddVitalData
      finally
        VitalStr.free;
      end;
      ShowPCEControls(memPCEShow.Lines.Count > 0);   //This will enable PCE display window, if there is anything to show.
      if(NoPCE and memPCEShow.Visible) then
        memPCEShow.Lines.Insert(0, TX_NOPCE);
      memPCEShow.SelStart := 0;
      SendMessage(memPCEShow.Handle, EM_LINESCROLL, 0, -SendMessage(memPCEShow.Handle, EM_GETFIRSTVISIBLELINE, 0, 0)); //kt //codex 11/23/26
      StatusText('');
    end else begin
      ShowPCEControls(FALSE);
    end;
  end; //if ItemIndex
  mnuEncounter.Enabled := cmdPCE.Visible;
end;

{ supporting calls for writing notes }

function TfrmNotes.GetTitleText(AnIndex: Integer): string;
{ returns non-tabbed text for the title of a note given the ItemIndex in lstNotes }
var
  NoteText: string;
  AuthorInfo: string; //kt //codex 8/18/26
begin
  NoteText := NoteRecordAt(AnIndex);
  AuthorInfo := Piece(NoteText, U, 5); //kt //codex 8/18/26
  Result := FormatFMDateTime('mmm dd,yy', MakeFMDateTime(Piece(NoteText, U, 3))) +
            '  ' + Piece(NoteText, U, 2) + ', ' + Piece(NoteText, U, 6) + ', ' +
            Piece(AuthorInfo, ';', 2) //kt //codex 8/18/26
end;

function TfrmNotes.LacksRequiredForCreate: Boolean;
{ determines if the fields required to create the note are present }
var
  CurTitle: Integer;
begin
  Result := False;
  with FEditNote do
  begin
    if Title <= 0    then Result := True;
    if Author <= 0   then Result := True;
    if DateTime <= 0 then Result := True;
    if IsConsultTitle(Title) and (PkgIEN = 0) then Result := True;
    if IsSurgeryTitle(Title) and (PkgIEN = 0) then Result := True;
    if IsPRFTitle(Title) and (PRF_IEN = 0) and (not DocType = TYP_ADDENDUM) then Result := True;
    if (DocType = TYP_ADDENDUM) then begin
      if AskCosignerForDocument(Addend, Author, DateTime) and (Cosigner <= 0) then Result := True;
    end else begin
      if Title > 0 then CurTitle := Title else CurTitle := DocType;
      if AskCosignerForTitle(CurTitle, Author, DateTime) and (Cosigner <= 0) then Result := True;
    end;
  end;
end;

procedure TfrmNotes.lblNotesClick(Sender: TObject);
//kt added
begin
  inherited;
  //MessageDlg('Here I could adjust the number of notes shown', mtInformation, [mbOK],0);
  mnuViewClick(mnuViewCustom);
end;

function TfrmNotes.VerifyNoteTitle: Boolean;
const
  VNT_UNKNOWN = 0;
  VNT_NO      = 1;
  VNT_YES     = 2;
var
  AParam: string;
begin
  if FVerifyNoteTitle = VNT_UNKNOWN then begin
    AParam := GetUserParam('ORWOR VERIFY NOTE TITLE');
    if AParam = '1' then FVerifyNoteTitle := VNT_YES else FVerifyNoteTitle := VNT_NO;
  end;
  Result := FVerifyNoteTitle = VNT_YES;
end;

procedure TfrmNotes.SetSubjectVisible(ShouldShow: Boolean);
{ hide/show subject & resize panel accordingly - leave 6 pixel margin above memNewNote }
begin
  if ShouldShow then begin
    lblSubject.Visible := True;
    txtSubject.Visible := True;
    pnlFields.Height   := txtSubject.Top + txtSubject.Height + 6;
  end else begin
    lblSubject.Visible := False;
    txtSubject.Visible := False;
    pnlFields.Height   := lblVisit.Top + lblVisit.Height + 6;
  end;
end;

{ consult request and note locking }

function TfrmNotes.LockConsultRequest(AConsult: Integer): Boolean;
{ returns true if consult successfully locked }
begin
  // *** I'm not sure about the FOrderID field - if the user is editing one note and
  //     deletes another, FOrderID will be for editing note, then delete note, then null
  Result := True;
  FOrderID := GetConsultOrderIEN(AConsult);
  if (FOrderID <> '') and (FOrderID = frmConsults.OrderID) then begin
    InfoBox(TX_ORDER_LOCKED, TC_ORDER_LOCKED, MB_OK);
    Result := False;
    Exit;
  end;
  if (FOrderId <> '') then
    if not OrderCanBeLocked(FOrderID) then Result := False;
  if not Result then FOrderID := '';
end;

function TfrmNotes.LockConsultRequestAndNote(AnIEN: Int64; OfferTakeover: Boolean): Boolean;
//kt //codex 11/30/26 -- begin mod --
{ returns true if note and associated request successfully locked }
var
  LockMsg, DFN: string;
  LockedByAnotherSession: Boolean;
  ActionSts: TActionRec;
begin
  Result := TryLockConsultRequestAndNote(AnIEN, LockMsg, LockedByAnotherSession);
  if Result or (LockMsg = '') then begin
    Exit;
  end;
  if not OfferTakeover or not LockedByAnotherSession then begin
    InfoBox(LockMsg, TC_NO_LOCK, MB_OK);
    Exit;
  end;

  DFN := Patient.DFN;
  if not RequestNoteAccess(DFN, AnIEN, LockMsg) then begin
    Exit;
  end;
  ActOnDocument(ActionSts, AnIEN, 'EDIT RECORD');
  if not NoteAccessContextValid(DFN, AnIEN) then begin
    Exit;
  end;
  if not ActionSts.Success then begin
    InfoBox(ActionSts.Reason, TX_IN_AUTH, MB_OK);
    Exit;
  end;

  Result := TryLockConsultRequestAndNote(AnIEN, LockMsg, LockedByAnotherSession);
  if not Result and (LockMsg <> '') then begin
    InfoBox(LockMsg, TC_NO_LOCK, MB_OK);
  end;
end; //kt //codex 11/30/26 -- end mod --

function TfrmNotes.TryLockConsultRequestAndNote(AnIEN: Int64; out LockMsg: string;
  out LockedByAnotherSession: Boolean): Boolean;
//kt //codex added entire function 11/30/26
var
  AConsult: Integer;
  x: string;
begin
  LockMsg := '';
  LockedByAnotherSession := False;
  Result := True;
  AConsult := 0;
  if frmConsults.ActiveEditOf(AnIEN) then begin
    InfoBox(TX_ORDER_LOCKED, TC_ORDER_LOCKED, MB_OK);
    Result := False;
    Exit;
  end;
  if Changes.Exist(CH_DOC, IntToStr(AnIEN)) then begin
    Exit;  // already locked
  end;
  // try to lock the consult request first, if there is one
  if IsConsultTitle(TitleForNote(AnIEN)) then begin
    //original -->     x := GetPackageRefForNote(lstNotes.ItemIEN);
    x := GetPackageRefForNote(AnIEN);
    AConsult := PieceAsIntDef(x, ';', 1, 0); //kt //codex 8/18/26
    Result := LockConsultRequest(AConsult);
  end;
  if not Result then begin
    Exit;
  end;
  Result := False;
  try
    LockDocument(AnIEN, LockMsg, LockedByAnotherSession);
    Result := LockMsg = '';
  finally
    if not Result and (AConsult > 0) then begin
      UnlockOrderIfAble(FOrderID);
      FOrderID := '';
    end;
  end;
end;

procedure TfrmNotes.UnlockConsultRequest(ANote: Int64; AConsult: Integer = 0);
begin
  if AConsult = 0 then AConsult := GetConsultIENForNote(ANote);
  if AConsult <= 0 then exit;
  FOrderID := GetConsultOrderIEN(AConsult);
  UnlockOrderIfAble(FOrderID);
  FOrderID := '';
end;

function TfrmNotes.ActiveEditIEN : Int64;
//kt added entire function
begin
  if EditingNoteActive then Result := NoteIENAt(EditingIndex)  //kt
  else Result := 0;
end;

function TfrmNotes.GetCurrentNoteIEN : string;
//kt added entire function   06/16
var SelNode: TORTreeNode;
begin
  SelNode := TORTreeNode(tvNotes.Selected);
  if assigned(SelNode) then begin
    Result := piece(SelNode.StringData,U,1);
  end else begin
    Result := '0';
  end;
end;

function TfrmNotes.GetCurrentNoteID: string;
begin
  Result := SelectedNoteID;
end;

function TfrmNotes.GetSelectedNoteFMDateTime : TFMDateTime;
var
  s : string;
begin
  //original -->   s := lstNotes.Items[lstNotes.ItemIndex];
  s := SelectedNoteRecord;
  Result := MakeFMDateTime(Piece(s, U, 3));
end;

function TfrmNotes.ActiveEditOf(AnIEN: Int64; ARequest: integer): Boolean;
begin
  Result := False;
  if not EditingNoteActive then exit; //kt
  if NoteIENAt(EditingIndex) = AnIEN then begin
    Result := True;
    Exit;
  end;
  with FEditNote do if (PkgIEN = ARequest) and (PkgPtr = PKG_CONSULTS) then Result := True;
end;

{ create, edit & save notes }

procedure TfrmNotes.InsertNewNote(IsIDChild: boolean; AnIDParent: integer);
{ creates the editing context for a new progress note & inserts stub into top of view list }
var
  EnableAutosave, HaveRequired: Boolean;
  CreatedNote: TCreatedDoc;
  TmpBoilerPlate: TStringList;
  tmpNode: TTreeNode;
  x, WhyNot, DocInfo: string;
  tempPos : integer;            //kt 9/11
  Mode : TViewModeSet;          //kt 9/11
  BoilerplateIsHTML : boolean;  //kt 9/11
  Highlight : string; //11/4/21
begin
  if frmFrame.Timedout then Exit;

  FNewIDChild := IsIDChild;
  EnableAutosave := FALSE;
  TmpBoilerPlate := nil;
  try
    ClearEditControls;
    FEditNote.Lines.Free; //(done d/t full wipe-out on line below}  //kt 9/11
    FillChar(FEditNote, SizeOf(FEditNote), 0);  //v15.7
    FEditNote.Lines := TStringList.Create; //Freed in Destructor    //kt 9/11
    with FEditNote do begin
      DocType      := TYP_PROGRESS_NOTE;
      IsNewNote    := True;
      Title        := DfltNoteTitle;
      TitleName    := DfltNoteTitleName;
      if IsIDChild and (not CanTitleBeIDChild(Title, WhyNot)) then begin
        Title := 0;
        TitleName := '';
      end;
      if IsSurgeryTitle(Title) then begin   // Don't want surgery title sneaking in unchallenged
        Title := 0;
        TitleName := '';
      end;

      if AtFPGLoc() then begin
        DateTime     := Encounter.DateTime;
      end else begin
        DateTime     := FMNow;
      end;
      //kt 9/11 -- Begin addition ------------
      if LastAuthor<>0 then begin
        Author       := LastAuthor;
        AuthorName   := LastAuthorName;
      end else begin
        Author       := User.DUZ;
        AuthorName   := User.Name;
      end;
      //kt 9/11 -- End addition --------------
      Location     := Encounter.Location;
      LocationName := Encounter.LocationName;
      VisitDate    := Encounter.DateTime;
      if IsIDChild then begin
        IDParent   := AnIDParent
      end else begin
        IDParent   := 0;
      end;
      // Cosigner & PkgRef, if needed, will be set by fNoteProps
    end;
    // check to see if interaction necessary to get required fields
    GetUnresolvedConsultsInfo;
    if LacksRequiredForCreate or VerifyNoteTitle or uUnresolvedConsults.UnresolvedConsultsExist
      then HaveRequired := ExecuteNoteProperties(FEditNote, CT_NOTES, IsIDChild, FNewIDChild, '', 0)
      else HaveRequired := True;
    //kt begin addition 9/11 -----------------
    LastAuthor := FEditNote.Author;
    LastAuthorName := FEditNote.AuthorName;
    tempPos := Pos(' - ',LastAuthorName);
    if tempPos>0 then begin  //trim off title, e.g. "Jones,John - Physician
      //kt //codex original --> LastAuthorName:=UpperCase(Trim(MidStr(LastAuthorName,1,tempPos)));
      LastAuthorName:=UpperCase(Trim(Copy(LastAuthorName,1,tempPos))); //kt //codex 8/3/26
    end;
    //kt end addition 9/11 -----------------
    // lock the consult request if there is a consult
    with FEditNote do if (PkgIEN > 0) and (PkgPtr = PKG_CONSULTS) then HaveRequired := LockConsultRequest(PkgIEN);
    if HaveRequired then begin
      // set up uPCEEdit for entry of new note
      uPCEEdit.UseEncounter := True;
      uPCEEdit.NoteDateTime := FEditNote.DateTime;
      uPCEEdit.PCEForNote(USE_CURRENT_VISITSTR, uPCEShow);
      FEditNote.NeedCPT  := uPCEEdit.CPTRequired;
       // create the note
      PutNewNote(CreatedNote, FEditNote);
      uPCEEdit.NoteIEN := CreatedNote.IEN;
      if CreatedNote.IEN > 0 then LockDocument(CreatedNote.IEN, CreatedNote.ErrorText);
      if CreatedNote.ErrorText = '' then begin
        //x := $$RESOLVE^TIUSRVLO formatted string
        //7348^Note Title^3000913^NERD, YOURA  (N0165)^1329;Rich Vertigan;VERTIGAN,RICH^8E REHAB MED^complete^Adm: 11/05/98;2981105.095547^        ;^^0^^^2
        with FEditNote do begin
          HighLight    := sCallV('TMG TIU GET HIGHLIGHT',[FEditNote.Title]);  //11/4/21
          x := IntToStr(CreatedNote.IEN) + U + TitleName + U + FloatToStr(FEditNote.DateTime) + U +
               Patient.Name + U + IntToStr(Author) + ';' + AuthorName + U + LocationName + U + 'new' + U +
               U + U + U + U + U + U + U + U + '' + Highlight;   //Added Highlight  11/4/21  //TMG
          //Link Note to PRF Action
          if PRF_IEN <> 0 then begin
            if sCallV('TIU LINK TO FLAG', [CreatedNote.IEN,PRF_IEN,ActionIEN,Patient.DFN]) = '0' then begin
              ShowMsg('TIU LINK TO FLAG: FAILED');
            end;
          end;
        end;

        InsertNoteRecord(0, x);
        uChanging := True;
        tvNotes.Items.BeginUpdate;
        if IsIDChild then begin
          //kt //codex original --> tmpNode := tvNotes.FindPieceNode(IntToStr(AnIDParent), 1, U, tvNotes.Items.GetFirstNode);
          tmpNode := tvNotes.FindPieceNode(IntToStr(AnIDParent), 1, U, nil); //kt //codex 9/8/26
          tmpNode.ImageIndex := IMG_IDNOTE_OPEN;
          tmpNode.SelectedIndex := IMG_IDNOTE_OPEN;
          tmpNode := tvNotes.Items.AddChildObjectFirst(tmpNode, MakeNoteDisplayText(x), MakeNoteTreeObject(x));
          tmpNode.ImageIndex := IMG_ID_CHILD;
          tmpNode.SelectedIndex := IMG_ID_CHILD;
        end else begin
          tmpNode := tvNotes.Items.AddObjectFirst(tvNotes.Items.GetFirstNode, 'New Note in Progress',
                                                  MakeNoteTreeObject('NEW^New Note in Progress^^^^^^^^^^^%^0'));
          TORTreeNode(tmpNode).StringData := 'NEW^New Note in Progress^^^^^^^^^^^%^0';
          tmpNode.ImageIndex := IMG_TOP_LEVEL;
          tmpNode := tvNotes.Items.AddChildObjectFirst(tmpNode, MakeNoteDisplayText(x), MakeNoteTreeObject(x));
          tmpNode.ImageIndex := IMG_SINGLE;
          tmpNode.SelectedIndex := IMG_SINGLE;
        end;
        tmpNode.StateIndex := IMG_NO_IMAGES;
        TORTreeNode(tmpNode).StringData := x;
        tvNotes.Selected := tmpNode;
        tvNotes.Items.EndUpdate;
        uChanging := False;
        Changes.Add(CH_DOC, IntToStr(CreatedNote.IEN), GetTitleText(0), '', CH_SIGN_YES);
        SetSelectedNoteIndex(0);
        EditingIndex := 0;
        SetSubjectVisible(AskSubjectForNotes);
        if not assigned(TmpBoilerPlate) then
          TmpBoilerPlate := TStringList.Create;
        LoadBoilerPlate(TmpBoilerPlate, FEditNote.Title);
        FChanged := False;
        cmdChangeClick(Self); // will set captions, sign state for Changes
        if TMGForcePlainTextEditMode then begin   //kt  added block 12/27/12
          Mode := [vmEdit] + [vmHTML_MODE[False]];   //kt 12/27/12
          TMGForcePlainTextEditMode := False;
        end else begin
          Mode := [vmEdit] + [vmHTML_MODE[fOptionsNotes.DefaultEditHTMLMode]];
        end;
        SetDisplayToHTMLvsText(Mode, nil, VIEW_ACTIVATE_ONLY);
        DisplaySelectedNote;  //kt //codex 8/17/26
        if timAutoSave.Interval <> 0 then EnableAutosave := TRUE;
        if txtSubject.Visible then begin                          //kt 9/11
          txtSubject.SetFocus;                                    //kt 9/11
        end else begin                                            //kt 9/11
          SetEditorFocus; //kt memNewNote.SetFocus;               //kt 9/11
        end;                                                      //kt 9/11
      end else begin
        // if note creation failed or failed to get note lock (both unlikely), unlock consult
        with FEditNote do if (PkgIEN > 0) and (PkgPtr = PKG_CONSULTS) then UnlockConsultRequest(0, PkgIEN);
        InfoBox(CreatedNote.ErrorText, TX_CREATE_ERR, MB_OK);
        HaveRequired := False;
      end; {if CreatedNote.IEN}
    end; {if HaveRequired}
    if not HaveRequired then begin
      ClearEditControls;
      ShowPCEButtons(False);
    end;
  finally
    if assigned(TmpBoilerPlate) then begin  //will not be true if HaveRequired=false
      DocInfo := MakeXMLParamTIU(IntToStr(CreatedNote.IEN), FEditNote);
      ExecuteTemplateOrBoilerPlate(TmpBoilerPlate, FEditNote.Title, ltTitle, Self, 'Title: ' + FEditNote.TitleName, DocInfo);
      BoilerplateIsHTML := uHTMLTools.TextIsHTML(TmpBoilerPlate.Text);//kt 9/11
      FEditNote.Lines.Assign(TmpBoilerPlate);                         //kt 9/11
      if not ((vmHTML in FViewMode)) and BoilerplateIsHTML then begin //kt 9/11
        FViewMode := FViewMode - [vmText] + [vmHTML];                 //kt 9/11
      end;                                                            //kt 9/11
      SetDisplayToHTMLvsText(FViewMode,FEditNote.Lines);              //kt 9/11
      ResolveEmbeddedTemplates(GetDrawers);                           //kt 6/16
      if (vmHTML in FViewMode) then begin                             //kt 9/11
        HtmlEditor.MoveCaretToEnd;                                    //kt 9/11
        Application.ProcessMessages;                                  //kt 9/11
      end;                                                            //kt 9/11
      UpdateNoteAuthor(DocInfo);
      TmpBoilerPlate.Free;
    end;
    if EnableAutosave then begin // Don't enable autosave until after dialog fields have been resolved
      timAutoSave.Enabled := True;
    end;
  end;
  frmNotes.pnlWriteResize(Self);
  if assigned(tvNotes.Selected) then begin   //kt added this block 3/21/16
    ActivateSelectedTreeNode;  //kt //codex 8/17/26
  end;
end;

procedure TfrmNotes.SetEditorFocus;
//kt 9/11 added function
begin
  if frmFrame.ActiveTab <> CT_NOTES then exit;
  try
    if (vmHTML in FViewMode) then begin  //kt 9/11
      HtmlEditor.SetFocus;               //kt 9/11
    end else begin                       //kt 9/11
      memNewNote.SetFocus;
    end;                                 //kt 9/11
  except
    on E: Exception do begin
      // ignore error.  Info in E
    end;
  end;
end;

//kt //codex original --> function TfrmNotes.InsertComponent(ParentData : string; Subject : string; Lines : TStrings = nil) : string;
//kt //codex original --> //kt added
//kt //codex original --> //ParentData: ParentIEN8925^ParentTitle^.... (only first 2 pieces are used)
//kt //codex original --> //Result: returns datastring (IEN is piece#1) of added component.  //kt added
//kt //codex original --> begin
//kt //codex original -->   Result := InsertChildDoc(TYP_COMPONENT, ParentData, Subject, Lines);
//kt //codex original --> end;
//kt //codex original -->
//kt //codex original --> procedure TfrmNotes.InsertAddendum;
//kt //codex original --> // sets up fields of pnlWrite to write an addendum for the selected note
//kt //codex original --> begin
//kt //codex original -->   InsertChildDoc(TYP_ADDENDUM, SelectedNoteRecord);  //kt moved code to InsertChildDoc
//kt //codex original --> end;
//kt //codex original -->
//kt //codex original --> function TfrmNotes.InsertChildDoc(DocumentType : integer;
//kt //codex original -->                                   ParentData : string;
//kt //codex original -->                                   DocSubject : string =  '';
//kt //codex original -->                                   Lines : TStrings = nil) : string;
//kt //codex original --> //kt added function, starting from InsertAddendum() code, to allow calling in from both
//kt //codex original --> //   InsertAddendum and new InsertComponent
//kt //codex original --> //Input: DocumentType: should be TYP_ADDENDUM or TYP_COMPONENT
//kt //codex original --> //       ParentData: ParentIEN8925^ParentTitle^.... (only first 2 pieces are used)
//kt //codex original --> //       DocSubject: Only used when DocumentType = TYP_COMPONENT.  This is subject name for component.
//kt //codex original --> //Result: returns datastring (IEN is piece#1) of added Addendum or component.  //kt added
//kt //codex original --> { sets up fields of pnlWrite to write an addendum for the selected note }
//kt //codex original --> const
//kt //codex original -->   AS_ADDENDUM = True;
//kt //codex original -->   IS_ID_CHILD = False;
//kt //codex original --> var
//kt //codex original -->   HaveRequired:     Boolean;
//kt //codex original -->   CreatedNote:      TCreatedDoc;
//kt //codex original -->   tmpNode:          TTreeNode;
//kt //codex original -->   x:                string;
//kt //codex original -->   Mode :            TViewModeSet;          //kt 4/14
//kt //codex original -->   Name, UpName:     string;                //kt 4/15
//kt //codex original -->   ChangesMode:      integer;               //kt 4/15
//kt //codex original -->   LinkedLines:      boolean;               //kt 5/15
//kt //codex original -->   ParentIEN :       int64;                 //kt 5/15
//kt //codex original -->   ParentNode:       TORtreeNode;           //kt
//kt //codex original -->   UnsignedDocsNode: TORtreeNode;           //kt
//kt //codex original --> begin
//kt //codex original -->   Result := '';  //kt added
//kt //codex original -->   if not (DocumentType in [TYP_ADDENDUM, TYP_COMPONENT]) then exit;  //kt
//kt //codex original -->   ClearEditControls;
//kt //codex original -->   txtSubject.Text := DocSubject;  //kt added
//kt //codex original -->   ParentIEN := PieceAsInt64Def(ParentData, U, 1, 0); //kt //codex 8/18/26
//kt //codex original -->   with FEditNote do begin
//kt //codex original -->     DocType      := DocumentType;
//kt //codex original -->     IsNewNote    := False;
//kt //codex original -->     Title        := TitleForNote(ParentIEN);
//kt //codex original -->     TitleName    := Piece(ParentData, U, 2);
//kt //codex original -->     Subject      := DocSubject;
//kt //codex original -->     IsComponent  := (DocumentType = TYP_COMPONENT);  //kt
//kt //codex original -->     if DocumentType = TYP_COMPONENT then TitleName := '['+DocSubject+']';  //kt added
//kt //codex original -->     if Copy(TitleName,1,1) = '+' then TitleName := Copy(TitleName, 3, 199);
//kt //codex original -->     DateTime     := FMNow;
//kt //codex original -->     Author       := User.DUZ;
//kt //codex original -->     AuthorName   := User.Name;
//kt //codex original -->     //kt x            := GetPackageRefForNote(lstNotes.ItemIEN);
//kt //codex original -->     x            := GetPackageRefForNote(ParentIEN);     //kt
//kt //codex original -->     if not PieceEquals(x, U, 1, '-1') then begin //kt //codex 8/18/26
//kt //codex original -->       //kt PkgRef   := GetPackageRefForNote(lstNotes.ItemIEN);
//kt //codex original -->       PkgRef   := GetPackageRefForNote(ParentIEN);  //kt
//kt //codex original -->       PkgIEN   := PieceAsIntDef(PkgRef, ';', 1, 0); //kt //codex 8/18/26
//kt //codex original -->       PkgPtr   := Piece(PkgRef, ';', 2);
//kt //codex original -->     end;
//kt //codex original -->     //kt original --> Addend := lstNotes.ItemIEN;
//kt //codex original -->     Addend := ParentIEN;  //kt 5/15
//kt //codex original -->     //Lines        := memNewNote.Lines;
//kt //codex original -->     // Cosigner, if needed, will be set by fNoteProps
//kt //codex original -->     // Location info will be set after the encounter is loaded
//kt //codex original -->   end;
//kt //codex original -->   //kt Add block  5/15
//kt //codex original -->   LinkedLines := false;
//kt //codex original -->   if assigned(Lines) then begin
//kt //codex original -->     if assigned (FEditNote.Lines) then begin
//kt //codex original -->       FEditNote.Lines.Assign(Lines);
//kt //codex original -->     end else begin
//kt //codex original -->       LinkedLines := true;
//kt //codex original -->       FEditNote.Lines := Lines;    //will be unlinked to passed Lines below
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original -->   //kt end block.
//kt //codex original -->   // check to see if interaction necessary to get required fields
//kt //codex original -->   if LacksRequiredForCreate then begin
//kt //codex original -->     HaveRequired := ExecuteNoteProperties(FEditNote, CT_NOTES, IS_ID_CHILD, False, '', 0)
//kt //codex original -->   end else HaveRequired := True;
//kt //codex original -->   // lock the consult request if there is a consult
//kt //codex original -->   if HaveRequired then with FEditNote do begin
//kt //codex original -->     if (PkgIEN > 0) and (PkgPtr = PKG_CONSULTS) then HaveRequired := LockConsultRequest(PkgIEN);
//kt //codex original -->   end;
//kt //codex original -->   if HaveRequired then begin
//kt //codex original -->     uPCEEdit.NoteDateTime := FEditNote.DateTime;
//kt //codex original -->     uPCEEdit.PCEForNote(FEditNote.Addend, uPCEShow);
//kt //codex original -->     FEditNote.Location     := uPCEEdit.Location;
//kt //codex original -->     FEditNote.LocationName := ExternalName(uPCEEdit.Location, 44);
//kt //codex original -->     FEditNote.VisitDate    := uPCEEdit.DateTime;
//kt //codex original -->     if DocumentType = TYP_ADDENDUM then begin
//kt //codex original -->       PutAddendum(CreatedNote, FEditNote, FEditNote.Addend);
//kt //codex original -->     end else begin
//kt //codex original -->       PutComponent(CreatedNote, FEditNote, FEditNote.Addend);
//kt //codex original -->     end;
//kt //codex original -->     Result := IntToStr(CreatedNote.IEN); //kt added
//kt //codex original -->     uPCEEdit.NoteIEN := CreatedNote.IEN;
//kt //codex original -->     if CreatedNote.IEN > 0 then LockDocument(CreatedNote.IEN, CreatedNote.ErrorText);
//kt //codex original -->     if CreatedNote.ErrorText = '' then begin
//kt //codex original -->       with FEditNote do begin
//kt //codex original -->         //kt original below.
//kt //codex original -->         //kt x := IntToStr(CreatedNote.IEN) + U + 'Addendum to ' + TitleName + U + FloatToStr(DateTime) + U +
//kt //codex original -->         //kt      Patient.Name + U + IntToStr(Author) + ';' + AuthorName + U + LocationName + U + 'new' + U +
//kt //codex original -->         //kt      U + U + U + U + U + U + U;
//kt //codex original -->         //kt begin mod --
//kt //codex original -->         if (DocumentType = TYP_COMPONENT) then begin
//kt //codex original -->           x := '['+DocSubject+']';
//kt //codex original -->         end else begin
//kt //codex original -->           x := 'Addendum to ' + TitleName;
//kt //codex original -->         end;
//kt //codex original -->         x := IntToStr(CreatedNote.IEN) + U + x + U + FloatToStr(DateTime) + U +
//kt //codex original -->               Patient.Name + U + IntToStr(Author) + ';' + AuthorName + U + LocationName + U + 'new' + U +
//kt //codex original -->               U + U + U + U + U + U + U;
//kt //codex original -->         //kt end mod --
//kt //codex original -->       end;
//kt //codex original -->       SetPiece(x, U, 10, DocSubject);  //kt
//kt //codex original -->       //original -->       lstNotes.Items.Insert(0, x);
//kt //codex original -->       InsertNoteRecord(0, x);
//kt //codex original -->       Result := x; //kt added
//kt //codex original -->       uChanging := True;
//kt //codex original -->       tvNotes.Items.BeginUpdate;
//kt //codex original -->       if DocumentType = TYP_ADDENDUM then begin  //kt added this if line, but block below was original (with some additions)
//kt //codex original -->         if (DocumentType = TYP_COMPONENT) then Name := 'Component' else Name := 'Addendum';  //kt
//kt //codex original -->         UpName := UpperCase(Name);  //kt
//kt //codex original -->         tmpNode := tvNotes.Items.AddObjectFirst(tvNotes.Items.GetFirstNode, 'New '+Name+' in Progress',
//kt //codex original -->                                                 MakeNoteTreeObject(UpName+'^New '+Name+' in Progress^^^^^^^^^^^%^0'));  //kt
//kt //codex original -->         TORTreeNode(tmpNode).StringData := UpName+'^New '+Name+' in Progress^^^^^^^^^^^%^0';  //kt
//kt //codex original -->         tmpNode.ImageIndex := IMG_TOP_LEVEL;
//kt //codex original -->         tmpNode := tvNotes.Items.AddChildObjectFirst(tmpNode, MakeNoteDisplayText(x), MakeNoteTreeObject(x));
//kt //codex original -->         TORTreeNode(tmpNode).StringData := x;
//kt //codex original -->         tmpNode.ImageIndex := IMG_ADDENDUM;
//kt //codex original -->         tmpNode.SelectedIndex := IMG_ADDENDUM;
//kt //codex original -->       end else begin  //kt added this block
//kt //codex original -->         UnsignedDocsNode := tvNotes.FindPieceNode(IntToStr(NC_UNSIGNED), U);
//kt //codex original -->         ParentNode := tvNotes.FindPieceNode(Piece(ParentData, U,1), 1, U, UnsignedDocsNode);
//kt //codex original -->         tmpNode := frmNotes.tvNotes.Items.AddChildObjectFirst(ParentNode, MakeNoteDisplayText(x), MakeNoteTreeObject(x));
//kt //codex original -->         TORTreeNode(tmpNode).StringData := x;
//kt //codex original -->         tmpNode.ImageIndex := IMG_SINGLE;
//kt //codex original -->         tmpNode.SelectedIndex := IMG_ADDENDUM;
//kt //codex original -->         tmpNode.StateIndex := IMG_NO_IMAGES
//kt //codex original -->       end;
//kt //codex original -->       tvNotes.Selected := tmpNode;
//kt //codex original -->       tvNotes.Items.EndUpdate;
//kt //codex original -->       uChanging := False;
//kt //codex original -->       if (DocumentType = TYP_COMPONENT) then ChangesMode := CH_SIGN_NA else ChangesMode := CH_SIGN_YES;  //kt added
//kt //codex original -->       //kt original --> Changes.Add(CH_DOC, IntToStr(CreatedNote.IEN), GetTitleText(0), '', CH_SIGN_YES);
//kt //codex original -->       Changes.Add(CH_DOC, IntToStr(CreatedNote.IEN), GetTitleText(0), '', ChangesMode);
//kt //codex original -->       SetSelectedNoteIndex(0);
//kt //codex original -->       EditingIndex := 0;
//kt //codex original -->       SetSubjectVisible(AskSubjectForNotes);
//kt //codex original -->       cmdChangeClick(Self); // will set captions, sign state for Changes
//kt //codex original -->       if TMGForcePlainTextEditMode then begin   //kt  added block 12/27/12
//kt //codex original -->         // Set in TfrmCarePlan.InsertText
//kt //codex original -->         Mode := [vmEdit] + [vmHTML_MODE[False]];   //kt 4/14
//kt //codex original -->         TMGForcePlainTextEditMode := False;
//kt //codex original -->       end else begin
//kt //codex original -->         Mode := [vmEdit] + [vmHTML_MODE[fOptionsNotes.DefaultEditHTMLMode]];   //kt 4/14
//kt //codex original -->       end;
//kt //codex original -->       SetDisplayToHTMLvsText(Mode, Lines, false);                 //kt 4/14, 5/15  (changed nil to Lines; VIEW_ACTIVATE_ONLY to false)
//kt //codex original -->       DisplaySelectedNote;  //kt //codex 8/17/26
//kt //codex original -->       if timAutoSave.Interval <> 0 then timAutoSave.Enabled := True;
//kt //codex original -->       SetEditorFocus;  //kt memNewNote.SetFocus;  //kt 9/11
//kt //codex original -->     end else begin
//kt //codex original -->       // if note creation failed or failed to get note lock (both unlikely), unlock consult
//kt //codex original -->       with FEditNote do if (PkgIEN > 0) and (PkgPtr = PKG_CONSULTS)  then UnlockConsultRequest(0, PkgIEN);
//kt //codex original -->       InfoBox(CreatedNote.ErrorText, TX_CREATE_ERR, MB_OK);
//kt //codex original -->       HaveRequired := False;
//kt //codex original -->     end; {if CreatedNote.IEN}
//kt //codex original -->   end; {if HaveRequired}
//kt //codex original -->   if LinkedLines then FEditNote.Lines := nil;  //kt 5/15
//kt //codex original -->   if not HaveRequired then ClearEditControls;
//kt //codex original --> end;
procedure TfrmNotes.InsertAddendum;
//kt //codex added entire procedure 9/8/26
const
  IS_ID_CHILD = False;
var
  HaveRequired: Boolean;
  CreatedNote: TCreatedDoc;
  tmpNode: TTreeNode;
  ParentData, x: string;
  ParentIEN: Int64;
  Mode: TViewModeSet;
begin
  ParentData := SelectedNoteRecord;
  ParentIEN := PieceAsInt64Def(ParentData, U, 1, 0);
  ClearEditControls;
  txtSubject.Text := '';
  with FEditNote do begin
    DocType := TYP_ADDENDUM;
    IsNewNote := False;
    Title := TitleForNote(ParentIEN);
    TitleName := Piece(ParentData, U, 2);
    Subject := '';
    if Copy(TitleName, 1, 1) = '+' then TitleName := Copy(TitleName, 3, 199);
    DateTime := FMNow;
    Author := User.DUZ;
    AuthorName := User.Name;
    x := GetPackageRefForNote(ParentIEN);
    if not PieceEquals(x, U, 1, '-1') then begin
      PkgRef := x;
      PkgIEN := PieceAsIntDef(PkgRef, ';', 1, 0);
      PkgPtr := Piece(PkgRef, ';', 2);
    end;
    Addend := ParentIEN;
  end;
  if LacksRequiredForCreate then begin
    HaveRequired := ExecuteNoteProperties(FEditNote, CT_NOTES, IS_ID_CHILD, False, '', 0);
  end else HaveRequired := True;
  if HaveRequired then with FEditNote do begin
    if (PkgIEN > 0) and (PkgPtr = PKG_CONSULTS) then HaveRequired := LockConsultRequest(PkgIEN);
  end;
  if HaveRequired then begin
    uPCEEdit.NoteDateTime := FEditNote.DateTime;
    uPCEEdit.PCEForNote(FEditNote.Addend, uPCEShow);
    FEditNote.Location := uPCEEdit.Location;
    FEditNote.LocationName := ExternalName(uPCEEdit.Location, 44);
    FEditNote.VisitDate := uPCEEdit.DateTime;
    PutAddendum(CreatedNote, FEditNote, FEditNote.Addend);
    uPCEEdit.NoteIEN := CreatedNote.IEN;
    if CreatedNote.IEN > 0 then LockDocument(CreatedNote.IEN, CreatedNote.ErrorText);
    if CreatedNote.ErrorText = '' then begin
      with FEditNote do begin
        x := IntToStr(CreatedNote.IEN) + U + 'Addendum to ' + TitleName + U + FloatToStr(DateTime) + U +
             Patient.Name + U + IntToStr(Author) + ';' + AuthorName + U + LocationName + U + 'new' + U +
             U + U + U + U + U + U + U;
      end;
      InsertNoteRecord(0, x);
      uChanging := True;
      tvNotes.Items.BeginUpdate;
      tmpNode := tvNotes.Items.AddObjectFirst(tvNotes.Items.GetFirstNode, 'New Addendum in Progress',
                   MakeNoteTreeObject('ADDENDUM^New Addendum in Progress^^^^^^^^^^^%^0'));
      TORTreeNode(tmpNode).StringData := 'ADDENDUM^New Addendum in Progress^^^^^^^^^^^%^0';
      tmpNode.ImageIndex := IMG_TOP_LEVEL;
      tmpNode := tvNotes.Items.AddChildObjectFirst(tmpNode, MakeNoteDisplayText(x), MakeNoteTreeObject(x));
      TORTreeNode(tmpNode).StringData := x;
      tmpNode.ImageIndex := IMG_ADDENDUM;
      tmpNode.SelectedIndex := IMG_ADDENDUM;
      tvNotes.Selected := tmpNode;
      tvNotes.Items.EndUpdate;
      uChanging := False;
      Changes.Add(CH_DOC, IntToStr(CreatedNote.IEN), GetTitleText(0), '', CH_SIGN_YES);
      SetSelectedNoteIndex(0);
      EditingIndex := 0;
      SetSubjectVisible(AskSubjectForNotes);
      cmdChangeClick(Self);
      if TMGForcePlainTextEditMode then begin
        Mode := [vmEdit] + [vmHTML_MODE[False]];
        TMGForcePlainTextEditMode := False;
      end else Mode := [vmEdit] + [vmHTML_MODE[fOptionsNotes.DefaultEditHTMLMode]];
      SetDisplayToHTMLvsText(Mode, nil, False);
      DisplaySelectedNote;
      if timAutoSave.Interval <> 0 then timAutoSave.Enabled := True;
      SetEditorFocus;
    end else begin
      with FEditNote do if (PkgIEN > 0) and (PkgPtr = PKG_CONSULTS) then UnlockConsultRequest(0, PkgIEN);
      InfoBox(CreatedNote.ErrorText, TX_CREATE_ERR, MB_OK);
      HaveRequired := False;
    end;
  end;
  if not HaveRequired then ClearEditControls;
end;

//kt //codex original --> procedure TfrmNotes.LoadForEdit;
function TfrmNotes.LoadForEdit(OfferTakeover: Boolean): Boolean; //kt //codex 11/30/26
{ retrieves an existing note and places the data in the fields of pnlWrite }
var
  tmpNode: TTreeNode;
  SelectedNoteText, SelectedNoteIDStr: string;
  SelectedNoteIENVal: Int64;
  Mode : TViewModeSet; //kt 9/11
  ChangesMode : integer;  //kt 4/15
  SavedViewScroll, SavedViewLine, EditLine, CaretIndex: Integer; //kt //codex 11/21/26
  RestoreHTMLPosition, RestoreTextPosition: Boolean; //kt //codex 11/21/26
  CaretPoint: TPoint; //kt //codex 11/21/26
begin
  Result := False; //kt //codex 11/30/26
  SavedViewScroll := 0; //kt //codex 11/21/26
  SavedViewLine := 0; //kt //codex 11/21/26
  RestoreHTMLPosition := (vmView in FViewMode) and (vmHTML in FViewMode) and Assigned(HtmlViewer.DOC) and Assigned(HtmlViewer.DOC.body); //kt //codex 11/21/26
  RestoreTextPosition := (vmView in FViewMode) and not (vmHTML in FViewMode); //kt //codex 11/21/26
  if RestoreHTMLPosition then begin //kt //codex 11/21/26
    SavedViewScroll := HtmlViewer.GetScrollLocation; //kt //codex 11/21/26
  end else if RestoreTextPosition then begin //kt //codex 11/21/26
    SavedViewLine := SendMessage(memNote.Handle, EM_GETFIRSTVISIBLELINE, 0, 0); //kt //codex 11/21/26
  end; //kt //codex 11/21/26
  ClearEditControls;
  SelectedNoteIENVal := SelectedNoteIEN;
  SelectedNoteIDStr := SelectedNoteID;
  SelectedNoteText := SelectedNoteRecord;
  //original -->   if not LockConsultRequestAndNote(lstNotes.ItemIEN) then Exit;
  if not LockConsultRequestAndNote(SelectedNoteIENVal, OfferTakeover) then begin //kt //codex 11/30/26
    Exit; //kt //codex 11/30/26
  end; //kt //codex 11/30/26
  TMGLoadingForEdit := true;  //kt added 11/15  Signal used in tvNotesDblClick()
  EditingIndex := SelectedNoteIndex;
  //original -->   GetNoteForEdit(FEditNote, lstNotes.ItemIEN);  //kt moved. Was right below Changes.Add() before.
  GetNoteForEdit(FEditNote, SelectedNoteIENVal);  //kt moved. Was right below Changes.Add() before.
  ScanForSubs(FEditNote.Lines);  //8/30/21
//kt //codex original -->   if FEditNote.IsComponent then ChangesMode := CH_SIGN_NA else ChangesMode := CH_SIGN_YES;  //kt added
  ChangesMode := CH_SIGN_YES; //kt //codex 9/8/26
  Changes.Add(CH_DOC, SelectedNoteIDStr, GetTitleText(EditingIndex), '', ChangesMode);
  //kt //codex original --> Mode := [vmEdit] + [vmHTML_MODE[IsHTML(FEditNote.Lines) or (vmHTML in FViewMode)]];
  Mode := [vmEdit] + [vmHTML_MODE[IsHTML(FEditNote.Lines) or (vmHTML in FViewMode) or //kt //codex 12/20/26
    HasTaggedNoteTables(FEditNote.Lines.Text)]]; //kt //codex 12/20/26
  SetDisplayToHTMLvsText(Mode,FEditNote.Lines);                                       //kt 9/11
  FChanged := False;
  if FEditNote.Title = TYP_ADDENDUM then begin
    FEditNote.DocType := TYP_ADDENDUM;
    FEditNote.TitleName := Piece(SelectedNoteText, U, 2);
    if Copy(FEditNote.TitleName,1,1) = '+' then FEditNote.TitleName := Copy(FEditNote.TitleName, 3, 199);
    if CompareText(Copy(FEditNote.TitleName, 1, 8), 'Addendum') <> 0
      then FEditNote.TitleName := FEditNote.TitleName + 'Addendum to ';
  end;

  uChanging := True;
  tvNotes.Items.BeginUpdate;

  tmpNode := tvNotes.FindPieceNode('EDIT', 1, U, nil);
  if tmpNode = nil then begin
    tmpNode := tvNotes.Items.AddObjectFirst(tvNotes.Items.GetFirstNode, 'Note being edited',
                                            MakeNoteTreeObject('EDIT^Note being edited^^^^^^^^^^^%^0'));
    TORTreeNode(tmpNode).StringData := 'EDIT^Note being edited^^^^^^^^^^^%^0';
  end else
    tmpNode.DeleteChildren;
  //original -->   x := lstNotes.Items[lstNotes.ItemIndex];
  tmpNode.ImageIndex := IMG_TOP_LEVEL;
  tmpNode := tvNotes.Items.AddChildObjectFirst(tmpNode, MakeNoteDisplayText(SelectedNoteText), MakeNoteTreeObject(SelectedNoteText));
  TORTreeNode(tmpNode).StringData := SelectedNoteText;
  if CompareText(Copy(FEditNote.TitleName, 1, 8), 'Addendum') <> 0 then
    tmpNode.ImageIndex := IMG_SINGLE
  else
    tmpNode.ImageIndex := IMG_ADDENDUM;
  tmpNode.SelectedIndex := tmpNode.ImageIndex;
  tvNotes.Selected := tmpNode;
  tvNotes.Items.EndUpdate;
  uChanging := False;

  uPCEEdit.NoteDateTime := MakeFMDateTime(Piece(SelectedNoteText, U, 3));
  uPCEEdit.PCEForNote(SelectedNoteIENVal, uPCEShow);
  //If no encounter is currently selected, load the note's encounter
  if Encounter.NeedVisit then begin   //TMG added if block  5/27/22
     Encounter.Location      := uPCEEdit.Location;
     Encounter.DateTime      := uPCEEdit.DateTime;
     Encounter.VisitCategory := uPCEEdit.VisitCategory;
     Encounter.StandAlone    := uPCEEdit.StandAlone;
     Encounter.Provider      := User.DUZ;       //This is a test   8/4/26
     frmFrame.DisplayEncounterText;
  end;      //TMG addition
  FEditNote.NeedCPT := uPCEEdit.CPTRequired;
  txtSubject.Text := FEditNote.Subject;
  SetSubjectVisible(AskSubjectForNotes);
  cmdChangeClick(Self); // will set captions, sign state for Changes
  DisplaySelectedNote;  //kt //codex 8/17/26
  if timAutoSave.Interval <> 0 then timAutoSave.Enabled := True;
  SetEditorFocus;    //kt memNewNote.SetFocus;  //kt 9/11
  if RestoreHTMLPosition and (vmHTML in FViewMode) and Assigned(HtmlEditor.DOC) and Assigned(HtmlEditor.DOC.body) then begin //kt //codex 11/21/26
    try //kt //codex 11/21/26
      (HtmlEditor.DOC.body as IHTMLElement2).ScrollTop := SavedViewScroll; //kt //codex 11/21/26
      CaretPoint := HtmlEditor.ClientToScreen(Point(HtmlEditor.ClientWidth div 2, HtmlEditor.ClientHeight div 2)); //kt //codex 11/21/26
      HtmlEditor.MoveCaretToPos(CaretPoint); //kt //codex 11/21/26
      (HtmlEditor.DOC.body as IHTMLElement2).ScrollTop := SavedViewScroll; //kt //codex 11/21/26
    except //kt //codex 11/21/26
      // The document may not yet have a usable layout; editing can still proceed. //kt //codex 11/21/26
    end; //kt //codex 11/21/26
  end else if RestoreTextPosition and not (vmHTML in FViewMode) then begin //kt //codex 11/21/26
    CaretIndex := SendMessage(memNewNote.Handle, EM_LINEINDEX, SavedViewLine, 0); //kt //codex 11/21/26
    if CaretIndex >= 0 then begin //kt //codex 11/21/26
      memNewNote.SelStart := CaretIndex; //kt //codex 11/21/26
      memNewNote.SelLength := 0; //kt //codex 11/21/26
      EditLine := SendMessage(memNewNote.Handle, EM_GETFIRSTVISIBLELINE, 0, 0); //kt //codex 11/21/26
      SendMessage(memNewNote.Handle, EM_LINESCROLL, 0, SavedViewLine - EditLine); //kt //codex 11/21/26
    end; //kt //codex 11/21/26
  end; //kt //codex 11/21/26
  TMGLoadingForEdit := false;
  Result := True; //kt //codex 11/30/26
end;

procedure TfrmNotes.SaveEditedNote(var Saved: Boolean; AltMode : boolean = false);
// validates fields and sends the updated note to the server
//kt added AltMode param.  When true, then this function saves note, but does NOT modify EditingIndex etc.
//    Since has default value of false, default behavior is the old way of doings.
var
  UpdatedNote: TCreatedDoc;
  EditingNoteIDStr: string;
  EditingNoteIENVal: Int64;
  EmptyNote : boolean; //kt 9/11
  EditIsHTML : boolean;  //kt 5/15
  HTMLText, ErrorText: string; //kt //codex 12/20/26

  //kt NOTICE: I was previously using FViewMode to determine how to save edited note.
  //    This doesn't always work.  For example, if one note is being edited, but the user
  //    has clicked to view another note, then FViewMode will reflect what is currently
  //    being **viewed**, not what is being edited.
begin
  Saved := False;
  EditingNoteIDStr := NoteIDAt(EditingIndex);
  EditingNoteIENVal := NoteIENAt(EditingIndex);
  if FEditNote.Lines = nil then FEditNote.Lines := TStringList.Create; //kt 9/11
  //kt mods below 5/15
  EditIsHTML := (FHTMLEditMode = emHTML);
  if EditIsHTML then begin
    //kt //codex original --> HTMLText := GetEditorHTMLText;
    if not TryGetEditorHTMLForSave(HTMLText, ErrorText) then begin //kt //codex 12/20/26 -- begin mod --
      if not FSilent then begin
        InfoBox(TX_SAVE_ERROR1 + ErrorText + TX_SAVE_ERROR2, TC_SAVE_ERROR, MB_OK or MB_ICONWARNING);
      end;
      Exit;
    end; //kt //codex 12/20/26 -- end mod --
    EmptyNote := (HtmlEditor.GetTextLen = 0) or not HTMLContainsVisibleItems(HTMLText);
    EmptyNote := False;   //This gets set far too often, ignoring HTML for some reason. Turning off this test for HTML for now   2/2/21
  end else begin
    EmptyNote := (memNewNote.GetTextLen = 0) or not ContainsVisibleChar(memNewNote.Text);
  end;
  if EmptyNote then begin
    SetSelectedNoteIndex(EditingIndex);
    //original -->     x := lstNotes.ItemID;
    uChanging := True;
    //kt //codex original --> tvNotes.Selected := tvNotes.FindPieceNode(EditingNoteIDStr, 1, U, tvNotes.Items.GetFirstNode);
    tvNotes.Selected := tvNotes.FindPieceNode(EditingNoteIDStr, 1, U, nil); //kt //codex 9/8/26
    uChanging := False;
    ActivateSelectedTreeNode;  //kt //codex 8/17/26
    if FSilent or
      ((not FSilent) and (InfoBox(GetTitleText(EditingIndex) + TX_EMPTY_NOTE, TC_EMPTY_NOTE, MB_YESNO) = IDYES))
    then begin
      FConfirmed := True;
      mnuActDeleteClick(Self);
      Saved := True;
      FDeleted := True;
    end else
      FConfirmed := False;
      //kt --> causes endless loop --> Saved := true; //kt added 5/15. Allow note change to continue, even if user chooses not to delete note.
    Exit;
  end;

  if EditIsHTML then begin                                        //kt 5/15
    SplitHTMLToArray(WrapHTML(HTMLText), FEditNote.Lines);        //kt 9/11
    InsertSubs(FEditNote.Lines);                                  //kt 9/11
  end else begin                                                  //kt 9/11
    FEditNote.Lines.Assign(memNewNote.Lines);                     //kt 9/11
  end;                                                            //kt 9/11
  FEditNote.Subject  := txtSubject.Text;
  FEditNote.NeedCPT  := uPCEEdit.CPTRequired;
  timAutoSave.Enabled := False;
  try
    PutEditedNote(UpdatedNote, FEditNote, EditingNoteIENVal);
  finally
    timAutoSave.Enabled := True;
  end;
  // there's no unlocking here since the note is still in Changes after a save
  if UpdatedNote.IEN > 0 then begin
    if AltMode = false then begin  //kt added just this line.  4/7/23
      if EditingNoteSelected then begin  //kt
        EditingIndex := -1;
        DisplaySelectedNote;  //kt //codex 8/17/26
      end;
      EditingIndex := -1; // make sure EditingIndex reset even if not viewing edited note
    end; //kt added just this line 4/7/23
    Saved := True;
    FNewIDChild := False;
    FChanged := False;
    HTMLEditor.KeyStruck := false; //kt
  end else begin
    if not FSilent then
      InfoBox(TX_SAVE_ERROR1 + UpdatedNote.ErrorText + TX_SAVE_ERROR2, TC_SAVE_ERROR, MB_OK or MB_ICONWARNING);
  end;
end;

procedure TfrmNotes.SaveCurrentNote(var Saved: Boolean; AltMode : boolean = false);
// called whenever a note should be saved - uses IEN to call appropriate save logic
//kt added AltMode param.  Passed to SaveEditedNote.  See comments on rationale there.

begin
  Saved := false; //kt added to have a defined value if EditingIndex < 0
  if not EditingNoteActive then exit; //kt
  SaveEditedNote(Saved, AltMode);
end;

function TfrmNotes.CanReleaseEditedNote(const DFN: string; NoteIEN: Int64): Boolean;
//kt //codex added entire function 11/29/26
begin
  Result := Assigned(Patient) and (Patient.DFN = DFN) and (NoteIEN > 0)
    and (ActiveEditIEN = NoteIEN) and not FLoadingNotes and not TMGLoadingForEdit
    and not boolAutosaving and not NonModalEncounterDialogActive(False);
end;

function TfrmNotes.ReleaseEditedNote(const DFN: string; NoteIEN: Int64): Boolean;
//kt //codex added entire function 11/29/26
var
  Saved: Boolean;
  DocID: string;
  UnlockReply: TStringList;
  WasSelected: Boolean;
begin
  Result := False;
  if not CanReleaseEditedNote(DFN, NoteIEN) then begin
    Exit;
  end;
  // The normal save path can offer to delete an empty plain-text note.
  if (FHTMLEditMode <> emHTML) and not ContainsVisibleChar(memNewNote.Text) then begin
    MessageDlg('This note is empty. It will stay open for you to handle.',
      mtInformation, [mbOK], 0);
    Exit;
  end;

  DocID := NoteIDAt(EditingIndex);
  SaveCurrentNote(Saved, True); // Keep the editor open until VistA confirms the unlock.
  if not Saved or not CanReleaseEditedNote(DFN, NoteIEN) then begin
    Exit;
  end;

  UnlockReply := TStringList.Create;
  try
    tCallV(UnlockReply, 'TIU UNLOCK RECORD', [NoteIEN], True);
    if (UnlockReply.Count = 0) or (UnlockReply[0] <> '0') then begin
      MessageDlg('The note was saved, but VistA did not confirm the unlock.',
        mtWarning, [mbOK], 0);
      Exit;
    end;
  finally
    UnlockReply.Free;
  end;

  Changes.Remove(CH_DOC, DocID, False); // The unlock has already succeeded.
  if Assigned(Patient) and (Patient.DFN = DFN) and (ActiveEditIEN = NoteIEN) then begin
    FLastNoteID := DocID;
    WasSelected := EditingNoteSelected;
    EditingIndex := -1;
    if WasSelected then begin
      DisplaySelectedNote;
    end;
  end;
  Result := True;
end;

function TfrmNotes.ActiveTableEditIEN: Int64;
//kt //codex added entire function 12/20/26
begin
  Result := 0;
  if EditingNoteActive and (FHTMLEditMode = emHTML) and not TMGLoadingForEdit and
    Assigned(HtmlEditor) and HtmlEditor.Editable and Assigned(HtmlEditor.DOC) and
    Assigned(HtmlEditor.DOC.body) then begin
    Result := ActiveEditIEN;
  end;
end;

procedure TfrmNotes.IndexEditableNoteTables;
//kt //codex added entire procedure 12/20/26
var
  Elements: TInterfaceList;
  Element, Heading: IHTMLElement;
  Headings: IHTMLElementCollection;
  TableID: string;
  Index, Count: Integer;
begin
  FEditableNoteTables := nil;
  if not Assigned(HtmlEditor) or not Assigned(HtmlEditor.DOC) or
    not Assigned(HtmlEditor.DOC.body) then begin
    Exit;
  end;
  Elements := TInterfaceList.Create;
  try
    HtmlEditor.GetElementsArrayByTagName('SPAN', Elements);
    for Index := 0 to Elements.Count - 1 do begin
      Element := IHTMLElement(Elements[Index]);
      if not SameText(HTMLElement_GetClassName(Element), NoteTableClass) then begin
        Continue;
      end;
      Headings := (Element as IHTMLElement2).getElementsByTagName('STRONG');
      if Headings.length <> 1 then begin
        Continue;
      end;
      Heading := Headings.item(0, EmptyParam) as IHTMLElement;
      TableID := VarToStr(Element.getAttribute(NoteTableIDAttribute, 0));
      if TableID = '' then begin
        TableID := Heading.id;
      end;
      if (TableID = '') or not SameText(TableID, Heading.id) then begin
        Continue;
      end;
      Count := Length(FEditableNoteTables);
      SetLength(FEditableNoteTables, Count + 1);
      FEditableNoteTables[Count].ID := TableID;
      FEditableNoteTables[Count].Name := Trim(StringReplace(Heading.innerText, #160, ' ', [rfReplaceAll]));
    end;
  finally
    Elements.Free;
  end;
end;

function TryReadNoteDataRow(const Line: string; out RowLabel, Value: string;
  const ExpectedLabel: string = ''; KnownLabels: TStrings = nil): Boolean;
//kt //codex added entire function 12/24/26
var
  Text, TildeLabel: string;
  Arrow, Tilde: Integer;
  SpacedTilde: Boolean;
begin
  RowLabel := '';
  Value := '';
  Text := StringReplace(Line, #160, ' ', [rfReplaceAll]);
  Arrow := Pos(' -> ', Text + ' ');
  Tilde := Pos('~', Text);
  if (Tilde > 1) and ((Arrow = 0) or (Tilde < Arrow)) then begin
    TildeLabel := Trim(Copy(Text, 1, Tilde - 1));
    SpacedTilde := CharInSet(Text[Tilde - 1], [' ', #9]) and
      ((Tilde = Length(Text)) or CharInSet(Text[Tilde + 1], [' ', #9]));
    if SpacedTilde or SameText(TildeLabel, ExpectedLabel) or
      (Assigned(KnownLabels) and (KnownLabels.IndexOf(TildeLabel) >= 0)) then begin
      RowLabel := TildeLabel;
      Value := Trim(Copy(Text, Tilde + 1, MaxInt));
      Exit(RowLabel <> '');
    end;
  end;
  if Arrow <= 1 then begin
    Exit(False);
  end;
  RowLabel := Trim(Copy(Text, 1, Arrow - 1));
  Value := Trim(Copy(Text, Arrow + 3, MaxInt));
  Result := RowLabel <> '';
end;

function TfrmNotes.ApplyTableDataLinks(const DFN: string; NoteIEN: Int64; Links: TStrings;
  out ErrorText: string; const ExcludeTableID: string): Boolean; //kt //codex 12/20/26
//kt //codex added entire function 12/20/26
var
  TableInfo: TEditableNoteTable;
  Body, Table, Heading, Row, TargetRow: IHTMLElement;
  Rows: IHTMLElementCollection;
  SavedRange: IHTMLTxtRange;
  Skipped: TStringList;
  Link, LinkName, LabelText, Value, RowText, NewText, CandidateIEN, TableIEN, HTML: string;
  Index, Matches, Converted, ScrollPosition: Integer; //kt //codex 12/24/26
  Ambiguous, Modified, MissingTable: Boolean; //kt //codex 12/20/26
  PreviousValue: string; //kt //codex 12/23/26
  RowLabel, RowValue: string; //kt //codex 12/24/26
begin
  Result := True;
  ErrorText := '';
  if (NoteIEN <= 0) or (ActiveTableEditIEN <> NoteIEN) or (Patient.DFN <> DFN) or
    (Links.Count = 0) then begin
    Exit;
  end;
  Body := HtmlEditor.DOC.body;
  SavedRange := HtmlEditor.GetTextRange;
  if Assigned(SavedRange) then begin
    SavedRange := SavedRange.duplicate;
  end;
  ScrollPosition := HtmlEditor.GetScrollLocation;
  Skipped := TStringList.Create;
  try
    try
      HTML := FormatNoteTables(Body.innerHTML, Converted, Skipped);
      if Converted > 0 then begin
        Body.innerHTML := HTML;
        GLOBAL_HTMLTemplateDialogsMgr.SyncFromHTMLDocument(HtmlEditor);
      end;
      for Index := 0 to Skipped.Count - 1 do begin
        for Link in Links do begin
          if StartsText(Trim(Piece(Link, '^', 2)) + ' - ', Skipped[Index]) then begin
            ErrorText := ErrorText + Skipped[Index] + sLineBreak;
            Break;
          end;
        end;
      end;
      IndexEditableNoteTables;
      MissingTable := False; //kt //codex 12/20/26
      for TableInfo in FEditableNoteTables do begin
        if (Patient.DFN <> DFN) or (ActiveTableEditIEN <> NoteIEN) then begin //kt //codex 12/20/26
          Break; //kt //codex 12/20/26
        end; //kt //codex 12/20/26
        if SameText(TableInfo.ID, ExcludeTableID) then begin //kt //codex 12/20/26
          Continue; //kt //codex 12/20/26
        end; //kt //codex 12/20/26
        TableIEN := '';
        Ambiguous := False;
        for Link in Links do begin
          if not SameText(TableInfo.Name, Trim(Piece(Link, '^', 2))) then begin
            Continue;
          end;
          CandidateIEN := Piece(Link, '^', 1);
          if (TableIEN <> '') and (TableIEN <> CandidateIEN) then begin
            Ambiguous := True;
            Break;
          end;
          TableIEN := CandidateIEN;
        end;
        if Ambiguous then begin
          ErrorText := ErrorText + 'More than one table definition is named "' + TableInfo.Name + '".' + sLineBreak;
          Continue;
        end;
        if TableIEN = '' then begin
          Continue;
        end;
        Table := FindEditableNoteTable(TableInfo.ID, Heading);
        if not Assigned(Table) then begin
          //kt //codex original --> ErrorText := ErrorText + 'Could not locate "' + TableInfo.Name + '" in the editor.' + sLineBreak;
          MissingTable := True; //kt //codex 12/20/26
          Continue;
        end;
        for Link in Links do begin
          LinkName := Piece(Link, '^', 1);
          if LinkName <> TableIEN then begin
            Continue;
          end;
          LabelText := Trim(Piece(Link, '^', 3));
          Value := Piece(Link, '^', 5);
          Rows := (Table as IHTMLElement2).getElementsByTagName('CODE');
          Matches := 0;
          TargetRow := nil;
          //kt //codex original --> NewText := LabelText + ' -> ' + Value;
          PreviousValue := ''; //kt //codex 12/23/26
          if LabelText = '!' then begin //kt //codex 12/23/26
            PreviousValue := Trim(StringReplace(Piece(Link, '^', 6), #160, ' ', [rfReplaceAll])); //kt //codex 12/23/26
            if PreviousValue = '' then begin //kt //codex 12/23/26
              Continue; //kt //codex 12/23/26
            end; //kt //codex 12/23/26
            NewText := Value; //kt //codex 12/23/26
          end else begin //kt //codex 12/23/26
            NewText := LabelText + ' ~ ' + Value; //kt //codex 12/24/26
          end; //kt //codex 12/23/26
          for Index := 0 to Rows.length - 1 do begin
            Row := Rows.item(Index, EmptyParam) as IHTMLElement;
            RowText := StringReplace(Row.innerText, #160, ' ', [rfReplaceAll]);
            if PreviousValue <> '' then begin //kt //codex 12/23/26
              if Trim(RowText) = PreviousValue then begin //kt //codex 12/23/26
                Inc(Matches); //kt //codex 12/23/26
                TargetRow := Row; //kt //codex 12/23/26
              end; //kt //codex 12/23/26
              Continue; //kt //codex 12/23/26
            end; //kt //codex 12/23/26
            //kt //codex 12/24/26 -- prior code below --
//kt //codex original -->             //kt //codex original --> Separator := Pos(' -> ', RowText);
//kt //codex original -->             Separator := Pos(' ->', RowText); //kt //codex 12/20/26 -- begin mod --
//kt //codex original -->             if (Separator > 0) and ((Length(RowText) = Separator + 2) or
//kt //codex original -->               (Copy(RowText, Separator + 3, 1) = ' ')) and
//kt //codex original -->               SameText(Trim(Copy(RowText, 1, Separator - 1)), LabelText) then begin
//kt //codex original -->               Inc(Matches);
//kt //codex original -->               TargetRow := Row;
//kt //codex original -->               //kt //codex original --> NewText := Copy(string(Row.innerText), 1, Separator + 2) + ' ' + Value;
//kt //codex original -->               NewText := TrimLeft(Copy(RowText, 1, Separator + 2)) + ' ' + Value; //kt //codex 12/20/26
//kt //codex original -->             end; //kt //codex 12/20/26 -- end mod --
            if TryReadNoteDataRow(RowText, RowLabel, RowValue, LabelText) and //kt //codex 12/24/26 -- begin mod --
              SameText(RowLabel, LabelText) then begin
              Inc(Matches);
              TargetRow := Row;
              NewText := RowLabel + ' ~ ' + Value;
            end; //kt //codex 12/24/26 -- end mod --
          end;
          if Matches > 1 then begin
            //kt //codex original --> ErrorText := ErrorText + 'More than one "' + LabelText + '" row appears in "' +
              //kt //codex original --> TableInfo.Name + '".' + sLineBreak;
            if PreviousValue <> '' then begin //kt //codex 12/23/26
              ErrorText := ErrorText + 'More than one keyless row matches in "' + TableInfo.Name + '".' + sLineBreak; //kt //codex 12/23/26
            end else begin //kt //codex 12/23/26
              ErrorText := ErrorText + 'More than one "' + LabelText + '" row appears in "' + //kt //codex 12/23/26
                TableInfo.Name + '".' + sLineBreak; //kt //codex 12/23/26
            end; //kt //codex 12/23/26
            Continue;
          end;
          if (PreviousValue <> '') and not Assigned(TargetRow) then begin //kt //codex 12/23/26
            Continue; //kt //codex 12/23/26
          end; //kt //codex 12/23/26
          if Assigned(TargetRow) and (string(TargetRow.innerText) = NewText) then begin
            Continue;
          end;
          Table.removeAttribute(NoteTableOriginalAttribute, 0);
          if Assigned(TargetRow) then begin
            TargetRow.innerText := NewText;
          end else begin
            Table.insertAdjacentHTML('beforeEnd', NoteTableRowMarkup(HTMLEncode(NewText, Modified)));
          end;
          HtmlEditor.KeyStruck := True;
          FChanged := True;
        end;
      end;
      if MissingTable and (Patient.DFN = DFN) and (ActiveTableEditIEN = NoteIEN) then begin //kt //codex 12/20/26
        IndexEditableNoteTables; //kt //codex 12/20/26
      end; //kt //codex 12/20/26
    except
      on E: Exception do begin
        ErrorText := ErrorText + E.Message;
      end;
    end;
  finally
    Skipped.Free;
    //kt //codex original --> if Assigned(SavedRange) and InEditMode then begin
    if (Patient.DFN = DFN) and (ActiveTableEditIEN = NoteIEN) then begin //kt //codex 12/20/26 -- begin mod --
      if Assigned(SavedRange) and InEditMode then begin
        try
          SavedRange.select;
        except
          // An editor refresh can invalidate a saved range.
        end;
      end;
      HtmlEditor.ScrollDoc(ScrollPosition);
    end; //kt //codex 12/20/26 -- end mod --
  end;
  ErrorText := TrimRight(ErrorText);
  Result := ErrorText = '';
end;

function TfrmNotes.TryGetEditorHTMLForSave(out HTML, ErrorText: string): Boolean;
//kt //codex added entire function 12/20/26
begin
  ErrorText := '';
  try
    HTML := GetEditorHTMLText;
    Result := True;
  except
    on E: EConvertError do begin
      HTML := '';
      ErrorText := 'Unable to restore a formatted note table. ' + E.Message;
      Result := False;
    end;
  end;
end;

function TfrmNotes.GetEditorHTMLText : string;
//kt added function 3/16
var //kt //codex 12/20/26
  Converted: Integer; //kt //codex 12/20/26
begin
  if GLOBAL_HTMLTemplateDialogsMgr.HasEmbeddedDialog(HtmlEditor) then begin
    //later I can embed this functionality in THtmlObj, i.e. in GetHTMLText function...
    Result := GLOBAL_HTMLTemplateDialogsMgr.GetHTMLTextInSaveMode(HtmlEditor, ActiveEditIEN);
  end else begin
    Result := HtmlEditor.HTMLText;
  end;
  Result := RestoreNoteTextTables(Result, Converted); //kt //codex 12/20/26
end;

function TfrmNotes.GetActiveEditorHTML(out HTML, ErrorText: string): Boolean;
//kt //codex added entire function 10/27/26
begin
  HTML := '';
  ErrorText := '';
  Result := False;
  if not InEditMode then begin
    ErrorText := 'Open the target note in edit mode before syncing topics.';
    Exit;
  end;
  if FHTMLEditMode <> emHTML then begin
    ErrorText := 'The target note is not in formatted HTML edit mode.' +
      sLineBreak + 'Switch the note to formatted editing before syncing topics.';
    Exit;
  end;
  if not Assigned(HtmlEditor) then begin
    ErrorText := 'The HTML note editor is not available.';
    Exit;
  end;
  //kt //codex original --> HTML := GetEditorHTMLText;
  if not TryGetEditorHTMLForSave(HTML, ErrorText) then begin //kt //codex 12/20/26
    Exit; //kt //codex 12/20/26
  end; //kt //codex 12/20/26
  if HTML = '' then begin
    ErrorText := 'The HTML note editor did not return its source.';
    Exit;
  end;
  Result := True;
end;

//kt //codex original --> function TfrmNotes.InsertHTMLAtTopicEnds(const TopicNames, HTMLFragments: TStrings;
//kt //codex original -->   out ErrorText: string): Boolean;
function TfrmNotes.InsertHTMLAtTopicEnds(const TopicNames, HTMLFragments, ReplaceFlags: TStrings; //kt //codex 11/3/26
  out ErrorText: string): Boolean; //kt //codex 11/3/26
//kt //codex added entire function 10/27/26; HPI target matching reworked 10/28/26
var
  Body: IHTMLBodyElement;
  ExistingHTML: string;
  HPIEndRange: IHTMLTxtRange;
  HPIStartRange: IHTMLTxtRange;
  InsertionRange: IHTMLTxtRange;
  InsertionRanges: TInterfaceList;
  InsertionContainers: TInterfaceList;
  PreserveSeparators: TStringList; //kt //codex 11/1/26
  InsertionHTML: string; //kt //codex 11/1/26
  RangeIndex: Integer;
  SavedRange: IHTMLTxtRange;
  SavedScroll: Integer;
  TopicElement: IHTMLElement;
  MatchedTitle: IHTMLElement; //kt //codex 11/3/26
  TopicElements: TInterfaceList;
  TerminalBreaks: TInterfaceList;
  HasBreak: Boolean; //kt //codex 11/1/26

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

  function FindHPIRegion: Boolean;
  begin
    Result := False;
    HPIStartRange := Body.createTextRange;
    if not HPIStartRange.findText('HISTORY OF PRESENT ILLNESS (HPI):', 0, 0) then begin
      Exit;
    end;
    HPIStartRange.collapse(False);
    HPIEndRange := HPIStartRange.duplicate;
    if HPIEndRange.findText('PAST MEDICAL HISTORY (PMH)', 0, 0) then begin
      HPIEndRange.collapse(True);
    end else begin
      HPIEndRange := Body.createTextRange;
      HPIEndRange.collapse(False);
    end;
    Result := True;
  end;

  function IsInHPI(const Element: IHTMLElement): Boolean;
  var
    ElementRange: IHTMLTxtRange;
  begin
    Result := False;
    ElementRange := Body.createTextRange;
    ElementRange.moveToElementText(Element);
    if ElementRange.compareEndPoints('StartToStart', HPIStartRange) < 0 then begin
      Exit;
    end;
    Result := ElementRange.compareEndPoints('StartToStart', HPIEndRange) < 0;
  end;

  function IsDeeTopicParagraph(const TopicElement, TopicContainer: IHTMLElement): Boolean;
  var
    CharacterIndex: Integer;
    PrefixText: string;
    TopicText: string;
    TopicTextPosition: Integer;
  begin
    Result := False;
    TopicText := TopicElement.innerText;
    if TopicText = '' then begin
      Exit;
    end;
    PrefixText := TopicContainer.innerText;
    TopicTextPosition := Pos(TopicText, PrefixText);
    if TopicTextPosition = 0 then begin
      Exit;
    end;
    PrefixText := Copy(PrefixText, 1, TopicTextPosition - 1);
    for CharacterIndex := Length(PrefixText) downto 1 do begin
      case PrefixText[CharacterIndex] of
        ' ', #9, #10, #13, #160: begin
          Delete(PrefixText, CharacterIndex, 1);
        end;
      end;
    end;
    Result := PrefixText = '*';
  end;

  function TopicContainerTerminalBreak(const TopicContainer: IHTMLElement): IHTMLElement;
  var
    TerminalNode: IHTMLDOMNode;
  begin
    Result := nil;
    TerminalNode := (TopicContainer as IHTMLDOMNode).lastChild;
    if Assigned(TerminalNode) and Supports(TerminalNode, IHTMLElement, Result) and
       SameText(Result.tagName, 'BR') then begin
      Exit;
    end;
    Result := nil;
  end;

  procedure AppendHTMLToTopicContainer(const TopicContainer: IHTMLElement;
    const HTML: string);
  var
    Placeholder: IHTMLElement;
  begin
    Placeholder := HtmlEditor.DOC.createElement('SPAN') as IHTMLElement;
    (TopicContainer as IHTMLDOMNode).appendChild(Placeholder as IHTMLDOMNode);
    Placeholder.outerHTML := HTML;
  end;

  function FindNarrativeEnd(const TopicRange, TableRange: IHTMLTxtRange;
    out EndRange: IHTMLTxtRange; out HasBreak: Boolean): Boolean;
  //kt //codex added entire function 11/1/26
  var
    NarrativeRange: IHTMLTxtRange;
    SearchRange: IHTMLTxtRange;
    MatchRange: IHTMLTxtRange;
    SeparatorRange: IHTMLTxtRange;
    NarrativeText: string;
    SearchText: string;
    LastIndex: Integer;
    FirstIndex: Integer;
  begin
    Result := False;
    HasBreak := False;
    EndRange := nil;
    NarrativeRange := TopicRange.duplicate;
    NarrativeRange.setEndPoint('EndToStart', TableRange);
    NarrativeText := NarrativeRange.text;
    LastIndex := Length(NarrativeText);
    while (LastIndex > 0) and
      CharInSet(NarrativeText[LastIndex], [' ', #9, #10, #13, #160]) do begin
      Dec(LastIndex);
    end;
    if LastIndex = 0 then begin
      Exit;
    end;
    FirstIndex := LastIndex;
    while (FirstIndex > 1) and
      not CharInSet(NarrativeText[FirstIndex - 1], [' ', #9, #10, #13, #160]) do begin
      Dec(FirstIndex);
    end;
    SearchText := Copy(NarrativeText, FirstIndex, LastIndex - FirstIndex + 1);
    SearchRange := NarrativeRange.duplicate;
    MatchRange := nil;
    while SearchRange.findText(SearchText, 0, 0) do begin
      if Assigned(MatchRange) and
         (SearchRange.compareEndPoints('StartToEnd', MatchRange) < 0) then begin
        Break;
      end;
      if SearchRange.compareEndPoints('EndToStart', TableRange) > 0 then begin
        Break;
      end;
      MatchRange := SearchRange.duplicate;
      SearchRange.collapse(False);
    end;
    if not Assigned(MatchRange) then begin
      Exit;
    end;
    MatchRange.collapse(False);
    SeparatorRange := MatchRange.duplicate;
    SeparatorRange.setEndPoint('EndToStart', TableRange);
    HasBreak := Pos('<BR', UpperCase(SeparatorRange.htmlText)) > 0;
    EndRange := MatchRange;
    Result := True;
  end;

  function FindTopicInsertionRange(const TopicName: string;
    //kt //codex original --> out TargetRange: IHTMLTxtRange): Boolean;
    out TargetRange: IHTMLTxtRange; out HasBreak: Boolean): Boolean; //kt //codex 11/1/26
  var
    CandidateRange: IHTMLTxtRange;
    NarrativeEndRange: IHTMLTxtRange; //kt //codex 11/1/26
    TerminalBreak: IHTMLElement;
    TopicIndex: Integer;
    TopicContainer: IHTMLElement;
  begin
    Result := False;
    TargetRange := nil;
    HasBreak := False; //kt //codex 11/1/26
    TerminalBreak := nil;
    for TopicIndex := 0 to TopicElements.Count - 1 do begin
      TopicElement := IHTMLElement(TopicElements[TopicIndex]);
      if CanonicalTopicName(TopicElement.innerText) <>
         CanonicalTopicName(TopicName) then begin
        Continue;
      end;
      TopicContainer := TopicElement.parentElement;
      while Assigned(TopicContainer) do begin
        if SameText(TopicContainer.tagName, 'LI') or
           SameText(TopicContainer.tagName, 'P') then begin
          Break;
        end;
        TopicContainer := TopicContainer.parentElement;
      end;
      if not Assigned(TopicContainer) then begin
        Continue;
      end;
      if SameText(TopicContainer.tagName, 'P') and
         not IsDeeTopicParagraph(TopicElement, TopicContainer) then begin
        Continue;
      end;
      if not IsInHPI(TopicElement) then begin
        Continue;
      end;
      TargetRange := Body.createTextRange;
      TargetRange.moveToElementText(TopicContainer);
      CandidateRange := TargetRange.duplicate;
      //kt //codex original --> if CandidateRange.findText('-- [', 0, 0) then begin
      if CandidateRange.findText('-- [', 0, 0) and //kt //codex 11/1/26
         (CandidateRange.compareEndPoints('EndToEnd', TargetRange) <= 0) then begin //kt //codex 11/1/26
        CandidateRange.collapse(True);
        //kt //codex original --> TargetRange := CandidateRange;
        if FindNarrativeEnd(TargetRange, CandidateRange, NarrativeEndRange, HasBreak) then begin //kt //codex 11/1/26
          TargetRange := NarrativeEndRange; //kt //codex 11/1/26
        end else begin //kt //codex 11/1/26
          TargetRange := CandidateRange; //kt //codex 11/1/26
        end; //kt //codex 11/1/26
      end else begin
        CandidateRange := TargetRange.duplicate; //kt //codex 11/1/26
        CandidateRange.collapse(False); //kt //codex 11/1/26
        if FindNarrativeEnd(TargetRange, CandidateRange, NarrativeEndRange, HasBreak) and HasBreak then begin //kt //codex 11/1/26
          TargetRange := NarrativeEndRange; //kt //codex 11/1/26
        end else begin //kt //codex 11/1/26
          TargetRange := nil;
          TerminalBreak := TopicContainerTerminalBreak(TopicContainer);
        end; //kt //codex 11/1/26
      end;
      InsertionContainers.Add(TopicContainer);
      TerminalBreaks.Add(TerminalBreak);
      Result := True;
      Exit;
    end;
  end;

  function CountMatchingTopics(const TopicName: string): Integer;
  //kt //codex added entire function 11/3/26
  var
    Index: Integer;
    Candidate, TopicContainer: IHTMLElement;
  begin
    Result := 0;
    for Index := 0 to TopicElements.Count - 1 do begin
      Candidate := IHTMLElement(TopicElements[Index]);
      if CanonicalTopicName(Candidate.innerText) <> CanonicalTopicName(TopicName) then begin
        Continue;
      end;
      if not IsInHPI(Candidate) then begin
        Continue;
      end;
      TopicContainer := Candidate.parentElement;
      while Assigned(TopicContainer) and not SameText(TopicContainer.tagName, 'LI') and
            not SameText(TopicContainer.tagName, 'P') do begin
        TopicContainer := TopicContainer.parentElement;
      end;
      if not Assigned(TopicContainer) then begin
        Continue;
      end;
      if SameText(TopicContainer.tagName, 'P') and
         not IsDeeTopicParagraph(Candidate, TopicContainer) then begin
        Continue;
      end;
      Inc(Result);
    end;
  end;

  function FindReplacementRange(const Title, TopicContainer: IHTMLElement;
    out ReplaceRange: IHTMLTxtRange; out HasSeparator: Boolean): Boolean;
  //kt //codex added entire function 11/3/26
  var
    TopicRange, StartRange, EndRange, SearchRange, TableRange, TailRange: IHTMLTxtRange;
    PrefixText, HeaderText: string;
    Position, ClosingBracket, DashCount: Integer;
    TableIndex, FirstTableOffset, TableStart, TableEnd, ParsedTableCount: Integer;
    HasTable: Boolean;
    RawHTML, TailHTML: string;
    TableAnalysis, TableInfo: TJSONObject;
    TableItems: TJSONArray;
    Spans: IHTMLElementCollection; //kt //codex 12/20/26
    Span: IHTMLElement; //kt //codex 12/20/26
    SpanRange: IHTMLTxtRange; //kt //codex 12/20/26
  begin
    Result := False;
    ReplaceRange := nil;
    HasSeparator := False;
    RawHTML := string(TopicContainer.innerHTML);
    if Pos('<TABLE', UpperCase(RawHTML)) > 0 then begin
      Exit;
    end;
    RawHTML := StringReplace(RawHTML, '--&nbsp;[', '-- [', [rfReplaceAll, rfIgnoreCase]);
    TableAnalysis := AnalyzeHTMLNote(RawHTML);
    try
      TableItems := TableAnalysis.GetValue('tables') as TJSONArray;
      ParsedTableCount := TableItems.Count;
      if TableItems.Count > 0 then begin
        TableInfo := TableItems.Items[0] as TJSONObject;
        FirstTableOffset := StrToIntDef(TableInfo.GetValue('startOffset').Value, -1);
        if (FirstTableOffset < 0) or (FirstTableOffset >= Length(RawHTML)) then begin
          Exit;
        end;
        TailHTML := Copy(RawHTML, FirstTableOffset + 1, MaxInt);
        for TableIndex := TableItems.Count - 1 downto 0 do begin
          TableInfo := TableItems.Items[TableIndex] as TJSONObject;
          TableStart := StrToIntDef(TableInfo.GetValue('startOffset').Value, -1);
          TableEnd := StrToIntDef(TableInfo.GetValue('endOffset').Value, -1);
          if (TableStart < FirstTableOffset) or (TableEnd <= TableStart) or (TableEnd > Length(RawHTML)) then begin
            Exit;
          end;
          Delete(TailHTML, TableStart - FirstTableOffset + 1, TableEnd - TableStart);
        end;
        if (TailHTML <> '') and (Trim(StripHTMLTags(TailHTML)) <> '') then begin
          Exit;
        end;
      end;
    finally
      TableAnalysis.Free;
    end;
    TopicRange := Body.createTextRange;
    TopicRange.moveToElementText(TopicContainer);
    StartRange := Body.createTextRange;
    StartRange.moveToElementText(Title);
    StartRange.collapse(False);
    StartRange.setEndPoint('EndToEnd', TopicRange);
    PrefixText := StartRange.text;
    Position := 1;
    while (Position <= Length(PrefixText)) and CharInSet(PrefixText[Position], [' ', #9, #160]) do begin
      Inc(Position);
    end;
    if (Position <= Length(PrefixText)) and (PrefixText[Position] = ':') then begin
      Inc(Position);
    end;
    while (Position <= Length(PrefixText)) and CharInSet(PrefixText[Position], [' ', #9, #160]) do begin
      Inc(Position);
    end;
    while SameText(Copy(PrefixText, Position, 6), '[GROUP') do begin
      ClosingBracket := PosEx(']', PrefixText, Position + 6);
      if ClosingBracket = 0 then begin
        Exit;
      end;
      Position := ClosingBracket + 1;
      while (Position <= Length(PrefixText)) and CharInSet(PrefixText[Position], [' ', #9, #160]) do begin
        Inc(Position);
      end;
    end;
    StartRange.moveStart('character', Position - 1);
    StartRange.collapse(True);
    SearchRange := StartRange.duplicate;
    SearchRange.setEndPoint('EndToEnd', TopicRange);
    HasTable := False;
    while SearchRange.findText('-- [', 0, 0) do begin
      if SearchRange.compareEndPoints('EndToEnd', TopicRange) > 0 then begin
        Break;
      end;
      TailRange := SearchRange.duplicate;
      TailRange.setEndPoint('EndToEnd', TopicRange);
      HeaderText := TailRange.text;
      ClosingBracket := Pos(']', HeaderText);
      if ClosingBracket > 4 then begin
        Position := ClosingBracket + 1;
        while (Position <= Length(HeaderText)) and CharInSet(HeaderText[Position], [' ', #9, #160]) do begin
          Inc(Position);
        end;
        DashCount := 0;
        while (Position <= Length(HeaderText)) and (HeaderText[Position] = '-') do begin
          Inc(DashCount);
          Inc(Position);
        end;
        if DashCount >= 5 then begin
          TableRange := SearchRange.duplicate;
          TableRange.collapse(True);
          HasTable := True;
          Break;
        end;
      end;
      SearchRange.collapse(False);
      SearchRange.setEndPoint('EndToEnd', TopicRange);
    end;
    if (ParsedTableCount > 0) <> HasTable then begin
      Exit;
    end;
    if not HasTable and (Pos('-- [', string(TopicContainer.innerText)) > 0) then begin
      Exit;
    end;
    Spans := (TopicContainer as IHTMLElement2).getElementsByTagName('SPAN'); //kt //codex 12/20/26 -- begin mod --
    for TableIndex := 0 to Spans.length - 1 do begin
      Span := Spans.item(TableIndex, EmptyParam) as IHTMLElement;
      if not SameText(HTMLElement_GetClassName(Span), NoteTableClass) then begin
        Continue;
      end;
      SpanRange := Body.createTextRange;
      SpanRange.moveToElementText(Span);
      SpanRange.collapse(True);
      if not HasTable or (SpanRange.compareEndPoints('StartToStart', TableRange) < 0) then begin
        TableRange := SpanRange;
        HasTable := True;
      end;
    end; //kt //codex 12/20/26 -- end mod --
    if not HasTable then begin
      TableRange := TopicRange.duplicate;
      TableRange.collapse(False);
    end;
    if not FindNarrativeEnd(TopicRange, TableRange, EndRange, HasSeparator) then begin
      EndRange := StartRange.duplicate;
    end;
    if EndRange.compareEndPoints('StartToStart', StartRange) < 0 then begin
      EndRange := StartRange.duplicate;
    end;
    if HasTable and (StartRange.compareEndPoints('StartToStart', TableRange) > 0) then begin
      Exit;
    end;
    ReplaceRange := StartRange.duplicate;
    ReplaceRange.setEndPoint('EndToStart', EndRange);
    Result := True;
  end;

begin
  ErrorText := '';
  Result := False;
  if not GetActiveEditorHTML(ExistingHTML, ErrorText) then begin
    Exit;
  end;
  //kt //codex original --> if (not Assigned(TopicNames)) or (not Assigned(HTMLFragments)) or
  //kt //codex original -->    (TopicNames.Count <> HTMLFragments.Count) or (TopicNames.Count = 0) then begin
  if (not Assigned(TopicNames)) or (not Assigned(HTMLFragments)) or (not Assigned(ReplaceFlags)) or //kt //codex 11/3/26
     (TopicNames.Count <> HTMLFragments.Count) or (TopicNames.Count <> ReplaceFlags.Count) or (TopicNames.Count = 0) then begin //kt //codex 11/3/26
    ErrorText := 'The topic names and HTML fragments must be matching, non-empty lists.';
    Exit;
  end;
  if not Assigned(HtmlEditor.DOC) or not Assigned(HtmlEditor.DOC.body) then begin
    ErrorText := 'The HTML note document is not available.';
    Exit;
  end;

  Body := HtmlEditor.DOC.body as IHTMLBodyElement;
  TopicElements := TInterfaceList.Create;
  InsertionRanges := TInterfaceList.Create;
  InsertionContainers := TInterfaceList.Create;
  TerminalBreaks := TInterfaceList.Create;
  PreserveSeparators := TStringList.Create; //kt //codex 11/1/26
  try
    if not FindHPIRegion then begin
      ErrorText := 'The current note document does not contain an HPI section.';
      Exit;
    end;
    HtmlEditor.GetElementsArrayByTagName('U', TopicElements);
    for RangeIndex := 0 to TopicNames.Count - 1 do begin
      if Trim(TopicNames[RangeIndex]) = '' then begin
        ErrorText := 'A topic name is empty.';
        Exit;
      end;
      if Trim(HTMLFragments[RangeIndex]) = '' then begin
        ErrorText := 'The pending text for topic "' + TopicNames[RangeIndex] + '" is empty.';
        Exit;
      end;
      //kt //codex original --> if not FindTopicInsertionRange(TopicNames[RangeIndex], InsertionRange) then begin
      if not FindTopicInsertionRange(TopicNames[RangeIndex], InsertionRange, HasBreak) then begin //kt //codex 11/1/26
        ErrorText := 'The topic "' + TopicNames[RangeIndex] +
          '" was not found in the current note document.';
        Exit;
      end;
      if SameText(ReplaceFlags[RangeIndex], 'True') then begin //kt //codex 11/3/26
        if CountMatchingTopics(TopicNames[RangeIndex]) <> 1 then begin //kt //codex 11/3/26
          ErrorText := 'The topic must occur exactly once in the current HPI before its text can be replaced.'; //kt //codex 11/3/26
          Exit; //kt //codex 11/3/26
        end; //kt //codex 11/3/26
        MatchedTitle := TopicElement; //kt //codex 11/3/26
        if not Supports(InsertionContainers[RangeIndex], IHTMLElement, TopicElement) then begin //kt //codex 11/3/26
          ErrorText := 'The topic container is unavailable.'; //kt //codex 11/3/26
          Exit; //kt //codex 11/3/26
        end; //kt //codex 11/3/26
        if not FindReplacementRange(MatchedTitle, TopicElement, InsertionRange, HasBreak) then begin //kt //codex 11/3/26
          ErrorText := 'The topic replacement range could not be determined.'; //kt //codex 11/3/26
          Exit; //kt //codex 11/3/26
        end; //kt //codex 11/3/26
      end; //kt //codex 11/3/26
      InsertionRanges.Add(InsertionRange);
      PreserveSeparators.Add(BoolToStr(HasBreak, True)); //kt //codex 11/1/26
    end;

    SavedScroll := HtmlEditor.GetScrollLocation;
    SavedRange := HtmlEditor.GetTextRange;
    if Assigned(SavedRange) then begin
      SavedRange := SavedRange.duplicate;
    end;
    try
      for RangeIndex := 0 to InsertionRanges.Count - 1 do begin
        InsertionHTML := HTMLFragments[RangeIndex]; //kt //codex 11/1/26
        if SameText(PreserveSeparators[RangeIndex], 'True') and //kt //codex 11/1/26
           SameText(Copy(InsertionHTML, Length(InsertionHTML) - 7, 8), '<BR><BR>') then begin //kt //codex 11/1/26
          Delete(InsertionHTML, Length(InsertionHTML) - 7, 8); //kt //codex 11/1/26
        end; //kt //codex 11/1/26
        if SameText(ReplaceFlags[RangeIndex], 'True') then begin //kt //codex 11/3/26
          IHTMLTxtRange(InsertionRanges[RangeIndex]).PasteHTML(InsertionHTML); //kt //codex 11/3/26
        end else if Assigned(TerminalBreaks[RangeIndex]) then begin //kt //codex 11/3/26
          //kt //codex original --> IHTMLElement(TerminalBreaks[RangeIndex]).outerHTML := HTMLFragments[RangeIndex];
          IHTMLElement(TerminalBreaks[RangeIndex]).outerHTML := InsertionHTML; //kt //codex 11/1/26
        end else if Assigned(InsertionRanges[RangeIndex]) then begin
          //kt //codex original --> IHTMLTxtRange(InsertionRanges[RangeIndex]).PasteHTML(HTMLFragments[RangeIndex]);
          IHTMLTxtRange(InsertionRanges[RangeIndex]).PasteHTML(InsertionHTML); //kt //codex 11/1/26
        end else begin
          AppendHTMLToTopicContainer(IHTMLElement(InsertionContainers[RangeIndex]),
            //kt //codex original --> HTMLFragments[RangeIndex]);
            InsertionHTML); //kt //codex 11/1/26
        end;
      end;
      HtmlEditor.KeyStruck := True;
      FChanged := True;
      GLOBAL_HTMLTemplateDialogsMgr.SyncFromHTMLDocument(HtmlEditor);
      Result := True;
    except
      on E: Exception do begin
        ErrorText := 'Unable to insert all pending topic text. The current note may contain ' +
          'a partial insertion: ' + E.Message;
      end;
    end;
    if Assigned(SavedRange) then begin
      try
        SavedRange.select;
      except
        // The editor remains usable even when MSHTML cannot restore its prior range.
      end;
    end;
    (HtmlEditor.DOC.body as IHTMLElement2).ScrollTop := SavedScroll;
  finally
    PreserveSeparators.Free; //kt //codex 11/1/26
    InsertionContainers.Free;
    TerminalBreaks.Free;
    InsertionRanges.Free;
    TopicElements.Free;
  end;
end;

function TfrmNotes.SyncTopicTables(const TopicNames, TableNames, TableHTML: TStrings;
  out ErrorText: string): Boolean;
//kt //codex added entire function 11/3/26
var
  Body: IHTMLBodyElement;
  HPIStart, HPIEnd, ElementRange, SavedRange: IHTMLTxtRange;
  Elements, Containers: TInterfaceList;
  OriginalHTML, UpdatedHTML: TStringList;
  Skipped: TStringList; //kt //codex 12/20/26
  Converted: Integer; //kt //codex 12/20/26
  Element, Container, FoundContainer: IHTMLElement;
  Analysis: TJSONObject;
  Tables: TJSONArray;
  TableInfo: TJSONObject;
  Index, J, ContainerIndex, MatchCount, StartOffset, EndOffset, SavedScroll: Integer;
  HTML, Name, Prefix: string;
  RollbackOK: Boolean;

  function CanonicalName(const Value: string): string;
  var
    K: Integer;
  begin
    Result := '';
    for K := 1 to Length(Value) do begin
      case Value[K] of
        ' ', #9, #10, #13, #160, #$200B, #$FEFF: begin
        end;
        '-', #$2010, #$2011, #$2012, #$2013, #$2014, #$2212: begin
          Result := Result + '-';
        end;
      else
        Result := Result + UpperCase(Value[K]);
      end;
    end;
  end;

  function StartsWithTableBreak(const Tail: string): Boolean;
  //kt //codex added entire function 11/3/26
  var
    Position, TagEnd: Integer;
    Tag: string;
  begin
    Result := False;
    Position := 1;
    while Position <= Length(Tail) do begin
      if CharInSet(Tail[Position], [' ', #9, #10, #13, #160]) then begin
        Inc(Position);
      end else if SameText(Copy(Tail, Position, 6), '&nbsp;') then begin
        Inc(Position, 6);
      end else if Copy(Tail, Position, 2) = '</' then begin
        TagEnd := PosEx('>', Tail, Position + 2);
        if TagEnd = 0 then begin
          Exit;
        end;
        Tag := UpperCase(Copy(Tail, Position, TagEnd - Position + 1));
        if (Tag <> '</I>') and (Tag <> '</B>') and (Tag <> '</U>') and
           (Tag <> '</EM>') and (Tag <> '</STRONG>') and (Tag <> '</SPAN>') and
           (Tag <> '</FONT>') and (Tag <> '</A>') then begin
          Exit;
        end;
        Position := TagEnd + 1;
      end else begin
        if SameText(Copy(Tail, Position, 3), '<BR') and (Position + 3 <= Length(Tail)) then begin
          Result := CharInSet(Tail[Position + 3], ['>', '/', ' ', #9, #10, #13]);
        end;
        Exit;
      end;
    end;
  end;

  function IsSelfContainedHTML(const Fragment: string): Boolean;
  var
    Tags: TStringList;
    Position, TagEnd, NameEnd: Integer;
    Tag, TagName: string;
    Closing: Boolean;
    Quote: Char;
  begin
    Result := False;
    Tags := TStringList.Create;
    try
      Position := 1;
      while Position <= Length(Fragment) do begin
        if Fragment[Position] <> '<' then begin
          Inc(Position);
          Continue;
        end;
        TagEnd := Position + 1;
        Quote := #0;
        while TagEnd <= Length(Fragment) do begin
          if Quote <> #0 then begin
            if Fragment[TagEnd] = Quote then begin
              Quote := #0;
            end;
          end else if (Fragment[TagEnd] = #39) or (Fragment[TagEnd] = '"') then begin
            Quote := Fragment[TagEnd];
          end else if Fragment[TagEnd] = '>' then begin
            Break;
          end;
          Inc(TagEnd);
        end;
        if TagEnd > Length(Fragment) then begin
          Exit;
        end;
        Tag := Trim(Copy(Fragment, Position + 1, TagEnd - Position - 1));
        Position := TagEnd + 1;
        if Tag = '' then begin
          Exit;
        end;
        if (Tag[1] = '!') or (Tag[1] = '?') then begin
          Continue;
        end;
        Closing := Tag[1] = '/';
        if Closing then begin
          Delete(Tag, 1, 1);
          Tag := Trim(Tag);
        end;
        NameEnd := 1;
        while (NameEnd <= Length(Tag)) and not CharInSet(Tag[NameEnd], [' ', #9, #10, #13, '/']) do begin
          Inc(NameEnd);
        end;
        TagName := UpperCase(Copy(Tag, 1, NameEnd - 1));
        if TagName = '' then begin
          Exit;
        end;
        if Pos(' ' + TagName + ' ', ' AREA BASE BR COL EMBED HR IMG INPUT LINK META PARAM SOURCE TRACK WBR ') > 0 then begin
          Continue;
        end;
        if Closing then begin
          if (Tags.Count = 0) or not SameText(Tags[Tags.Count - 1], TagName) then begin
            Exit;
          end;
          Tags.Delete(Tags.Count - 1);
        end else if Tag[Length(Tag)] <> '/' then begin
          Tags.Add(TagName);
        end;
      end;
      Result := Tags.Count = 0;
    finally
      Tags.Free;
    end;
  end;

begin
  Result := False;
  ErrorText := '';
  if not Assigned(TopicNames) or not Assigned(TableNames) or not Assigned(TableHTML) or
     (TopicNames.Count <> TableNames.Count) or (TopicNames.Count <> TableHTML.Count) or
     (TopicNames.Count = 0) then begin
    ErrorText := 'The table changes are incomplete.';
    Exit;
  end;
  if not Assigned(HtmlEditor) or not Assigned(HtmlEditor.DOC) or
     not Assigned(HtmlEditor.DOC.body) then begin
    ErrorText := 'The current note editor is not available.';
    Exit;
  end;
  Body := HtmlEditor.DOC.body as IHTMLBodyElement;
  HPIStart := Body.createTextRange;
  if not HPIStart.findText('HISTORY OF PRESENT ILLNESS (HPI):', 0, 0) then begin
    ErrorText := 'The current note does not contain an HPI section.';
    Exit;
  end;
  HPIStart.collapse(False);
  HPIEnd := HPIStart.duplicate;
  if HPIEnd.findText('PAST MEDICAL HISTORY (PMH)', 0, 0) then begin
    HPIEnd.collapse(True);
  end else begin
    HPIEnd := Body.createTextRange;
    HPIEnd.collapse(False);
  end;
  Elements := TInterfaceList.Create;
  Containers := TInterfaceList.Create;
  OriginalHTML := TStringList.Create;
  UpdatedHTML := TStringList.Create;
  Skipped := TStringList.Create; //kt //codex 12/20/26
  try
    HtmlEditor.GetElementsArrayByTagName('U', Elements);
    for Index := 0 to TopicNames.Count - 1 do begin
      FoundContainer := nil;
      MatchCount := 0;
      for J := 0 to Elements.Count - 1 do begin
        Element := IHTMLElement(Elements[J]);
        if CanonicalName(Element.innerText) <> CanonicalName(TopicNames[Index]) then begin
          Continue;
        end;
        ElementRange := Body.createTextRange;
        ElementRange.moveToElementText(Element);
        if (ElementRange.compareEndPoints('StartToStart', HPIStart) < 0) or
           (ElementRange.compareEndPoints('StartToStart', HPIEnd) >= 0) then begin
          Continue;
        end;
        Container := Element.parentElement;
        while Assigned(Container) and not SameText(Container.tagName, 'LI') and
              not SameText(Container.tagName, 'P') do begin
          Container := Container.parentElement;
        end;
        if not Assigned(Container) then begin
          Continue;
        end;
        if SameText(Container.tagName, 'P') then begin
          Prefix := Container.innerText;
          Prefix := Copy(Prefix, 1, Pos(string(Element.innerText), Prefix) - 1);
          Prefix := StringReplace(Prefix, #160, '', [rfReplaceAll]);
          if Trim(Prefix) <> '*' then begin
            Container := nil;
            Continue;
          end;
        end;
        Inc(MatchCount);
        if MatchCount = 1 then begin
          FoundContainer := Container;
        end;
      end;
      if (MatchCount <> 1) or not Assigned(FoundContainer) then begin
        ErrorText := 'Cannot uniquely find topic "' + TopicNames[Index] + '" in the current HPI.';
        Exit;
      end;
      Container := FoundContainer;
      ContainerIndex := Containers.IndexOf(Container as IUnknown);
      if ContainerIndex < 0 then begin
        ContainerIndex := Containers.Add(Container as IUnknown);
        OriginalHTML.Add(Container.innerHTML);
        UpdatedHTML.Add(Container.innerHTML);
      end;
      //kt //codex original --> HTML := StringReplace(UpdatedHTML[ContainerIndex], '--&nbsp;[', '-- [', [rfReplaceAll, rfIgnoreCase]);
      HTML := RestoreNoteTextTables(UpdatedHTML[ContainerIndex], Converted); //kt //codex 12/20/26
      HTML := StringReplace(HTML, '--&nbsp;[', '-- [', [rfReplaceAll, rfIgnoreCase]); //kt //codex 12/20/26
      Analysis := AnalyzeHTMLNote(HTML);
      try
        Tables := Analysis.GetValue('tables') as TJSONArray;
        MatchCount := 0;
        StartOffset := -1;
        EndOffset := -1;
        for J := 0 to Tables.Count - 1 do begin
          TableInfo := Tables.Items[J] as TJSONObject;
          Name := TableInfo.GetValue('name').Value;
          if CanonicalName(Name) = CanonicalName(TableNames[Index]) then begin
            Inc(MatchCount);
            StartOffset := StrToIntDef(TableInfo.GetValue('startOffset').Value, -1);
            EndOffset := StrToIntDef(TableInfo.GetValue('endOffset').Value, -1);
          end;
        end;
        if MatchCount > 1 then begin
          ErrorText := 'More than one "' + TableNames[Index] + '" table occurs in topic "' + TopicNames[Index] + '".';
          Exit;
        end;
        if MatchCount = 1 then begin
          if (StartOffset < 0) or (EndOffset <= StartOffset) or (EndOffset > Length(HTML)) then begin
            ErrorText := 'The existing table boundaries could not be determined.';
            Exit;
          end;
          if not IsSelfContainedHTML(Copy(HTML, StartOffset + 1, EndOffset - StartOffset)) then begin
            ErrorText := 'The existing "' + TableNames[Index] + '" table shares formatting with surrounding text and cannot be safely replaced automatically.';
            Exit;
          end;
          if Copy(HTML, EndOffset + 1, 4) = '-- [' then begin
            Insert('<BR><BR>', HTML, EndOffset + 1);
          end;
          if not StartsWithTableBreak(Copy(HTML, EndOffset + 1, MaxInt)) then begin //kt //codex 11/3/26
            Insert('<BR>', HTML, EndOffset + 1); //kt //codex 11/3/26
          end; //kt //codex 11/3/26
          Delete(HTML, StartOffset + 1, EndOffset - StartOffset);
          Insert(TableHTML[Index], HTML, StartOffset + 1);
        end else begin
          if Pos('-- [' + UpperCase(TableNames[Index]) + ']', UpperCase(StripHTMLTags(HTML))) > 0 then begin
            ErrorText := 'The existing "' + TableNames[Index] + '" table could not be safely identified.';
            Exit;
          end;
          HTML := HTML + '<BR><BR>' + TableHTML[Index] + '<BR>';
        end;
        //kt //codex original --> UpdatedHTML[ContainerIndex] := HTML;
        UpdatedHTML[ContainerIndex] := FormatNoteTables(HTML, Converted, Skipped); //kt //codex 12/20/26
      finally
        Analysis.Free;
      end;
    end;
    SavedScroll := HtmlEditor.GetScrollLocation;
    SavedRange := HtmlEditor.GetTextRange;
    if Assigned(SavedRange) then begin
      SavedRange := SavedRange.duplicate;
    end;
    try
      for Index := 0 to Containers.Count - 1 do begin
        if not Supports(Containers[Index], IHTMLElement, Container) then begin
          raise Exception.Create('The topic element is no longer available.');
        end;
        Container.innerHTML := UpdatedHTML[Index];
      end;
      IndexEditableNoteTables; //kt //codex 12/20/26
      HtmlEditor.KeyStruck := True;
      FChanged := True;
      GLOBAL_HTMLTemplateDialogsMgr.SyncFromHTMLDocument(HtmlEditor);
      Result := True;
    except
      on E: Exception do begin
        RollbackOK := True;
        for Index := 0 to Containers.Count - 1 do begin
          try
            if not Supports(Containers[Index], IHTMLElement, Container) then begin
              raise Exception.Create('The topic element is no longer available.');
            end;
            Container.innerHTML := OriginalHTML[Index];
          except
            RollbackOK := False;
          end;
        end;
        try
          GLOBAL_HTMLTemplateDialogsMgr.SyncFromHTMLDocument(HtmlEditor);
        except
          RollbackOK := False;
        end;
        ErrorText := 'Unable to update the tables in the current note: ' + E.Message;
        if not RollbackOK then begin
          ErrorText := ErrorText + sLineBreak + 'The note may contain partial changes; review it before saving.';
        end;
      end;
    end;
    if Assigned(SavedRange) then begin
      try
        SavedRange.select;
      except
      end;
    end;
    (HtmlEditor.DOC.body as IHTMLElement2).ScrollTop := SavedScroll;
  finally
    Skipped.Free; //kt //codex 12/20/26
    UpdatedHTML.Free;
    OriginalHTML.Free;
    Containers.Free;
    Elements.Free;
  end;
end;

function TfrmNotes.ActiveEditDateTime: TFMDateTime;
//kt //codex added entire function 10/27/26
begin
  Result := FEditNote.DateTime;
end;

{ Form events ------------------------------------------------------------------------------ }

procedure TfrmNotes.FormCreate(Sender: TObject);
var
  CacheDir : string;  //kt 9/11 //codex 7/29/26
  NewItem:tMenuItem;
  arrMacros : TStringList;
  i : integer;
const
  DEBUGGING_WIN_MESSAGES = true; //change to false when not in use --> will save memory, speed.
begin
  inherited;
  CallBackProcs := TNotifyPCEEventList.Create;  //kt 5/11/23
  //kt 9/11 --- Begin Modification -------------
  fOptionsNotes.Loaded;
  CacheDir := GetEnvironmentVariable('USERPROFILE')+'\.CPRS\Cache';
  if not DirectoryExists(CacheDir) then CreateDir(CacheDir);
  LastAuthor :=0;
  LastAuthorName:='';
  DesiredHTMLFontSize := 2;  //Used later to downsize during printing.
  SetRegHTMLFontSize(DesiredHTMLFontSize);   //0=SMALLEST ... 4=LARGEST
  //kt  Note: On creation, THtmlObj will remember Application.OnMessage.  But if
  //          another object (say a prior THtmlObj) has become active and already
  //          changed the handler, then there will be a problem.  So probably best
  //          to create them all at once.
  HtmlViewer := THtmlObj.Create(pnlHTMLViewer,Application);
  HtmlEditor := THtmlObj.Create(pnlHTMLEdit,Application);
  TWinControl(HtmlViewer).Parent:=pnlHTMLViewer;
  TWinControl(HtmlViewer).Align:=alClient;
  HtmlViewer.OnBeforeNavigate2 := WebBrowserBeforeNavigate2;
  HtmlEditor.OnBeforeNavigate2 := WebBrowserBeforeNavigate2; //kt //codex 12/14/26
  HtmlEditor.PrevControl := cmdPCE;
  HtmlEditor.NextControl := cmdChange;
  //Note: A 'loaded' function will initialize the THtmlObj's, but it can't be
  //      done until after this constructor is done, and this TfrmNotes has been
  //      assigned a parent.  So done elsewhere.
  //      The loaded function is called from fFrame.CreateATab, at CT_NOTES part.
  //kt 8/16-------
  //EDDIE  removed the following until fixed   HtmlEditor.OnPasteEvent := HandleHTMLObjPaste;
  if DEBUGGING_WIN_MESSAGES then begin
    frmWinMessageLog := TfrmWinMessageLog.Create(Self);
  end else begin
    frmWinMessageLog := nil;
    ViewWindowsMessages1.visible := false;
  end;
  HtmlEditor.WinMessageLog := frmWinMessageLog;
  //kt end 8/16-------
  HtmlViewer.PopupMenu := popNoteMemo;
  TWinControl(HtmlEditor).Parent:=pnlHTMLEdit;
  TWinControl(HtmlEditor).Align:=alClient;
  HtmlEditor.PopupMenu := popNoteMemo;
  cbFontNames.Items.Assign(Screen.Fonts);
  FViewMode := [vmView,vmText];
  FHTMLEditMode := emNone;
  UpdateReadOnlyColorScheme(HTMLViewer, TRUE);      //kt 9/11
  FNotesToHide := TStringList.Create; //kt 5/12/14
  btnHideTitle.Caption := 'Hide';
  FHideTitleBusy := false; //kt
  TMGForceSaveSwitchEdit := false; //kt
  TVDblClickPending := false; //kt
  TVChangePending := false; //kt
  FDesiredPCEInitialPageEditIndex := 0;
  //kt 9/11 --- End Modification ------

  PageID := CT_NOTES;
  EditingIndex := -1;
  FEditNote.LastCosigner := 0;
  FEditNote.LastCosignerName := '';
  FLastNoteID := '';
  frmDrawers := TfrmDrawers.CreateDrawers(Self, pnlDrawers, [],[]);
  frmDrawers.Align := alBottom;
  frmDrawers.RichEditControl := memNewNote;
  frmDrawers.HTMLEditControl := HtmlEditor;       //kt 9/11
  frmDrawers.HTMLModeSwitcher := SetHTMLEditMode; //kt 9/11
  frmDrawers.ActiveEditIEN := ActiveEditIEN;      //kt 5/15
  frmDrawers.ReloadNotes := ReloadNotes;          //kt 5/15
  frmDrawers.DocSelRec.TreeView := tvNotes;        //kt 6/15
  frmDrawers.DocSelRec.TreeType := edseNotes;      //kt 6/15
  frmDrawers.NewNoteButton := cmdNewNote;
  frmDrawers.Splitter := splDrawers;
  frmDrawers.DefTempPiece := 1;
  HtmlEditor.OnLaunchTemplateSearch := frmDrawers.HandleLaunchTemplateQuickSearch;
  HtmlEditor.OnLaunchDotPhraseSearch := frmDrawers.HandleLaunchDotPhraseSearch;  //kt //codex 12/6/26
  HtmlEditor.OnLaunchDialogSearch := frmDrawers.HandleLaunchDialogQuickSearch;
  HtmlEditor.OnLaunchConsole := frmDrawers.HandleLaunchConsole;
  HTMLEditor.OnClick := HTMLEditorClick;
  HtmlEditor.OnInsertDate := HandleInsertDate;  //kt
  FImageFlag := TBitmap.Create;
  FDocList := TStringList.Create;
  RestoreRegHTMLFontSize;  //kt 9/11
  clTMGHighlight := TColor(StringToColor(uTMGOptions.ReadString('color for TIU highlight','$FFFFB3')));   //elh 8/4/16    //kt
  PrefetchTOC := true;     //elh    always set to true now   2/13/24
  AutoOpenTOC := uTMGOptions.ReadBool('AutoOpen TOC',false);    //elh  2/13/24)
  TOCLocation := TTOCLocation(uTMGOptions.Readinteger('TOC Location',0));  //elh 2/19/24
  //Create submenu for Macro
  arrMacros := TStringList.Create();
  tCallV(arrMacros,'TMG CPRS GET MACRO LIST',[User.DUZ]);
  popNoteMacro.Visible := (arrMacros.Count>1);
   if arrMacros.Count>1 then begin
     arrMacros.Delete(0);
     for i := 0 to arrMacros.Count - 1 do begin
      //mnuRelationships.Items[i].Add(NewItem(piece(arrRelatives.Strings[i],'^',2)+' '+piece(arrRelatives.strings[i],'^',3),0,False,True,OpenRelationshipChart,0,'mnuRelation'+inttostr(i)));
      NewItem := TMenuItem.Create(popNoteMacro);
      NewItem.Caption := piece(arrMacros.Strings[i],'^',2);
      //NewItem.
      NewItem.Name := 'Macro_'+piece(arrMacros.Strings[i],'^',1); //'mnuRelation_'+piece(arrRelatives.Strings[i],'^',1)+'_'+inttostr(i);
      NewItem.Tag := strtoint(piece(arrMacros.Strings[i],'^',1));
      NewItem.Hint := piece(arrMacros.Strings[i],'^',3);
      NewItem.OnClick := RunMacro;
      //mnuRelationships.Items[i].Add(NewItem);
      popNoteMacro.Insert(i,NewItem);
    end;
  end;

end;

procedure TfrmNotes.WebBrowserBeforeNavigate2(ASender: TObject; const pDisp: IDispatch; const URL, Flags,
  TargetFrameName, PostData, Headers: OleVariant; var Cancel: WordBool);  //TMG   4/12/22
var MsgType:string;
    MsgVerb:TNoteVerbs;
    ItemIEN:string;
    ActionURL, ActionPrefix: string; //kt //codex 12/14/26
    DeleteTable: Boolean; //kt //codex 12/14/26

begin
  ActionURL := StringReplace(string(URL), '%5E', '^', [rfReplaceAll, rfIgnoreCase]); //kt //codex 12/14/26 -- begin mod --
  DeleteTable := StartsText(NoteTableDeleteURL, ActionURL);
  if DeleteTable or StartsText(NoteTableEditURL, ActionURL) then begin
    Cancel := True;
    if ASender = HtmlEditor then begin
      if DeleteTable then begin
        ActionPrefix := NoteTableDeleteURL;
      end else begin
        ActionPrefix := NoteTableEditURL;
      end;
      HandleNoteTableAction(Copy(ActionURL, Length(ActionPrefix) + 1, MaxInt), DeleteTable);
    end;
    Exit;
  end;
  if ASender <> HtmlViewer then begin
    Exit;
  end; //kt //codex 12/14/26 -- end mod --
  MsgType := piece(piece(URL,'^',1),':',2);  //trim out the about: and the command
  MsgVerb := nvNone;
  if MsgType='NoteSelect' then MsgVerb := nvNoteSelect;   //<--this needs to be changed to convert the string to a type or nvNone
  case MsgVerb of
    nvNoteSelect: begin
      ItemIEN := piece(URL,'^',2);
      Cancel := True;
      ViewNotes(ItemIEN);
    end;
  end;
end;

function TfrmNotes.FindEditableNoteTable(const HeadingID: string; out Heading: IHTMLElement): IHTMLElement;
//kt //codex added entire function 12/14/26
var
  Matches: TInterfaceList;
  Header: IHTMLElement;
begin
  Result := nil;
  Heading := nil;
  //kt //codex original --> if not EditingNoteActive or not InEditMode or (FHTMLEditMode <> emHTML) or
  //kt //codex original -->    not Assigned(HtmlEditor) or not HtmlEditor.Editable or not Assigned(HtmlEditor.DOC) or
  //kt //codex original -->    not Assigned(HtmlEditor.DOC.body) then begin
  if ActiveTableEditIEN <= 0 then begin //kt //codex 12/20/26
    Exit;
  end;
  Matches := TInterfaceList.Create;
  try
    HtmlEditor.GetElementsArrayById(HeadingID, Matches);
    if Matches.Count <> 1 then begin
      Exit;
    end;
    Heading := IHTMLElement(Matches[0]);
    Header := Heading.parentElement;
    if not SameText(Heading.tagName, 'STRONG') or not Assigned(Header) then begin
      Exit;
    end;
    Result := Header.parentElement;
    if Assigned(Result) and not SameText(HTMLElement_GetClassName(Result), NoteTableClass) then begin
      Result := nil;
    end;
  finally
    Matches.Free;
  end;
end;

function TfrmNotes.FormatInsertedNoteTables(const HTML: string): string;
//kt //codex added entire function 12/20/26
var
  Converted: Integer;
  Skipped: TStringList;
  Source, Formatted: string;
begin
  Result := HTML;
  if not HasTaggedNoteTables(HTML) then begin
    Exit;
  end;
  Source := HTML;
  if not TextIsHTML(Source) and (Pos(#10, Source) > 0) and (Pos('<', Source) = 0) then begin
    Source := Text2HTML(Source, False);
  end;
  Skipped := TStringList.Create;
  try
    Formatted := FormatNoteTables(Source, Converted, Skipped);
    if Converted > 0 then begin
      Result := Formatted;
    end;
  finally
    Skipped.Free;
  end;
end;

//kt //codex 12/24/26 -- prior code below --
//kt //codex original --> function TryReadNoteDataRow(const Line: string; out RowLabel, Value: string): Boolean;
//kt //codex original --> //kt //codex added entire function 12/20/26
//kt //codex original --> var
//kt //codex original -->   Text: string;
//kt //codex original -->   Separator: Integer;
//kt //codex original --> begin
//kt //codex original -->   Text := StringReplace(Line, #160, ' ', [rfReplaceAll]);
//kt //codex original -->   Separator := Pos(' ->', Text);
//kt //codex original -->   if (Separator <= 1) or ((Separator + 2 < Length(Text)) and (Text[Separator + 3] <> ' ')) then begin
//kt //codex original -->     Exit(False);
//kt //codex original -->   end;
//kt //codex original -->   RowLabel := Trim(Copy(Text, 1, Separator - 1));
//kt //codex original -->   Value := Trim(Copy(Text, Separator + 3, MaxInt));
//kt //codex original -->   Result := RowLabel <> '';
//kt //codex original --> end;

//kt //codex original --> //kt //codex original --> procedure CollectNoteDataChanges(Original, Edited, Changes: TStrings);
//kt //codex original --> procedure CollectNoteDataChanges(Original, Edited, Changes: TStrings; WholeTable: Boolean); //kt //codex 12/23/26
function CollectNoteDataChanges(Original, Edited, Changes, PriorValues, KnownLabels: TStrings; //kt //codex 12/24/26
  WholeTable: Boolean): Boolean; //kt //codex 12/23/26
//kt //codex added entire procedure 12/20/26
var
  //kt //codex original --> Line, PriorLine, RowLabel, Value, PriorLabel, PriorValue: string;
  //kt //codex original --> Unchanged: Boolean;
  PriorRows, EditedRows: TStringList; //kt //codex 12/23/26
  Matches: TArray<Integer>; //kt //codex 12/23/26
  Index: Integer; //kt //codex 12/23/26
  OriginalLine, OriginalLabel, OriginalValue: string; //kt //codex 12/24/26

  //kt //codex original --> function ReadRow(const Text: string; out KeyName, RowValue: string): Boolean; //kt //codex 12/23/26
  //kt //codex original --> begin //kt //codex 12/23/26
    //kt //codex original --> if TryReadNoteDataRow(Text, KeyName, RowValue) then begin //kt //codex 12/23/26
      //kt //codex original --> Exit(Trim(RowValue) <> ''); //kt //codex 12/23/26
    //kt //codex original --> end; //kt //codex 12/23/26
    //kt //codex original --> if not WholeTable or (Trim(Text) = '') then begin //kt //codex 12/23/26
      //kt //codex original --> Exit(False); //kt //codex 12/23/26
    //kt //codex original --> end; //kt //codex 12/23/26
    //kt //codex original --> KeyName := '!'; //kt //codex 12/23/26
    //kt //codex original --> RowValue := Text; //kt //codex 12/23/26
    //kt //codex original --> Result := True; //kt //codex 12/23/26
  //kt //codex original --> end; //kt //codex 12/23/26
  procedure ReadRows(Source, Rows: TStrings); //kt //codex 12/23/26
  //kt //codex added entire procedure 12/23/26 //kt //codex 12/23/26
  var //kt //codex 12/23/26
    Line, KeyName, RowValue: string; //kt //codex 12/23/26
  begin //kt //codex 12/23/26
    for Line in Source do begin //kt //codex 12/23/26
      if not TryReadNoteDataRow(Line, KeyName, RowValue, '', KnownLabels) then begin //kt //codex 12/24/26
        if not WholeTable then begin //kt //codex 12/23/26
          Continue; //kt //codex 12/23/26
        end; //kt //codex 12/23/26
        KeyName := '!'; //kt //codex 12/23/26
        RowValue := Line; //kt //codex 12/23/26
      end; //kt //codex 12/23/26
      if (Trim(RowValue) <> '') and (IndexOfTableDataRow(Rows, KeyName, RowValue) < 0) then begin //kt //codex 12/23/26
        Rows.Add(KeyName + #9 + RowValue); //kt //codex 12/23/26
      end; //kt //codex 12/23/26
    end; //kt //codex 12/23/26
  end; //kt //codex 12/23/26

begin
  Changes.Clear;
  //kt //codex original --> for Line in Edited do begin
    //kt //codex original --> //kt //codex original --> if not TryReadNoteDataRow(Line, RowLabel, Value) then begin //kt //codex 12/23/26
      //kt //codex original --> //kt //codex original --> if not WholeTable then begin //kt //codex 12/23/26
        //kt //codex original --> //kt //codex original --> Continue; //kt //codex 12/23/26
      //kt //codex original --> //kt //codex original --> end; //kt //codex 12/23/26
      //kt //codex original --> //kt //codex original --> RowLabel := '!'; //kt //codex 12/23/26
      //kt //codex original --> //kt //codex original --> Value := Line; //kt //codex 12/23/26
    //kt //codex original --> //kt //codex original --> end; //kt //codex 12/23/26
    //kt //codex original --> //kt //codex original --> if Trim(Value) = '' then begin //kt //codex 12/23/26
      //kt //codex original --> //kt //codex original --> Continue; //kt //codex 12/23/26
    //kt //codex original --> //kt //codex original --> end; //kt //codex 12/23/26
    //kt //codex original --> //kt //codex original --> if WholeTable then begin //kt //codex 12/23/26
      //kt //codex original --> //kt //codex original --> Changes.Add(RowLabel + #9 + Value); //kt //codex 12/23/26
      //kt //codex original --> //kt //codex original --> Continue;
    //kt //codex original --> //kt //codex original --> end;
    //kt //codex original --> if not ReadRow(Line, RowLabel, Value) then begin //kt //codex 12/23/26
      //kt //codex original --> Continue; //kt //codex 12/23/26
    //kt //codex original --> end; //kt //codex 12/23/26
    //kt //codex original --> Unchanged := False;
    //kt //codex original --> for PriorLine in Original do begin
      //kt //codex original --> //kt //codex original --> if TryReadNoteDataRow(PriorLine, PriorLabel, PriorValue) and
      //kt //codex original --> if ReadRow(PriorLine, PriorLabel, PriorValue) and //kt //codex 12/23/26
        //kt //codex original --> SameText(RowLabel, PriorLabel) and (Value = PriorValue) then begin
        //kt //codex original --> Unchanged := True;
        //kt //codex original --> Break;
  PriorValues.Clear; //kt //codex 12/23/26
  PriorRows := TStringList.Create; //kt //codex 12/23/26
  EditedRows := TStringList.Create; //kt //codex 12/23/26
  try //kt //codex 12/23/26
    PriorRows.NameValueSeparator := #9; //kt //codex 12/23/26
    EditedRows.NameValueSeparator := #9; //kt //codex 12/23/26
    for OriginalLine in Original do begin //kt //codex 12/24/26 -- begin mod --
      if TryReadNoteDataRow(OriginalLine, OriginalLabel, OriginalValue) then begin
        KnownLabels.Add(OriginalLabel);
      end;
    end; //kt //codex 12/24/26 -- end mod --
    ReadRows(Original, PriorRows); //kt //codex 12/23/26
    ReadRows(Edited, EditedRows); //kt //codex 12/23/26
    if WholeTable then begin //kt //codex 12/23/26
      if not MatchTableDataRows(PriorRows, EditedRows, Matches) then begin //kt //codex 12/23/26
        Exit(False); //kt //codex 12/23/26
      end; //kt //codex 12/23/26
    end; //kt //codex 12/23/26
    for Index := 0 to EditedRows.Count - 1 do begin //kt //codex 12/23/26
      if IndexOfTableDataRow(PriorRows, EditedRows.Names[Index], EditedRows.ValueFromIndex[Index]) >= 0 then begin //kt //codex 12/23/26
        Continue; //kt //codex 12/23/26
      end; //kt //codex 12/23/26
      Changes.Add(EditedRows[Index]); //kt //codex 12/23/26
      if WholeTable then begin //kt //codex 12/23/26
        if Matches[Index] >= 0 then begin //kt //codex 12/23/26
          PriorValues.Add(PriorRows.ValueFromIndex[Matches[Index]]); //kt //codex 12/23/26
          Continue; //kt //codex 12/23/26
        end; //kt //codex 12/23/26
      end; //kt //codex 12/23/26
      PriorValues.Add(''); //kt //codex 12/23/26
    end;
    //kt //codex original --> if not Unchanged then begin
      //kt //codex original --> Changes.Add(RowLabel + #9 + Value);
    //kt //codex original --> end;
    Result := True; //kt //codex 12/23/26
  finally //kt //codex 12/23/26
    EditedRows.Free; //kt //codex 12/23/26
    PriorRows.Free; //kt //codex 12/23/26
  end;
end;

function TfrmNotes.SaveNoteTableRows(const DFN, TableHeading: string; NoteIEN: Int64;
  //kt //codex original --> Changes, Updates: TStrings): string;
  //kt //codex original --> Original, Edited, Updates: TStrings): string; //kt //codex 12/23/26
  Original, Edited, SharedRows, SavedIENS, Updates: TStrings): string; //kt //codex 12/24/26
//kt //codex added entire function 12/20/26
var
  Entries: TArray<TTableDiscreteEntry>;
  Entry: TTableDiscreteEntry;
  TableInfo: TEditableNoteTable;
  //kt //codex original --> ChangesByKey, CurrentHeadings, TargetKeys, TargetRows, Matches: TStringList;
  Changes, ChangesByKey, CurrentHeadings, TargetKeys, TargetRows, Matches: TStringList; //kt //codex 12/23/26
  //kt //codex original --> Match, KeySpec, Value, LabelText: string;
  PriorValues, Corrections, CorrectedKeys, KnownLabels: TStringList; //kt //codex 12/24/26
  TableSection, OriginalLine, SharedRow: string; //kt //codex 12/24/26
  Match, KeySpec, Value, LabelText, SectionName, SectionIEN, RowIENS, CurrentIENS, NewIENS: string; //kt //codex 12/24/26
  KeyCount: Integer; //kt //codex 12/23/26
  //kt //codex original --> Index, LinkIndex, ExistingIndex, TargetIndex: Integer;
  Index, LinkIndex, TargetIndex, TableEntryCount: Integer; //kt //codex 12/23/26
  WholeTable: Boolean; //kt //codex 12/23/26


  function FindLink(const Heading, DisplayLabel: string): Integer;
  var
    Item, WildcardIndex: Integer; //kt //codex 12/20/26
  begin
    Result := -1;
    WildcardIndex := -1; //kt //codex 12/20/26
    for Item := 0 to High(Entries) do begin
      if not SameText(Trim(Entries[Item].TableHeading), Trim(Heading)) then begin //kt //codex 12/20/26
        Continue; //kt //codex 12/20/26
      end; //kt //codex 12/20/26
      if SameText(Trim(Entries[Item].DisplayLabel), Trim(DisplayLabel)) and //kt //codex 12/20/26
        not SameText(Piece(Entries[Item].KeySpec, '@', 1), '*') then begin //kt //codex 12/20/26
        if Result >= 0 then begin
          Exit(-2);
        end;
        Result := Item;
      end else if SameText(Trim(Entries[Item].DisplayLabel), '*') and //kt //codex 12/20/26
        SameText(Piece(Entries[Item].KeySpec, '@', 1), '*') then begin //kt //codex 12/20/26
        if WildcardIndex >= 0 then begin //kt //codex 12/20/26
          Exit(-2); //kt //codex 12/20/26
        end; //kt //codex 12/20/26
        WildcardIndex := Item; //kt //codex 12/20/26
      end;
    end;
    if (Result < 0) and (WildcardIndex >= 0) then begin //kt //codex 12/20/26
      Result := WildcardIndex; //kt //codex 12/20/26
    end; //kt //codex 12/20/26
  end;

begin
  Updates.Clear;
  //kt //codex original --> Result := ListTableDiscreteEntries(DFN, Entries);
  Result := ListTableDiscreteEntries(DFN, Entries, True); //kt //codex 12/23/26
  if Result <> '1^OK' then begin
    Exit;
  end;
  if (Patient.DFN <> DFN) or (ActiveTableEditIEN <> NoteIEN) then begin
    Exit('-1^The note context changed.');
  end;
  TableEntryCount := 0; //kt //codex 12/23/26
  WholeTable := False; //kt //codex 12/23/26
  for Entry in Entries do begin //kt //codex 12/23/26
    if SameText(Trim(Entry.TableHeading), Trim(TableHeading)) then begin //kt //codex 12/23/26
      Inc(TableEntryCount); //kt //codex 12/23/26
      WholeTable := Entry.WholeTable; //kt //codex 12/23/26
    end; //kt //codex 12/23/26
  end; //kt //codex 12/23/26
  if TableEntryCount = 0 then begin //kt //codex 12/23/26
    Exit; //kt //codex 12/23/26
  end; //kt //codex 12/23/26
  WholeTable := WholeTable and (TableEntryCount = 1); //kt //codex 12/23/26
  Changes := TStringList.Create; //kt //codex 12/23/26
  PriorValues := TStringList.Create; //kt //codex 12/23/26
  Corrections := TStringList.Create; //kt //codex 12/23/26
  CorrectedKeys := TStringList.Create; //kt //codex 12/23/26
  ChangesByKey := TStringList.Create;
  CurrentHeadings := TStringList.Create;
  TargetKeys := TStringList.Create;
  TargetRows := TStringList.Create;
  Matches := TStringList.Create;
  KnownLabels := TStringList.Create; //kt //codex 12/24/26
  try
    Changes.NameValueSeparator := #9; //kt //codex 12/23/26
    ChangesByKey.NameValueSeparator := #9;
    //kt //codex original --> CollectNoteDataChanges(Original, Edited, Changes, WholeTable); //kt //codex 12/23/26
    Corrections.NameValueSeparator := #9; //kt //codex 12/23/26
    TableSection := ''; //kt //codex 12/24/26 -- begin mod --
    for Entry in Entries do begin
      if SameText(Trim(Entry.TableHeading), Trim(TableHeading)) then begin
        if Entry.WholeTable then begin
          TableSection := Piece(Entry.KeySpec, '@', 2);
        end else begin
          KnownLabels.Add(Trim(Entry.DisplayLabel));
        end;
      end;
    end;
    if TableSection <> '' then begin
      for OriginalLine in Original do begin
        if (Pos('~', OriginalLine) > 1) and
          not TryReadNoteDataRow(OriginalLine, LabelText, Value, '', KnownLabels) then begin
          if SharedRows.Count = 0 then begin
            Result := ListAllTableData(SharedRows, DFN);
            if Result <> '1^OK' then begin
              Exit;
            end;
          end;
          SectionName := '';
          for SharedRow in SharedRows do begin
            if Piece(SharedRow, '^', 1) = '0' then begin
              SectionName := Piece(SharedRow, '^', 2);
            end else if SameText(SectionName, TableSection) then begin
              KnownLabels.Add(Piece(SharedRow, '^', 2));
            end;
          end;
          Break;
        end;
      end;
    end; //kt //codex 12/24/26 -- end mod --
    if not CollectNoteDataChanges(Original, Edited, Changes, PriorValues, KnownLabels, WholeTable) then begin //kt //codex 12/24/26
      Exit('-1^Save the corrections first, then add or rearrange rows in a separate edit.'); //kt //codex 12/23/26
    end; //kt //codex 12/23/26
    for Index := 0 to Changes.Count - 1 do begin
      LabelText := Changes.Names[Index];
      LinkIndex := FindLink(TableHeading, LabelText);
      if LinkIndex = -2 then begin
        Exit('-1^More than one linked row is named "' + LabelText + '" in "' + TableHeading + '".');
      end;
      if LinkIndex < 0 then begin
        Continue;
      end;
      KeySpec := Entries[LinkIndex].KeySpec;
      if SameText(Piece(KeySpec, '@', 1), '*') then begin //kt //codex 12/20/26
        KeySpec := LabelText + '@' + Piece(KeySpec, '@', 2); //kt //codex 12/20/26
      end; //kt //codex 12/20/26
      Value := Changes.ValueFromIndex[Index];
      if PriorValues[Index] <> '' then begin //kt //codex 12/23/26
        SectionName := Piece(KeySpec, '@', 2); //kt //codex 12/23/26
        if SharedRows.Count = 0 then begin //kt //codex 12/23/26
          Result := ListAllTableData(SharedRows, DFN); //kt //codex 12/23/26
          if Result <> '1^OK' then begin //kt //codex 12/23/26
            Exit; //kt //codex 12/23/26
          end; //kt //codex 12/23/26
        end; //kt //codex 12/23/26
        if not FindTableDataValueIENS(SharedRows, SectionName, LabelText, PriorValues[Index], //kt //codex 12/23/26
          RowIENS, SectionIEN, KeyCount) then begin //kt //codex 12/23/26
          Exit('-1^Could not uniquely match an original row in ' + SectionName + '.'); //kt //codex 12/23/26
        end; //kt //codex 12/23/26
        Corrections.Add(RowIENS + #9 + Value); //kt //codex 12/23/26
        if (LabelText <> '!') and (KeyCount = 1) then begin //kt //codex 12/23/26
          CorrectedKeys.Add(LabelText); //kt //codex 12/23/26
        end; //kt //codex 12/23/26
        Continue; //kt //codex 12/23/26
      end; //kt //codex 12/23/26
      //kt //codex original --> ExistingIndex := ChangesByKey.IndexOfName(KeySpec);
      //kt //codex original --> if ExistingIndex < 0 then begin
      if IndexOfTableDataRow(ChangesByKey, KeySpec, Value) < 0 then begin //kt //codex 12/23/26
        ChangesByKey.Add(KeySpec + #9 + Value);
      //kt //codex original --> end else if ChangesByKey.ValueFromIndex[ExistingIndex] <> Value then begin
        //kt //codex original --> Exit('-1^Conflicting changes for "' + KeySpec + '".');
      end; //kt //codex 12/23/26
    end; //kt //codex 12/23/26
    for Index := 0 to Corrections.Count - 1 do begin //kt //codex 12/23/26
      if (Patient.DFN <> DFN) or (ActiveTableEditIEN <> NoteIEN) then begin //kt //codex 12/23/26
        Exit('-1^The note context changed.'); //kt //codex 12/23/26
      end; //kt //codex 12/23/26
      //kt //codex original --> Result := EditTableDataValue(DFN, Corrections.Names[Index], Corrections.ValueFromIndex[Index]);
      RowIENS := Corrections.Names[Index]; //kt //codex 12/24/26
      CurrentIENS := SavedIENS.Values[RowIENS]; //kt //codex 12/24/26
      if CurrentIENS = '' then begin //kt //codex 12/24/26
        CurrentIENS := RowIENS; //kt //codex 12/24/26
      end; //kt //codex 12/24/26
      Result := EditTableDataValue(DFN, CurrentIENS, Corrections.ValueFromIndex[Index], NewIENS); //kt //codex 12/24/26
      if Result <> '1^OK' then begin //kt //codex 12/23/26
        Exit; //kt //codex 12/23/26
      end; //kt //codex 12/23/26
      SavedIENS.Values[RowIENS] := NewIENS; //kt //codex 12/24/26
    end; //kt //codex 12/23/26
    for Index := CorrectedKeys.Count - 1 downto 0 do begin //kt //codex 12/23/26
      if ChangesByKey.IndexOfName(CorrectedKeys[Index] + '@' + SectionName) >= 0 then begin //kt //codex 12/23/26
        CorrectedKeys.Delete(Index); //kt //codex 12/23/26
      end; //kt //codex 12/23/26
    end; //kt //codex 12/23/26
    if CorrectedKeys.Count > 0 then begin //kt //codex 12/23/26
      Result := ListTableLinkUpdates(Updates, DFN, SectionIEN, CorrectedKeys); //kt //codex 12/23/26
      if Result <> '1^OK' then begin //kt //codex 12/23/26
        Exit; //kt //codex 12/23/26
      end;
    end;
    if ChangesByKey.Count = 0 then begin
      Exit;
    end;
    IndexEditableNoteTables;
    CurrentHeadings.CaseSensitive := False;
    for TableInfo in FEditableNoteTables do begin
      CurrentHeadings.Add(TableInfo.Name);
    end;
    for Index := 0 to High(Entries) do begin
      Entry := Entries[Index];
      if CurrentHeadings.IndexOf(Trim(Entry.TableHeading)) < 0 then begin //kt //codex 12/20/26
        Continue;
      end;
      if SameText(Piece(Entry.KeySpec, '@', 1), '*') then begin //kt //codex 12/20/26
        for TargetIndex := 0 to ChangesByKey.Count - 1 do begin //kt //codex 12/20/26
          KeySpec := ChangesByKey.Names[TargetIndex]; //kt //codex 12/20/26
          if not SameText(Piece(KeySpec, '@', 2), Piece(Entry.KeySpec, '@', 2)) then begin //kt //codex 12/20/26
            Continue; //kt //codex 12/20/26
          end; //kt //codex 12/20/26
          if (Piece(KeySpec, '@', 1) = '!') or (TableDataKeyCount(ChangesByKey, KeySpec) <> 1) then begin //kt //codex 12/23/26
            Continue; //kt //codex 12/23/26
          end; //kt //codex 12/23/26
          TargetKeys.Add(KeySpec); //kt //codex 12/20/26
          TargetRows.Add(Entry.TableIEN + '^' + Entry.TableHeading + '^' + //kt //codex 12/20/26
            Piece(KeySpec, '@', 1) + '^' + KeySpec); //kt //codex 12/20/26
        end; //kt //codex 12/20/26
        Continue; //kt //codex 12/20/26
      end; //kt //codex 12/20/26
      if FindLink(Entry.TableHeading, Entry.DisplayLabel) <> Index then begin //kt //codex 12/20/26
        Continue; //kt //codex 12/20/26
      //kt //codex original --> end; //kt //codex 12/20/26
      end; //kt //codex 12/23/26
      if TableDataKeyCount(ChangesByKey, Entry.KeySpec) <> 1 then begin //kt //codex 12/23/26
        Continue; //kt //codex 12/23/26
      end; //kt //codex 12/23/26

      TargetKeys.Add(Entry.KeySpec); //kt //codex 12/20/26
      TargetRows.Add(Entry.TableIEN + '^' + Entry.TableHeading + '^' + //kt //codex 12/20/26
        Entry.DisplayLabel + '^' + Entry.KeySpec); //kt //codex 12/20/26
    end;
    if (Patient.DFN <> DFN) or (ActiveTableEditIEN <> NoteIEN) then begin //kt //codex 12/23/26
      Exit('-1^The note context changed.'); //kt //codex 12/23/26
    end; //kt //codex 12/23/26
    Result := SetNoteTableValues(DFN, ChangesByKey, TargetKeys, Matches);
    if Result <> '1^OK' then begin
      Exit;
    end;
    for Match in Matches do begin
      TargetIndex := StrToIntDef(Piece(Match, '^', 1), 0) - 1;
      if (TargetIndex >= 0) and (TargetIndex < TargetRows.Count) then begin
        Updates.Add(TargetRows[TargetIndex] + '^' + Piece(Match, '^', 2));
      end;
    end;
  finally
    Matches.Free;
    TargetRows.Free;
    TargetKeys.Free;
    CurrentHeadings.Free;
    ChangesByKey.Free;
    Changes.Free; //kt //codex 12/23/26
    PriorValues.Free; //kt //codex 12/23/26
    Corrections.Free; //kt //codex 12/23/26
    KnownLabels.Free; //kt //codex 12/24/26
    CorrectedKeys.Free; //kt //codex 12/23/26
  end;
end;

function PreviousNoteDataRowIndent(const EditedLine: string; OriginalLines, OriginalRows: TStrings): Integer;
//kt //codex added entire function 12/20/26
var
  RowLabel, PriorLabel, UnusedValue: string;
  Index, MatchIndex: Integer;
begin
  Result := -1;
  if not TryReadNoteDataRow(EditedLine, RowLabel, UnusedValue) then begin
    Exit;
  end;
  MatchIndex := -1;
  for Index := 0 to OriginalLines.Count - 1 do begin
    if TryReadNoteDataRow(OriginalLines[Index], PriorLabel, UnusedValue) and SameText(PriorLabel, RowLabel) then begin
      if MatchIndex >= 0 then begin
        Exit;
      end;
      MatchIndex := Index;
    end;
  end;
  if MatchIndex >= 0 then begin
    Result := NoteTableRowIndent(OriginalRows[MatchIndex]);
  end;
end;

const
  InitialMedicationHeading = 'MEDICATIONS';
  FinalMedicationHeading = 'FINAL MEDICATIONS';

procedure TfrmNotes.FormatPastedMedicationTables(const TemplateHTML: string);
//kt //codex added entire procedure 12/21/26
var
  Body: IHTMLElement;
  BodyRange: IHTMLBodyElement;
  Selection: IHTMLTxtRange;
  Bookmark: WideString;
  Names, Skipped: TStringList;
  UpdatedHTML: string;
  Converted, ScrollPosition: Integer;
begin
  if (ActiveTableEditIEN <= 0) or not ContainsText(TemplateHTML, 'MEDICATIONS') then begin
    Exit;
  end;
  Body := HtmlEditor.DOC.body;
  Names := TStringList.Create;
  Skipped := TStringList.Create;
  try
    Names.Add(InitialMedicationHeading);
    Names.Add(FinalMedicationHeading);
    // The editor can normalize the template markup when it pastes it.
    UpdatedHTML := FormatNoteTables(Body.innerHTML, Converted, Skipped, Names);
    if Converted = 0 then begin
      Exit;
    end;
    ScrollPosition := HtmlEditor.GetScrollLocation;
    Selection := HtmlEditor.GetTextRange;
    Bookmark := '';
    if Assigned(Selection) then begin
      Bookmark := Selection.getBookmark;
    end;
    Body.innerHTML := UpdatedHTML;
    HtmlEditor.KeyStruck := True;
    FChanged := True;
    GLOBAL_HTMLTemplateDialogsMgr.SyncFromHTMLDocument(HtmlEditor);
    try
      if (Bookmark <> '') and Supports(Body, IHTMLBodyElement, BodyRange) then begin
        Selection := BodyRange.createTextRange;
        if Assigned(Selection) and Selection.moveToBookmark(Bookmark) then begin
          Selection.select;
        end;
      end;
    except
      // Rebuilding the table markup can invalidate the saved bookmark.
    end;
    HtmlEditor.ScrollDoc(ScrollPosition);
  finally
    Skipped.Free;
    Names.Free;
  end;
end;

function MedicationText(const Text: string): string;
//kt //codex added entire function 12/21/26
begin
  Result := Trim(StringReplace(Text, #160, ' ', [rfReplaceAll]));
end;

function MedicationTagPosition(const Text: string): Integer;
//kt //codex added entire function 12/21/26
var
  HospitalTag, AutoTag: Integer;
begin
  HospitalTag := Pos('[HOSP', Text);
  AutoTag := Pos('[Auto', Text);
  Result := HospitalTag;
  if (Result = 0) or ((AutoTag > 0) and (AutoTag < Result)) then begin
    Result := AutoTag;
  end;
end;

function MedicationWithoutTags(const Text: string): string;
//kt //codex added entire function 12/21/26
var
  TagPosition: Integer;
begin
  TagPosition := MedicationTagPosition(Text);
  Result := MedicationText(Text);
  if TagPosition > 0 then begin
    Result := MedicationText(Copy(Text, 1, TagPosition - 1));
  end;
end;

function MedicationHeading(FinalTable: Boolean): string;
//kt //codex added entire function 12/21/26
begin
  Result := InitialMedicationHeading;
  if FinalTable then begin
    Result := FinalMedicationHeading;
  end;
end;

function TfrmNotes.FindMedicationTable(FinalTable: Boolean): string;
//kt //codex added entire function 12/21/26
var
  Info: TEditableNoteTable;
begin
  Result := '';
  if ActiveTableEditIEN <= 0 then begin
    Exit;
  end;
  IndexEditableNoteTables;
  for Info in FEditableNoteTables do begin
    if not SameText(Info.Name, MedicationHeading(FinalTable)) then begin
      Continue;
    end;
    if Result <> '' then begin
      Exit('');
    end;
    Result := Info.ID;
  end;
end;

function TfrmNotes.ReadMedicationTable(FinalTable: Boolean; Lines: TStrings): Boolean;
//kt //codex added entire function 12/21/26
var
  TableID: string;
  Table, Heading, Row: IHTMLElement;
  Rows: IHTMLElementCollection;
  Index: Integer;
begin
  TableID := FindMedicationTable(FinalTable);
  if TableID = '' then begin
    Exit(False);
  end;
  Table := FindEditableNoteTable(TableID, Heading);
  Result := Assigned(Table);
  if Result then begin
    Rows := (Table as IHTMLElement2).getElementsByTagName('CODE');
    for Index := 0 to Rows.length - 1 do begin
      Row := Rows.item(Index, EmptyParam) as IHTMLElement;
      Lines.Add(MedicationText(Row.innerText));
    end;
  end;
end;

procedure TfrmNotes.EditMedicationTable(const DFN: string; NoteIEN: Int64; FinalTable: Boolean);
//kt //codex added entire procedure 12/21/26
var
  TableID: string;
begin
  if (NoteIEN <= 0) or (ActiveTableEditIEN <> NoteIEN) or (Patient.DFN <> DFN) then begin
    Exit;
  end;
  TableID := FindMedicationTable(FinalTable);
  if TableID <> '' then begin
    HandleNoteTableAction(TableID, False);
  end;
end;

function MedicationLinkLabel(Links: TStrings; const TableName, Line: string;
  out LabelText, Value: string): Boolean;
//kt //codex added entire function 12/21/26
var
  Link, Prefix, Suffix: string;
  Separator, Index: Integer;
begin
  Result := False;
  Separator := Pos(' = ', Line);
  if Separator = 0 then begin
    Separator := Pos(':', Line);
  end;
  if Separator < 2 then begin
    Exit;
  end;
  LabelText := MedicationText(Copy(Line, 1, Separator - 1));
  Value := MedicationText(Copy(Line, Separator + 1, MaxInt));
  if Copy(Value, 1, 1) = '=' then begin
    Value := TrimLeft(Copy(Value, 2, MaxInt));
  end;
  for Link in Links do begin
    if not SameText(TableName, Trim(Piece(Link, '^', 2))) or
      (Piece(Link, '^', 4) <> '#@MEDICATIONS') then begin
      Continue;
    end;
    Prefix := Trim(Piece(Link, '^', 3)) + '-';
    if not StartsText(Prefix, LabelText) then begin
      Continue;
    end;
    Suffix := Copy(LabelText, Length(Prefix) + 1, MaxInt);
    if Suffix = '' then begin
      Continue;
    end;
    for Index := 1 to Length(Suffix) do begin
      if not CharInSet(Suffix[Index], ['0'..'9']) then begin
        Break;
      end;
      if Index = Length(Suffix) then begin
        Exit(True);
      end;
    end;
  end;
end;

function CollectMedicationChanges(Links: TStrings; const TableName: string;
  Original, Edited: TStrings; out Changes: TArray<TNoteMedicationChange>): string;
//kt //codex added entire function 12/21/26
var
  I, J, Match, ChangeIndex: Integer; //kt //codex 12/29/26
  LabelText, OtherLabel, OldValue, NewValue, Candidate: string;
  Change: TNoteMedicationChange;
  Seen: TStringList;

  procedure AddChange;
  begin
    if (OldValue = '') or (NewValue = '') or (OldValue = NewValue) then begin
      Exit;
    end;
    Change.BeforeText := OldValue;
    Change.AfterText := NewValue;
    Change.OriginalLine := ChangeIndex;
    Change.EditedLine := Match;
    SetLength(Changes, Length(Changes) + 1);
    Changes[High(Changes)] := Change;
  end;

begin
  Result := '';
  Changes := nil;
  if SameText(TableName, FinalMedicationHeading) then begin
    Exit;
  end;
  Seen := TStringList.Create;
  try
    for I := 0 to Original.Count - 1 do begin
      if not MedicationLinkLabel(Links, TableName, Original[I], LabelText, OldValue) then begin
        Continue;
      end;
      if Seen.IndexOf(LabelText) >= 0 then begin
        Exit('More than one medication row is labeled "' + LabelText + '".');
      end;
      Seen.Add(LabelText);
      Match := -1;
      for J := 0 to Edited.Count - 1 do begin
        if MedicationLinkLabel(Links, TableName, Edited[J], OtherLabel, Candidate) and
          SameText(LabelText, OtherLabel) then begin
          if Match >= 0 then begin
            Exit('More than one medication row is labeled "' + LabelText + '".');
          end;
          Match := J;
          NewValue := Candidate;
        end;
      end;
      if (Match < 0) or ((OldValue = '') <> (NewValue = '')) then begin
        Exit('Use the initial or final medication table to add or remove medication entries.');
      end;
      ChangeIndex := I;
      AddChange;
    end;
    for Candidate in Edited do begin
      if MedicationLinkLabel(Links, TableName, Candidate, LabelText, NewValue) and
        (Seen.IndexOf(LabelText) < 0) then begin
        Exit('Use the initial or final medication table to add medication entries.');
      end;
    end;
  finally
    Seen.Free;
  end;
end;

function MedicationEditorPrefix(Index: Integer): string;
//kt //codex added entire function 12/29/26
begin
  Result := Format('ID%.3d - ', [Index + 1]);
end;

function IsMedicationEditorText(const Text: string): Boolean;
//kt //codex added entire function 12/29/26
begin
  Result := (Text <> '') and not StartsText('#', Text);
end;

procedure BuildMedicationEditorLines(Original, EditorLines: TStrings);
//kt //codex added entire procedure 12/29/26
var
  Index: Integer;
begin
  EditorLines.Clear;
  EditorLines.Add('# Keep the ID when editing or moving a row. Delete the line to remove it.');
  EditorLines.Add('# For a new row, type the medication on a line without an ID.');
  for Index := 0 to Original.Count - 1 do begin
    if IsMedicationEditorText(MedicationText(Original[Index])) then begin
      EditorLines.Add(MedicationEditorPrefix(Index) + Original[Index]);
    end;
  end;
end;

function ReadMedicationEditorLines(Original, Edited: TStrings;
  out Changes: TArray<TNoteMedicationChange>): string;
//kt //codex added entire function 12/29/26
var
  Lines: TStringList;
  Seen: TArray<Boolean>;
  Replacements: TArray<string>;
  Line, Value, Prefix: string;
  Index, ID, Separator: Integer;

  procedure AddChange(const BeforeText, AfterText: string);
  var
    Change: TNoteMedicationChange;
  begin
    if BeforeText = AfterText then begin
      Exit;
    end;
    Change.BeforeText := BeforeText;
    Change.AfterText := AfterText;
    Change.OriginalLine := -1;
    Change.EditedLine := -1;
    SetLength(Changes, Length(Changes) + 1);
    Changes[High(Changes)] := Change;
  end;

begin
  Changes := nil;
  SetLength(Seen, Original.Count);
  SetLength(Replacements, Original.Count);
  Lines := TStringList.Create;
  try
    for Line in Edited do begin
      Value := MedicationText(Line);
      if not IsMedicationEditorText(Value) then begin
        Continue;
      end;
      if StartsText('ID', Value) and (Length(Value) >= 3) and
        CharInSet(Value[3], ['0'..'9']) then begin
        Separator := Pos(' -', Value);
        if (Separator = 0) or
          not TryStrToInt(Copy(Value, 3, Separator - 3), ID) or
          (ID < 1) or (ID > Original.Count) then begin
          Exit('Invalid medication row ID: ' + Value);
        end;
        Index := ID - 1;
        Prefix := MedicationEditorPrefix(Index);
        if (not StartsText(Prefix, Value) and not SameText(TrimRight(Prefix), Value)) or
          not IsMedicationEditorText(MedicationText(Original[Index])) then begin
          Exit('Invalid medication row ID: ' + Value);
        end;
        if Seen[Index] then begin
          Exit(Trim(Prefix) + ' appears more than once. Remove the ID from a new row.');
        end;
        Seen[Index] := True;
        Value := TrimLeft(Copy(Value, Length(TrimRight(Prefix)) + 1, MaxInt));
        if IsMedicationEditorText(Value) then begin
          Replacements[Index] := Value;
          if Value = MedicationText(Original[Index]) then begin
            Lines.Add(Original[Index]);
          end else begin
            Lines.Add(Value);
          end;
        end;
      end else begin
        Lines.Add(Value);
        if not StartsText('*', Value) then begin
          AddChange('', Value);
        end;
      end;
    end;
    for Index := 0 to Original.Count - 1 do begin
      Value := MedicationText(Original[Index]);
      if IsMedicationEditorText(Value) then begin
        AddChange(Value, Replacements[Index]);
      end;
    end;
    Edited.Assign(Lines);
    Result := '';
  finally
    Lines.Free;
  end;
end;

function TfrmNotes.PrepareLinkedMedicationRows(const DFN: string; Links, Medications: TStrings;
  var Updates: TArray<TNoteMedicationUpdate>): string;
//kt //codex added entire function 12/29/26
var
  TableIENs, Desired: TStringList;
  Items: TArray<TTableMedicationItem>;
  Item: TTableMedicationItem;
  Info: TEditableNoteTable;
  Link, HeadingText, IEN, Med, Line, Prefix, Suffix: string;
  Table, Heading, Row: IHTMLElement;
  Rows: IHTMLElementCollection;
  Index, Next, Separator, LastRow, I, J: Integer;

  procedure Queue(RowIndex: Integer; const Value: string; Remove: Boolean);
  var
    Update: TNoteMedicationUpdate;
  begin
    Update.TableID := Info.ID;
    Update.RowIndex := RowIndex;
    Update.Text := Value;
    Update.RemoveRow := Remove;
    SetLength(Updates, Length(Updates) + 1);
    Updates[High(Updates)] := Update;
  end;

begin
  TableIENs := TStringList.Create;
  Desired := TStringList.Create;
  try
    for Link in Links do begin
      if Piece(Link, '^', 4) <> '#@MEDICATIONS' then begin
        Continue;
      end;
      HeadingText := Trim(Piece(Link, '^', 5));
      if HeadingText = '' then begin
        HeadingText := Trim(Piece(Link, '^', 2));
      end;
      IEN := Piece(Link, '^', 1);
      for Info in FEditableNoteTables do begin
        if SameText(Info.Name, HeadingText) and (TableIENs.IndexOf(IEN) < 0) then begin
          TableIENs.Add(IEN);
        end;
      end;
    end;
    Result := ListTableMedications(DFN, TableIENs, Medications, Items);
    if Result <> '1^OK' then begin
      Exit('Could not refresh linked medications. ' + Copy(Result, Pos('^', Result) + 1, MaxInt));
    end;
    Result := '';
    for I := 0 to High(Items) do begin
      Item := Items[I];
      for J := 0 to I - 1 do begin
        if SameText(Item.Heading, Items[J].Heading) and
          ((Item.TableIEN <> Items[J].TableIEN) or SameText(Item.DisplayLabel, Items[J].DisplayLabel)) then begin
          Exit('Ambiguous medication configuration for table "' + Item.Heading + '".');
        end;
      end;
      Prefix := Item.DisplayLabel + '-';
      Desired.Clear;
      for Med in Item.Medications do begin
        Desired.Add(Prefix + IntToStr(Desired.Count + 1) + ' = ' + Med);
      end;
      if Item.ShowEmpty then begin
        Desired.Add(Prefix + IntToStr(Desired.Count + 1) + ' = ');
      end;
      for Info in FEditableNoteTables do begin
        if not SameText(Info.Name, Item.Heading) or SameText(Info.Name, InitialMedicationHeading) or
          SameText(Info.Name, FinalMedicationHeading) then begin
          Continue;
        end;
        Table := FindEditableNoteTable(Info.ID, Heading);
        if not Assigned(Table) then begin
          Continue;
        end;
        Rows := (Table as IHTMLElement2).getElementsByTagName('CODE');
        Next := 0;
        LastRow := -1;
        for Index := 0 to Rows.length - 1 do begin
          Row := Rows.item(Index, EmptyParam) as IHTMLElement;
          Line := MedicationText(Row.innerText);
          if not StartsText(Prefix, Line) then begin
            Continue;
          end;
          Separator := Length(Prefix) + 1;
          while (Separator <= Length(Line)) and CharInSet(Line[Separator], ['0'..'9']) do begin
            Inc(Separator);
          end;
          Suffix := TrimLeft(Copy(Line, Separator, MaxInt));
          if (Separator = Length(Prefix) + 1) or not (StartsText('=', Suffix) or StartsText(':', Suffix)) then begin
            Continue;
          end;
          LastRow := Index;
          if Next < Desired.Count then begin
            if MedicationText(Desired[Next]) <> Line then begin
              Queue(Index, Desired[Next], False);
            end;
            Inc(Next);
          end else begin
            Queue(Index, '', True);
          end;
        end;
        while Next < Desired.Count do begin
          // Negative indices insert after the last matching row, or append when absent.
          Queue(-2 - LastRow, Desired[Next], False);
          Inc(Next);
        end;
      end;
    end;
  finally
    Desired.Free;
    TableIENs.Free;
  end;
end;

function TfrmNotes.PrepareMedicationUpdates(const SourceID: string; Links: TStrings;
  const Changes: TArray<TNoteMedicationChange>; FinalOnly: Boolean;
  out Updates: TArray<TNoteMedicationUpdate>): string;
//kt //codex added entire function 12/21/26
var
  Info: TEditableNoteTable;
  Change: TNoteMedicationChange;
  Update: TNoteMedicationUpdate;
  Table, Heading, Row: IHTMLElement; //kt //codex 12/21/26
  Rows: IHTMLElementCollection;
  Line, LabelText, Value, Replacement, MatchText, Link, CandidateIEN, TableIEN: string;
  Index, MatchIndex, Matches, RequiredMatches, Separator, TagPosition: Integer; //kt //codex 12/21/26
  InitialID, FinalID: string;
  IsInitial, IsFinal, IsPrimary, HasMultipleDefinitions, RemoveRow, AlreadyPlanned: Boolean; //kt //codex 12/21/26
begin
  Updates := nil;
  InitialID := FindMedicationTable(False);
  FinalID := FindMedicationTable(True);
  for Change in Changes do begin
    if Change.BeforeText = '' then begin //kt //codex 12/29/26 -- begin mod --
      if (SourceID = InitialID) and (FinalID <> '') then begin
        Update.TableID := FinalID;
        Update.RowIndex := -1;
        Update.Text := Change.AfterText;
        Update.RemoveRow := False;
        SetLength(Updates, Length(Updates) + 1);
        Updates[High(Updates)] := Update;
      end;
      Continue;
    end; //kt //codex 12/29/26 -- end mod --
    RemoveRow := Change.AfterText = ''; //kt //codex 12/21/26
    RequiredMatches := 0;
    for Info in FEditableNoteTables do begin
      if Info.ID = SourceID then begin
        Continue;
      end;
      IsInitial := SameText(Info.Name, InitialMedicationHeading);
      IsFinal := SameText(Info.Name, FinalMedicationHeading);
      IsPrimary := IsInitial or IsFinal;
      if (IsInitial and (Info.ID <> InitialID)) or (IsFinal and (Info.ID <> FinalID)) then begin
        Continue;
      end;
      if FinalOnly and not IsFinal then begin //kt //codex 12/21/26
        Continue;
      end;
      if (SourceID = InitialID) and not IsPrimary then begin //kt //codex 12/29/26
        Continue; //kt //codex 12/29/26
      end; //kt //codex 12/29/26
      if not IsPrimary then begin
        TableIEN := '';
        HasMultipleDefinitions := False;
        for Link in Links do begin
          if SameText(Info.Name, Trim(Piece(Link, '^', 2))) then begin
            CandidateIEN := Piece(Link, '^', 1);
            if (TableIEN <> '') and (TableIEN <> CandidateIEN) then begin
              HasMultipleDefinitions := True;
              Break;
            end;
            TableIEN := CandidateIEN;
          end;
        end;
        if HasMultipleDefinitions then begin
          Continue;
        end;
      end;
      Table := FindEditableNoteTable(Info.ID, Heading);
      if not Assigned(Table) then begin
        Continue;
      end;
      Rows := (Table as IHTMLElement2).getElementsByTagName('CODE');
      Matches := 0;
      MatchIndex := -1; //kt //codex 12/21/26
      MatchText := '';
      for Index := 0 to Rows.length - 1 do begin
        Row := Rows.item(Index, EmptyParam) as IHTMLElement;
        Line := Row.innerText;
        if IsPrimary then begin
          Value := Line;
        end else if not MedicationLinkLabel(Links, Info.Name, Line, LabelText, Value) then begin
          Continue;
        end;
        if RemoveRow and IsPrimary then begin //kt //codex 12/21/26 -- begin mod --
          // The full row distinguishes entries with different automatic-add dates.
          if MedicationText(Value) <> MedicationText(Change.BeforeText) then begin
            Continue;
          end;
        end else if MedicationWithoutTags(Value) <> MedicationWithoutTags(Change.BeforeText) then begin
          Continue;
        end; //kt //codex 12/21/26 -- end mod --
        if RemoveRow then begin //kt //codex 12/21/26 -- begin mod --
          AlreadyPlanned := False;
          for Update in Updates do begin
            if (Update.TableID = Info.ID) and (Update.RowIndex = Index) then begin //kt //codex 12/21/26
              AlreadyPlanned := True;
              Break;
            end;
          end;
          if AlreadyPlanned then begin
            Continue;
          end;
          // Each deletion consumes one previously unmatched row in this table.
          Matches := 1;
          MatchIndex := Index; //kt //codex 12/21/26
          Break;
        end; //kt //codex 12/21/26 -- end mod --
        Inc(Matches);
        MatchIndex := Index; //kt //codex 12/21/26
        if IsPrimary then begin
          Replacement := Change.AfterText;
          TagPosition := MedicationTagPosition(Value);
          // Initial-table corrections supply the complete replacement row. //kt //codex 12/29/26
          if (SourceID <> InitialID) and (TagPosition > 0) and //kt //codex 12/29/26
            (MedicationTagPosition(Replacement) = 0) then begin //kt //codex 12/29/26
            Replacement := Replacement + ' ' + TrimLeft(Copy(Value, TagPosition, MaxInt));
          end;
          MatchText := Replacement;
        end else begin
          Separator := Pos(' = ', Line);
          if Separator > 0 then begin
            MatchText := LabelText + ' = ';
          end else begin
            MatchText := LabelText + ': ';
          end;
          MatchText := MatchText + MedicationWithoutTags(Change.AfterText);
        end;
      end;
      if Matches > 1 then begin
        Exit('More than one matching medication entry appears in "' + Info.Name + '".');
      end;
      if Matches = 0 then begin
        Continue;
      end;
      for Update in Updates do begin
        if (Update.TableID = Info.ID) and (Update.RowIndex = MatchIndex) then begin //kt //codex 12/21/26
          Exit('More than one change targets the same medication entry in "' + Info.Name + '".');
        end;
      end;
      Update.TableID := Info.ID; //kt //codex 12/21/26
      Update.RowIndex := MatchIndex; //kt //codex 12/21/26
      Update.Text := MatchText;
      Update.RemoveRow := RemoveRow; //kt //codex 12/21/26
      SetLength(Updates, Length(Updates) + 1);
      Updates[High(Updates)] := Update;
      if (FinalOnly and IsFinal) or (not FinalOnly and IsInitial) then begin
        Inc(RequiredMatches);
      end;
    end;
    // Corrections made in the initial table already have their primary destination.
    if not FinalOnly and (SourceID = InitialID) then begin
      Continue;
    end;
    if RequiredMatches <> 1 then begin
      Exit('The previous medication entry must appear once in the ' +
        LowerCase(MedicationHeading(FinalOnly)) + ' table.');
    end;
  end;
  Result := '';
end;

procedure TfrmNotes.ApplyMedicationUpdates(const Updates: TArray<TNoteMedicationUpdate>);
//kt //codex added entire procedure 12/21/26
var
  TableID: string;
  Processed: TStringList;
  Markup: TStringBuilder;
  Update, Candidate: TNoteMedicationUpdate;
  Table, Heading, Row: IHTMLElement;
  Rows: IHTMLElementCollection;
  Index: Integer;
  HasUpdate, Modified: Boolean;
begin
  if Length(Updates) = 0 then begin
    Exit;
  end;
  Processed := TStringList.Create;
  Markup := TStringBuilder.Create;
  try
    for Update in Updates do begin
      TableID := Update.TableID;
      if Processed.IndexOf(TableID) >= 0 then begin
        Continue;
      end;
      Processed.Add(TableID);
      Table := FindEditableNoteTable(TableID, Heading);
      if not Assigned(Table) then begin
        Continue;
      end;
      Rows := (Table as IHTMLElement2).getElementsByTagName('CODE');
      Markup.Clear;
      Markup.Append(string(Heading.parentElement.outerHTML));
      // Build from the original row order and replace the table in one operation.
      for Index := 0 to Rows.length - 1 do begin
        HasUpdate := False;
        for Candidate in Updates do begin
          if (Candidate.TableID = TableID) and (Candidate.RowIndex = Index) then begin
            HasUpdate := True;
            Break;
          end;
        end;
        if HasUpdate and Candidate.RemoveRow then begin
          Continue;
        end;
        Row := Rows.item(Index, EmptyParam) as IHTMLElement;
        if HasUpdate then begin
          Markup.Append(NoteTableRowMarkup(HTMLEncode(Candidate.Text, Modified),
            NoteTableRowIndent(Row.outerHTML)));
        end else begin
          Markup.Append(string(Row.outerHTML));
        end;
        for Candidate in Updates do begin //kt //codex 12/29/26 -- begin mod --
          if (Candidate.TableID = TableID) and (Candidate.RowIndex = -2 - Index) then begin
            Markup.Append(NoteTableRowMarkup(HTMLEncode(Candidate.Text, Modified), NoteTableRowIndent(Row.outerHTML)));
          end;
        end; //kt //codex 12/29/26 -- end mod --
      end;
      for Candidate in Updates do begin //kt //codex 12/29/26 -- begin mod --
        if (Candidate.TableID = TableID) and (Candidate.RowIndex = -1) then begin
          Markup.Append(NoteTableRowMarkup(HTMLEncode(Candidate.Text, Modified)));
        end;
      end; //kt //codex 12/29/26 -- end mod --
      Table.innerHTML := Markup.ToString;
      Table.removeAttribute(NoteTableOriginalAttribute, 0);
    end;
  finally
    Markup.Free;
    Processed.Free;
  end;
end;

procedure TfrmNotes.HandleNoteTableAction(const HeadingID: string; DeleteTable: Boolean);
//kt //codex added entire procedure 12/14/26
var
  Table, Heading, Row: IHTMLElement;
  TableNode: IHTMLDOMNode;
  Rows: IHTMLElementCollection;
  Editor: TfrmTopicTableEdit;
  //kt //codex original --> OriginalLines, OriginalRows, EditedLines, Changes, Updates: TStringList; //kt //codex 12/20/26
  //kt //codex original --> OriginalLines, OriginalRows, EditedLines, Updates: TStringList; //kt //codex 12/23/26
  OriginalLines, OriginalRows, EditedLines, SharedRows, SavedIENS, Updates: TStringList; //kt //codex 12/24/26
  UpdatedMarkup: TStringBuilder;
  NoteIEN: Int64;
  Index, OriginalIndex, ScrollPosition: Integer;
  Name, RowText, DFN, Status, PushError: string; //kt //codex 12/20/26
  MedicationLinks: TStringList; //kt //codex 12/21/26
  MedicationError: string; //kt //codex 12/21/26
  MedicationChanges: TArray<TNoteMedicationChange>; //kt //codex 12/21/26
  MedicationUpdates: TArray<TNoteMedicationUpdate>; //kt //codex 12/21/26
  MedicationChange: TNoteMedicationChange; //kt //codex 12/21/26
  //kt //codex original --> MedicationUpdate: TNoteMedicationUpdate;
  //kt //codex original --> Destination: Integer;
  FinalOnly: Boolean; //kt //codex 12/21/26
  Modified, AutoSaveEnabled: Boolean; //kt //codex 12/20/26
  SharedDataNotice: Boolean; //kt //codex 12/24/26
  DiscreteEntries: TArray<TTableDiscreteEntry>; //kt //codex 12/24/26
  DiscreteEntry: TTableDiscreteEntry; //kt //codex 12/24/26
begin
  try
    Table := FindEditableNoteTable(HeadingID, Heading);
    if not Assigned(Table) then begin
      Exit;
    end;
    NoteIEN := ActiveEditIEN;
    DFN := Patient.DFN; //kt //codex 12/20/26
    Name := MedicationText(Heading.innerText); //kt //codex 12/21/26
    if DeleteTable then begin
      if MessageDlg('Delete "' + Name + '" from this note?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then begin
        Exit;
      end;
      Table := FindEditableNoteTable(HeadingID, Heading);
      if (Patient.DFN <> DFN) or (ActiveEditIEN <> NoteIEN) or //kt //codex 12/20/26
         not Supports(Table, IHTMLDOMNode, TableNode) or //kt //codex 12/20/26
         not Assigned(TableNode.parentNode) then begin
        Exit;
      end;
      ScrollPosition := HtmlEditor.GetScrollLocation;
      TableNode.parentNode.removeChild(TableNode);
      IndexEditableNoteTables; //kt //codex 12/20/26
    end else begin
      OriginalLines := TStringList.Create;
      OriginalRows := TStringList.Create;
      EditedLines := TStringList.Create;
      SharedRows := TStringList.Create; //kt //codex 12/23/26
      SavedIENS := TStringList.Create; //kt //codex 12/24/26
      //kt //codex original --> Changes := TStringList.Create; //kt //codex 12/20/26
      Updates := TStringList.Create; //kt //codex 12/20/26
      MedicationLinks := TStringList.Create; //kt //codex 12/21/26
      UpdatedMarkup := TStringBuilder.Create;
      try
        //kt //codex original --> Changes.NameValueSeparator := #9; //kt //codex 12/20/26
        if not SameText(Name, FinalMedicationHeading) then begin //kt //codex 12/21/26
          Status := ListTableLinks(MedicationLinks, DFN); //kt //codex 12/21/26
          if Status <> '1^OK' then begin //kt //codex 12/21/26
            MessageDlg('Could not load table links. ' + Piece(Status, '^', 2), mtError, [mbOK], 0); //kt //codex 12/21/26
            Exit; //kt //codex 12/21/26
          end; //kt //codex 12/21/26
        end; //kt //codex 12/21/26
        Table := FindEditableNoteTable(HeadingID, Heading); //kt //codex 12/21/26
        if (Patient.DFN <> DFN) or (ActiveEditIEN <> NoteIEN) or not Assigned(Table) then begin //kt //codex 12/21/26
          Exit; //kt //codex 12/21/26
        end; //kt //codex 12/21/26
        OriginalLines.CaseSensitive := True;
        Rows := (Table as IHTMLElement2).getElementsByTagName('CODE');
        for Index := 0 to Rows.length - 1 do begin
          Row := Rows.item(Index, EmptyParam) as IHTMLElement;
          RowText := Row.innerText;
          if RowText = #160 then begin
            RowText := '';
          end;
          //kt //codex original --> OriginalLines.Add(HTMLEncode(RowText, Modified));
          OriginalLines.Add(RowText); //kt //codex 12/20/26
          OriginalRows.Add(Row.outerHTML);
        end;
        //kt //codex 12/20/26 -- prior code below --
        //kt //codex original --> Editor := TfrmTopicTableEdit.Create(Self, Name, OriginalLines);
        //kt //codex original --> try
        //kt //codex original -->   if Editor.ShowModal <> mrOk then begin
        //kt //codex original -->     Exit;
        //kt //codex original -->   end;
        //kt //codex original -->   Editor.CopyEditedLines(EditedLines);
        //kt //codex original --> finally
        //kt //codex original -->   Editor.Free;
        //kt //codex original --> end;
        //kt //codex original --> if EditedLines.Text = OriginalLines.Text then begin
        //kt //codex original -->   Exit;
        //kt //codex original --> end;
        //kt //codex original --> Table := FindEditableNoteTable(HeadingID, Heading);
        //kt //codex original --> if (ActiveEditIEN <> NoteIEN) or not Assigned(Table) then begin
        //kt //codex original -->   Exit;
        //kt //codex original --> end;
        SharedDataNotice := False; //kt //codex 12/24/26 -- begin mod --
        if not SameText(Name, InitialMedicationHeading) and not SameText(Name, FinalMedicationHeading) and
          (ListTableDiscreteEntries(DFN, DiscreteEntries) = '1^OK') then begin
          for DiscreteEntry in DiscreteEntries do begin
            if SameText(Trim(DiscreteEntry.TableHeading), Trim(Name)) then begin
              SharedDataNotice := True;
              Break;
            end;
          end;
        end;
        //kt //codex 12/29/26 -- begin mod --
        if SameText(Name, InitialMedicationHeading) then begin
          BuildMedicationEditorLines(OriginalLines, EditedLines);
          Editor := TfrmTopicTableEdit.Create(Self, Name, EditedLines, True);
        end else begin
          Editor := TfrmTopicTableEdit.Create(Self, Name, OriginalLines, True, SharedDataNotice);
        end; //kt //codex 12/29/26 -- end mod --
        AutoSaveEnabled := timAutoSave.Enabled;
        timAutoSave.Enabled := False;
        try
          while True do begin //kt //codex 12/21/26
            if Editor.ShowModal <> mrOK then begin
              Exit;
            end;
            Table := FindEditableNoteTable(HeadingID, Heading);
            if (Patient.DFN <> DFN) or (ActiveEditIEN <> NoteIEN) or not Assigned(Table) then begin
              Exit;
            end;
            Editor.CopyEditedLines(EditedLines);
            //kt //codex 12/29/26 -- begin mod --
            if SameText(Name, InitialMedicationHeading) then begin
              MedicationError := ReadMedicationEditorLines(OriginalLines, EditedLines, MedicationChanges);
            end else begin
              MedicationError := CollectMedicationChanges(MedicationLinks, Name, OriginalLines,
                EditedLines, MedicationChanges);
            end;
            if (MedicationError = '') and (EditedLines.Text = OriginalLines.Text) and
              (Length(MedicationChanges) = 0) then begin
              Exit;
            end;
            Status := '1^OK'; //kt //codex 12/29/26 -- end mod --
            MedicationUpdates := nil; //kt //codex 12/21/26
            if (MedicationError = '') and (Length(MedicationChanges) > 0) then begin //kt //codex 12/21/26
              FinalOnly := False; //kt //codex 12/21/26
              if not SameText(Name, InitialMedicationHeading) then begin //kt //codex 12/21/26
                //kt //codex 12/21/26 -- prior code below --
                //kt //codex original --> Destination := MessageDlg('Medications changed. Where should these be stored?' + sLineBreak +
                //kt //codex original -->   'Yes: Initial medication table and linked tables.' + sLineBreak +
                //kt //codex original -->   'No: Final medication table as new instructions.',
                //kt //codex original -->   mtConfirmation, [mbYes, mbNo, mbCancel], 0);
                //kt //codex original --> if Destination = mrCancel then begin
                //kt //codex original -->   Continue;
                //kt //codex original --> end;
                //kt //codex original --> FinalOnly := Destination = mrNo;
                if not ChooseMedicationChangeDestination(Self, FinalOnly) then begin //kt //codex 12/21/26 -- begin mod --
                  Continue;
                end; //kt //codex 12/21/26 -- end mod --
              end; //kt //codex 12/21/26
              if (Patient.DFN <> DFN) or (ActiveTableEditIEN <> NoteIEN) then begin //kt //codex 12/21/26
                Exit; //kt //codex 12/21/26
              end; //kt //codex 12/21/26
              MedicationError := PrepareMedicationUpdates(HeadingID, MedicationLinks, //kt //codex 12/21/26
                MedicationChanges, FinalOnly, MedicationUpdates); //kt //codex 12/21/26
              if (MedicationError = '') and SameText(Name, InitialMedicationHeading) then begin //kt //codex 12/29/26
                MedicationError := PrepareLinkedMedicationRows(DFN, MedicationLinks, EditedLines, MedicationUpdates); //kt //codex 12/29/26
              end; //kt //codex 12/29/26
              if (MedicationError = '') and FinalOnly then begin //kt //codex 12/21/26
                for MedicationChange in MedicationChanges do begin //kt //codex 12/21/26
                  EditedLines[MedicationChange.EditedLine] := OriginalLines[MedicationChange.OriginalLine]; //kt //codex 12/21/26
                end; //kt //codex 12/21/26
              end; //kt //codex 12/21/26
            end; //kt //codex 12/21/26
            if MedicationError <> '' then begin //kt //codex 12/21/26
              MessageDlg(MedicationError, mtWarning, [mbOK], 0); //kt //codex 12/21/26
              Continue; //kt //codex 12/21/26
            end; //kt //codex 12/21/26
            //kt //codex original --> Changes.Clear; //kt //codex 12/21/26
            if not SameText(Name, InitialMedicationHeading) and //kt //codex 12/21/26
              not SameText(Name, FinalMedicationHeading) then begin //kt //codex 12/21/26
              //kt //codex original --> CollectNoteDataChanges(OriginalLines, EditedLines, Changes); //kt //codex 12/21/26
            //kt //codex original --> end; //kt //codex 12/21/26
            //kt //codex original --> if Changes.Count > 0 then begin
              //kt //codex original --> //kt //codex original --> Status := PushNoteTableChanges(DFN, Name, NoteIEN, Changes);
              //kt //codex original --> Status := SaveNoteTableRows(DFN, Name, NoteIEN, Changes, Updates); //kt //codex 12/20/26
              //kt //codex original --> Status := SaveNoteTableRows(DFN, Name, NoteIEN, OriginalLines, EditedLines, Updates); //kt //codex 12/23/26
              Status := SaveNoteTableRows(DFN, Name, NoteIEN, OriginalLines, EditedLines, SharedRows, SavedIENS, Updates); //kt //codex 12/24/26
            end;
            if Status <> '1^OK' then begin
              MessageDlg('Could not update the shared Data table.' + sLineBreak + //kt //codex 12/20/26
                Copy(Status, Pos('^', Status) + 1, MaxInt), mtError, [mbOK], 0);
            end else begin //kt //codex 12/21/26
              Break; //kt //codex 12/21/26
            end; //kt //codex 12/21/26
          end; //kt //codex 12/21/26
        finally
          Editor.Free;
          if (Patient.DFN = DFN) and (ActiveEditIEN = NoteIEN) then begin
            timAutoSave.Enabled := AutoSaveEnabled;
          end;
        end;
        Table := FindEditableNoteTable(HeadingID, Heading);
        if (Patient.DFN <> DFN) or (ActiveEditIEN <> NoteIEN) or not Assigned(Table) then begin
          Exit;
        end; //kt //codex 12/20/26 -- end mod --
        UpdatedMarkup.Append(string(Heading.parentElement.outerHTML));
        for Index := 0 to EditedLines.Count - 1 do begin
          if (Index < OriginalLines.Count) and (EditedLines[Index] = OriginalLines[Index]) then begin
            OriginalIndex := Index;
          end else begin
            OriginalIndex := OriginalLines.IndexOf(EditedLines[Index]);
          end;
          if OriginalIndex >= 0 then begin
            UpdatedMarkup.Append(OriginalRows[OriginalIndex]);
          end else begin
            //kt //codex original --> UpdatedMarkup.Append(NoteTableRowMarkup(EditedLines[Index]));
            //kt //codex original --> UpdatedMarkup.Append(NoteTableRowMarkup(HTMLEncode(EditedLines[Index], Modified)));
            UpdatedMarkup.Append(NoteTableRowMarkup(HTMLEncode(EditedLines[Index], Modified), //kt //codex 12/20/26
              PreviousNoteDataRowIndent(EditedLines[Index], OriginalLines, OriginalRows))); //kt //codex 12/20/26
          end;
        end;
        ScrollPosition := HtmlEditor.GetScrollLocation;
        if EditedLines.Text <> OriginalLines.Text then begin //kt //codex 12/21/26
          Table.innerHTML := UpdatedMarkup.ToString; //kt //codex 12/21/26
          Table.removeAttribute(NoteTableOriginalAttribute, 0); //kt //codex 12/21/26
        end; //kt //codex 12/21/26
        //kt //codex 12/21/26 -- prior code below --
        //kt //codex original --> for MedicationUpdate in MedicationUpdates do begin
        //kt //codex original -->   MedicationUpdate.Table.removeAttribute(NoteTableOriginalAttribute, 0);
        //kt //codex original -->   if MedicationUpdate.RemoveRow then begin
        //kt //codex original -->     TableNode := MedicationUpdate.Row as IHTMLDOMNode;
        //kt //codex original -->     TableNode.parentNode.removeChild(TableNode);
        //kt //codex original -->   end else begin
        //kt //codex original -->     MedicationUpdate.Row.innerText := MedicationUpdate.Text;
        //kt //codex original -->   end;
        //kt //codex original --> end;
        ApplyMedicationUpdates(MedicationUpdates); //kt //codex 12/21/26
        if Updates.Count > 0 then begin //kt //codex 12/20/26 -- begin mod --
          if not ApplyTableDataLinks(DFN, NoteIEN, Updates, PushError, HeadingID) then begin
            MessageDlg('Shared data was saved. Some linked rows could not be updated.' +
              sLineBreak + PushError, mtWarning, [mbOK], 0);
          end;
        end; //kt //codex 12/20/26 -- end mod --
      finally
        UpdatedMarkup.Free;
        Updates.Free; //kt //codex 12/20/26
        MedicationLinks.Free; //kt //codex 12/21/26
        //kt //codex original --> Changes.Free; //kt //codex 12/20/26
        SavedIENS.Free; //kt //codex 12/24/26
        SharedRows.Free; //kt //codex 12/23/26
        EditedLines.Free;
        OriginalRows.Free;
        OriginalLines.Free;
      end;
    end;
    HtmlEditor.KeyStruck := True;
    FChanged := True;
    HtmlEditor.ScrollDoc(ScrollPosition);
  except
    on E: Exception do begin
      MessageDlg('Unable to update the table.' + sLineBreak + E.Message, mtError, [mbOK], 0);
    end;
  end;
end;

procedure TfrmNotes.RunMacro(Sender:TObject);
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var ProcessedNote : TStrings;  //pointer to other objects
//kt //codex original -->     OriginalNote : TStringList;
//kt //codex original -->     Selection,SelText : string;
//kt //codex original -->     ErrMsg:string;
//kt //codex original --> begin
//kt //codex original -->   inherited;
//kt //codex original -->   if not boolAutosaving then DoAutoSave;      //elh added 1/15/18
//kt //codex original -->   //What call will properly save text for Processing Note????
//kt //codex original -->   OriginalNote := TStringList.Create;
//kt //codex original -->   if (vmHTML in FViewMode) then begin
//kt //codex original -->     SplitHTMLToArray(WrapHTML(GetEditorHTMLText), OriginalNote);
//kt //codex original -->     //breaks image paths - should not be necessary HTMLTools.InsertSubs(OriginalNote);
//kt //codex original -->     if HTMLEditor.SelText<>'' then begin
//kt //codex original -->       Selection := '1';
//kt //codex original -->       SelText := HTMLEditor.SelText;
//kt //codex original -->     end else begin
//kt //codex original -->       Selection := '0';
//kt //codex original -->       SelText := '';
//kt //codex original -->     end;
//kt //codex original -->     ProcessedNote := TMGTIUResolveMacro(inttostr(TMenuItem(Sender).Tag),GetCurrentNoteIEN, OriginalNote, SelText,Selection, ErrMsg);
//kt //codex original -->     if ErrMsg<>'' then begin
//kt //codex original -->       messagedlg('Error with macro'+#13#10+ErrMsg,mtError,[mbOk],0);
//kt //codex original -->     end else begin
//kt //codex original -->       if Selection='1' then
//kt //codex original -->         HtmlEditor.SelText := ProcessedNote.Text
//kt //codex original -->       else
//kt //codex original -->         HtmlEditor.HTMLText := ProcessedNote.Text;
//kt //codex original -->       GLOBAL_HTMLTemplateDialogsMgr.SyncFromHTMLDocument(HtmlEditor); //later I can embed this functionality in THtmlObj
//kt //codex original -->     end;
//kt //codex original -->   end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  OriginalNote: TStringList;
  Selection, SelText, ErrMsg: string;
begin
  inherited;
  if not boolAutosaving then begin
    DoAutoSave;
  end;
  if not (vmHTML in FViewMode) then begin
    Exit;
  end;
  OriginalNote := TStringList.Create;
  try
    SplitHTMLToArray(WrapHTML(GetEditorHTMLText), OriginalNote);
    if HTMLEditor.SelText <> '' then begin
      Selection := '1';
      SelText := HTMLEditor.SelText;
    end else begin
      Selection := '0';
      SelText := '';
    end;
    TMGTIUResolveMacro(IntToStr(TMenuItem(Sender).Tag), GetCurrentNoteIEN, OriginalNote, SelText, Selection, ErrMsg);
    if ErrMsg <> '' then begin
      MessageDlg('Error with macro' + CRLF + ErrMsg, mtError, [mbOK], 0);
    end else begin
      if Selection = '1' then begin
        //kt //codex original --> HtmlEditor.SelText := OriginalNote.Text;
        HtmlEditor.SelText := FormatInsertedNoteTables(OriginalNote.Text); //kt //codex 12/20/26
      end else begin
        //kt //codex original --> HtmlEditor.HTMLText := OriginalNote.Text;
        HtmlEditor.HTMLText := FormatInsertedNoteTables(OriginalNote.Text); //kt //codex 12/20/26
      end;
      IndexEditableNoteTables; //kt //codex 12/20/26
      GLOBAL_HTMLTemplateDialogsMgr.SyncFromHTMLDocument(HtmlEditor);
    end;
  finally
    OriginalNote.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

procedure TfrmNotes.HandleInsertDate(Sender: TObject);  //kt
begin
  HTMLEditor.InsertHTMLAtCaret(datetostr(date)+': '); //kt //codex 8/30/26
end;

function TfrmNotes.InsertText(TextToInsert:string):string;    //kt
begin
  if not (vmEdit in FViewMode) then begin
    result := '-1^Not in edit mode.';
  end else begin
    //kt //codex original --> HTMLEditor.InsertHTMLAtCaret(TextToInsert);
    HTMLEditor.InsertHTMLAtCaret(FormatInsertedNoteTables(TextToInsert)); //kt //codex 12/20/26
    IndexEditableNoteTables; //kt //codex 12/20/26
    result := '1^Successful';
  end;
end;

function TfrmNotes.SetClipText(szText:string):Boolean;
//kt added entire function 8/16
//from: http://www.delphibasics.info/home/delphibasicssnippets/operateclipboardwithoutclipboardunit
var pData:  DWORD;
    dwSize: DWORD;
begin
  Result := FALSE;
  if OpenClipBoard(0) then begin
    dwSize := Length(szText) + 1;
    if dwSize <> 0 then begin
      pData := GlobalAlloc(MEM_COMMIT, dwSize);
      if pData <> 0 then begin
        CopyMemory(Pointer(pData), PChar(szText), dwSize);
        if SetClipBoardData(CF_HTML, pData) <> 0 then Result := TRUE;
      end;
    end;
    CloseClipBoard;
  end;
end;

function TfrmNotes.GetClipHTMLText(var szText:string):Boolean;
//kt added entire function 8/16
//from: http://www.delphibasics.info/home/delphibasicssnippets/operateclipboardwithoutclipboardunit
var hData:  DWORD;
    pData:  Pointer;
    dwSize: DWORD;
begin
  Result := FALSE;
  //original if OpenClipBoard(0) <> 0 then begin
  if OpenClipBoard(0) then begin
    try
      hData := GetClipBoardData(CF_HTML);
      if hData <> 0 then begin
        pData := GlobalLock(hData);
        if pData <> nil then begin
          dwSize := GlobalSize(hData);
          if dwSize <> 0 then begin
            SetLength(szText, dwSize);
            CopyMemory(@szText[1], pData, dwSize);
            Result := TRUE;
          end;
          GlobalUnlock(DWORD(pData));
        end;
      end;
    finally
      CloseClipBoard;
    end;
  end else begin
    szText := '';
  end;
end;

procedure TfrmNotes.HandleHTMLObjPaste(Sender : TObject; var AllowPaste : boolean); //kt 8/16
//kt added entire function 8/16
//Handle paste event of one of the THtmlObj objects
//We can modify the clipboard if we want..
{From TClipboard documentation:
  Read TClipboard.Formats to determine what formats encode the information currently on the clipboard.
  Each format can be accessed by its position in the array.
  Usually, when an application copies or cuts something to the clipboard, it places it
  there in multiple formats. An application can place items of a particular format on
  the clipboard and retrieve items with a particular format from the clipboard if the
  format is in the Formats array. To find out if a particular format is available
  on the clipboard, use the HasFormat method.
  When reading information from the clipboard, use the Formats array to choose the best
  possible encoding for information that can be encoded in several ways.
  Before you can write information to the clipboard in a particular format, the
  format must be registered.
  To register a new format, use the RegisterClipboardFormat method of TPicture.
  }

  procedure RemoveWrapping(SL : TStringList);
  var HTMLText: string;
  begin
    HTMLText := SL.text;
    HTMLText := piece2(HTMLText,'<!--StartFragment-->',2);
    HTMLText := piece2(HTMLText,'<!--EndFragment-->',1);
    SL.clear;
    SL.text := HTMLText;
  end;

  procedure AddWrapping(SL : TStringList);
  var HTMLText : string;
  begin
    HTMLText := 'Version:0.9' + CRLF;
    HTMLText := HTMLText + 'StartHTML:-1' + CRLF;
    HTMLText := HTMLText + 'EndHTML:-1' + CRLF;
    HTMLText := HTMLText + 'StartFragment:000081' + CRLF;
    HTMLText := HTMLText + 'EndFragment:Ã‚Â°Ã‚Â°Ã‚Â°Ã‚Â°Ã‚Â°Ã‚Â°' + CRLF;
    HTMLText := HTMLText + SL.Text + CRLF;
    HTMLText := StringReplace(HTMLText, 'Ã‚Â°Ã‚Â°Ã‚Â°Ã‚Â°Ã‚Â°Ã‚Â°', Format('%.6d', [Length(HTMLText)]), []);
    SL.Clear;
    SL.Text := HTMLText;
  end;

var
   TempCBText   : TStringList;
   TextModified : boolean;
   ClipText     : string;  //= 49285;
   TestText     : string;
begin
  AllowPaste := true; //default
  exit;    //<-- Don't run until fixed  ELH   6/6/23
  if not Clipboard.HasFormat(CF_HTML) then exit; //for now, I am only going to modify HTML pastes.
  try
    TempCBText := TStringList.Create;
    AllowPaste := true;
    if not GetClipHTMLText(ClipText) then exit;
    TestText := Clipboard.AsText;
    TempCBText.Text := ClipText; //FYI, if we just wanted text, then could use: TempCBText.Text := Clipboard.AsText;
    RemoveWrapping(TempCBText);
    //This copied function below blows up and creates an exception error. -->
    StripJavaScript(TempCBText, TextModified);  //modify TempCBText if needed
    //if not TextModified then exit;  <--- NOTE: if text is not put back, then the format is all screwy, I don't understand why.
    AddWrapping(TempCBText);
    if not SetClipText(TempCBText.text) then begin
      AllowPaste := false;
    end;
    //FYI, if we just working with text, then could use: Clipboard.AsText := <my new text>
  finally
    FreeAndNil(TempCBText)
  end;
end;


procedure TfrmNotes.pnlRightResize(Sender: TObject);
{ memNote (TRichEdit) doesn't repaint appropriately unless it's parent panel is refreshed }
begin
  inherited;
  pnlRight.Refresh;
  if Assigned(btnOpenEnc) and Assigned(memPCEShow) then begin //kt //codex 11/23/26
    AdjustEncButton; //kt //codex 11/23/26
  end; //kt //codex 11/23/26
  if (vmHTML in FViewMode) then begin //kt 9/11
    HTMLViewer.Repaint;               //kt 9/11
  end else begin                      //kt 9/11
    memNote.Repaint
  end;                                //kt 9/11
end;

procedure TfrmNotes.pnlWriteResize(Sender: TObject);
const
  LEFT_MARGIN = 4;
begin
  inherited;
  //kt 9/11 NOTE: I don't know how to do the equivalent for HTML.  Actually, I don't think it applies.
  LimitEditWidth(memNewNote, MAX_PROGRESSNOTE_WIDTH - 1);

  //CQ7012 Added test for nil
  if memNewNote <> nil then
     memNewNote.Constraints.MinWidth := TextWidthByFont(memNewNote.Font.Handle, StringOfChar('X', MAX_PROGRESSNOTE_WIDTH)) + (LEFT_MARGIN * 2) + ScrollBarWidth;
  // Let the splitter and saved settings own pnlLeft.Width. The client-aligned editor can have stale bounds during resize. //kt //codex 12/5/26
  //kt //codex original --> //CQ7012 Added test for nil
  //kt //codex original --> if (Self <> nil) and (pnlLeft <> nil) and (pnlWrite <> nil) and (sptHorz <> nil) then
  //kt //codex original -->   pnlLeft.Width := self.ClientWidth - pnlWrite.Width - sptHorz.Width;
  UpdateFormForInput;
end;

{ Left panel (selector) events ------------------------------------------------------------- }

procedure TfrmNotes.DisplaySelectedNote;  //kt //codex 8/17/26
{ loads the text for the selected note or displays the editing panel for the selected note }
var
  SelectedNoteText, SelectedNoteIDStr: string;
  SelectedNoteIENStr: string;
  Note             : TStrings;     //kt 9/11  Will be pointer to FViewNote, or FEditNote.Lines
  EditedSelected   : boolean;      //kt 9/11
  Mode             : TViewModeSet; //kt 9/11
  IsHTML           : boolean;      //kt 9/11
  VisitInfo        : string;       //kt //codex 8/18/26
  AuthorInfo       : string;       //kt //codex 8/18/26

begin
  if SelectedNoteIndex = -1 then Exit;                                       //kt 9/11
  SelectedNoteText := SelectedNoteRecord;
  SelectedNoteIDStr := SelectedNoteID;
  SelectedNoteIENStr := IntToStr(SelectedNoteIEN);
  VisitInfo := Piece(SelectedNoteText, U, 8); //kt //codex 8/18/26
  AuthorInfo := Piece(SelectedNoteText, U, 5); //kt //codex 8/18/26
  EditedSelected := EditingNoteSelected; //kt
  if EditedSelected then begin                                               //kt 9/11
    pnlWrite.Visible := True;
    pnlRead.Visible := False;
    if FEditNote.Lines = nil then FEditNote.Lines := TStringList.Create;     //kt 9/11
    Note := FEditNote.Lines;                                                 //kt 9/11
    mnuViewDetail.Enabled := false; //kt 5/15 <-- documentation.  If set to true, then doc details are put into edit area, i.e. included in note text.
    if (FEditNote.IDParent <> 0) and (not FNewIDChild) then
      mnuActChange.Enabled := False
    else
      mnuActChange.Enabled := True;
    mnuActLoadBoiler.Enabled := True;
    UpdateReminderFinish;
    UpdateFormForInput;
    Mode := [vmEdit] + [vmHTML_MODE[(FHTMLEditMode=emHTML)]];                //kt 9/11
    SetDisplayToHTMLvsText(Mode,FEditNote.Lines,VIEW_ACTIVATE_ONLY);         //kt 9/11
    FWarmedUp := true;                                                       //kt 9/11
  end else begin
    StatusText('Retrieving selected progress note...');
    Screen.Cursor := crAppStart;  //kt 9/11 changed from crHourGlass;
    UpdateReminderFinish;
    lblTitle.Caption := Piece(VisitInfo, ';', 1) + #9 + Piece(SelectedNoteText, U, 2) + ', ' +
                        Piece(SelectedNoteText, U, 6) + ', ' + Piece(AuthorInfo, ';', 2) +
                        '  (' + FormatFMDateTime('mmm dd,yy@hh:nn', MakeFMDateTime(Piece(SelectedNoteText, U, 3)))
                        + ')';
    LoadDocumentText(FViewNote, SelectedNoteIEN, IsHTML);  //kt 9/11
    TMGDebugEditLines := false;                            //kt 4/16  -- can change while walking through to edit StringList;
    if TMGDebugEditLines = true then EditSL(FViewNote);    //kt 4/16
    Note := FViewNote;                                     //kt 9/11
    memNote.SelStart := 0;
    mnuViewDetail.Enabled := True;
    mnuViewDetail.Checked := False;
    mnuActChange.Enabled := False;
    mnuActLoadBoiler.Enabled := False;
    Screen.Cursor := crDefault;
    StatusText('');
    Mode := [vmView] + [vmHTML_MODE[IsHTML]];             //kt 9/11
    SetDisplayToHTMLvsText(Mode,FViewNote);               //kt 9/11
    if not FWarmedUp and IsHTML then begin                //kt 9/11
      FWarmedUp := true;                                  //kt 9/11
      SetDisplayToHTMLvsText(Mode,FViewNote);             //kt 9/11
    end;
  end;
  if assigned(frmReminderTree) then
    frmReminderTree.EnableActions;
  pnlRight.Refresh;
  ProperRepaint(EditedSelected); //kt 9/11
  SelectedNoteIENStr := 'TIU^' + SelectedNoteIDStr;
  SetPiece(SelectedNoteIENStr, U, 10, Piece(SelectedNoteText, U, 11));
  NotifyOtherApps(NAE_REPORT, SelectedNoteIENStr);
  fImages.HTMLEditor := frmNotes.HTMLViewer;  //kt
  frmImages.NewNoteSelected(EditedSelected); //kt 9/05
  DisplayPCE;                          //kt 9/11 (move down from above)
  BroadcastImages(Note);               //kt 9/11
end;

procedure TfrmNotes.ProperRepaint(Editing : Boolean);
//kt added 9/11
begin
  if Editing then begin
    if (vmHTML in FViewMode) then begin
      HtmlEditor.Repaint;
    end else begin
      memNewNote.Repaint;
    end;
  end else begin
    if (vmHTML in FViewMode) then begin
      HtmlViewer.Repaint;
    end else begin
      memNote.Repaint;
    end;
  end;
  Application.ProcessMessages;
end;

procedure TfrmNotes.BroadcastImages(Note: TStrings);
//kt added 9/11
var
  ImageList : TStringList;
  i         : integer;
begin
  ImageList := TStringList.Create;
  if uHTMLTools.CheckForImageLink(Note, ImageList) then begin
    for i:= 0 to ImageList.Count-1 do begin
      NotifyOtherApps(NAE_REPORT, 'IMAGE^' + ImageList.Strings[i]);
    end;
  end;
  ImageList.Free;
end;

function TfrmNotes.EditorHasText : boolean;
//kt added 9/11
begin
  if (vmHTML in FViewMode) then begin
    Result := (HTMLEditor.Text <> '');
  end else begin
    //kt Result := (memNote.Lines.Count > 0);
    Result := (memNewNote.GetTextLen > 0);
  end;
end;

procedure TfrmNotes.cmdNewNoteClick(Sender: TObject);
{ maps 'New Note' button to the New Progress Note menu item }
begin
  inherited;
  mnuActNewClick(Self);
end;

procedure TfrmNotes.cmdPCEClick(Sender: TObject);
var
  TempSavePCEObj: TPCEData;  //kt was tmpPCEEdit
  UseNonModalEncounter : integer;  //kt

begin
  inherited;

  //kt 5/11/23
  UseNonModalEncounter := uTMGOptions.ReadInteger('UseNonModalEncounter',0);  //kt
  if UseNonModalEncounter = 1  then begin
    cmdPCEClickNonModal(Sender);
    exit;
  end;

  cmdPCE.Enabled := FALSE;
  if not EditingNoteSelected then begin
    // save uPCEEdit for note being edited, before updating current note's encounter, then restore  (RV - TAM-0801-31056)
    TempSavePCEObj := TPCEData.Create;
    try
      TempSavePCEObj.Assign(uPCEEdit);         //kt
      UpdateEncounterInfo(uPCEEdit, uPCEShow); //kt
      uPCEEdit.Assign(TempSavePCEObj);         //kt
    finally
      TempSavePCEObj.Free;
    end;
  end else begin
    // no other note being edited, so just proceed as before.
    //kt UpdateEncounterInfo;
    UpdateEncounterInfo(uPCEEdit, uPCEShow); //kt
  end;
  if cmdPCE <> nil then begin
    cmdPCE.Enabled := TRUE
  end;
end;

procedure TfrmNotes.UpdateEncounterInfo(AEditPCEObj, AShowPCEObj : TPCEData);
//kt added, from cmdPCEClick
var
  Refresh: boolean;
  ActionSts: TActionRec;
  AnIEN: integer;
  PCEObj : TPCEData;
begin
  if not FPCEButtonStateIsEditing then begin
    PCEObj := nil;
    AnIEN := SelectedNoteIEN;
    if (AnIEN <> 0) and EditorHasText then begin                     //kt 9/11
      ActOnDocument(ActionSts, AnIEN, 'VIEW');
      if ActionSts.Success then begin
        AEditPCEObj.Assign(AShowPCEObj);
        PCEObj := AEditPCEObj;
      end;
    end;
    Refresh := EditPCEData(PCEObj, FDesiredPCEInitialPageEditIndex);  //kt  NOTE: Calls UpdatePCE in some situations.
    FDesiredPCEInitialPageEditIndex := 0; //kt This variable is a one-time request, reset to 0 each time.
  end else begin
    UpdatePCE(AEditPCEObj, True, FDesiredPCEInitialPageEditIndex);  //kt 5/16
    Refresh := TRUE;
  end;
  if Refresh and (not frmFrame.Closing) then begin
    DisplayPCE;
  end;
end;

procedure HandleEditPCEDataDone(PCEData: TPCEData; CallBackProcs : TNotifyPCEEventList);  //kt added
//kt added 5/11/23
//callback handler for UpdateEncounterInfoNonModal, --> which calls EditPCEDataNonModal()
//or
//callback handler for UpdateEncounterInfoNonModal, --> which calls UpdatePCENonModal()
begin
  frmNotes.FDesiredPCEInitialPageEditIndex := 0; //kt This variable is a one-time request, reset to 0 each time.
  if not frmFrame.Closing then frmNotes.DisplayPCE;
  CallBackProcs.PopAndCall(PCEData);
end;

procedure TfrmNotes.UpdateEncounterInfoNonModal(AEditPCEObj, AShowPCEObj : TPCEData; CallBackProcs : TNotifyPCEEventList);
//kt added, from cmdPCEClick
var
  ActionSts: TActionRec;
  AnIEN: integer;
  PCEObj : TPCEData;
begin
  CallBackProcs.AddObject('CALLER=UpdateEncounterInfoNonModal', @HandleEditPCEDataDone);
  if not FPCEButtonStateIsEditing then begin
    PCEObj := nil;
    AnIEN := SelectedNoteIEN;
    if (AnIEN <> 0) and EditorHasText then begin                     //kt 9/11
      ActOnDocument(ActionSts, AnIEN, 'VIEW');
      if ActionSts.Success then begin
        AEditPCEObj.Assign(AShowPCEObj);
        PCEObj := AEditPCEObj;
      end;
    end;
    fPCEEdit.EditPCEDataNonModal(PCEObj, CallBackProcs, FDesiredPCEInitialPageEditIndex);  //kt  NOTE: Calls UpdatePCE in some situations.
  end else begin
    fEncounterFrame.UpdatePCENonModal(AEditPCEObj, CallBackProcs, True, FDesiredPCEInitialPageEditIndex);
  end;
end;

procedure HandleUpdateEncounterInfoDone(PCEData: TPCEData; CallBackProcs : TNotifyPCEEventList);
//kt added. 5/23
var
  TempSavePCEEditObj: TPCEData;
  TempSavePCEShowObj: TPCEData;
  InitialEditingNoteSelected : boolean;
  InitialNoteIEN : Int64;

begin
  //Complete cmdPCEClickNonModal
  TempSavePCEEditObj := TPCEData(CallBackProcs.GetAndRemoveData('TempSavePCEEditObj'));
  TempSavePCEShowObj := TPCEData(CallBackProcs.GetAndRemoveData('TempSavePCEShowObj'));
  InitialNoteIEN := CallBackProcs.GetAndRemoveDataInt('DisplayedNoteIEN');
  InitialEditingNoteSelected := CallBackProcs.GetAndRemoveDataBool('InitialEditMode');
  if InitialEditingNoteSelected then begin
    //At this point the PCE data that was modified/edited in the dialog should be saved
    //  So we don't want to overwrite those changes with the older TempSavePCEEditObj data.
    frmNotes.SelectCurrentEditNote;  //If user changed note while dialog was open, then change back
  end else begin
    if assigned(TempSavePCEEditObj) then uPCEEdit.Assign(TempSavePCEEditObj);
    if assigned(TempSavePCEShowObj) then uPCEShow.Assign(TempSavePCEShowObj);
    frmNotes.SelectNoteByIEN(InitialNoteIEN);
  end;
  if assigned(TempSavePCEEditObj) then TempSavePCEEditObj.Free;  //instantiated in cmdPCEClickNonModal()
  if assigned(TempSavePCEShowObj) then TempSavePCEShowObj.Free;  //instantiated in cmdPCEClickNonModal()

  if Assigned(frmNotes.cmdPCE) then frmNotes.cmdPCE.Enabled := TRUE;
  CallBackProcs.PopAndCall(PCEData);  //<-- Shouldn't actually do anything.  Stack should be empty at this point
end;

procedure TfrmNotes.cmdPCEClickNonModal(Sender: TObject);
//kt added, copied and modified from cmdPCEClick
begin
  inherited;
  cmdPCE.Enabled := FALSE;
  CallBackProcs.AddObject('CALLER=cmdPCEClickNonModal', @HandleUpdateEncounterInfoDone);
  CallBackProcs.AddDataBool('InitialEditMode',   EditingNoteSelected);
  CallBackProcs.AddDataInt('DisplayedNoteIEN',   StrToIntDef(GetCurrentNoteIEN,0)); //This is IEN for note that has been selected in the TreeView
  CallBackProcs.AddDataObj('TempSavePCEEditObj', TPCEData.Create(uPCEEdit));   //Owned by CallBackProcs.
  CallBackProcs.AddDataObj('TempSavePCEShowObj', TPCEData.Create(uPCEShow));   //Owned by CallBackProcs.
  UpdateEncounterInfoNonModal(uPCEEdit, uPCEShow, CallBackProcs);
end;


{ Right panel (editor) events -------------------------------------------------------------- }

procedure TfrmNotes.mnuActChangeClick(Sender: TObject);
begin
  inherited;
  //kt if (FEditingIndex < 0) or (lstNotes.ItemIndex <> FEditingIndex) then Exit;
  if not EditingNoteActive or not EditingNoteSelected then Exit;  //kt
  cmdChangeClick(Sender);
end;

procedure TfrmNotes.mnuActClick(Sender: TObject);
begin
  inherited;
  //kt mnuLaunchMDM.Enabled := (FEditingIndex>-1);
  mnuLaunchMDM.Enabled := EditingNoteActive;  //kt
end;

procedure TfrmNotes.mnuActLoadBoilerClick(Sender: TObject);
var
  NoteEmpty: Boolean;
  BoilerText: TStringList;
  DocInfo: string;

  procedure AssignBoilerText;
  begin
    ExecuteTemplateOrBoilerPlate(BoilerText, FEditNote.Title, ltTitle, Self, 'Title: ' + FEditNote.TitleName, DocInfo);
    SetDisplayToHTMLvsText([vmHTML,vmEdit],BoilerText);
    UpdateNoteAuthor(DocInfo);
    FChanged := False;
  end;

begin
  inherited;
  if not EditingNoteActive or not EditingNoteSelected then Exit;  //kt
  BoilerText := TStringList.Create;
  try
    if (vmHTML in FViewMode) then begin           //kt 9/11
      NoteEmpty := (HTMLEditor.Text = '');        //kt 9/11
    end else begin                                //kt 9/11
    NoteEmpty := memNewNote.Text = '';
    end;                                          //kt 9/11
    LoadBoilerPlate(BoilerText, FEditNote.Title);
    if (BoilerText.Text <> '') or
       assigned(GetLinkedTemplate(IntToStr(FEditNote.Title), ltTitle)) then begin
      DocInfo := MakeXMLParamTIU(IntToStr(ActiveEditIEN), FEditNote);
      if NoteEmpty then begin
        AssignBoilerText;
      end else begin
        case QueryBoilerPlate(BoilerText) of
        0:  { do nothing } ;                         // ignore
        1: begin
             ExecuteTemplateOrBoilerPlate(BoilerText, FEditNote.Title, ltTitle, Self, 'Title: ' + FEditNote.TitleName, DocInfo);
             if (vmHTML in FViewMode) then begin                           //kt 9/11
               HTMLEditor.Text := HTMLEditor.Text + Text2HTML(BoilerText); //kt 9/11
             end else begin                                                //kt 9/11
             QuickAddWith508Msg(BoilerText, memNewNote);  // append
             end;                                                          //kt 9/11
             UpdateNoteAuthor(DocInfo);
           end;
        2: AssignBoilerText;                         // replace
        end;
      end;
    end else
    begin
      if Sender = mnuActLoadBoiler
        then begin
          InfoBox(TX_NO_BOIL, TC_NO_BOIL, MB_OK);
        end else begin
          if not NoteEmpty then begin
//            if not FChanged and (InfoBox(TX_BLR_CLEAR, TC_BLR_CLEAR, MB_YESNO) = ID_YES)
            if (InfoBox(TX_BLR_CLEAR, TC_BLR_CLEAR, MB_YESNO) = ID_YES) then begin
              if (vmHTML in FViewMode) then begin        //kt 9/11
                HTMLEditor.Clear;                        //kt 9/11
              end else begin                             //kt 9/11
                memNewNote.Lines.Clear;
              end;                                       //kt 9/11
            end;
          end;
        end;
    end; {if BoilerText.Text <> ''}
  finally
    BoilerText.Free;
  end;
end;

procedure TfrmNotes.cmdChangeClick(Sender: TObject);
var
  LastTitle, LastConsult: Integer;
  OKPressed, IsIDChild: Boolean;
  x, EditingNoteIDStr: string;
  EditingNoteIENVal: Int64;
  DisAssoText : String;
  ChangeMode : integer;  //kt added
begin
  inherited;
  EditingNoteIDStr := NoteIDAt(EditingIndex);
  EditingNoteIENVal := NoteIENAt(EditingIndex);
  IsIDChild := uIDNotesActive and (FEditNote.IDParent > 0);
  LastTitle   := FEditNote.Title;
  FEditNote.IsNewNote := False;
  DisAssoText := '';
  if (FEditNote.PkgPtr = PKG_CONSULTS) then
    DisAssoText := 'Consults';
  if (FEditNote.PkgPtr = PKG_PRF) then
    DisAssoText := 'Patient Record Flags';
  if (DisAssoText <> '') and (Sender <> Self) then
    if InfoBox('If this title is changed, Any '+DisAssoText+' will be disassociated'+
               ' with this note',
               'Disassociate '+DisAssoText+'?',MB_OKCANCEL) = IDCANCEL	 then
      exit;
  if FEditNote.PkgPtr = PKG_CONSULTS then LastConsult := FEditNote.PkgIEN else LastConsult := 0;;
  if Sender <> Self then OKPressed := ExecuteNoteProperties(FEditNote, CT_NOTES, IsIDChild, FNewIDChild, '', 0)
    else OKPressed := True;
  if not OKPressed then Exit;
  // update display fields & uPCEEdit
  lblNewTitle.Caption := ' ' + FEditNote.TitleName + ' ';
  if (FEditNote.Addend > 0) and (CompareText(Copy(lblNewTitle.Caption, 2, 8), 'Addendum') <> 0)
    and (Pos('[[',lblNewTitle.Caption)<0) and (Pos(']]',lblNewTitle.Caption)<0)  //kt <-- added this middle line
    then lblNewTitle.Caption := ' Addendum to:' + lblNewTitle.Caption;
  with lblNewTitle do bvlNewTitle.SetBounds(Left - 1, Top - 1, Width + 2, Height + 2);
  lblRefDate.Caption := FormatFMDateTime('mmm dd,yyyy@hh:nn', FEditNote.DateTime);
  lblAuthor.Caption  := FEditNote.AuthorName;
  if uPCEEdit.Inpatient then x := 'Adm: ' else x := 'Vst: ';
  x := x + FormatFMDateTime('mm/dd/yy', FEditNote.VisitDate) + '  ' + FEditNote.LocationName;
  lblVisit.Caption   := x;
  if Length(FEditNote.CosignerName) > 0
    then lblCosigner.Caption := 'Expected Cosigner: ' + FEditNote.CosignerName
    else lblCosigner.Caption := '';
  uPCEEdit.NoteTitle  := FEditNote.Title;
  //kt begin mod --
  if (User.DUZ <> FEditNote.Author) and (User.DUZ <> FEditNote.Cosigner) then ChangeMode := CH_SIGN_NA
//kt //codex original -->   else if FEditNote.IsComponent then ChangeMode := CH_SIGN_NA
  else ChangeMode := CH_SIGN_YES;
  Changes.ReplaceSignState(CH_DOC, EditingNoteIDStr, ChangeMode);
  //kt end mod
  x := NoteRecordAt(EditingIndex);
  SetPiece(x, U, 2, lblNewTitle.Caption);
  SetPiece(x, U, 3, FloatToStr(FEditNote.DateTime));
  tvNotes.Selected.Text := MakeNoteDisplayText(x);
  TORTreeNode(tvNotes.Selected).StringData := x;
  UpdateNoteRecordAt(EditingIndex, x);
  Changes.ReplaceText(CH_DOC, EditingNoteIDStr, GetTitleText(EditingIndex));
  with FEditNote do
  begin
  if (PkgPtr = PKG_CONSULTS) and (LastConsult <> PkgIEN) then begin
    // try to lock the new consult, reset to previous if unable
    if (PkgIEN > 0) and not LockConsultRequest(PkgIEN) then begin
      Infobox(TX_NO_ORD_CHG, TC_NO_ORD_CHG, MB_OK);
      PkgIEN := LastConsult;
    end else
    begin
      // unlock the previous consult
      if LastConsult > 0 then UnlockOrderIfAble(GetConsultOrderIEN(LastConsult));
      if PkgIEN = 0 then FOrderID := '';
    end;
  end;
  //Link Note to PRF Action
  if PRF_IEN <> 0 then
    if sCallV('TIU LINK TO FLAG', [EditingNoteIENVal,PRF_IEN,ActionIEN,Patient.DFN]) = '0' then
      ShowMsg('TIU LINK TO FLAG: FAILED');
  end;

  //ELH Don't prompt for boilerplate change 7/20/21  if LastTitle <> FEditNote.Title then mnuActLoadBoilerClick(Self);
end;

procedure TfrmNotes.memNewNoteChange(Sender: TObject);
begin
  inherited;
  //kt 9/11  NOTE: the equivalent functionality for HTML is HTMLEditor.Keystruck.  Don't have to set here.
  FChanged := True;
end;

procedure TfrmNotes.pnlFieldsResize(Sender: TObject);
{ center the reference date on the panel }
begin
  inherited;
  lblRefDate.Left := (pnlFields.Width - lblRefDate.Width) div 2;
  if lblRefDate.Left < (lblNewTitle.Left + lblNewTitle.Width + 6)
    then lblRefDate.Left := (lblNewTitle.Left + lblNewTitle.Width);
  UpdateFormForInput;
end;

//kt //codex 12/20/26 -- prior code below --
//kt //codex original --> procedure TfrmNotes.DoAutoSave(Suppress: integer = 1);
//kt //codex original --> var
//kt //codex original -->   ErrMsg: string;
//kt //codex original -->   HTMLText : string; //kt 3/16
//kt //codex original -->   Changed : boolean; //kt 9/11
//kt //codex original --> begin
//kt //codex original -->   if fFrame.frmFrame.DLLActive = true then Exit;
//kt //codex original -->   boolAutosaving := True;  //elh 11/18/16
//kt //codex original -->   if (vmHTML in FViewMode) then begin             //kt 9/11
//kt //codex original -->     Changed := HTMLEditor.KeyStruck;              //kt 9/11
//kt //codex original -->   end else begin                                  //kt 9/11
//kt //codex original -->     Changed := FChanged;                          //kt 9/11
//kt //codex original -->   end;                                            //kt 9/11
//kt //codex original -->   if EditingNoteActive and Changed then begin   //kt  9/11
//kt //codex original -->     StatusText('Autosaving note...');
//kt //codex original -->     timAutoSave.Enabled := False;
//kt //codex original -->     try
//kt //codex original -->       if (vmHTML in FViewMode) then begin                                        //kt 9/11
//kt //codex original -->         HTMLText := GetEditorHTMLText;                                           //kt 3/16
//kt //codex original -->         SplitHTMLToArray (HTMLText, FEditNote.Lines);                            //kt 9/11
//kt //codex original -->         //original -->         SetText(ErrMsg, FEditNote.Lines, lstNotes.GetIEN(EditingIndex),Suppress);//kt 9/11
//kt //codex original -->         SetText(ErrMsg, FEditNote.Lines, NoteIENAt(EditingIndex),Suppress);//kt 9/11
//kt //codex original -->       end else begin                                                             //kt 9/11
//kt //codex original -->         //original -->         SetText(ErrMsg, memNewNote.Lines, lstNotes.GetIEN(EditingIndex), Suppress);
//kt //codex original -->         SetText(ErrMsg, memNewNote.Lines, NoteIENAt(EditingIndex), Suppress);
//kt //codex original -->       end;                                                                       //kt 9/11
//kt //codex original -->     finally
//kt //codex original -->       timAutoSave.Enabled := True;
//kt //codex original -->     end;
//kt //codex original -->     FChanged := False;
//kt //codex original -->     HTMLEditor.KeyStruck := false; //kt 9/11
//kt //codex original -->     StatusText('');
//kt //codex original -->   end;
//kt //codex original -->   boolAutosaving := False;  //elh 11/18/16
//kt //codex original -->   if ErrMsg <> '' then
//kt //codex original -->     InfoBox(TX_SAVE_ERROR1 + ErrMsg + TX_SAVE_ERROR2, TC_SAVE_ERROR, MB_OK or MB_ICONWARNING);
//kt //codex original --> end;

procedure TfrmNotes.DoAutoSave(Suppress: integer = 1);
var
  ErrMsg: string;
  HTMLText : string; //kt 3/16
  Changed : boolean; //kt 9/11
begin
  if fFrame.frmFrame.DLLActive or boolAutosaving then begin //kt //codex 12/20/26 -- begin mod --
    Exit;
  end;
  boolAutosaving := True;
  try
    Changed := FChanged;
    if FHTMLEditMode = emHTML then begin
      Changed := HTMLEditor.KeyStruck;
    end;
    if EditingNoteActive and Changed then begin
      StatusText('Autosaving note...');
      timAutoSave.Enabled := False;
      try
        if FHTMLEditMode = emHTML then begin
          if TryGetEditorHTMLForSave(HTMLText, ErrMsg) then begin
            SplitHTMLToArray(HTMLText, FEditNote.Lines);
            SetText(ErrMsg, FEditNote.Lines, NoteIENAt(EditingIndex), Suppress);
          end;
        end else begin
          SetText(ErrMsg, memNewNote.Lines, NoteIENAt(EditingIndex), Suppress);
        end;
        if ErrMsg = '' then begin
          FChanged := False;
          HTMLEditor.KeyStruck := False;
        end;
      finally
        StatusText('');
        timAutoSave.Enabled := True;
      end;
    end;
  finally
    boolAutosaving := False;
  end;
  if ErrMsg <> '' then begin
    InfoBox(TX_SAVE_ERROR1 + ErrMsg + TX_SAVE_ERROR2, TC_SAVE_ERROR, MB_OK or MB_ICONWARNING);
  end; //kt //codex 12/20/26 -- end mod --
end;

procedure TfrmNotes.timAutoSaveTimer(Sender: TObject);
begin
  inherited;
  DoAutoSave(0);    //kt changed param to 0 (from no param) to force call to save in "TEXT" instead of "TEMP"  9/15/16
end;

{ View menu events ------------------------------------------------------------------------- }

procedure TfrmNotes.mnuViewClick(Sender: TObject);
{ changes the list of notes available for viewing }
var
  AuthCtxt: TAuthorContext;
  SearchCtxt: TSearchContext; // Text Search CQ: HDS00002856
  DateRange: TNoteDateRange;
  Saved: Boolean;
begin
  inherited;
  // save note at EditingIndex?
  if EditingNoteActive then begin  //kt
    SaveCurrentNote(Saved);
    if not Saved then Exit;
  end;
  FLastNoteID := SelectedNoteID;
  mnuViewDetail.Checked := False;
  StatusText('Retrieving progress note list...');
  if Sender is TMenuItem then ViewContext := TMenuItem(Sender).Tag
  else if FCurrentContext.Status <> '' then ViewContext := NC_CUSTOM
  else ViewContext := NC_RECENT;
  case ViewContext of
  NC_RECENT:     begin
                   FillChar(FCurrentContext, SizeOf(FCurrentContext), 0);
                   lblNotes.Caption := 'Last ' + IntToStr(ReturnMaxNotes) + ' Notes';
                   FCurrentContext.Status := IntToStr(ViewContext);
                   FCurrentContext.MaxDocs := ReturnMaxNotes;
                   LoadNotes;
                 end;
  NC_ALL:        begin
                   FillChar(FCurrentContext, SizeOf(FCurrentContext), 0);
                   lblNotes.Caption := 'All Signed Notes';
                   FCurrentContext.Status := IntToStr(ViewContext);
                   LoadNotes;
                 end;
  NC_UNSIGNED:   begin
                   FillChar(FCurrentContext, SizeOf(FCurrentContext), 0);
                   lblNotes.Caption := 'Unsigned Notes';
                   FCurrentContext.Status := IntToStr(ViewContext);
                   LoadNotes;
                 end;
  // Text Search CQ: HDS00002856 --------------------
  NC_SEARCHTEXT: begin;
                   SearchTextStopFlag := False;
                   SelectSearchText(Font.Size, FCurrentContext.SearchString, SearchCtxt, StringReplace(TMenuItem(Sender).Caption, '&', '', [rfReplaceAll]) );
                   with SearchCtxt do if Changed then begin
                     //FCurrentContext.Status := IntToStr(ViewContext);
                     frmSearchStop.Show;
                     lblNotes.Caption := 'Search: '+ SearchString;
                     frmSearchStop.lblSearchStatus.Caption := lblNotes.Caption;
                     FCurrentContext.SearchString := SearchString;
                     LoadNotes;
                   end;
                   // Only do LoadNotes if something changed
                 end;
  // Text Search CQ: HDS00002856 --------------------
  NC_UNCOSIGNED: begin
                   FillChar(FCurrentContext, SizeOf(FCurrentContext), 0);
                   lblNotes.Caption := 'Uncosigned Notes';
                   FCurrentContext.Status := IntToStr(ViewContext);
                   LoadNotes;
                 end;
  NC_BY_AUTHOR:  begin
                   SelectAuthor(Font.Size, FCurrentContext, AuthCtxt);
                   with AuthCtxt do if Changed then begin
                     FillChar(FCurrentContext, SizeOf(FCurrentContext), 0);
                     lblNotes.Caption := AuthorName + ': Signed Notes';
                     FCurrentContext.Status := IntToStr(NC_BY_AUTHOR);
                     FCurrentContext.Author := Author;
                     FCurrentContext.TreeAscending := Ascending;
                     LoadNotes;
                   end;
                 end;
  NC_BY_DATE:    begin
                   SelectNoteDateRange(Font.Size, FCurrentContext, DateRange);
                   with DateRange do if Changed then begin
                     FillChar(FCurrentContext, SizeOf(FCurrentContext), 0);
                     lblNotes.Caption := FormatFMDateTime('mmm dd,yy', FMBeginDate) + ' to ' +
                                         FormatFMDateTime('mmm dd,yy', FMEndDate) + ': Signed Notes';
                     FCurrentContext.BeginDate     := BeginDate;
                     FCurrentContext.EndDate       := EndDate;
                     FCurrentContext.FMBeginDate   := FMBeginDate;
                     FCurrentContext.FMEndDate     := FMEndDate;
                     FCurrentContext.TreeAscending := Ascending;
                     FCurrentContext.Status        := IntToStr(NC_BY_DATE);
                     LoadNotes;
                   end;
                 end;
  NC_CUSTOM:     begin
                   if Sender is TMenuItem then begin
                     SelectTIUView(Font.Size, True, FCurrentContext, uTIUContext);
                     //lblNotes.Caption := 'Custom List';
                   end;
                   with uTIUContext do if Changed then begin
                     //if not (Sender is TMenuItem) then lblNotes.Caption := 'Default List';
                     //if MaxDocs = 0 then MaxDocs   := ReturnMaxNotes;
                     FCurrentContext.BeginDate     := BeginDate;
                     FCurrentContext.EndDate       := EndDate;
                     FCurrentContext.FMBeginDate   := FMBeginDate;
                     FCurrentContext.FMEndDate     := FMEndDate;
                     FCurrentContext.Status        := Status;
                     FCurrentContext.Author        := Author;
                     FCurrentContext.MaxDocs       := MaxDocs;
                     FCurrentContext.ShowSubject   := ShowSubject;
                     // NEW PREFERENCES:
                     FCurrentContext.SortBy        := SortBy;
                     FCurrentContext.ListAscending := ListAscending;
                     FCurrentContext.GroupBy       := GroupBy;
                     SetSortBtnGroupDisplay(GroupBy);  //kt 3/7/14
                     FCurrentContext.TreeAscending := TreeAscending;
                     FCurrentContext.SearchField   := SearchField;
                     FCurrentContext.Keyword       := Keyword;
                     FCurrentContext.Filtered      := Filtered;
                     LoadNotes;
                   end;
                 end;
  end; {case}
  // Text Search CQ: HDS00002856 --------------------
  If FCurrentContext.SearchString <> '' then
    lblNotes.Caption := lblNotes.Caption+', containing "'+FCurrentContext.SearchString+'"';
  If SearchTextStopFlag = True then begin;
    lblNotes.Caption := 'Search for "'+FCurrentContext.SearchString+'" was stopped!';
  end;
  //Clear the search text. We are done searching
  FCurrentContext.SearchString := '';
  //frmSearchStop.Hide;
  // Text Search CQ: HDS00002856 --------------------
  //kt changed  5/13/14 lblNotes.hint := lblNotes.Caption;
  lblNotes.hint := 'Click for custom options';
  tvNotes.Caption := lblNotes.Caption;
  StatusText('');
end;

{ Action menu events ----------------------------------------------------------------------- }

function TfrmNotes.StartNewEdit(NewNoteType: integer): Boolean;
{ if currently editing a note, returns TRUE if the user wants to start a new one }
var
  Saved: Boolean;
  Msg, CapMsg: string;
  DlgResult : integer; //kt
begin
  FStarting := False;
  Result := True;
  cmdNewNote.Enabled := False;
  if EditingNoteActive then begin  //kt
    FStarting := True;
    case NewNoteType of
      NT_ACT_ADDENDUM:  begin
                          Msg := TX_NEW_SAVE1 + MakeNoteDisplayText(NoteRecordAt(EditingIndex)) + TX_NEW_SAVE3;
                          CapMsg := TC_NEW_SAVE3;
                        end;
      NT_ACT_EDIT_NOTE: begin
                          Msg := TX_NEW_SAVE1 + MakeNoteDisplayText(NoteRecordAt(EditingIndex)) + TX_NEW_SAVE4;
                          CapMsg := TC_NEW_SAVE4;
                        end;
      NT_ACT_ID_ENTRY:  begin
                          Msg := TX_NEW_SAVE1 + MakeNoteDisplayText(NoteRecordAt(EditingIndex)) + TX_NEW_SAVE5;
                          CapMsg := TC_NEW_SAVE5;
                        end;
    else
      begin
        Msg := TX_NEW_SAVE1 + MakeNoteDisplayText(NoteRecordAt(EditingIndex)) + TX_NEW_SAVE2;
        CapMsg := TC_NEW_SAVE2;
      end;
    end; {case}
    if TMGForceSaveSwitchEdit then begin
      DlgResult := IDYES;
    end else begin
      DlgResult := InfoBox(Msg, CapMsg, MB_YESNO);
    end;
    if DlgResult = IDNO then begin
      Result := False;
      FStarting := False;
    end else begin
      SaveCurrentNote(Saved);
      if not Saved then begin
        Result := False;
      end else begin
        if not TMGForceSaveSwitchEdit then LoadNotes;
      end;
        FStarting := False;
    end;
  end;
  TMGForceSaveSwitchEdit := false;
  cmdNewNote.Enabled := (Result = False) and (FStarting = False);
end;

procedure TfrmNotes.mnuActNewClick(Sender: TObject);
const
  IS_ID_CHILD = False;
// switches to current new note or creates a new note if none is being edited already
begin
  inherited;
  if not StartNewEdit(NT_ACT_NEW_NOTE) then Exit;
  //LoadNotes;
  // make sure a visit (time & location) is available before creating the note
  if Encounter.NeedVisitWVerification then begin        //TMG changed from NeedVisit  8/2/22
    UpdateVisit(Font.Size, DfltTIULocation);
    frmFrame.DisplayEncounterText;
  end;
  if Encounter.NeedVisit then begin
    InfoBox(TX_NEED_VISIT, TX_NO_VISIT, MB_OK or MB_ICONWARNING);
    ShowPCEButtons(False);
    Exit;
  end;
  InsertNewNote(IS_ID_CHILD, 0);
end;

procedure TfrmNotes.mnuActAddIDEntryClick(Sender: TObject);
const
  IS_ID_CHILD = True;
var
  AnIDParent: integer;
{ switches to current new note or creates a new note if none is being edited already }
begin
  inherited;
  AnIDParent := SelectedNoteIEN;
  if not StartNewEdit(NT_ACT_ID_ENTRY) then Exit;
  //LoadNotes;
  with tvNotes do Selected := FindPieceNode(IntToStr(AnIDParent), U, nil); //kt //codex 9/8/26
  // make sure a visit (time & location) is available before creating the note
  if Encounter.NeedVisit then begin
    UpdateVisit(Font.Size, DfltTIULocation);
    frmFrame.DisplayEncounterText;
  end;
  if Encounter.NeedVisit then begin
    InfoBox(TX_NEED_VISIT, TX_NO_VISIT, MB_OK or MB_ICONWARNING);
    Exit;
  end;
  InsertNewNote(IS_ID_CHILD, AnIDParent);
end;

//kt //codex original --> procedure TfrmNotes.popAddComponentClick(Sender: TObject);
//kt //codex original --> //kt added -- remove later.
//kt //codex original --> var  Subject : string;
//kt //codex original --> begin
//kt //codex original -->   inherited;
//kt //codex original -->   Subject := InputBox('Add Component', 'Enter Title', '');
//kt //codex original -->   if Subject = '' then Exit;
//kt //codex original -->   //original -->   AddComponentAndSelect(lstNotes.Items[lstNotes.ItemIndex], Subject);
//kt //codex original -->   AddComponentAndSelect(SelectedNoteRecord, Subject);
//kt //codex original --> end;

procedure TfrmNotes.popEditEncounterElementsClick(Sender: TObject);
//kt added entire function 5/16/16
begin
inherited;
  cmdPCEClick(Sender);  //launch encounter form
end;

procedure TfrmNotes.mnuActAddendClick(Sender: TObject);
{ make an addendum to an existing note }
begin
  inherited;
  AddAddendum;
end;

procedure TfrmNotes.AddAddendum;
//kt added function, moving native CPRS code in from mnuActAddendClick(), to allow passing in title
var
  ActionSts: TActionRec;
  ANoteID: string;
  SelectedNoteIENVal: Int64;
begin
  SelectedNoteIENVal := SelectedNoteIEN;
  if SelectedNoteIENVal <= 0 then Exit;
  ANoteID := SelectedNoteID;
  if not StartNewEdit(NT_ACT_ADDENDUM) then Exit;
  //LoadNotes;
  with tvNotes do Selected := FindPieceNode(ANoteID, 1, U, nil); //kt //codex 9/8/26
  if EditingNoteSelected then begin  //kt
    InfoBox(TX_ADDEND_NO, TX_ADDEND_MK, MB_OK);
    Exit;
  end;
  ActOnDocument(ActionSts, SelectedNoteIENVal, 'MAKE ADDENDUM');
  if not ActionSts.Success then begin
    InfoBox(ActionSts.Reason, TX_IN_AUTH, MB_OK);
    Exit;
  end;
  if TitleForNote(SelectedNoteIENVal) = TYP_ADDENDUM then begin
    InfoBox(TX_ADDEND_AD, TX_ADDEND_MK, MB_OK);
    Exit;
  end;
  InsertAddendum;
end;

//kt //codex original --> function TfrmNotes.AddComponent(ParentData : string; Subject : string = ''; Lines : TStrings = nil) : string;
//kt //codex original --> //kt added entire function, patterned after AddAdendum.
//kt //codex original --> //ParentData: ParentIEN8925^ParentTitle^.... (only first 2 pieces are used)
//kt //codex original --> //Result: returns datastring (IEN is piece#1) of added Addendum or component.  //kt added
//kt //codex original --> var
//kt //codex original -->   ActionSts:           TActionRec;
//kt //codex original -->   ParentIEN :          int64;  //kt
//kt //codex original --> begin
//kt //codex original -->   Result := '0';
//kt //codex original -->   if not StartNewEdit(NT_ACT_ADDENDUM) then Exit;
//kt //codex original -->   ParentIEN := PieceAsInt64Def(ParentData, U, 1, 0); //kt //codex 8/18/26
//kt //codex original -->   ActOnDocument(ActionSts, ParentIEN, 'MAKE COMPONENT');   //kt custom server-side action.
//kt //codex original -->   if not ActionSts.Success then begin
//kt //codex original -->     InfoBox(ActionSts.Reason, TX_IN_AUTH, MB_OK);
//kt //codex original -->     Exit;
//kt //codex original -->   end;
//kt //codex original -->   Result := InsertComponent(ParentData, Subject, Lines);
//kt //codex original --> end;
//kt //codex original -->
//kt //codex original --> function TfrmNotes.AddComponentAndSelect(ParentData : string; Subject : string = ''; Lines : TStrings = nil) : string;
//kt //codex original --> //kt added entire function, patterned after AddAdendum.
//kt //codex original --> //ParentData: ParentIEN8925^ParentTitle^.... (only first 2 pieces are used)
//kt //codex original --> //Result: returns datastring (IEN is piece#1) of added Addendum or component.  //kt added
//kt //codex original --> var
//kt //codex original -->   AddedData :          string;
//kt //codex original -->   AddedIENString :     string;
//kt //codex original -->   UnsignedDocsNode :   TORTreeNode;
//kt //codex original -->   AddedNode :          TORTreeNode;
//kt //codex original --> begin
//kt //codex original -->   AddedData := AddComponent(ParentData, Subject, Lines);
//kt //codex original -->   AddedIENString := piece(AddedData, U, 1);
//kt //codex original -->   UnsignedDocsNode := frmNotes.tvNotes.FindPieceNode(IntToStr(NC_UNSIGNED), U);
//kt //codex original -->   AddedNode := tvNotes.FindPieceNode(AddedIENString, 1, U, UnsignedDocsNode);
//kt //codex original -->   if assigned(AddedNode) then begin
//kt //codex original -->     tvNotes.Selected := AddedNode;  //switch to added component.
//kt //codex original -->     tvNotesChange(self, AddedNode);
//kt //codex original -->   end;
//kt //codex original -->   Result := AddedData;
//kt //codex original --> end;

procedure TfrmNotes.mnuActDetachFromIDParentClick(Sender: TObject);
var
  DocID, WhyNot: string;
  Saved: boolean;
  SavedDocID: string;
begin
  if SelectedNoteIEN = 0 then exit;
  SavedDocID := SelectedNoteID;
  if EditingNoteActive then begin  //kt
    SaveCurrentNote(Saved);
    if not Saved then Exit;
    LoadNotes;
    SelectTreeNodeByID(SavedDocID);  //kt //codex 8/17/26
  end;
  if not CanBeAttached(DocTreeData(tvNotes.Selected)^.DocID, WhyNot) then begin
    WhyNot := StringReplace(WhyNot, 'ATTACH', 'DETACH', [rfIgnoreCase]);
    WhyNot := StringReplace(WhyNot, 'to an ID', 'from an ID', [rfIgnoreCase]);
    InfoBox(WhyNot, TX_DETACH_FAILURE, MB_OK);
    Exit;
  end;
  if (InfoBox('DETACH:   ' + tvNotes.Selected.Text + CRLF +  CRLF +
              '  FROM:   ' + tvNotes.Selected.Parent.Text + CRLF + CRLF +
              'Are you sure?', TX_DETACH_CNF, MB_YESNO or MB_DEFBUTTON2 or MB_ICONQUESTION) <> IDYES)
      then Exit;
  DocID := DocTreeData(tvNotes.Selected)^.DocID;
  SavedDocID := DocTreeData(tvNotes.Selected.Parent)^.DocID;
  if DetachEntryFromParent(DocID, WhyNot) then begin
      LoadNotes;
      SelectTreeNodeByID(SavedDocID, True);  //kt //codex 8/17/26
    end
  else
    begin
      WhyNot := StringReplace(WhyNot, 'ATTACH', 'DETACH', [rfIgnoreCase]);
      WhyNot := StringReplace(WhyNot, 'to an ID', 'from an ID', [rfIgnoreCase]);
      InfoBox(WhyNot, TX_DETACH_FAILURE, MB_OK);
    end;
end;

procedure TfrmNotes.ExternalSign;
//kt 9/11 added
begin
   mnuActSignClick(nil);
end;


procedure TfrmNotes.mnuActSignListClick(Sender: TObject);
{ add the note to the Encounter object, see mnuActSignClick - copied}
const
  SIG_COSIGN = 'COSIGNATURE';
  SIG_SIGN   = 'SIGNATURE';
var
  ActionType, SignTitle: string;
  ActionSts: TActionRec;
  SelectedNoteIENVal: Int64;
  SelectedNoteIDStr: string;
begin
  inherited;
  SelectedNoteIENVal := SelectedNoteIEN;
  SelectedNoteIDStr := SelectedNoteID;
  if SelectedNoteIENVal = 0 then Exit;
  if AllowSignature = False then exit;
  if EditingNoteSelected then Exit;  // already in signature list
  if not NoteHasText(SelectedNoteIENVal) then begin
      InfoBox(TX_EMPTY_NOTE1, TC_EMPTY_NOTE, MB_OK or MB_ICONERROR);
      Exit;
    end;
  if not LastSaveClean(SelectedNoteIENVal) and
    (InfoBox(TX_ABSAVE, TC_ABSAVE, MB_YESNO or MB_DEFBUTTON2 or MB_ICONWARNING) <> IDYES) then Exit;
  if CosignDocument(SelectedNoteIENVal) then begin
    SignTitle := TX_COSIGN;
    ActionType := SIG_COSIGN;
  end else
  begin
    SignTitle := TX_SIGN;
    ActionType := SIG_SIGN;
  end;
  ActOnDocument(ActionSts, SelectedNoteIENVal, ActionType);
  if not ActionSts.Success then begin
    InfoBox(ActionSts.Reason, TX_IN_AUTH, MB_OK);
    Exit;
  end;
  LockConsultRequestAndNote(SelectedNoteIENVal);
  Changes.Add(CH_DOC, SelectedNoteIDStr, GetTitleText(SelectedNoteIndex), '', CH_SIGN_YES);
end;

procedure TfrmNotes.RemovePCEFromChanges(IEN: Int64; AVisitStr: string = '');
begin
  if IEN = NT_ADDENDUM then Exit;  // no PCE information entered for an addendum
  // do we need to call DeletePCE(AVisitStr), as was done with NT_NEW_NOTE (ien=-10)???
  if AVisitStr = '' then AVisitStr := VisitStrForNote(IEN);
  Changes.Remove(CH_PCE, 'V' + AVisitStr);
  Changes.Remove(CH_PCE, 'P' + AVisitStr);
  Changes.Remove(CH_PCE, 'D' + AVisitStr);
  Changes.Remove(CH_PCE, 'I' + AVisitStr);
  Changes.Remove(CH_PCE, 'S' + AVisitStr);
  Changes.Remove(CH_PCE, 'A' + AVisitStr);
  Changes.Remove(CH_PCE, 'H' + AVisitStr);
  Changes.Remove(CH_PCE, 'E' + AVisitStr);
  Changes.Remove(CH_PCE, 'T' + AVisitStr);
end;

procedure TfrmNotes.mnuActDeleteClick(Sender: TObject);
// delete the selected progress note & remove from the Encounter object if necessary
begin
  inherited;
  DoDeleteDocument(SelectedNoteRecord, SelectedNoteIndex, (Sender = Self));  //kt 5/15
end;

procedure TfrmNotes.DoDeleteDocument(DataString : string; ItemIndex : integer; NoPrompt : boolean = false);
//kt added, taking from mnuActDeleteClick
var
  DeleteSts, ActionSts:                         TActionRec;
  SaveConsult, SavedDocIEN:                     Integer;
  ReasonForDelete, AVisitStr, SavedDocID, x:    string;
  Saved:                                        boolean;
  IEN :                                         integer;
  IENString :                                   string;
  NoteDisplayText, PromptText:                  string;
//kt //codex original -->   NoteIsComponent, ChildDelSuccess:             boolean;
  ErrStr :                                      string;

begin
  IENString := piece(DataString, U, 1);
  IEN := PieceAsIntDef(DataString, U, 1, 0); //kt //codex 8/18/26
  if IEN <= 0 then Exit;
//kt //codex original -->   NoteIsComponent := IsComponent(IEN, tvNotes);
  NoteDisplayText := MakeNoteDisplayText(DataString);
//kt //codex original -->   UnsignedDocsNode := tvNotes.FindPieceNode(IntToStr(NC_UNSIGNED), U);
//kt //codex original -->   if IsChildOfUnsigned(IEN, UnsignedDocsNode) then begin
//kt //codex original -->     ANode := tvNotes.FindPieceNode(IntToStr(IEN), U, UnsignedDocsNode);
//kt //codex original -->     //ChildDelSuccess := true;
//kt //codex original -->     i := 0;
//kt //codex original -->     while i < ANode.Count do begin
//kt //codex original -->       //ask about deleting with children
//kt //codex original -->       if not NoPrompt then begin
//kt //codex original -->         if InfoBox(NoteDisplayText + TX_DEL_AND_COMPS_OK, TX_DEL_CNF,
//kt //codex original -->                    MB_YESNO or MB_DEFBUTTON2 or MB_ICONQUESTION) <> IDYES then Exit;
//kt //codex original -->         NoPrompt := true; //at this point, user has been prompted.
//kt //codex original -->       end;
//kt //codex original -->       ChildDelSuccess := DeleteNodeAndDocAndComps(TORTreeNode(ANode.Item[i]));
//kt //codex original -->       if not ChildDelSuccess then inc (i);
//kt //codex original -->     end;
//kt //codex original -->   end;
  ActOnDocument(ActionSts, IEN, 'DELETE RECORD');
  if Pos(TX_ATTACHED_IMAGES_SERVER_REPLY, ActionSts.Reason) > 0 then ActionSts.Success := true;  //kt 9/11
  if ShowMsgOn(not ActionSts.Success, ActionSts.Reason, TX_IN_AUTH) then Exit;
  ReasonForDelete := SelectDeleteReason(IEN);
  if ReasonForDelete = DR_CANCEL then Exit;
//kt //codex original -->   PromptText := NoteDisplayText + IfThen(NoteIsComponent, TX_DEL2_OK, TX_DEL_OK);  //kt 5/15
  PromptText := NoteDisplayText + TX_DEL_OK; //kt //codex 9/8/26
  if not NoPrompt and (InfoBox(PromptText, TX_DEL_CNF, MB_YESNO or MB_DEFBUTTON2 or MB_ICONQUESTION) <> IDYES) then Exit;  //kt 5/15
  if Pos(TX_ATTACHED_IMAGES_SERVER_REPLY, ActionSts.Reason) > 0 then begin
    DeleteAllAttachedImages(IENString, idmDelete, HtmlEditor, EditingNoteActive); //kt
  end;
  // do the appropriate locking
  if not LockConsultRequestAndNote(IEN) then Exit;
  // retraction notification message
  if JustifyDocumentDelete(IEN) then
     InfoBox(TX_RETRACT, TX_RETRACT_CAP, MB_OK);
  //kt SavedDocID := lstNotes.ItemID;   //kt note ItemID is a dynamic property that returns piece #1 of DataString
  SavedDocID := IENString; //kt
  SavedDocIEN := IEN;
  if EditingNoteActive and (not FConfirmed) and (not EditingNoteSelected) and EditorHasText then begin  //kt mod
    SaveCurrentNote(Saved);
    if not Saved then Exit;
  end;
  EditingIndex := -1;
  FConfirmed := False;
  DeleteSts.Success := True;
  x := GetPackageRefForNote(SavedDocIEN);
  SaveConsult := PieceAsIntDef(x, ';', 1, 0); //kt //codex 8/18/26
  AVisitStr := VisitStrForNote(SavedDocIEN);
  RemovePCEFromChanges(SavedDocIEN, AVisitStr);
  //DBDialogFieldValuesDelete(Patient.DFN, inttostr(SavedDocIEN), AVisitStr,ErrStr);
  if (SavedDocIEN > 0) and (IEN = SavedDocIEN) then
    DeleteDocument(DeleteSts, SavedDocIEN, ReasonForDelete);
  if not Changes.Exist(CH_DOC, SavedDocID) then UnlockDocument(SavedDocIEN);
  Changes.Remove(CH_DOC, SavedDocID);  // this will unlock the document if in Changes
  UnlockConsultRequest(0, SaveConsult);     // note has been deleted, so 1st param = 0
  if DeleteSts.Success then begin
    // reset the display now that the note is gone
    DeletePCE(AVisitStr);  // removes PCE data if this was the only note pointing to it
    DBDialogFieldValuesDelete(Patient.DFN, IntToStr(SavedDocIEN), AVisitStr, ErrStr);  //kt 5/16
    if ErrStr <> '' then MessageDlg(ErrStr, mtError, [mbOK], 0); //kt added 5/16
    ClearEditControls;
    LoadNotes;
    if not (vmEdit in FViewMode) then begin  //kt
      FHTMLEditMode := emNone; //kt 9/11
      pnlWrite.Visible := False;
      pnlRead.Visible := True;
      UpdateReminderFinish;
      ShowPCEControls(False);
      frmDrawers.DisplayDrawers(TRUE, [odTemplates], [odTemplates]); //FALSE);
      ShowPCEButtons(FALSE);
    end; //kt
  end else begin
    InfoBox(DeleteSts.Reason, TX_DEL_ERR, MB_OK or MB_ICONWARNING);
  end;
end;

//kt //codex original --> function TfrmNotes.DeleteNodeAndDocAndComps(ANode : TORTreeNode) : boolean;
//kt //codex original --> //kt added function 5/15 , copying and trimming from DoDeleteDocument()
//kt //codex original --> //Delete all children that are note components, and then delete node and it's
//kt //codex original --> //  accompanying note on server (provided no remaining children)
//kt //codex original --> //Result: True if deleted, or False if unable to delete, or problem encountered.
//kt //codex original --> //NOTE: It is assumed that user has already given consent, as no prompts are asked
//kt //codex original --> //    during deletion.  ALSO, it is expected that passed ANode doesn't represent
//kt //codex original --> //    node currently being edited.  No update to display takes place.
//kt //codex original --> var
//kt //codex original -->   DataString :                  string;
//kt //codex original -->   DeleteSts, ActionSts:         TActionRec;
//kt //codex original -->   SaveConsult:                  Integer;
//kt //codex original -->   AVisitStr, x:                 string;
//kt //codex original -->   //Saved:                        boolean;
//kt //codex original -->   ReasonForDelete :             string;
//kt //codex original -->   IEN :                         integer;
//kt //codex original -->   IENString :                   string;
//kt //codex original -->   i :                           integer;
//kt //codex original -->   ChildDelSuccess :             boolean;
//kt //codex original --> begin
//kt //codex original -->   Result := True;
//kt //codex original -->   DataString := ANode.StringData;
//kt //codex original -->   IENString := piece(DataString, U, 1);
//kt //codex original -->   IEN := PieceAsIntDef(DataString, U, 1, 0); //kt //codex 8/18/26
//kt //codex original -->   i := 0;
//kt //codex original -->   while i < ANode.Count do begin
//kt //codex original -->     ChildDelSuccess := false;
//kt //codex original -->     if IsComponent(TORTreeNode(ANode.Item[i])) then begin
//kt //codex original -->       ChildDelSuccess := DeleteNodeAndDocAndComps(TORTreeNode(ANode.Item[i]));
//kt //codex original -->     end;
//kt //codex original -->     Result := Result and ChildDelSuccess;
//kt //codex original -->     if not ChildDelSuccess then inc (i);
//kt //codex original -->   end;
//kt //codex original -->   if ANode.HasChildren then Result := false; //all children were not deleted.
//kt //codex original -->   if ShowMsgOn(Result = false, TX_DEL2_ERR, TX_IN_AUTH) then Exit;
//kt //codex original -->   Result := false; //change default to failure;
//kt //codex original -->   if ShowMsgOn(IEN <= 0, TX_BAD_IEN, TX_DEL_ERR) then Exit;
//kt //codex original -->   ActOnDocument(ActionSts, IEN, 'DELETE RECORD');
//kt //codex original -->   if Pos(TX_ATTACHED_IMAGES_SERVER_REPLY, ActionSts.Reason) > 0 then ActionSts.Success := true;
//kt //codex original -->   if ShowMsgOn(not ActionSts.Success, ActionSts.Reason, TX_IN_AUTH) then Exit;
//kt //codex original -->   ReasonForDelete := SelectDeleteReason(IEN);
//kt //codex original -->   if ReasonForDelete = DR_CANCEL then Exit;
//kt //codex original -->   if Pos(TX_ATTACHED_IMAGES_SERVER_REPLY, ActionSts.Reason) > 0 then begin
//kt //codex original -->     DeleteAllAttachedImages(IENString, idmDelete, HtmlEditor, EditingNoteActive); //kt
//kt //codex original -->   end;
//kt //codex original -->   // do the appropriate locking
//kt //codex original -->   if not LockConsultRequestAndNote(IEN) then Exit;
//kt //codex original -->   // retraction notification message
//kt //codex original -->   if JustifyDocumentDelete(IEN) then
//kt //codex original -->      InfoBox(TX_RETRACT, TX_RETRACT_CAP, MB_OK);
//kt //codex original -->   FConfirmed := False;
//kt //codex original -->   DeleteSts.Success := True;
//kt //codex original -->   x := GetPackageRefForNote(IEN);
//kt //codex original -->   SaveConsult := PieceAsIntDef(x, ';', 1, 0); //kt //codex 8/18/26
//kt //codex original -->   AVisitStr := VisitStrForNote(IEN);
//kt //codex original -->   RemovePCEFromChanges(IEN, AVisitStr);
//kt //codex original -->   DeleteDocument(DeleteSts, IEN, ReasonForDelete);
//kt //codex original -->   if not Changes.Exist(CH_DOC, IENString) then UnlockDocument(IEN);
//kt //codex original -->   Changes.Remove(CH_DOC, IENString);  // this will unlock the document if in Changes
//kt //codex original -->   UnlockConsultRequest(0, SaveConsult);     // note has been deleted, so 1st param = 0
//kt //codex original -->   if DeleteSts.Success then begin
//kt //codex original -->     Result := true;
//kt //codex original -->     KillDocTreeNode(ANode);
//kt //codex original -->   end else begin
//kt //codex original -->     InfoBox(DeleteSts.Reason, TX_DEL_ERR, MB_OK or MB_ICONWARNING);
//kt //codex original -->   end;
//kt //codex original --> end;

procedure TfrmNotes.mnuActEditClick(Sender: TObject);
{ load the selected progress note for editing }
const //kt //codex 11/30/26
  EditLockConflict = 'Another session is editing this entry.'; //kt //codex 11/30/26
var
  ActionSts: TActionRec;
  ANoteID, DFN: string; //kt //codex 11/30/26
  ChangingSaved : boolean;  //kt
  OfferTakeover: Boolean; //kt //codex 11/30/26
  SelectedNoteIENVal: Int64;
begin
  inherited;
  if EditingNoteSelected then Exit;  //kt
  DFN := Patient.DFN; //kt //codex 11/30/26
  SelectedNoteIENVal := SelectedNoteIEN;
  ANoteID := SelectedNoteID;
  if not StartNewEdit(NT_ACT_EDIT_NOTE) then Exit;
  //LoadNotes;
  ChangingSaved := uChanging;  uChanging := true; //kt Preventing loading for view before loading for edit (causes flicker)
  //kt //codex original --> with tvNotes do Selected := FindPieceNode(ANoteID, 1, U, Items.GetFirstNode);
  with tvNotes do Selected := FindPieceNode(ANoteID, 1, U, nil); //kt //codex 9/8/26
  uChanging := ChangingSaved; //kt
  ActOnDocument(ActionSts, SelectedNoteIENVal, 'EDIT RECORD');
  OfferTakeover := ActionSts.Success; //kt //codex 11/30/26 -- begin mod --
  // TIU AUTHORIZATION probes the note lock before it evaluates edit permissions.
  if not ActionSts.Success and SameText(Trim(ActionSts.Reason), EditLockConflict) then begin
    if not RequestNoteAccess(DFN, SelectedNoteIENVal, ActionSts.Reason) then begin
      Exit;
    end;
    ActOnDocument(ActionSts, SelectedNoteIENVal, 'EDIT RECORD');
    if not NoteAccessContextValid(DFN, SelectedNoteIENVal) then begin
      Exit;
    end;
  end; //kt //codex 11/30/26 -- end mod --
  if not ActionSts.Success then begin
    InfoBox(ActionSts.Reason, TX_IN_AUTH, MB_OK);
    Exit;
  end;
  //kt //codex original --> LoadForEdit;
  if not LoadForEdit(OfferTakeover) then begin //kt //codex 11/30/26
    Exit; //kt //codex 11/30/26
  end; //kt //codex 11/30/26
  if AutoOpenTOC=True then begin
    btnOpenTOCClick(Sender);
  end;
end;

procedure TfrmNotes.NoteToolbarActionClick(Sender: TObject);
//kt //codex added entire procedure 11/21/26
var
  ParentText: string;
  SignRequested: Boolean; //kt //codex 12/4/26
begin
  if (Sender = btnSignEditedNote) and (not EditingNoteActive or not EditingNoteSelected) then begin //kt //codex 12/4/26
    InfoBox('Select the note being edited before signing.', TX_SIGN, MB_OK or MB_ICONWARNING); //kt //codex 12/4/26
    Exit; //kt //codex 12/4/26
  end; //kt //codex 12/4/26
  SignRequested := (Sender = btnSignDocument) or (Sender = btnSignEditedNote); //kt //codex 12/4/26
  if not Assigned(tvNotes.Selected) or IsNonSelectableGroupNode(tvNotes.Selected) or (SelectedNoteIEN <= 0) then begin
    InfoBox('Please select a progress note first.', 'Note action', MB_OK or MB_ICONWARNING);
    Exit;
  end;
  ParentText := '';
  if Assigned(tvNotes.Selected.Parent) then begin
    ParentText := tvNotes.Selected.Parent.Text;
  end;
  if ContainsText(ParentText, 'Loose documents') or ContainsText(ParentText, 'Scanned records') then begin
    InfoBox('This action is not available for the selected document.', 'Note action', MB_OK or MB_ICONWARNING);
    Exit;
  end;
  //kt //codex original --> if (Sender = btnSignDocument) and ContainsText(ParentText, 'Loose notes') then begin
  if SignRequested and ContainsText(ParentText, 'Loose notes') then begin //kt //codex 12/4/26
    InfoBox('This action is not available for a loose note.', 'Note action', MB_OK or MB_ICONWARNING);
    Exit;
  end;
  if Sender = btnDelDocument then begin
    mnuActDeleteClick(Sender);
  end else if Sender = btnSaveDocument then begin
    mnuActSaveClick(Sender);
  end else if Sender = btnAddendDocument then begin
    mnuActAddendClick(Sender);
  end else if Sender = btnEditDocument then begin
    mnuActEditClick(Sender);
  end else if Sender = btnAddSigner then begin
    mnuActIdentifyAddlSignersClick(Sender);
  //kt //codex original --> end else if Sender = btnSignDocument then begin
  end else if SignRequested then begin //kt //codex 12/4/26
    mnuActSignClick(Sender);
  end;
end;

procedure TfrmNotes.mnuActSaveClick(Sender: TObject);
{ saves the note that is currently being edited }
var
  Saved: Boolean;
  SavedDocID: string;
begin
  inherited;
  if EditingNoteActive then begin
    SavedDocID := NoteIDAt(EditingIndex);
    FLastNoteID := SavedDocID;
    SaveCurrentNote(Saved);
    if not Saved then begin //kt //codex 11/21/26
      Exit; //kt //codex 11/21/26
    end; //kt //codex 11/21/26
    if Saved and (not EditingNoteActive) and (not FDeleted) then begin  //kt
      LoadNotes;
      SelectTreeNodeByID(SavedDocID);  //kt //codex 8/17/26
    end;
  //kt //codex original -->   end else InfoBox(TX_NO_NOTE, TX_SAVE_NOTE, MB_OK or MB_ICONWARNING);
  end else begin //kt //codex 11/21/26
    InfoBox(TX_NO_NOTE, TX_SAVE_NOTE, MB_OK or MB_ICONWARNING); //kt //codex 11/21/26
    Exit; //kt //codex 11/21/26
  end; //kt //codex 11/21/26
  //EDDIE.... this is a test below... do NOT push out until tested
  if not Changes.Exist(CH_DOC, SavedDocID) then UnlockDocument(StrToInt(SavedDocID));
  Changes.Remove(CH_DOC, SavedDocID);
end;

procedure TfrmNotes.mnuActSignClick(Sender: TObject);
{ sign the currently selected note, save first if necessary }
const
  SIG_COSIGN = 'COSIGNATURE';
  SIG_SIGN   = 'SIGNATURE';
var
  Saved, NoteUnlocked: Boolean;
  ActionType, ESCode, SignTitle: string;
  ActionSts, SignSts: TActionRec;
  OK: boolean;
  SavedDocID, tmpItem, SelectedNoteText, SelectedNoteTitle: string;
  EditingID: string;                                         //v22.12 - RV
  tmpNode: TTreeNode;
  UnsignedNotesGroup, NextNoteNode: TORTreeNode; //kt //codex 12/17/26
  AdvanceAfterCosign: Boolean; //kt //codex 12/17/26
//kt //codex original -->   ChildNode : TTreeNode; //kt 5/15
//kt //codex original -->   EditingIsChildComp : boolean;   //kt 5/15  Default is FALSE
  ForceSignPrompt : boolean;  //TMG 4/1/22
  SelectedNoteIENVal: Int64;
  SelectedNoteIDStr: string;
begin
  inherited;
  if AllowSignature = False then exit;
  if assigned(frmNoteTOC) then begin   //tmg    2/27/24
    frmNoteTOC.AnimateClose := False;
    SetTOCButtonStatus(1);
  end;
//kt //codex original -->   EditingIsChildComp := false;  //kt
  SelectedNoteIENVal := SelectedNoteIEN;
  SelectedNoteIDStr := SelectedNoteID;
  SelectedNoteText := SelectedNoteRecord;
  SelectedNoteTitle := Piece(Piece(SelectedNoteText, U, 2), ';', 1); //kt //codex 8/18/26
  SavedDocID := SelectedNoteIDStr;
  FLastNoteID := SavedDocID;
  if EditingNoteSelected then begin  //kt
    SaveCurrentNote(Saved);
    if (not Saved) or FDeleted then Exit;
  end else if EditingNoteActive then begin   //kt
    tmpItem := NoteRecordAt(EditingIndex);
    EditingID := Piece(tmpItem, U, 1);
//kt //codex original -->     ChildNode := tvNotes.FindPieceNode(EditingID, U, tvNotes.Selected);
//kt //codex original -->     EditingIsChildComp := IsComponent(TORTreeNode(ChildNode));
  end;
  if not NoteHasText(SelectedNoteIENVal) then begin
    InfoBox(TX_EMPTY_NOTE1, TC_EMPTY_NOTE, MB_OK or MB_ICONERROR);
    Exit;
  end;
  if not LastSaveClean(SelectedNoteIENVal)
    and (InfoBox(TX_ABSAVE, TC_ABSAVE, MB_YESNO or MB_DEFBUTTON2 or MB_ICONWARNING) <> IDYES) then begin
    Exit;
  end;
  if CosignDocument(SelectedNoteIENVal) then begin
    SignTitle := TX_COSIGN;
    ActionType := SIG_COSIGN;
  end else begin
    SignTitle := TX_SIGN;
    ActionType := SIG_SIGN;
  end;
  if not LockConsultRequestAndNote(SelectedNoteIENVal) then Exit;
  // no exits after things are locked
  NoteUnlocked := False;
  AdvanceAfterCosign := False; //kt //codex 12/17/26
  ActOnDocument(ActionSts, SelectedNoteIENVal, ActionType);
  if ActionSts.Success then begin
    OK := IsOK2Sign(uPCEShow, SelectedNoteIENVal);
    if frmFrame.Closing then exit;
    if(uPCEShow.Updated) then begin
      uPCEEdit.Assign(uPCEShow);  //kt  uPCEShow.CopyPCEData(uPCEEdit);
      uPCEShow.Updated := FALSE;
      DisplaySelectedNote;  //kt //codex 8/17/26
    end;
    if not AuthorSignedDocument(SelectedNoteIENVal) then begin
      if (InfoBox(TX_AUTH_SIGNED +
          GetTitleText(SelectedNoteIndex),TX_SIGN ,MB_YESNO)= ID_NO) then exit;
    end;
    if OK then begin
      ForceSignPrompt := uTMGOptions.ReadBool('Prompt '+Trim(SelectedNoteTitle),False);
      SignatureForItem(Font.Size, MakeNoteDisplayText(SelectedNoteText), SignTitle, ESCode, not PieceEquals(SelectedNoteText, '^', 16, '1'), ForceSignPrompt); //kt //codex 8/18/26
      if Length(ESCode) > 0 then begin
        SignDocument(SignSts, SelectedNoteIENVal, ESCode);
        RemovePCEFromChanges(SelectedNoteIENVal);
        NoteUnlocked := Changes.Exist(CH_DOC, SelectedNoteIDStr);
        Changes.Remove(CH_DOC, SelectedNoteIDStr);  // this will unlock if in Changes
//kt //codex original -->         if EditingIsChildComp then Changes.Remove(CH_DOC, EditingID); //kt 5/15
        if SignSts.Success then begin
          AdvanceAfterCosign := ActionType = SIG_COSIGN; //kt //codex 12/17/26
          if fSignItem.PrintAfterSignature then PrintNote(SelectedNoteIENVal, MakeNoteDisplayText(SelectedNoteText));   //TMG 7/1/21
          SendMessage(frmConsults.Handle, UM_NEWORDER, ORDER_SIGN, 0);      //REV
          DisplaySelectedNote;  //kt //codex 8/17/26
          if DisplayCosignerDialog(SelectedNoteIENVal) then mnuActIdentifyAddlSignersClick(Self);  //elh  1/30/14
          //kt //codex original --> if GetTMGPSCode(SelectedNoteIENVal) = 'C' then popNoteMemoLinkToConsultClick(Self);
          if GetTMGPSCode(SelectedNoteIENVal) = 'C' then begin //kt //codex 12/17/26
            fConsultLink.LinkConsult(SelectedNoteIENVal, True); //kt //codex 12/17/26
          end; //kt //codex 12/17/26
        end else begin
          InfoBox(SignSts.Reason, TX_SIGN_ERR, MB_OK);
        end;
      end else begin  //if Length(ESCode)
        NoteUnlocked := Changes.Exist(CH_DOC, SelectedNoteIDStr);
      end;
    end;
  end else begin
    InfoBox(ActionSts.Reason, TX_IN_AUTH, MB_OK);
  end;
  if not NoteUnlocked then UnlockDocument(SelectedNoteIENVal);
  UnlockConsultRequest(SelectedNoteIENVal);
//kt //codex original -->   if EditingIsChildComp then begin EditingID := ''; EditingIndex := -1; end; //kt 5/15
  //kt //codex original --> LoadNotes;
  LoadNotes(SelectedNoteIENVal, False); //kt //codex 9/8/26
  uChanging := True; //kt //codex 9/8/26
  try //kt //codex 9/8/26
  if (EditingID <> '') then begin
    InsertNoteRecord(0, tmpItem);
    tmpNode := tvNotes.Items.AddObjectFirst(tvNotes.Items.GetFirstNode, 'Note being edited',
               MakeNoteTreeObject('EDIT^Note being edited^^^^^^^^^^^%^0'));
    TORTreeNode(tmpNode).StringData := 'EDIT^Note being edited^^^^^^^^^^^%^0';
    tmpNode.ImageIndex := IMG_TOP_LEVEL;
    tmpNode := tvNotes.Items.AddChildObjectFirst(tmpNode, MakeNoteDisplayText(tmpItem), MakeNoteTreeObject(tmpItem));
    TORTreeNode(tmpNode).StringData := tmpItem;
    SetTreeNodeImagesAndFormatting(TORTreeNode(tmpNode), FCurrentContext, CT_NOTES);
    //kt //codex original --> EditingIndex := SelectNoteIDViaModel(EditingID);
    EditingIndex := NoteIndexOfIEN(StrToInt64Def(EditingID, -1)); //kt //codex 9/8/26
  end;
  //kt //codex original --> SelectTreeNodeByID(IntToStr(SelectedNoteIENVal));
  NextNoteNode := nil; //kt //codex 12/17/26 -- begin mod --
  if AdvanceAfterCosign then begin
    UnsignedNotesGroup := tvNotes.FindPieceNode(IntToStr(NC_OTHER_UNSIGNED), 1, U, nil);
    if Assigned(UnsignedNotesGroup) and IsNonSelectableGroupNode(UnsignedNotesGroup) then begin
      UnsignedNotesGroup.Expand(False);
      NextNoteNode := GetFirstSelectableNoteNode(UnsignedNotesGroup);
    end;
  end;
  if Assigned(NextNoteNode) then begin
    tvNotes.Selected := NextNoteNode;
    FLastNoteID := tvNotes.GetNodeID(NextNoteNode, 1, U);
  end else begin
    SelectTreeNodeByID(IntToStr(SelectedNoteIENVal));
  end; //kt //codex 12/17/26 -- end mod --
  if Assigned(tvNotes.Selected) then tvNotes.Selected.MakeVisible; //kt //codex 9/8/26
  //kt //codex original --> with tvNotes do begin
  //kt //codex original -->   if not SelectAndActivateTreeNodeByID(FLastNoteID) then begin
  //kt //codex original -->     tvNotes.Selected := tvNotes.Items[0];
  //kt //codex original -->   end;
  //kt //codex original --> end;
  finally //kt //codex 9/8/26
    uChanging := False; //kt //codex 9/8/26
  end; //kt //codex 9/8/26
  ActivateSelectedTreeNode; //kt //codex 9/8/26
end;

procedure TfrmNotes.SaveSignItem(const ItemID, ESCode: string);
{ saves and optionally signs a progress note or addendum }
const
  SIG_COSIGN = 'COSIGNATURE';
  SIG_SIGN   = 'SIGNATURE';
var
  AnIndex, IEN: Integer;
  Saved, ContinueSign: Boolean;  {*RAB* 8/26/99}
  ActionSts, SignSts: TActionRec;
  APCEObject: TPCEData;
  OK: boolean;
  ActionType, SignTitle: string;
begin
  if ESCode<>'' then begin       // 4/20/23 added block
    if AllowSignature = False then exit;
  end;
  IEN := StrToIntDef(ItemID, 0);
  if IEN = 0 then Exit;
  if frmFrame.TimedOut and EditingNoteActive then FSilent := True;  //kt
  AnIndex := NoteIndexOfIEN(IEN);  //kt //codex 8/17/26
  if (AnIndex > -1) and (AnIndex = EditingIndex) then begin
    SaveCurrentNote(Saved);
    if not Saved then Exit;
    if FDeleted then begin
      FDeleted := False;
      Exit;
    end;
    AnIndex := SelectNoteIDViaModel(IntToStr(IEN)); //kt //codex 8/14/26
    //IEN := lstNotes.GetIEN(AnIndex);                    // saving will change IEN
  end;
  if Length(ESCode) > 0 then begin
    if CosignDocument(IEN) then begin
      SignTitle := TX_COSIGN;
      ActionType := SIG_COSIGN;
    end else begin
      SignTitle := TX_SIGN;
      ActionType := SIG_SIGN;
    end;
    ActOnDocument(ActionSts, IEN, ActionType);
    if not ActionSts.Success then begin
      InfoBox(ActionSts.Reason, TX_IN_AUTH, MB_OK);
      ContinueSign := False;
    end else if not NoteHasText(IEN) then begin
      InfoBox(TX_EMPTY_NOTE1, TC_EMPTY_NOTE, MB_OK or MB_ICONERROR);
      ContinueSign := False;
    end else if not LastSaveClean(IEN)
      and (InfoBox(TX_ABSAVE, TC_ABSAVE, MB_YESNO or MB_DEFBUTTON2 or MB_ICONWARNING) <> IDYES) then begin
      ContinueSign := False
    end else begin
      ContinueSign := True;
    end;
    if ContinueSign then begin
      if (AnIndex >= 0) and (AnIndex = SelectedNoteIndex) then begin
        APCEObject := uPCEShow
      end else begin
        APCEObject := nil;
      end;
      OK := IsOK2Sign(APCEObject, IEN);
      if frmFrame.Closing then exit;
      if(assigned(APCEObject)) and (uPCEShow.Updated) then begin
        uPCEEdit.Assign(uPCEShow); //kt
        uPCEShow.Updated := FALSE;
        DisplaySelectedNote;  //kt //codex 8/17/26
      end else begin
        uPCEEdit.Clear;
      end;
      if(OK) then begin
        //if ((not FSilent) and IsSurgeryTitle(TitleForNote(IEN))) then DisplayOpTop(IEN);
        SignDocument(SignSts, IEN, ESCode);
        if not SignSts.Success then begin
          InfoBox(SignSts.Reason, TX_SIGN_ERR, MB_OK);
        end else begin
          if DisplayCosignerDialog(IEN) then mnuActIdentifyAddlSignersClick(Self);  //elh  1/30/14
          //kt //codex original --> if GetTMGPSCode(IEN) = 'C' then popNoteMemoLinkToConsultClick(Self);
          if GetTMGPSCode(IEN) = 'C' then begin //kt //codex 12/17/26
            fConsultLink.LinkConsult(IEN, True); //kt //codex 12/17/26
          end; //kt //codex 12/17/26
        end;
        if not SignSts.Success then InfoBox(SignSts.Reason, TX_SIGN_ERR, MB_OK);
      end; {if OK}
    end; {if ContinueSign}
  end; {if Length(ESCode)}

  UnlockConsultRequest(IEN);
  // GE 14926; added if (AnIndex> -1) to by pass LoadNotes when creating on narking Allerg Entered In error.
  if (AnIndex > -1) and (AnIndex = SelectedNoteIndex) and (not frmFrame.ContextChanging) then begin
    LoadNotes(IEN); //kt //codex 9/8/26
  end;
end;

procedure TfrmNotes.popNoteConvertTablesClick(Sender: TObject);
//kt //codex added entire procedure 12/14/26
var
  Body: IHTMLElement;
  OriginalHTML, UpdatedHTML: string;
  Converted, ScrollPosition: Integer;
  Skipped: TStringList;
begin
  inherited;
  if not EditingNoteActive or not InEditMode or (FHTMLEditMode <> emHTML) or
     not Assigned(HtmlEditor) or not HtmlEditor.Editable or not Assigned(HtmlEditor.DOC) then begin
    Exit;
  end;
  Body := HtmlEditor.DOC.body;
  if not Assigned(Body) then begin
    Exit;
  end;
  Skipped := TStringList.Create;
  try
    try
      OriginalHTML := Body.innerHTML;
      if Sender = popNoteTablesToHTML then begin
        UpdatedHTML := FormatNoteTables(OriginalHTML, Converted, Skipped);
      end else begin
        UpdatedHTML := RestoreNoteTextTables(OriginalHTML, Converted);
      end;
      if Converted > 0 then begin
        ScrollPosition := HtmlEditor.GetScrollLocation;
        Body.innerHTML := UpdatedHTML;
        IndexEditableNoteTables; //kt //codex 12/20/26
        HtmlEditor.KeyStruck := True;
        FChanged := True;
        GLOBAL_HTMLTemplateDialogsMgr.SyncFromHTMLDocument(HtmlEditor);
        HtmlEditor.ScrollDoc(ScrollPosition);
      end else if Skipped.Count = 0 then begin
        MessageDlg('No tables found to convert in this direction.', mtInformation, [mbOK], 0);
      end;
      if Skipped.Count > 0 then begin
        MessageDlg(Format('Converted %d table(s). These tables are still in text form.', [Converted]) +
          sLineBreak + sLineBreak + TrimRight(Skipped.Text), mtInformation, [mbOK], 0);
      end;
    except
      on E: Exception do begin
        MessageDlg('Unable to complete table conversion.' + sLineBreak + E.Message, mtError, [mbOK], 0);
      end;
    end;
  finally
    Skipped.Free;
  end;
end;

procedure TfrmNotes.popNoteMemoPopup(Sender: TObject);
const FORMAT_MODE : array[false..true] of string = ('Formatted Text','Plain Text');  //kt 8/09
//kt //codex original --> var NoteIsComponent:  boolean;         //kt 5/15
var //kt //codex 9/8/26
    PopupComp : TObject;               //kt 3/16
    DisplayingPDF : boolean;
    HasNoteParent: Boolean;  //kt //codex 12/13/26
begin
  inherited;
  //kt begin mod  3/16
  PopupComp := PopupComponent(Sender, popNoteMemo);
  popNoteTablesToHTML.Visible := Assigned(HtmlEditor) and (PopupComp = HtmlEditor) and //kt //codex 12/14/26
    EditingNoteActive and InEditMode and (FHTMLEditMode = emHTML) and HtmlEditor.Editable; //kt //codex 12/14/26
  popNoteTablesToText.Visible := popNoteTablesToHTML.Visible; //kt //codex 12/14/26
  if PopupComp is TCustomEdit then begin
    FEditCtrl := TCustomEdit(PopupComp)
  end else begin
    FEditCtrl := nil;
  end;
  popNoteMemoViewHTMLSource.Visible := (vmHTML in FViewMode);
  //kt //codex 12/13/26 -- prior code below --
  //kt //codex original --> if tvNotes.Selected.Parent<>nil then
  //kt //codex original -->   DisplayingPDF := ContainsText(tvNotes.Selected.Parent.Text,'Loose documents') or ContainsText(tvNotes.Selected.Parent.Text,'Scanned records')
  //kt //codex original --> else
  //kt //codex original -->   DisplayingPDF := False;
  HasNoteParent := Assigned(tvNotes.Selected) and Assigned(tvNotes.Selected.Parent);  //kt //codex 12/13/26 -- begin mod --
  DisplayingPDF := HasNoteParent and
    (ContainsText(tvNotes.Selected.Parent.Text, 'Loose documents') or
     ContainsText(tvNotes.Selected.Parent.Text, 'Scanned records'));  //kt //codex 12/13/26 -- end mod --
  //kt end mod
  if FEditCtrl <> nil then begin
    popNoteMemoCut.Enabled      := FEditCtrl.SelLength > 0;
    popNoteMemoCopy.Enabled     := popNoteMemoCut.Enabled;
    popNoteMemoPaste.Enabled    := (not TORExposedCustomEdit(FEditCtrl).ReadOnly) and
                                   Clipboard.HasFormat(CF_TEXT);
    popNoteMemoTemplate.Enabled := frmDrawers.CanEditTemplates and popNoteMemoCut.Enabled;
    popNoteMemoFind.Enabled     := FEditCtrl.GetTextLen > 0;
  end else begin
    popNoteMemoHTMLFormat.Enabled := False;  //kt 9/11
    popNoteMemoProcess.Enabled    := False;  //kt 5/1/13
    popNoteMemoCut.Enabled        := False;
    popNoteMemoCopy.Enabled       := False;
    popNoteMemoPaste.Enabled      := False;
    popNoteMemoTemplate.Enabled   := False;
    popNoteMemoFind.Enabled       := False;  //kt //codex 12/13/26
    if PopupComp is THtmlObj then begin  //kt //codex 12/13/26
      popNoteMemoCopy.Enabled := THtmlObj(PopupComp).ClipboardCommandEnabled(hcCopy);  //kt //codex 12/13/26
      popNoteMemoPaste.Enabled := THtmlObj(PopupComp).ClipboardCommandEnabled(hcPaste);  //kt //codex 12/13/26
    end;  //kt //codex 12/13/26
  end;
//kt //codex original -->   NoteIsComponent := IsComponent(TORTreeNode(tvNotes.Selected)); //kt 5/15
//kt //codex original -->   popNoteMemoSign.Enabled := not NoteIsComponent;       //kt 5/15
  popNoteMemoHTMLFormat.Caption := 'Change Edit Mode To ' + FORMAT_MODE[(vmHTML in FViewMode)];  //kt 9/11
  popNoteMemoHTMLFormat.Enabled := pnlWrite.Visible;                                             //kt 9/11
  popNoteMemoProcess.Enabled := pnlWrite.Visible;
  popNoteMacro.Enabled := pnlWrite.Visible;                                             //kt 5/1/13
  popNotePasteHTML.Enabled := pnlWrite.Visible;  //tmg 1/21/19 //(pnlWrite.Visible and Clipboard.HasFormat(CF_HTML));

  //tmg addition    2/2/21
  if HasNoteParent then begin  //kt //codex 12/13/26
    mnuLooseInChartDelete.Visible := ContainsText(tvNotes.Selected.Parent.Text,'Loose documents');
    mnuLooseInChartMoveScanned.Visible := ContainsText(tvNotes.Selected.Parent.Text,'Loose documents');
    mnuLooseInChartMoveTIU.Visible := ContainsText(tvNotes.Selected.Parent.Text,'Loose documents');
    mnuChartSetToLooseNote.Visible:= (ContainsText(tvNotes.Selected.Parent.Text,'All unsigned')or(ContainsText(tvNotes.Selected.Parent.Text,'Alert')and(ContainsText(tvNotes.Selected.Text,'Addendum')=False)));
    mnuChartSetToUnsignedNote.Visible := ContainsText(tvNotes.Selected.Parent.Text,'Loose notes');
  end else begin
    mnuLooseInChartDelete.Visible := False;
    mnuLooseInChartMoveScanned.Visible := False;
    mnuLooseInChartMoveTIU.Visible := False;
    mnuMoveToLoose.Visible := False;
    mnuLooseDocHandler.Visible := False;
    mnuChartSetToLooseNote.Visible := False;
    mnuChartSetToUnsignedNote.Visible := False;
  end;
  popNoteMemoSignList.enabled := not DisplayingPDF;
  popNoteMemoDelete.enabled := not DisplayingPDF;
  popNoteMemoEdit.enabled := not DisplayingPDF;
  popNoteMemoAddend.enabled := not DisplayingPDF;
//kt //codex original -->   popAddComponent.enabled := not DisplayingPDF;
  popNoteMemoSave.enabled := not DisplayingPDF;
  //kt //codex 12/13/26 -- prior code below --
  //kt //codex original --> popNoteMemoSign.enabled := not DisplayingPDF;
  //kt //codex original --> if popNoteMemoSign.Enabled then   //second test
  //kt //codex original -->   popNoteMemoSign.Enabled := ContainsText(tvNotes.Selected.Parent.Text,'Loose notes')=False;
  popNoteMemoSign.Enabled := HasNoteParent and not DisplayingPDF and  //kt //codex 12/13/26 -- begin mod --
    not ContainsText(tvNotes.Selected.Parent.Text, 'Loose notes');  //kt //codex 12/13/26 -- end mod --
  popNoteMemoAddlSign.enabled := not DisplayingPDF;
  popNoteMemoLinkToConsult.enabled := not DisplayingPDF;
  popNoteMemoEncounter.enabled := not DisplayingPDF;
  popNoteViewInBrowser2.Visible := DisplayingPDF;
  popNoteViewInBrowser.Visible := not DisplayingPDF; //ContainsText(tvNotes.Selected.Parent.Text,'Signed'))or(ContainsText(tvNotes.Selected.Parent.Text,'Alert'));
  popNoteOpenSnapshot.Visible := not DisplayingPDF; //kt //codex 11/20/26
  popNoteOpenSnapshot.Enabled := (vmHTML in FViewMode) and (((SelectedNoteIEN > 0) and (vmView in FViewMode) and pnlHTMLViewer.Visible) or ((vmEdit in FViewMode) and pnlHTMLEdit.Visible)); //kt //codex 11/20/26
  //end tmg addition

  if pnlWrite.Visible then begin
    popNoteMemoSpell.Enabled      := not pnlHTMLWrite.Visible; //kt 9/11
    popNoteMemoGrammar.Enabled    := not pnlHTMLWrite.Visible; //kt 9/11
    popNoteMemoReformat.Enabled   := not pnlHTMLWrite.Visible; //kt 9/11
    //kt //codex original --> popNoteMemoReplace.Enabled  := (FEditCtrl.GetTextLen > 0);
    popNoteMemoReplace.Enabled := Assigned(FEditCtrl) and (FEditCtrl.GetTextLen > 0);  //kt //codex 12/13/26
    popNoteMemoPreview.Enabled  := (frmDrawers.TheOpenDrawer = odTemplates) and Assigned(frmDrawers.tvTemplates.Selected);
    popNoteMemoInsTemplate.Enabled  := (frmDrawers.TheOpenDrawer = odTemplates) and Assigned(frmDrawers.tvTemplates.Selected);
    popNoteMemoViewCslt.Enabled := (FEditNote.PkgPtr = PKG_CONSULTS); // if editing consult title
  end else begin
    popNoteMemoSpell.Enabled    := False;
    popNoteMemoGrammar.Enabled  := False;
    popNoteMemoReformat.Enabled := False;
    popNoteMemoReplace.Enabled  := False;
    popNoteMemoPreview.Enabled  := False;
    popNoteMemoInsTemplate.Enabled  := False;
    popNoteMemoViewCslt.Enabled := FALSE;
  end;
end;

procedure TfrmNotes.popNoteMemoHTMLFormatClick(Sender: TObject);
//kt 9/11 added
begin
  inherited;
  ToggleHTMLEditMode;
end;


procedure TfrmNotes.popNoteMemoCutClick(Sender: TObject);
begin
  inherited;
  FEditCtrl.CutToClipboard;
end;

procedure TfrmNotes.popNoteMemoCopyClick(Sender: TObject);
begin
  inherited;
  //kt //codex original --> FEditCtrl.CopyToClipboard;
  if popNoteMemo.PopupComponent is THtmlObj then begin  //kt //codex 12/13/26
    THtmlObj(popNoteMemo.PopupComponent).CopyToClipboard;  //kt //codex 12/13/26
  end else if Assigned(FEditCtrl) then begin  //kt //codex 12/13/26
    FEditCtrl.CopyToClipboard;  //kt //codex 12/13/26
  end;  //kt //codex 12/13/26
end;

procedure TfrmNotes.popNoteMemoPasteClick(Sender: TObject);
begin
  inherited;
  //kt //codex original --> FEditCtrl.SelText := Clipboard.AsText; //*KCM*
  //kt //codex original --> frmNotes.pnlWriteResize(Self);
  if popNoteMemo.PopupComponent is THtmlObj then begin  //kt //codex 12/13/26
    THtmlObj(popNoteMemo.PopupComponent).Paste;  //kt //codex 12/13/26
  end else if Assigned(FEditCtrl) then begin  //kt //codex 12/13/26
    FEditCtrl.SelText := Clipboard.AsText; //*KCM*  //kt //codex 12/13/26
    frmNotes.pnlWriteResize(Self);  //kt //codex 12/13/26
  end;  //kt //codex 12/13/26
end;

procedure TfrmNotes.popNoteMemoReformatClick(Sender: TObject);
begin
  inherited;
  if Screen.ActiveControl <> memNewNote then Exit;
  ReformatMemoParagraph(memNewNote);
end;

procedure TfrmNotes.popNoteMemoSaveContinueClick(Sender: TObject);
begin
  inherited;
  FChanged := True;
  DoAutoSave;
end;

procedure TfrmNotes.popNoteMemoFindClick(Sender: TObject);
//var
  //hData: THandle;  //CQ8300
  //pData: ^ClipboardData; //CQ8300
begin
  inherited;
  SendMessage(TRichEdit(popNoteMemo.PopupComponent).Handle, WM_VSCROLL, SB_TOP, 0);
  with dlgFindText do
    begin
      Position := Point(Application.MainForm.Left + pnlLeft.Width, Application.MainForm.Top);
      FindText := '';
      Options := [frDown, frHideUpDown];
{
      //CQ8300
      OpenClipboard(dlgFindText.Handle);
      hData := GetClipboardData(CF_TEXT);
      pData := GlobalLock(hData);
      FindText := pData^.Text;
      GlobalUnlock(hData);
      CloseClipboard;
      //end CQ8300
}
      Execute;
    end;
end;

procedure TfrmNotes.dlgFindTextFind(Sender: TObject);
begin
  dmodShared.FindRichEditText(dlgFindText, TRichEdit(popNoteMemo.PopupComponent));
end;

procedure TfrmNotes.popNoteMemoReplaceClick(Sender: TObject);
begin
  inherited;
  SendMessage(TRichEdit(popNoteMemo.PopupComponent).Handle, WM_VSCROLL, SB_TOP, 0);
  with dlgReplaceText do
    begin
      Position := Point(Application.MainForm.Left + pnlLeft.Width, Application.MainForm.Top);
      FindText := '';
      ReplaceText := '';
      Options := [frDown, frHideUpDown];
      Execute;
    end;
end;

procedure TfrmNotes.dlgReplaceTextFind(Sender: TObject);
begin
  inherited;
  dmodShared.FindRichEditText(dlgFindText, TRichEdit(popNoteMemo.PopupComponent));
end;

procedure TfrmNotes.dlgReplaceTextReplace(Sender: TObject);
begin
  inherited;
  dmodShared.ReplaceRichEditText(dlgReplaceText, TRichEdit(popNoteMemo.PopupComponent));
end;

procedure TfrmNotes.popNoteMemoSpellClick(Sender: TObject);
begin
  inherited;
  DoAutoSave(0);
  timAutoSave.Enabled := False;
  try
    SpellCheckForControl(memNewNote);
  finally
    FChanged := True;
    DoAutoSave(0);
    timAutoSave.Enabled := True;
  end;
end;

procedure TfrmNotes.popNoteMemoGrammarClick(Sender: TObject);
begin
  inherited;
  DoAutoSave(0);
  timAutoSave.Enabled := False;
  try
    GrammarCheckForControl(memNewNote);
  finally
    FChanged := True;
    DoAutoSave(0);
    timAutoSave.Enabled := True;
  end;
end;

procedure TfrmNotes.popNoteMemoViewCsltClick(Sender: TObject);
var
  CsltIEN: integer ;
  ConsultDetail: TStringList;
  x: string;
begin
  inherited;
  if (Screen.ActiveControl <> memNewNote) or (FEditNote.PkgPtr <> PKG_CONSULTS) then Exit;
  CsltIEN := FEditNote.PkgIEN;
  x := FindConsult(CsltIEN);
  ConsultDetail := TStringList.Create;
  try
    LoadConsultDetail(ConsultDetail, CsltIEN) ;
    ReportBox(ConsultDetail, 'Consult Details: #' + IntToStr(CsltIEN) + ' - ' + Piece(x, U, 4), TRUE);
  finally
    ConsultDetail.Free;
  end;
end;

procedure TfrmNotes.popNoteMemoViewHTMLSourceClick(Sender: TObject);
//kt added 3/16.  Modified 5/18/25
var HtmlObj : THtmlObj;
begin
  inherited;
  HtmlObj := nil;
  if (vmHTML in FViewMode) then begin
    if      (vmEdit in FViewMode) then HtmlObj := HtmlEditor
    else if (vmView in FViewMode) then HtmlObj := HtmlViewer;
  end;
  if assigned(HtmlObj) then uHTMLTools.ViewHTMLSourceClick(HtmlObj)
end;

procedure TfrmNotes.popNotePasteHTMLClick(Sender: TObject);
begin
  inherited;
  HTMLEditor.InsertHTMLAtCaret(Clipboard.AsText); //kt //codex 8/30/26
end;

procedure TfrmNotes.popNoteViewInBrowser2Click(Sender: TObject);
var FileString:String;
begin
  inherited;
  FileString := 'http://192.168.3.99:9080'+Piece(TORTreeNode(tvNotes.Selected).StringData, U, 18);
  ShellExecute(Handle, 'open',PChar(FileString),PChar(''),'', SW_SHOWNORMAL) ;
end;

procedure TfrmNotes.popNoteOpenSnapshotClick(Sender: TObject);
//kt //codex added entire procedure 11/20/26
begin
  if not (vmHTML in FViewMode) then begin
    Exit;
  end;
  if (SelectedNoteIEN > 0) and (vmView in FViewMode) and pnlHTMLViewer.Visible then begin
    frmFrame.OpenNoteSnapshot(HtmlViewer.GetFullHTMLText);
  end else if (vmEdit in FViewMode) and pnlHTMLEdit.Visible then begin
    frmFrame.OpenNoteSnapshot(HtmlEditor.GetFullHTMLText);
  end;
end;

procedure TfrmNotes.popNoteViewInBrowserClick(Sender: TObject);
var
   MyHTML: TStringList;
   NoteText: string;
   TempFile: string;
begin
  inherited;

   MyHTML := TStringList.create;
   TempFile := UniqueCacheFName(GetCurrentNoteIEN+'.html');
   try
     NoteText := StringReplace(HtmlViewer.GetFullHTMLText,CacheDir+'\','',[rfReplaceAll, rfIgnoreCase]);
     MyHTML.add(NoteText);
     MyHTML.SaveToFile(TempFile);
    finally
     MyHTML.Free;
    end;
   ShellExecute(Handle, 'open',PChar(TempFile),PChar(''),'', SW_SHOWNORMAL) ;
end;

procedure TfrmNotes.mnuViewDetailClick(Sender: TObject);
begin
  inherited;
  if SelectedNoteIEN <= 0 then Exit;
  mnuViewDetail.Checked := not mnuViewDetail.Checked;
  if mnuViewDetail.Checked then begin
      StatusText('Retrieving progress note details...');
      Screen.Cursor := crAppStart;
      LoadDetailText(FViewNote, SelectedNoteIEN);  //kt 9/11
      SetDisplayToHTMLvsText(FViewMode,FViewNote);  //kt 9/11
      Screen.Cursor := crHourGlass;
      LoadDetailText(memNote.Lines, SelectedNoteIEN);
      Screen.Cursor := crDefault;
      StatusText('');
      memNote.SelStart := 0;
      if not (vmHTML in FViewMode) then  //kt 9/11
      memNote.Repaint;
    end
  else
    DisplaySelectedNote;  //kt //codex 8/17/26
  if (vmHTML in FViewMode) then begin                        //kt 9/11
    SendMessage(HTMLViewer.Handle, WM_VSCROLL, SB_TOP, 0);   //kt 9/11
  end else begin                                             //kt 9/11
  SendMessage(memNote.Handle, WM_VSCROLL, SB_TOP, 0);
  end;                                                       //kt 9/11
end;

procedure TfrmNotes.FormClose(Sender: TObject; var Action: TCloseAction);
var
  Saved: Boolean;
  IEN: Int64;
  ErrMsg: string;
  DeleteSts: TActionRec;
begin
  inherited;
  if frmFrame.TimedOut and EditingNoteActive then begin  //kt
    FSilent := True;
    if EditorHasText then begin
      SaveCurrentNote(Saved);  //kt 9/11
    end else begin
      IEN := NoteIENAt(EditingIndex);
      if not LastSaveClean(IEN) then begin             // means note hasn't been committed yet
        LockDocument(IEN, ErrMsg);
        if ErrMsg = '' then begin
          DeleteDocument(DeleteSts, IEN, '');
          UnlockDocument(IEN);
        end; {if ErrMsg}
      end; {if not LastSaveClean}
    end; {else}
  end; {if frmFrame}
end;

function TfrmNotes.WMReplaceHTMLText(TagToReplace,ReplacementText:string;ReplaceAll: boolean = True):string;
//kt 5/9/19
//   This function replaces all occurrences of a tag with the replacement text.
//   It is called through a WM_COPYDATA Windows message. See uTMG_WM_API for details.
//Result:  1^success or  -1^<error message>

var position:integer;
    DIVTagToReplace:string;
    ScrollPosition : integer;
    CheckForReplacement : boolean;
begin
  ScrollPosition := HtmlEditor.GetScrollLocation;
  CheckForReplacement := not (PosInsensitive(TagToReplace,ReplacementText)>0); //kt 5/25  //if the tag is found in the replacement text, then we know it will be found again after the replacement so don't check for replacement since it will always fail
  if not (vmEdit in FViewMode) then begin
    result := '-1^Not in edit mode.';
    exit;  //quit if not in edit mode
  end;
  DIVTagToReplace:='<DIV name="'+piece(piece(TagToReplace,'[',2),']',1)+'"></DIV>';    //Test for DIV first
  position := PosInsensitive(DIVTagToReplace,HtmlEditor.HTMLText);  //kt 5/25
  if position<1 then begin
    position := PosInsensitive(TagToReplace,HtmlEditor.HTMLText); //kt 5/25
    if position<1 then begin
      result := '-1^Tag sent "'+TagToReplace+'" could not be found in note.';
      exit;  //quit if tag isn't found
    end;
  end else begin
    TagToReplace := DIVTagToReplace;
    ReplacementText := '<br>'+ReplacementText;
  end;

  result := '1^success';
  if ReplaceAll then  //kt 4/28/23
     HtmlEditor.HTMLText := StringReplace(HtmlEditor.HTMLText,TagToReplace,ReplacementText,[rfReplaceAll, rfIgnoreCase])
  else
     HtmlEditor.HTMLText := StringReplace(HtmlEditor.HTMLText,TagToReplace,ReplacementText,[rfIgnoreCase]);
  position := Pos(TagToReplace,HtmlEditor.HTMLText);
  if Pos('DIV',TagToReplace)>1 then CheckForReplacement:=False;  //DIVs are normally replaced with more DIVs
  if (position>0) and (CheckForReplacement=True) then begin
    result := '-1^Tag "'+TagToReplace+'" was found but could not be replaced in note. Error unknown.';
  end;
  HTMLEditor.Repaint;         //repaint so position can be set properly
  Application.Processmessages;
  HtmlEditor.ScrollDoc(ScrollPosition);
end;

procedure TfrmNotes.IdentifyAddlSigners(NoteIEN : int64; ARefDate: TFMDateTime);
//kt added function 2/17 -- moving code from mnuActIdentifyAddlSignersClick
//kt Reason for splitting code was so that fSingleNote could use this
//   function for a separate document, not in this Notes Tab.
var
  Exclusions: TStrings;
  x, y: boolean;
  SignerList: TSignerList;
  ActionSts: TActionRec;
  DlgResult : integer;
  SigAction: integer;
begin
  if NoteIEN = 0 then exit;
  x := CanChangeCosigner(NoteIEN);
  ActOnDocument(ActionSts, NoteIEN, 'IDENTIFY SIGNERS');
  y := ActionSts.Success;
  if x and not y then begin
    DlgResult := InfoBox(ActionSts.Reason + CRLF + CRLF +
               'Would you like to change the cosigner?',
               TX_IN_AUTH, MB_YESNO or MB_DEFBUTTON2 or MB_ICONQUESTION);
    if DlgResult = ID_YES then begin
      SigAction := SG_COSIGNER
    end else begin
      exit;
    end;
  end else if y and not x then SigAction := SG_ADDITIONAL
  else if x and y then SigAction := SG_BOTH
  else begin
    InfoBox(ActionSts.Reason, TX_IN_AUTH, MB_OK);
    Exit;
  end;
  if not LockConsultRequestAndNote(NoteIEN) then Exit;
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   Exclusions := GetCurrentSigners(NoteIEN);
  //kt //codex original -->   SelectAdditionalSigners(Font.Size, NoteIEN, SigAction, Exclusions, SignerList, CT_NOTES, ARefDate);
  Exclusions := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    GetCurrentSigners(NoteIEN, Exclusions);
    SelectAdditionalSigners(Font.Size, NoteIEN, SigAction, Exclusions, SignerList, CT_NOTES, ARefDate);
  finally
    Exclusions.Free;
  end; //kt //codex 11/27/26 -- end mod --
  with SignerList do begin
    case SigAction of
      SG_ADDITIONAL:  if Changed and (Signers <> nil) and (Signers.Count > 0) then
                          //original -->                           UpdateAdditionalSigners(lstNotes.ItemIEN, Signers);
                          UpdateAdditionalSigners(NoteIEN, Signers);
      SG_COSIGNER:    if Changed then begin
                            //original -->                             ChangeCosigner(lstNotes.ItemIEN, Cosigner);
                            ChangeCosigner(NoteIEN, Cosigner);
                          end;
      SG_BOTH:        if Changed then begin
                            if (Signers <> nil) and (Signers.Count > 0) then
                              //original -->                               UpdateAdditionalSigners(lstNotes.ItemIEN, Signers);
                              UpdateAdditionalSigners(NoteIEN, Signers);
                            //original -->                             ChangeCosigner(lstNotes.ItemIEN, Cosigner);
                            ChangeCosigner(NoteIEN, Cosigner);
                          end;
    end; //case
    DisplaySelectedNote;  //kt //codex 8/17/26
  end;
  UnlockDocument(NoteIEN);
  UnlockConsultRequest(NoteIEN);
end;


procedure TfrmNotes.mnuActIdentifyAddlSignersClick(Sender: TObject);
var
  Saved: boolean;
  SavedDocID: string;
  ARefDate: TFMDateTime;
  SelectedNoteIENVal: Int64;
  SelectedNoteText: string;
begin
  inherited;
  SelectedNoteIENVal := SelectedNoteIEN;
  SelectedNoteText := SelectedNoteRecord;
  if SelectedNoteIENVal = 0 then exit;
  SavedDocID := SelectedNoteID;
  if EditingNoteSelected then begin  //kt
    SaveCurrentNote(Saved);
    if not Saved then Exit;
    LoadNotes;
    SelectTreeNodeByID(SavedDocID);  //kt //codex 8/17/26
  end;
  ARefDate := StrToFloat(Piece(SelectedNoteText, U, 3)); //kt copied from below.
  IdentifyAddlSigners(SelectedNoteIENVal, ARefDate);
  DisplaySelectedNote;  //kt //codex 8/17/26
end;

procedure TfrmNotes.popNoteMemoAddlSignClick(Sender: TObject);
begin
  inherited;
  mnuActIdentifyAddlSignersClick(Self);
end;

procedure TfrmNotes.ProcessNotifications;
var
  x: string;
  Saved: boolean;
  tmpNode: TTreeNode;
  AnObject: PDocTreeObject;
begin
  if EditingNoteActive then begin  //kt
    SaveCurrentNote(Saved);
    if not Saved then Exit;
  end;
  lblNotes.Caption := Notifications.Text;
  tvNotes.Caption := Notifications.Text;
  EditingIndex := -1;
  //kt //codex original -->   lstNotes.Enabled := True ;
  pnlRead.BringToFront ;
  //  show ALL unsigned/uncosigned for a patient, not just the alerted one
  //  what about cosignature?  How to get correct list?  ORB FOLLOWUP TYPE = OR alerts only
  x := Notifications.AlertData;
  if PieceAsIntDef(x, U, 1, 0) = 0 then begin //kt //codex 8/18/26
    InfoBox(TX_NO_ALERT, TX_CAP_NO_ALERT, MB_OK);
    Exit;
  end;
  uChanging := True;
  tvNotes.Items.BeginUpdate;
  ClearNoteRecords;
  KillDocTreeObjects(tvNotes);
  tvNotes.Items.Clear;
  AddNoteRecord(x);
  AnObject := MakeNoteTreeObject('ALERT^Alerted Note^^^^^^^^^^^%^0');
  tmpNode := tvNotes.Items.AddObjectFirst(tvNotes.Items.GetFirstNode, AnObject.NodeText, AnObject);
  TORTreeNode(tmpNode).StringData := 'ALERT^Alerted Note^^^^^^^^^^^%^0';
  tmpNode.ImageIndex := IMG_TOP_LEVEL;
  AnObject := MakeNoteTreeObject(x);
  tmpNode := tvNotes.Items.AddChildObjectFirst(tmpNode, AnObject.NodeText, AnObject);
  TORTreeNode(tmpNode).StringData := x;
  SetTreeNodeImagesAndFormatting(TORTreeNode(tmpNode), FCurrentContext, CT_NOTES);
  tvNotes.Selected := tmpNode;
  tvNotes.Items.EndUpdate;
  uChanging := False;
  tvNotesChange(Self, tvNotes.Selected);
  case Notifications.Followup of
    NF_NOTES_UNSIGNED_NOTE:   ;  //Automatically deleted by sig action!!!
  end;
  x := Piece(Notifications.RecordID, U, 2); //kt //codex 8/18/26
  if Copy(x, 1, 6) = 'TIUADD' then Notifications.Delete; //kt //codex 8/18/26
  if Copy(x, 1, 5) = 'TIUID' then Notifications.Delete; //kt //codex 8/18/26
  //uncheck all sort button
  //btnSortNone.Down := false;
  //btnSortDate.Down := false;
  //btnSortTitle.Down := false;
  //btnSortLocation.Down := false;
  //btnSortAuthor.Down := true;
  FCurrentContext.GroupBy := 'None';   //setting to author for alert notes
  //
end;

procedure TfrmNotes.SetViewContext(AContext: TTIUContext);
var
  Saved: boolean;
begin
  //kt if EditingIndex <> -1 then begin
  if EditingNoteActive then begin  //kt
    SaveCurrentNote(Saved);
    if not Saved then Exit;
  end;
  FCurrentContext := AContext;
  EditingIndex := -1;
  tvNotes.Enabled := True ;
  pnlRead.BringToFront ;
  btnSortNone.Down := true; //kt 3/7/14
  if FCurrentContext.Status <> '' then with uTIUContext do
    begin
      BeginDate      := FCurrentContext.BeginDate;
      EndDate        := FCurrentContext.EndDate;
      FMBeginDate    := FCurrentContext.FMBeginDate;
      FMEndDate      := FCurrentContext.FMEndDate;
      Status         := FCurrentContext.Status;
      Author         := FCurrentContext.Author;
      MaxDocs        := FCurrentContext.MaxDocs;
      ShowSubject    := FCurrentContext.ShowSubject;
      GroupBy        := FCurrentContext.GroupBy;
      SortBy         := FCurrentContext.SortBy;
      ListAscending  := FCurrentContext.ListAscending;
      TreeAscending  := FCurrentContext.TreeAscending;
      Keyword        := FCurrentContext.Keyword;
      SearchField    := FCurrentContext.SearchField;
      Filtered       := FCurrentContext.Filtered;
      Changed        := True;
      mnuViewClick(Self);
    end
  else
    begin
      ViewContext := NC_RECENT ;
      mnuViewClick(Self);
    end;
end;

procedure TfrmNotes.mnuViewSaveAsDefaultClick(Sender: TObject);
const
  TX_NO_MAX =  'You have not specified a maximum number of notes to be returned.' + CRLF +
               'If you save this preference, the result will be that ALL notes for every' + CRLF +
               'patient will be saved as your default view.' + CRLF + CRLF +
               'For patients with large numbers of notes, this could result in some lengthy' + CRLF +
               'delays in loading the list of notes.' + CRLF + CRLF +
               'Are you sure you mean to do this?';
  TX_REPLACE = 'Replace current defaults?';
begin
  inherited;
  if FCurrentContext.MaxDocs = 0 then
     if InfoBox(TX_NO_MAX,'Warning', MB_YESNO or MB_ICONWARNING) = IDNO then begin
         mnuViewClick(mnuViewCustom);
         Exit;
       end;
  if InfoBox(TX_REPLACE,'Confirmation', MB_YESNO or MB_ICONQUESTION) = IDYES then begin
      SaveCurrentTIUContext(FCurrentContext);
      FDefaultContext := FCurrentContext;
      //lblNotes.Caption := 'Default List';
    end;
end;

procedure TfrmNotes.mnuViewReturntoDefaultClick(Sender: TObject);
begin
  inherited;
  SetViewContext(FDefaultContext);
end;

procedure TfrmNotes.popNoteMemoTemplateClick(Sender: TObject);
begin
  inherited;
  EditTemplates(Self, TRUE, FEditCtrl.SelText);
end;

procedure TfrmNotes.popNoteListPopup(Sender: TObject);
begin
  inherited;
  N4.Visible                          := (popNoteList.PopupComponent is TORTreeView);
  popNoteListExpandAll.Visible        := N4.Visible;
  popNoteListExpandSelected.Visible   := N4.Visible;
  popNoteListCollapseAll.Visible      := N4.Visible;
  popNoteListCollapseSelected.Visible := N4.Visible;
  if tvNotes.Selected.Parent<>nil then begin
    mnuLooseDelete.Visible := ContainsText(tvNotes.Selected.Parent.Text,'Loose documents');
    mnuLooseDocToScanned.Visible := ContainsText(tvNotes.Selected.Parent.Text,'Loose documents');
    mnuLooseDocToTIUNote.Visible := ContainsText(tvNotes.Selected.Parent.Text,'Loose documents');
    mnuSetToLooseNote.Visible:= (ContainsText(tvNotes.Selected.Parent.Text,'All unsigned')or(ContainsText(tvNotes.Selected.Parent.Text,'Alert')and(ContainsText(tvNotes.Selected.Text,'Addendum')=False)));
    mnuSetToUnsignedNote.Visible := ContainsText(tvNotes.Selected.Parent.Text,'Loose notes');
    mnuViewThisScanInBrowser.Visible := (ContainsText(tvNotes.Selected.Parent.Text,'Loose documents') or ContainsText(tvNotes.Selected.Parent.Text,'Scanned records'));
  end else begin
    mnuLooseDelete.Visible := False;
    mnuLooseDocToScanned.Visible := False;
    mnuLooseDocToTIUNote.Visible := False;
    mnuViewThisScanInBrowser.Visible := False;
    mnuSetToLooseNote.Visible := False;
    mnuSetToUnsignedNote.Visible := False;
  end;
end;

procedure TfrmNotes.popNoteListExpandAllClick(Sender: TObject);
begin
  inherited;
  tvNotes.FullExpand;
end;

procedure TfrmNotes.popNoteListCollapseAllClick(Sender: TObject);
begin
  inherited;
  tvNotes.Selected := nil;
  memNote.Clear;
  HTMLViewer.Clear; //kt 9/11
  tvNotes.FullCollapse;
  tvNotes.Selected := tvNotes.TopItem;
end;

procedure TfrmNotes.popNoteListExpandSelectedClick(Sender: TObject);
begin
  inherited;
  if tvNotes.Selected = nil then exit;
  with tvNotes.Selected do if HasChildren then Expand(True);
end;

procedure TfrmNotes.popNoteListCollapseSelectedClick(Sender: TObject);
begin
  inherited;
  if tvNotes.Selected = nil then exit;
  with tvNotes.Selected do if HasChildren then Collapse(True);
end;

procedure TfrmNotes.mnuEditTemplatesClick(Sender: TObject);
begin
  inherited;
  EditTemplates(Self);
end;

procedure TfrmNotes.mnuHideTitleClick(Sender: TObject);
begin
  inherited;
  if btnHideTitle.Down = True then btnAddHideClick(Sender)
  else begin
    btnHideTitle.Down := True;
    btnHideTitleClick(Sender);
  end;
end;

procedure TfrmNotes.mnuNewTemplateClick(Sender: TObject);
begin
  inherited;
  EditTemplates(Self, TRUE);
end;

procedure TfrmNotes.mnuEditSharedTemplatesClick(Sender: TObject);
begin
  inherited;
  EditTemplates(Self, FALSE, '', TRUE);
end;

procedure TfrmNotes.mnuNewSharedTemplateClick(Sender: TObject);
begin
  inherited;
  EditTemplates(Self, TRUE, '', TRUE);
end;

procedure TfrmNotes.mnuOptionsClick(Sender: TObject);
begin
  inherited;
  mnuEditTemplates.Enabled := frmDrawers.CanEditTemplates;
  mnuNewTemplate.Enabled := frmDrawers.CanEditTemplates;
  mnuEditSharedTemplates.Enabled := frmDrawers.CanEditShared;
  mnuNewSharedTemplate.Enabled := frmDrawers.CanEditShared;
  mnuEditDialgFields.Enabled := CanEditTemplateFields;
end;

procedure TfrmNotes.mnuQuickSearchTemplatesClick(Sender: TObject);
begin
  inherited;
  frmDrawers.HandleLaunchTemplateQuickSearch(Sender);
end;

function TfrmNotes.EditingNoteSelected : boolean;
//kt added 4/23.  True if current note selected is also the note currently being edited.
begin
  Result := (SelectedNoteIndex = FEditingIndex);
end;

function TfrmNotes.EditingNoteActive : boolean;
//kt added 4/23.  True if there currently is a note begin edited, even if user doesn't currently have it selected.
begin
  Result := (FEditingIndex >= 0);
end;

procedure TfrmNotes.SelectCurrentEditNote;
//kt added 5/23
begin
  if not EditingNoteActive then exit;  //no note being edited to be selected.
  if EditingNoteSelected then exit; //already selected...
  SelectNoteByIEN(ActiveEditIEN);
end;

procedure TfrmNotes.SelectNoteByIEN(NoteIEN : int64);
//kt added 5/23
var  IEN : string;
     Node : TORTreeNode;
begin
  IEN := IntToStr(NoteIEN);
  if IEN = GetCurrentNoteIEN then exit;
  Node := tvNotes.FindPieceNode(IEN, U, nil); //kt //codex 9/8/26
  tvNotes.Selected := node;
  if assigned(tvNotes.Selected) then begin
    tvNotesChange(self, tvNotes.Selected);  //prevents view being left in blank state (nothing shown)
  end;
end;

function TfrmNotes.NonModalEncounterDialogActive(Warn : boolean = true) : boolean;
//kt 5/23/23
begin
  Result := (CallBackProcs.Count>0);
  if (Result= true) and Warn then begin
    MessageDlg('Please close Encounter dialog first', mtWarning, [mbOK],0);
  end;
end;

procedure TfrmNotes.SetEditingIndex(const Value: Integer);
begin
  FEditingIndex := Value;
  //kt //codex original --> if(FEditingIndex < 0) then
  if FEditingIndex < 0 then begin //kt //codex 12/20/26
    FEditableNoteTables := nil; //kt //codex 12/20/26
    KillReminderDialog(Self);
  end; //kt //codex 12/20/26
  if(assigned(frmReminderTree)) then
    frmReminderTree.EnableActions;
end;

function TfrmNotes.CanFinishReminder: boolean;
begin
  //kt if(EditingIndex < 0) then begin
  if not EditingNoteActive then begin  //kt
    Result := FALSE
  end else begin
    //kt Result := (lstNotes.ItemIndex = EditingIndex);
    Result := EditingNoteSelected;
  end;
end;

procedure TfrmNotes.FormDestroy(Sender: TObject);
begin
  //kt Note: The Images tab will delete all files in .\Cache, which
  //         might include HTMLfilename.  No harm if already deleted.
  FDocList.Free;
  FImageFlag.Free;
  KillDocTreeObjects(tvNotes);
  HtmlEditor.Free; //kt 6/7/09
  HtmlViewer.Free; //kt 6/7/09
  FNotesToHide.Free; //kt 5/12/14
  frmWinMessageLog.Free; //kt 8/16
  CallBackProcs.Free;  //kt 5/11/23
  inherited;
end;

function TfrmNotes.GetDrawers: TFrmDrawers;
begin
  Result := frmDrawers;
end;

procedure TfrmNotes.AssignRemForm;
begin
  //kt 9/11 ReminderDialog interaction has not yet been debugged with HTML formatted text.
  with RemForm do begin
    Form := Self;
    PCEObj := uPCEEdit;
    RightPanel := pnlRight;
    CanFinishProc := CanFinishReminder;
    DisplayPCEProc := DisplayPCE;
    Drawers := frmDrawers;
    NewNoteRE := memNewNote;
    NewNoteHTMLE := HTMLEditor;  //kt
    //original -->     NoteList := lstNotes;
    GetNoteIENProc := GetCurrentNoteIEN;
  end;
end;

procedure TfrmNotes.mnuEditDialgFieldsClick(Sender: TObject);
begin
  inherited;
  EditDialogFields;
end;

//===================  Added for sort/search enhancements ======================
//kt //codex original --> procedure TfrmNotes.LoadNotes;
procedure TfrmNotes.LoadNotes(PreferredNoteIEN: Int64; ActivateSelection: Boolean); //kt //codex 9/8/26
const
  INVALID_ID = -1;
  INFO_ID = 1;
var
  tmpList: TStringList;
  ANode: TORTreeNode;
  x,xx,noteId: integer;   // Text Search CQ: HDS00002856
  Dest: TStrings;  // Text Search CQ: HDS00002856
  KeepFlag: Boolean;  // Text Search CQ: HDS00002856
  NoteCount, NoteMatches: integer;  // Text Search CQ: HDS00002856
  HiddenCount: integer;      //tmg 5/20/19
begin
  tmpList := TStringList.Create;
  try
    FLoadingNotes := True;  //ELH  6/9/26
    //kt //codex original --> btnSignDocument.Visible := False; //kt //codex 11/19/26

    HiddenCount := 0;
    FDocList.Clear;
    uChanging := True;
    RedrawSuspend(memNote.Handle);
    tvNotes.Items.BeginUpdate;
    ClearNoteRecords;
    KillDocTreeObjects(tvNotes);
    tvNotes.Items.Clear;
    tvNotes.Items.EndUpdate;
    memNote.Clear;
    HTMLViewer.Clear;                 //kt 9/11
    memNote.Invalidate;
    lblTitle.Caption := '';
    with FCurrentContext do begin
      if Status <> IntToStr(NC_UNSIGNED) then begin
        ListNotesForTree(tmpList, NC_UNSIGNED, 0, 0, 0, 0, TreeAscending);
        FilterTitlesForHidden(tmpList,HiddenCount); //kt added
        if tmpList.Count > 0 then begin
          CreateListItemsforDocumentTree(FDocList, tmpList, NC_UNSIGNED, GroupBy, TreeAscending, CT_NOTES);
          UpdateTreeView(FDocList, tvNotes);
        end;
        tmpList.Clear;
        FDocList.Clear;
      end;
      if Status <> IntToStr(NC_UNCOSIGNED) then begin
        ListNotesForTree(tmpList, NC_UNCOSIGNED, 0, 0, 0, 0, TreeAscending);
        FilterTitlesForHidden(tmpList,HiddenCount); //kt added
        if tmpList.Count > 0 then begin
          CreateListItemsforDocumentTree(FDocList, tmpList, NC_UNCOSIGNED, GroupBy, TreeAscending, CT_NOTES);
          UpdateTreeView(FDocList, tvNotes);
        end;
        tmpList.Clear;
        FDocList.Clear;
      end;
      //TMG added this section  4/9/18
      if Status <> IntToStr(NC_OTHER_UNSIGNED) then begin
        ListNotesForTree(tmpList, NC_OTHER_UNSIGNED, 0, 0, 0, 0, TreeAscending);
        FilterTitlesForHidden(tmpList,HiddenCount); //kt added
        if tmpList.Count > 0 then begin
          CreateListItemsforDocumentTree(FDocList, tmpList, NC_OTHER_UNSIGNED, GroupBy, TreeAscending, CT_NOTES);
          UpdateTreeView(FDocList, tvNotes);
        end;
        tmpList.Clear;
        FDocList.Clear;
      end;

      //if Status <> IntToStr(NC_OTHER_UNSIGNED) then begin
      ListNotesForTree(tmpList, NC_SCANNED_RECORDS, 0, 0, 0, 0, TreeAscending);
      if tmpList.Count > 0 then begin
        CreateListItemsforDocumentTree(FDocList, tmpList, NC_SCANNED_RECORDS, GroupBy, TreeAscending, CT_NOTES);
        UpdateTreeView(FDocList, tvNotes);
      end;
      tmpList.Clear;
      FDocList.Clear;

      //kt added section 9/8/20
      ListNotesForTree(tmpList, NC_SCANNED_LOOSE_DOCS, 0, 0, 0, 0, TreeAscending);
      if tmpList.Count > 0 then begin
        CreateListItemsforDocumentTree(FDocList, tmpList, NC_SCANNED_LOOSE_DOCS, GroupBy, TreeAscending, CT_NOTES);
        UpdateTreeView(FDocList, tvNotes);
      end;
      tmpList.Clear;
      FDocList.Clear;
      //TMG end addition  4/9/18

      //TMG added section 7/17/23
      ListNotesForTree(tmpList, NC_LOOSE_DOCS, 0, 0, 0, 0, TreeAscending);
      if tmpList.Count > 0 then begin
        CreateListItemsforDocumentTree(FDocList, tmpList, NC_LOOSE_DOCS, GroupBy, TreeAscending, CT_NOTES);
        UpdateTreeView(FDocList, tvNotes);
      end;
      tmpList.Clear;
      FDocList.Clear;
      //end 7/17/23 addition

      ListNotesForTree(tmpList, StrToIntDef(Status, 0), FMBeginDate, FMEndDate, Author, MaxDocs, TreeAscending);
      FilterTitlesForHidden(tmpList,HiddenCount); //kt added
      if btnAdminDocs.Down then FilterTitlesForAdmin(tmpList,HiddenCount); //elh added 1/24/17
      CreateListItemsforDocumentTree(FDocList, tmpList, StrToIntDef(Status, 0), GroupBy, TreeAscending, CT_NOTES);
      //if GroupBy = 'D' then begin
      //  CreateListItemsforDocumentTree(FDocList, tmpList, StrToIntDef(Status, 0), 'C', TreeAscending, CT_NOTES);
      //end;
      // Text Search CQ: HDS00002856 ---------------------------------------
      if FCurrentContext.SearchString<>''  then begin  // Text Search CQ: HDS00002856
        NoteMatches := 0;
        Dest:=TStringList.Create;
        NoteCount:=FDocList.Count-1;
        if FDocList.Count>0 then begin
          for x := FDocList.Count-1 downto 1 do begin;  // Don't do 0, because it's informational
            KeepFlag:=False;
            lblNotes.Caption:='Scanning '+IntToStr(NoteCount-x+1)+' of '+IntToStr(NoteCount)+', '+IntToStr(NoteMatches);
            if NoteMatches=1 then lblNotes.Caption:=lblNotes.Caption+' match' else
                                  lblNotes.Caption:=lblNotes.Caption+' matches';
            frmSearchStop.lblSearchStatus.Caption := lblNotes.Caption;
            frmSearchStop.lblSearchStatus.Repaint;
            lblNotes.Repaint;
            // Free up some ticks so they can click the "Stop" button
            application.processmessages;
            application.processmessages;
            application.processmessages;
            if SearchTextStopFlag = False then begin
              noteId := PieceAsIntDef(FDocList.Strings[x], '^', 1, -1); //kt //codex 8/18/26
              if (noteId = INVALID_ID) or (noteId = INFO_ID) then
                Continue;
              //kt //codex original --> CallV('TIU GET RECORD TEXT', [IntToStr(noteId)]); //kt //codex 8/18/26
              //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
              tCallV(Dest, 'TIU GET RECORD TEXT', [IntToStr(noteId)]); //kt //codex 11/28/26
              if Dest.Count > 0 then begin
                for xx := 0 to Dest.Count-1 do begin
                  //Dest.Strings[xx] := StringReplace(Dest.Strings[xx],'#13',' ',[rfReplaceAll, rfIgnoreCase]);
                  if Pos(Uppercase(FCurrentContext.SearchString),Uppercase(Dest.Strings[xx]))>0 then
                    keepflag:=true;
                end;
              end;
              if KeepFlag=False then begin;
                if FDocList.Count >= x then
                  FDocList.Delete(x);
                if (tmpList.Count >= x) and (x > 0) then
                  tmpList.Delete(x-1);
              end else begin
                Inc(NoteMatches);
              end;
            end;
          end;
        end;
        Dest.Free;
      end else
          //Reset the caption
          lblNotes.Caption := SetNoteTreeLabel(FCurrentContext);
      NoteTotal := sCallV('ORCNOTE GET TOTAL', [Patient.DFN]);
      if HiddenCount>0 then lblNotes.Caption := lblNotes.Caption + ' ('+inttostr(HiddenCount)+' Docs Hidden)';     //5/20/19
      lblNotes.Caption := lblNotes.Caption + ' (Total: ' + NoteTotal + ')';
      // Text Search CQ: HDS00002856 ---------------------------------------
      UpdateTreeView(FDocList, tvNotes);



    end;
    with tvNotes do begin
      uChanging := True;
      tvNotes.Items.BeginUpdate;
      RemoveParentsWithNoChildren(tvNotes, FCurrentContext);  // moved here in v15.9 (RV)
      //kt //codex original -->       NoteDataModelChanged; //kt //codex 8/14/26
      if PreferredNoteIEN > 0 then //kt //codex 9/8/26
        SelectTreeNodeByID(IntToStr(PreferredNoteIEN)) //kt //codex 9/8/26
      else if FLastNoteID <> '' then //kt //codex 9/8/26
      //kt //codex original --> if FLastNoteID <> '' then
        SelectTreeNodeByID(FLastNoteID);  //kt //codex 8/17/26
      //kt //codex original --> if Selected = nil then begin
      if (Selected = nil) and (PreferredNoteIEN <= 0) then begin //kt //codex 9/8/26
        if (FCurrentContext.GroupBy <> '') or (FCurrentContext.Filtered) then begin
          ANode := TORTreeNode(Items.GetFirstNode);
          while ANode <> nil do begin
            ANode.Expand(False);
            ANode := TORTreeNode(ANode.GetNextSibling);
          end;
          Selected := GetFirstSelectableNoteNode(Items.GetFirstNode); //kt //codex 8/14/26
        end else begin
          ANode := tvNotes.FindPieceNode(FCurrentContext.Status, 1, U, nil);
          if ANode <> nil then ANode.Expand(False);
          ANode := tvNotes.FindPieceNode(IntToStr(NC_UNSIGNED), 1, U, nil);
          if ANode = nil then
            ANode := tvNotes.FindPieceNode(IntToStr(NC_UNCOSIGNED), 1, U, nil);
          if ANode = nil then
            ANode := tvNotes.FindPieceNode(FCurrentContext.Status, 1, U, nil);
          if ANode <> nil then begin
            Selected := GetFirstSelectableNoteNode(ANode); //kt //codex 8/14/26
            if Selected = nil then //kt //codex 8/14/26
              Selected := ANode; //kt //codex 8/14/26
          end;
        end;
      end;
      memNote.Clear;
      HTMLViewer.Clear; //kt 9/11
      if FCurrentContext.SortBy <> '' then
        ColumnToSort := Pos(FCurrentContext.SortBy, 'RDSAL') - 1;
      //RemoveParentsWithNoChildren(tvNotes, FCurrentContext);  // moved FROM here in v15.9 (RV)
      tvNotes.Items.EndUpdate;
      if (PreferredNoteIEN > 0) and (Selected = nil) then begin //kt //codex 9/8/26
        SetSelectedNoteIndex(-1); //kt //codex 9/8/26
        SetDisplayToHTMLvsText([vmView, vmText], nil, VIEW_ACTIVATE_ONLY); //kt //codex 9/8/26
        lblTitle.Caption := 'Note ' + IntToStr(PreferredNoteIEN) + ' is not in the current view.'; //kt //codex 9/8/26
      end; //kt //codex 9/8/26
      //kt //codex original --> SendMessage(tvNotes.Handle, WM_VSCROLL, SB_TOP, 0);
      if (PreferredNoteIEN > 0) and Assigned(Selected) then //kt //codex 9/8/26
        Selected.MakeVisible //kt //codex 9/8/26
      else SendMessage(tvNotes.Handle, WM_VSCROLL, SB_TOP, 0); //kt //codex 9/8/26
      uChanging := False; //kt //codex 9/8/26
      //kt //codex original --> ActivateSelectedTreeNode;
      if ActivateSelection then ActivateSelectedTreeNode; //kt //codex 9/8/26
    end;
  finally
    if (vmHTML in FViewMode) then begin   //kt 9/11
      RedrawActivate(HtmlViewer.Handle);  //kt 9/11
    end else begin                        //kt 9/11
      RedrawActivate(memNote.Handle);
    end;                                  //kt 9/11
    tmpList.Free;
    frmNotesLoading.free;
    frmNotesLoading := nil;
    FLoadingNotes := False;  //ELH  6/9/26
    uChanging := False; //kt //codex 9/8/26
  end;
end;

procedure TfrmNotes.UpdateTreeView(DocList: TStringList; Tree: TORTreeView);
var UnsignedDocsNode : TORTreeNode; //kt 5/15
    WasChanging: Boolean; //kt //codex 9/8/26
begin
  WasChanging := uChanging; //kt //codex 9/8/26
  try //kt //codex 9/8/26
  with Tree do begin
    uChanging := True;
    Items.BeginUpdate;
    if Assigned(FNoteData) then  //kt //codex 8/17/26
      FNoteData.AppendFromSL(DocList);  //kt //codex 8/17/26
    if frmNotes.frmNotesLoading<>nil then begin
       frmNotes.frmNotesLoading.ProgressBar1.Max := NoteCount * 2;  //kt //codex 8/18/26
       frmNotes.frmNotesLoading.ProgressBar1.Position := 0;
    end;
    BuildDocumentTree(DocList, '0', Tree, nil, FCurrentContext, CT_NOTES);
    Items.EndUpdate;
    UnsignedDocsNode := Tree.FindPieceNode(IntToStr(NC_UNSIGNED), U);  //kt 5/15 added
    if assigned(UnsignedDocsNode) then UnsignedDocsNode.Expand(true); //kt 5/15 added to expand Unsigned Notes node
    //kt //codex original --> uChanging := False;
  end;
  finally //kt //codex 9/8/26
    uChanging := WasChanging; //kt //codex 9/8/26
  end; //kt //codex 9/8/26
end;  //kt //codex 8/17/26

function TfrmNotes.NoteRecordAt(AnIndex: Integer): string;
begin
  Result := '';
  if not Assigned(FNoteData) then Exit;
  Result := FNoteData.Items[AnIndex];
end;

function TfrmNotes.NoteCount: Integer;  //kt //codex 8/18/26
begin
  Result := 0;  //kt //codex 8/18/26
  if not Assigned(FNoteData) then Exit;  //kt //codex 8/18/26
  Result := FNoteData.Count;  //kt //codex 8/18/26
end;  //kt //codex 8/18/26

function TfrmNotes.NoteIDAt(AnIndex: Integer): string;
begin
  Result := Piece(NoteRecordAt(AnIndex), U, 1);
end;

function TfrmNotes.NoteIENAt(AnIndex: Integer): Int64;
begin
  Result := -1;
  if not Assigned(FNoteData) then Exit;
  Result := FNoteData.GetIEN(AnIndex);
end;

function TfrmNotes.NoteIndexOfIEN(AnIEN: Int64): Integer;  //kt //codex 8/17/26
begin
  Result := -1;  //kt //codex 8/17/26
  if not Assigned(FNoteData) then Exit;  //kt //codex 8/17/26
  Result := FNoteData.IndexOfIEN(AnIEN);  //kt //codex 8/17/26
end;  //kt //codex 8/17/26

procedure TfrmNotes.UpdateNoteRecordAt(AnIndex: Integer; const Value: string);
begin
  if not Assigned(FNoteData) then Exit;  //kt //codex 8/17/26
  if (AnIndex < 0) or (AnIndex >= FNoteData.Count) then Exit;  //kt //codex 8/17/26
  FNoteData.Items[AnIndex] := Value;  //kt //codex 8/17/26
end;

procedure TfrmNotes.ClearNoteRecords;
begin
  if not Assigned(FNoteData) then Exit;  //kt //codex 8/17/26
  FNoteData.Clear;  //kt //codex 8/17/26
end;

procedure TfrmNotes.AddNoteRecord(const Value: string);
begin
  if not Assigned(FNoteData) then Exit;  //kt //codex 8/17/26
  FNoteData.Add(Value);  //kt //codex 8/17/26
end;

procedure TfrmNotes.InsertNoteRecord(AnIndex: Integer; const Value: string);
begin
  if not Assigned(FNoteData) then Exit;  //kt //codex 8/17/26
  FNoteData.Insert(AnIndex, Value);  //kt //codex 8/17/26
end;

procedure TfrmNotes.SetSelectedNoteIndex(AnIndex: Integer);
begin
  if Assigned(FNoteData) then
    FNoteData.SelectedIndex := AnIndex;  //kt //codex 8/17/26
end;

function TfrmNotes.SelectedNoteIndex: Integer;
begin
  Result := -1;
  if not Assigned(FNoteData) then Exit;
  Result := FNoteData.SelectedIndex;
end;

function TfrmNotes.SelectedNoteRecord: string;
begin
  Result := NoteRecordAt(SelectedNoteIndex);
end;

function TfrmNotes.SelectedNoteID: string;
begin
  Result := NoteIDAt(SelectedNoteIndex);
end;

function TfrmNotes.SelectedNoteIEN: Int64;
begin
  Result := NoteIENAt(SelectedNoteIndex);
end;

function TfrmNotes.SelectNoteIDViaModel(const NoteID: string): Integer;
var
  NoteIEN: Int64;
begin
  Result := -1; //kt //codex 8/14/26
  if not Assigned(FNoteData) then Exit; //kt //codex 8/14/26
  NoteIEN := StrToInt64Def(NoteID, -1); //kt //codex 8/14/26
  if NoteIEN < 0 then Exit; //kt //codex 8/14/26
  Result := FNoteData.SelectByID(NoteIEN); //kt //codex 8/14/26
  SetSelectedNoteIndex(Result); //kt //codex 8/15/26
end;

function TfrmNotes.SelectAndDisplayNoteByID(const NoteID: string): Boolean;  //kt //codex 8/17/26
begin
  Result := (SelectNoteIDViaModel(NoteID) <> -1);  //kt //codex 8/17/26
  if Result then  //kt //codex 8/17/26
    DisplaySelectedNote;  //kt //codex 8/17/26
end;  //kt //codex 8/17/26

function TfrmNotes.SelectTreeNodeByID(const NoteID: string; ExpandSelection: Boolean = False): TORTreeNode;  //kt //codex 8/17/26
begin
  Result := nil;  //kt //codex 8/17/26
  if Trim(NoteID) = '' then Exit;  //kt //codex 8/17/26
  //kt //codex original --> Result := tvNotes.FindPieceNode(NoteID, U, tvNotes.Items.GetFirstNode);
  Result := tvNotes.FindPieceNode(NoteID, 1, U, nil); //kt //codex 9/8/26
  tvNotes.Selected := Result;  //kt //codex 8/17/26
  if ExpandSelection and Assigned(tvNotes.Selected) then  //kt //codex 8/17/26
    tvNotes.Selected.Expand(False);  //kt //codex 8/17/26
end;  //kt //codex 8/17/26

function TfrmNotes.SelectAndActivateTreeNodeByID(const NoteID: string; ExpandSelection: Boolean = False): Boolean;  //kt //codex 8/17/26
begin
  Result := Assigned(SelectTreeNodeByID(NoteID, ExpandSelection));  //kt //codex 8/17/26
  if Result then  //kt //codex 8/17/26
    ActivateSelectedTreeNode;  //kt //codex 8/17/26
end;  //kt //codex 8/17/26

procedure TfrmNotes.ActivateSelectedTreeNode;  //kt //codex 8/17/26
begin
  if tvNotes.Selected <> nil then  //kt //codex 8/17/26
    tvNotesChange(Self, tvNotes.Selected);  //kt //codex 8/17/26
end;  //kt //codex 8/17/26

function TfrmNotes.ChildDepth(AParent, Node : TORTreeNode) : Integer;
//kt added function.
//Result: 0 if not a child, 1 if node is child, 2 if grandchild etc.
var AChild : TORTreeNode;
    Count : integer;
begin
  Result := 0;
  if not assigned(AParent) or not assigned(Node) then exit;
  AChild := Node;
  Count := 0;
  while Assigned(AChild.Parent) do begin
    AChild := AChild.Parent;
    inc(Count);
    if AChild.StringData = AParent.StringData then begin
      Result := Count;
      break;
    end;
  end;
end;

function TfrmNotes.IsNonSelectableGroupNode(Node: TTreeNode): Boolean;
var
  DocHasChildren: string; //kt //codex 8/30/26
begin
  Result := False; //kt //codex 8/30/26
  if not Assigned(Node) then Exit; //kt //codex 8/30/26
  DocHasChildren := Piece(TORTreeNode(Node).StringData, U, 13); //kt //codex 8/30/26
  if (DocHasChildren <> '') and (DocHasChildren[1] = '*') then DocHasChildren := Copy(DocHasChildren, 2, 5); //kt //codex 8/30/26
  Result := (DocHasChildren <> '') and (DocHasChildren[1] = '%'); //kt //codex 8/30/26
end;

function TfrmNotes.GetFirstSelectableNoteNode(StartNode: TTreeNode): TORTreeNode;
var
  ChildNode: TTreeNode;
  NodeID: string;
begin
  Result := nil; //kt //codex 8/14/26
  if StartNode = nil then Exit; //kt //codex 8/14/26
  if not IsNonSelectableGroupNode(StartNode) then begin //kt //codex 8/14/26
    NodeID := Piece(TORTreeNode(StartNode).StringData, U, 1); //kt //codex 8/14/26
    if (Pos('PDF', NodeID) > 0) or (PieceAsIntDef(TORTreeNode(StartNode).StringData, U, 1, 0) > 0) then begin //kt //codex 8/18/26
      Result := TORTreeNode(StartNode); //kt //codex 8/14/26
      Exit; //kt //codex 8/14/26
    end;
  end;
  ChildNode := StartNode.GetFirstChild; //kt //codex 8/14/26
  while ChildNode <> nil do begin //kt //codex 8/14/26
    Result := GetFirstSelectableNoteNode(ChildNode); //kt //codex 8/14/26
    if Result <> nil then Exit; //kt //codex 8/14/26
    ChildNode := ChildNode.GetNextSibling; //kt //codex 8/14/26
  end;
end;

procedure TfrmNotes.chkHideAdminClick(Sender: TObject);
begin
  inherited;
   LoadNotes;
end;

//kt //codex original --> function TfrmNotes.IsChildOfUnsigned(Node : TORTreeNode; UnsignedDocsNode: TORTreeNode = nil) : boolean;
//kt //codex original --> //kt added 5/15
//kt //codex original --> var DescendentDepth: integer;
//kt //codex original --> begin
//kt //codex original -->   Result := false;
//kt //codex original -->   if not assigned(Node) then exit;
//kt //codex original -->   if not assigned(UnsignedDocsNode) then begin
//kt //codex original -->     UnsignedDocsNode := tvNotes.FindPieceNode(IntToStr(NC_UNSIGNED), U);
//kt //codex original -->     if not assigned(UnsignedDocsNode) then exit;
//kt //codex original -->   end;
//kt //codex original -->   DescendentDepth := ChildDepth(UnsignedDocsNode, Node);
//kt //codex original -->   Result := (DescendentDepth > 0);
//kt //codex original --> end;
//kt //codex original -->
//kt //codex original --> function TfrmNotes.IsChildOfUnsigned(IEN: int64; UnsignedDocsNode: TORTreeNode = nil) : boolean;
//kt //codex original --> //kt added 5/15
//kt //codex original --> var Node: TORTreeNode;
//kt //codex original --> begin
//kt //codex original -->   Result := false;
//kt //codex original -->   if not assigned(UnsignedDocsNode) then begin
//kt //codex original -->     UnsignedDocsNode := tvNotes.FindPieceNode(IntToStr(NC_UNSIGNED), U);
//kt //codex original -->     if not assigned(UnsignedDocsNode) then exit;
//kt //codex original -->   end;
//kt //codex original -->   Node := tvNotes.FindPieceNode(IntToStr(IEN), U, UnsignedDocsNode);
//kt //codex original -->   Result := IsChildOfUnsigned(Node, UnsignedDocsNode);
//kt //codex original --> end;

//kt //codex original --> function TfrmNotes.HasComponents(Node : TORTreeNode) : boolean;
//kt //codex original --> //kt added 5/15/15
//kt //codex original --> begin
//kt //codex original -->   Result := False;
//kt //codex original --> end;
//kt //codex original -->
//kt //codex original --> function TfrmNotes.HasComponents(IEN : int64) : boolean;
//kt //codex original --> //kt added 5/15/15
//kt //codex original --> begin
//kt //codex original -->   Result  := False;
//kt //codex original --> end;

procedure TfrmNotes.tvNotesChange(Sender: TObject; Node: TTreeNode);
var
  x:                        string;
  WhyNot:                   string;
  Mode :                    TViewModeSet;  //kt 9/11
  AutoEditPlanned :         boolean;       //kt 5/15
  UnsignedDocsNode:         TORTreeNode;   //kt 5/15
  DescendentDepth:          Integer;       //kt 5/15
  //kt //codex original --> TargetNode: TORTreeNode;
begin
  SetActiveTIUIENGetterForImages(GetCurrentNoteID);
  if uChanging then Exit;
  //kt //codex original --> btnSignDocument.Visible := False; //kt //codex 11/19/26
  //kt //codex original --> if Assigned(Node) and not IsNonSelectableGroupNode(Node) then begin //kt //codex 11/19/26
  //kt //codex original --> //kt //codex original --> UnsignedDocsNode := tvNotes.FindPieceNode(IntToStr(NC_UNSIGNED), U); //kt //codex 11/19/26
  //kt //codex original --> UnsignedDocsNode := tvNotes.FindPieceNode(IntToStr(NC_UNSIGNED), 1, U, nil); //kt //codex 11/19/26
  //kt //codex original --> btnSignDocument.Visible := (PieceAsIntDef(TORTreeNode(Node).StringData, U, 1, 0) > 0) and //kt //codex 11/19/26
  //kt //codex original --> (ChildDepth(UnsignedDocsNode, TORTreeNode(Node)) > 0); //kt //codex 11/19/26
  //kt //codex original --> if Assigned(Node.Parent) then begin //kt //codex 11/19/26
  //kt //codex original --> if (Piece(TORTreeNode(Node.Parent).StringData, U, 1) = 'ALERT') and //kt //codex 11/19/26
  //kt //codex original --> (PieceAsIntDef(TORTreeNode(Node).StringData, U, 1, 0) > 0) then begin //kt //codex 11/19/26
  //kt //codex original --> btnSignDocument.Visible := True; //kt //codex 11/19/26
  //kt //codex original --> end; //kt //codex 11/19/26
  //kt //codex original --> end; //kt //codex 11/19/26
  //kt //codex original --> end; //kt //codex 11/19/26
  //This gives the change a chance to occur when keyboarding, so that WindowEyes
  //doesn't use the old value.
  //kt begin mod block 5/15/15-------
  if (SelectedNoteIndex <> -1) and EditingNoteSelected then begin
    DoAutoSave(0); // 5/15
  end;
  btnZoomNormalClick(Sender);  //kt 6/14
  TVChangePending := true;  //May be used in DoubleClick event handler, as below
  Application.ProcessMessages;  // <--If user Double-Clicked, then handler will be called here.
  TVChangePending := false;
  UnsignedDocsNode := tvNotes.FindPieceNode(IntToStr(NC_UNSIGNED), U);
  DescendentDepth := ChildDepth(UnsignedDocsNode, TORTreeNode(tvNotes.Selected));
  AutoEditPlanned := TVDblClickPending or  //-- sometimes DblClick event gets called first.
                     (DescendentDepth > 1);
  TVDblClickPending := false;
  if AutoEditPlanned then begin
    TVNotesChangeForEdit(Node);  //this skips unneeded intermediary steps.
    Exit;
  end;
  if IsNonSelectableGroupNode(Node) then begin //kt //codex 8/14/26
    //kt //codex original --> TargetNode := GetFirstSelectableNoteNode(Node);
    //kt //codex original --> if Assigned(TargetNode) and (tvNotes.Selected <> TargetNode) then begin
    //kt //codex original -->   tvNotes.Selected := TargetNode;
    //kt //codex original -->   Exit;
    //kt //codex original --> end;
    Exit; //kt //codex 8/30/26
  end;
  //kt end mod block -------
  with tvNotes do begin
    Application.ProcessMessages;
    with tvNotes do begin
      memNote.Clear;
      HTMLViewer.Clear; //kt 9/11
      if Selected = nil then Exit;
      if uIDNotesActive then begin
        mnuActDetachFromIDParent.Enabled := (Selected.ImageIndex in [IMG_ID_CHILD, IMG_ID_CHILD_ADD]);
        popNoteListDetachFromIDParent.Enabled := mnuActDetachFromIDParent.Enabled;
        if (Selected.ImageIndex in [IMG_SINGLE, IMG_PARENT, IMG_ID_CHILD, IMG_ID_CHILD_ADD]) then
          mnuActAttachtoIDParent.Enabled := CanBeAttached(DocTreeData(Selected)^.DocID, WhyNot)
        else
          mnuActAttachtoIDParent.Enabled := False;
        popNoteListAttachtoIDParent.Enabled := mnuActAttachtoIDParent.Enabled;
        if (Selected.ImageIndex in [IMG_SINGLE, IMG_PARENT,
                                    IMG_IDNOTE_OPEN, IMG_IDNOTE_SHUT,
                                    IMG_IDPAR_ADDENDA_OPEN, IMG_IDPAR_ADDENDA_SHUT]) then
          mnuActAddIDEntry.Enabled := CanReceiveAttachment(DocTreeData(Selected)^.DocID, WhyNot)
        else
          mnuActAddIDEntry.Enabled := False;
        popNoteListAddIDEntry.Enabled := mnuActAddIDEntry.Enabled
      end;
      RedrawSuspend(memNote.Handle);
      //kt 4/3/16 Below caused view to not recover despite reversal later sometimes.
      //kt  RedrawSuspend(HTMLViewer.Handle); //kt 9/11
      popNoteListExpandSelected.Enabled := Selected.HasChildren;
      popNoteListCollapseSelected.Enabled := Selected.HasChildren;
      x := TORTreeNode(Selected).StringData;
      if pos('PDF',Piece(x, U, 1))>0 then begin
        memNote.Clear;
        HTMLViewer.Clear; //kt 9/11
        HTMLViewer.HTMLText := '<embed src="http://192.168.3.99:9080'+Piece(x, U, 18)+'" width="800px" height="1200px" />';
        Mode := [vmView] + [vmHTML_MODE[vmHTML in FViewMode]];
        SetDisplayToHTMLvsText(Mode,nil,VIEW_ACTIVATE_ONLY);
      end else if PieceAsIntDef(x, U, 1, 0) > 0 then begin //kt //codex 8/18/26
        memNote.Clear;
        HTMLViewer.Clear; //kt 9/11
        SelectAndDisplayNoteByID(Piece(x, U, 1)); //kt //codex 8/17/26
      end;
      if (vmHTML in FViewMode) then begin                        //kt 9/11
        SendMessage(HTMLViewer.Handle, WM_VSCROLL, SB_TOP, 0);   //kt 9/11
      end else begin                                             //kt 9/11
        SendMessage(memNote.Handle, WM_VSCROLL, SB_TOP, 0);
      end;                                                       //kt 9/11
      SendMessage(tvNotes.Handle, WM_HSCROLL, SB_THUMBTRACK, 0);
      if (vmHTML in FViewMode) then begin           //kt 9/11
        RedrawActivate(HtmlViewer.Handle);          //kt 9/11
      end else begin                                //kt 9/11
        RedrawActivate(memNote.Handle);
      end;                                          //kt 9/11
    end;
  end;
  FetchedFileName := '';
  if PrefetchTOC=True then begin
    FetchedFileName := PreFetchThisTOC();
  end;
  if (AutoOpenTOC=True)and(not assigned(frmNoteTOC)) then begin
    btnOpenTOCClick(Sender);
  end;
end;

procedure TfrmNotes.TVNotesChangeForEdit(Node : TTreeNode);
//kt added 5/15
//Note: This is a stripped-down copy from tvNotesChange and lstNotesClick,
//   with goal of getting rid of slow and flickering changes when trying
//   to directly edit.  Before, there were multiple state changes and
//   intermediate steps that were not needed.
var IEN, data, x: string;
begin
  if tvNotes.Selected = nil then Exit;
  data := TORTreeNode(tvNotes.Selected).StringData;
  IEN := Piece(data, U, 1);
  if PieceAsIntDef(data, U, 1, 0) <= 0 then exit; //kt //codex 8/18/26
  if not SelectAndDisplayNoteByID(IEN) then Exit; //kt //codex 8/17/26
  UpdateReminderFinish;
  //original -->   x := 'TIU^' + lstNotes.ItemID;
  x := 'TIU^' + SelectedNoteID;
  SetPiece(x, U, 10, Piece(data, U, 11));
  NotifyOtherApps(NAE_REPORT, x);

  AutoEditCurrent;
end;

procedure TfrmNotes.tvNotesCollapsed(Sender: TObject; Node: TTreeNode);
begin
  with Node do
    begin
      if (ImageIndex in [IMG_GROUP_OPEN, IMG_IDNOTE_OPEN, IMG_IDPAR_ADDENDA_OPEN]) then
        ImageIndex := ImageIndex - 1;
      if (SelectedIndex in [IMG_GROUP_OPEN, IMG_IDNOTE_OPEN, IMG_IDPAR_ADDENDA_OPEN]) then
        SelectedIndex := SelectedIndex - 1;
    end;
end;

procedure TfrmNotes.tvNotesCustomDrawItem(Sender: TCustomTreeView; Node: TTreeNode; State: TCustomDrawState; var DefaultDraw: Boolean);
//kt added 6/15
  function LeftMatch(SubStr, Str : string) : boolean;
  begin
    Result := (Pos(SubStr, Str) = 1) and (Length (SubStr) <= Length(Str));
  end;

var s, ThisIEN, SelectedIEN, ParentTitle, NodeData, NodeTitle, NodeColorName : string; //kt //codex 8/18/26
begin
  inherited;
  if not assigned(Node) then exit;
  NodeData := TORTreeNode(Node).StringData; //kt //codex 8/18/26
  if assigned(Node.Parent) then begin
    s := TORTreeNode(Node.Parent).StringData;
    ParentTitle := piece(s, '^',2);
    if (ParentTitle= 'Note being edited')   //kt changes 11/13/16
    or (ParentTitle = 'New Note in Progress')
    or (ParentTitle = 'All unsigned notes') then begin
      tvNotes.Canvas.Brush.Color := clSkyBlue;
      exit;
    end;
    //ELH added to highlight office notes
    if PieceEquals(NodeData, '^', 16, '1') then begin //kt //codex 8/18/26
      tvNotes.Canvas.Brush.Color := clTMGHighlight;  //server side set
    end;
    //ELH added to highlight other colors
    NodeColorName := Piece(NodeData, '^', 17); //kt //codex 8/18/26
    if NodeColorName<>'' then begin
      clTMGHospitalColor := TColor(StringToColor(NodeColorName));//TColor(StringToColor(uTMGOptions.ReadString(piece(TORTreeNode(Node).StringData,'^',17),'$4E9CFF')));
      tvNotes.Canvas.Brush.Color := clTMGHospitalColor;  //server side set
    end;
  end;
  if not assigned(tvNotes.Selected) then exit;
  NodeTitle := Piece(NodeData, '^', 2); //kt //codex 8/18/26
  if pos('Loose documents (', NodeTitle)>0 then begin
    tvNotes.Canvas.Brush.Color := clWebRed;  //server side set
  end;
  if pos('Loose notes (', NodeTitle)>0 then begin
    tvNotes.Canvas.Brush.Color := clWebRed;  //server side set
  end;
  SelectedIEN := piece(TORTreeNode(tvNotes.Selected).StringData, '^', 1);
  ThisIEN := piece(NodeData, '^', 1);
  if (ThisIEN = SelectedIEN) and (ThisIEN <> '') then begin
    tvNotes.Canvas.Brush.Color := clHighlight;
    tvNotes.Canvas.Font.Color := clMenuText;
  end;
end;

procedure TfrmNotes.tvNotesExpanded(Sender: TObject; Node: TTreeNode);

  function SortByTitle(Node1, Node2: TTreeNode; Data: Longint): Integer; stdcall;
  begin
    { Within an ID parent node, sorts in ascending order by title
    BUT - addenda to parent document are always at the top of the sort, in date order}
    if (Copy(DocTreeData(Node1)^.DocTitle, 1, 8) = 'Addendum') and
       (Copy(DocTreeData(Node2)^.DocTitle, 1, 8) = 'Addendum') then begin
        Result :=  AnsiStrIComp(PChar(DocTreeData(Node1)^.DocFMDate),
                                PChar(DocTreeData(Node2)^.DocFMDate));
      end
    else if Copy(DocTreeData(Node1)^.DocTitle, 1, 8) = 'Addendum' then Result := -1
    else if Copy(DocTreeData(Node2)^.DocTitle, 1, 8) = 'Addendum' then Result := 1
    else
      begin
        if Data = 0 then
          Result :=  AnsiStrIComp(PChar(DocTreeData(Node1)^.DocTitle),
                                  PChar(DocTreeData(Node2)^.DocTitle))
        else
          Result := -AnsiStrIComp(PChar(DocTreeData(Node1)^.DocTitle),
                                  PChar(DocTreeData(Node2)^.DocTitle));
      end
  end;

  function SortByDate(Node1, Node2: TTreeNode; Data: Longint): Integer; stdcall;
  begin
    { Within an ID parent node, sorts in ascending order by document date
    BUT - addenda to parent document are always at the top of the sort, in date order}
    if (Copy(DocTreeData(Node1)^.DocTitle, 1, 8) = 'Addendum') and
       (Copy(DocTreeData(Node2)^.DocTitle, 1, 8) = 'Addendum') then begin
        Result :=  AnsiStrIComp(PChar(DocTreeData(Node1)^.DocFMDate),
                                PChar(DocTreeData(Node2)^.DocFMDate));
      end
    else if Copy(DocTreeData(Node1)^.DocTitle, 1, 8) = 'Addendum' then Result := -1
    else if Copy(DocTreeData(Node2)^.DocTitle, 1, 8) = 'Addendum' then Result := 1
    else
      begin
        if Data = 0 then
          Result :=  AnsiStrIComp(PChar(DocTreeData(Node1)^.DocFMDate),
                                  PChar(DocTreeData(Node2)^.DocFMDate))
        else
          Result := -AnsiStrIComp(PChar(DocTreeData(Node1)^.DocFMDate),
                                  PChar(DocTreeData(Node2)^.DocFMDate));
      end;
  end;

begin
  with Node do
    begin
      if Assigned(DocTreeData(Node)) then
        if (Pos('<', DocTreeData(Node)^.DocHasChildren) > 0) then begin
            if (DocTreeData(Node)^.OrderByTitle) then
              CustomSort(@SortByTitle, 0)
            else
              CustomSort(@SortByDate, 0);
          end;
      if (ImageIndex in [IMG_GROUP_SHUT, IMG_IDNOTE_SHUT, IMG_IDPAR_ADDENDA_SHUT]) then
        ImageIndex := ImageIndex + 1;
      if (SelectedIndex in [IMG_GROUP_SHUT, IMG_IDNOTE_SHUT, IMG_IDPAR_ADDENDA_SHUT]) then
        SelectedIndex := SelectedIndex + 1;
    end;
end;

procedure TfrmNotes.tvNotesChanging(Sender: TObject; Node: TTreeNode; var AllowChange: Boolean);
//kt added
begin
  inherited;
  if assigned(frmNoteTOC) then begin
    frmNoteTOC.AnimateClose := False;
    SetTOCButtonStatus(1);
  end;
end;

procedure TfrmNotes.tvNotesDragOver(Sender, Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
var
  AnItem: TORTreeNode;
begin
  Accept := False;
  if not uIDNotesActive then exit;
  AnItem := TORTreeNode(tvNotes.GetNodeAt(X, Y));
  if (AnItem = nil) or (AnItem.ImageIndex in [IMG_GROUP_OPEN, IMG_GROUP_SHUT, IMG_TOP_LEVEL]) then Exit;
  with tvNotes.Selected do
    if (ImageIndex in [IMG_SINGLE, IMG_PARENT, IMG_ID_CHILD, IMG_ID_CHILD_ADD]) then
      Accept := (AnItem.ImageIndex in [IMG_SINGLE, IMG_PARENT,
                                       IMG_IDNOTE_OPEN, IMG_IDNOTE_SHUT,
                                       IMG_IDPAR_ADDENDA_OPEN, IMG_IDPAR_ADDENDA_SHUT])
    else if (ImageIndex in [IMG_IDNOTE_OPEN, IMG_IDNOTE_SHUT, IMG_IDPAR_ADDENDA_OPEN, IMG_IDPAR_ADDENDA_SHUT]) then
      Accept := (AnItem.ImageIndex in [IMG_GROUP_OPEN, IMG_GROUP_SHUT, IMG_TOP_LEVEL])
    else if (ImageIndex in [IMG_ADDENDUM, IMG_GROUP_OPEN, IMG_GROUP_SHUT, IMG_TOP_LEVEL]) then
      Accept := False;
end;

function TfrmNotes.tvIndexOfIEN(IEN : string) : integer;
//kt 4/17/15
begin
  //kt //codex original -->   Result := -1;
  Result := NoteIndexOfIEN(StrToInt64Def(IEN, -1));  //kt //codex 8/17/26
end;

function TfrmNotes.tvIndexOfNode(Node : TORTreeNode) : integer;
var IEN : string;
begin
  IEN := '';
  if Node <> nil then IEN := piece(Node.StringData,'^',1);
  Result := tvIndexOfIEN(IEN);
end;

procedure TfrmNotes.tvNotesDblClick(Sender: TObject);
//kt 4/17/15 added entire function
//NOTE: tvNotesChange() is called BEFORE this function.   Then, in that
//     function, application.processmessages is called, which causes
//    this function to be called before tvNotesChange() has finished.
begin
  inherited;
  if EditingNoteSelected then Exit;
  if TMGLoadingForEdit then exit;
  if TVChangePending then begin  //Called here from a TVChange event.
    TVDblClickPending := true;
  end else begin
    AutoEditCurrent
  end;
end;

procedure TfrmNotes.AutoEditCurrent;
begin
  if tvNotes.Selected = nil then exit;
  TMGForceSaveSwitchEdit := true;
  EditingIndex := -1;
  mnuActEditClick(nil);
end;


procedure TfrmNotes.tvNotesDragDrop(Sender, Source: TObject; X, Y: Integer);
var
  HT: THitTests;
  Saved: boolean;
  ADestNode: TORTreeNode;
begin
  if not uIDNotesActive then begin
      CancelDrag;
      exit;
    end;
  if tvNotes.Selected = nil then exit;
  //kt if EditingIndex <> -1 then begin
  if EditingNoteActive then begin
    SaveCurrentNote(Saved);
    if not Saved then Exit;
  end;
  HT := tvNotes.GetHitTestInfoAt(X, Y);
  ADestNode := TORTreeNode(tvNotes.GetNodeAt(X, Y));
  DoAttachIDChild(TORTreeNode(tvNotes.Selected), ADestNode);
end;

procedure TfrmNotes.tvNotesStartDrag(Sender: TObject; var DragObject: TDragObject);
const
  TX_CAP_NO_DRAG = 'Item cannot be moved';
  TX_NO_EDIT_DRAG = 'Items can not be dragged while a note is being edited.';
var
  WhyNot: string;
  //Saved: boolean;
begin
  if EditingNoteActive then begin  //kt
    InfoBox(TX_NO_EDIT_DRAG, TX_CAP_NO_DRAG, MB_ICONERROR or MB_OK);
    CancelDrag;
    Exit;
  end;
  if (tvNotes.Selected.ImageIndex in [IMG_ADDENDUM, IMG_GROUP_OPEN, IMG_GROUP_SHUT, IMG_TOP_LEVEL]) or
     (not uIDNotesActive) or
     (SelectedNoteIEN = 0) then begin
      CancelDrag;
      Exit;
    end;
  if not CanBeAttached(DocTreeData(tvNotes.Selected)^.DocID, WhyNot) then begin
      InfoBox(WhyNot, TX_CAP_NO_DRAG, MB_OK);
      CancelDrag;
    end;
end;

procedure TfrmNotes.EnableDisableIDNotes;
begin
  uIDNotesActive := IDNotesInstalled;
  mnuActDetachFromIDParent.Visible := uIDNotesActive;
  popNoteListDetachFromIDParent.Visible := uIDNotesActive;
  mnuActAddIDEntry.Visible := uIDNotesActive;
  popNoteListAddIDEntry.Visible := uIDNotesActive;
  mnuActAttachtoIDParent.Visible := uIDNotesActive;
  popNoteListAttachtoIDParent.Visible := uIDNotesActive;
  if uIDNotesActive then
    tvNotes.DragMode := dmAutomatic
  else
    tvNotes.DragMode := dmManual;
end;

procedure TfrmNotes.ShowPCEButtons(Editing: boolean);
begin
  if frmFrame.Timedout then Exit;

  FPCEButtonStateIsEditing := Editing;
  if Editing or AnytimeEncounters then begin
    cmdPCE.Visible := TRUE;
    if Editing then begin
      cmdPCE.Enabled := CanEditPCE(uPCEEdit);
      cmdNewNote.Visible := AnytimeEncounters;
      cmdNewNote.Enabled := FALSE;
    end else begin
      cmdPCE.Enabled     := (GetAskPCE(0) <> apDisable);
      cmdNewNote.Visible := TRUE;
      cmdNewNote.Enabled := (FStarting = False); //TRUE;
    end;
    if cmdNewNote.Visible then begin
      cmdPCE.Top := cmdNewNote.Top-cmdPCE.Height;
    end;
  end else begin
    cmdPCE.Enabled := FALSE;
    cmdPCE.Visible := FALSE;
    cmdNewNote.Visible := TRUE;
    cmdNewNote.Enabled := (FStarting = False); //TRUE;
  end;
  if cmdPCE.Visible then begin
    lblSpace1.Top := cmdPCE.Top - lblSpace1.Height
  end else begin
    lblSpace1.Top := cmdNewNote.Top - lblSpace1.Height;
  end;
  popNoteMemoEncounter.Enabled := cmdPCE.Enabled;
  popNoteMemoEncounter.Visible := cmdPCE.Visible;
end;

procedure TfrmNotes.mnuIconLegendClick(Sender: TObject);
begin
  inherited;
  ShowIconLegend(ilNotes);
end;

procedure TfrmNotes.InsertTargetGrid(TargetName : string; SL : TStringList; var SendErrors,UnpastedHTML:string);    //kt added
var
  TotalHTML : TStringList;
  Response : integer;
  Result : string;
begin
  TotalHTML := TStringList.Create();
  try
    TotalHTML.Assign(SL);
    if pos('DIV name=',TotalHTML.text)<1 then
      TotalHTML.Add('<p><DIV name="'+TargetName+'"></DIV><p>');  //5/6/21 - Adding another DIV for multiple items to target
    Result := WMReplaceHTMLText('['+TargetName+']',TotalHTML.text);
    //    ANY ERRORS dhould be handled by the caller
    if piece(Result,'^',1)='-1' then begin
      if SendErrors<>'' then SendErrors:=SendErrors+#13#10;
      SendErrors := SendErrors + piece(Result,'^',2);
      if UnpastedHTML<>'' then UnpastedHTML := UnpastedHTML + '<p>';
      UnpastedHTML := UnpastedHTML + TotalHTML.text;
       Response := messagedlg(TargetName+' tag was not found in the note'+#13#10+'Would you like to insert it at the current cursor position?'+#13#10+'Selecting "NO" will copy it to your clipboard',mtError,[mbYes,mbNo,mbCancel],0);
       if Response=mrYes then begin
         HTMLEditor.InsertHTMLAtCaret(TotalHTML.text); //kt //codex 8/30/26
       end else if Response = mrNo then begin
         SetClipText(TotalHTML.Text);
         ShowMsg('You can paste the text into a note.');
       end;
    end;
  finally
    TotalHTML.Free;
  end;
end;

procedure TfrmNotes.InsertLabOrderTextBox(HTMLTable : TStringList;var SendErrors,UnpastedHTML:string);  //kt added
//Input: SL -- each line is a lab order line to be put in box.
//Result: 1^OK, or -1^<ErrorMessage>

{
var Output : TStringList;
    Line : string;
    i : integer;
    SearchStr, ReplaceStr : string;
    }
begin
  InsertTargetGrid(HTML_TARGET_LABS, HTMLTable, SendErrors, UnpastedHTML);
end;

procedure TfrmNotes.InsertMDMGrid(HTMLTable : TStringList; var SendErrors,UnpastedHTML:string);  //kt added
begin
  InsertTargetGrid(HTML_TARGET_MDM, HTMLTable, SendErrors, UnpastedHTML);
end;


procedure TfrmNotes.InsertDxGrid(HTMLTable : TStringList; var SendErrors,UnpastedHTML:string); //kt 4/23
begin
  InsertTargetGrid(HTML_TARGET_DX, HTMLTable, SendErrors, UnpastedHTML);
end;

procedure TfrmNotes.InsertProcsGrid(HTMLTable : TStringList; var SendErrors,UnpastedHTML:string); //kt 5/23
begin
  InsertTargetGrid(HTML_TARGET_PROCS, HTMLTable, SendErrors, UnpastedHTML);
end;


procedure TfrmNotes.HandleMDMClosure(Sender: TObject);
var SendErrors,Messages:string;
     Relaunch : Boolean;
begin
  if not assigned(frmMDMGrid) then exit;
  if frmMDMGrid.Result <> true then exit;
  Relaunch := frmMDMGrid.Relaunch;
  InsertMDMGrid(frmMDMGrid.HTMLTable,SendErrors,Messages);
  FreeAndNil(frmMDMGrid);
  Application.ProcessMessages;
  //if (InitialMDM) and (messagedlg('Would you like to enter another code?',mtConfirmation,[mbYes,mbNo],0)=mrYes) then begin
  if Relaunch then begin
    timRunMDM.enabled := true;
  end;
end;

procedure TfrmNotes.mnuLaunchEncounterClick(Sender: TObject);
//kt added entire function 4/5/23
begin
  inherited;
  cmdPCEClick(Sender);  //launch encounter form
end;


procedure TfrmNotes.mnuLaunchMDMClick(Sender: TObject);
begin
  inherited;
  InitialMDM := True;
  if not assigned(frmMDMGrid) then frmMDMGrid := TfrmMDMGrid.Create(Self);
  frmMDMGrid.OnCloseForm := HandleMDMClosure;  //<--- this function will FreeAndNil form.
  frmMDMGrid.Show;
end;

procedure TfrmNotes.mnuLooseDocHandlerClick(Sender: TObject);  //kt //tmg added 6/2026
var Modified : boolean;
begin
  inherited;
  Modified := ShowMultiLooseSign;  //Result: True if some documents were changed (i.e. refresh of documents ListView will be needed)
  if Modified then LoadNotes;
end;

procedure TfrmNotes.mnuLooseInChartDeleteClick(Sender: TObject);
begin
  inherited;
  HandleLooseDocument(hlDelete);
end;

procedure TfrmNotes.mnuLooseInChartMoveScannedClick(Sender: TObject);
begin
  inherited;
  HandleLooseDocument(hlMoveToScan);
end;

procedure TfrmNotes.mnuLooseInChartMoveTIUClick(Sender: TObject);
begin
  inherited;
  HandleLooseDocument(hlMoveToTIU);
end;

procedure TfrmNotes.mnuMoveToLooseClick(Sender: TObject);
var
  TitleInfo: string; //kt //codex 8/18/26
begin
  inherited;
  TitleInfo := Piece(SelectedNoteRecord, '^', 2); //kt //codex 8/18/26
  if MoveTIUToLoose(Patient.DFN, FloatToStr(SelectedNoteIEN), Piece(TitleInfo,';',1))=true then begin //kt //codex 8/18/26
    mnuActDeleteClick(self);
    Loadnotes;
  end;
end;

function TfrmNotes.MoveTIUToLoose(DFN,TIUIEN,Title: string; AskReTitle : boolean = true) : boolean;
var RPCResult : string;
begin
  Result := False;  //default failure result.
  //Removed per Dr. K's request   5/6/21  if messagedlg('Are you sure you want to move this unsigned note to loose documents?',mtconfirmation,[mbYes,mbNo],0)<>mrYes then exit;
  if AskReTitle then begin
    Title := InputBox('Move to Loose Documents','What would you like to call this file?',Title);
  end;
  if Title='' then exit;
  Title := StringReplace(Title,' ','_',[rfReplaceAll]);
  RPCResult := sCallV('TMG TIU NOTE TO LOOSE',[DFN,TIUIEN,Title]);
  if piece(RPCResult,'^',1)='-1' then begin
    Messagedlg(piece(RPCResult,'^',2),mtError,[mbOK],0);
  end else begin
    Result := True;
  end;
end;

procedure TfrmNotes.HandleLooseDocument(LooseDocHandler:THandleLooseDoc);
var IEN,DataStr,TIUIEN:string;
    FilePath:string;
    FPath,FName:string;
    RPCResult:string;
    TIUDETAILS:string;
    Action:string;
    NewFileName : string;
    CopiedFile : Boolean;
    TempNewNote: TEditNoteRec;
    Result : boolean;
begin
  DataStr := TORTreeNode(tvNotes.Selected).StringData;
  IEN := piece(piece(DataStr,'^',1),'-',2);
  FilePath := piece(DataStr,'^',18);
  TIUDETAILS := '0';
  case LooseDocHandler of
    hlMoveToScan: begin
     //Here we will move the document to the scanned section
       if messagedlg('Are you sure you want to move this document to Scanned Records?',mtConfirmation,[mbYes,mbNo],0)<>mrYes then
          Action := 'Cancel'
       else
          Action := 'Move';
    end;
    hlDelete: begin
     //Here we will delete the document
       if messagedlg('Are you sure you want to delete this document?',mtConfirmation,[mbYes,mbNo],0)<>mrYes then
          Action := 'Cancel'
       else
          Action := 'Delete';
    end;
    hlMoveToTIU: begin
     //Here we will move the document to a TIU Note
       if messagedlg('Are you sure you want to move this document to a TIU Note?',mtConfirmation,[mbYes,mbNo],0)<>mrYes then
          Action := 'Cancel'
       else begin
          Action := 'TIU';
          //Move file to the server
          FPath := StringReplace(FilePath, '/', '\',[rfReplaceAll, rfIgnoreCase]);
          //the below line is a temp solution until I find a concrete solution
          FPath := StringReplace(FPath, '\filesystem\loosedocs\','\\server2\private$\FPG CHARTS\Z-LOOSE-IN-CHART\',[rfReplaceAll, rfIgnoreCase]);
          FName := ExtractFileName(FPath);
          CopiedFile := CopyFile(PChar(FPath),PChar(GetEnvironmentVariable('USERPROFILE')+'\.CPRS\Cache\'+Patient.DFN+'-'+FName),true);
          if CopiedFile=False then begin
              Action := 'Cancel';
              messagedlg('Unknown error during file copy to cache directory. Check filesystem permissions.',mtError,[mbOk],0);
              exit;
          end;
          NewFileName := fUploadImages.SingleFile(GetEnvironmentVariable('USERPROFILE')+'\.CPRS\Cache\'+Patient.DFN+'-'+FName);
          if NewFileName='' then begin
              Action := 'Cancel';
              messagedlg('Unknown error during file upload to server.',mtError,[mbOk],0);
              exit;
          end;
          Result := ExecuteNoteProperties(TempNewNote, CT_NOTES, False, False, '', 0);  //Get the note title to use
          //Prepare the details for the RPC
          TIUDETAILS := Patient.DFN+'^'+TempNewNote.TitleName+'^'+TempNewNote.AuthorName+'^'+FloatToStr(TempNewNote.DateTime)+'^'+NewFileName;
       end;
    end;
  end;
  if Action = 'Cancel' then exit;
  RPCResult := sCallV('TMG TIU HANDLE LOOSE DOC',[Action,IEN,FilePath,TIUDETAILS]);
  if piece(RPCResult,'^',1)='-1' then messagedlg(piece(RPCResult,'^',2),mtError,[mbOK],0)
  else begin
    Loadnotes;
    if Action = 'TIU' then begin  //set as active note and prompt the user to sign
       TIUIEN := piece(RPCResult,'^',2);
       ChangeToNote(TIUIEN);
       mnuActSignClick(nil);
    end;
  end;
end;

procedure TfrmNotes.mnuActAttachtoIDParentClick(Sender: TObject);
var
  AChildNode: TORTreeNode;
  AParentID: string;
  SavedDocID: string;
  Saved: boolean;
begin
  inherited;
  if not uIDNotesActive then exit;
  if SelectedNoteIEN = 0 then exit;
  SavedDocID := SelectedNoteID;
  if EditingNoteActive then begin  //kt
    SaveCurrentNote(Saved);
    if not Saved then Exit;
    LoadNotes;
    SelectTreeNodeByID(SavedDocID);  //kt //codex 8/17/26
  end;
  if tvNotes.Selected = nil then exit;
  AChildNode := TORTreeNode(tvNotes.Selected);
  AParentID := SelectParentNodeFromList(tvNotes);
  if AParentID = '' then exit;
  SelectTreeNodeByID(AParentID);  //kt //codex 8/17/26
  DoAttachIDChild(AChildNode, TORTreeNode(tvNotes.Selected));
end;

procedure TfrmNotes.DoAttachIDChild(AChild, AParent: TORTreeNode);
const
  TX_ATTACH_CNF     = 'Confirm Attachment';
  TX_ATTACH_FAILURE = 'Attachment failed';
var
  ErrMsg, WhyNot: string;
  SavedDocID: string;
begin
  if (AChild = nil) or (AParent = nil) then exit;
  ErrMsg := '';
  if not CanBeAttached(DocTreeData(AChild)^.DocID, WhyNot) then
    ErrMsg := ErrMsg + WhyNot + CRLF + CRLF;
  if not CanReceiveAttachment(DocTreeData(AParent)^.DocID, WhyNot) then begin
    ErrMsg := ErrMsg + WhyNot;
  end;
  if ErrMsg <> '' then begin
    InfoBox(ErrMsg, TX_ATTACH_FAILURE, MB_OK);
    Exit;
  end else begin
    WhyNot := '';
    if (InfoBox('ATTACH:   ' + AChild.Text + CRLF + CRLF +
                '    TO:   ' + AParent.Text + CRLF + CRLF +
                'Are you sure?', TX_ATTACH_CNF, MB_YESNO or MB_DEFBUTTON2 or MB_ICONQUESTION) <> IDYES)
        then Exit;
    SavedDocID := DocTreeData(AParent)^.DocID;
  end;
  if AChild.ImageIndex in [IMG_ID_CHILD, IMG_ID_CHILD_ADD] then begin
    if DetachEntryFromParent(DocTreeData(AChild)^.DocID, WhyNot) then begin
      if AttachEntryToParent(DocTreeData(AChild)^.DocID, DocTreeData(AParent)^.DocID, WhyNot) then begin
        LoadNotes;
        SelectTreeNodeByID(SavedDocID, True);  //kt //codex 8/17/26
      end else begin
        InfoBox(WhyNot, TX_ATTACH_FAILURE, MB_OK);
      end;
    end else begin
      WhyNot := StringReplace(WhyNot, 'ATTACH', 'DETACH', [rfIgnoreCase]);
      WhyNot := StringReplace(WhyNot, 'to an ID', 'from an ID', [rfIgnoreCase]);
      InfoBox(WhyNot, TX_DETACH_FAILURE, MB_OK);
      Exit;
    end;
  end else begin
    if AttachEntryToParent(DocTreeData(AChild)^.DocID, DocTreeData(AParent)^.DocID, WhyNot) then begin
      LoadNotes;
      SelectTreeNodeByID(SavedDocID, True);  //kt //codex 8/17/26
    end else begin
      InfoBox(WhyNot, TX_ATTACH_FAILURE, MB_OK);
    end;
  end;
end;

function TfrmNotes.SetNoteTreeLabel(AContext: TTIUContext): string;
var
  x: string;

  function SetDateRangeText(AContext: TTIUContext): string;
  var
    x1: string;
  begin
    with AContext do
      if BeginDate <> '' then begin
        x1 := ' from ' + UpperCase(BeginDate);
        if EndDate <> '' then x1 := x1 + ' to ' + UpperCase(EndDate)
        else x1 := x1 + ' to TODAY';
      end;
    Result := x1;
  end;

begin
  with AContext do begin
    if MaxDocs > 0 then x := 'Last ' + IntToStr(MaxDocs) + ' ' else x := 'All ';
    case StrToIntDef(Status, 0) of
      NC_ALL        : x := x + 'Signed Notes';
      NC_UNSIGNED   : begin
                        x := x + 'Unsigned Notes for ';
                        if Author > 0 then x := x + ExternalName(Author, 200)
                        else x := x + User.Name;
                        x := x + SetDateRangeText(AContext);
                      end;
      NC_UNCOSIGNED : begin
                        x := x + 'Uncosigned Notes for ';
                        if Author > 0 then x := x + ExternalName(Author, 200)
                        else x := x + User.Name;
                        x := x + SetDateRangeText(AContext);
                      end;
      NC_BY_AUTHOR  : x := x + 'Signed Notes for ' + ExternalName(Author, 200) + SetDateRangeText(AContext);
      NC_BY_DATE    : x := x + 'Signed Notes ' + SetDateRangeText(AContext);
    else
      x := 'Custom List';
    end; //case
  end;
  Result := x;
end;

procedure TfrmNotes.memNewNoteKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  inherited;
  if (Key = VK_OEM_2) and (Shift = [ssCtrl]) then begin   //kt added block 10/2014
    //Handle "Ctrl-/"
    Self.GetDrawers.HandleLaunchTemplateQuickSearch(Sender);
    memNewNote.SetFocus;
  end;
  FNavigatingTab := (Key = VK_TAB) and ([ssShift,ssCtrl] * Shift <> []);
  if FNavigatingTab then
    Key := 0;
end;

procedure TfrmNotes.UpdateNoteAuthor(DocInfo: string);
const
  TX_INVALID_AUTHOR1 = 'The author returned by the template (';
  TX_INVALID_AUTHOR2 = ') is not valid.' + #13#10 + 'The note''s author will remain as ';
  TC_INVALID_AUTHOR  = 'Invalid Author';
  TX_COSIGNER_REQD   = ' requires a cosigner for this note.';
  TC_COSIGNER_REQD   = 'Cosigner Required';
var
  NewAuth, NewAuthName, AuthNameCheck, x: string;
  ADummySender: TObject;
begin
  if DocInfo = '' then Exit;
  NewAuth := GetXMLParamReturnValueTIU(DocInfo, 'AUTHOR_IEN');
  if NewAuth = '' then Exit;
  AuthNameCheck := ExternalName(StrToInt64Def(NewAuth, 0), 200);
  if AuthNameCheck = '' then begin
    NewAuthName := GetXMLParamReturnValueTIU(DocInfo, 'AUTHOR_NAME');
    InfoBox(TX_INVALID_AUTHOR1 + UpperCase(NewAuthName) +  TX_INVALID_AUTHOR2 + UpperCase(FEditNote.AuthorName),
            TC_INVALID_AUTHOR, MB_OK and MB_ICONERROR);
    Exit;
  end;
  with FEditNote do if StrToInt64Def(NewAuth, 0) <> Author then begin
    Author := StrToInt64Def(NewAuth, 0);
    AuthorName := AuthNameCheck;
    x := NoteRecordAt(EditingIndex);
    SetPiece(x, U, 5, NewAuth + ';' + AuthNameCheck);
    UpdateNoteRecordAt(EditingIndex, x);
    if AskCosignerForTitle(Title, Author, DateTime) then begin
      InfoBox(UpperCase(AuthNameCheck) + TX_COSIGNER_REQD, TC_COSIGNER_REQD, MB_OK);
      //Cosigner := 0;   CosignerName := '';  // not sure about this yet
      ADummySender := TObject.Create;
      try
        cmdChangeClick(ADummySender);
      finally
        FreeAndNil(ADummySender);
      end;
    end
    else cmdChangeClick(Self);
  end;
end;

procedure TfrmNotes.sptHorzCanResize(Sender: TObject; var NewSize: Integer;
  var Accept: Boolean);
begin
  inherited;
  if pnlWrite.Visible then
     if NewSize > frmNotes.ClientWidth - memNewNote.Constraints.MinWidth - sptHorz.Width then
        NewSize := frmNotes.ClientWidth - memNewNote.Constraints.MinWidth - sptHorz.Width;
end;

procedure TfrmNotes.sptVertMoved(Sender: TObject);
begin
  inherited;
  AdjustEncButton;
  SetEncIcon;
end;

procedure TfrmNotes.popNoteMemoInsTemplateClick(Sender: TObject);
begin
  frmDrawers.mnuInsertTemplateClick(Sender);
end;

procedure TfrmNotes.popNoteMemoLinkToConsultClick(Sender: TObject);
(* PendingConsultList : TStringList;
   RPCResult : string;
   Response : integer;
   Messagetext: string;
*)
begin
  inherited;
  if SelectedNoteIEN = 0 then begin
    ShowMsg('No note selected');
    exit;
  end;
  fConsultLink.LinkConsult(SelectedNoteIEN);
end;

procedure TfrmNotes.popNoteMemoPreviewClick(Sender: TObject);
begin
  frmDrawers.mnuPreviewTemplateClick(Sender);
end;

procedure TfrmNotes.popNoteMemoProcessClick(Sender: TObject);
//kt added entire function    5/1/13
var ProcessedNote : TStrings;  //pointer to other objects
    OriginalNote : TStringList;
begin
  inherited;
  if not boolAutosaving then DoAutoSave;      //elh added 1/15/18
  //What call will properly save text for Processing Note????
  //PutTextOnly(ErrMsg, memNewNote.Lines, lstNotes.GetIEN(EditingIndex));
  OriginalNote := TStringList.Create;
  if (vmHTML in FViewMode) then begin
    SplitHTMLToArray(WrapHTML(GetEditorHTMLText), OriginalNote);
    //breaks image paths - should not be necessary HTMLTools.InsertSubs(OriginalNote);
    ProcessedNote := ProcessNote(OriginalNote,GetCurrentNoteIEN);
    if ProcessedNote=nil then begin
       OriginalNote.Free;
       exit;
    end;
    HtmlEditor.HTMLText := ProcessedNote.Text;
    GLOBAL_HTMLTemplateDialogsMgr.SyncFromHTMLDocument(HtmlEditor); //later I can embed this functionality in THtmlObj
  end else begin
    OriginalNote.Assign(memNewNote.Lines);
    ProcessedNote := ProcessNote(OriginalNote,GetCurrentNoteIEN);
    //kt //codex original --> memNewNote.Lines.Assign(ProcessedNote);
    if Assigned(ProcessedNote) then begin //kt //codex 11/27/26 -- begin mod --
      memNewNote.Lines.Assign(ProcessedNote);
    end; //kt //codex 11/27/26 -- end mod --
  end;
  OriginalNote.Free;
end;

function TfrmNotes.ProcessNote(Lines : TStrings;NoteIEN: String): TStrings;
//kt added entire function    5/1/13
var
  ErrStr : string;
begin
  Result := nil;
  if MessageDlg('Are you sure you want to process this note?'+#13#10+
                'This cannot be undone.', mtConfirmation,[mbYes,mbNo],0) <> mrYes then exit;
  //kt //codex original --> Result := TMGProcessNote(Lines, NoteIEN, ErrStr);
  TMGProcessNote(Lines, NoteIEN, ErrStr); //kt //codex 11/27/26
  Result := Lines; //kt //codex 11/27/26
  if ErrStr <> '' then MessageDlg('Error Processing Note: ' + ErrStr, mtError, [mbOK],0);
end;

function TfrmNotes.HandleMacro(MacroName : string) : string;
//kt added entire function    10/16/14
var NoteText : TStringList;
begin
  NoteText := TStringList.Create;
  if (vmHTML in FViewMode) then begin
    SplitHTMLToArray(WrapHTML(GetEditorHTMLText), NoteText);
    //breaks image paths - should not be necessary HTMLTools.InsertSubs(OriginalNote);
  end else begin
    NoteText.Assign(memNewNote.Lines);
  end;
  Result := ResolveMacro(MacroName, NoteText);
  NoteText.Free;
end;

function TfrmNotes.ResolveMacro(MacroName: string; Lines : TStrings): string;
//kt added entire function    10/16/14
//This will upload current note being edited, and expect back a snippet that comprises macro result
var
  //RPCResult : string;
  //i : integer;
  ErrStr : string;
begin
  Result := TMGResolveMacro(MacroName, Lines, ErrStr);
  if ErrStr <> '' then MessageDlg('Error executing macro : ' + ErrStr, mtError, [mbOK], 0);
end;

{Tab Order tricks.  Need to change
  tvNotes

  frmDrawers.pnlTemplateButton
  frmDrawers.pnlEncounterButton
  cmdNewNote
  cmdPCE

  memNote

to
  tvNotes

  memNote

  frmDrawers.pnlTemplateButton
  frmDrawers.pnlEncounterButton
  cmdNewNote
  cmdPCE
}

procedure TfrmNotes.tvNotesExit(Sender: TObject);
begin
  if TabIsPressed or ShiftTabIsPressed then begin
    if (Screen.ActiveControl = frmDrawers.pnlTemplatesButton) or
        (Screen.ActiveControl = frmDrawers.pnlEncounterButton) or
        (Screen.ActiveControl = cmdNewNote) or
        (Screen.ActiveControl = cmdPCE) then
      FindNextControl( cmdPCE, True, True, False).SetFocus;
  end;
end;

procedure TfrmNotes.pnlReadExit(Sender: TObject);
begin
  inherited;
  if TabIsPressed or ShiftTabIsPressed then begin
    if (Screen.ActiveControl = frmFrame.pnlPatient) then begin
      FindNextControl( tvNotes, True, True, False).SetFocus
    end else if (Screen.ActiveControl = frmDrawers.pnlTemplatesButton) or
        (Screen.ActiveControl = frmDrawers.pnlEncounterButton) or
        (Screen.ActiveControl = cmdNewNote) or
        (Screen.ActiveControl = cmdPCE) then begin
      FindNextControl( frmDrawers.pnlTemplatesButton, False, True, False).SetFocus;
    end;
  end;
end;

procedure TfrmNotes.cmdNewNoteExit(Sender: TObject);
begin
  inherited;
  if TabIsPressed or ShiftTabIsPressed then begin
    if (Screen.ActiveControl = memNote) then
      frmFrame.pnlPatient.SetFocus
    else
    if (Screen.ActiveControl = tvNotes) then
      FindNextControl( frmFrame.pnlPatient, False, True, False).SetFocus;
  end;
end;

procedure TfrmNotes.frmFramePnlPatientExit(Sender: TObject);
begin
  FOldFramePnlPatientExit(Sender);
  if TabIsPressed or ShiftTabIsPressed then begin
    if (Screen.ActiveControl = memNote) then
      FindNextControl(tvNotes, False, True, False).SetFocus;
    if Screen.ActiveControl = memPCEShow then
      if cmdPCE.CanFocus then
        cmdPCE.SetFocus
      else if cmdNewNote.CanFocus then
        cmdNewNote.SetFocus;
  end;
end;

procedure TfrmNotes.FormHide(Sender: TObject);
begin
  inherited;
  frmFrame.pnlPatient.OnExit := FOldFramePnlPatientExit;
  frmDrawers.pnlTemplatesButton.OnExit := FOldDrawerPnlTemplatesButtonExit;
  frmDrawers.pnlEncounterButton.OnExit := FOldDrawerPnlEncounterButtonExit;
  frmDrawers.edtSearch.OnExit := FOldDrawerEdtSearchExit;
  if frmNotes.frmNotesLoading<>nil then begin  //tmg 5/12/20
     frmNotes.frmNotesLoading.Free;
     frmNotes.frmNotesLoading := nil;
  end;
end;

procedure TfrmNotes.FormResize(Sender: TObject);
var
ControlScreenPos : TPoint;
ControlPanelPos : TPoint;
begin
  inherited;
  if assigned(frmNoteTOC) then begin
    ControlScreenPos := frmNotes.ClientToScreen(Point(0,0));
    ControlPanelPos := frmNotes.pnlHTMLViewer.ClientToScreen(Point(0,0));
    case TOCLocation of
        toclInside:
          frmNoteTOC.Left := (ControlScreenPos.X+frmNotes.width)-frmNoteTOC.width-20;
        toclOutside:
          frmNoteTOC.Left := (ControlScreenPos.X+frmNotes.width)+20;
    end;
    frmNoteTOC.Top := ControlPanelPos.Y;
    frmNoteTOC.height := pnlHtmlViewer.height;
  end;
end;

procedure TfrmNotes.FormShow(Sender: TObject);
begin
  inherited;
  boolAutosaving := False;    //elh  11/18/16
  FLoadingNotes := False;
  FOldFramePnlPatientExit := frmFrame.pnlPatient.OnExit;
  frmFrame.pnlPatient.OnExit := frmFramePnlPatientExit;
  FOldDrawerPnlTemplatesButtonExit := frmDrawers.pnlTemplatesButton.OnExit;
  frmDrawers.pnlTemplatesButton.OnExit := frmDrawerPnlTemplatesButtonExit;
  FOldDrawerPnlEncounterButtonExit := frmDrawers.pnlEncounterButton.OnExit;
  frmDrawers.pnlEncounterButton.OnExit := frmDrawerPnlEncounterButtonExit;
  FOldDrawerEdtSearchExit := frmDrawers.edtSearch.OnExit;
  frmDrawers.edtSearch.OnExit := frmDrawerEdtSearchExit;

  popNoteMemoProcess.Visible := AtFPGLoc();  //Process Notes is FPG specific
  if sptHorz.Left=0 then sptHorz.Left := pnlLeft.Left + pnlLeft.Width + 1; //kt added block 6/13/15 to fix misplaced splitter...
  FromSingleNote := False;

end;

procedure TfrmNotes.frmDrawerEdtSearchExit(Sender: TObject);
begin
  FOldDrawerEdtSearchExit(Sender);
  cmdNewNoteExit(Sender);
end;

procedure TfrmNotes.frmDrawerPnlTemplatesButtonExit(Sender: TObject);
begin
  FOldDrawerPnlTemplatesButtonExit(Sender);
  if Boolean(Hi(GetKeyState(VK_TAB))) and  (memNewNote.CanFocus) and
     Boolean(Hi(GetKeyState(VK_SHIFT))) then
    memNewNote.SetFocus
  else
    cmdNewNoteExit(Sender);
end;

procedure TfrmNotes.frmDrawerPnlEncounterButtonExit(Sender: TObject);
begin
  FOldDrawerPnlEncounterButtonExit(Sender);
  cmdNewNoteExit(Sender);
end;


procedure TfrmNotes.SetHTMLEditMode(HTMLEditMode : boolean; Quiet : boolean);
//kt 9/11 added function
var   Mode      : TViewModeSet; //kt
      Converted: Integer; //kt //codex 12/20/26
      RestoredHTML: string; //kt //codex 12/20/26
const HTML_MODE_S : Array[false..true] of string[16] = ('PLAIN','FORMATTED');
begin
  if FEditNote.Lines = nil then FEditNote.Lines := TStringList.Create; //kt
  if HTMLEditMode then begin
    if (FViewMode = [vmHTML,vmEdit]) then exit; //no change needed.
    FEditNote.Lines.Assign(memNewNote.Lines);
  end else begin
    if (FViewMode = [vmText,vmEdit]) then exit; //no change needed.
    if HtmlEditor.GetTextLen > 0 then begin
      if MessageDlg('Do you want to convert this note to PLAIN TEXT?'+#10#13+
                  '(May cause loss of formatting information.)',mtWarning, mbOKCancel,0) <> mrOK then begin
        exit;
      end;
    end;
    try //kt //codex 12/20/26 -- begin mod --
      if Assigned(HtmlEditor.DOC) and Assigned(HtmlEditor.DOC.body) then begin
        RestoredHTML := RestoreNoteTextTables(HtmlEditor.DOC.body.innerHTML, Converted);
        if Converted > 0 then begin
          HtmlEditor.DOC.body.innerHTML := RestoredHTML;
        end;
      end;
    except
      on E: EConvertError do begin
        InfoBox(E.Message, TC_SAVE_ERROR, MB_OK or MB_ICONWARNING);
        Exit;
      end;
    end; //kt //codex 12/20/26 -- end mod --
    FEditNote.Lines.Text := HTMLEditor.Text;
  end;
  Mode := [vmEdit] + [vmHTML_MODE[HTMLEditMode]]; //kt
  SetDisplayToHTMLvsText(Mode,FEditNote.Lines);
  if not Quiet then begin
    if uTMGOptions.ReadBool(DEFAULT_HTML_EDIT_MODE,FALSE) <> HTMLEditMode then begin
      if MessageDlg('Start new notes in '+string(HTML_MODE_S[HTMLEditMode])+' TEXT by default?',mtConfirmation,[mbYES,mbNO],0) = mrYES then begin //kt //codex 8/30/26
        fOptionsNotes.SetDefaultEditHTMLMode(HTMLEditMode);
      end;
    end;
  end;
end;

procedure TfrmNotes.timRunMDMTimer(Sender: TObject);
begin
  inherited;
  timRunMDM.enabled := false;
  mnuLaunchMDMClick(Sender);
  InitialMDM := False;
end;

procedure TfrmNotes.ToggleHTMLEditMode;
var NewHTMLMode: boolean;
begin
  if not (vmEdit in FViewMode) then exit;  //quit if not in edit mode
  NewHTMLMode := not (vmHTML in FViewMode);
  SetHTMLEditMode(NewHTMLMode);
end;


procedure TfrmNotes.SetDisplayToHTMLvsText(Mode : TViewModeSet;
                                           Lines : TStrings;
                                           ActivateOnly : boolean {default=False});
//If ActivateOnly=True, then the visibility is set, but the control is not filled with text.
//kt 9/11 added function
type
  TPanelVisibilityMode = (pvmReadMode, pvmWriteMode);  //kt

  procedure SetPanelVisibility(Mode: TPanelVisibilityMode; HTMLMode : boolean);

    procedure SetpnlReadVisibility(Visible : boolean; HTMLMode : boolean);
    begin
      pnlRead.Visible := Visible;
      if Visible then begin
        memNote.Visible := not HTMLMode;
        memNote.TabStop := not HTMLMode;
        pnlHTMLViewer.Visible := HTMLMode;
        pnlHTMLView.Visible := HTMLMode;  //kt 6/27/14
        HTMLViewer.Visible := HTMLMode;
        if HTMLMode then begin
          HtmlViewer.BringToFront;
        end else begin
          MemNote.BringToFront;
        end;
      end else begin
        memNote.Visible := false;
        memNote.TabStop := false;
        pnlHTMLViewer.Visible := false;
        pnlHTMLView.Visible := false;  //kt 6/27/14
        HTMLViewer.Visible := false;
      end;
    end; {SetDisplayToHTMLvsText.SetPanelVisibility.SetpnlReadVisibility}

    procedure SetpnlWriteVisibility(Visible : boolean; HTMLMode : boolean);
    begin
      pnlWrite.Visible := Visible;
      if Visible then begin
        pnlHTMLWrite.Visible := HTMLMode;
        pnlHTMLEdit.Visible := HTMLMode;
        HTMLEditor.Visible := HTMLMode;
        if HTMLMode then Set8087CW($133F);  //This line turns floating point error checking off, due to a bug in IE9
        pnlTextWrite.Visible := not HTMLMode;
        MemNewNote.Visible := not HTMLMode;
        if HTMLMode then begin
          HTMLEditor.BringToFront;
        end else begin
          MemNewNote.BringToFront;
        end;
      end else begin
        pnlHTMLWrite.Visible := false;
        pnlHTMLEdit.Visible := false;
        Set8087CW($1332);  //Turn floating point error checking back on
        HTMLEditor.Visible := false;
        pnlTextWrite.Visible := false;
        memNewNote.Visible := false;
      end;
    end; {SetDisplayToHTMLvsText.SetPanelVisibility.SetpnlWriteVisibility}

  begin {SetDisplayToHTMLvsText.SetPanelVisibility}
    SetpnlReadVisibility ((Mode=pvmReadMode), HTMLMode);
    SetpnlWriteVisibility((Mode=pvmWriteMode),HTMLMode);
    Application.ProcessMessages;
  end; {SetDisplayToHTMLvsText.SetPanelVisibility}

  procedure SetHTMLorTextEditor(HTMLEditMode : boolean;
                                Lines : TStrings;
                                ActivateOnly : boolean {default=False});
    procedure ActivateHtmlEditor(Lines : TStrings);
    var HTMLText : string;
        Converted: Integer; //kt //codex 12/20/26
        Skipped: TStringList; //kt //codex 12/20/26
    begin
      //kt moved below... 3/22/16 HtmlEditor.Editable := true;
      if ActivateOnly=false then begin
        if Lines <> nil then begin
          if uHTMLTools.IsHTML(Lines) then begin
            HTMLText := Lines.Text;
          end else begin
            HTMLText := Text2HTML(Lines);
            if HTMLText='' then HTMLText := ' ';
          end;
        end else HTMLText := ' ';
        Skipped := TStringList.Create; //kt //codex 12/20/26 -- begin mod --
        try
          HTMLText := FormatNoteTables(HTMLText, Converted, Skipped);
        finally
          Skipped.Free;
        end; //kt //codex 12/20/26 -- end mod --
        HtmlEditor.HTMLText := HTMLText;
        HTMLEditor.KeyStruck := false;
        GLOBAL_HTMLTemplateDialogsMgr.EnsureEditViewMode(HtmlEditor);
        IndexEditableNoteTables; //kt //codex 12/20/26
      end;
      HtmlEditor.Editable := true;  //Sets ContentEditable=true to doc.body, so needs to be done AFTER loading document.
    end; {SetDisplayToHTMLvsText.SetHTMLorTextEditor.ActivateHtmlEditor}

    procedure ActiveMemoEditor(Lines : TStrings);
    begin
      if ActivateOnly=false then begin
        if Lines <> nil then QuickCopyWith508Msg(Lines, memNewNote); //kt 9/11
        //memNewNote.Lines.Assign(Lines); //kt new
      end;
      //kt HtmlEditor.Active := false; //stop intercepting OnMessages
      FEditableNoteTables := nil; //kt //codex 12/20/26
      HtmlEditor.Clear;
    end; {SetDisplayToHTMLvsText.SetHTMLorTextEditor.ActiveMemoEditor}

  begin {SetDisplayToHTMLvsText.SetHTMLorTextEditor}
    FHTMLEditMode := emHTML_MODE[HTMLEditMode];
    CallV('TMG CPRS SET HTML MODE',[HTMLEditMode]);
    FViewMode := [vmEdit] + [vmHTML_MODE[HTMLEditMode]];
    SetPanelVisibility(pvmWriteMode,HTMLEditMode);
    //pnlRight.Repaint; //kt TEMP
    if HTMLEditMode then begin
      //frmFrame.FProccessingNextClick := True;     //kt  8/28/12
      if assigned(Lines) and (IsHTML(Lines)= false) then Text2HTML(Lines);  //3/29/16
      ActivateHtmlEditor(Lines);
    end else begin
      ActiveMemoEditor(Lines);
    end;
    //pnlRight.Repaint; //kt TEMP
  end; {SetDisplayToHTMLvsText.SetHTMLorTextEditor}

  procedure SetHTMLorTextViewer(HTMLViewMode : boolean;
                                Lines : TStrings;
                                ActivateOnly : boolean); //kt
    //Set forms such that either HTML Viewer is visible, or standard edit window.
    procedure ActivateHtmlViewer(Lines : TStrings);
    var TMGDebugEditLines : boolean;
        Converted: Integer; //kt //codex 12/20/26
        ViewerHTML: string; //kt //codex 12/20/26
    begin
      TMGDebugEditLines := false;  //kt 4/16  -- can change while walking through to edit StringList;
      with frmNotes do begin
        pnlHtmlViewer.Visible := true;
        pnlHtmlView.Visible := true; //kt 6/27/14
        //memNote.Visible := false;
        //memNote.TabStop := false;
        HtmlViewer.BringToFront;
        if ActivateOnly=False then begin
          if TMGDebugEditLines = true then EditSL(Lines);   //kt 4/16
          FixHTML(Lines);
          if TMGDebugEditLines = true then EditSL(Lines);   //kt 4/16
          //kt //codex original --> HtmlViewer.HTMLText := Lines.Text;
          ViewerHTML := Lines.Text; //kt //codex 12/20/26 -- begin mod --
          try
            ViewerHTML := RestoreNoteTextTables(ViewerHTML, Converted);
          except
            on E: EConvertError do begin
              // A malformed older table must not prevent reading the note.
            end;
          end;
          HtmlViewer.HTMLText := ViewerHTML; //kt //codex 12/20/26 -- end mod --
        end;
        HtmlViewer.Editable := false;
        HtmlViewer.BackgroundColor := clCream;
        HtmlViewer.TabStop := true;
        RedrawActivate(HtmlViewer.Handle);
        //Lines.SaveToFile(GetEnvironmentVariable('USERPROFILE')+'\.CPRS\Cache\HTMLPrint.HTML');
        //HTMLViewer.Navigate(GetEnvironmentVariable('USERPROFILE')+'\.CPRS\Cache\HTMLPrint.HTML');
      end;
    end; {SetDisplayToHTMLvsText.SetHTMLorTextViewer.ActivateHtmlViewer}

    procedure ActivateMemoViewer(Lines : TStrings);
    begin
      with frmNotes do begin
        pnlHtmlViewer.Visible := false;
        pnlHtmlView.Visible := false; //kt 6/27/14
        HtmlViewer.Clear;
        //HtmlEditor.Clear;  //don't this here.  Only clear in ClearEditControls...
        HtmlViewer.TabStop := false;
        if ActivateOnly=False then memNote.Lines.Assign(Lines);   //new
        memNote.Visible := true;
        memNote.TabStop := true;
        memNote.BringToFront;
        RedrawActivate(memNote.Handle);
      end;
    end; {SetDisplayToHTMLvsText.SetHTMLorTextViewer.ActivateMemoViewer}

  begin {SetHTMLorTextViewer}
    FViewMode := [vmView] + [vmHTML_MODE[HTMLViewMode]];
    SetPanelVisibility(pvmReadMode,HTMLviewMode);
    //pnlRight.Repaint; //kt TEMP
    if HTMLViewMode then begin
      ActivateHtmlViewer(Lines);
    end else begin
      ActivateMemoViewer(Lines);
      HtmlViewer.Clear;
    end;
    //pnlRight.Repaint; //kt TEMP
  end; {SetDisplayToHTMLvsText.SetHTMLorTextViewer}

begin {SetDisplayToHTMLvsText}
  if vmEdit in Mode then begin
    PrefetchTemplateSearch;  //kt //codex 12/6/26
    SetHTMLorTextEditor((vmHTML in Mode), Lines, ActivateOnly);
  end else begin
    SetHTMLorTextViewer((vmHTML in Mode), Lines, ActivateOnly);
  end;
end; {SetDisplayToHTMLvsText}

procedure TfrmNotes.btnBoldClick(Sender: TObject);
begin
  inherited;
  HtmlEditor.ToggleBold;
end;

procedure TfrmNotes.btnItalicClick(Sender: TObject);
//kt 9/11 added function
begin
  inherited;
  HtmlEditor.ToggleItalic;
end;

procedure TfrmNotes.btnLessIndentClick(Sender: TObject);
//kt 9/11 added function
begin
  inherited;
  HtmlEditor.Outdent;
end;

procedure TfrmNotes.btnLineFeedClick(Sender: TObject);
begin
  inherited;
  HTMLEditor.SendKeys(VK_RETURN, [ssShift], False);
end;

procedure TfrmNotes.btnMoreIndentClick(Sender: TObject);
//kt 9/11 added function
begin
  inherited;
  HtmlEditor.Indent;
end;

procedure TfrmNotes.btnRightAlignClick(Sender: TObject);
//kt 9/11 added function
begin
  inherited;
  HtmlEditor.AlignRight;
end;

procedure TfrmNotes.btnRotateCCWClick(Sender: TObject);
begin
  inherited;
  btnRotateCCW.enabled := false;
  RotateImagesInOneNote(-90);
  btnRotateCCW.enabled := true;
end;

procedure TfrmNotes.btnRotateCWClick(Sender: TObject);
begin
  btnRotateCW.enabled := false;
  RotateImagesInOneNote(90);
  btnRotateCW.enabled := true;
end;

procedure TfrmNotes.RotateImagesInOneNote(Degrees:integer);
var
  DataStr,IEN:string;
  HTML:string;
begin
  inherited;
  DataStr := TORTreeNode(tvNotes.Selected).StringData;
  IEN := piece(DataStr,'^',1);
  HTML := HTMLViewer.GetFullHTMLText;
  RotateAllImages(IEN,Degrees,HTML);
  if pos('width=640',HTML)>0 then begin
    HTML := stringreplace(HTML,'width=640','width=836',[rfReplaceAll,rfIgnoreCase]);
    HTML := stringreplace(HTML,'height=836','height=640',[rfReplaceAll,rfIgnoreCase]);
  end else if pos('width=836',HTML)>0 then begin
    HTML := stringreplace(HTML,'width=836','width=640',[rfReplaceAll,rfIgnoreCase]);
    HTML := stringreplace(HTML,'height=640','height=836',[rfReplaceAll,rfIgnoreCase]);
  end;
  HTMLViewer.HTMLText := HTML;
  HTMLViewer.Repaint;         //repaint so position can be set properly
  Application.Processmessages;
end;

procedure TfrmNotes.btnSaveClick(Sender: TObject);
begin
  inherited;
  if not boolAutosaving then DoAutoSave;      //elh added 11/18/16
end;

procedure TfrmNotes.btnShiftEnterClick(Sender: TObject);
begin
  inherited;
  HTMLEditor.SendKeys(VK_RETURN, [ssShift], False);
end;

procedure TfrmNotes.btnSortAuthorClick(Sender: TObject);
//kt added function
begin
  inherited;
  HandleSortBy('A');
end;

procedure TfrmNotes.btnSortDateClick(Sender: TObject);
//kt added function
begin
  inherited;
  HandleSortBy('D');
end;

procedure TfrmNotes.btnSortLocationClick(Sender: TObject);
//kt added function
begin
  inherited;
  HandleSortBy('L');
end;

procedure TfrmNotes.btnSortNoneClick(Sender: TObject);
//kt added function
begin
  inherited;
  HandleSortBy('');
end;

procedure TfrmNotes.btnSortTitleClick(Sender: TObject);
//kt added function
var PreviousMaxDocs : integer;
begin
  inherited;
  PreviousMaxDocs := FCurrentContext.MaxDocs;
  if PreviousMaxDocs<1 then PreviousMaxDocs := 100;
  FCurrentContext.MaxDocs := 0;
  HandleSortBy('T');
  FCurrentContext.MaxDocs := PreviousMaxDocs;
end;

procedure TfrmNotes.HandleSortBy(GroupBy : string);
begin
  if (ReminderDialogActive) and (messagedlg('Reminder dialog active. This will close the dialog.'+#13#10+#13#10+'Continue anyway?',mtconfirmation,[mbYes,mbNo],0)=mrNo) then exit;
  if FSortBtnGroupManualChange then exit;
  FSortBtnGroupBy := GroupBy;
  SortBtnGroupClick(FSortBtnGroupBy);
end;


procedure TfrmNotes.SortBtnGroupClick(GroupBy : string);
//kt added function
var
  SelNode: TORTreeNode;
  NoteIEN : string;
  NoteSelected : boolean;
  Saved: Boolean;
  Editing: Boolean;
begin
  inherited;
  Editing := EditingNoteActive; //kt
  if Editing then begin
    SaveCurrentNote(Saved);
    if not Saved then Exit;
  end;
  SelNode := TORTreeNode(tvNotes.Selected);
  NoteIEN := piece(SelNode.StringData,U,1);
  NoteSelected := not (SelNode.ImageIndex in [IMG_TOP_LEVEL, IMG_GROUP_OPEN, IMG_GROUP_SHUT]);
  if (FCurrentContext.GroupBy <> GroupBy) then begin
    FCurrentContext.GroupBy := GroupBy;
    SetSortBtnGroupDisplay(GroupBy);
    Loadnotes;
    if NoteSelected then begin
      ChangeToNote(NoteIEN);
      if Editing then mnuActEditClick(nil);
    end;
  end;
end;

procedure TfrmNotes.SetSortBtnGroupDisplay(GroupBy : string);
//kt added function
//Purpose: to change the button that is selected, without effecting
//         and the action that would normally occur if the user had
//         clicked the button (i.e. LoadNotes)
begin
  if FSortBtnGroupBy = GroupBy then exit;
  FSortBtnGroupManualChange := true;
  if GroupBy = 'A' then begin
    btnSortAuthor.Down := True;
  end else if GroupBy = 'D' then begin
    btnSortDate.Down := True;
  end else if GroupBy = 'L' then begin
    btnSortLocation.Down := True;
  end else if GroupBy = 'T' then begin
    btnSortTitle.Down := True;
  end else btnSortNone.Down := True;
  FSortBtnGroupBy := GroupBy;
  FSortBtnGroupManualChange := false;
end;

procedure TfrmNotes.btnImageClick(Sender: TObject);
//kt 9/11 added function
begin
  mnuSelectExistingImage.Enabled := (uImages.GetImagesCount > 0);
  popupAddImage.Popup(Mouse.CursorPos.X, Mouse.CursorPos.Y);
end;

procedure TfrmNotes.InsertNamedImage(FName: string);
//kt 9/11 added function
var
   ImageFName : string;
begin
  ImageFName := GetInsertImgHTMLName(FName);
  HTMLEditor.InsertHTMLAtCaret(ImageFName+#13#10); //kt //codex 8/30/26
end;

procedure TfrmNotes.mnuAddNewImageClick(Sender: TObject);
//kt 9/11 added function
var
   i, AddResult: integer;
  frmImageUpload: TfrmImageUpload;

begin
  inherited;
  frmImageUpload := TfrmImageUpload.Create(Self);
  frmImageUpload.Mode := umImagesOnly;
  AddResult := frmImageUpload.ShowModal;
  frmImageUpload.Mode := umAnyFile;
  if IsAbortResult(AddResult) then exit;
  for i := 0 to frmImageUpload.UploadedImages.Count-1 do begin
    InsertNamedImage(frmImageUpload.UploadedImages.Strings[i]);
  end;
  frmImageUpload.Free;
end;

procedure TfrmNotes.AddUniversalImageClick(Sender: TObject);
//kt 9/11 added function,
var AddResult: integer;
    frmImagesMultiUse: TfrmImagesMultiUse;

begin
  inherited;
  frmImagesMultiUse := TfrmImagesMultiUse.Create(Self);
  frmImagesMultiUse.Mode := imuUseImage;
  AddResult := frmImagesMultiUse.ShowModal;
  if IsAbortResult(AddResult) then exit;
  InsertNamedImage(frmImagesMultiUse.SelectedImage);
  frmImagesMultiUse.Free;
end;



function TfrmNotes.GetNamedTemplateImageHTML(Name: string): string;
//kt 9/11 added function
var Result2: boolean;
    frmImagesMultiUse: TfrmImagesMultiUse;
begin
  Result := '';
  frmImagesMultiUse := TfrmImagesMultiUse.Create(Self);
  Result2 := frmImagesMultiUse.SelectNamedImage(Name);
  if Result2 = False then exit;
  Result := GetInsertImgHTMLName(frmImagesMultiUse.SelectedImage);
  frmImagesMultiUse.Free;
end;


procedure TfrmNotes.mnuSelectExistingImageClick(Sender: TObject);
//kt 9/11 added function.
var oneImage: string;
begin
  inherited;
  oneImage :=  SelectExistingImageClick();
  if oneImage <> '' then begin
    HTMLEditor.InsertHTMLAtCaret(oneImage+#13#10); //kt //codex 8/30/26
  end;
end;

procedure TfrmNotes.mnuSetToLooseNoteClick(Sender: TObject);
begin
  inherited;
  ChangeStatus('LOOSE');
end;

procedure TfrmNotes.mnuSetToUnsignedNoteClick(Sender: TObject);
begin
  inherited;
  ChangeStatus('UNSIGNED');
end;

procedure TfrmNotes.ChangeStatus(Status:string);
var
    IEN,DataStr:string;
    RPCResult:string;
begin
  DataStr := TORTreeNode(tvNotes.Selected).StringData;
  IEN := piece(DataStr,'^',1);
  RPCResult := sCallV('TMG TIU CHANGE STATUS',[IEN,Status]);
  if piece(RPCResult,'^',1)='-1' then ShowMessage(piece(RPCResult,'^',2));
  Loadnotes;
end;

procedure TfrmNotes.btnCenterAlignClick(Sender: TObject);
//kt 9/11 added function
begin
  inherited;
  HtmlEditor.AlignCenter;
end;

procedure TfrmNotes.btnLeftAlignClick(Sender: TObject);
//kt 9/11 added function
begin
  inherited;
  HtmlEditor.AlignLeft;
end;

procedure TfrmNotes.btnNumbersClick(Sender: TObject);
//kt 9/11 added function
begin
  inherited;
  HtmlEditor.ToggleNumbering;
end;

procedure TfrmNotes.SetTOCButtonStatus(ImageNum:integer);
var Bmp: TBitmap;
begin
  if not assigned(frmNoteTOC) then ImageNum := 0;  //override

  Bmp := TBitmap.create;
  try
    Bmp.Width := TOCImages.Width;
    Bmp.Height := TOCImages.Height;
    TOCImages.GetBitmap(ImageNum, BMP);
    btnOpenTOC.Glyph.Assign(Bmp);
    btnOpenTOC2.Glyph.Assign(Bmp);
  finally
    Bmp.free;
  end;
  case ImageNum of
    0:  begin
        ViewThisTocClick(nil);
        btnOpenTOC.Caption := 'Close Note TOC';
        btnOpenTOC2.Caption := 'Close Note TOC';
    end;
    1: begin
        if frmNoteTOC.timerClose.enabled=false then frmNoteTOC.timerClose.enabled := True;
        frmNoteTOC := nil;
        btnOpenTOC.Caption := 'Open Note TOC';
        btnOpenTOC2.Caption := 'Open Note TOC';
    end;
  end;
end;

procedure TfrmNotes.btnOpenEncClick(Sender: TObject);
   procedure AdjustMemoHeight(memo:TRichEdit;Mode:TEncViewModes) ;
   var
      LineHeight,DesiredHeight,Padding:integer;
   begin
      if Mode = emExpand then begin
        Memo.height := 45;
      end else begin
        LineHeight := Abs(Memo.Font.Height);
        Padding := 60;
        DesiredHeight := (Memo.Lines.Count * LineHeight) + Padding;
        Memo.Height := DesiredHeight;
      end;
   end;

var IsTooShort:boolean;
begin
  inherited;
  IsTooShort := IsMemoEncTooShort;
  AdjustMemoHeight(memPCEShow,EncViewMode);
  AdjustEncButton;
  SetEncIcon;
end;

procedure TfrmNotes.btnOpenTOCClick(Sender: TObject);
begin
  inherited;
  if assigned(frmNoteTOC) then
    SetTOCButtonStatus(1)
  else
    SetTOCButtonStatus(0);
end;

procedure TfrmNotes.btnBulletsClick(Sender: TObject);
//kt 9/11 added function
begin
  inherited;
  HtmlEditor.ToggleBullet;
end;

procedure TfrmNotes.btnUnderlineClick(Sender: TObject);
//kt 9/11 added function
begin
  inherited;
  HtmlEditor.ToggleUnderline;
end;

procedure TfrmNotes.btnZoomInClick(Sender: TObject);
//kt 6/26/14 added function
begin
  inherited;
  HtmlViewer.ZoomIn;
  //SetZoom(FHTMLZoomValue + HTML_ZOOM_STEP);
end;

procedure TfrmNotes.btnEditZoomInClick(Sender: TObject);
begin
  inherited;
  HtmlEditor.ZoomIn;
end;


procedure TfrmNotes.btnEditZoomNormalClick(Sender: TObject);
begin
  inherited;
  HtmlEditor.ZoomReset;
end;

procedure TfrmNotes.btnZoomNormalClick(Sender: TObject);
//kt 6/26/14 added function
begin
  inherited;
  HtmlViewer.ZoomReset;
end;

procedure TfrmNotes.btnEditZoomOutClick(Sender: TObject);
begin
  inherited;
  HtmlEditor.ZoomReset;
end;

procedure TfrmNotes.btnZoomOutClick(Sender: TObject);
begin
  inherited;
  HtmlViewer.ZoomOut;
end;

procedure TfrmNotes.btnTextColorClick(Sender: TObject);
//kt 9/11 added function
begin
  inherited;
  HtmlEditor.TextForeColorDialog;
end;

procedure TfrmNotes.btnBackColorClick(Sender: TObject);
//kt 9/11 added function
begin
  inherited;
  HtmlEditor.TextBackColorDialog;
end;

procedure TfrmNotes.btnFontsClick(Sender: TObject);
//kt 9/11 added function
begin
  inherited;
  HtmlEditor.FontDialog;
end;

procedure TfrmNotes.btnHideTitleClick(Sender: TObject);
//kt added
begin
  inherited;
  if not btnHideTitle.Down then begin
    if FNotesToHide.Count = 0 then exit;
    if MessageDlg('Stop hiding ' + IntToStr(FNotesToHide.Count) + ' titles?', mtConfirmation , mbYesNo, 0) <> mrYes then begin
      btnHideTitle.Down := not btnHideTitle.Down;
      exit;
    end;
    ResetHideButton;
    //Something to refresh the list.
    Loadnotes;
  end else begin
    DoHideTitle;
  end;
end;

procedure TfrmNotes.ResetHideButton;
//kt added 5/12/14
begin
  FNotesToHide.Clear;
  btnHideTitle.Caption := 'Hide';
  btnHideTitle.Hint := 'Click to Hide Note Title';
  btnAddHide.Visible := false;
  btnAddHide.Down := false;
end;

procedure TfrmNotes.btnAddHideClick(Sender: TObject);
//kt added
begin
  inherited;
  DoHideTitle;
end;

procedure TfrmNotes.btnAdminDocsClick(Sender: TObject);
begin
  inherited;
  if btnAdminDocs.Down then begin
    btnAdminDocs.Caption := 'Hiding Admin Docs';
    btnAdminDocs.Hint := 'Click to show Admin docs';
  end else begin
    btnAdminDocs.Caption := 'Showing Admin Docs';
    btnAdminDocs.Hint := 'Click to hide Admin docs';
  end;
  LoadNotes;
end;

procedure TfrmNotes.DoHideTitle;
//kt added
var
  SelNode: TORTreeNode;
  NodeInfo : string;
  NoteTitle: string;
  Saved : boolean;
begin
  if FHideTitleBusy then exit;
  if EditingNoteActive then SaveEditedNote(Saved);  //kt
  FHideTitleBusy := true;
  btnAddHide.Down := true; //make + button appear to go down with Hide button
  Application.ProcessMessages;
  if tvNotes.Selected = nil then begin
    MessageDlg('Please first select a note to hide.', mtError, [mbCancel], 0);
    btnHideTitle.Down := not btnHideTitle.Down;
  end else begin
    SelNode := TORTreeNode(tvNotes.Selected);
    if (SelNode.ImageIndex in [IMG_TOP_LEVEL, IMG_GROUP_OPEN, IMG_GROUP_SHUT]) then begin
      MessageDlg('Sorry.  That can not be hidden!', mtError, [mbCancel], 0);
      btnHideTitle.Down := not btnHideTitle.Down;
    end else begin
      NodeInfo := SelNode.StringData;
      NoteTitle := piece(NodeInfo,U,2);
      if (FNotesToHide.IndexOf(NoteTitle)<0) and (MessageDlg('Temporarily hide all "' + NoteTitle + '" notes?', mtConfirmation, mbYesNo, 0) = mrYes) then begin
        FNotesToHide.Add(NoteTitle);
        btnHideTitle.Caption := IntToStr(FNotesToHide.Count) + ' Hidden';
        btnHideTitle.Hint := 'Click to Stop Hiding Titles';
        btnAddHide.Down := true;
        btnAddHide.Visible := true;
        // 12/1/15    When hiding something while a new note is being edited,
        //EditingIndex was being set to 0 and refusing to allow the user to leave the "edited" note
        EditingIndex := -1;
        //Something to refresh list.
        Loadnotes;
      end else begin
        btnHideTitle.Down := not btnHideTitle.Down;
      end;
    end;
  end;
  btnAddHide.Down := False; //Release + button to go back up.
  FHideTitleBusy := false;
end;

procedure TfrmNotes.FilterTitlesForHidden(TitlesList : TStringList; var HiddenCount:integer);
//kt added
var
  i : integer;
  NoteTitle : string;
begin
  for i := TitlesList.Count - 1 downto 0 do begin
    NoteTitle := piece(TitlesList.Strings[i],U,2);
    if FNotesToHide.IndexOf(NoteTitle)<0 then continue;
    HiddenCount := HiddenCount + 1;
    TitlesList.Delete(i);
  end;
end;

procedure TfrmNotes.FilterTitlesForAdmin(TitlesList : TStringList; var HiddenCount:integer);
//kt added
var
  i : integer;
  NoteTitle : string;
  AdminTitles : TStringList;
begin
  AdminTitles := TStringList.Create();
  tCallV(AdminTitles,'TMG CPRS GET ADMIN TITLES',[]);
  for i := TitlesList.Count - 1 downto 0 do begin
    NoteTitle := piece(TitlesList.Strings[i],U,2);
    if AdminTitles.IndexOf(NoteTitle)<0 then continue;
    HiddenCount := HiddenCount+1;
    TitlesList.Delete(i);
  end;
  AdminTitles.Free;
end;

procedure TfrmNotes.cbFontSizeChange(Sender: TObject);
//kt 9/11 added function
const
  FontSizes : array [0..6] of byte = (8,10,12,14,18,24,36);
begin
  inherited;
  HtmlEditor.FontSize := FontSizes[cbFontSize.ItemIndex];
end;

procedure TfrmNotes.cbFontNamesChange(Sender: TObject);
//kt 9/11 added function
var i :  integer;
    FontName : string;
const
   TEXT_BAR = '---------------';
begin
  inherited;
  if cbFontNames.Text[1]='<' then exit;
  FontName := cbFontNames.Text;
  HtmlEditor.FontName := FontName;
  i := cbFontNames.Items.IndexOf(TEXT_BAR);
  if i < 1 then cbFontNames.Items.Insert(0,TEXT_BAR);
  if i > 5 then cbFontNames.Items.Delete(5);
  if cbFontNames.Items.IndexOf(FontName)> i then begin
    cbFontNames.Items.Insert(0,FontName);
  end;
end;

procedure TfrmNotes.memNewNoteKeyPress(Sender: TObject; var Key: Char);
begin
  inherited;
  if FNavigatingTab then
    Key := #0;  //Disable shift-tab processinend;
end;

procedure TfrmNotes.memNewNoteKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  inherited;
  if FNavigatingTab then begin
    if ssShift in Shift then
      FindNextControl(Sender as TWinControl, False, True, False).SetFocus //previous control
    else if ssCtrl	in Shift then
      if frmDrawers.pnlTemplatesButton.CanFocus then
        frmDrawers.pnlTemplatesButton.SetFocus
      else
        FindNextControl(Sender as TWinControl, True, True, False).SetFocus; //next control
    FNavigatingTab := False;
  end;
  if (key = VK_ESCAPE) then begin
    FindNextControl(Sender as TWinControl, False, True, False).SetFocus; //previous control
    key := 0;
  end;
end;

procedure TfrmNotes.memPCEShowExit(Sender: TObject);
begin
  inherited;
  //Fix the Tab Order  Make Drawers Buttons Accessible
  if TabIsPressed then
    if frmDrawers.pnlTemplatesButton.CanFocus then
      frmDrawers.pnlTemplatesButton.SetFocus
end;

procedure TfrmNotes.memPCEShowResizeRequest(Sender: TObject; Rect: TRect);
begin
  inherited;
  AdjustEncButton;
end;

procedure TfrmNotes.cmdChangeExit(Sender: TObject);
begin
  inherited;
  //Fix the Tab Order  Make Drawers Buttons Accessible
  if Boolean(Hi(GetKeyState(VK_TAB))) and
     Boolean(Hi(GetKeyState(VK_SHIFT))) then
    tvNotes.SetFocus;
end;

procedure TfrmNotes.cmdPCEExit(Sender: TObject);
begin
  inherited;
  //Fix the Tab Order  Make Drawers Buttons Accessible
  if TabIsPressed then
    if frmFrame.pnlPatient.CanFocus then
      frmFrame.pnlPatient.SetFocus;
end;

procedure TfrmNotes.ViewInfo(Sender: TObject);
begin
  inherited;
  frmFrame.ViewInfo(Sender);
end;

function TfrmNotes.PreFetchThisTOC():string;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var OriginalNote : TStringList;
//kt //codex original -->     FetchedTOC : TStrings;
//kt //codex original -->     CurrentNoteIEN: string;
//kt //codex original -->     intValue : integer;
//kt //codex original --> begin
//kt //codex original -->     CurrentNoteIEN := GetCurrentNoteIEN;
//kt //codex original -->     if TryStrToInt(CurrentNoteIEN,intValue) = False then exit;   //If doc doesn't have an IEN
//kt //codex original -->     //FetchedTOC := TStringList.Create;
//kt //codex original -->     OriginalNote := TStringList.Create;
//kt //codex original -->     if not (vmEdit in FViewMode) then begin
//kt //codex original -->       SplitHTMLToArray(WrapHTML(HTMLViewer.HTMLText), OriginalNote);
//kt //codex original -->     end else begin
//kt //codex original -->       SplitHTMLToArray(WrapHTML(GetEditorHTMLText), OriginalNote);
//kt //codex original -->     end;
//kt //codex original -->     FetchedTOC := ViewTOC(OriginalNote);
//kt //codex original -->     Result := UniqueCacheFName(CurrentNoteIEN+'.html');
//kt //codex original -->     FetchedTOC.SaveToFile(Result);
//kt //codex original -->     OriginalNote.Free;
//kt //codex original -->     //FetchedTOC.Free;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  NoteIEN: Integer;
begin
  Result := '';
  if not TryStrToInt(GetCurrentNoteIEN, NoteIEN) then begin
    Exit;
  end;
  Result := RefreshTOC();
end; //kt //codex 11/27/26 -- end mod --

procedure TfrmNotes.ViewThisTocClick(Sender: TObject);
//kt added entire function    5/1/13
//kt //codex original --> var TOCNote : TStrings;  //pointer to other objects
    //kt //codex original --> OriginalNote : TStringList;
var TempFile: string; //kt //codex 11/27/26
    //kt //codex original --> var
    (* MoveTo:string; *)
    ControlScreenPos,ControlPanelPos : TPoint;
    ScreenWidth: Integer;
    NewLeft: Integer;
begin
  inherited;
  // EDDIE NOTES: Add a button to top, this opens the TOC box... align to right hand side of CPRS
  //    Always on top
  //  Serverside all FOLLOW UP APPT to search, test PE section, A&P section
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original -->   TempFile := UniqueCacheFName(GetCurrentNoteIEN+'.html');
  //kt //codex original -->   if (PrefetchTOC=True)and(FetchedFileName<>'')and(not (vmEdit in FViewMode)) then begin
  //kt //codex original -->      //FetchedTOC.SaveToFile(TempFile);
  //kt //codex original -->      TempFile := FetchedFileName;
  //kt //codex original -->   end else begin
  //kt //codex original -->      OriginalNote := TStringList.Create;
  //kt //codex original -->     if not (vmEdit in FViewMode) then begin
  //kt //codex original -->       SplitHTMLToArray(WrapHTML(HTMLViewer.HTMLText), OriginalNote);
  //kt //codex original -->     end else begin
  //kt //codex original -->       SplitHTMLToArray(WrapHTML(GetEditorHTMLText), OriginalNote);
  //kt //codex original -->     end;
  //kt //codex original -->     TOCNote := ViewTOC(OriginalNote);
  //kt //codex original -->     TOCNote.SaveToFile(TempFile);
  //kt //codex original -->     OriginalNote.Free;
  //kt //codex original -->   end;
  if PrefetchTOC and (FetchedFileName <> '') and not (vmEdit in FViewMode) then begin //kt //codex 11/27/26 -- begin mod --
    TempFile := FetchedFileName;
  end else begin
    TempFile := RefreshTOC();
  end; //kt //codex 11/27/26 -- end mod --

  frmNoteTOC := TfrmNoteTOC.create(nil);
  ControlScreenPos := frmNotes.ClientToScreen(Point(0,0));
  ControlPanelPos := frmNotes.pnlHTMLViewer.ClientToScreen(Point(0,0));
  case TOCLocation of
      toclInside:
        frmNoteTOC.Left := (ControlScreenPos.X+frmNotes.width)-frmNoteTOC.width-20;
      toclOutside:
      begin
        ScreenWidth := Screen.Width;  // full screen width

        // your normal placement
        NewLeft := ControlScreenPos.X + frmNotes.Width + 20;

        // if more than 25% of the control would be off-screen, move it left
        if NewLeft + frmNoteTOC.Width * 0.25 > ScreenWidth then
          NewLeft := ScreenWidth - frmNoteTOC.Width;

        // make sure we don’t go negative
        if NewLeft < 0 then
          NewLeft := 0;

        frmNoteTOC.Left := NewLeft;
      end;
  end;
  if Application.MainForm.WindowState = wsMaximized then frmNoteTOC.Left := (ControlScreenPos.X+frmNotes.width)-frmNoteTOC.width-20;
  frmNoteTOC.Top := ControlPanelPos.Y;
  frmNoteTOC.height := pnlHtmlViewer.height;
  frmNoteTOC.FilePath := TempFile;
  frmNOteTOC.show;
end;

function TfrmNotes.RefreshTOC():string;
//This function will refresh the TOC and pass back the file name to TOC form
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var TOCNote : TStrings;  //pointer to other objects
//kt //codex original -->     OriginalNote : TStringList;
//kt //codex original -->     TempFile: string;
//kt //codex original --> begin
//kt //codex original -->   inherited;
//kt //codex original -->   TempFile := UniqueCacheFName(GetCurrentNoteIEN+'.html');
//kt //codex original -->   OriginalNote := TStringList.Create;
//kt //codex original -->   if not (vmEdit in FViewMode) then begin
//kt //codex original -->     SplitHTMLToArray(WrapHTML(HTMLViewer.HTMLText), OriginalNote);
//kt //codex original -->   end else begin
//kt //codex original -->     SplitHTMLToArray(WrapHTML(GetEditorHTMLText), OriginalNote);
//kt //codex original -->   end;
//kt //codex original -->   TOCNote := ViewTOC(OriginalNote);
//kt //codex original -->   TOCNote.SaveToFile(TempFile);
//kt //codex original -->   OriginalNote.Free;
//kt //codex original -->   result := TempFile;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  NoteLines: TStringList;
  TempFile, ErrStr: string;
begin
  inherited;
  TempFile := UniqueCacheFName(GetCurrentNoteIEN + '.html');
  NoteLines := TStringList.Create;
  try
    if not (vmEdit in FViewMode) then begin
      SplitHTMLToArray(WrapHTML(HTMLViewer.HTMLText), NoteLines);
    end else begin
      SplitHTMLToArray(WrapHTML(GetEditorHTMLText), NoteLines);
    end;
    rTIU.ViewTOC(NoteLines, ErrStr);
    if ErrStr <> '' then begin
      MessageDlg('Error Processing Note: ' + ErrStr, mtError, [mbOK], 0);
    end;
    NoteLines.SaveToFile(TempFile);
  finally
    NoteLines.Free;
  end;
  Result := TempFile;
end; //kt //codex 11/27/26 -- end mod --

function TfrmNotes.JumpToTable(const TableName: string): Boolean;
//kt //codex added entire function 12/20/26
var
  ActiveBrowser: THtmlObj;
  Elements: TInterfaceList;
  Element, Heading: IHTMLElement;
  Headings: IHTMLElementCollection;
  HeadingText: string;
  Index: Integer;
begin
  Result := False;
  if vmEdit in FViewMode then begin
    ActiveBrowser := HtmlEditor;
  end else begin
    ActiveBrowser := HtmlViewer;
  end;
  if not Assigned(ActiveBrowser) or not Assigned(ActiveBrowser.DOC) or
    not Assigned(ActiveBrowser.DOC.body) then begin
    Exit;
  end;
  Elements := TInterfaceList.Create;
  try
    ActiveBrowser.GetElementsArrayByTagName('SPAN', Elements);
    for Index := 0 to Elements.Count - 1 do begin
      Element := IHTMLElement(Elements[Index]);
      if not SameText(HTMLElement_GetClassName(Element), NoteTableClass) then begin
        Continue;
      end;
      Headings := (Element as IHTMLElement2).getElementsByTagName('STRONG');
      if Headings.length <> 1 then begin
        Continue;
      end;
      Heading := Headings.item(0, EmptyParam) as IHTMLElement;
      HeadingText := Trim(StringReplace(Heading.innerText, #160, ' ', [rfReplaceAll]));
      if SameText(HeadingText, Trim(TableName)) then begin
        Element.scrollIntoView(True);
        Result := True;
        Exit;
      end;
    end;
  finally
    Elements.Free;
  end;
end;

procedure TfrmNotes.JumpToText(TextToFind:string);
    function FindTextInWebBrowser(WebBrowser: TWebBrowser; const Text: string):boolean;
    var
      Document: IHTMLDocument2; // Document object
      Body: IHTMLBodyElement; // Body element
      (* Selection: IHTMLSelectionObject; //Current selection *)
      Range: IHTMLTxtRange; // Text range for search
      (* NewRange: IHTMLTxtRange; // Text range for search *)
      Flags: Integer; // Flags for findText
    begin
      result := false;
      if not Assigned(WebBrowser.Document) then Exit;
      if Text = '' then Exit;


      // Get the document interface
      Document := WebBrowser.Document as IHTMLDocument2;
      if not Assigned(Document.body) then Exit;

      // Get the body element
      Body := Document.body as IHTMLBodyElement;
      // Create a text range from the body element
      Range := Body.createTextRange;

      // Set the flags for the findText method
      Flags := 2; // 2 - matchCase flag for case-sensitive search

      // Find the text    4/23/24 changed Range to NewRange
      if Range.findText(Text, 1, Flags) then begin    //4/23/24 second parameter was 0
        Range.select; // Select the text range if found
        Range.scrollIntoView(True); // Scroll to the text range
        result := true;
      end else begin
        result := false;
      end;
    end;
var ActiveBrowser : TWebBrowser;
begin
  if not (vmEdit in FViewMode) then
    ActiveBrowser := HTMLViewer
  else
    ActiveBrowser := HTMLEditor;
  if pos(':',TextToFind)>0 then begin
    TextToFind := piece(TextToFind,':',1);
    if FindTextInWebBrowser(ActiveBrowser,TextToFind+':')=false then begin
      if FindTextInWebBrowser(ActiveBrowser,TextToFind+' :')=false then MessageBeep(MB_OK);
    end;
  end else begin
    if pos('(',TextToFind)>0 then
      TextToFind := piece(TextToFind,'(',1);
    if FindTextInWebBrowser(ActiveBrowser,TextToFind)=false then MessageBeep(MB_OK);
  end;
  if not frmNoteTOC.chkKeepOpen.checked then SetTOCButtonStatus(1);
end;

function TfrmNotes.InEditMode:boolean;  //TMG added 6/20/24
begin
  Result := vmEdit in FViewMode;
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function TfrmNotes.ViewTOC(Lines : TStringList): TStrings;
//kt //codex original --> //TMG added entire function    1/23/24
//kt //codex original --> //   This function will send the entire note to the server and it will return
//kt //codex original --> //   a Table of Contents for easily jumping to sections
//kt //codex original --> var
//kt //codex original -->   RPCResult : string;
//kt //codex original -->   i : integer;
//kt //codex original --> begin
//kt //codex original -->     RPCBrokerV.remoteprocedure := 'TMG CPRS GET NOTE TOC';
//kt //codex original -->     RPCBrokerV.Param[0].Value := '.X';  // not used
//kt //codex original -->     RPCBrokerV.param[0].ptype := list;
//kt //codex original -->     RPCBrokerV.Param[0].Mult['"DFN"'] := Patient.DFN;
//kt //codex original -->     for i := 0 to Lines.Count-1 do begin
//kt //codex original -->       RPCBrokerV.Param[0].Mult['"TEXT",' + IntToStr(i+1)] := Lines.Strings[i];
//kt //codex original -->     end;
//kt //codex original -->     CallBroker;
//kt //codex original -->     RPCResult := RPCBrokerV.Results[0];    //returns:  error: -1;  success=1
//kt //codex original -->     if piece(RPCResult,'^',1)='-1' then begin
//kt //codex original -->       //error - return original note
//kt //codex original -->       MessageDlg('Error Processing Note: ' + Piece(RPCResult,'^',2),mtError,[mbOK],0);
//kt //codex original -->       Result := Lines;
//kt //codex original -->     end else begin
//kt //codex original -->       //success - return result
//kt //codex original -->       RPCBrokerV.Results.Delete(0);
//kt //codex original -->       Result := RPCBrokerV.Results;
//kt //codex original -->     end;
//kt //codex original --> end;

procedure TfrmNotes.ViewWindowsMessages1Click(Sender: TObject);
//kt added 8/16  -- debugging tool
begin
  inherited;
  if not assigned(frmWinMessageLog) then exit;
  frmWinMessageLog.Show;
end;

procedure TfrmNotes.mnuViewInformationClick(Sender: TObject);
begin
  inherited;
  mnuViewDemo.Enabled := frmFrame.pnlPatient.Enabled;
  mnuViewVisits.Enabled := frmFrame.pnlVisit.Enabled;
  mnuViewPrimaryCare.Enabled := frmFrame.pnlPrimaryCare.Enabled;
  mnuViewMyHealtheVet.Enabled := not (Copy(frmFrame.laMHV.Hint, 1, 2) = 'No');
  mnuInsurance.Enabled := not (Copy(frmFrame.laVAA2.Hint, 1, 2) = 'No');
  mnuViewFlags.Enabled := frmFrame.lblFlag.Enabled;
  mnuViewRemoteData.Enabled := frmFrame.lblCirn.Enabled;
  mnuViewReminders.Enabled := frmFrame.pnlReminders.Enabled;
  mnuViewPostings.Enabled := frmFrame.pnlPostings.Enabled;
end;

procedure TfrmNotes.mnuViewLast100Click(Sender: TObject);
begin
  inherited;
  FCurrentContext.MaxDocs := 100;
  btnSortNone.Down := True;
  btnSortNoneClick(Sender);
end;

procedure TfrmNotes.mnuSearchNotesClick(Sender: TObject);
//kt 9/11 added
var   ModalResult: integer;
      frmPtDocSearch: TfrmPtDocSearch;
begin
  inherited;
  frmPtDocSearch := TfrmPtDocSearch.Create(Self);
  ModalResult := frmPtDocSearch.ShowModal;
  if ModalResult > -1 then begin
    ChangeToNote(inttostr(ModalResult));
  end;
  frmPtDocSearch.Free;
end;

function TfrmNotes.GetNodeByIEN(ATree : TORTreeView; IEN:String): TORTreeNode;
//kt added 5/15
begin
  Result := ATree.FindPieceNode(IEN, U);  //kt 5/15
end;

procedure TfrmNotes.ChangeToNote(IEN : String; ADFN : String = '-1');
//kt 9/11 added
var Node: TORTreeNode;
begin
  Node := GetNodeByIEN(tvNotes,IEN);
  if Node <> nil then tvNotes.Selected := Node;  //<-- Effect changing note by simulating a notification click.
end;

procedure TfrmNotes.InsertSavedQuickNote(const DFN: string; NoteIEN: Int64; Signed: Boolean);
//kt //codex added entire procedure 12/7/26
var
  Info, Rows: TStringList;
  NoteID, Note: string;
  Context, HiddenCount, NoteIndex: Integer;
  Node, PreviousNode: TORTreeNode;
  PreviousRoot: TTreeNode;
  WasChanging: Boolean;
begin
  if (NoteIEN <= 0) or (DFN <> Patient.DFN) or FLoadingNotes or (tvNotes.Items.Count = 0) then begin
    Exit;
  end;
  Context := NC_UNSIGNED;
  if Signed then begin
    Context := NC_ALL;
    if FCurrentContext.Status <> IntToStr(NC_ALL) then begin
      Exit;
    end;
  end;
  NoteID := IntToStr(NoteIEN);
  Info := TStringList.Create;
  Rows := TStringList.Create;
  try
    GetNoteInfo(Info, NoteID);
    if (DFN <> Patient.DFN) or FLoadingNotes then begin
      Exit;
    end;
    if (Info.Count < 2) or not PieceEquals(Info[0], U, 1, '1') or
      not PieceEquals(Info[1], U, 1, NoteID) then begin
      InfoBox('The quick note was saved. Its details could not be loaded into the Notes tree.',
        'Quick note', MB_OK or MB_ICONWARNING);
      Exit;
    end;
    Note := Info[1];
    Info.Clear;
    SetPiece(Note, U, 14, IntToStr(Context));
    Info.Add(Note);
    HiddenCount := 0;
    FilterTitlesForHidden(Info, HiddenCount);
    if Signed and btnAdminDocs.Down then begin
      FilterTitlesForAdmin(Info, HiddenCount);
    end;
    if (Info.Count = 0) or (DFN <> Patient.DFN) or FLoadingNotes or
      (Signed and (FCurrentContext.Status <> IntToStr(NC_ALL))) then begin
      Exit;
    end;

    WasChanging := uChanging;
    uChanging := True;
    tvNotes.Items.BeginUpdate;
    try
      CreateListItemsForDocumentTree(Rows, Info, Context, FCurrentContext.GroupBy,
        FCurrentContext.TreeAscending, CT_NOTES, False);
      PreviousNode := tvNotes.FindPieceNode(NoteID, 1, U);
      Node := InsertNoteTreeRecord(Rows, NoteID, tvNotes, FCurrentContext);
      if Assigned(Node) then begin
        NoteIndex := NoteIndexOfIEN(NoteIEN);
        if NoteIndex < 0 then begin
          AddNoteRecord(Node.StringData);
        end else begin
          UpdateNoteRecordAt(NoteIndex, Node.StringData);
        end;
        if Signed and Assigned(PreviousNode) and (PreviousNode <> Node) then begin
          PreviousRoot := PreviousNode;
          while Assigned(PreviousRoot.Parent) do begin
            PreviousRoot := PreviousRoot.Parent;
          end;
          if PieceEquals(TORTreeNode(PreviousRoot).StringData, U, 1, IntToStr(NC_UNSIGNED)) then begin
            if tvNotes.Selected = PreviousNode then begin
              tvNotes.Selected := Node;
            end;
            KillDocTreeNode(PreviousNode);
          end;
        end;
      end;
    finally
      tvNotes.Items.EndUpdate;
      uChanging := WasChanging;
    end;
  finally
    Rows.Free;
    Info.Free;
  end;
end;

procedure TfrmNotes.ReloadNotes;
//kt added entire function 5/15
//kt //codex original --> var CurrentNoteIEN: integer;
var CurrentNoteIEN: Int64; //kt //codex 9/8/26
    CurrentNoteIENS : string;
    Node: TORTreeNode;
    Saved : boolean;
begin
  CurrentNoteIEN := ActiveEditIEN;  //kt
  if (CurrentNoteIEN>0) and (FromSingleNote=True) then exit;   //Don't update if from Single Note and Current Note is being edited  10/13/23

  CurrentNoteIENS := IntToStr(CurrentNoteIEN);
  if EditingNoteActive then begin  //kt
    SaveEditedNote(Saved);
    if Saved = false then exit;
  end;
  //kt //codex original --> LoadNotes;  //This should reload TV etc.
  LoadNotes(CurrentNoteIEN, CurrentNoteIEN <= 0); //kt //codex 9/8/26
  if CurrentNoteIEN <= 0 then Exit; //kt //codex 9/8/26
  Node := GetNodeByIEN(tvNotes,CurrentNoteIENS);
  if Node <> nil then begin
    //kt //codex original --> tvNotes.Selected := Node;
    if SelectNoteIDViaModel(CurrentNoteIENS) < 0 then Exit; //kt //codex 9/8/26
    //kt //codex original --> tvNotesDblClick(self);
    AutoEditCurrent; //kt //codex 9/8/26
  end;
end;

{
procedure TfrmNotes.TMG_CMDialogKey(var AMessage: TMessage);
//kt TEMP DEBUGGING FUNCTION!! REMOVE LATER... //kt
//kt NOTE: this fails to capture TAB key, which was the original hope...
var YouWantToInterceptTab  : boolean;
begin
  YouWantToInterceptTab := true;
  if AMessage.WParam = VK_TAB then begin
    ShowMessage('TAB key has been pressed in ' + ActiveControl.Name);
    if YouWantToInterceptTab then begin
      ShowMessage('TAB key will be eaten');
      AMessage.Result := 1;
    end else begin
      inherited;
    end;
  end else begin
    inherited;
  end;
end;
}

procedure TfrmNotes.UpdateFormForInput;
var
  idx, offset: integer;

begin
  if (not pnlWrite.Visible) or uInit.TimedOut then exit;

  if (frmFrame.WindowState = wsMaximized) then
    idx := GetSystemMetrics(SM_CXFULLSCREEN)
  else
    idx := GetSystemMetrics(SM_CXSCREEN);
  if idx > frmFrame.Width then
    idx := frmFrame.Width;

  offset := 5;
  if(MainFontSize <> 8) then
    offset := ResizeWidth(BaseFont, Font, offset);
  dec(idx, offset + 10);
  dec(idx, pnlLeft.Width);
  dec(idx, sptHorz.Width);
  dec(idx, cmdChange.Width);

  //Don't change Left. Let the anchor do it  elh   12/27/22  cmdChange.Left := idx;
end;

procedure TfrmNotes.RefreshImages();
var IsHTML: boolean;
begin
   IsHTML := uHTMLTools.IsHTML(FEditNote.Lines);
end;

function TfrmNotes.AllowSignature(ContextChanging : boolean=false): Boolean;    //kt.  //kt added ContextChanging : boolean 4/9/23
var
   Saved:boolean;
   RPCExists: boolean;
   RPCResult:string;
   RPCResultStr:TStringList;
begin
  RPCExists := frmFrame.CheckForRPC('TMG TIU NOTE CAN BE SIGNED');
  if RPCExists=False then begin
    Result := True;
    exit;
  end;
  SaveCurrentNote(Saved, ContextChanging);  //kt added ContextChanging.  Speed up save process
  //RPCResult :=
  RPCResultStr := TStringList.create();
  tCallV(RPCResultStr,'TMG TIU NOTE CAN BE SIGNED',[Patient.DFN,SelectedNoteIEN]);
  RPCResult := RPCResultStr.text;
  RPCResultStr.free;
  if piece(RPCResult,'^',1)='1' then begin
    Result := True;
    Exit;
  end;
  //Note: changing RPC so a 0 result allows the user to force a signature
  if piece(RPCResult,'^',1)='0' then begin
    if ContextChanging then begin    // 4/20/23 added if
      Result := False;
    end else begin
      Result := (messagedlg(piece(RPCResult,'^',2)+#13#10+#13#10+'Would you like to sign anyway?',mterror,[mbYes,mbNo],0)=mrYes);
    end;
    Exit;
  end;
  Result := False;
  if not ContextChanging then messagedlg(piece(RPCResult,'^',2),mterror,[mbOK],0);   // 4/20/23 added if
end;

procedure TfrmNotes.CheckForLock();    //kt
begin
  if SelectedNoteIEN > 0 then UnlockDocument(SelectedNoteIEN);
end;

procedure TfrmNotes.RotateAllImages(TIUIEN:string;Degrees:integer;var HTML:string);   //12/28/21
    function UniqueFilename(FolderPath,FileName : string) : string;
    var Index: integer;
        IndexStr : string;
        FileSuffix : string;
    begin
      FileSuffix := piece(FileName,'.',2);
      FileName := piece(FileName,'.',1);
      FileName := stringreplace(FileName,'_','',[rfReplaceAll,rfIgnoreCase]);
      index := 0;
      IndexStr := '';
      repeat
        Result := FolderPath + '\' + FileName + IndexStr + '.' + FileSuffix;
        inc(index);
        IndexStr := '_' + IntToStr(index);
      until not FileExists(Result);
    end;
var
  Piece:integer;
  FileName : string;
  FilePathName : string;
  TempFileName : string;
  CacheDir:string;
begin
  CacheDir := GetEnvironmentVariable('USERPROFILE')+'\.CPRS\Cache';
  Piece := 2;
  FileName := piece2(piece2(HTML,'src="',Piece),'"',1);
  repeat
    FileName := stringreplace(FileName,'/','\',[rfReplaceAll,rfIgnoreCase]);
    FileName := extractfilename(FileName);
    FilePathName := CacheDir+'\'+FileName;
    if fileexists(FilePathName) then begin
      TempFileName := UniqueFileName(CacheDir,FileName);
      RotateImage(FilePathName,TempFileName,Degrees);
      TempFileName := extractfilename(TempFileName);
      HTML := stringreplace(HTML,FileName,TempFileName,[rfReplaceAll,rfIgnoreCase]);
    end;
    piece := piece+1;
    FileName := piece2(piece2(HTML,'src="',Piece),'"',1);
  until FileName = '';
  HtmlViewer.Repaint;
end;

procedure TfrmNotes.RotateImage(FileName,NewFileName:string;Degrees: integer);    //12/28/21
    procedure AddFilter(IP : IImageProcess; Name : string; Index : integer=0);
    var  FilterID : WideString;
         v : OleVariant;
    begin
      v := Name;
      FilterID := IP.FilterInfos[v].FilterID;  //v has to be an OleVariant
      IP.Filters.Add(FilterID,Index);
    end;

    procedure SetProperty2(IP : IImageProcess; Name, Value : string; Index : integer=1);
    var  AProperty : IProperty;
         v : OleVariant;
    begin
      v := Name;
      AProperty := IP.Filters.Item[Index].Properties.Item[v]; //v has to be an OleVariant
      v := Value;
      AProperty.Value := v;  //v has to be an OleVariant
    end;

    procedure SetProperty(IP : IImageProcess; Name : String; Value : Integer; Index : integer=1);
    var ValueStr : string;
    begin
      ValueStr :=IntToStr(Value);
      SetProperty2(IP, Name, ValueStr, Index);
    end;

  var
    Image : IImageFile;
    ImageProcess : IImageProcess;

  begin
    While Degrees < 0 do Degrees := Degrees + 360;
    Image := CoImageFile.Create;
    ImageProcess := CoImageProcess.Create;
    Image.LoadFile(FileName);
    AddFilter(ImageProcess, 'RotateFlip');
    SetProperty(ImageProcess, 'RotationAngle', Degrees);
    Image := ImageProcess.Apply(Image);
    Image.SaveFile(NewFileName);

end;

procedure TfrmNotes.HtmlEditorClick(Sender: TObject);
var
   CursorPos: TPoint;
   HTMLElement: IHTMLElement;
   iHTMLDoc: IHtmlDocument2;
   MsgType:string;
   MsgVerb:TNoteVerbs;
   ItemIEN:string;
begin
  if Supports(HTMLEditor.Document, IHtmlDocument2, iHtmlDoc) then begin
     Windows.GetCursorPos(CursorPos);
     Windows.ScreenToClient(HtmlEditor.Handle,CursorPos);
     HtmlElement := iHtmlDoc.ElementFromPoint(CursorPos.X, CursorPos.Y);
     if HtmlElement<> NIL then begin
       MsgType := piece(piece(HTMLElement.toString,'^',1),':',2);  //trim out the about: and the command
       MsgVerb := nvNone;
       if MsgType='NoteSelect' then MsgVerb := nvNoteSelect;   //<--this needs to be changed to convert the string to a type or nvNone
       case MsgVerb of
         nvNoteSelect: begin
           ItemIEN := piece(HTMLElement.toString,'^',2);
           if pos(',',ItemIEN)>0 then begin
              //ItemIEN := SelectNote(ItemIEN);
              ViewNotes(ItemIEN);
              if ItemIEN='-1' then exit;
           end else begin
              ChangeToNote(ItemIEN);
           end;
         end;
       end;
    end;
  end;
end;

initialization
  SpecifyFormIsNotADialog(TfrmNotes);
  uPCEEdit := TPCEData.Create;
  uPCEShow := TPCEData.Create;
  TMGForcePlainTextEditMode := false;  //kt 12/27/12

finalization
  if (uPCEEdit <> nil) then uPCEEdit.Free; //CQ7012 Added test for nil
  if (uPCEShow <> nil) then uPCEShow.Free; //CQ7012 Added test for nil

end.
