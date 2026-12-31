unit fFrame;
{ This is the main form for the CPRS GUI.  It provides a patient-encounter-user framework
  which all the other forms of the GUI use. }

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



{$OPTIMIZATION OFF}                              // REMOVE AFTER UNIT IS DEBUGGED
{$WARN SYMBOL_PLATFORM OFF}
{$DEFINE CCOWBROKER}

{.$define debug}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, Tabs, ComCtrls,
  ExtCtrls, Menus, ActnList, StdCtrls, Buttons, ORFn, fPage, uConst, ORCtrls, Trpcb, //kt //codex 12/8/26
  OleCtrls, VERGENCECONTEXTORLib_TLB, ComObj, AppEvnts, fBase508Form,
  StrUtils, Variants, Types,   //eRx 9/4/12
  rTIU, math,                  //TMG
  uTMGEvent,                   //TMG  10/29/20
  Vcl.Themes,                  //TMG 8/25/26
  fImagePatientPhotoID, fTMGChartExporter, //kt
  VA508AccessibilityManager, RichEdit, rWVEHR, XUDsigS, SHDocVw, ImgList,
  System.UITypes,
  System.Contnrs,  //kt 7/30/26
  uDebugTools,  //kt 9/9/26
  //kt //codex original --> System.ImageList;
  System.ImageList, fSnapshotTab, System.Actions; //kt //codex 11/20/26

type
  TControlCracker = class(TControl);                  //kt-tabs 11/26/22
  TTabPageSide = (tpsUnspecified, tpsLeft, tpsRight); //kt-tabs 11/26/22
  TTabPageOpenMode = (tpoOpen=0, tpoClosed=1);        //kt-tabs 11/26/22
  TPageID = integer;                                  //kt-tabs 11/26/22  //NOTE: integer values defined to be same as CT_COVER, CT_PROBLEMS, etc., defined in uConst.pas
  TfrmFrame = class(TfrmBase508Form)
    pnlToolbar: TPanel;
    stsArea: TStatusBar;
    bvlPageTop: TBevel;
    bvlToolTop: TBevel;
    pnlPatient: TKeyClickPanel;
    lblPtName: TStaticText;
    lblPtSSN: TStaticText;
    lblPtAge: TStaticText;
    pnlVisit: TKeyClickPanel;
    lblPtLocation: TStaticText;
    lblPtProvider: TStaticText;
    mnuFrame: TMainMenu;
    mnuAction: TMenuItem; //kt //codex 12/8/26
    mnuEnterVitalSigns: TMenuItem; //kt //codex 12/8/26
    aclFrame: TActionList; //kt //codex 12/8/26
    actEnterVitalSigns: TAction; //kt //codex 12/8/26
    mnuFile: TMenuItem;
    mnuFileExit: TMenuItem;
    mnuFileOpen: TMenuItem;
    mnuFileReview: TMenuItem;
    Z1: TMenuItem;
    mnuFilePrint: TMenuItem;
    mnuEdit: TMenuItem;
    mnuEditUndo: TMenuItem;
    Z3: TMenuItem;
    mnuEditCut: TMenuItem;
    mnuEditCopy: TMenuItem;
    mnuEditPaste: TMenuItem;
    Z4: TMenuItem;
    mnuEditPref: TMenuItem;
    Prefs1: TMenuItem;
    mnu18pt1: TMenuItem;
    mnu14pt1: TMenuItem;
    mnu12pt1: TMenuItem;
    mnu10pt1: TMenuItem;
    mnu8pt: TMenuItem;
    mnu24pt1: TMenuItem;  //kt //codex 9/3/26
    mnuHelp: TMenuItem;
    mnuHelpContents: TMenuItem;
    mnuHelpTutor: TMenuItem;
    Z5: TMenuItem;
    mnuHelpAbout: TMenuItem;
    mnuTools: TMenuItem;
    mnuView: TMenuItem;
    mnuViewChart: TMenuItem;
    mnuChartReports: TMenuItem;
    mnuChartData: TMenuItem; //kt //codex 12/20/26
    mnuChartLabs: TMenuItem;
    mnuChartDCSumm: TMenuItem;
    mnuChartCslts: TMenuItem;
    mnuChartNotes: TMenuItem;
    mnuChartOrders: TMenuItem;
    mnuChartMeds: TMenuItem;
    mnuChartProbs: TMenuItem;
    mnuChartCover: TMenuItem;
    mnuHelpBroker: TMenuItem;
    mnuFileEncounter: TMenuItem;
    mnuViewDemo: TMenuItem;
    mnuViewPostings: TMenuItem;
    mnuHelpLists: TMenuItem;
    Z6: TMenuItem;
    mnuHelpSymbols: TMenuItem;
    mnuFileNext: TMenuItem;
    Z7: TMenuItem;
    mnuFileRefresh: TMenuItem;
    pnlPrimaryCare: TKeyClickPanel;
    lblPtCare: TStaticText;
    lblPtAttending: TStaticText;
    pnlReminders: TKeyClickPanel;
    imgReminder: TImage;
    mnuViewReminders: TMenuItem;
    anmtRemSearch: TAnimate;
    popCIRN: TPopupMenu;
    popCIRNSelectAll: TMenuItem;
    popCIRNSelectNone: TMenuItem;
    popCIRNClose: TMenuItem;
    mnuFilePrintSetup: TMenuItem;
    LabInfo1: TMenuItem;
    mnuFileNotifRemove: TMenuItem;
    Z8: TMenuItem;
    mnuToolsOptions: TMenuItem;
    mnuChartSurgery: TMenuItem;
    OROpenDlg: TOpenDialog;
    mnuFileResumeContext: TMenuItem;
    mnuFileResumeContextSet: TMenuItem;
    Useexistingcontext1: TMenuItem;
    mnuFileBreakContext: TMenuItem;
    pnlCCOW: TPanel;
    imgCCOW: TImage;
    pnlPatientSelected: TPanel;
    pnlNoPatientSelected: TPanel;
    pnlPostings: TKeyClickPanel;
    lblPtPostings: TStaticText;
    lblPtCWAD: TStaticText;
    mnuFilePrintSelectedItems: TMenuItem;
    popAlerts: TPopupMenu;
    mnuAlertContinue: TMenuItem;
    mnuAlertForward: TMenuItem;
    mnuAlertRenew: TMenuItem;
    AppEvents: TApplicationEvents;
    paVAA: TKeyClickPanel;
    mnuToolsGraphing: TMenuItem;
    laVAA2: TButton;
    laMHV: TButton;
    mnuViewInformation: TMenuItem;
    mnuViewVisits: TMenuItem;
    mnuViewPrimaryCare: TMenuItem;
    mnuViewMyHealtheVet: TMenuItem;
    mnuInsurance: TMenuItem;
    mnuViewFlags: TMenuItem;
    mnuViewRemoteData: TMenuItem;
    compAccessTabPage: TVA508ComponentAccessibility;
    pnlCVnFlag: TPanel;
    btnCombatVet: TButton;
    pnlFlag: TKeyClickPanel;
    lblFlag: TLabel;
    pnlRemoteData: TKeyClickPanel;
    pnlVistaWeb: TKeyClickPanel;
    lblVistaWeb: TLabel;
    pnlCIRN: TKeyClickPanel;
    lblCIRN: TLabel;
    mnuEditDemographics: TMenuItem;
    mnuPrintLabels: TMenuItem;
    mnuPrintAdmissionLabel: TMenuItem;
    ViewAuditTrail1: TMenuItem;
    N1: TMenuItem;    //eRx  9/4/12
    mnuEditRedo: TMenuItem;
    EPrescribing1: TMenuItem;
    N2: TMenuItem;
    pnlPatientImage: TPanel;    //kt added 4/14/14
    PatientImage: TImage;
    mnuBillableItems: TMenuItem;
    pnlTimer: TPanel;
    btnTimerReset: TButton;
    timerStopwatch: TTimer;
    popTimerMenu: TPopupMenu;
    mnuResetCounter: TMenuItem;
    mnuInsertTime: TMenuItem;
    mnuTeams: TMenuItem;
    N3: TMenuItem;
    mnuADT: TMenuItem;
    lblPtMHTC: TStaticText;
    DigitalSigningSetup1: TMenuItem;
    mnuChangeES: TMenuItem;
    mnuTMGTemp: TMenuItem;
    mnuLabText: TMenuItem;
    pnlSchedule: TKeyClickPanel;
    timSchedule: TTimer;
    timMessageHeartbeat: TTimer; //kt //codex 11/29/26
    mnuAnticoagulationTool: TMenuItem;
    timCheckSequel: TTimer;
    lblLoadSequelPat: TLabel;
    mnuUploadImages: TMenuItem;
    mnuExportChart: TMenuItem;
    mnuClosePatient: TMenuItem;
    mnuTestGraph: TMenuItem;
    mnuResetTimerSetting: TMenuItem;
    menuNurseNote: TMenuItem;
    mnuResetTimerPrompt: TMenuItem;
    mnuShowTodaysReport: TMenuItem;
    wbNoPatientSelected: TWebBrowser;
    mnuSendMessage: TMenuItem;
    mnuTaskEvent: TMenuItem;                                 //kt-tabs 11/26/22
    timHideSplitterHandle: TTimer;                           //kt-tabs 11/26/22
    ImageListSplitterHandle: TImageList;                     //kt-tabs 11/26/22
    btnSplitterHandle: TBitBtn;                              //kt-tabs 11/26/22
    mnuToggleSidePanel: TMenuItem;
    pnlMain: TPanel;                                         //kt-tabs 11/26/22
    frameLRSplitter: TSplitter;                              //kt-tabs 11/26/22
    pnlMainL: TPanel;                                        //kt-tabs 11/26/22
    pnlPageL: TPanel;                                        //kt-tabs 11/26/22
    sbtnFontSmaller: TSpeedButton;
    sbtnFontNormal: TSpeedButton;
    sbtnFontLarger: TSpeedButton;
    lstCIRNLocations: TORListBox;
    tabPageL: TTabControl;                                   //kt-tabs renamed.  Was tabPage
    tabPageR: TTabControl;                                   //kt-tabs 11/26/22
    pnlMainR: TPanel;                                        //kt-tabs 11/26/22
    pnlPageR: TPanel;
    timerCheckStopwatch: TTimer;
    menuPatientTask: TMenuItem;
    mnuAddSuspectCond: TMenuItem;
    timUpdateNoPat: TTimer;
    mnuExportHistory: TMenuItem;
    menuRecordsTask: TMenuItem;
    mnuQuickNotes: TMenuItem;
    mnuReminderNote: TMenuItem;
    mnuChangelog: TMenuItem;
    mnuConsultants: TMenuItem;
    procedure tabPageLChanging(Sender: TObject; var AllowChange: Boolean);
    procedure mnuConsultantsClick(Sender: TObject);
    procedure actEnterVitalSignsExecute(Sender: TObject); //kt //codex 12/8/26
    procedure actEnterVitalSignsUpdate(Sender: TObject); //kt //codex 12/8/26
    procedure mnuChangelogClick(Sender: TObject);
    procedure mnuReminderNoteClick(Sender: TObject);
    procedure menuRecordsTaskClick(Sender: TObject);
    procedure mnuExportHistoryClick(Sender: TObject);
    procedure timUpdateNoPatTimer(Sender: TObject);
    procedure wbNoPatientSelectedBeforeNavigate2(ASender: TObject; const pDisp: IDispatch; const URL, Flags,
      TargetFrameName, PostData, Headers: OleVariant; var Cancel: WordBool);
    procedure mnuAddSuspectCondClick(Sender: TObject);
    procedure menuPatientTaskClick(Sender: TObject);
    procedure timerCheckStopwatchTimer(Sender: TObject);
    procedure pnlMainRResize(Sender: TObject);                                        //kt-tabs 11/26/22
    procedure mnuToggleSidePanelClick(Sender: TObject);      //kt-tabs 11/26/22
    procedure timHideSplitterHandleTimer(Sender: TObject);   //kt-tabs 11/26/22
    procedure btnSplitterHandleClick(Sender: TObject);       //kt-tabs 11/26/22
    procedure frameLRSplitterMoved(Sender: TObject);         //kt-tabs 11/26/22
    procedure btnSplitterHandleMouseLeave(Sender: TObject);  //kt-tabs 11/26/22
    procedure btnSplitterHandleMouseEnter(Sender: TObject);  //kt-tabs 11/26/22
    procedure mnuTaskEventClick(Sender: TObject);
    procedure mnuSendMessageClick(Sender: TObject);
    procedure mnuShowTodaysReportClick(Sender: TObject);
    procedure mnuResetTimerPromptClick(Sender: TObject);
    procedure menuNurseNoteClick(Sender: TObject);
    procedure lblPtProviderClick(Sender: TObject);
    procedure mnuResetTimerSettingClick(Sender: TObject);
    procedure mnuTestGraphClick(Sender: TObject);
    procedure sbtnFontChangeClick(Sender: TObject);
    procedure mnuClosePatientClick(Sender: TObject);
    procedure mnuExportChartClick(Sender: TObject);
    procedure mnuInsertTimeClick(Sender: TObject);
    procedure mnuViewInsurancesClick(Sender: TObject);
    procedure mnuUploadImagesClick(Sender: TObject);
    procedure PatientImageMouseLeave(Sender: TObject);
    procedure PatientImageMouseEnter(Sender: TObject);
    procedure lblLoadSequelPatClick(Sender: TObject);
    procedure timCheckSequelTimer(Sender: TObject);
    procedure mnuAnticoagulationToolClick(Sender: TObject);
    //kt //codex original --> procedure pnlScheduleClick(Sender: TObject);
    procedure timScheduleTimer(Sender: TObject);
    procedure timMessageHeartbeatTimer(Sender: TObject); //kt //codex 11/29/26
    procedure mnuLabTextClick(Sender: TObject);
    procedure mnuTMGTempClick(Sender: TObject);
    procedure mnuChangeESClick(Sender: TObject);
    procedure mnuTeamsClick(Sender: TObject);
    procedure pnlTimerMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure timerStopwatchTimer(Sender: TObject);
    procedure btnTimerClick(Sender: TObject);
    procedure btnTimerResetClick(Sender: TObject);
    procedure mnuBillableItemsClick(Sender: TObject);
    procedure mnuOpenADTClick(Sender: TObject);
    procedure PatientImageClick(Sender: TObject);       //kt added 4/14/14
    procedure ViewAuditTrail1Click(Sender: TObject);    //kt 9/11
    procedure EPrescribing1Click(Sender: TObject);
    procedure tabPageChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure pnlPatientMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pnlPatientMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pnlVisitMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pnlVisitMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure mnuFileExitClick(Sender: TObject);
    procedure pnlPostingsMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pnlPostingsMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure mnuFontSizeClick(Sender: TObject);
    procedure mnuChartTabClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure mnuFileOpenClick(Sender: TObject);
    procedure mnuHelpBrokerClick(Sender: TObject);
    procedure mnuFileEncounterClick(Sender: TObject);
    procedure mnuViewPostingsClick(Sender: TObject);
    procedure mnuHelpAboutClick(Sender: TObject);
    procedure mnuFileReviewClick(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure mnuHelpListsClick(Sender: TObject);
    procedure ToolClick(Sender: TObject);
    procedure mnuEditClick(Sender: TObject);
    procedure mnuEditUndoClick(Sender: TObject);
    procedure mnuEditCutClick(Sender: TObject);
    procedure mnuEditCopyClick(Sender: TObject);
    procedure mnuEditPasteClick(Sender: TObject);
    procedure mnuHelpSymbolsClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure mnuFilePrintClick(Sender: TObject);
    procedure mnuGECStatusClick(Sender: TObject);
    procedure mnuFileNextClick(Sender: TObject);
    procedure pnlPrimaryCareMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pnlPrimaryCareMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pnlRemindersMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pnlRemindersMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pnlCIRNClick(Sender: TObject);
    procedure lstCIRNLocationsClick(Sender: TObject);
    procedure popCIRNCloseClick(Sender: TObject);
    procedure popCIRNSelectAllClick(Sender: TObject);
    procedure popCIRNSelectNoneClick(Sender: TObject);
    procedure mnuFilePrintSetupClick(Sender: TObject);
    procedure lstCIRNLocationsChange(Sender: TObject);
    procedure LabInfo1Click(Sender: TObject);
    procedure mnuFileNotifRemoveClick(Sender: TObject);
    procedure mnuToolsOptionsClick(Sender: TObject);
    procedure mnuFileRefreshClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormActivate(Sender: TObject);
    procedure pnlPrimaryCareEnter(Sender: TObject);
    procedure pnlPrimaryCareExit(Sender: TObject);
    procedure pnlPatientClick(Sender: TObject);
    procedure pnlVisitClick(Sender: TObject);
    procedure pnlPrimaryCareClick(Sender: TObject);
    procedure pnlRemindersClick(Sender: TObject);
    procedure pnlPostingsClick(Sender: TObject);
    procedure ctxContextorCanceled(Sender: TObject);
    procedure ctxContextorCommitted(Sender: TObject);
    procedure ctxContextorPending(Sender: TObject; const aContextItemCollection: IDispatch);
    procedure mnuFileBreakContextClick(Sender: TObject);
    procedure mnuFileResumeContextGetClick(Sender: TObject);
    procedure mnuFileResumeContextSetClick(Sender: TObject);
    procedure pnlFlagMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pnlFlagMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pnlFlagClick(Sender: TObject);
    procedure mnuFilePrintSelectedItemsClick(Sender: TObject);
    procedure mnuAlertRenewClick(Sender: TObject);
    procedure mnuAlertForwardClick(Sender: TObject);
    procedure pnlFlagEnter(Sender: TObject);
    procedure pnlFlagExit(Sender: TObject);
    procedure tabPageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure tabPageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure lstCIRNLocationsExit(Sender: TObject);
    procedure AppEventsActivate(Sender: TObject);
    procedure ScreenActiveFormChange(Sender: TObject);
    procedure AppEventsShortCut(var Msg: TWMKey; var Handled: Boolean);
    procedure mnuToolsGraphingClick(Sender: TObject);
    procedure pnlCIRNMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pnlCIRNMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure laMHVClick(Sender: TObject);
    procedure laVAA2Click(Sender: TObject);
    procedure ViewInfo(Sender: TObject);
    procedure mnuViewInformationClick(Sender: TObject);
    procedure compAccessTabPageCaptionQuery(Sender: TObject; var Text: string);
    procedure btnCombatVetClick(Sender: TObject);
    procedure pnlVistaWebClick(Sender: TObject);
    procedure pnlVistaWebMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pnlVistaWebMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure mnuEditRedoClick(Sender: TObject);
    procedure mnuEditDemographicsClick(Sender: TObject);                                                            //kt 9/11
    procedure tabPageDrawTab(Control: TCustomTabControl; TabIndex: Integer; const Rect: TRect; Active: Boolean); //kt 9/11
    procedure mnuPrintLabelsClick(Sender: TObject);                                                                //kt 9/11
    procedure mnuPrintAdmissionLabelClick(Sender: TObject);                                                        //kt 9/11
    procedure DigitalSigningSetup1Click(Sender: TObject);
  private
    //FProccessingNextClick : boolean;    //kt 8/28/12  moved to public for fNotes
    FJustEnteredApp : boolean;
    FCCOWInstalled: boolean;
    FCCOWContextChanging: boolean;
    FCCOWIconName: string;
    FCCOWDrivedChange: boolean;
    FCCOWBusy: boolean;
    FCCOWError: boolean;
    FNoPatientSelected: boolean;
    FPatientControlsCleared: Boolean; //kt //codex 11/16/26
    FPatientTransitionInProgress: Boolean; //kt //codex 11/16/26
    FRefreshing: boolean;
    FOpeningDirectPatient: Boolean; //kt //codex 11/16/26
    //kt //codex original --> FDirectOpenToNotes: Boolean; //kt //codex 11/16/26
    FClosing: boolean;
    FContextChanging: Boolean;
    FChangeSource: Integer;
    FCreateProgress: Integer;
    FEditCtrl: TCustomEdit;
    //kt FLastPage: TfrmPage;
    FLastPageL, FLastPageR: TfrmPage;  //kt-tabs 11/26/22
    FNoteSnapshots: TStringList; //kt //codex 11/20/26
    FSnapshotPatientDFN: string; //kt //codex 11/20/26
    FNextNoteSnapshot: Integer; //kt //codex 11/20/26
    FRightPanelNeedsAutoClosure: Boolean; //kt //codex 11/20/26
    FTabContextMenu: TPopupMenu; //kt //codex 11/20/26
    FTabContextSide: TTabPageSide; //kt //codex 11/20/26
    FTabContextPageID: Integer; //kt //codex 11/20/26
    FNextButtonL: Integer;
    FNextButtonR: Integer;
    FNextButtonActive: Boolean;
    FNextButtonBitmap: TBitmap;
    FNextButton: TBitBtn;
    FTerminate: Boolean;
    FTabChanged: TNotifyEvent;
    FOldActivate: TNotifyEvent;
    FOldActiveFormChange: TNotifyEvent;
    FECSAuthUser: Boolean;
    FFixedStatusWidth: integer;
    FPrevInPatient: Boolean;
    FFirstLoad:    Boolean;
    FFlagList: TStringList;
    FPrevPtID: string;
    FGraphFloatActive: boolean;
    FGraphContext: string;
    FDoNotChangeEncWindow: boolean;
    FOrderPrintForm: boolean;
    FReviewclick: boolean;
    FCtrlTabUsed: boolean;
    FDragAndDropFName : String;                           //kt 4/15/14
    bTimerOn : boolean;                                   //kt 4/14/15
    colorTimerOn : TColor;                                //kt 4/14/15
    colorTimerOnMax : TColor;                             //kt 4/17/15
    intTimerMaxTime : integer;                            //kt 4/17/15
    colorTimerPaused : Tcolor;                            //kt 4/14/15
    colorTimerOff : TColor;                               //kt 4/14/15
    OriginalPanelWindowProc :TWndMethod;                  //kt 4/16/14
    frmPatientPhotoID : TfrmPatientPhotoID;               //kt 7/10/18
    TMGInitialFontSize : integer;                         //kt 4/28/21
    FfrmPagesList : TStringList;                          //kt-tabs 11/26/22  //doesn't own objects
    FTabPages : array[tpsLeft..tpsRight] of TTabControl;  //kt-tabs 11/26/22
    FHoveredTab: array[tpsLeft..tpsRight] of Integer; //kt //codex 12/31/26 -- tab index plus one, or zero
    //kt original --> uTabList: TStringList;              //kt doc:  used as uTabList[TabIndex] = '<PageID>'  e.g. uTabList.IndexOf(CT_COVER) --> 0 (PageControl tab index 0 is CT_COVER)
    FTabList: array[tpsLeft..tpsRight] of TStringList;    //kt doc:  used as FTabList[ASide].string[] = <PageID>, and object FTabList[ASide].objects[] = <TabIndex>  e.g. FTabList[ASide].IndexOf(CT_NOTES) --> E.g. 5, FTabList[ASide].objects[5] is tab index of CT_NOTES)
    PnlPages : array[tpsLeft..tpsRight] of TPanel;        //kt-tabs 11/26/22
    FNextTabL, FLastTabL, FChangingTabL: Integer;         //kt-tabs 11/26/22
    FNextTabR, FLastTabR, FChangingTabR: Integer;         //kt-tabs 11/26/22
    FTabPageOpenMode : TTabPageOpenMode;                  //kt-tabs 11/26/22
    CPRSVer, TMGCustVer : string;                      //kt 12/7/26
    procedure TabHoverMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer); //kt //codex 12/31/26
    procedure TabHoverMouseLeave(Sender: TObject); //kt //codex 12/31/26
    procedure TabMoveOtherPaneClick(Sender: TObject); //kt //codex 11/20/26
    procedure CloseNoteSnapshot(Sender: TObject); //kt //codex 11/20/26
//kt //codex original -->     procedure RemoveNoteSnapshot(Page: TfrmNoteSnapshot; SelectReplacement: Boolean); //kt //codex 11/20/26
    procedure RemoveNoteSnapshot(Page: TfrmSnapshotTab; SelectReplacement: Boolean); //kt //codex 11/20/26
    procedure ClearNoteSnapshots; //kt //codex 11/20/26
    procedure frameLRSplitterMouseEnter(Sender: TObject); //kt-tabs 11/26/22
    procedure frameLRSplitterMouseLeave(Sender: TObject); //kt-tabs 11/26/22
    procedure PanelWindowProc(var Msg: TMessage);         //kt   4/16/14
    procedure RefreshFixedStatusWidth;
    procedure FocusApplicationTopForm;
    procedure AppActivated(Sender: TObject);
    procedure AppDeActivated(Sender: TObject);
    procedure AppException(Sender: TObject; E: Exception);
    function AllowContextChangeAll(var Reason: string):  Boolean;
    function CanOpenPatientByDFN(const NewDFN: string): Boolean; //kt //codex 11/16/26
    procedure NotifyContextChangeCancelledAll;  //kt added
    //kt //codex original --> procedure ClearPatient;
    procedure InitializePatientControls; //kt //codex 11/16/26
    procedure ClearClosedPatientHeader; //kt //codex 11/16/26
    procedure CleanupPatientControls; //kt //codex 11/16/26
    //kt //codex original --> procedure ClearPatientContext; //kt //codex 11/16/26
    procedure ClearPatientContext(ShowDashboard: Boolean = True); //kt //codex 11/16/26
    procedure FinishPatientTransition; //kt //codex 11/16/26
    procedure ChangeFont(NewFontSize: Integer);
    procedure LoadTabColors(ColorsList : TStringList);  //kt 9/11
    procedure SaveTabColors(ColorsList : TStringList);  //kt 9/11
    //kt //codex original --> procedure CreateTab(ASide: TTabPageSide; APageID: integer; ALabel: string; visible : boolean = true); //kt-tabs
    procedure CreateTab(ASide: TTabPageSide; APageID: integer; ALabel: string; AColor: TColor; visible : boolean = true); //kt //codex 12/31/26
    procedure tabPagesChange(ASide: TTabPageSide);                                        //kt-tabs
    procedure DetermineNextTab(ASide: TTabPageSide = tpsLeft);                            //kt-tabs
    function  GetLastTabs(Index : TTabPageSide) : integer;                                //kt-tabs
    procedure SetLastTabs(Index : TTabPageSide; value : integer);                         //kt-tabs
    function  GetNextTabs(Index : TTabPageSide) : integer;                                //kt-tabs
    procedure SetNextTab(Index : TTabPageSide; value : integer);                          //kt-tabs
    function  GetChangingTab(Index : TTabPageSide) : integer;                             //kt-tabs
    procedure SetChangingTab(Index : TTabPageSide; value : integer);                      //kt-tabs
    function  GetFLastPage(Index : TTabPageSide) : TFrmPage;                              //kt-tabs
    procedure SetFLastPage(Index : TTabPageSide; value : TFrmPage);                       //kt-tabs
    function  OtherPageSide(ASide : TTabPageSide) : TTabPageSide;                         //kt-tabs
    function  TabSide(ATabPage : TTabControl) : TTabPageSide;                             //kt-tabs;
    function  ExpandCommand(x: string): string;
    procedure FitToolbar;
    procedure LoadSizesForUser;
    procedure SaveSizesForUser;
    procedure LoadUserPreferences;
    procedure SaveUserPreferences;
    //procedure SwitchToPage0(NewForm: TfrmPage); overload;
    procedure SwitchToPage(ASide: TTabPageSide; NewForm: TfrmPage); overload; //kt-tabs
    procedure AddVitalsEntryToPageMenu(PageMenu: TMainMenu); //kt //codex 12/8/26
    function  TabIndexToPageID(ASide : TTabPageSide; TabIndex: Integer): TPageID;         //kt renamed.  Was TabToPageID() : integer;
    function TimeoutCondition: boolean;
    function GetTimedOut: boolean;
    procedure TimeOutAction;
    procedure SetUserTools;
    procedure SetDebugMenu;
    procedure SetupPatient(AFlaggedList : TStringList = nil);
    //procedure SetUpCIRN;
    procedure RemindersChanged(Sender: TObject);
    procedure ReportsOnlyDisplay;
    procedure UMInitiate(var Message: TMessage);   message UM_INITIATE;
    procedure UMNewOrder(var Message: TMessage);   message UM_NEWORDER;
    procedure UMStatusText(var Message: TMessage); message UM_STATUSTEXT;
    procedure UMShowPage(var Message: TMessage);   message UM_SHOWPAGE;
    procedure WMSetFocus(var Message: TMessage);   message WM_SETFOCUS;
    procedure WMSysCommand(var Message: TMessage); message WM_SYSCOMMAND;
    procedure UpdateECSParameter(var CmdParameter: string);
    function  ValidECSUser: boolean;
    procedure StartCCOWContextor;
    function  AllowCCOWContextChange(var CCOWResponse: UserResponse; NewDFN: string): boolean;
    procedure UpdateCCOWContext;
    procedure CheckHyperlinkResponse(aContextItemCollection: IDispatch; var HyperlinkReason: string);
    procedure CheckForDifferentPatient(aContextItemCollection: IDispatch; var PtChanged: boolean);
{$IFDEF CCOWBROKER}
    procedure CheckForDifferentUser(aContextItemCollection: IDispatch; var UserChanged: boolean);
{$ENDIF}
    //kt //codex original --> procedure HideEverything(AMessage: string = 'No patient is currently selected.');
    procedure HideEverything(AMessage: string = 'No patient is currently selected.'; ShowDashboard: Boolean = True); //kt //codex 11/16/26
    procedure ShowEverything;
    //function FindBestCCOWDFN(var APatientName: string): string;
    function FindBestCCOWDFN: string;
    procedure HandleCCOWError(AMessage: string);
    procedure SetUpNextButton;
    procedure SetUpResizeButtons;  //kt 4/28/21
    procedure NextButtonClick(Sender: TObject);
    procedure NextButtonMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ShowLetterWriterClick(Sender: TObject);                                                                     //kt 9/11 added
    procedure DrawTab(Control: TCustomTabControl; TabIndex: Integer; const Rect: TRect; Color : TColor; Active: Boolean); //kt 9/11 added
    procedure InsertFormLetterPrintingMenuItem(MenuFile : TMenuItem);                                                     //kt 9/11 added
    procedure CallERx(action: Integer);   //ERx 9/4/12
    procedure OpenChartByDFN(NewDFN:string);  //TMG 6/11/18
    procedure WMCopyData(var Msg : TWMCopyData) ; message WM_COPYDATA;  //TMG added 7/9/18
    function  MainSideTabWidthTarget(Mode: TTabPageOpenMode) : integer;           //kt-tabs
    //kt //codex original --> procedure SetTabOpenMode(Mode: TTabPageOpenMode);                   //kt-tabs 7/25/21
    procedure SetTabOpenMode(Mode: TTabPageOpenMode; SelectDefault: Boolean = True); //kt //codex 11/20/26
    procedure PositionSplitterHandle;                                   //kt-tabs  7/25/21
    function  ToggleTabPageOpenMode(Mode: TTabPageOpenMode) : TTabpageOpenMode; //kt-tabs  7/25/21
    procedure ResizeTabs(AutoFixSideTab: boolean = true);                       //kt-tabs 7/25/21
    property  NextTabs[Index : TTabPageSide] : integer read GetNextTabs write SetNextTab;   //kt-tabs
    property  LastTabPageID[Index : TTabPageSide] : integer read GetLastTabs write SetLastTabs;  //kt-tabs
    property  FLastPages[Index : TTabPageSide] : TFrmPage read GetFLastPage write SetFLastPage;  //kt-tabs
  public
    FProccessingNextClick : boolean;        //kt    8/28/12
    EnduringPtSelSplitterPos, frmFrameHeight, pnlPatientSelectedHeight: integer;
    TMGAbort : boolean;                    //kt 9/11 added
    WebServerIP : string;                  //kt 4/7/15
    WebServerPort: string;                 //kt 4/7/15
    EnduringPtSelColumns: string;
    NoteTitleDateFormat: string;           //tmg 7//25/19
    TurnOnUploads:boolean;                 //tmg  8/27/19
    StartTimer : integer;                  //TMG 11/2/21
    TabCtrlClicked: Boolean;               //kt-tabs 11/26/22  used in fProbs
    TabCtrlClickedSide : TTabPageSide;     //kt-tabs 11/26/22 -- When TabCtrlClicked = true, then this will show which side.
    ProbTabClicked: boolean;               //kt-tabs 11/26/22
    procedure WMDropFiles(var Msg: TMessage); message WM_DROPFILES;  //kt 4/15/14
    procedure SetBADxList;
    procedure PreparePatientChange(const NewDFN: string); //kt //codex 11/16/26
    procedure OpenNoteSnapshot(const HTML: string); //kt //codex 11/20/26
    procedure SetActiveTab(PageID: TPageID);
    function  GetActiveTab: TPageID;                                             //kt added 6/15
    function  CheckForRPC(RPCName: string): boolean;                             //kt 9/11
    procedure SelectChartTab(PageID : TPageID);  overload;                       //kt 12/10/20 //kt-tabs
    procedure SelectChartTab(ASide : TTabPageSide; PageID : TPageID);  overload; //kt-tabs
    procedure SelectChartTabByIndex(ASide : TTabPageSide; TabIndex : integer);   //kt-tabs
    function  PageIDToTabIndex(ASide : TTabPageSide; PageID : TPageID): Integer; //kt renamed.  Was: PageIDToTab()
    function  TabPageID(ASide : TTabPageSide = tpsUnspecified) : TPageID;        //kt-tabs 12/1/22
    function  TabPage(ASide : TTabPageSide = tpsUnspecified) : TTabControl;      //kt-tabs
    procedure PositionSideTabTextOrderDialog(Dialog : TForm);                            //kt-tabs
    procedure ShowHideChartTabMenus(AMenuItem: TMenuItem);
    procedure UpdatePtInfoOnRefresh;
    function  TabExists(APageID: TPageID): boolean;
    procedure DisplayEncounterText;
    function DLLActive: boolean;
    property ChangeSource:    Integer read FChangeSource;
    property CCOWContextChanging: Boolean read FCCOWContextChanging;
    property CCOWDrivedChange: Boolean  read FCCOWDrivedChange;
    property CCOWBusy: Boolean    read FCCOWBusy  write FCCOWBusy;
    property ContextChanging: Boolean read FContextChanging;
    property TimedOut:        Boolean read GetTimedOut;
    property Closing:         Boolean read FClosing;
    property OnTabChanged:    TNotifyEvent read FTabChanged write FTabChanged;
    property GraphFloatActive: boolean read FGraphFloatActive write FGraphFloatActive;
    property GraphContext: string read FGraphContext write FGraphContext;
    procedure ToggleMenuItemChecked(Sender: TObject);
    procedure SetUpCIRN;
    property DoNotChangeEncWindow: boolean read FDoNotChangeEncWindow write FDoNotChangeEncWindow;
    property OrderPrintForm: boolean read FOrderPrintForm write FOrderPrintForm;
    procedure SetATabVisibility(APageID: integer; Visible: boolean; ALabel:string='x'); //kt 9/11 added
    procedure SetWebTabsPerServer;                                                                   //kt 9/11 added
    procedure SetOneWebTabPerServer(WebTabNum: integer; URLMsg : string);                            //kt 9/11 added
    property ActiveTab : TPageID read GetActiveTab write SetActiveTab;                               //kt added 6/15
    property NoPatientSelected : boolean read FNoPatientSelected;                                    //kt added 11/16/20
    property  ChangingTabs[Index : TTabPageSide] : integer read GetChangingTab write SetChangingTab; //kt-tabs 11/26/22
    procedure ClickOneAppointment(Sender:TObject);                                                   //TMG added 1/24/22
    procedure OpenAPatient(NewDFN:string);                                                           //TMG added 1/24/22
    property TabPageOpenMode : TTabPageOpenMode read FTabPageOpenMode;                               //kt-tabs 1/16/23
    property LastPages[Index : TTabPageSide] : TFrmPage read GetFLastPage;                           //kt-tabs 1/16/23
    function PageName(APage : TFrmPage) : string;                                                    //kt-tabs 1/16/23
  end;

var
  frmFrame: TfrmFrame;
  //kt-tabs 12/4/22 moved into TfrmFram -- uTabList: TStringList;
  TabColorsEnabled : Boolean;                   //kt 9/11 added
  TabColorsList : TStringList;                  //kt 9/11 added
  TMGShuttingDownDueToCrash : boolean = FALSE;  //kt added 2/17
  NoPatientIDPhotoIcon : TBitmap;               //kt 4/14/14  NOTE: auto created in initialization section below.
  uRemoteType, uReportID, uLabRepID : string;
  FlaggedPTList: TStringList;
  ctxContextor : TContextorControl;
  //NextTab, LastTab, ChangingTab: Integer;
  uUseVistaWeb: boolean;
  PTSwitchRefresh: boolean = FALSE;  //flag for patient refresh or switch of patients
  //kt-tabs 11/26/22 moved into TfrmFrame -- ProbTabClicked: boolean = FALSE;
  //kt-tabs 11/26/22 moved into TfrmFrame --  TabCtrlClicked: Boolean = FALSE;  //used in fProbs
  DEAContext: Boolean = False;
  DelayReviewChanges: Boolean = False;


const
  PASSCODE = '_gghwn7pghCrOJvOV61PtPvgdeEU2u5cRsGvpkVDjKT_H7SdKE_hqFYWsUIVT1H7JwT6Yz8oCtd2u2PALqWxibNXx3Yo8GPcTYsNaxW' + 'ZFo8OgT11D5TIvpu3cDQuZd3Yh_nV9jhkvb0ZBGdO9n-uNXPPEK7xfYWCI2Wp3Dsu9YDSd_EM34nvrgy64cqu9_jFJKJnGiXY96Lf1ecLiv4LT9qtmJ-BawYt7O9JZGAswi344BmmCbNxfgvgf0gfGZea';
  TMG_ADD_PATIENT_RPC = 'TMG ADD PATIENT';  //kt 9/11 added

implementation

{$R *.DFM}
{$R sBitmaps}
{$R sRemSrch}

uses
  //kt //codex original --> MSHTML, ActiveX, //kt //codex 11/20/26
  ORNet, rCore, fPtSelMsg, fPtSel, fCover, fProbs, fMeds, fOrders, rOrders, fNotes, fConsults, fDCSumm,
  rMisc, Clipbrd, fLabs, fReports, rReports, fPtDemo, fEncnt, fPtCWAD, uCore, fAbout, fReview, fxBroker,
  fxLists, fxServer, ORSystem, fRptBox, fSplash, rODAllergy, uInit, fLabTests, fLabInfo,
  uReminders, fReminderTree, ORClasses, fDeviceSelect, fDrawers, fReminderDialog, ShellAPI, rVitals,
  fOptions, fGraphs, fGraphData, rTemplates, fSurgery, rSurgery, uEventHooks, uSignItems,
  fDefaultEvent, rECS, fIconLegend, uOrders, fPtSelOptns, DateUtils, uSpell, uOrPtf, fPatientFlagMulti,
  fAlertForward, UBAGlobals, fBAOptionsDiagnoses, UBACore, fOrdersSign, fOrdersRenew, fMHTest, uFormMonitor //kt //codex 11/29/26
  {$IFDEF CCOWBROKER}
  , CCOW_const
  {$ENDIF}
  , fLetterWriter, fSearchResults, fADT, fWebTab, fPtLabelPrint, fImages, uImages,
  fIntracarePtLbl, fPtAuditLog, fBillableItems,
  fPtHTMLDemo, fOptionsLists, uTMGUtil, VA508AccessibilityRouter, fOtherSchedule,
  VAUtils, uVA508CPRSCompatibility, fIVRoutes, frmEPrescribe, fPtDemoEdit, fESEdit,
  fPrintLocation, fTemplateEditor, fTemplateDialog, fCombatVet,
  ColorUtil,        //kt added
  uTMGOptions,      //kt added
  fSMSLabText,      //kt
  fSingleNote,      //kt
  fAnticoagulator,  //kt
  fGMV_InputLite, uGMV_Engine, //kt //codex 12/8/26
  uTMG_WM_API,      //kt
  fTest_RW_HTML,    //kt TEMP, KILL LATER...
  fMemoEdit,        //kt  testing purposes only can be removed later
  fViewLabPDF,      //tmg 12/7/21
  fConfirmTimer,    //tmg 11/2/21
  uHTMLTools,       //tmg 7/14/22
  fMessageDemo,     //tmg 9/20/22
  fTaskEvents,      //tmg 11/1/22
  fMailbox,         //kt
  uTMGMsg,          //kt //codex 11/29/26
  fUploadImages,    //kt
  fEncounterFrame,  //kt 4/2/23
  fDashboard,     //TMG   4/19/24
  fPopHealth,       //TMG 8/6/24
  fTopics,          //kt //codex 9/14/26
  fTableData, //kt //codex 12/20/26
  rTableData, //kt //codex 12/20/26
  fRxHistory,       //kt //codex 11/2/26
  fChartExportHistory,   //TMG 5/14/24
  fAddSuspectConditions,     //kt 3/19/24
  fChangeLog,         //TMG  10/15/24
  fConsultants,  //4/3/35
  fVit,          //kt 12/8/26
  fODDiet, fODMisc, fODGen, fODMedIn, fODMedOut, fODText, fODConsult, fODProc, fODRad,   //kt added line
  fODLab, fODBBank, fODMeds, fODMedIV, fODVitals, fODAuto, fOMNavA,                      //kt added line
  fOMSet, uODBase, rODMeds, fOMAction, fARTAllgy, fOMHTML, fODChild, fODMedNVA,          //kt added line
  fODChangeUnreleasedRenew;


var                                 //  RV 05/11/04
  IsRunExecuted: Boolean = FALSE;           //  RV 05/11/04
  tempFrmWebTab : TfrmWebTab;               //kt 9/11 added
  GraphFloat: TfrmGraphs;

const
  // TColor values use $00BBGGRR; comments show web-style RGB. //kt //codex 12/31/26
  TAB_COLOR_DASHBOARD = $00E8C99B; // #9BC9E8 //kt //codex 12/31/26
  TAB_COLOR_COVER     = $00B5DAB7; // #B7DAB5 //kt //codex 12/31/26
  TAB_COLOR_DATA      = $00DDC3D7; // #D7C3DD //kt //codex 12/31/26
  TAB_COLOR_ORDERS    = $00A8CFF1; // #F1CFA8 //kt //codex 12/31/26
  TAB_COLOR_MEDS      = $00B2B8EB; // #EBB8B2 //kt //codex 12/31/26
  TAB_COLOR_RXHISTORY = $00B1D7E4; // #E4D7B1 //kt //codex 12/31/26
  TAB_COLOR_NOTES     = $00E8D3A9; // #A9D3E8 //kt //codex 12/31/26
  TAB_COLOR_CONSULTS  = $00C3D8D7; // #D7D8C3 //kt //codex 12/31/26
  TAB_COLOR_SURGERY   = $00C3B2E1; // #E1B2C3 //kt //codex 12/31/26
  TAB_COLOR_LABS      = $00D3DDA8; // #A8DDD3 //kt //codex 12/31/26
  TAB_COLOR_IMAGING   = $00D8B8BD; // #BDB8D8 //kt //codex 12/31/26
  TAB_COLOR_REPORTS   = $00A9DBD8; // #D8DBA9 //kt //codex 12/31/26
  TAB_COLOR_TOPICS    = $00BBCEBE; // #BECEBB //kt //codex 12/31/26
  TAB_COLOR_PICS      = $00C9BEE8; // #E8BEC9 //kt //codex 12/31/26
  TAB_COLOR_POPHEALTH = $00CAAFC6; // #C6AFCA //kt //codex 12/31/26
  TAB_COLOR_SNAPSHOT  = $00DCBFAE; // #AEBFDC //kt //codex 12/31/26

  FCP_UPDATE  = 10;                             // form create about to check auto-update
  FCP_SETHOOK = 20;                             // form create about to set timeout hooks
  FCP_SERVER  = 30;                             // form create about to connect to server
  FCP_CHKVER  = 40;                             // form create about to check version
  FCP_OBJECTS = 50;                             // form create about to create core objects
  FCP_FORMS   = 60;                             // form create about to create child forms
  FCP_PTSEL   = 70;                             // form create about to select patient
  FCP_FINISH  = 99;                             // form create finished successfully

  TX_IN_USE     = 'VistA CPRS in use by: ';     // use same as with CPRSInstances in fTimeout
  TX_OPTION     = 'OR CPRS GUI CHART';
  TX_ECSOPT     = 'EC GUI CONTEXT';
  TX_PTINQ      = 'Retrieving demographic information...';
  TX_NOTIF_STOP = 'Stop processing notifications?';
  TC_NOTIF_STOP = 'Currently Processing Notifications';
  TX_UNK_NOTIF  = 'Unable to process the follow up action for this notification';
  TC_UNK_NOTIF  = 'Follow Up Action Not Implemented';
  TX_NO_SURG_NOTIF = 'This notification must be processed using the Surgery tab, ' + CRLF +
                     'which is not currently available to you.';
  TC_NO_SURG_NOTIF = 'Surgery Tab Not Available';
  TX_VER1       = 'This is version ';
  TX_VER2       = ' of CPRSChart.exe.';
  TX_VER3       = CRLF + 'The running server version is ';
  TX_VER_REQ    = ' version server is required.';
  TX_VER_OLD    = CRLF + 'It is strongly recommended that you upgrade.';
  TX_VER_OLD2   = CRLF + 'The program cannot be run until the client is upgraded.';
  TX_VER_NEW    = CRLF + 'The program cannot be run until the server is upgraded.';
  TC_VER        = 'Server/Client Incompatibility';
  TC_CLIERR     = 'Client Specifications Mismatch';

  SHOW_NOTIFICATIONS = True;

  TC_DGSR_ERR    = 'Remote Data Error';
  TC_DGSR_SHOW   = 'Restricted Remote Record';
  TC_DGSR_DENY   = 'Remote Access Denied';
  TX_DGSR_YESNO  = CRLF + 'Do you want to continue accessing this remote patient record?';

  TX_CCOW_LINKED   = 'Clinical Link On';
  TX_CCOW_CHANGING = 'Clinical link changing';
  TX_CCOW_BROKEN   = 'Clinical link broken';
  TX_CCOW_ERROR    = 'CPRS was unable to communicate with the CCOW Context Vault' + CRLF +
                     'CCOW patient synchronization will be unavailable for the remainder of this session.';
  TC_CCOW_ERROR    = 'CCOW Error';

function TfrmFrame.TimeoutCondition: boolean;
begin
  Result := (FCreateProgress < FCP_PTSEL);
end;

procedure TfrmFrame.timerCheckStopwatchTimer(Sender: TObject);
begin
  inherited;
  if IsJobStillActive = false then begin
    pnlTimer.Caption := '00:00';
    pnlTimer.Color := clBtnFace;
    timerStopwatch.enabled := False;
    timerCheckStopwatch.Enabled := False;
    pnlTimer.color := colorTimerOff;
    bTimerOn := False;
    //kt //codex original --> if uTMGOptions.ReadBool('ShowStoppedTimerMsg',false) = True then ShowMessage('Timer was stopped by another session.');
    if uTMGOptions.ReadBool('ShowStoppedTimerMsg', False) then begin //kt //codex 12/14/26 -- begin mod --
      StatusText('Timer was stopped by another session.');
    end; //kt //codex 12/14/26 -- end mod --
  end;
end;

procedure TfrmFrame.timerStopwatchTimer(Sender: TObject);
//kt 4/14/15
var
  Minutes,Seconds : integer;
  Time : Extended;
  Caption : String;
  Percent : integer;
begin
  inherited;
  Minutes := StrToInt(Piece(pnlTimer.Caption,':',1));
  Seconds := StrToInt(Piece(pnlTimer.Caption,':',2));
  Seconds := Seconds + 1;
  if Seconds > 59 then begin
    Seconds := 0;
    Minutes := Minutes + 1;
  end;
  if Minutes < 10 then Caption := '0';
  Caption := Caption + inttostr(Minutes)+':';
  if Seconds < 10 then Caption := Caption + '0';
  Caption := Caption + inttostr(Seconds);

  pnlTimer.Caption := Caption;
  Time := Minutes+(Seconds/60);
  Percent := Round(Time*100/intTimerMaxTime);
  if Percent>100 then Percent:=100;  //elh  11/17/20
  pnlTimer.Color := ColorBlend(colorTimerOnMax,colorTimerOn,Percent);
end;

procedure TfrmFrame.timScheduleTimer(Sender: TObject);
begin
  inherited;
  GetCurrentPatientLoad(pnlSchedule);
end;

procedure TfrmFrame.timMessageHeartbeatTimer(Sender: TObject);
//kt //codex added entire procedure 11/29/26
begin
  if FClosing or (csDestroying in ComponentState) or Application.Terminated
    or DLLActive or COMObjectActive then begin
    Exit;
  end;
  uTMGMsg.MessageHeartbeat;
end;

procedure TfrmFrame.timUpdateNoPatTimer(Sender: TObject);
var MessageArr:TStringList;
begin
  //kt //codex 12/8/26 -- prior code below --
  //kt //codex original -->   if pnlNoPatientSelected.Visible = False then begin
  //kt //codex original -->       timUpdateNoPat.enabled := False;
  //kt //codex original -->       exit;
  //kt //codex original -->   end;
  //kt //codex original -->   MessageArr := TStringList.Create();
  //kt //codex original -->   tCallV(MessageArr,'TMG CPRS NO PATIENT SELECTED',[User.DUZ]);
  //kt //codex original -->   WBLoadHTML(wbNoPatientSelected, MessageArr.TEXT);
  //kt //codex original -->   MessageArr.Free;
  //kt //codex original -->   wbNoPatientSelected.Visible := True; //kt //codex 11/16/26
  if FPatientTransitionInProgress or not FNoPatientSelected or not pnlNoPatientSelected.Visible then begin //kt //codex 12/8/26 -- begin mod --
    timUpdateNoPat.Enabled := False;
    Exit;
  end;
  MessageArr := TStringList.Create;
  try
    tCallV(MessageArr, 'TMG CPRS NO PATIENT SELECTED', [User.DUZ]);
    if FNoPatientSelected and not FPatientTransitionInProgress then begin
      WBLoadHTML(wbNoPatientSelected, MessageArr.Text);
      // WBLoadHTML processes messages, so a patient switch may have started.
      if FNoPatientSelected and not FPatientTransitionInProgress then begin
        wbNoPatientSelected.Visible := True;
      end;
    end;
  finally
    MessageArr.Free;
  end; //kt //codex 12/8/26 -- end mod --
end;

function TfrmFrame.GetTimedOut: boolean;
begin
  Result := uInit.TimedOut;
end;

procedure TfrmFrame.TimeOutAction;
var
  ClosingCPRS: boolean;

  procedure CloseCPRS;
  begin
    if ClosingCPRS then
      halt;
    try
      ClosingCPRS := TRUE; 
      Close;
    except
      halt;
    end;
  end;

begin
  ClosingCPRS := FALSE;
  try
    if bTimerOn then btnTimerResetClick(nil);    //10/15/24
    if assigned(frmOtherSchedule) then frmOtherSchedule.Close;
    if assigned (frmIVRoutes) then frmIVRoutes.Close;
    if frmFrame.DLLActive then begin //kt //codex 11/29/26
      //kt //codex original --> CloseVitalsDLL();
      CloseMHDLL(); //kt //codex 11/29/26
    end;
    CloseCPRS;
  except
    CloseCPRS;
  end;
end;

{ General Functions and Procedures }

procedure TfrmFrame.AppException(Sender: TObject; E: Exception);
var
  AnAddr: Pointer;
  ErrMsg: string;
begin
  Application.NormalizeTopMosts;
  if (E is EIntError) then begin
    ErrMsg := E.Message + CRLF +
              'CreateProgress: ' + IntToStr(FCreateProgress) + CRLF +
              'RPC Info: ' + RPCLastCall;
    if EExternal(E).ExceptionRecord <> nil then begin
      AnAddr := EExternal(E).ExceptionRecord^.ExceptionAddress;
      ErrMsg := ErrMsg + CRLF + 'Address was ' + IntToStr(Integer(AnAddr));
    end;
    ShowMsg(ErrMsg);
  end else if (E is EBrokerError) then begin
    Application.ShowException(E);
    FCreateProgress := FCP_FORMS;
    TMGShuttingDownDueToCrash := TRUE; //kt 2/17
    Close; //kt note: this will close application
  end else if (E is EOleException) then begin
    Application.ShowException(E);
    FCreateProgress := FCP_FORMS;
    TMGShuttingDownDueToCrash := TRUE; //kt 2/17
    Close; //kt note: this will close application
  end
  //kt 9/11 -- begin mod --
  else if (E is EInvalidOperation) then begin
    if E.Message = 'Cannot focus a disabled or invisible window' then begin
      i := 1; // do nothing
    end else Application.ShowException(E);
  end
  //kt 9/11 -- end mod --
  else Application.ShowException(E);
  Application.RestoreTopMosts;
end;

procedure TfrmFrame.btnCombatVetClick(Sender: TObject);
begin
  inherited;
  frmCombatVet := TfrmCombatVet.Create(frmFrame);
  frmCombatVet.ShowModal;
  frmCombatVet.Free;
end;

procedure TfrmFrame.btnTimerClick(Sender: TObject);
//kt added entire function  4/14/15
begin
  inherited;
  bTimerOn := (bTimerOn=False);
  timerStopwatch.enabled := bTimerOn;
  timerCheckStopwatch.Enabled := bTimerOn;
  if bTimerOn then begin
     pnlTimer.color := colorTimerOn;
     SaveEvent('',1);
  end else begin
     pnlTimer.color := colorTimerPaused;
     SaveEvent('',2);
  end;
end;

procedure TfrmFrame.btnTimerResetClick(Sender: TObject);
//kt added entire function   4/14/15
begin
  inherited;
  if bTimerOn=True then begin
    pnlTimer.SetFocus;
    SaveEvent('',2);
  end;
  pnlTimer.Caption := '00:00';
  pnlTimer.Color := clBtnFace;
  timerStopwatch.enabled := False;
  timerCheckStopwatch.Enabled := False;
  pnlTimer.color := colorTimerOff;
  bTimerOn := False;
end;

procedure TfrmFrame.NotifyContextChangeCancelledAll;
//kt added entire function.
{ Rationale is a situation that arises when user is editing a note,
 and note displays in TreeView in "note in progress" section.  If
 user starts to select a new patient, then note gets signed during
 AllowContextChangeAll(), but this doesn't cause notes to reload.
 If user then cancels out of selecting a new patient, then program
 configuration logic drops back to prior state.  But now we have a
 signed note in the wrong section.  So tabs need to be given notification
 that a new patient wasn't selected (which would have taken care of
 the problem), so they can take remedial action if needed. In case of
 Notes tab, reloading notes will solve the problem.
 NOTE: CCOW state is not restored here, but probably could be.
}
begin
  frmNotes.ContextChangeCancelled;
  { //below to be implemented as needed.
  frmCover.ContextChangeCancelled;
  frmProblems.ContextChangeCancelled;
  frmMeds.ContextChangeCancelled;
  frmOrders.ContextChangeCancelled;
  frmConsults.ContextChangeCancelled;
  frmDCSumm.ContextChangeCancelled;
  frmImages.ContextChangeCancelled;
  if Assigned(frmSurgery) then frmSurgery.ContextChangeCancelled;
  frmLabs.ContextChangeCancelled;
  frmReports.ContextChangeCancelled;
  frmGraphData.ContextChangeCancelled;
  TEPrescribeForm.ContextChangeCancelled;
  }
end;

function TfrmFrame.AllowContextChangeAll(var Reason: string): Boolean;
var
  Silent: Boolean;
begin
  if pnlNoPatientSelected.Visible then begin
    Result := True;
    exit;
  end;
  FContextChanging := True;
  Result := True;
  if COMObjectActive or SpellCheckInProgress or DLLActive then begin
    Reason := 'COM_OBJECT_ACTIVE';
    Result:= False;
  end;
  if Result then if Assigned(frmCover) then Result := frmCover.AllowContextChange(Reason);          //kt //codex 8/25/26
  if Result then if Assigned(frmProblems) then Result := frmProblems.AllowContextChange(Reason);    //kt //codex 8/25/26
  if Result then if Assigned(frmMeds) then Result := frmMeds.AllowContextChange(Reason);            //kt //codex 8/25/26
  if Result then if Assigned(frmOrders) then Result := frmOrders.AllowContextChange(Reason);        //kt //codex 8/25/26
  if Result then if Assigned(frmNotes) then Result := frmNotes.AllowContextChange(Reason);          //kt //codex 8/25/26
  if Result then if Assigned(frmConsults) then Result := frmConsults.AllowContextChange(Reason);    //kt //codex 8/25/26
  if Result then if Assigned(frmDCSumm) then Result := frmDCSumm.AllowContextChange(Reason);        //kt //codex 8/25/26
  if Result then if Assigned(frmImages) then Result := frmImages.AllowContextChange(Reason);        //kt 9/11 added //kt //codex 8/25/26
  if Result then if Assigned(frmSurgery) then Result := frmSurgery.AllowContextChange(Reason);;
  if Result then if Assigned(frmLabs) then Result := frmLabs.AllowContextChange(Reason);            //kt //codex 8/25/26
  if Result then if Assigned(frmReports) then Result := frmReports.AllowContextChange(Reason);      //kt //codex 8/25/26
  if Result and Assigned(frmImagingReports) then begin //kt //codex 11/17/26
    Result := frmImagingReports.AllowContextChange(Reason); //kt //codex 11/17/26
  end; //kt //codex 11/17/26
  if Result then if Assigned(frmGraphData) then Result := frmGraphData.AllowContextChange(Reason);  //kt //codex 8/25/26
  if Result then if Assigned(frmTopics) then Result := frmTopics.AllowContextChange(Reason);        //kt //codex 9/29/26
  if Result then if Assigned(frmRxHistory) then Result := frmRxHistory.AllowContextChange(Reason);  //kt //codex 11/2/26
  if (not User.IsReportsOnly) then begin
    if Result and Changes.RequireReview then begin //Result := ReviewChanges(TimedOut);
      case BOOLCHAR[FCCOWContextChanging] of
        '1': begin
               if Changes.RequireReview then
                 begin
                   Reason := 'Items will be left unsigned.';
                   Result := False;
                 end
               else
                 Result := True;
             end;
        '0': begin
               Silent := (TimedOut) or (Reason = 'COMMIT');
               // EDDIE COMMENTED FOR TEST   if frmNotes.AllowSignature(true)=False then exit;  //FPG for Intracare 2/10/15
               if frmNotes.AllowSignature(true)=False then Silent := true;  //kt 4/20/23
               Result := ReviewChanges(Silent);
             end;
      end; //case
    end;
  end;
  if Result then Result := TEPrescribeForm.AllowContextChange(reason);  //eRx  9/4/12
  if Result then if Assigned(frmSingleNote) then Result := frmSingleNote.AllowContextChange(Reason);  //kt 2/10  if Assigned(frmViewLabPDF) then frmViewLabPDF.close;
  

  FContextChanging := False;
end;

//kt //codex original 11/16/26
//kt //codex original --> procedure TfrmFrame.ClearPatient;
//kt //codex original --> { call all pages to make sure patient related information is cleared (when switching patients) }
//kt //codex original --> var
//kt //codex original -->   ASide : TTabPageSide;  //kt-tabs 11/26/22
//kt //codex original --> begin
//kt //codex original -->   //if frmFrame.Timedout then Exit; // added to correct Access Violation when "Refresh Patient Information" selected
//kt //codex original -->   lblPtName.Caption     := '';
//kt //codex original -->   lblPtSSN.Caption      := '';
//kt //codex original -->   lblPtAge.Caption      := '';
//kt //codex original -->   pnlPatient.Caption    := '';
//kt //codex original -->   PatientImage.Picture.Bitmap.Assign(NoPatientIDPhotoIcon);  //kt  4/15/14
//kt //codex original -->   lblPtCWAD.Caption     := '';
//kt //codex original -->   if DoNotChangeEncWindow = false then begin
//kt //codex original -->     lblPtLocation.Caption := 'Visit Not Selected';
//kt //codex original -->     //TMG changed "Current Provider" to "Current PCP" original line -> lblPtProvider.Caption := 'Current Provider Not Selected';
//kt //codex original -->     lblPtProvider.Caption := 'Current PCP Not Selected';  //TMG 9/7/18
//kt //codex original -->     pnlVisit.Caption      := lblPtLocation.Caption + CRLF + lblPtProvider.Caption;
//kt //codex original -->   end;
//kt //codex original -->   lblPtCare.Caption     := sCallV('TMG CPRS GET NEXT APPOINTMENT',[Patient.DFN,'0']);  //Primary Care Team Unassigned
//kt //codex original -->   lblPtAttending.Caption := sCallV('TMG CPRS GET NEXT APPOINTMENT',[Patient.DFN,'1']);  //Primary Care Team Unassigned;
//kt //codex original -->   lblPtMHTC.Caption := '';
//kt //codex original -->   pnlPrimaryCare.Caption := lblPtCare.Caption + ' ' + lblPtAttending.Caption + ' ' + lblPtMHTC.Caption;
//kt //codex original -->   pnlPrimaryCare.Hint := lblPtCare.Caption;
//kt //codex original -->   frmCover.ClearPtData;
//kt //codex original -->   frmProblems.ClearPtData;
//kt //codex original -->   //kt //codex original --> frmMeds.ClearPtData;
//kt //codex original -->   if Assigned(frmMeds) then frmMeds.ClearPtData;  //kt //codex 8/25/26
//kt //codex original -->   frmOrders.ClearPtData;
//kt //codex original -->   frmNotes.ClearPtData;
//kt //codex original -->   frmConsults.ClearPtData;
//kt //codex original -->   //kt //codex original --> frmDCSumm.ClearPtData;
//kt //codex original -->   if Assigned(frmDCSumm) then frmDCSumm.ClearPtData;  //kt //codex 8/25/26
//kt //codex original -->   if Assigned(frmSurgery) then frmSurgery.ClearPtData;
//kt //codex original -->   frmLabs.ClearPtData;
//kt //codex original -->   frmGraphData.ClearPtData;
//kt //codex original -->   frmReports.ClearPtData;
//kt //codex original -->   if Assigned(frmTopics) then frmTopics.ClearPtData;  //kt //codex 9/14/26
//kt //codex original -->   if Assigned(frmRxHistory) then frmRxHistory.ClearPtData;  //kt //codex 11/2/26
//kt //codex original -->   for ASide := tpsLeft to tpsRight do SelectChartTab(ASide, CT_NOPAGE);  // to make sure DisplayPage gets called  //kt-tabs
//kt //codex original -->   //kt-tabs end mod
//kt //codex original -->   ClearReminderData;
//kt //codex original -->   SigItems.Clear;
//kt //codex original -->   Changes.Clear;
//kt //codex original -->   lstCIRNLocations.Clear;
//kt //codex original -->   ClearFlag;
//kt //codex original -->   if Assigned(FlagList) then FlagList.Clear;
//kt //codex original -->   HasFlag := False;
//kt //codex original -->   HidePatientSelectMessages;
//kt //codex original -->   if (GraphFloat <> nil) and GraphFloatActive then
//kt //codex original -->   with GraphFloat do begin
//kt //codex original -->     Initialize;
//kt //codex original -->     DisplayData('top');
//kt //codex original -->     DisplayData('bottom');
//kt //codex original -->     //GtslCheck.Clear;
//kt //codex original -->     Caption := 'CPRS Graphing - Patient: ' + MixedCase(Patient.Name);
//kt //codex original -->   end;
//kt //codex original -->   if frmFrame.TimedOut then begin
//kt //codex original -->     infoBox('CPRS has encountered a serious problem and is unable to display the selected patient''s data. '
//kt //codex original -->             + 'To prevent patient safety issues, CPRS is shutting down. Shutting down and then restarting CPRS will correct the problem, and you may continue working in CPRS.'
//kt //codex original -->              + CRLF + CRLF + 'Please report all occurrences of this problem by contacting your CPRS Help Desk.', 'CPRS Error', MB_OK);
//kt //codex original -->     TMGShuttingDownDueToCrash := TRUE; //kt 2/17
//kt //codex original -->     frmFrame.Close;
//kt //codex original -->   end;
//kt //codex original --> end;
//kt //codex original -->
procedure TfrmFrame.InitializePatientControls;
//kt //codex added entire procedure 11/16/26
begin
  if Patient.DFN <> '' then begin
    lblPtCare.Caption := sCallV('TMG CPRS GET NEXT APPOINTMENT',[Patient.DFN,'0']);
    lblPtAttending.Caption := sCallV('TMG CPRS GET NEXT APPOINTMENT',[Patient.DFN,'1']);
    pnlPrimaryCare.Caption := lblPtCare.Caption + ' ' + lblPtAttending.Caption + ' ' + lblPtMHTC.Caption;
    pnlPrimaryCare.Hint := lblPtCare.Caption;
    if Assigned(frmNotes) then begin
      frmNotes.InitializePatientData;
    end;
    if Assigned(frmGraphData) then begin
      frmGraphData.InitializePatientData;
    end;
    ReloadTableDiscreteEntries(Patient.DFN); //kt //codex 12/20/26
  end;
  if frmFrame.TimedOut then begin
    infoBox('CPRS has encountered a serious problem and is unable to display the selected patient''s data. '
            + 'To prevent patient safety issues, CPRS is shutting down. Shutting down and then restarting CPRS will correct the problem, and you may continue working in CPRS.'
             + CRLF + CRLF + 'Please report all occurrences of this problem by contacting your CPRS Help Desk.', 'CPRS Error', MB_OK);
    TMGShuttingDownDueToCrash := TRUE;
    frmFrame.Close;
  end;
end;

procedure TfrmFrame.ClearClosedPatientHeader;
//kt //codex added entire procedure 11/16/26
begin
  lblPtName.Caption := 'No Patient Selected';
  lblPtSSN.Caption := '';
  lblPtAge.Caption := '';
  pnlPatient.Caption := '';
  pnlPatient.Color := clInfoBk;
  pnlPatient.Font.Color := clInfoBk;
  PatientImage.Picture.Bitmap.Assign(NoPatientIDPhotoIcon);
  lblPtLocation.Caption := 'Visit Not Selected';
  lblPtProvider.Caption := 'Current PCP Not Selected';
  pnlVisit.Caption := lblPtLocation.Caption + CRLF + lblPtProvider.Caption;
  lblPtCare.Caption := '';
  lblPtAttending.Caption := '';
  lblPtMHTC.Caption := '';
  pnlPrimaryCare.Caption := '';
  pnlPrimaryCare.Hint := '';
  lblPtCWAD.Caption := '';
  lblPtPostings.Caption := 'No Postings';
  pnlPostings.Caption := lblPtPostings.Caption;
  btnCombatVet.Caption := '';
  btnCombatVet.Visible := False;
  pnlFlag.Enabled := False;
  lblFlag.Enabled := False;
  lblFlag.Font.Color := clBtnFace;
  laVAA2.Caption := '';
  laVAA2.Hint := '';
  laMHV.Caption := '';
  laMHV.Hint := '';
  paVAA.Visible := False;
  lstCIRNLocations.Visible := False;
  pnlCIRN.Hint := '';
  lblCIRN.Enabled := False;
  pnlCIRN.TabStop := False;
  //kt //codex original --> pnlTimer.Caption := '00:00';
  //kt //codex original --> pnlTimer.Color := colorTimerOff;
end;

//kt //codex original --> constructor TfrmNoteSnapshot.CreateSnapshot(AOwner: TComponent; AParent: TWinControl; const HTML: string; OnCloseClick: TNotifyEvent);
//kt //codex original --> //kt //codex added entire procedure 11/20/26
//kt //codex original --> var
//kt //codex original -->   //kt //codex original --> BottomPanel: TPanel;
//kt //codex original -->   BottomPanel, SnapshotBanner: TPanel; //kt //codex 11/20/26
//kt //codex original -->   CloseButton: TButton;
//kt //codex original --> begin
//kt //codex original -->   inherited CreateNew(AOwner);
//kt //codex original -->   BorderStyle := bsNone;
//kt //codex original -->   Parent := AParent;
//kt //codex original -->   Align := alClient;
//kt //codex original -->   Visible := False;
//kt //codex original -->   FPendingHTML := HTML;
//kt //codex original -->   FHasPendingHTML := True;
//kt //codex original -->   SnapshotBanner := TPanel.Create(Self); //kt //codex 11/20/26
//kt //codex original -->   SnapshotBanner.Parent := Self; //kt //codex 11/20/26
//kt //codex original -->   SnapshotBanner.Align := alTop; //kt //codex 11/20/26
//kt //codex original -->   SnapshotBanner.Height := 32; //kt //codex 11/20/26
//kt //codex original -->   SnapshotBanner.ParentBackground := False; //kt //codex 11/20/26
//kt //codex original -->   SnapshotBanner.Color := $00D7EDFF; //kt //codex 11/20/26
//kt //codex original -->   SnapshotBanner.Font.Color := clMaroon; //kt //codex 11/20/26
//kt //codex original -->   SnapshotBanner.Font.Style := [fsBold]; //kt //codex 11/20/26
//kt //codex original -->   SnapshotBanner.Caption := 'SNAPSHOT - VIEW ONLY'; //kt //codex 11/20/26
//kt //codex original -->   BottomPanel := TPanel.Create(Self);
//kt //codex original -->   BottomPanel.Parent := Self;
//kt //codex original -->   BottomPanel.Align := alBottom;
//kt //codex original -->   BottomPanel.Height := 40;
//kt //codex original -->   CloseButton := TButton.Create(Self);
//kt //codex original -->   CloseButton.Parent := BottomPanel;
//kt //codex original -->   CloseButton.Caption := 'Close';
//kt //codex original -->   CloseButton.SetBounds(8, 7, 90, 26);
//kt //codex original -->   CloseButton.OnClick := OnCloseClick;
//kt //codex original -->   FBrowser := TWebBrowser.Create(Self);
//kt //codex original -->   TWinControl(FBrowser).Parent := Self;
//kt //codex original -->   FBrowser.Align := alClient;
//kt //codex original -->   FBrowser.OnDocumentComplete := BrowserDocumentComplete;
//kt //codex original --> end;
//kt //codex original -->
//kt //codex original --> procedure TfrmNoteSnapshot.LoadSnapshot;
//kt //codex original --> //kt //codex added entire procedure 11/20/26
//kt //codex original --> begin
//kt //codex original -->   FBrowser.Navigate('about:blank');
//kt //codex original --> end;
//kt //codex original -->
//kt //codex original --> procedure TfrmNoteSnapshot.BrowserDocumentComplete(ASender: TObject; const pDisp: IDispatch; const URL: OleVariant);
//kt //codex original --> //kt //codex added entire procedure 11/20/26
//kt //codex original --> var
//kt //codex original -->   WebDoc: IHTMLDocument2;
//kt //codex original -->   Content: OleVariant;
//kt //codex original -->   HTML: string;
//kt //codex original --> begin
//kt //codex original -->   if not FHasPendingHTML or not Assigned(FBrowser.Document) then begin
//kt //codex original -->     Exit;
//kt //codex original -->   end;
//kt //codex original -->   FHasPendingHTML := False;
//kt //codex original -->   HTML := FPendingHTML;
//kt //codex original -->   FPendingHTML := '';
//kt //codex original -->   WebDoc := FBrowser.Document as IHTMLDocument2;
//kt //codex original -->   Content := VarArrayCreate([0, 0], varVariant);
//kt //codex original -->   Content[0] := HTML;
//kt //codex original -->   WebDoc.write(PSafeArray(TVarData(Content).VArray));
//kt //codex original -->   WebDoc.close;
//kt //codex original -->   if Assigned(WebDoc.body) then begin
//kt //codex original -->     WebDoc.body.setAttribute('contentEditable', 'false', 0);
//kt //codex original -->     WebDoc.body.style.cssText := WebDoc.body.style.cssText + //kt //codex 11/20/26
//kt //codex original -->       ';background-image:url(data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCA5MDAgNTAwIj48ZyB0cmFuc2Zvcm09InJvdGF0ZSgtMjUgNDUwIDI1MCkiIHRleHQtYW5jaG9yPSJtaWRkbGUiIGZvbnQtZmFtaWx5PSJBcmlhbCxzYW5zLXNlcmlmIiBmb250LXdlaWdodD0iYm9sZCIgZmlsbD0iIzkwMzAyMCIgZmlsbC1vcGFjaXR5PSIwLjEyIj48dGV4dCB4PSI0NTAiIHk9IjI1MCIgZm9udC1zaXplPSIxMTAiPlNOQVBTSE9UPC90ZXh0Pjx0ZXh0IHg9IjQ1MCIgeT0iMzI1IiBmb250LXNpemU9IjUwIj5WSUVXIE9OTFk8L3RleHQ+PC9nPjwvc3ZnPg==);' + //kt //codex 11/20/26
//kt //codex original -->       'background-repeat:no-repeat;background-position:center center;' + //kt //codex 11/20/26
//kt //codex original -->       'background-attachment:fixed;background-size:80% auto;'; //kt //codex 11/20/26
//kt //codex original -->   end;
//kt //codex original --> end;
//kt //codex original -->

procedure TfrmFrame.OpenNoteSnapshot(const HTML: string);
//kt //codex added entire procedure 11/20/26
var
  //kt //codex original --> SourceSide, DestSide: TTabPageSide;
  SourceSide, DestSide, Side: TTabPageSide; //kt //codex 11/22/26
//kt //codex original -->   Page: TfrmNoteSnapshot;
  Page: TfrmSnapshotTab; //kt //codex 11/20/26
  ID, Index: Integer;
begin
  if not Assigned(FNoteSnapshots) or (Patient.DFN = '') then begin
    Exit;
  end;
  if (FNoteSnapshots.Count > 0) and (FSnapshotPatientDFN <> Patient.DFN) then begin
    ClearNoteSnapshots;
  end;
  FSnapshotPatientDFN := Patient.DFN;
  if FLastPages[tpsLeft] = frmNotes then begin
    SourceSide := tpsLeft;
  end else if FLastPages[tpsRight] = frmNotes then begin
    SourceSide := tpsRight;
  end else begin
    Exit;
  end;
  DestSide := OtherPageSide(SourceSide);
  if (DestSide = tpsRight) and (FTabPageOpenMode = tpoClosed) then begin
    SetTabOpenMode(tpoOpen);
    ResizeTabs(False);
    FRightPanelNeedsAutoClosure := True; //kt //codex 11/20/26
  end;
  Inc(FNextNoteSnapshot);
  ID := FNextNoteSnapshot;
//kt //codex original -->   Page := TfrmNoteSnapshot.CreateSnapshot(Self, PnlPages[DestSide], HTML, CloseNoteSnapshot);
  Page := TfrmSnapshotTab.CreateSnapshot(Self, PnlPages[DestSide], HTML, CloseNoteSnapshot); //kt //codex 11/20/26
  Page.PageID := ID;
  try
    FNoteSnapshots.AddObject(IntToStr(ID), Page);
    //kt //codex original --> Index := FTabPages[DestSide].Tabs.Count;
    //kt //codex original --> FTabList[DestSide].AddObject(IntToStr(ID), Pointer(Index));
    //kt //codex original --> FTabPages[DestSide].Tabs.Add('Snapshot ' + IntToStr(ID - 10000));
    for Side := tpsLeft to tpsRight do begin //kt //codex 11/22/26
      Index := FTabPages[Side].Tabs.Count; //kt //codex 11/22/26
      FTabList[Side].AddObject(IntToStr(ID), Pointer(Index)); //kt //codex 11/22/26
      FTabPages[Side].Tabs.Add('Snapshot ' + IntToStr(ID - 10000)); //kt //codex 11/22/26
    end; //kt //codex 11/22/26
    Page.LoadSnapshot;
    SelectChartTab(DestSide, ID);
  except
    RemoveNoteSnapshot(Page, True);
    raise;
  end;
end;

procedure TfrmFrame.CloseNoteSnapshot(Sender: TObject);
//kt //codex added entire procedure 11/20/26
var
//kt //codex original -->   Page: TfrmNoteSnapshot;
  Page: TfrmSnapshotTab; //kt //codex 11/20/26
  CloseRightPanel: Boolean; //kt //codex 11/20/26
begin
//kt //codex original -->   if not (Sender is TControl) or not (TControl(Sender).Owner is TfrmNoteSnapshot) then begin
  if not (Sender is TControl) or not (TControl(Sender).Owner is TfrmSnapshotTab) then begin //kt //codex 11/20/26
    Exit;
  end;
//kt //codex original -->   Page := TfrmNoteSnapshot(TControl(Sender).Owner);
  Page := TfrmSnapshotTab(TControl(Sender).Owner); //kt //codex 11/20/26
  CloseRightPanel := FRightPanelNeedsAutoClosure and Assigned(FNoteSnapshots) and (FNoteSnapshots.Count = 1); //kt //codex 11/20/26
  if CloseRightPanel then begin //kt //codex 11/20/26
    FRightPanelNeedsAutoClosure := False; //kt //codex 11/20/26
  end; //kt //codex 11/20/26
  //kt //codex original --> RemoveNoteSnapshot(Page, True);
  //kt //codex original --> RemoveNoteSnapshot(Page, not CloseRightPanel); //kt //codex 11/20/26
  RemoveNoteSnapshot(Page, not CloseRightPanel or (FLastPages[tpsLeft] = Page)); //kt //codex 11/22/26
  if CloseRightPanel and (FTabPageOpenMode = tpoOpen) then begin //kt //codex 11/20/26
    SetTabOpenMode(tpoClosed); //kt //codex 11/20/26
    ResizeTabs(False); //kt //codex 11/20/26
  end; //kt //codex 11/20/26
end;

//kt //codex original --> procedure TfrmFrame.RemoveNoteSnapshot(Page: TfrmNoteSnapshot; SelectReplacement: Boolean);
procedure TfrmFrame.RemoveNoteSnapshot(Page: TfrmSnapshotTab; SelectReplacement: Boolean); //kt //codex 11/20/26
//kt //codex added entire procedure 11/20/26
var
  Side: TTabPageSide;
  Index, I, OldIndex, Replacement, SelectedID: Integer;
  WasActive: Boolean;
begin
  if not Assigned(Page) or not Assigned(FNoteSnapshots) then begin
    Exit;
  end;
  for Side := tpsLeft to tpsRight do begin
    Index := PageIDToTabIndex(Side, Page.PageID);
    if Index < 0 then begin
      Continue;
    end;
    SelectedID := TabPageID(Side);
    WasActive := FLastPages[Side] = Page;
    if WasActive then begin
      SwitchToPage(Side, nil);
    end;
    if Index < FTabPages[Side].Tabs.Count then begin
      FTabPages[Side].Tabs.Delete(Index);
    end;
    I := 0;
    while I < FTabList[Side].Count do begin
      OldIndex := Integer(FTabList[Side].Objects[I]);
      if FTabList[Side].Strings[I] = IntToStr(Page.PageID) then begin
        FTabList[Side].Delete(I);
        Continue;
      end;
      if OldIndex > Index then begin
        FTabList[Side].Objects[I] := Pointer(OldIndex - 1);
      end;
      Inc(I);
    end;
    if LastTabPageID[Side] = Page.PageID then begin
      LastTabPageID[Side] := CT_NOPAGE;
    end;
    if NextTabs[Side] = Page.PageID then begin
      NextTabs[Side] := CT_NOPAGE;
    end;
    if ChangingTabs[Side] = Page.PageID then begin
      ChangingTabs[Side] := CT_NOPAGE;
    end;
    if not WasActive then begin
      FTabPages[Side].TabIndex := PageIDToTabIndex(Side, SelectedID);
    end else if not SelectReplacement then begin
      FTabPages[Side].TabIndex := -1;
    end;
    if WasActive and SelectReplacement then begin
      //kt //codex original --> Replacement := CT_COVER;
      Replacement := CT_NOPAGE; //kt //codex 11/20/26
      for I := FNoteSnapshots.Count - 1 downto 0 do begin //kt //codex 11/20/26
        if (FNoteSnapshots.Objects[I] <> Page) and //kt //codex 11/20/26
           (TabPageID(OtherPageSide(Side)) <> StrToIntDef(FNoteSnapshots[I], CT_NOPAGE)) and //kt //codex 11/22/26
           (PageIDToTabIndex(Side, StrToIntDef(FNoteSnapshots[I], CT_NOPAGE)) >= 0) then begin //kt //codex 11/20/26
          Replacement := StrToIntDef(FNoteSnapshots[I], CT_NOPAGE); //kt //codex 11/20/26
          Break; //kt //codex 11/20/26
        end; //kt //codex 11/20/26
      end; //kt //codex 11/20/26
      if Replacement = CT_NOPAGE then begin //kt //codex 11/20/26
        Replacement := CT_COVER;
        if TabPageID(OtherPageSide(Side)) = Replacement then begin
          Replacement := CT_ORDERS;
        end;
      end; //kt //codex 11/20/26
      SelectChartTab(Side, Replacement);
    end;
  end;
  Index := FNoteSnapshots.IndexOfObject(Page);
  if Index >= 0 then begin
    FNoteSnapshots.Delete(Index);
  end;
  Page.Free;
end;

procedure TfrmFrame.ClearNoteSnapshots;
//kt //codex added entire procedure 11/20/26
begin
  if not Assigned(FNoteSnapshots) then begin
    Exit;
  end;
  while FNoteSnapshots.Count > 0 do begin
//kt //codex original -->     RemoveNoteSnapshot(TfrmNoteSnapshot(FNoteSnapshots.Objects[FNoteSnapshots.Count - 1]), False);
    RemoveNoteSnapshot(TfrmSnapshotTab(FNoteSnapshots.Objects[FNoteSnapshots.Count - 1]), False); //kt //codex 11/20/26
  end;
  FSnapshotPatientDFN := '';
  FRightPanelNeedsAutoClosure := False; //kt //codex 11/20/26
end;

procedure TfrmFrame.CleanupPatientControls;
//kt //codex added entire procedure 11/16/26
var
  ASide: TTabPageSide;
begin
  if FPatientControlsCleared then begin
    Exit;
  end;
  ClearClosedPatientHeader;
  if Assigned(frmPatientPhotoID) and Assigned(frmImages) then begin
    frmPatientPhotoID.Hide;
    frmPatientPhotoID.WebBrowser.Navigate(frmImages.NullImageName);
  end;
  if Assigned(frmCover) then begin
    frmCover.ClearPtData;
  end;
  if Assigned(frmProblems) then begin
    frmProblems.ClearPtData;
  end;
  if Assigned(frmMeds) then begin
    frmMeds.ClearPtData;
  end;
  if Assigned(frmOrders) then begin
    frmOrders.ClearPtData;
  end;
  if Assigned(frmNotes) then begin
    //kt //codex original --> frmNotes.ClearPtDataForClose;
    frmNotes.ClearPtData;
  end;
  if Assigned(frmConsults) then begin
    frmConsults.ClearPtData;
  end;
  if Assigned(frmSurgery) then begin
    frmSurgery.ClearPtData;
  end;
  if Assigned(frmDCSumm) then begin
    frmDCSumm.ClearPtData;
  end;
  if Assigned(frmLabs) then begin
    frmLabs.ClearPtData;
  end;
  if Assigned(frmReports) then begin
    //kt //codex original --> frmReports.ClearPtDataForClose;
    frmReports.ClearPtData;
  end;
  if Assigned(frmImagingReports) then begin //kt //codex 11/17/26
    frmImagingReports.ClearPtData; //kt //codex 11/17/26
  end; //kt //codex 11/17/26
  if Assigned(frmTopics) then begin
    frmTopics.ClearPtData;
  end;
  if Assigned(frmTableData) then begin //kt //codex 12/20/26
    frmTableData.ClearPtData; //kt //codex 12/20/26
  end; //kt //codex 12/20/26
  if Assigned(frmRxHistory) then begin
    frmRxHistory.ClearPtData;
  end;
  if Assigned(frmNoteMeds) then begin //kt //codex 12/21/26
    frmNoteMeds.ClearPtData; //kt //codex 12/21/26
  end; //kt //codex 12/21/26
  if Assigned(frmImages) then begin
    frmImages.ClearPtData;
  end;
  if Assigned(GraphFloat) then begin
    GraphFloat.Hide;
    GraphFloatActive := False;
    GraphFloat.ClearPatientDisplay;
    GraphFloat.Caption := 'CPRS Graphing';
  end;
  if Assigned(frmGraphData) then begin
    frmGraphData.ClearPtDataForClose;
  end;
  for ASide := tpsLeft to tpsRight do begin
    FTabPages[ASide].TabIndex := -1;
    //kt //codex original --> LastTabPageID[ASide] := CT_NOPAGE;
    SwitchToPage(ASide, nil);
  end;
  ClearReminderData;
  SigItems.Clear;
  Changes.Clear;
  lstCIRNLocations.Clear;
  ClearFlag;
  if Assigned(FlagList) then begin
    FlagList.Clear;
  end;
  HasFlag := False;
  HidePatientSelectMessages;
  FPatientControlsCleared := True;
end;

function TfrmFrame.CanOpenPatientByDFN(const NewDFN: string): Boolean;
//kt //codex added entire function 11/16/26
var
  AccessStatus: Integer;
  DateDied: TFMDateTime;
begin
  Result := False;
  if StrToInt64Def(NewDFN, 0) <= 0 then begin
    Exit;
  end;
  if not AllowAccessToSensitivePatient(NewDFN, AccessStatus) then begin
    Exit;
  end;
  DateDied := DateOfDeath(NewDFN);
  if (DateDied > 0) and (InfoBox('This patient died ' + FormatFMDateTime('mmm dd,yyyy hh:nn', DateDied) + CRLF +
     'Do you wish to continue?', 'Deceased Patient', MB_YESNO or MB_DEFBUTTON2) = ID_NO) then begin
    Exit;
  end;
  Result := True;
end;

procedure TfrmFrame.PreparePatientChange(const NewDFN: string);
//kt //codex added entire procedure 11/16/26
begin
  if (NewDFN = '') or (Patient.DFN = '') or (NewDFN = Patient.DFN) then begin
    Exit;
  end;
  //kt //codex original --> if bTimerOn then begin
  //kt //codex original -->   btnTimerResetClick(nil);
  //kt //codex original --> end;
  //kt //codex original --> if Assigned(frmNotes) then begin
  //kt //codex original -->   frmNotes.CheckForLock;
  //kt //codex original --> end;
  //kt //codex original --> HideEverything;
  //kt //codex original --> CleanupPatientControls;
  //kt //codex original --> Patient.Clear;
  //kt //codex original --> Encounter.Clear;
  //kt //codex original --> ClearPatientContext;
  ClearPatientContext(False); //kt //codex 11/16/26
end;

//kt //codex original --> procedure TfrmFrame.ClearPatientContext;
procedure TfrmFrame.ClearPatientContext(ShowDashboard: Boolean);
//kt //codex added entire procedure 11/16/26
begin
  if ShowDashboard then begin //kt //codex 11/20/26
    ClearNoteSnapshots; //kt //codex 11/20/26
  end; //kt //codex 11/20/26
  if Assigned(frmCover) then begin
    frmCover.StopBackgroundLoad;
  end;
  if Assigned(frmNotes) then begin
    frmNotes.CheckForLock;  //kt actually does unlock on selected IEN.  If no sel IEN, does nothing
  end;
  if bTimerOn then begin
    btnTimerResetClick(nil);
  end else begin
    pnlTimer.Caption := '00:00';
    pnlTimer.Color := colorTimerOff;
  end;
  //kt //codex original --> HideEverything;
  HideEverything('Opening patient...', ShowDashboard);
  CleanupPatientControls;
  Patient.Clear;
  Encounter.Clear;
  FPrevInPatient := False;
end;

procedure TfrmFrame.mnuClosePatientClick(Sender: TObject);
//kt added fnction
  var Reason:string;
begin
  if frmNotes.NonModalEncounterDialogActive() then exit; //kt 5/23/23
  inherited;
  if not AllowContextChangeAll(Reason) then begin
    messagedlg('Cannot close patient'+#13#10+Reason,mtError,[mbOk],0);
    exit;
  end;
  //kt //codex original --> if Assigned(frmCover) then begin //kt //codex 11/16/26
  //kt //codex original --> frmCover.StopBackgroundLoad; //kt //codex 11/16/26
  //kt //codex original --> end; //kt //codex 11/16/26
  //kt //codex original --> SetActiveTab(0); //12/28/20
  //kt //codex original --> frmNotes.CheckForLock;    //kt  11/11/21
  //kt //codex original --> if bTimerOn then btnTimerResetClick(nil);    //3/21/22
  //kt //codex original --> HideEverything();
  //kt //codex original --> //kt //codex original --> ClearClosedPatientHeader; //kt //codex 11/16/26
  //kt //codex original --> CleanupPatientControls; //kt //codex 11/16/26
  //kt //codex original --> //kt //codex original --> Patient.DFN := '';   //4/19/24
  //kt //codex original --> Patient.Clear; //kt //codex 11/10/26
  //kt //codex original --> Encounter.Clear;  //8/4/26
  //kt //codex original --> FPrevInPatient := False; //kt //codex 11/16/26
  //kt //codex original --> if assigned(frmPatientPhotoID) then begin
  //kt //codex original --> frmPatientPhotoID.WebBrowser.Navigate(string(frmImages.NullImageName));  //Make sure previous image isn't shown  6/7/22
  //kt //codex original --> Application.Processmessages;
  //kt //codex original --> end;
  ClearPatientContext; //kt //codex 11/16/26
  FContextChanging := False;  //5/2/22, ELH added because this got set to TRUE and Consults wouldn't load afterwards
end;

procedure TfrmFrame.actEnterVitalSignsUpdate(Sender: TObject);
//kt //codex added entire procedure 12/8/26
begin
  actEnterVitalSigns.Enabled := Assigned(Patient) and (Patient.DFN <> '') and
    Assigned(User) and not User.IsReportsOnly and not FNoPatientSelected and
    not FPatientTransitionInProgress and not FClosing;
end;

procedure TfrmFrame.actEnterVitalSignsExecute(Sender: TObject);
//kt //codex added entire procedure 12/8/26
var
  DFN, PatientInfo: string;
//kt //codex original -->   DialogResult: Integer;
  VitalsDateTime: TDateTime;
begin
  actEnterVitalSignsUpdate(Sender);
  if not actEnterVitalSigns.Enabled then begin
    Exit;
  end;

  DFN := Patient.DFN;
  if Encounter.NeedVisit then begin
    UpdateVisit(Font.Size);
    DisplayEncounterText;
  end;
  if (Patient.DFN <> DFN) or FNoPatientSelected or FPatientTransitionInProgress then begin
    Exit;
  end;
  if Encounter.NeedVisit or (Encounter.Location <= 0) then begin
    InfoBox(TX_NEED_VISIT, TX_NO_VISIT, MB_OK or MB_ICONWARNING);
    Exit;
  end;

  try
    VitalsDateTime := getServerWDateTime;
    if (Patient.DFN <> DFN) or FNoPatientSelected or FPatientTransitionInProgress then begin
      Exit;
    end;
    PatientInfo := lblPtSSN.Caption + '    ' + lblPtAge.Caption;
    //kt //codex original -->     DialogResult := fGMV_InputLite.VitalsInputDLG(DFN, IntToStr(Encounter.Location),
    fGMV_InputLite.VitalsInputDLG(DFN, IntToStr(Encounter.Location), //kt //codex 12/8/26
      '', '', VitalsDateTime, Patient.Name, PatientInfo);
  except
    on E: Exception do begin
      MessageDlg('Unable to open the vitals entry dialog.' + sLineBreak +
        E.Message, mtError, [mbOK], 0);
      Exit;
    end;
  end;
  //kt //codex 12/8/26 -- prior code below --
  //kt //codex original -->   if (DialogResult = mrOK) and (Patient.DFN = DFN) and Assigned(frmCover) then begin
  //kt //codex original -->     frmCover.ClearPtData;
  //kt //codex original -->     if RemindersEvaluatingInBackground then begin
  //kt //codex original -->       InitialRemindersLoaded := False;
  //kt //codex original -->     end;
  //kt //codex original -->     if frmCover.Showing then begin
  //kt //codex original -->       frmCover.DisplayPage;
  //kt //codex original -->     end;
  //kt //codex original -->   end;
  if (Patient.DFN = DFN) and not FPatientTransitionInProgress and Assigned(frmCover) then begin //kt //codex 12/8/26 -- begin mod --
    frmCover.UpdateVitalsList;
  end; //kt //codex 12/8/26 -- end mod --
end;

procedure TfrmFrame.mnuConsultantsClick(Sender: TObject);
begin
  inherited;
  OpenConsultantList;
end;

procedure TfrmFrame.DigitalSigningSetup1Click(Sender: TObject);
begin
  inherited;
  LastPINvalue := '';
  SetSAN(Self);
  LastPINvalue := '';
end;

procedure TfrmFrame.DisplayEncounterText;
{ updates the display in the header bar of encounter related information (location & provider) }
var PCPName : string;
begin
  if DoNotChangeEncWindow = true then exit;
  with Encounter do
  begin
    if Length(LocationText) > 0
      then lblPtLocation.Caption := LocationText
      else lblPtLocation.Caption := 'Visit Not Selected';
    PCPName := sCallV('TMG CPRS GET CURRENT PROVIDER',[Patient.DFN,inttostr(User.DUZ),1]);   //added 7/14/23
    {old code if Length(ProviderName) > 0
      then lblPtProvider.Caption := 'PCP:  ' + ProviderName //TMG  9/7/18  original line -> lblPtProvider.Caption := 'Provider:  ' + ProviderName
      else lblPtProvider.Caption := 'Current PCP Not Selected'; //TMG  9/7/18  original lie -> lblPtProvider.Caption := 'Current Provider Not Selected';}
    if Length(PCPName) > 0
      then lblPtProvider.Caption := 'PCP:  ' + PCPName //TMG  9/7/18  original line -> lblPtProvider.Caption := 'Provider:  ' + ProviderName
      else lblPtProvider.Caption := 'Current PCP Not Selected'; //TMG  9/7/18  original line -> lblPtProvider.Caption := 'Current Provider Not Selected';


  end;
  pnlVisit.Caption := lblPtLocation.Caption + CRLF + lblPtProvider.Caption;
  FitToolBar;
end;

function TfrmFrame.DLLActive: boolean;
begin
  //kt //codex original --> Result := (VitalsDLLHandle <> 0) or (MHDLLHandle <> 0);
  Result := MHDLLHandle <> 0; //kt //codex 11/29/26
end;

{ Form Events (Create, Destroy) ----------------------------------------------------------- }


procedure TfrmFrame.RefreshFixedStatusWidth;
begin
  with stsArea do
    FFixedStatusWidth := Panels[0].Width + Panels[2].Width + Panels[3].Width + Panels[4].Width;
end;

procedure TfrmFrame.FormCreate(Sender: TObject);
{ connect to server, create tab pages, select a patient, & initialize core objects }
var
  //ClientVer, ServerVer, ServerReq: string;
  tempS : string;                 //kt 9/11
  APageID : TPageID;              //kt 9/11
  ImagesEnabled : boolean;        //kt 9/11
  Connected : boolean;            //kt 9/11
  RetryConnect : integer;         //kt 9/11
  ClientVer, ServerVer, ServerReq, SAN: string;
  ASide : TTabPageSide;           //kt-tabs 11/26/22
begin
  DebugMsg('--------  Starting up frmFrame ------------');
  frmCover := nil;                //kt //codex 8/25/26
  frmProblems := nil;             //kt //codex 8/25/26
  frmMeds := nil;                 //kt //codex 8/25/26
  frmOrders := nil;               //kt //codex 8/25/26
  frmNotes := nil;                //kt //codex 8/25/26
  frmConsults := nil;             //kt //codex 8/25/26
  frmDCSumm := nil;               //kt //codex 8/25/26
  frmSurgery := nil;              //kt //codex 8/25/26
  frmLabs := nil;                 //kt //codex 8/25/26
  frmReports := nil;              //kt //codex 8/25/26
  frmImagingReports := nil; //kt //codex 11/17/26
  frmImages := nil;               //kt //codex 8/25/26
  frmGraphData := nil;            //kt //codex 8/25/26
  FJustEnteredApp := false;
  SizeHolder := TSizeHolder.Create;
  FOldActiveFormChange := Screen.OnActiveFormChange;
  Screen.OnActiveFormChange := ScreenActiveFormChange;
  TabCtrlClicked := FALSE;        //kt-tabs 11/26/22
  TabCtrlClickedSide := tpsLeft;  //kt-tabs 11/26/22  Default
  ProbTabClicked := FALSE;        //kt-tabs 11/26/22
  //kt begin mod 4/7/15
  WebServerIP := ParamSearch('WS');
  if WebServerIP = '' then WebServerIP := ParamSearch('S');
  WebServerPort := ParamSearch('WP');
  if WebServerPort = '' then WebServerPort := ParamSearch('P');
  //kt end mod 4/7/15

  if not (ParamSearch('CCOW')='DISABLE') then begin
    try
      StartCCOWContextor;
    except
      IsRunExecuted := False;
      FCCOWInstalled := False;
      pnlCCOW.Visible := False;
      mnuFileResumeContext.Visible := False;
      mnuFileBreakContext.Visible := False;
    end
  end else begin
    IsRunExecuted := False;
    FCCOWInstalled := False;
    pnlCCOW.Visible := False;
    mnuFileResumeContext.Visible := False;
    mnuFileBreakContext.Visible := False;
  end;

  RefreshFixedStatusWidth;
  FTerminate := False;
  AutoUpdateCheck;

  FFlagList := TStringList.Create;

  // setup initial timeout here so can timeout logon
  FCreateProgress := FCP_SETHOOK;
  InitTimeOut(TimeoutCondition, TimeOutAction);

  // connect to the server and create an option context
  FCreateProgress := FCP_SERVER;

{$IFDEF CCOWBROKER}
  EnsureBroker;
  if ctxContextor <> nil then begin
    if ParamSearch('CCOW') = 'PATIENTONLY' then
      RPCBrokerV.Contextor := nil
    else
      RPCBrokerV.Contextor := ctxContextor;
  end else
    RPCBrokerV.Contextor := nil;
{$ENDIF}

{ //kt 9/11 -- Original block --
  if not ConnectToServer(TX_OPTION) then
  begin
    if Assigned(RPCBrokerV) then
      InfoBox(RPCBrokerV.RPCBError, 'Error', MB_OK or MB_ICONERROR);
    Close;
    Exit;
  end;  }

  //kt 9/11 -- begin mod --------------
  TMGAbort := False;
  repeat
    Connected := ConnectToServer(TX_OPTION);
    if not Connected then begin
      RetryConnect := mrCancel;
      if Assigned(RPCBrokerV) then begin
        RetryConnect := MessageDlg(RPCBrokerV.RPCBError, mtError, [mbRetry, mbCancel], 0);
      end;
      if RetryConnect <> mrRetry then begin
        Close;
        TMGAbort := True;
        Exit;
      end;
    end;
  until Connected;   //Exit command above will also abort loop
  //kt 9/11 -- end mod ----------

  if ctxContextor <> nil then begin
    if not (ParamSearch('CCOW') = 'PATIENTONLY') then
      ctxContextor.NotificationFilter := ctxContextor.NotificationFilter + ';User';
  end;

  FECSAuthUser := ValidECSUser;
  uECSReport := TECSReport.Create;
  uECSReport.ECSPermit := FECSAuthUser;
  RPCBrokerV.CreateContext(TX_OPTION);
  Application.OnException := AppException;
  FOldActivate := Application.OnActivate;
  Application.OnActivate := AppActivated;
  Application.OnDeActivate := AppDeActivated;

  // create initial core objects
  FCreateProgress := FCP_OBJECTS;
  User := TUser.Create;

 // agp wv begin changes  //kt
  if GetUserParam('WV HIDE PATIENT SSN')= '1' then hidePtSSN := true;
  // adg wv end changes

  // make sure we're using the matching server version
  FCreateProgress := FCP_CHKVER;
  ClientVer := ClientVersion(Application.ExeName);
  ServerVer := ServerVersion(TX_OPTION, ClientVer);
  if (ServerVer = '0.0.0.0') then begin
    InfoBox('Unable to determine current version of server.', TX_OPTION, MB_OK);
    TMGAbort := True; //kt 9/11
    Close;
    Exit;
  end;
  ServerReq := Piece(FileVersionValue(Application.ExeName, FILE_VER_INTERNALNAME), ' ', 1);
  if ServerReq = '' then ServerReq := Piece(FileVersionValue(Application.ExeName, FILE_VER_FILEVERSION), ' ', 1); //kt //codex 7/30/26
  //kt Allow 'SPOOF-VER=x.x.x.x' command-line parameter
  tempS := Trim(ParamSearch('SPOOF-VER')); //kt 9/11 added
  if tempS <>'' then begin
    ServerReq := tempS;  //kt 9/11 added
    //kt 7/15 ServerVer := tempS;  //kt 9/11 added
    ClientVer := tempS;  //kt 7/15 added
  end;
  if (ClientVer <> ServerReq) then begin
    InfoBox('Client "version" does not match client "required" server.', TC_CLIERR, MB_OK);
    TMGAbort := True; //kt 9/11
    Close;
    Exit;
  end;
  SAN := sCallV('XUS PKI GET UPN', []);
  if SAN='' then DigitalSigningSetup1.Visible := True
  else DigitalSigningSetup1.Visible := False;
  if (CompareVersion(ServerVer, ServerReq) <> 0) then begin
    if (sCallV('ORWU DEFAULT DIVISION', [nil]) = '1') then begin
      if (InfoBox('Proceed with mismatched Client and Server versions?', TC_CLIERR, MB_YESNO) = ID_NO) then begin
        TMGAbort := True; //kt 9/11
        Close;
        Exit;
      end;
    end else begin
      if (CompareVersion(ServerVer, ServerReq) > 0) then begin // Server newer than Required
        // NEXT LINE COMMENTED OUT - CHANGED FOR VERSION 19.16, PATCH OR*3*155:
        //      if GetUserParam('ORWOR REQUIRE CURRENT CLIENT') = '1' then
        if (true) then begin // "True" statement guarantees "required" current version client.
          InfoBox(TX_VER1 + ClientVer + TX_VER2 + CRLF + ServerReq + TX_VER_REQ + TX_VER3 + ServerVer + '.' + TX_VER_OLD2, TC_VER, MB_OK);
          TMGAbort := True; //kt 9/11
          Close;
          Exit;
        end;
      end else InfoBox(TX_VER1 + ClientVer + TX_VER2 + CRLF + ServerReq + TX_VER_REQ + TX_VER3 + ServerVer + '.' + TX_VER_OLD, TC_VER, MB_OK);
    end;
    if (CompareVersion(ServerVer, ServerReq) < 0) then begin// Server older then Required
      InfoBox(TX_VER1 + ClientVer + TX_VER2 + CRLF + ServerReq + TX_VER_REQ + TX_VER3 + ServerVer + '.' + TX_VER_NEW, TC_VER, MB_OK);
      TMGAbort := True; //kt 9/11
      Close;
      Exit;
    end;
  end;

  if uTMGOptions.ReadBool('SetIECompatibility',True) then SetIECompatibility;     //5/2/25

  ViewChangeLog(piece(FileVersionValue(Application.ExeName, FILE_VER_FILEDESCRIPTION),' ',1));      //10/15/24

  // Add future tabs here as they are created/implemented:
  if (
     (not User.HasCorTabs) and
     (not User.HasRptTab)
     )
  then begin
    InfoBox('No valid tabs assigned', 'Tab Access Problem', MB_OK);
    Close;
    Exit;
  end;

  CheckForRPC(TMG_ADD_PATIENT_RPC);   //Check For TMG Patch    //kt 9/11, 4/14/14 (made constant)

  // create creating core objects
  Patient := TPatient.Create;
  Encounter := TEncounter.Create;
  Changes := TChanges.Create;
  Notifications := TNotifications.Create;
  RemoteSites := TRemoteSiteList.Create;
  RemoteReports := TRemoteReportList.Create;
  for ASide := tpsLeft to tpsRight do FTabList[ASide] := TStringList.Create;
  FNoteSnapshots := TStringList.Create; //kt //codex 11/20/26
  FNextNoteSnapshot := 10000; //kt //codex 11/20/26
  TabColorsList := TStringList.Create; //kt added 9/11
  FlaggedPTList := TStringList.Create;
  HasFlag  := False;
  FlagList := TStringList.Create;
  // set up structures specific to the user
  //kt //codex original -->   Caption := TX_IN_USE + MixedCase(User.Name) + '  (' + RPCBrokerV.Server + ')';
  //kt //codex mod of title.
  CPRSVer := FileVersionValue(Application.ExeName, FILE_VER_FILEVERSION);
  TMGCustVer := FileVersionValue(Application.ExeName, FILE_VER_FILEDESCRIPTION);
  Caption := ' VistA CPRS (v' + CPRSVer + '; TMG v' + TMGCustVer + ') in use by: ' + MixedCase(User.Name) + '  (' + RPCBrokerV.Server + ') ';

  SetDebugMenu;
  if InteractiveRemindersActive then
    NotifyWhenRemindersChange(RemindersChanged);
  // load all the tab pages
  FCreateProgress := FCP_FORMS;
  FTabPages[tpsLeft] := tabPageL;   //kt-tabs
  FTabPages[tpsRight]:= tabPageR;   //kt-tabs
  tabPageL.OnMouseMove := TabHoverMouseMove; //kt //codex 12/31/26
  tabPageR.OnMouseMove := TabHoverMouseMove; //kt //codex 12/31/26
  TControlCracker(tabPageL).OnMouseLeave := TabHoverMouseLeave; //kt //codex 12/31/26
  TControlCracker(tabPageR).OnMouseLeave := TabHoverMouseLeave; //kt //codex 12/31/26
  PnlPages[tpsLeft]  := pnlPageL;   //kt-tabs
  PnlPages[tpsRight] := pnlPageR;   //kt-tabs
  FfrmPagesList := nil;             //kt-tabs
  ImagesEnabled := uTMGOptions.ReadBool('EnableImages',false);           //kt 9/11

  //kt //codex original --> CreateTab(tpsLeft, CT_DASHBOARD,'Dashboard');  //tmg 4/19/24
  CreateTab(tpsLeft, CT_DASHBOARD,'Dashboard', TAB_COLOR_DASHBOARD); //kt //codex 12/31/26
  //kt //codex original --> CreateTab(tpsLeft, CT_COVER,    'Cover Sheet');
  CreateTab(tpsLeft, CT_COVER,    'Cover Sheet', TAB_COLOR_COVER); //kt //codex 12/31/26
  //kt //codex original --> CreateTab(tpsLeft, CT_TABLEDATA, 'Data'); //kt //codex 12/31/26
  CreateTab(tpsLeft, CT_TABLEDATA, 'PMH Data', TAB_COLOR_DATA); //kt //codex 12/31/26
  //kt //codex original --> CreateTab(tpsLeft, CT_PROBLEMS, 'Problems');
  { //kt removing 8/24/26 since we don't use
  CreateTab(tpsLeft, CT_MEDS,     'Meds');
  }
  //kt //codex original --> CreateTab(tpsLeft, CT_ORDERS,   'Orders');
  CreateTab(tpsLeft, CT_ORDERS,   'Orders', TAB_COLOR_ORDERS); //kt //codex 12/31/26
  //kt //codex original --> CreateTab(tpsLeft, CT_NOTEMEDS, 'Meds'); //kt //codex 12/21/26
  CreateTab(tpsLeft, CT_NOTEMEDS, 'Meds', TAB_COLOR_MEDS); //kt //codex 12/31/26
  //kt //codex original --> CreateTab(tpsLeft, CT_RXHISTORY, 'Rx History'); //kt //codex 11/19/26
  CreateTab(tpsLeft, CT_RXHISTORY, 'Rx History', TAB_COLOR_RXHISTORY); //kt //codex 12/31/26
  //kt //codex original --> CreateTab(tpsLeft, CT_NOTES,    'Notes');
  CreateTab(tpsLeft, CT_NOTES,    'Notes', TAB_COLOR_NOTES); //kt //codex 12/31/26
  //kt //codex original --> CreateTab(tpsLeft, CT_CONSULTS, 'Consults');
  CreateTab(tpsLeft, CT_CONSULTS, 'Consults', TAB_COLOR_CONSULTS); //kt //codex 12/31/26
  //kt //codex original --> CreateTab(tpsLeft, CT_SURGERY,  'Surgery');
  CreateTab(tpsLeft, CT_SURGERY,  'Surgery', TAB_COLOR_SURGERY); //kt //codex 12/31/26
  { //kt removing 8/24/26 since we don't use
  CreateTab(tpsLeft, CT_DCSUMM,   'D/C Summ');
  }
  //kt //codex original --> CreateTab(tpsLeft, CT_LABS,     'Labs');
  CreateTab(tpsLeft, CT_LABS,     'Labs', TAB_COLOR_LABS); //kt //codex 12/31/26
  //kt //codex original --> CreateTab(tpsLeft, CT_REPORTS,  'Reports');
  //kt //codex original --> CreateTab(tpsLeft, CT_IMAGING, 'Imaging'); //kt //codex 11/17/26
  //kt //codex original --> CreateTab(tpsLeft, CT_IMAGING, 'Imaging'); //kt //codex 11/17/26
  CreateTab(tpsLeft, CT_IMAGING, 'Imaging', TAB_COLOR_IMAGING); //kt //codex 12/31/26
  //kt //codex original --> CreateTab(tpsLeft, CT_REPORTS,  'Reports'); //kt //codex 11/17/26
  CreateTab(tpsLeft, CT_REPORTS,  'Reports', TAB_COLOR_REPORTS); //kt //codex 12/31/26
  //kt //codex original --> CreateTab(tpsLeft, CT_TOPICS,   'Topics'); //kt //codex 11/19/26
  CreateTab(tpsLeft, CT_TOPICS,   'Topics', TAB_COLOR_TOPICS); //kt //codex 12/31/26
  //kt //codex original --> CreateTab(tpsLeft, CT_TABLEDATA, 'Data'); //kt //codex 12/20/26
  //kt //codex original --> CreateTab(tpsLeft, CT_NOTEMEDS, 'Meds'); //kt //codex 12/21/26
  //kt //codex original --> CreateTab(tpsLeft, CT_IMAGES,   'Pics', ImagesEnabled);  //kt 9/11  //kt changed 'Images' -> 'Pics' 8/24/26
  CreateTab(tpsLeft, CT_IMAGES,   'Pics', TAB_COLOR_PICS, ImagesEnabled); //kt //codex 12/31/26
  { //kt removing 8/26/26 since we don't use
  CreateTab(tpsLeft, CT_MAILBOX,  'Mailbox');  //kt 9/11
  }
  //kt //codex original --> CreateTab(tpsLeft, CT_POPHEALTH,'Pop. Health');  //kt 9/11
  CreateTab(tpsLeft, CT_POPHEALTH,'Pop. Health', TAB_COLOR_POPHEALTH); //kt //codex 12/31/26
  //kt //codex original --> CreateTab(tpsLeft, CT_TOPICS,   'Topics');       //kt //codex 9/14/26
  //kt //codex original --> CreateTab(tpsLeft, CT_RXHISTORY, 'Rx History');  //kt //codex 11/2/26

  { //kt removing 8/24/26 since we don't use
  for APageID := CT_WEBTAB1 to CT_LAST_WEBTAB do begin                   //kt 9/11
    CreateTab(tpsLeft, APageID, 'WebTab ' + IntToStr(integer(APageID)-CT_WEBTAB1+1), false);  //Hide until activated by RPC     //kt 9/11
  end;
  }
  //kt //codex original --> LoadTabColors(TabColorsList); //kt 9/11
  TabColorsEnabled := True; //kt //codex 12/31/26
  for ASide := tpsLeft to tpsRight do FTabPages[ASide].OwnerDraw := TabColorsEnabled;  //kt 9/11  //kt-tabs

  ShowHideChartTabMenus(mnuViewChart);
  //  We defer calling LoadUserPreferences to UMInitiate, so that the font sizing
  // routines recognize this as the application's main form (this hasn't been
  // set yet).
  FNextButtonBitmap := TBitmap.Create;
  FNextButtonBitmap.LoadFromResourceName(hInstance, 'BMP_HANDRIGHT');
  // set the timeout to DTIME now that there is a connection
  UpdateTimeOutInterval(User.DTIME * 1000);  // DTIME * 1000 mSec
  // get a patient
  HandleNeeded;                              // make sure handle is there for ORWPT SHARE call
  FCreateProgress := FCP_PTSEL;
  Enabled := False;
  FFirstLoad := True;                       // First time to initialize the fFrame
  FCreateProgress := FCP_FINISH;
  pnlReminders.Visible := InteractiveRemindersActive;
  GraphFloatActive := false;
  GraphContext := '';
  frmGraphData := TfrmGraphData.Create(self);        // form is only visible for testing
  GraphDataOnUser;
  uRemoteType := '';
  uReportID := '';
  uLabRepID := '';
  FPrevPtID := '';
  SetUserTools;

  mnuEditDemographics.Enabled := frmFrame.CheckForRPC(TMG_ADD_PATIENT_RPC);  //kt 9/11

  EnduringPtSelSplitterPos := 0;
  EnduringPtSelColumns := '';
  if User.IsReportsOnly then // Reports Only tab.
    ReportsOnlyDisplay; // Calls procedure to hide all components/menus not needed.
  InitialOrderVariables;
  PostMessage(Handle, UM_INITIATE, 0, 0);    // select patient after main form is created
//  mnuFileOpenClick(Self);
//  if Patient.DFN = '' then  //*DFN*
//  begin
//    Close;
//    Exit;
//  end;
//  if WindowState = wsMinimized then WindowState := wsNormal;
  SetFormMonitoring(true);
  InsertFormLetterPrintingMenuItem(mnuFile);  //kt added
  NoPatientIDPhotoIcon.Assign(PatientImage.Picture.Bitmap); //Icon stored in form.  Save here for when changed.

  FDragAndDropFName := '';  //kt 4/15/14
  DragAcceptFiles(pnlPatientImage.Handle, True); //kt 4/15/14
  OriginalPanelWindowProc := pnlPatientImage.WindowProc;  //kt   4/16/14
  pnlPatientImage.WindowProc := PanelWindowProc;          //kt   4/16/14
  //kt 4/14/15 begin mod ----------
  bTimerOn := False;
  colorTimerOn := StringToColor(uTMGOptions.ReadString('colorTimerOn','$FFFF00'));
  colorTimerOff := StringToColor(uTMGOptions.ReadString('colorTimerOff','$C0C0C0'));
  colorTimerPaused := StringToColor(uTMGOptions.ReadString('colorTimerPaused','$00FFFF'));
  colortimerOnMax := StringToColor(uTMGOptions.ReadString('colorTimerOnMax','$FFFFFF'));
  NoteTitleDateFormat := uTMGOptions.ReadString('TMG CPRS NOTE DATE FORMAT','mmm dd,yy'); //tmg 7/25/19
  intTimerMaxTime := uTMGOptions.ReadInteger('TimerMaxTime',40);
  pnlTimer.Color := colorTimerOff;
  CreateProgressBars(pnlSchedule); //11/2/17
  GetCurrentPatientLoad(pnlSchedule); // 12/12/17  Load pat list before timer starts
  timSchedule.Interval := uTMGOptions.ReadInteger('Appt Timer Interval',1000);
  timSchedule.Enabled := true;
  TurnOnUploads := False;
  SetUpResizeButtons; //kt 4/28/21
  StartTimer := 0;  //11/2/21
  menuNurseNote.Visible := uTMGOptions.ReadBool('Use Quick Nurse Note',false);
  timerCheckStopwatch.Interval := uTMGOptions.ReadInteger('ActiveCheckInterval',10000);

  TControlCracker(frameLRSplitter).OnMouseEnter := frameLRSplitterMouseEnter;  //kt-tabs 11/26/22
  TControlCracker(frameLRSplitter).OnMouseLeave := frameLRSplitterMouseLeave;  //kt-tabs 11/26/22
  SetTabOpenMode(tpoClosed);
  ResizeTabs(false);

  //timCheckSequel.Enabled := True;
  //Application.OnMessage := AppMessage;
  //self.OnResize := FormResize;  //kt 11/26/22  <-- is this needed??
  //kt end mod ------------------- /
  timMessageHeartbeat.Enabled := not FClosing; //kt //codex 11/29/26
end;

procedure TfrmFrame.PanelWindowProc(var Msg: TMessage);        //kt   4/16/14
begin
  if Msg.Msg = WM_DROPFILES then begin
    WMDropFiles(Msg);
  end else begin
    originalPanelWindowProc(Msg);
  end;
end;


procedure TfrmFrame.InsertFormLetterPrintingMenuItem(MenuFile : TMenuItem);
//kt 9/11 added entire function
var InsertPoint, i : integer;
begin
  InsertPoint := MenuFile.Count-2;
  for i := 0 to MenuFile.Count-1 do begin
    if MenuFile.Items[i] <> mnuFilePrint then continue;
    InsertPoint := i+1;
    break;
  end;
  mnuPrintFormLetters := TMenuItem.Create(MenuFile);
  with mnuPrintFormLetters do begin
    Caption := 'Print &Form Letters';
    OnClick := ShowLetterWriterClick;
  end;
  if (InsertPoint >=0) and (InsertPoint < MenuFile.Count) then begin
    MenuFile.Insert(InsertPoint,mnuPrintFormLetters);
  end else begin
    MenuFile.Add(mnuPrintFormLetters);
  end;
end;

procedure TfrmFrame.ShowLetterWriterClick(Sender: TObject);
//kt 9/11 Added entire function
begin
  frmLetterWriter := TfrmLetterWriter.Create(frmFrame);
  frmLetterWriter.ShowModal;
  frmLetterWriter.Free;
end;

procedure TfrmFrame.SetATabVisibility(APageID: integer; Visible: boolean; ALabel:string='x');
//kt 9/11 added entire function;
//kt Note: if Visible=True, then ALabel is expected to contain label for tab. (Not remembered from before setting visible=false)
//Note: This presumes that CreateTab has already been called prior to setting visiblity.
var //index : integer;
    //tempTabPage : TTabControl;
    ATabPage      : TTabControl;
    ASide         : TTabPageSide;
    TabIndex      : integer;
    PriorIndex, i : integer;

begin
  for ASide := tpsLeft to tpsRight do begin
    if (ASide = tpsRight) and (APageID = CT_NOTES) then begin //kt //codex 11/24/26
      Continue; //kt //codex 11/24/26
    end; //kt //codex 11/24/26
    ATabPage := FTabPages[ASide];
    TabIndex := PageIDToTabIndex(ASide, APageID);
    if Visible = true then begin
      if TabIndex > -1 then exit; //already visible.
      FTabList[ASide].AddObject(IntToStr(APageID), pointer(ATabPage.Tabs.Count));
      ATabPage.Tabs.Add(ALabel);
    end else begin
      if TabIndex = -1 then exit; //nothing to hide.
      ATabPage.Tabs.Delete(TabIndex);
      //Delete reference in FTabList, and reorder other elements
      //NOTE: if there are 12 tabs, and [10] is deleted, then any references
      //      to [11] and [12] must be renumbered to [10] and [11]
      i := 0;
      while i < FTabList[ASide].Count do begin
        PriorIndex := integer(FTabList[ASide].Objects[i]);
        if PriorIndex = TabIndex then begin
          FTabList[ASide].Delete(i);
          continue;
        end;
        if PriorIndex > TabIndex then begin
          FTabList[ASide].Objects[i] := pointer(PriorIndex - 1);
        end;
        inc(i);
      end;
    end;
  end;
  {
  //kt note (12/1/22) -- I am suspicious that uTabList is not being kept in proper order after a tab is hidden and then shown again....
  //                     I haven't yet fully investigated...
  index := uTabList.IndexOf(IntToStr(APageID));
  if (index > -1) and (Visible=false) then begin
    uTabList.Delete(index);
    for ASide := tpsLeft to tpsRight do begin
      tempTabPage := FTabPages[ASide];
      tempTabPage.Tabs.Delete(index);
    end;
  end else if (index < 0) and (Visible=true) then begin
    if APageID = CT_COVER then begin
      uTabList.Insert(0, IntToStr(APageID));
      for ASide := tpsLeft to tpsRight do begin //kt-tabs
        tempTabPage := FTabPages[ASide];
        tempTabPage.Tabs.Insert(0, ALabel);
        tempTabPage.TabIndex := 0;
      end;
    end else begin
      uTabList.Add(IntToStr(APageID));
      for ASide := tpsLeft to tpsRight do begin  //kt-tabs
        tempTabPage := FTabPages[ASide];
        tempTabPage.Tabs.Add(ALabel);
      end;
    end;
  end else if (index > -1) and (Visible=true) then begin
    for ASide := tpsLeft to tpsRight do begin //kt-tabs
      tempTabPage := FTabPages[ASide];
      tempTabPage.Tabs.Strings[index] := ALabel;  //ensure label is correct.
    end;
  end;
  }
end;


procedure TfrmFrame.SetWebTabsPerServer;
//kt 9/11 added entire function.
var
  URLList: TStringList;
  i      : integer;
  result : string;
begin
  exit;  //kt 8/24/26  I am removing this since we don't use is.
  URLList := TStringList.Create;
  result := fWebTab.AskServerForURLs(URLList);
  try
    if piece(result,'^',1)='0' then begin
      MessageDlg(piece(result,'^',2),mtError,[mbOK],0);
      exit;
    end;
    if piece(result,'^',1)='1' then begin
      for i := 1 to URLList.Count-1 do begin
        URLList[i] := StringReplace(URLList[i],'{{ws}}',WebServerIP,[rfReplaceAll,rfIgnoreCase]);
        URLList[i] := StringReplace(URLList[i],'{{wp}}',WebServerPort,[rfReplaceAll,rfIgnoreCase]);
        SetOneWebTabPerServer(i, URLList[i]);
      end;
    end;
  finally
    URLList.Free;
  end;
end;

procedure TfrmFrame.SetOneWebTabPerServer(WebTabNum: integer; URLMsg : string);
//kt 9/11 added entire function.
//Msg format: TabLabelName^URL
//            ^about:blank  <-- will make tab visible, but blank
//            ^<!HIDE!>     <-- will make tab invisible
//WebTabNum must be 1..(CT_LAST_WEBTAB-CT_WEBTAB1+1)
var
  APageID : integer;
  TabLabel,URL : string;
begin
  APageID := WebTabNum + CT_WEBTAB1 - 1;
  if (APageID < CT_WEBTAB1) or (APageID > CT_LAST_WEBTAB) then exit;
  TabLabel := piece (URLMsg,'^',1);
  URL := pieces (URLMsg,'^',2,32);
  //returns e.g. 'www.yahoo.com^^^^^^^^^^' etc,
  //  This allows for ^ to be contained in URL itself (but final character will be trimmed)
  while (URL <> '')and (URL[Length(URL)]='^') do begin  //trim trailing '^'s
    Delete(URL,Length(URL),1);
  end;
  if URL='<!HIDE!>' then begin
    SetATabVisibility(APageID, false);
  end else if URL<>'<!NOCHANGE!>' then begin
    SetATabVisibility(APageID, true, TabLabel);
    tempFrmWebTab := TfrmWebTab(WebTabsList[WebTabNum-1]);
    if tempFrmWebTab <> nil then tempFrmWebTab.NagivateTo(URL);
  end;
end;

procedure TfrmFrame.StartCCOWContextor;
begin
  try
    ctxContextor := TContextorControl.Create(Self);
    with ctxContextor do begin
      OnPending := ctxContextorPending;
      OnCommitted := ctxContextorCommitted;
      OnCanceled := ctxContextorCanceled;
    end;
    FCCOWBusy := False;
    FCCOWInstalled := True;
    FCCOWDrivedChange := False;
    ctxContextor.Run('CPRSChart', '', TRUE, 'Patient');
    IsRunExecuted := True;
  except
    on exc : EOleException do begin
      IsRunExecuted := False;
      FreeAndNil(ctxContextor);
      try
        ctxContextor := TContextorControl.Create(Self);
        with ctxContextor do begin
          OnPending := ctxContextorPending;
          OnCommitted := ctxContextorCommitted;
          OnCanceled := ctxContextorCanceled;
        end;
        FCCOWBusy := False;
        FCCOWInstalled := True;
        FCCOWDrivedChange := False;
        ctxContextor.Run('CPRSChart' + '#', '', TRUE, 'Patient');
        IsRunExecuted := True;
        if ParamSearch('CCOW') = 'FORCE' then begin
          mnuFileResumeContext.Enabled := False;
          mnuFileBreakContext.Visible := True;
          mnuFileBreakContext.Enabled := True;
        end else begin
          ctxContextor.Suspend;
          mnuFileResumeContext.Visible := True;
          mnuFileBreakContext.Visible := True;
          mnuFileBreakContext.Enabled := False;
        end;
      except
        IsRunExecuted := False;
        FCCOWInstalled := False;
        FreeAndNil(ctxContextor);
        pnlCCOW.Visible := False;
        mnuFileResumeContext.Visible := False;
        mnuFileBreakContext.Visible := False;
      end;
    end;
  end
end;

procedure TfrmFrame.UMInitiate(var Message: TMessage);
var UserStyle : string;
begin
  NotifyOtherApps(NAE_OPEN, IntToStr(User.DUZ));
  LoadUserPreferences;
  UserStyle := uTMGOptions.ReadString('CPRS Style', '');
  if UserStyle <> '' then
   //kt temporarily removing to see underlying appearanceTStyleManager.SetStyle(UserStyle);  //temporarily removing to see underlying appearance
  TMGInitialFontSize := MainFontSize;  //kt 4/28/21
  GetBAStatus(User.DUZ,Patient.DFN);
  mnuFileOpenClick(Self);
  Enabled := True;
  // If TimedOut, Close has already been called.
  // 1/28/25 Commenting this out to make CPRS run even if an initial patient wasn't selected.
  //        if not TimedOut and (Patient.DFN = '') then Close;
  if not Timedout and (Patient.DFN = '') then begin   //TMG adding entire if 1/28/25
    SetActiveTab(0);
    HideEverything();
    Application.Processmessages;
  end;
end;

procedure TfrmFrame.FormDestroy(Sender: TObject);
{ free core objects used by CPRS }
var
  ASide : TTabPageSide;
begin
  ClearNoteSnapshots; //kt //codex 11/20/26
  FreeAndNil(FNoteSnapshots); //kt //codex 11/20/26
  Application.OnActivate := FOldActivate;
  Screen.OnActiveFormChange := FOldActiveFormChange;
  FNextButtonBitmap.Free;
  if FNextButton <> nil then FNextButton.Free;
  for ASide := tpsLeft to tpsRight do FTabList[ASide].Free;
  TabColorsList.Free;  //kt 9/11 added
  FlaggedPTList.Free;
  RemoteSites.Free;
  RemoteReports.Free;
  Notifications.Free;
  Changes.Free;
  Encounter.Free;
  Patient.Free;
  User.Free;
  SizeHolder.Free;
  ctxContextor.Free;
  FfrmPagesList.Free; //kt-tabs  Doesn't own objects
  DragAcceptFiles(pnlPatientImage.Handle, False); //kt 4/15/14
end;

procedure TfrmFrame.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
{ cancels close if the user cancels the ReviewChanges screen }
var
  Reason: string;
begin
  if (FCreateProgress < FCP_FINISH) then Exit;
  if User.IsReportsOnly then // Reports Only tab.
    exit;
  if TimedOut then begin
    if Changes.RequireReview then ReviewChanges(TimedOut);
    Exit;
  end;
  if not AllowContextChangeAll(Reason) then CanClose := False;
end;

procedure TfrmFrame.SetUserTools;
var
  item, parent: TToolMenuItem;
  ok: boolean;
  index, i, idx, count: Integer;
  UserTool: TMenuItem;
  Menus: TStringList;
  //  OptionsClick: TNotifyEvent;
begin
  if User.IsReportsOnly then begin // Reports Only tab.
    mnuTools.Clear; // Remove all current items.
    UserTool := TMenuItem.Create(Self);
    UserTool.Caption := 'Options...';
    UserTool.Hint := 'Options';
    UserTool.OnClick := mnuToolsOptionsClick;
    mnuTools.Add(UserTool); // Add back the "Options" menu.
    exit;
  end;
  if User.GECStatus then begin
    UserTool := TMenuItem.Create(self);
    UserTool.Caption := 'GEC Referral Status Display';
    UserTool.Hint := 'GEC Referral Status Display';
    UserTool.OnClick := mnuGECStatusClick;
    mnuTools.Add(UserTool); // Add back the "Options" menu.
    //exit;
  end;
  GetToolMenu; // For all other users, proceed normally with creation of Tools menu:
  for i := uToolMenuItems.Count-1 downto 0 do begin
    item := TToolMenuItem(uToolMenuItems[i]);
    if (AnsiCompareText(item.Caption, 'Event Capture Interface') = 0 ) and
       (not uECSReport.ECSPermit) then
    begin
      uToolMenuItems.Delete(i);
      Break;
    end;
  end;
  Menus := TStringList.Create;
  try
    count := 0;
    idx := 0;
    index := 0;
    while count < uToolMenuItems.Count do begin
      for I := 0 to uToolMenuItems.Count - 1 do begin
        item := TToolMenuItem(uToolMenuItems[i]);
        if assigned(item.MenuItem) then continue;
        if item.SubMenuID = '' then
          ok := True
        else begin
          idx := Menus.IndexOf(item.SubMenuID);
          ok := (idx >= 0);
        end;
        if ok then begin
          inc(count);
          UserTool := TMenuItem.Create(Self);
          UserTool.Caption := Item.Caption;
          if Item.Action <> '' then begin
            UserTool.Hint := Item.Action;
            UserTool.OnClick := ToolClick;
          end;
          Item.MenuItem := UserTool;
          if item.SubMenuID = '' then begin
            mnuTools.Insert(Index,UserTool);
            inc(Index);
          end else begin
            parent := TToolMenuItem(Menus.Objects[idx]);
            parent.MenuItem.Add(UserTool);
          end;
          if item.MenuID <> '' then
            Menus.AddObject(item.MenuID, item);
        end;
      end;
    end;
  finally
    Menus.Free;
  end;
  FreeAndNil(uToolMenuItems);
end;

procedure TfrmFrame.mnuTaskEventClick(Sender: TObject);
begin
  inherited;
  LaunchTaskEvent;
end;

procedure TfrmFrame.mnuTeamsClick(Sender: TObject);
// display Personal Lists Option
//kt added entire function
var value: integer;
begin
  inherited;
  value := 0;
  DialogOptionsLists(-1, -1, Font.Size, value);
end;

procedure TfrmFrame.mnuTestGraphClick(Sender: TObject);
var Cmd:string;
    Dates : string;
    TestIEN:string;
    Location:string;
    Width,Height:integer;
    RelativeDates : boolean;
begin
  inherited;
  //Kill this later... testing only for now
  //DataStr = TYPE (63=LAB)^IEN OF TEST^
  TestIEN:=InputBox('Graph Test','Enter the IEN of the test you want graphed','5130');
  Cmd := TestIEN;
  Width :=  600;
  Height := 400;
  Dates := '^^^^T-65;T-21^3210601^3210715';
  RelativeDates := true;
  Location := CreateGraph(Cmd,Dates,RelativeDates,Width,Height);  
  if piece(Location,'^',1)='-1' then messagedlg('Error creating graph',mterror,[mbOk],0);
  if piece(Location,'^',1)='1' then messagedlg('Graph stored at '+piece(Location,'^',2),mtinformation,[mbOk],0);
end;

procedure TfrmFrame.mnuTMGTempClick(Sender: TObject);
//kt added.  KILL LATER.  
var  TMGTestHTML: TfrmTMGTestHTML;
begin
  inherited;
  TMGTestHTML := TfrmTMGTestHTML.Create(Self);
  TMGTestHTML.ShowModal;
  TMGTestHTML.Free;
end;

procedure TfrmFrame.UpdateECSParameter(var CmdParameter: string);  //ECS
var
  vstID,AccVer,Svr,SvrPort,VUser: string;
begin
  AccVer  := '';
  Svr     := '';
  SvrPort := '';
  VUser   := '';
  if RPCBrokerV <> nil then begin
    AccVer  := RPCBrokerV.AccessVerifyCodes;
    Svr     := RPCBrokerV.Server;
    SvrPort := IntToStr(RPCBrokerV.ListenerPort);
    VUser   := RPCBrokerV.User.DUZ;
  end;
  vstID := GetVisitID;
  CmdParameter :=' Svr=' +Svr
                 +' SvrPort='+SvrPort
                 +' VUser='+ VUser
                 +' PtIEN='+ Patient.DFN
                 +' PdIEN='+IntToStr(Encounter.Provider)
                 +' vstIEN='+vstID
                 +' locIEN='+IntToStr(Encounter.Location)
                 +' Date=0'
                 +' Division='+GetDivisionID;

end;

procedure TfrmFrame.compAccessTabPageCaptionQuery(Sender: TObject; var Text: string);
begin
  Text := GetTabText;
end;

function TfrmFrame.ValidECSUser: boolean;   //ECS
var
  isTrue: boolean;
begin
  Result := True;
  with RPCBrokerV do begin
    ShowErrorMsgs := semQuiet;
    Connected     := True;
   try
      isTrue := CreateContext(TX_ECSOPT);
      if not isTrue then
        Result := False;
      ShowErrorMsgs := semRaise;
    except
      on E: Exception do begin
        ShowErrorMsgs := semRaise;
        Result := False;
      end;
    end;
  end;
end;

procedure TfrmFrame.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  if Assigned(timMessageHeartbeat) then begin //kt //codex 11/29/26
    timMessageHeartbeat.Enabled := False; //kt //codex 11/29/26
  end; //kt //codex 11/29/26
  if bTimerOn then btnTimerResetClick(nil);  //tmg   11/2/20
  FClosing := TRUE;
  SetFormMonitoring(false);
  if FCreateProgress < FCP_FINISH then FTerminate := True;

  FlushNotifierBuffer;
  if FCreateProgress = FCP_FINISH then NotifyOtherApps(NAE_CLOSE, '');
  TerminateOtherAppNotification;

  if GraphFloat <> nil then begin
    if frmFrame.GraphFloatActive then
      GraphFloat.Close;
    GraphFloat.Release;
  end;

  // unhook the timeout hooks
  ShutDownTimeOut;
  // clearing changes will unlock notes
  if FCreateProgress = FCP_FINISH then Changes.Clear;
  // clear server side flag global tmp
  if FCreateProgress = FCP_FINISH then ClearFlag;
  // save user preferences
  if FCreateProgress = FCP_FINISH then SaveUserPreferences;
  // call close for each page in case there is any special processing
  if FCreateProgress > FCP_FORMS then begin
    mnuFrame.Merge(nil);
    frmCover.Close;      //frmCover.Release;
    //kt //codex original --> frmProblems.Close;   //frmProblems.Release;
    if Assigned(frmProblems) then begin  //kt //codex 12/16/26
      frmProblems.Close;  //kt //codex 12/16/26
    end;  //kt //codex 12/16/26
    //kt //codex original --> frmMeds.Close;       //frmMeds.Release;
    if Assigned(frmMeds) then frmMeds.Close;       //frmMeds.Release;  //kt //codex 8/25/26
    frmOrders.Close;     //frmOrders.Release;
    frmNotes.Close;      //frmNotes.Release;
    frmConsults.Close;   //frmConsults.Release;
    //kt //codex original --> frmDCSumm.Close;     //frmDCSumm.Release;
    if Assigned(frmDCSumm) then frmDCSumm.Close;     //frmDCSumm.Release;  //kt //codex 8/25/26
    if Assigned(frmSurgery) then frmSurgery.Close;    //frmSurgery.Release;
    frmLabs.Close;       //frmLabs.Release;
    frmReports.Close;    //frmReports.Release;
    if Assigned(frmImagingReports) then begin //kt //codex 11/17/26
      frmImagingReports.Close; //kt //codex 11/17/26
      frmImagingReports := nil; //kt //codex 11/17/26
    end; //kt //codex 11/17/26
    frmGraphData.Close;  //frmGraphData.Release;
  end;
//  with mnuTools do for i := Count - 1 downto 0 do
//  begin
//    UserTool := Items[i];
//    if UserTool <> nil then
//    begin
//      Delete(i);
//      UserTool.Free;
//    end;
//  end;
  //Application.ProcessMessages;  // so everything finishes closing
  // if < FCP_FINISH we came here from inside FormCreate, so need to call terminate
  //if GraphFloat <> nil then GraphFloat.Release;
  if FCreateProgress < FCP_FINISH then Application.Terminate;
end;

procedure TfrmFrame.SetDebugMenu;
var
  IsProgrammer: Boolean;
begin
  IsProgrammer := User.HasKey('XUPROGMODE') or (ShowRPCList = True);
  mnuHelpBroker.Visible  := IsProgrammer;
  mnuHelpLists.Visible   := IsProgrammer;
  mnuHelpSymbols.Visible := IsProgrammer;
  Z6.Visible             := IsProgrammer;
end;

{ Updates posted to MainForm --------------------------------------------------------------- }

procedure TfrmFrame.UMNewOrder(var Message: TMessage);
{ post a notice of change in orders to all TPages, wParam=OrderAction, lParam=TOrder }
var
  OrderAct: string;
begin
  with Message do begin
    if assigned(frmEncounterFrame) then frmEncounterFrame.NotifyOrder(WParam, TOrder(LParam));  //kt added
    frmCover.NotifyOrder(WParam, TOrder(LParam));
    //kt //codex original --> frmProblems.NotifyOrder(WParam, TOrder(LParam));
    if Assigned(frmProblems) then begin  //kt //codex 12/16/26
      frmProblems.NotifyOrder(WParam, TOrder(LParam));  //kt //codex 12/16/26
    end;  //kt //codex 12/16/26
    //kt //codex original --> frmMeds.NotifyOrder(WParam, TOrder(LParam));
    if Assigned(frmMeds) then frmMeds.NotifyOrder(WParam, TOrder(LParam));  //kt //codex 8/25/26
    frmOrders.NotifyOrder(WParam, TOrder(LParam));
    frmNotes.NotifyOrder(WParam, TOrder(LParam));
    frmConsults.NotifyOrder(WParam, TOrder(LParam));
    //kt //codex original --> frmDCSumm.NotifyOrder(WParam, TOrder(LParam));
    if Assigned(frmDCSumm) then frmDCSumm.NotifyOrder(WParam, TOrder(LParam));  //kt //codex 8/25/26
    if Assigned(frmSurgery) then frmSurgery.NotifyOrder(WParam, TOrder(LParam));
    frmLabs.NotifyOrder(WParam, TOrder(LParam));
    frmReports.NotifyOrder(WParam, TOrder(LParam));
    lblPtCWAD.Caption := GetCWADInfo(Patient.DFN);
    if Length(lblPtCWAD.Caption) > 0
      then lblPtPostings.Caption := 'Postings'
    else lblPtPostings.Caption := 'No Postings';
    pnlPostings.Caption := lblPtPostings.Caption + ' ' + lblPtCWAD.Caption;
    OrderAct := '';
    case WParam of
      ORDER_NEW:   OrderAct := 'NW';
      ORDER_DC:    OrderAct := 'DC';
      ORDER_RENEW: OrderAct := 'RN';
      ORDER_HOLD:  OrderAct := 'HD';
      ORDER_EDIT:  OrderAct := 'XX';
      ORDER_ACT:   OrderAct := 'AC';
    end;
    if Length(OrderAct) > 0 then NotifyOtherApps(NAE_ORDER, OrderAct + U + TOrder(LParam).ID);  // add FillerID
  end;
end;

{ Tab Selection (navigate between pages) --------------------------------------------------- }

procedure TfrmFrame.WMSetFocus(var Message: TMessage);
var ALastPage : TfrmPage;  //kt-tabs 11/26/22
begin
  //kt tabs mod
  ALastPage := FLastPages[TabCtrlClickedSide];
  if (ALastPage <> nil) and (not TimedOut) and
 (not (csDestroying in ALastPage.ComponentState)) and ALastPage.Visible
  then ALastPage.FocusFirstControl;
end;

procedure TfrmFrame.UMShowPage(var Message: TMessage);
{ shows a page when the UM_SHOWPAGE message is received }
var
  ShowSide: TTabPageSide; //kt //codex 11/22/26
begin
  if (Message.WParam = Ord(tpsLeft)) or (Message.WParam = Ord(tpsRight)) then begin //kt //codex 11/22/26
    ShowSide := TTabPageSide(Message.WParam); //kt //codex 11/22/26
    if not Assigned(FLastPages[ShowSide]) or (FLastPages[ShowSide].PageID <> Message.LParam) then begin //kt //codex 11/22/26
      Exit; //kt //codex 11/22/26
    end; //kt //codex 11/22/26
  end else begin //kt //codex 11/22/26
    ShowSide := TabCtrlClickedSide; //kt //codex 11/22/26
  end; //kt //codex 11/22/26
  if FCCOWDrivedChange then FCCOWDrivedChange := False;
  //kt-tabs mod
  //kt //codex original --> if Assigned(FLastPages[TabCtrlClickedSide]) then FLastPages[TabCtrlClickedSide].DisplayPage;
  if Assigned(FLastPages[ShowSide]) then begin //kt //codex 11/22/26
    FLastPages[ShowSide].DisplayPage; //kt //codex 11/22/26
  end; //kt //codex 11/22/26

  FChangeSource := CC_CLICK;  // reset to click so we're only dealing with exceptions to click
  if assigned(FTabChanged) then
    FTabChanged(Self);
end;


procedure TfrmFrame.AddVitalsEntryToPageMenu(PageMenu: TMainMenu);
//kt //codex added entire procedure 12/8/26
var
  I, J: Integer;
  ActionMenu, Entry: TMenuItem;
begin
  for I := 0 to PageMenu.Items.Count - 1 do begin
    ActionMenu := PageMenu.Items[I];
    if (ActionMenu.GroupIndex = mnuAction.GroupIndex) and
      SameText(StringReplace(ActionMenu.Caption, '&', '', [rfReplaceAll]), 'Action') then begin
      for J := 0 to ActionMenu.Count - 1 do begin
        if ActionMenu.Items[J].Action = actEnterVitalSigns then begin
          Exit;
        end;
      end;
      //kt //codex original -->       Entry.Action := actEnterVitalSigns;
      ActionMenu.AutoHotkeys := maManual; //kt //codex 12/8/26 -- begin mod --
      Entry := TMenuItem.Create(ActionMenu);
      Entry.Caption := actEnterVitalSigns.Caption;
      ActionMenu.Add(Entry);
      // Assign the other accelerators once with V already reserved.
      ActionMenu.RethinkHotkeys;
      Entry.Action := actEnterVitalSigns;
      Entry.Caption := actEnterVitalSigns.Caption; //kt //codex 12/8/26 -- end mod --
      Exit;
    end;
  end;
end;

procedure TfrmFrame.SwitchToPage(ASide: TTabPageSide; NewForm: TfrmPage);
//kt-tabs 11/26/22  NOTE: This is overloaded version of code above.  Later, try to combine to avoid duplicate code.
{ unmerge/merge menus, bring page to top of z-order, call form-specific OnDisplay code }
var
  APnlPage : TPanel;
  PriorForm : TfrmPage;
  SnapshotMoved: Boolean; //kt //codex 11/22/26
  ShowPageID: TPageID; //kt //codex 11/22/26
  PageHandle: HWND; //kt //codex 12/5/26
begin
  APnlPage := PnlPages[ASide];
  SnapshotMoved := Assigned(NewForm) and (NewForm is TfrmSnapshotTab) and (NewForm.Parent <> APnlPage); //kt //codex 11/22/26
  PriorForm := FLastPages[ASide];
  if PriorForm = NewForm then begin
    if Assigned(NewForm) and ((NewForm.Parent <> APnlPage) or not NewForm.Visible) then begin //kt //codex 11/20/26
      NewForm.Parent := APnlPage; //kt //codex 11/20/26
      NewForm.Align := alClient; //kt //codex 11/20/26
      NewForm.Show; //kt //codex 11/20/26
      NewForm.BringToFront; //kt //codex 11/20/26
      if SnapshotMoved then begin //kt //codex 11/22/26
        TfrmSnapshotTab(NewForm).LoadSnapshot; //kt //codex 11/22/26
      end; //kt //codex 11/22/26
      //kt //codex original --> PostMessage(Handle, UM_SHOWPAGE, 0, 0); //kt //codex 11/20/26
      PostMessage(Handle, UM_SHOWPAGE, Ord(ASide), NewForm.PageID); //kt //codex 11/22/26
    end else if Notifications.Active and Assigned(NewForm) then begin //kt //codex 11/20/26
      //kt //codex original --> if Notifications.Active and Assigned(NewForm) then PostMessage(Handle, UM_SHOWPAGE, 0, 0);
      //kt //codex original --> PostMessage(Handle, UM_SHOWPAGE, 0, 0); //kt //codex 11/20/26
      PostMessage(Handle, UM_SHOWPAGE, Ord(ASide), NewForm.PageID); //kt //codex 11/22/26
    end; //kt //codex 11/20/26
    Exit;
  end;
  // Suppress painting of the visible pane while its page is replaced. //kt //codex 12/5/26
  PageHandle := 0; //kt //codex 12/5/26
  if Assigned(NewForm) and APnlPage.HandleAllocated and IsWindowVisible(APnlPage.Handle) then begin //kt //codex 12/5/26
    PageHandle := APnlPage.Handle; //kt //codex 12/5/26
    RedrawSuspend(PageHandle); //kt //codex 12/5/26
  end; //kt //codex 12/5/26
  try //kt //codex 12/5/26
  //kt //codex original -->   if Assigned(PriorForm) then begin
    if Assigned(PriorForm) and (PriorForm.Parent = APnlPage) then begin //kt //codex 11/24/26
      //kt //codex original --> mnuFrame.Unmerge(FLastPages[ASide].Menu);
  //kt //codex original -->     if Assigned(FLastPages[ASide].Menu) then begin //kt //codex 11/20/26
      if Assigned(PriorForm.Menu) then begin //kt //codex 11/24/26
  //kt //codex original -->       mnuFrame.Unmerge(FLastPages[ASide].Menu); //kt //codex 11/20/26
        mnuFrame.Unmerge(PriorForm.Menu); //kt //codex 11/24/26
      end; //kt //codex 11/20/26
      PriorForm.Align := alNone;
      PriorForm.Hide;
    end;
    if Assigned(NewForm) then begin
      {if ((FLastPage = frmOrders) and (NewForm.Name <> frmMeds.Name))
        or ((FLastPage = frmMeds) and (NewForm.Name <> frmOrders.Name)) then
      begin
        if not CloseOrdering then
          Exit;
      end;}
      NewForm.Parent := APnlPage;  //kt-tabs.  This will set it to appear on right vs left side
      //kt //codex original --> mnuFrame.Merge(NewForm.Menu);
      if Assigned(NewForm.Menu) then begin //kt //codex 11/20/26
        AddVitalsEntryToPageMenu(NewForm.Menu); //kt //codex 12/8/26
        mnuFrame.Merge(NewForm.Menu); //kt //codex 11/20/26
      end; //kt //codex 11/20/26
      NewForm.Align := alClient; //kt-tabs
      NewForm.Show;
      if SnapshotMoved then begin //kt //codex 11/22/26
        TfrmSnapshotTab(NewForm).LoadSnapshot; //kt //codex 11/22/26
      end; //kt //codex 11/22/26
    end;
  finally //kt //codex 12/5/26
    if (PageHandle <> 0) and APnlPage.HandleAllocated and (APnlPage.Handle = PageHandle) then begin //kt //codex 12/5/26
      SendMessage(PageHandle, WM_SETREDRAW, 1, 0); //kt //codex 12/5/26
      RedrawWindow(PageHandle, nil, 0, RDW_INVALIDATE or RDW_ERASE or RDW_FRAME or RDW_ALLCHILDREN); //kt //codex 12/5/26
    end; //kt //codex 12/5/26
  end; //kt //codex 12/5/26
  lstCIRNLocations.Visible := False;
  pnlCIRN.BevelOuter := bvRaised;
  lstCIRNLocations.SendToBack;
  mnuFilePrint.Enabled := False;           // let individual page enable this
  mnuFilePrintSetup.Enabled := False;      // let individual page enable this
  mnuFilePrintSelectedItems.Enabled := False;
  FLastPages[ASide] := NewForm;
  if not Assigned(NewForm) then exit;

  {
  //kt removed 12/2/22.  I don't know why this is needed.  And if other form is visible on
  //                     other side, then changing it's align would not be appropriate
  //           If I end up needing this, then I should cycle through list of all
  //           forms, and see if they equal NewForm, and if NOT, and is also NOT
  //           on other side, THEN change align to alNone

  if NewForm.Name = frmNotes.Name then frmNotes.Align := alClient
    else frmNotes.Align := alNone;
  if NewForm.Name = frmConsults.Name then frmConsults.Align := alClient
    else frmConsults.Align := alNone;
  if NewForm.Name = frmReports.Name then frmReports.Align := alClient
    else frmReports.Align := alNone;
  //kt //codex original --> if NewForm.Name = frmDCSumm.Name then frmDCSumm.Align := alClient
  //kt //codex original -->   else frmDCSumm.Align := alNone;
  if Assigned(frmDCSumm) then begin  //kt //codex 8/25/26
    if NewForm.Name = frmDCSumm.Name then frmDCSumm.Align := alClient  //kt //codex 8/25/26
      else frmDCSumm.Align := alNone;  //kt //codex 8/25/26
  end;  //kt //codex 8/25/26
  if Assigned(frmSurgery) then
    if NewForm.Name = frmSurgery.Name then frmSurgery.Align := alclient
      else frmSurgery.Align := alNone;

  //kt 9/11 -- start addition
  if Assigned (frmImages) and (NewForm.Name = frmImages.Name) then begin
    frmImages.Align := alClient;
  end else begin
    frmImages.Align := alNone;
  end;
  }

  if Assigned (frmNotes) and (NewForm.Name = frmNotes.Name) and (ASide = tpsRight) then begin  //kt-tabs
  //kt debug if working later...
    //kt Note: The following two lines must be done **AFTER**
    //         the assigment of Parent to a Panel.  Otherwise
    //         the ActiveX object looses its attachement point
    //         or something and the document objects turns nil.
    frmNotes.HtmlViewer.Loaded;  //kt 9/11
    frmNotes.HtmlEditor.Loaded;  //kt 9/11
  end;

  //kt 9/11 -- end addition
  NewForm.BringToFront;                    // to cause tab switch to happen immediately
//CQ12232 NewForm.FocusFirstControl;
  ShowPageID := NewForm.PageID; //kt //codex 11/22/26
  //kt //codex original --> Application.ProcessMessages;
  // Let the message loop paint after the page switch completes. //kt //codex 12/5/26
  //kt //codex original --> PostMessage(Handle, UM_SHOWPAGE, 0, 0);  // this calls DisplayPage for the form
  PostMessage(Handle, UM_SHOWPAGE, Ord(ASide), ShowPageID); //kt //codex 11/22/26
end;

procedure TfrmFrame.mnuChangeESClick(Sender: TObject);
begin
  ChangeES;
end;

procedure TfrmFrame.mnuChangelogClick(Sender: TObject);
//var ChangeLog:TStringList;
begin
  inherited;
  ViewChangeLog('ALL');
end;

procedure TfrmFrame.mnuChartTabClick(Sender: TObject);
{ use the Tag property of the menu item to switch to proper page }
var APageID : TPageID;
begin
  APageID := TMenuItem(Sender).Tag;  //values for .Tag are the same as CT_COVER, CT_PROBLEMS, etc., defined in uConst.pas
  SelectChartTab(APageID);
end;


function TfrmFrame.MainSideTabWidthTarget(Mode: TTabPageOpenMode) : integer;
const
  PCT_SIZE : array[tpoOpen .. tpoClosed] of integer = (40, 2); //RIGHT side will be this % of total form width based on mode
var LPct : real;
begin
  LPct := (100-PCT_SIZE[Mode])/100;
  Result  := Floor(pnlMain.Width * LPct);
end;

//kt //codex original --> procedure TfrmFrame.SetTabOpenMode(Mode: TTabPageOpenMode); //kt-tabs
procedure TfrmFrame.SetTabOpenMode(Mode: TTabPageOpenMode; SelectDefault: Boolean); //kt //codex 11/20/26
var //kt //codex 12/11/26
  OriginalWidth: Integer; //kt //codex 12/11/26
begin
  OriginalWidth := Width; //kt //codex 12/11/26
  if Mode = tpoClosed then begin //kt //codex 11/20/26
    FRightPanelNeedsAutoClosure := False; //kt //codex 11/20/26
  end; //kt //codex 11/20/26
  FTabPageOpenMode := Mode;
  case Mode of
    tpoClosed : begin
                  SelectChartTab(tpsRight, CT_NOPAGE);
                  frameLRSplitter.Color := clBtnFace;
                end;
    tpoOpen :   begin
                  // Size the right pane before attaching its first page. //kt //codex 12/11/26
                  pnlMainL.Width := MainSideTabWidthTarget(Mode); //kt //codex 12/11/26
                  //kt //codex original --> SelectChartTab(tpsRight, CT_ORDERS); //change to default page ....  ? set by param?
                  if SelectDefault then begin //kt //codex 11/20/26
                    SelectChartTab(tpsRight, CT_ORDERS); //kt //codex 11/20/26
                  end; //kt //codex 11/20/26
                  frameLRSplitter.Color := clSkyBlue; //clBtnHighlight;
                end;
  end; //case
  pnlMainL.Width := MainSideTabWidthTarget(FTabPageOpenMode);
  if (WindowState = wsNormal) and (Width <> OriginalWidth) then begin //kt //codex 12/11/26
    Width := OriginalWidth; //kt //codex 12/11/26
  end; //kt //codex 12/11/26
end;

procedure TfrmFrame.SelectChartTab(PageID : TPageID);
begin
  SelectChartTab(TabCtrlClickedSide, PageID);  //kt-tabs mod
end;

procedure TfrmFrame.SelectChartTab(ASide : TTabPageSide; PageID : TPageID);
//kt added 12/10/20, taken from mnuChartTabClick above
//kt NOTE PageID example:  CT_NOTES    =  6;  defined in uConst
var
  ATabPage : TTabControl;
  ATabIndex: Integer;  //kt //codex 8/25/26
begin
  if (ASide = tpsRight) and (PageID = CT_NOTES) then begin //kt //codex 11/24/26
    Exit; //kt //codex 11/24/26
  end; //kt //codex 11/24/26
  ATabPage := FTabPages[ASide];
  if PageID = CT_NOPAGE then begin
    ATabPage.TabIndex := -1;  //kt //codex 8/25/26
    LastTabPageID[ASide] := PageID;  //kt //codex 8/25/26
    tabPagesChange(ASide);  //kt //codex 8/25/26
    Exit;  //kt //codex 8/25/26
  end;  //kt //codex 8/25/26
  ATabIndex := PageIDToTabIndex(ASide, PageID);  //kt //codex 8/25/26
  if ATabIndex < 0 then Exit;  //kt //codex 8/25/26
  ATabPage.TabIndex := ATabIndex;  //kt //codex 8/25/26
  LastTabPageID[ASide] := PageID; //kt TabIndexToPageID(ATabPage.TabIndex);
  tabPagesChange(ASide);
end;


procedure TfrmFrame.SelectChartTabByIndex(ASide : TTabPageSide; TabIndex : integer);   //kt-tabs added
var
  ATabPage : TTabControl;
begin
  ATabPage := FTabPages[ASide];
  ATabPage.TabIndex := TabIndex;
  LastTabPageID[ASide] := TabIndexToPageID(ASide, ATabPage.TabIndex);
  tabPagesChange(ASide);
end;


function  TfrmFrame.GetLastTabs(Index : TTabPageSide) : integer;   //kt-tabs 11/26/22
begin
  case index of
    tpsLeft  : Result := FLastTabL;
    tpsRight : Result := FLastTabR;
    else       Result := FLastTabL;
  end;
end;

procedure TfrmFrame.SetLastTabs(Index : TTabPageSide; value : integer);  //kt-tabs 11/26/22
begin
  if value = CT_DASHBOARD then begin //kt //codex 11/17/26
    Exit; //kt //codex 11/17/26
  end; //kt //codex 11/17/26
  case index of
    tpsLeft  : FLastTabL := value;
    tpsRight : FLastTabR := value;
  end;
end;

function  TfrmFrame.GetNextTabs(Index : TTabPageSide) : integer;   //kt-tabs 11/26/22
begin
  case index of
    tpsLeft : Result := FNextTabL;
    tpsRight : Result := FNextTabR;
    else       Result := 0;
  end;
end;

procedure TfrmFrame.SetNextTab(Index : TTabPageSide; value : integer);  //kt-tabs 11/26/22
begin
  case index of
    tpsLeft  : FNextTabL := value;
    tpsRight : FNextTabR := value;
  end;
end;

function  TfrmFrame.GetChangingTab(Index : TTabPageSide) : integer;  //kt-tabs 11/26/22
begin
  case index of
    tpsLeft  : Result := FChangingTabL;
    tpsRight : Result := FChangingTabR;
    else       Result := 0;
  end;
end;

procedure TfrmFrame.SetChangingTab(Index : TTabPageSide; value : integer);  //kt-tabs 11/26/22
begin
  case index of
    tpsLeft  : FChangingTabL := value;
    tpsRight : FChangingTabR := value;
  end;
end;

function TfrmFrame.OtherPageSide(ASide : TTabPageSide) : TTabPageSide;  //kt-tabs 11/26/22
begin
  case ASide of
    tpsLeft  : Result := tpsRight;
    tpsRight : Result := tpsLeft;
    else       Result := tpsLeft;
  end;
end;

function TfrmFrame.TabSide(ATabPage : TTabControl) : TTabPageSide;  //kt-tabs;
begin
  if ATabPage = tabPageR then begin
    Result := tpsRight;
  end else begin
    Result := tpsLeft;
  end;
end;

function TfrmFrame.GetFLastPage(Index : TTabPageSide) : TFrmPage;      //kt-tabs 11/26/22
begin
  case index of
    tpsLeft  : Result := FLastPageL;
    tpsRight : Result := FLastPageR;
    else       Result := nil;
  end;
end;

procedure TfrmFrame.SetFLastPage(Index : TTabPageSide; value : TFrmPage);    //kt-tabs 11/26/22
begin
  case index of
    tpsLeft  : FLastPageL := value;
    tpsRight : FLastPageR := value;
  end;
end;

function TfrmFrame.TabPage(ASide : TTabPageSide = tpsUnspecified) : TTabControl; //kt-tabs added 12/1/22
begin
  if ASide = tpsUnspecified then ASide := TabCtrlClickedSide;
  Result := FTabPages[ASide];
end;

procedure TfrmFrame.tabPagesChange(ASide: TTabPageSide);  //kt-tabs
{ switches to form linked to NewTab }
var
  PageID, OtherPageID : TPageID;
  ATabPage, OtherTabPage : TTabControl;
  OtherSide : TTabPageSide;

begin
  //tmg Check for opened TOC    2/27/24
  if assigned(frmNotes.frmNoteTOC) then begin
    frmNotes.frmNoteTOC.AnimateClose := False;
    frmNotes.SetTOCButtonStatus(1);
  end;  //end TMG addition
  ATabPage := FTabPages[ASide];
  OtherSide := OtherPageSide(ASide);
  OtherTabPage := TabPage(OtherSide);
  PageID := TabIndexToPageID(ASide, ATabPage.TabIndex);
  if (ASide = tpsRight) and FRightPanelNeedsAutoClosure and //kt //codex 11/20/26
     (PageID <> CT_NOPAGE) and Assigned(FNoteSnapshots) and //kt //codex 11/20/26
     (FNoteSnapshots.IndexOf(IntToStr(PageID)) < 0) then begin //kt //codex 11/20/26
    FRightPanelNeedsAutoClosure := False; //kt //codex 11/20/26
  end; //kt //codex 11/20/26
  if Assigned(FNoteSnapshots) and (FNoteSnapshots.IndexOf(IntToStr(PageID)) >= 0) and //kt //codex 11/20/26
     (FSnapshotPatientDFN <> Patient.DFN) then begin //kt //codex 11/20/26
    ATabPage.TabIndex := -1; //kt //codex 11/20/26
    SwitchToPage(ASide, nil); //kt //codex 11/20/26
    Exit; //kt //codex 11/20/26
  end; //kt //codex 11/20/26
  {    6/9/26
  if PageID = CT_Notes then begin  //6/9/26 ELH added
    if frmNotes.FLoadingNotes then begin
      ShowMessage('Please allow notes to load before changing tabs.');
      exit;
    end;
  end;
  }
  if PageID = CT_PROBLEMS then ProbTabClicked := true; //needed in fProbs
  if User.IsReportsOnly then PageID := CT_REPORTS;  // Reports Only tab.
  //kt //codex 8/25/26
  // When the right-side panel is collapsed, its remembered tab selection should
  // not force the left side away from the requested page.
  if (OtherSide = tpsRight) and (FTabPageOpenMode = tpoClosed) then begin
    OtherPageID := CT_NOPAGE;
  end else begin
    OtherPageID := TabIndexToPageID(Otherside, OtherTabPage.TabIndex);
  end;
  if (OtherSide = tpsRight) and (FTabPageOpenMode = tpoClosed) and //kt //codex 11/22/26
     Assigned(FNoteSnapshots) and (FNoteSnapshots.IndexOf(IntToStr(PageID)) >= 0) and //kt //codex 11/22/26
     Assigned(FLastPages[OtherSide]) and (FLastPages[OtherSide].PageID = PageID) then begin //kt //codex 11/22/26
    SelectChartTab(OtherSide, CT_NOPAGE); //kt //codex 11/22/26
  end; //kt //codex 11/22/26
  if (PageID = OtherPageID) and (PageID <> CT_NOPAGE) then begin   //kt-tabs
    if User.IsReportsOnly then begin
      OtherPageID := CT_NOPAGE;
    //kt //codex original --> end else if OtherSide = tpsLeft then begin
    end else begin //kt //codex 11/20/26
      if PageID <> CT_COVER then begin
        OtherPageID := CT_COVER;
      end else begin
//kt //codex original -->         OtherPageID := CT_NOTES;
        if OtherSide = tpsRight then begin //kt //codex 11/24/26
          OtherPageID := CT_ORDERS; //kt //codex 11/24/26
        end else begin //kt //codex 11/24/26
          OtherPageID := CT_NOTES; //kt //codex 11/24/26
        end; //kt //codex 11/24/26
      end;
    end;
//kt //codex original -->     if Assigned(FNoteSnapshots) and (FNoteSnapshots.IndexOf(IntToStr(PageID)) >= 0) and //kt //codex 11/22/26
//kt //codex original -->        Assigned(FLastPages[ASide]) and (FLastPages[ASide].PageID = OtherPageID) then begin //kt //codex 11/22/26
    if (OtherPageID <> CT_NOPAGE) and Assigned(FLastPages[ASide]) and //kt //codex 11/24/26
       (FLastPages[ASide].PageID = OtherPageID) then begin //kt //codex 11/24/26
      SwitchToPage(ASide, nil); //kt //codex 11/22/26
    end; //kt //codex 11/22/26
    SelectChartTab(OtherSide, OtherPageID);
  end;
  TabCtrlClickedSide := ASide;  //Should be done AFTER other side is changed.
  if (PageID <> CT_NOPAGE) and (ATabPage.CanFocus) and Assigned(FLastPages[ASide]) and (not ATabPage.Focused) then begin
    try       //eRx  9/4/12   SetFocus caused as error if eRx alert was selected before the first patient
      ATabPage.SetFocus;  //CQ: 14854
    except
      //Do Nothing
    end;
  end;
  //kt //codex original --> case PageID of
  if Assigned(FNoteSnapshots) and (FNoteSnapshots.IndexOf(IntToStr(PageID)) >= 0) then begin //kt //codex 11/20/26
//kt //codex original -->     SwitchToPage(ASide, TfrmNoteSnapshot(FNoteSnapshots.Objects[FNoteSnapshots.IndexOf(IntToStr(PageID))])); //kt //codex 11/20/26
    SwitchToPage(ASide, TfrmSnapshotTab(FNoteSnapshots.Objects[FNoteSnapshots.IndexOf(IntToStr(PageID))])); //kt //codex 11/20/26
  end else begin //kt //codex 11/20/26
  case PageID of //kt //codex 11/20/26
    CT_NOPAGE:    SwitchToPage(Aside,nil);
    CT_COVER:     SwitchToPage(Aside,frmCover);
    CT_PROBLEMS:  SwitchToPage(Aside,frmProblems);
    //kt 8/24/26 CT_MEDS:      SwitchToPage(Aside,frmMeds);
    CT_ORDERS:    SwitchToPage(Aside,frmOrders);
    CT_NOTES:     SwitchToPage(Aside,frmNotes);
    CT_CONSULTS:  SwitchToPage(Aside,frmConsults);
    //kt 8/24/26 CT_DCSUMM:    SwitchToPage(Aside,frmDCSumm);
    CT_SURGERY:   SwitchToPage(Aside,frmSurgery);
    CT_LABS:      SwitchToPage(Aside,frmLabs);
    CT_REPORTS:   SwitchToPage(Aside,frmReports);
    CT_IMAGING:   SwitchToPage(Aside,frmImagingReports); //kt //codex 11/17/26
    CT_IMAGES:    SwitchToPage(Aside,frmImages);     //kt 9/11
    CT_MAILBOX:   SwitchToPage(Aside,frmMailbox);    //tmg
    CT_DASHBOARD: SwitchToPage(Aside,frmDashboard);  //tmg  4/19/24
    CT_POPHEALTH: SwitchToPage(Aside,frmPopHealth);
    CT_TOPICS:    SwitchToPage(Aside,frmTopics);  //kt //codex 9/14/26
    CT_TABLEDATA: SwitchToPage(Aside,frmTableData); //kt //codex 12/20/26
    CT_NOTEMEDS: SwitchToPage(Aside, frmNoteMeds); //kt //codex 12/21/26
    CT_RXHISTORY: SwitchToPage(Aside,frmRxHistory);  //kt //codex 11/2/26
    //kt 8/24/26 CT_WEBTAB1..CT_LAST_WEBTAB:  SwitchToPage(Aside,TfrmPage(WebTabsList[PageID-CT_WEBTAB1]));  //kt 9/11
  end; {case}
  end; //kt //codex 11/20/26
  if ScreenReaderSystemActive and FCtrlTabUsed then
    SpeakPatient;
  ChangingTabs[ASide] := PageID;
end;

procedure TfrmFrame.tabPageChange(Sender: TObject);
{ switches to form linked to NewTab }
begin
  tabPagesChange(TabSide(TTabControl(sender))); //kt
end;

procedure TfrmFrame.PatientImageClick(Sender: TObject);
//kt added 4/14/14
//Move to TfrmFrame
var frmPatientPhotoIDFull : TfrmPatientPhotoID;
var refresh : boolean;
begin
  inherited;
  //if assigned(frmPatientPhotoID) then FreeAndNil(frmPatientPhotoID);
  frmPatientPhotoIDFull:= TfrmPatientPhotoID.Create(Self);
  if FDragAndDropFName <> '' then begin
    Refresh :=  (frmPatientPhotoIDFull.ShowModalUploadFName(Patient.DFN, FDragAndDropFName) = mrOK);
    FDragAndDropFName := '';
  end else begin
    Refresh :=  (frmPatientPhotoIDFull.ShowModal(Patient.DFN,True) = mrOK)
  end;
  if refresh then begin
    PatientImage.Picture.Bitmap.Assign(frmPatientPhotoIDFull.MostRecentThumbBitmap);
  end;
  frmPatientPhotoIDFull.Free;
end;

procedure TfrmFrame.PatientImageMouseEnter(Sender: TObject);
begin
  inherited;
  try
    if not assigned(frmPatientPhotoID) then frmPatientPhotoID:= TfrmPatientPhotoID.Create(Self);
    frmPatientPhotoID.ShowPreviewMode(Patient.DFN,Self.PatientImage,ltRight);
  except
    //On E : exception do messagedlg('Error on Mouse Enter'+#13#10+E.Message,mtError,[mbok],0);
  end;
end;

procedure TfrmFrame.PatientImageMouseLeave(Sender: TObject);
begin
  inherited;
  try
    if assigned(frmPatientPhotoID) then frmPatientPhotoID.hide;
  except
    //On E : exception do messagedlg('Error on Mouse Leave'+#13#10+E.Message,mtError,[mbok],0);
  end;

end;

function  TfrmFrame.TabPageID(ASide : TTabPageSide = tpsUnspecified) : TPageID;
//kt-tabs 12/1/22
//Return ID (e.g. CT_COVER) of active tab page.
var tabIndex : integer;
begin
  if ASide=tpsUnspecified then begin    //THIS IS JUST A TEST 12/6/22
    Result :=-1;
    exit;
  end;
  TabIndex := TabPage(ASide).TabIndex;
  Result := TabIndexToPageID(ASide, TabIndex);
end;

function TfrmFrame.PageIDToTabIndex(ASide : TTabPageSide; PageID : TPageID): Integer;
// FTabList used as FTabList.strings[] = <PageID>, and object FTabList.objects[] = <TabIndex>
//       e.g. FTabList.IndexOf(CT_NOTES) --> E.g. 5, FTabList[5].object is tab index of CT_NOTES)
var i : integer;
begin
  Result := -1;
  i := FTabList[ASide].IndexOf(IntToStr(PageID));
  if i > -1 then result := integer(FTabList[ASide].Objects[i]);
end;


function TfrmFrame.TabIndexToPageID(ASide : TTabPageSide; TabIndex: Integer): TPageID;
// FTabList used as FTabList.strings[] = <PageID>, and object FTabList.objects[] = <TabIndex>
//       e.g. FTabList.IndexOf(CT_NOTES) --> E.g. 5, FTabList[5].object is tab index of CT_NOTES)
var i : integer;
begin
  Result := CT_NOPAGE;
  for i := 0 to FTabList[ASide].Count - 1 do begin
    if integer(FTabList[ASide].Objects[i]) = TabIndex then begin
      Result := StrToIntDef(FTabList[ASide].Strings[i], CT_UNKNOWN);
      break;
    end;
  end;
end;


procedure TfrmFrame.timCheckSequelTimer(Sender: TObject);
begin
  inherited;
  timCheckSequel.Enabled := false;
  CurSequelPat := TCurrentSequelPat.Create();
  if (CurSequelPat.New) and (CurSequelPat.DFN<>Patient.DFN) then begin
    if messagedlg('Would you like to open '+CurSequelPat.Name+'''s chart?',mtConfirmation,[mbYes,mbNo],0)=mrYes then begin
      Showmsg('Changing to DFN '+CurSequelPat.DFN);
    end;
  end;
  CurSequelPat.Free;
  timCheckSequel.Enabled := true;
end;

{ File Menu Events ------------------------------------------------------------------------- }

procedure TfrmFrame.SetupPatient(AFlaggedList : TStringList);
var
  AMsg, SelectMsg: string;
  PriorLocation, PriorProvider, PriorVisitCaption: string; //kt //codex 11/16/26
begin
  if Assigned(FNoteSnapshots) and (FNoteSnapshots.Count > 0) and (FSnapshotPatientDFN <> Patient.DFN) then begin //kt //codex 11/20/26
    ClearNoteSnapshots; //kt //codex 11/20/26
  end; //kt //codex 11/20/26
  PriorLocation := lblPtLocation.Caption; //kt //codex 11/16/26
  PriorProvider := lblPtProvider.Caption; //kt //codex 11/16/26
  PriorVisitCaption := pnlVisit.Caption; //kt //codex 11/16/26
  with Patient do begin
    //kt //codex original --> ClearPatient;  // must be called to avoid leaving previous patient's information visible!
    CleanupPatientControls; //kt //codex 11/16/26
    if DoNotChangeEncWindow then begin //kt //codex 11/16/26
      lblPtLocation.Caption := PriorLocation; //kt //codex 11/16/26
      lblPtProvider.Caption := PriorProvider; //kt //codex 11/16/26
      pnlVisit.Caption := PriorVisitCaption; //kt //codex 11/16/26
    end; //kt //codex 11/16/26
    FPatientControlsCleared := False; //kt //codex 11/16/26
    InitializePatientControls; //kt //codex 11/16/26
    btnCombatVet.Caption := 'CV '+ CombatVet.ExpirationDate;
    btnCombatVet.Visible := Patient.CombatVet.IsEligible;
    Visible := True;
    Application.ProcessMessages;
    if AtFPGLoc then begin  //kt 10/15 remove status from display when at FPG site.
      lblPtName.Caption := Name + NickName;     //tmg added nickname 8/29/22
    end else begin
      lblPtName.Caption := Name + NickName + Status; //CQ #17491: Allow for the display of the patient status indicator in header bar.              //tmg added nickname 8/29/22
    end;
    //agp //kt prior --> lblPtSSN.Caption := SSN;
    //agp WV BEGIN CHANGE  //kt
    if hidePtSSN = true then lblPtSSN.Caption := '**HIDDEN**'
    else lblPtSSN.Caption := SSN;
    //agp WV END CHANGE  //kt

    //WV Change to patient age
    //WV age includes months for minors  ->    lblPtAge.Caption := FormatFMDateTime('mmm dd,yyyy', DOB) + ' (' + GetPatientBriefAge(Patient.DFN) + ')';
    lblPtAge.Caption := FormatFMDateTime('mmm dd,yyyy', DOB) + ' (' + IntToStr(Age) + ')';
    //WV End Change to patient age
    //kt //codex original --> pnlPatient.Caption := lblPtName.Caption + ' ' + lblPtSSN.Caption + ' ' + lblPtAge.Caption;
    pnlPatient.Caption := '';  //kt //codex 8/24/26
    if Length(CWAD) > 0
      then lblPtPostings.Caption := 'Postings'
      else lblPtPostings.Caption := 'No Postings';
    lblPtCWAD.Caption := CWAD;
    pnlPostings.Caption := lblPtPostings.Caption + ' ' + lblPtCWAD.Caption;
    if (Length(PrimaryTeam) > 0) or (Length(PrimaryProvider) > 0) then begin
      lblPtCare.Caption := PrimaryTeam + ' / ' + MixedCase(PrimaryProvider);
      if Length(Associate)>0 then lblPtCare.Caption :=  lblPtCare.Caption + ' / ' + MixedCase(Associate);
    end;
    if Length(Attending) > 0 then lblPtAttending.Caption := '(Inpatient) Attending:  ' + MixedCase(Attending);
    pnlPrimaryCare.Caption := lblPtCare.Caption + ' ' + lblPtAttending.Caption;
      pnlPrimaryCare.Caption := 'TEST HERE';
    if Length(InProvider) > 0  then lblPtAttending.Caption := lblPtAttending.Caption + ' - (Inpatient) Provider: ' + MixedCase(InProvider);
    if Length(MHTC) > 0 then lblPtMHTC.Caption := 'MH Treatment Coordinator: ' + MixedCase(MHTC);
    if (Length(MHTC) = 0) and (Inpatient = True) and (SpecialtySvc = 'P') then
      lblPtMHTC.Caption := 'MH Treatment Coordinator Unassigned';
    pnlPrimaryCare.Caption := lblPtCare.Caption + ' ' + lblPtAttending.Caption + ' ' + lblPtMHTC.Caption;
    SetUpCIRN;
    DisplayEncounterText;
    SetShareNode(DFN, Handle);
    with Patient do
      NotifyOtherApps(NAE_NEWPT, SSN + U + FloatToStr(DOB) + U + Name);
    SelectMsg := '';
    if MeansTestRequired(Patient.DFN, AMsg) then SelectMsg := AMsg;
    if HasLegacyData(Patient.DFN, AMsg)     then SelectMsg := SelectMsg + CRLF + AMsg;

    HasActiveFlg(FlagList, HasFlag, Patient.DFN);
    if HasFlag then begin
      pnlFlag.Enabled := True;
      lblFlag.Font.Color := Get508CompliantColor(clMaroon);
      lblFlag.Enabled := True;
      if (not FReFreshing) and (TriggerPRFPopUp(Patient.DFN)) then
        ShowFlags;
    end else begin
      pnlFlag.Enabled := False;
      lblFlag.Font.Color := clBtnFace;
      lblFlag.Enabled := False;
    end;
    FPrevPtID := patient.DFN;
    frmCover.UpdateVAAButton; //VAA CQ7525  (moved here in v26.30 (RV))
    ProcessPatientChangeEventHook;
    //kt //codex original --> if Assigned(frmTopics) then frmTopics.RefreshTopicList;  //kt //codex 9/14/26
    if Length(SelectMsg) > 0 then ShowPatientSelectMessages(SelectMsg);
    LoadMostRecentPhotoIDThumbNail(Patient.DFN,PatientImage.Picture.Bitmap);  //kt  4/15/14
    pnlPatient.Color := DueColorCode;  //kt 10/23/14
    pnlPatient.Font.Color := DueColorCode;  //kt 10/23/14
  end;
end;

procedure TfrmFrame.mnuFileNextClick(Sender: TObject);
var
  SaveDFN, NewDFN: string; // *DFN*
  //kt NextIndex: Integer;
  NextPage : TPageID; //kt
  Reason: string;
  CCOWResponse: UserResponse;
  AccessStatus: integer;
  SavedLocation: Integer; //kt //codex 11/16/26
  SavedProvider: Int64; //kt //codex 11/16/26
  SavedDateTime: TFMDateTime; //kt //codex 11/16/26
  SavedLocationName, SavedLocationText: string; //kt //codex 11/16/26
  SavedVisitCategory: Char; //kt //codex 11/16/26
  SavedInpatient, SavedStandAlone: Boolean; //kt //codex 11/16/26
  BrokerResults: TStringList; //kt //codex 11/27/26

  procedure RestorePriorEncounter;
  //kt //codex added entire procedure 11/16/26
  begin
    Encounter.Inpatient := SavedInpatient;
    Encounter.EncounterSwitch(SavedLocation, SavedLocationName, SavedLocationText, SavedDateTime, SavedVisitCategory);
    Encounter.Provider := SavedProvider;
    Encounter.StandAlone := SavedStandAlone;
  end;

  procedure UpdatePatientInfoForAlert;
  begin
    if Patient.Inpatient then begin
      Encounter.Inpatient := True;
      Encounter.Location := Patient.Location;
      Encounter.DateTime := Patient.AdmitTime;
      Encounter.VisitCategory := 'H';
    end;
    if User.IsProvider then Encounter.Provider := User.DUZ;  //TMG commented out for code below  11/1/18  Added back 7/7/23
    //Reverting back    7/7/23 Encounter.Provider := strtoint(sCallV('TMG CPRS GET CURRENT PROVIDER',[Patient.DFN,inttostr(User.DUZ)]));
    FPrevInPatient := Patient.Inpatient; //kt //codex 11/16/26
    ShowEverything; //kt //codex 11/16/26
    SetupPatient(FlaggedPTList);
    if (FlaggedPTList.IndexOf(Patient.DFN) < 0) then
      FlaggedPTList.Add(Patient.DFN);
  end;

begin
  DoNotChangeEncWindow := False;
  OrderPrintForm := False;
  mnuFile.Tag := 0;
  SaveDFN := Patient.DFN;
  SavedLocation := Encounter.Location; //kt //codex 11/16/26
  SavedProvider := Encounter.Provider; //kt //codex 11/16/26
  SavedDateTime := Encounter.DateTime; //kt //codex 11/16/26
  SavedLocationName := Encounter.LocationName; //kt //codex 11/16/26
  SavedLocationText := Encounter.LocationText; //kt //codex 11/16/26
  SavedVisitCategory := Encounter.VisitCategory; //kt //codex 11/16/26
  SavedInpatient := Encounter.Inpatient; //kt //codex 11/16/26
  SavedStandAlone := Encounter.StandAlone; //kt //codex 11/16/26
  Notifications.Next;
  if Notifications.Active then begin
    NewDFN := Notifications.DFN;
    //Patient.DFN := Notifications.DFN;
    //if SaveDFN <> Patient.DFN then
    if SaveDFN <> NewDFN then begin
      // newdfn does not have new patient.co information for CCOW call
      if ((Sender = mnuFileOpen) or (AllowContextChangeAll(Reason)))
          and AllowAccessToSensitivePatient(NewDFN, AccessStatus) then
      begin
        RemindersStarted := FALSE;
        //kt //codex original --> if bTimerOn then begin //kt //codex 11/10/26
        //kt //codex original -->   btnTimerResetClick(nil); //kt //codex 11/10/26
        //kt //codex original --> end; //kt //codex 11/10/26
        //kt //codex original --> PreparePatientChange(NewDFN); //kt //codex 11/16/26
        if SaveDFN = '' then begin //kt //codex 12/14/26 -- begin mod --
          HideEverything('Opening patient...', False);
        end else begin
          PreparePatientChange(NewDFN);
        end; //kt //codex 12/14/26 -- end mod --
        Patient.DFN := NewDFN;
        Encounter.Clear;
        Changes.Clear;
        if Assigned(FlagList) then begin
          FlagList.Clear;
          HasFlag := False;
          HasActiveFlg(FlagList, HasFlag, NewDFN);
        end;
        if FCCOWInstalled and (ctxContextor.State = csParticipating) then begin
          if (AllowCCOWContextChange(CCOWResponse, Patient.DFN)) then
            UpdatePatientInfoForAlert
          else begin
            case CCOWResponse of
              urCancel: begin
                //kt //codex original --> Patient.DFN := SaveDFN;
                if SaveDFN <> '' then begin //kt //codex 11/16/26
                  Patient.DFN := SaveDFN; //kt //codex 11/16/26
                  RestorePriorEncounter; //kt //codex 11/16/26
                  FPrevInPatient := Patient.Inpatient; //kt //codex 11/16/26
                  ShowEverything; //kt //codex 11/16/26
                  SetupPatient; //kt //codex 11/16/26
                  SelectChartTab(tpsLeft, CT_COVER); //kt //codex 11/16/26
                  FinishPatientTransition; //kt //codex 11/16/26
                end else begin //kt //codex 11/16/26
                  //kt //codex original --> HideEverything; CleanupPatientControls; Patient.Clear; Encounter.Clear; FPrevInPatient := False;
                  ClearPatientContext; //kt //codex 11/16/26
                end; //kt //codex 11/16/26
                Notifications.Prior;
                Exit;
              end;
              urBreak: begin
                // do not revert to old DFN if context was manually broken by user - v26 (RV)
                //kt //codex original --> if (ctxContextor.State = csParticipating) then Patient.DFN := SaveDFN;
                //kt //codex original --> UpdatePatientInfoForAlert;
                if ctxContextor.State = csParticipating then begin //kt //codex 11/16/26
                  if SaveDFN <> '' then begin //kt //codex 11/16/26
                    Patient.DFN := SaveDFN; //kt //codex 11/16/26
                    RestorePriorEncounter; //kt //codex 11/16/26
                    FPrevInPatient := Patient.Inpatient; //kt //codex 11/16/26
                    ShowEverything; //kt //codex 11/16/26
                    SetupPatient; //kt //codex 11/16/26
                    SelectChartTab(tpsLeft, CT_COVER); //kt //codex 11/16/26
                    FinishPatientTransition; //kt //codex 11/16/26
                  end else begin //kt //codex 11/16/26
                    //kt //codex original --> HideEverything; CleanupPatientControls; Patient.Clear; Encounter.Clear; FPrevInPatient := False;
                    ClearPatientContext; //kt //codex 11/16/26
                  end; //kt //codex 11/16/26
                  Notifications.Prior; //kt //codex 11/16/26
                  Exit; //kt //codex 11/16/26
                end else begin //kt //codex 11/16/26
                  UpdatePatientInfoForAlert; //kt //codex 11/16/26
                end; //kt //codex 11/16/26
              end;
              else
                UpdatePatientInfoForAlert;
            end; //case
          end;
        end else
          UpdatePatientInfoForAlert
      end else begin
        if AccessStatus in [DGSR_ASK, DGSR_DENY] then begin
          Notifications.Clear;
          // hide the 'next notification' button
          FNextButtonActive := False;
          FNextButton.Free;
          FNextButton := nil;
          mnuFileNext.Enabled := False;
          mnuFileNotifRemove.Enabled := False;
          Patient.DFN := '';
          mnuFileOpenClick(mnuFileNext);
          exit;
        end else if SaveDFN <> '' then begin
          Patient.DFN := SaveDFN;
          Notifications.Prior;
          Exit;
        end else begin
          Notifications.Clear;
(*          // hide the 'next notification' button
          FNextButtonActive := False;
          FNextButton.Free;
          FNextButton := nil;
          mnuFileNext.Enabled := False;
          mnuFileNotifRemove.Enabled := False;*)
          Patient.DFN := '';
          mnuFileOpenClick(mnuFileNext);
          exit;
        end;
      end;
    end;
    stsArea.Panels.Items[1].Text := Notifications.Text;
    FChangeSource := CC_NOTIFICATION;
    NextPage := CT_COVER;

    //kt-tabs mod
    //TabPage(tpsLeft).TabIndex := CT_NOPAGE;
    //tabPagesChange(tpsLeft);
    SelectChartTab(tpsLeft, CT_NOPAGE);
    SelectChartTab(tpsRight, CT_NOPAGE);

    mnuFileNotifRemove.Enabled := Notifications.Followup in [NF_FLAGGED_ORDERS,
                                                             NF_ORDER_REQUIRES_ELEC_SIGNATURE,
                                                             NF_MEDICATIONS_EXPIRING_INPT,
                                                             NF_MEDICATIONS_EXPIRING_OUTPT,
                                                             NF_UNVERIFIED_MEDICATION_ORDER,
                                                             NF_UNVERIFIED_ORDER,
                                                             NF_FLAGGED_OI_EXP_INPT,
                                                             NF_FLAGGED_OI_EXP_OUTPT];
    case Notifications.FollowUp of
      NF_LAB_RESULTS                   : NextPage := CT_LABS;
      NF_FLAGGED_ORDERS                : NextPage := CT_ORDERS;
      NF_ORDER_REQUIRES_ELEC_SIGNATURE : NextPage := CT_ORDERS;
      NF_ABNORMAL_LAB_RESULTS          : NextPage := CT_LABS;
      //kt //codex original --> NF_IMAGING_RESULTS               : NextPage := CT_REPORTS;
      NF_IMAGING_RESULTS               : NextPage := CT_IMAGING; //kt //codex 11/19/26
      NF_CONSULT_REQUEST_RESOLUTION    : NextPage := CT_CONSULTS;
      //kt //codex original --> NF_ABNORMAL_IMAGING_RESULTS      : NextPage := CT_REPORTS;
      NF_ABNORMAL_IMAGING_RESULTS      : NextPage := CT_IMAGING; //kt //codex 11/19/26
      NF_IMAGING_REQUEST_CANCEL_HELD   : NextPage := CT_ORDERS;
      NF_NEW_SERVICE_CONSULT_REQUEST   : NextPage := CT_CONSULTS;
      NF_CONSULT_REQUEST_CANCEL_HOLD   : NextPage := CT_CONSULTS;
      NF_SITE_FLAGGED_RESULTS          : NextPage := CT_ORDERS;
      NF_ORDERER_FLAGGED_RESULTS       : NextPage := CT_ORDERS;
      NF_ORDER_REQUIRES_COSIGNATURE    : NextPage := CT_ORDERS;
      NF_LAB_ORDER_CANCELED            : NextPage := CT_ORDERS;
      NF_STAT_RESULTS                  :
        if Piece(Piece(Notifications.AlertData, '|', 2), '@', 2) = 'LRCH' then
          NextPage := CT_LABS
        else if Piece(Piece(Notifications.AlertData, '|', 2), '@', 2) = 'GMRC' then
          NextPage := CT_CONSULTS
        //kt //codex original --> else if Piece(Piece(Notifications.AlertData, '|', 2), '@', 2) = 'RA' then
        else if Piece(Piece(Notifications.AlertData, '|', 2), '@', 2) = 'RA' then begin //kt //codex 11/19/26
          //kt //codex original --> NextPage := CT_REPORTS;
          NextPage := CT_IMAGING; //kt //codex 11/19/26
        end; //kt //codex 11/19/26
      NF_DNR_EXPIRING                  : NextPage := CT_ORDERS;
      NF_MEDICATIONS_EXPIRING_INPT     : NextPage := CT_ORDERS;
      NF_MEDICATIONS_EXPIRING_OUTPT    : NextPage := CT_ORDERS;
      NF_UNVERIFIED_MEDICATION_ORDER   : NextPage := CT_ORDERS;
      NF_NEW_ORDER                     : NextPage := CT_ORDERS;
      //kt //codex original --> NF_IMAGING_RESULTS_AMENDED       : NextPage := CT_REPORTS;
      NF_IMAGING_RESULTS_AMENDED       : NextPage := CT_IMAGING; //kt //codex 11/19/26
      NF_CRITICAL_LAB_RESULTS          : NextPage := CT_LABS;
      NF_UNVERIFIED_ORDER              : NextPage := CT_ORDERS;
      NF_FLAGGED_OI_RESULTS            : NextPage := CT_ORDERS;
      NF_FLAGGED_OI_ORDER              : NextPage := CT_ORDERS;
      NF_DC_ORDER                      : NextPage := CT_ORDERS;
      NF_DEA_AUTO_DC_CS_MED_ORDER      : NextPage := CT_ORDERS;
      NF_DEA_CERT_REVOKED              : NextPage := CT_ORDERS;
      NF_CONSULT_UNSIGNED_NOTE         : NextPage := CT_CONSULTS;
      NF_DCSUMM_UNSIGNED_NOTE          : NextPage := CT_DCSUMM;
      NF_NOTES_UNSIGNED_NOTE           : NextPage := CT_NOTES;
      NF_MAILBOX                       : NextPage := CT_MAILBOX;
      NF_TASKEVENT                     : NextPage := CT_REPORTS;  //TMG  11/16/22.  Will show TaskEvent editor on top of Reports tab.
      NF_CONSULT_REQUEST_UPDATED       : NextPage := CT_CONSULTS;
      NF_FLAGGED_OI_EXP_INPT           : NextPage := CT_ORDERS;
      NF_FLAGGED_OI_EXP_OUTPT          : NextPage := CT_ORDERS;
      NF_CONSULT_PROC_INTERPRETATION   : NextPage := CT_CONSULTS;
      NF_IMAGING_REQUEST_CHANGED       :
          begin
             //kt //codex original --> ReportBox(GetNotificationFollowUpText(Patient.DFN, Notifications.FollowUp, Notifications.AlertData), Pieces(Piece(Notifications.RecordID, U, 1), ':', 2, 3), True);
             BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
             try
               GetNotificationFollowUpText(Patient.DFN, Notifications.FollowUp, Notifications.AlertData, BrokerResults);
               ReportBox(BrokerResults, Pieces(Piece(Notifications.RecordID, U, 1), ':', 2, 3), True);
             finally
               BrokerResults.Free;
             end; //kt //codex 11/27/26 -- end mod --
             Notifications.Delete;
          end;
      NF_LAB_THRESHOLD_EXCEEDED        : NextPage := CT_LABS;
      NF_MAMMOGRAM_RESULTS             : NextPage := CT_REPORTS;
      NF_PAP_SMEAR_RESULTS             : NextPage := CT_REPORTS;
      NF_ANATOMIC_PATHOLOGY_RESULTS    : NextPage := CT_REPORTS;
      NF_SURGERY_UNSIGNED_NOTE         : if TabExists(CT_SURGERY) then NextPage := CT_SURGERY
                                         else InfoBox(TX_NO_SURG_NOTIF, TC_NO_SURG_NOTIF, MB_OK);
      //eRx  9/4/12      begin
      NF_ERX_REFILL_NEEDED             : begin
                                           NextPage := CT_MEDS;
                                           CallERx(ERX_ACTION_ALERT);
                                           Notifications.Delete;
                                         end;
      NF_ERX_INCOMPLETE_ORDER          : begin
                                           NextPage := CT_MEDS;
                                           CallERx(ERX_ACTION_ORDER);
                                           Notifications.Delete;
                                         end;
      //eRx  9/4/12      end
      else InfoBox(TX_UNK_NOTIF, TC_UNK_NOTIF, MB_OK);
    end;  //case
    SelectChartTab(tpsLeft, NextPage);
    FinishPatientTransition; //kt //codex 11/16/26
  end else mnuFileOpenClick(mnuFileNext);
end;

procedure TfrmFrame.SetBADxList;
var
  i: smallint;
begin
  if not Assigned(UBAGlobals.tempDxList) then begin
    UBAGlobals.tempDxList := TList.Create;
    UBAGlobals.tempDxList.Count := 0;
    //kt //codex 9/9/26 original --> Application.ProcessMessages;
  end else begin
    //Kill the old Dx list
    for i := 0 to pred(UBAGlobals.tempDxList.Count) do
      TObject(UBAGlobals.tempDxList[i]).Free;

    UBAGlobals.tempDxList.Clear;
    //kt //codex 9/9/26 original --> Application.ProcessMessages;

    //Create new Dx list for newly selected patient
    if not Assigned(UBAGlobals.tempDxList) then begin
      UBAGlobals.tempDxList := TList.Create;
      UBAGlobals.tempDxList.Count := 0;
      //kt //codex 9/9/26 original --> Application.ProcessMessages;
    end;
  end;
end;

procedure TfrmFrame.mnuFileOpenClick(Sender: TObject);
{ select a new patient & update the header displays (patient id, encounter, postings) }
var
  SaveDFN, Reason: string;
  //NextTab: Integer;     // moved up for visibility - v23.4  rV
  ok, OldRemindersStarted, PtSelCancelled, OkToStartTimer: boolean;
  //i: smallint;
  CCOWResponse: UserResponse;
  InitialTime:string;
  StartTimerOrigSetting : integer;
begin
  if frmNotes.NonModalEncounterDialogActive() then exit; //kt 5/23/23  
  pnlPatient.Enabled := false;
  if (Sender = mnuFileOpen) or (FRefreshing) then PTSwitchRefresh := True
  else PTSwitchRefresh := False;  //part of a change to CQ #11529
  PtSelCancelled := FALSE;
  if not FRefreshing then mnuFile.Tag := 0 else mnuFile.Tag := 1;
  //kt //codex original --> DetermineNextTab(tpsLeft);  //kt-mod
  if not FOpeningDirectPatient then begin //kt //codex 11/16/26
    DetermineNextTab(tpsLeft); //kt //codex 11/16/26
  end; //kt //codex 11/16/26

(*  if (FRefreshing or User.UseLastTab) and (not FFirstLoad) then
    NextTab := TabToPageID(tabPage.TabIndex)
  else
    NextTab := User.InitialTab;
  if NextTab = CT_NOPAGE then NextTab := User.InitialTab;
  if User.IsReportsOnly then // Reports Only tab.
    NextTab := 0; // Only one tab should exist by this point in "REPORTS ONLY" mode.
  if not TabExists(NextTab) then NextTab := CT_COVER;
  if NextTab = CT_NOPAGE then NextTab := User.InitialTab;
  if NextTab = CT_ORDERS then
    if frmOrders <> nil then with frmOrders do
    begin
      if (lstSheets.ItemIndex > -1 ) and (TheCurrentView <> nil) and (theCurrentView.EventDelay.PtEventIFN>0) then
        PtEvtCompleted(TheCurrentView.EventDelay.PtEventIFN, TheCurrentView.EventDelay.EventName);
    end;*)
  //if Sender <> mnuFileNext then        //CQ 16273 & 16419 - Missing Review/Sign Changes dialog when clicking 'Next' button.
  if not AllowContextChangeAll(Reason) then begin
    pnlPatient.Enabled := True;
    Exit;
  end;
  // update status text here
  stsArea.Panels.Items[1].Text := '';
  if (not User.IsReportsOnly) then begin
    if not FRefreshing then begin
      Notifications.Next;   // avoid prompt if no more alerts selected to process  {v14a RV}
      if Notifications.Active then begin
        if (InfoBox(TX_NOTIF_STOP, TC_NOTIF_STOP, MB_YESNO) = ID_NO) then begin
          Notifications.Prior;
          pnlPatient.Enabled := True;
          Exit;
        end;
      end;
      if Notifications.Active then Notifications.Prior;
    end;
  end;

  if FNoPatientSelected then
    SaveDFN := ''
  else
    SaveDFN := Patient.DFN;

  //kt //codex original --> if bTimerOn then btnTimerResetClick(nil);    //10/29/20

  OldRemindersStarted := RemindersStarted;
  RemindersStarted := FALSE;
  try
    if FRefreshing then begin
      //kt //codex original --> UpdatePtInfoOnRefresh;
      if FOpeningDirectPatient then begin //kt //codex 11/16/26
        FPrevInPatient := Patient.Inpatient; //kt //codex 11/16/26
        DisplayEncounterText; //kt //codex 11/16/26
      end else begin //kt //codex 11/16/26
        UpdatePtInfoOnRefresh; //kt //codex 11/16/26
      end; //kt //codex 11/16/26
      ShowEverything; //kt //codex 11/10/26
      ok := TRUE;
    end else begin
      ok := FALSE;
      if (not User.IsReportsOnly) then begin
        if FCCOWInstalled and (ctxContextor.State = csParticipating) then begin
          UpdateCCOWContext;
          if not FCCOWError then begin
            FCCOWIconName := 'BMP_CCOW_LINKED';
            pnlCCOW.Hint := TX_CCOW_LINKED;
            imgCCOW.Picture.Bitmap.LoadFromResourceName(hInstance, FCCOWIconName);
          end;
        end else begin
          FCCOWIconName := 'BMP_CCOW_BROKEN';
          pnlCCOW.Hint := TX_CCOW_BROKEN;
          imgCCOW.Picture.BitMap.LoadFromResourceName(hInstance, FCCOWIconName);
        end;
        //kt //codex original --> if (Patient.DFN = '') or (Sender = mnuFileOpen) or (Sender = mnuFileNext) or (Sender = mnuViewDemo) then
        if (Patient.DFN = '') or (Sender = mnuFileOpen) or (Sender = mnuFileNext) or (Sender = mnuViewDemo) then begin //kt //codex 11/10/26
          DebugMsg('In fFrame, starting PatientSelection()');
          SelectPatient(SHOW_NOTIFICATIONS, Font.Size, PtSelCancelled);
        end; //kt //codex 11/10/26
        //kt original --> if PtSelCancelled then exit;
        if PtSelCancelled then begin
          //This was causing CPRS to crash. Commented out for the time being. -> If (Patient.DFN <> '') then NotifyContextChangeCancelledAll;  //kt added
         // begin
            pnlPatient.Enabled := True;
            exit;
        end;
        //kt //codex original --> ShowEverything;
        //HideEverything('Retrieving information - please wait....');  //v27 (pending) RV
        //kt //codex original --> DisplayEncounterText;
        //kt //codex original --> FPrevInPatient := Patient.Inpatient;
        if Notifications.Active then begin
          // display 'next notification' button
          SetUpNextButton;
          FNextButtonActive := True;
          mnuFileNext.Enabled := True;
          mnuFileNextClick(mnuFileOpen);
        end else begin
          ShowEverything; //kt //codex 12/14/26
          DisplayEncounterText; //kt //codex 12/14/26
          FPrevInPatient := Patient.Inpatient; //kt //codex 12/14/26
          // hide the 'next notification' button
          FNextButtonActive := False;
          FNextButton.Free;
          FNextButton := nil;
          mnuFileNext.Enabled := False;
          mnuFileNotifRemove.Enabled := False;
          if Patient.DFN <> SaveDFN then
            ok := TRUE;
        end
      end else begin
        Notifications.Clear;
        SelectPatient(False, Font.Size, PtSelCancelled); // Call Pt. Sel. w/o notifications.
        if PtSelCancelled then exit;
        ShowEverything;
        DisplayEncounterText;
        FPrevInPatient := Patient.Inpatient;
        ok := TRUE;
      end;
    end;
    //kt //codex original --> if ok and (PageIDToTabIndex(tpsLeft, CT_NOTES) >= 0) and
    //kt //codex original -->   ((FOpeningDirectPatient and FDirectOpenToNotes) or
    //kt //codex original -->    (fSearchResults.TMGSearchResultsLastSelectedTIUIEN <> '')) then begin
    if ok and (PageIDToTabIndex(tpsLeft, CT_NOTES) >= 0) and //kt //codex 11/16/26
       (fSearchResults.TMGSearchResultsLastSelectedTIUIEN <> '') then begin //kt //codex 11/16/26
      NextTabs[tpsLeft] := CT_NOTES; //kt //codex 11/16/26
    end; //kt //codex 11/16/26
    if ok then begin
      if FCCOWInstalled and (ctxContextor.State = csParticipating) and (not FRefreshing) then begin
        if (AllowCCOWContextChange(CCOWResponse, Patient.DFN)) then begin
          SetupPatient;
          SelectChartTab(tpsLeft, NextTabs[tpsLeft]);
        end else begin
          case CCOWResponse of
            urCancel: UpdateCCOWContext;
            urBreak: begin
                       // do not revert to old DFN if context was manually broken by user - v26 (RV)
                       if (ctxContextor.State = csParticipating) then Patient.DFN := SaveDFN;
                       SetupPatient;
                       SelectChartTab(tpsLeft, NextTabs[tpsLeft]);
                     end;
            else     begin
                       SetupPatient;
                       SelectChartTab(tpsLeft, NextTabs[tpsLeft]);
                     end;
          end; //case
        end;
      end else begin
        SetupPatient;
        SelectChartTab(tpsLeft, NextTabs[tpsLeft]);
      end;
    end;
    //kt //codex original --> if FOpeningDirectPatient and FDirectOpenToNotes then begin
    //kt //codex original -->   SelectChartTab(tpsLeft, CT_NOTES);
    //kt //codex original --> end;
    if fSearchResults.TMGSearchResultsLastSelectedTIUIEN <> '' then begin //kt //codex 11/16/26
      //kt //codex original --> SelectChartTab(tpsLeft, CT_NOTES);
      if TabPageID(tpsLeft) <> CT_NOTES then begin //kt //codex 11/16/26
        SelectChartTab(tpsLeft, CT_NOTES); //kt //codex 11/16/26
      end; //kt //codex 11/16/26
      Application.ProcessMessages; //kt //codex 11/16/26
      frmNotes.ChangeToNote(fSearchResults.TMGSearchResultsLastSelectedTIUIEN); //kt //codex 11/16/26
    end; //kt //codex 11/16/26
    FinishPatientTransition; //kt //codex 11/16/26
  finally
    if (not FRefreshing) and (Patient.DFN = SaveDFN) then
      RemindersStarted := OldRemindersStarted;
    FFirstLoad := False;
  end;
 {Begin BillingAware}
  if  BILLING_AWARE then frmFrame.SetBADxList; //end IsBillingAware
 {End BillingAware}
 //ShowEverything;  //v27 (pending) RV
 if not FRefreshing then begin
    DoNotChangeEncWindow := false;
    OrderPrintForm := false;
    uCore.TempEncounterLoc := 0;
    uCore.TempEncounterLocName := '';
 end;
 pnlPatient.Enabled := True;
 //frmCover.UpdateVAAButton; //VAA CQ7525   CQ#7933 - moved to SetupPatient, before event hook execution (RV)

 //kt  BEGIN MOD 11/1/13 ---------------------------------------------------------
 if assigned(frmPatientPhotoID) then begin    //TMG added 6/7/22
    frmPatientPhotoID.hide;
    frmPatientPhotoID.WebBrowser.Navigate(string(frmImages.NullImageName));  //Make sure previous image isn't shown  6/7/22
    Application.Processmessages;
  end;
 frmOrders.TMGLoadColors;   //12/14/17
 frmImages.HandlePatientChanged();  //11/29/20
 if not bTimerOn then begin //kt //codex 11/16/26
 OkToStartTimer := CheckForOpenEvent('',0);   //TMG  11/2/20
 InitialTime := sCallV('TMG CPRS GET CURRENT PAT TIME',[Patient.DFN]);
 if InitialTime<>'0' then pnlTimer.Caption := InitialTime+':00';
 if uTMGOptions.ReadBool('CPRS TIMER PROMPT',False)=True then begin    //TMG  11/2/20
   //StartTimer is 1 for "Turn On", 0 for "unset" which prompts, and -1 for "Don't Turn On"
   StartTimerOrigSetting := StartTimer;
   if StartTimer=1 then begin
     if OkToStartTimer then btnTimerClick(nil);
   end else if StartTimer=0 then begin
     //kt //codex original --> if ConfirmTimerStart(StartTimer)=True then btnTimerClick(nil);
     if OkToStartTimer then begin //kt //codex 11/16/26
       if ConfirmTimerStart(StartTimer)=True then begin //kt //codex 11/16/26
         btnTimerClick(nil); //kt //codex 11/16/26
       end; //kt //codex 11/16/26
     end; //kt //codex 11/16/26
   end else begin
     //Do nothing here for now
   end;
   if StartTimerOrigSetting<>StartTimer then begin   //Timer setting was changed. Change Reset option
     mnuResetTimerSetting.visible:=(StartTimer<>0);
     if StartTimer=-1 then
        mnuResetTimerSetting.caption := 'Reset Chart Timer Prompt.'
     else
        mnuResetTimerSetting.caption := 'Reset Chart Timer Prompt.';
     mnuResetTimerPrompt.Visible := mnuResetTimerSetting.visible;

   end;
   {if messagedlg('Would you like to start the chart timer?',mtConfirmation,[mbYes,mbNo],0)=mrYes then begin    //TMG  11/2/20
     btnTimerClick(nil);       //TMG  11/2/20
   end;}
 end;
 end; //kt //codex 11/16/26
 //kt //codex original --> if fSearchResults.TMGSearchResultsLastSelectedTIUIEN <> '' then begin
 //kt //codex original --> //SwitchToPage(tpsLeft, frmNotes); //kt-tabs mod
 //kt //codex original --> SelectChartTab(tpsLeft, CT_NOTES);
 //kt //codex original --> Application.ProcessMessages;
 //kt //codex original --> frmNotes.ChangeToNote(fSearchResults.TMGSearchResultsLastSelectedTIUIEN);
 //kt //codex original --> end;
 //kt  END MOD 11/1/13 -----------------------------------------------------------
end;

procedure TfrmFrame.DetermineNextTab(ASide: TTabPageSide);  //kt-tabs 11/26/22
begin
  if (FRefreshing or User.UseLastTab) and (not FFirstLoad) then begin
    //kt //codex original --> if (FTabPages[ASide].TabIndex < 0) then begin
    if (FTabPages[ASide].TabIndex < 0) or //kt //codex 11/17/26
       (TabIndexToPageID(ASide, FTabPages[ASide].TabIndex) = CT_DASHBOARD) then begin //kt //codex 11/17/26
      NextTabs[ASide] := LastTabPageID[ASide];
    end else begin
      NextTabs[ASide] := TabIndexToPageID(ASide, FTabPages[ASide].TabIndex);
    end;
  end else begin
    NextTabs[ASide] := User.InitialTab;
  end;
  //kt //codex original --> if NextTabs[ASide] = CT_NOPAGE then NextTabs[ASide] := User.InitialTab;
  if (NextTabs[ASide] = CT_NOPAGE) or (NextTabs[ASide] = CT_UNKNOWN) then begin //kt //codex 11/17/26
    NextTabs[ASide] := User.InitialTab; //kt //codex 11/17/26
  end; //kt //codex 11/17/26
  if User.IsReportsOnly then // Reports Only tab.
    NextTabs[ASide] := CT_REPORTS; // Only one tab should exist by this point in "REPORTS ONLY" mode.
  if not TabExists(NextTabs[ASide]) then NextTabs[ASide] := CT_COVER;
  if NextTabs[ASide] = CT_NOPAGE then NextTabs[ASide] := User.InitialTab;
  if NextTabs[ASide] = CT_ORDERS then begin
    if frmOrders <> nil then with frmOrders do begin
      if (lstSheets.ItemIndex > -1 ) and (TheCurrentView <> nil) and (theCurrentView.EventDelay.PtEventIFN>0) then begin
        PtEvtCompleted(TheCurrentView.EventDelay.PtEventIFN, TheCurrentView.EventDelay.EventName);
      end;
    end;
  end;
end;


procedure TfrmFrame.mnuFileEncounterClick(Sender: TObject);
{ displays encounter window and updates encounter display in case encounter was updated }
begin
  //UpdateEncounter(NPF_ALL); {*KCM*}
  UpdateEncounter(NPF_SUPPRESS); //TMG 6/6/22 changed since the PC has already been pulled
  DisplayEncounterText;
end;

procedure TfrmFrame.mnuFileReviewClick(Sender: TObject);
{ displays the Review Changes window (which resets the Encounter object) }
var
  EventChanges: boolean;
  NameNeedLook: string;
  ASide: TTabPageSide; //kt
begin
  FReviewClick := True;
  mnuFile.Tag := 1;
  EventChanges := False;
  NameNeedLook := '';
  //UpdatePtInfoOnRefresh;
  if Changes.Count > 0 then begin
    if (frmOrders <> nil) and (frmOrders.TheCurrentView <> nil) and ( frmOrders.TheCurrentView.EventDelay.EventIFN>0) then begin
      EventChanges := True;
      NameNeedLook := frmOrders.TheCurrentView.ViewName;
      frmOrders.PtEvtCompleted(frmOrders.TheCurrentView.EventDelay.PtEventIFN, frmOrders.TheCurrentView.EventDelay.EventName);
    end;
    ReviewChanges(TimedOut, EventChanges);
    for ASide := tpsLeft to tpsRight do begin
      //kt if TabIndexToPageID(tabPage.TabIndex)= CT_MEDS then begin
      if TabPageID(ASide) = CT_MEDS then begin  //kt
        frmOrders.InitOrderSheets2(NameNeedLook);
      end;
    end;
  end else InfoBox('No new changes to review/sign.', 'Review Changes', MB_OK);
  //CQ #17491: Moved UpdatePtInfoOnRefresh here to allow for the updating of the patient status indicator
  //in the header bar (after the Review Changes dialog closes) if the patient becomes admitted/discharged.
  UpdatePtInfoOnRefresh;
  FOrderPrintForm := false;
  FReviewClick := false;
end;

procedure TfrmFrame.mnuFileExitClick(Sender: TObject);
{ see the CloseQuery event }
var
  i: smallint;
begin
  try
    if BILLING_AWARE then begin
      if Assigned(tempDxList) then begin
         for i := 0 to pred(UBAGlobals.tempDxList.Count) do begin
            TObject(UBAGlobals.tempDxList[i]).Free;
         end;
      end;
      UBAGlobals.tempDxList.Clear;
      Application.ProcessMessages;
    end; //end IsBillingAware
  except
    on EAccessViolation do begin
      {$ifdef debug}ShowMsg('Access Violation in procedure TfrmFrame.mnuFileExitClick()');{$endif}
      raise;
    end;
    on E: Exception do begin
      {$ifdef debug}ShowMsg('Unhandled exception in procedure TfrmFrame.mnuFileExitClick()');{$endif}
      raise;
    end;
  end;
  Close;
end;

{ View Menu Events ------------------------------------------------------------------------- }

procedure TfrmFrame.mnuViewPostingsClick(Sender: TObject);
begin
end;

{ Tool Menu Events ------------------------------------------------------------------------- }


function TfrmFrame.ExpandCommand(x: string): string;
{ look for 'macros' on the command line and expand them using current context }

  procedure Substitute(const Key, Data: string);
  var
    Stop, Start: Integer;
  begin
    Stop  := Pos(Key, x) - 1;
    Start := Stop + Length(Key) + 1;
    x := Copy(x, 1, Stop) + Data + Copy(x, Start, Length(x));
  end;

begin
  if Pos('%MREF', x) > 0 then Substitute('%MREF', '^TMP(''ORWCHART'',' + MScalar('$J') + ',''' + DottedIPStr + ''',' + IntToHex(Handle, 8) + ')');
  if Pos('%SRV',  x) > 0 then Substitute('%SRV',  RPCBrokerV.Server);
  if Pos('%PORT', x) > 0 then Substitute('%PORT', IntToStr(RPCBrokerV.ListenerPort));
  if Pos('%DFN',  x) > 0 then Substitute('%DFN',  Patient.DFN);  //*DFN*
  if Pos('%DUZ',  x) > 0 then Substitute('%DUZ',  IntToStr(User.DUZ));
  Result := x;
end;

procedure TfrmFrame.ToolClick(Sender: TObject);
{ executes the program associated with an item on the Tools menu, the command line is stored
  in the item's hint property }
const
  TXT_ECS_NOTFOUND = 'The ECS application is not found at the default directory,' + #13 + 'would you like manually search it?';
  TC_ECS_NOTFOUND = 'Application Not Found';
var
  x, AFile, Param, MenuCommand, ECSAppend, CapNm, curPath : string;
  IsECSInterface: boolean;

  function TakeOutAmps(AString: string): string;
  var
    S1,S2: string;
  begin
    if Pos('&',AString)=0 then begin
      Result := AString;
      Exit;
    end;
    S1 := Piece(AString,'&',1);
    S2 := Piece(AString,'&',2);
    Result := S1 + S2;
  end;

  function ExcuteEC(AFile,APara: string): boolean;
  begin
    if (ShellExecute(Handle, 'open', PChar(AFile), PChar(Param), '', SW_NORMAL) > 32 ) then begin
      Result := True
    end else begin
      if InfoBox(TXT_ECS_NOTFOUND, TC_ECS_NOTFOUND, MB_YESNO or MB_ICONERROR) = IDYES then begin
        if OROpenDlg.Execute then begin
          AFile := OROpenDlg.FileName;
          if Pos('ecs gui.exe',lowerCase(AFile))<1 then begin
            ShowMsg('This is not a valid ECS application.');
            Result := True;
          end else begin
            if (ShellExecute(Handle, 'open', PChar(AFile), PChar(Param), '', SW_NORMAL)<32) then begin
              Result := False
            end else Result := True;
          end;
        end else Result := True;
      end else Result := True;
    end;
  end;

  function ExcuteECS(AFile, APara: string; var currPath: string): boolean;
  var
    commandline,RPCHandle: string;
    StartupInfo: TStartupInfo;
    ProcessInfo: TProcessInformation;
  begin
    FillChar(StartupInfo, SizeOf(TStartupInfo), 0);
    with StartupInfo do begin
      cb := SizeOf(TStartupInfo);
      dwFlags := STARTF_USESHOWWINDOW;
      wShowWindow := SW_SHOWNORMAL;
    end;
    commandline := AFile + Param;
    RPCHandle := GetAppHandle(RPCBrokerV);
    commandline := commandline + ' H=' + RPCHandle;
    if CreateProcess(nil, PChar(commandline), nil, nil, False,
                     NORMAL_PRIORITY_CLASS, nil, nil, StartupInfo, ProcessInfo) then begin
        Result := True
    end else begin
      if InfoBox(TXT_ECS_NOTFOUND, TC_ECS_NOTFOUND, MB_YESNO or MB_ICONERROR) = IDYES then begin
        if OROpenDlg.Execute then begin
          AFile := OROpenDlg.FileName;
          if Pos('ecs gui.exe',lowerCase(AFile))<1 then begin
            ShowMsg('This is not a valid ECS application.');
            Result := True;
          end else begin
            SaveUserPath('Event Capture Interface='+AFile, currPath);
            FillChar(StartupInfo, SizeOf(TStartupInfo), 0);
            with StartupInfo do begin
              cb := SizeOf(TStartupInfo);
              dwFlags := STARTF_USESHOWWINDOW;
              wShowWindow := SW_SHOWNORMAL;
            end;
            commandline := AFile + Param;
            RPCHandle := GetAppHandle(RPCBrokerV);
            commandline := commandline + ' H=' + RPCHandle;
            if not CreateProcess(nil, PChar(commandline), nil, nil, False,
                                 NORMAL_PRIORITY_CLASS, nil, nil,StartupInfo,ProcessInfo) then begin
              Result := False
            end else Result := True;
          end;
        end else Result := True;
      end else Result := True;
    end;
  end;

begin
  MenuCommand := '';
  ECSAppend   := '';
  IsECSInterface := False;
  curPath := '';
  CapNm := LowerCase(TMenuItem(Sender).Caption);
  CapNm := TakeOutAmps(CapNm);
  if AnsiCompareText('event capture interface',CapNm)=0 then begin
    IsECSInterface := True;
    if FECSAuthUser then begin
      UpdateECSParameter(ECSAppend)
    end else begin
      ShowMsg('You don''t have permission to use ECS.');
      exit;
    end;
  end;
  MenuCommand := TMenuItem(Sender).Hint + ECSAppend;
  x := ExpandCommand(MenuCommand);
  if CharAt(x, 1) = '"' then begin
    x     := Copy(x, 2, Length(x));
    AFile := Copy(x, 1, Pos('"',x)-1);
    Param := Copy(x, Pos('"',x)+1, Length(x));
  end else begin
    AFile := Piece(x, ' ', 1);
    Param := Copy(x, Length(AFile)+1, Length(x));
  end;
  if IsECSInterface then begin
    if not ExcuteECS(AFile,Param,curPath) then begin
      ExcuteECS(AFile,Param,curPath);
    end;
    if Length(curPath)>0 then begin
      TMenuItem(Sender).Hint := curPath;
    end;
  end else if (Pos('ecs',LowerCase(AFile))>0) and (not IsECSInterface) then begin
    if not ExcuteEC(AFile,Param) then
      ExcuteEC(AFile,Param);
  end else begin
    ShellExecute(Handle, 'open', PChar(AFile), PChar(Param), '', SW_NORMAL);
  end;
end;

{ Help Menu Events ------------------------------------------------------------------------- }

procedure TfrmFrame.mnuHelpBrokerClick(Sender: TObject);
{ used for debugging - shows last n broker calls }
begin
  ShowBroker;
end;

procedure TfrmFrame.mnuHelpListsClick(Sender: TObject);
{ used for debugging - shows internal contents of TORListBox }
begin
  if Screen.ActiveControl is TListBox
    then DebugListItems(TListBox(Screen.ActiveControl))
    else InfoBox('Focus control is not a listbox', 'ListBox Data', MB_OK);
end;

procedure TfrmFrame.mnuHelpSymbolsClick(Sender: TObject);
{ used for debugging - shows current symbol table }
begin
  DebugShowServer;
end;

procedure TfrmFrame.mnuInsertTimeClick(Sender: TObject);
begin
  inherited;
  frmNotes.InsertText(uTMGOptions.ReadString('TMG CPRS TIME INSERT PREFIX','')+pnlTimer.Caption);
end;

procedure TfrmFrame.mnuLabTextClick(Sender: TObject);
begin
  inherited;
  fSMSLabText.OpenSMSLabText;
end;

procedure TfrmFrame.mnuOpenADTClick(Sender: TObject);
//
begin
  inherited;
  OpenADT;
end;

procedure TfrmFrame.mnuHelpAboutClick(Sender: TObject);
{ displays the about screen }
begin
  ShowAbout;
end;

{ Status Bar Methods }

procedure TfrmFrame.UMStatusText(var Message: TMessage);
{ displays status bar text (using the pointer to a text buffer passed in LParam) }
begin
  stsArea.Panels.Items[0].Text := StrPas(PChar(Message.LParam));
  stsArea.Refresh;
end;

{ Toolbar Methods (make panels act like buttons) ------------------------------------------- }

procedure TfrmFrame.pnlPatientMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
{ emulate a button press in the patient identification panel }
begin
  if pnlPatient.BevelOuter = bvLowered then exit;
  pnlPatient.BevelOuter := bvLowered;
  with lblPtName do SetBounds(Left+2, Top+2, Width, Height);
  with lblPtSSN  do SetBounds(Left+2, Top+2, Width, Height);
  with lblPtAge  do SetBounds(Left+2, Top+2, Width, Height);
end;

procedure TfrmFrame.pnlPatientMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
{ emulate the button raising in the patient identification panel & call Patient Inquiry }
begin
  if pnlPatient.BevelOuter = bvRaised then exit;
  pnlPatient.BevelOuter := bvRaised;
  with lblPtName do SetBounds(Left-2, Top-2, Width, Height);
  with lblPtSSN  do SetBounds(Left-2, Top-2, Width, Height);
  with lblPtAge  do SetBounds(Left-2, Top-2, Width, Height);
end;

procedure TfrmFrame.pnlVisitMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
{ emulate a button press in the encounter panel }
begin
  if User.IsReportsOnly then
    exit;
  if pnlVisit.BevelOuter = bvLowered then exit;
  pnlVisit.BevelOuter := bvLowered;
  //with lblStLocation do SetBounds(Left+2, Top+2, Width, Height);
  with lblPtLocation do SetBounds(Left+2, Top+2, Width, Height);
  with lblPtProvider do SetBounds(Left+2, Top+2, Width, Height);
end;

procedure TfrmFrame.pnlVisitMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
{ emulate a button raising in the encounter panel and call Update Provider/Location }
begin
  if User.IsReportsOnly then
    exit;
  if pnlVisit.BevelOuter = bvRaised then exit;
  pnlVisit.BevelOuter := bvRaised;
  //with lblStLocation do SetBounds(Left-2, Top-2, Width, Height);
  with lblPtLocation do SetBounds(Left-2, Top-2, Width, Height);
  with lblPtProvider do SetBounds(Left-2, Top-2, Width, Height);
end;

procedure TfrmFrame.pnlVistaWebClick(Sender: TObject);
begin
  inherited;
  uUseVistaWeb := true;
  pnlVistaWeb.BevelOuter := bvLowered;
  pnlCIRNClick(self);
  uUseVistaWeb := false;
end;

procedure TfrmFrame.pnlVistaWebMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  inherited;
  pnlVistaWeb.BevelOuter := bvLowered;
end;

procedure TfrmFrame.pnlVistaWebMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited;
  pnlVistaWeb.BevelOuter := bvRaised;
end;

procedure TfrmFrame.pnlPrimaryCareMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if pnlPrimaryCare.BevelOuter = bvLowered then exit;
  pnlPrimaryCare.BevelOuter := bvLowered;
  with lblPtCare      do SetBounds(Left+2, Top+2, Width, Height);
  with lblPtAttending do SetBounds(Left+2, Top+2, Width, Height);
  with lblPtMHTC do SetBounds(Left+2, Top+2, Width, Height);
end;

procedure TfrmFrame.pnlPrimaryCareMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if pnlPrimaryCare.BevelOuter = bvRaised then exit;
  pnlPrimaryCare.BevelOuter := bvRaised;
  with lblPtCare      do SetBounds(Left-2, Top-2, Width, Height);
  with lblPtAttending do SetBounds(Left-2, Top-2, Width, Height);
  with lblPtMHTC      do SetBounds(Left-2, Top-2, Width, Height);
end;

procedure TfrmFrame.pnlPostingsMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
{ emulate a button press in the postings panel }
begin
  if pnlPostings.BevelOuter = bvLowered then exit;
  pnlPostings.BevelOuter := bvLowered;
  with lblPtPostings do SetBounds(Left+2, Top+2, Width, Height);
  with lblPtCWAD     do SetBounds(Left+2, Top+2, Width, Height);
end;

procedure TfrmFrame.pnlPostingsMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
{ emulate a button raising in the posting panel and call Postings }
begin
  if pnlPostings.BevelOuter = bvRaised then exit;
  pnlPostings.BevelOuter := bvRaised;
  with lblPtPostings do SetBounds(Left-2, Top-2, Width, Height);
  with lblPtCWAD     do SetBounds(Left-2, Top-2, Width, Height);
end;

{ Resize and Font-Change procedures -------------------------------------------------------- }

procedure TfrmFrame.LoadSizesForUser;
var
  s1, s2, s3, s4, Dummy: integer;
  panelBottom, panelMedIn : integer;

begin
  ChangeFont(UserFontSize);
  //kt 5/26/14 SetUserBounds(TControl(frmFrame));
  SetFormPosition(TForm(frmFrame));  //kt 5/26/14
  //kt //codex original --> SetUserWidths(TControl(frmProblems.pnlLeft));
  if Assigned(frmProblems) then begin  //kt //codex 12/16/26
    SetUserWidths(TControl(frmProblems.pnlLeft));  //kt //codex 12/16/26
  end;  //kt //codex 12/16/26
  //SetUserWidths(TControl(frmMeds.pnlLeft));
  SetUserWidths(TControl(frmOrders.pnlLeft));
  SetUserWidths(TControl(frmNotes.pnlLeft));
  SetUserWidths(TControl(frmConsults.pnlLeft));
  //kt //codex original --> SetUserWidths(TControl(frmDCSumm.pnlLeft));
  if Assigned(frmDCSumm) then SetUserWidths(TControl(frmDCSumm.pnlLeft));  //kt //codex 8/25/26
  if Assigned(frmSurgery) then SetUserWidths(TControl(frmSurgery.pnlLeft));
  SetUserWidths(TControl(frmLabs.pnlLeft));
  SetUserWidths(TControl(frmReports.pnlLeft));
  SetUserColumns(TControl(frmOrders.hdrOrders));
  //kt //codex original --> SetUserColumns(TControl(frmMeds.hdrMedsIn));  // still need conversion
  if Assigned(frmMeds) then SetUserColumns(TControl(frmMeds.hdrMedsIn));  // still need conversion //kt //codex 8/25/26
  //kt //codex original --> SetUserColumns(TControl(frmMeds.hdrMedsOut));
  if Assigned(frmMeds) then SetUserColumns(TControl(frmMeds.hdrMedsOut));  //kt //codex 8/25/26
  SetUserString('frmPtSel.lstvAlerts',EnduringPtSelColumns);
  SetUserString(SpellCheckerSettingName, SpellCheckerSettings);
  SetUserBounds2(TemplateEditorSplitters, tmplEditorSplitterMiddle,
                 tmplEditorSplitterProperties, tmplEditorSplitterMain, tmplEditorSplitterBoil);
  SetUserBounds2(TemplateEditorSplitters2, tmplEditorSplitterNotes, Dummy, Dummy, Dummy);
  SetUserBounds2(ReminderTreeName, RemTreeDlgLeft, RemTreeDlgTop, RemTreeDlgWidth, RemTreeDlgHeight);
  SetUserBounds2(RemDlgName, RemDlgLeft, RemDlgTop, RemDlgWidth, RemDlgHeight);
  ForceUserBoundsInsideWorkArea(RemDlgLeft, RemDlgTop, RemDlgWidth, RemDlgHeight); //kt 5/26/14
  SetUserBounds2(RemDlgSplitters, RemDlgSpltr1, RemDlgSpltr2, Dummy ,Dummy);
  SetUserBounds2(DrawerSplitters,s1, s2, s3, Dummy);
  if Assigned(frmSurgery) then frmSurgery.Drawers.LastOpenSize := Dummy; //CQ7315
  frmNotes.Drawers.LastOpenSize := s1;
  frmConsults.Drawers.LastOpenSize := s2;
  //kt //codex original --> frmDCSumm.Drawers.LastOpenSize := s3;
  if Assigned(frmDCSumm) then frmDCSumm.Drawers.LastOpenSize := s3;  //kt //codex 8/25/26

  //kt //codex original --> with frmMeds do begin
  if Assigned(frmMeds) then begin  //kt //codex 8/25/26
    SetUserBounds2(frmMeds.Name+'Split', panelBottom, panelMedIn, Dummy, Dummy);  //kt //codex 8/25/26
    if (panelBottom > frmMeds.Height-50) then panelBottom := frmMeds.Height-50;  //kt //codex 8/25/26
    if (panelMedIn > panelBottom-50) then panelMedIn := panelBottom-50;  //kt //codex 8/25/26
    frmMeds.pnlBottom.Height := panelBottom;  //kt //codex 8/25/26
    frmMeds.pnlMedIn.Height := panelMedIn;  //kt //codex 8/25/26
    //Meds Tab Non-VA meds columns
    SetUserColumns(TControl(frmMeds.hdrMedsNonVA)); //CQ7314  //kt //codex 8/25/26
  end;  //kt //codex 8/25/26

  frmCover.DisableAlign;
  try
    SetUserBounds2(CoverSplitters1, s1, s2, s3, s4);
    if s1 > 0 then frmCover.pnl_1.Width := LowerOf( frmCover.pnl_not3.ClientWidth - 5, s1);
    if s2 > 0 then frmCover.pnl_3.Width := LowerOf( frmCover.pnlTop.ClientWidth - 5, s2);
    if s3 > 0 then frmCover.pnlTop.Height := LowerOf( frmCover.pnlBase.ClientHeight - 5, s3);
    if s4 > 0 then frmCover.pnl_4.Width := LowerOf( frmCover.pnlMiddle.ClientWidth - 5, s4);

    SetUserBounds2(CoverSplitters2, s1, s2, s3, Dummy);
    if s1 > 0 then frmCover.pnlBottom.Height := LowerOf( frmCover.pnlBase.ClientHeight - 5, s1);
    if s2 > 0 then frmCover.pnl_6.Width := LowerOf( frmCover.pnlBottom.ClientWidth - 5, s2);
    if s3 > 0 then frmCover.pnl_8.Width := LowerOf( frmCover.pnlBottom.ClientWidth - 5, s3);
  finally
   frmCover.EnableAlign;
  end;
  if ParamSearch('rez') = '640' then SetBounds(Left, Top, 648, 488);  // for testing
end;

procedure TfrmFrame.SaveSizesForUser;
var
  SizeList: TStringList;
  SurgTempHt: integer;
begin
  SaveUserFontSize(MainFontSize);
  SizeList := TStringList.Create;
  try
    with SizeList do begin
      //kt 5/26/14 Add(StrUserBounds(frmFrame));
      SaveUserBounds(frmFrame);  //kt added 5/26/14
      Add(StrUserBounds(frmFrame));
      //kt //codex original --> Add(StrUserWidth(frmProblems.pnlLeft));
      if Assigned(frmProblems) then begin  //kt //codex 12/16/26
        Add(StrUserWidth(frmProblems.pnlLeft));  //kt //codex 12/16/26
      end;  //kt //codex 12/16/26
      //Add(StrUserWidth(frmMeds.pnlLeft));
      Add(StrUserWidth(frmOrders.pnlLeft));
      Add(StrUserWidth(frmNotes.pnlLeft));
      Add(StrUserWidth(frmConsults.pnlLeft));
      //kt //codex original --> Add(StrUserWidth(frmDCSumm.pnlLeft));
      if Assigned(frmDCSumm) then Add(StrUserWidth(frmDCSumm.pnlLeft));  //kt //codex 8/25/26
      if Assigned(frmSurgery) then Add(StrUserWidth(frmSurgery.pnlLeft));
      Add(StrUserWidth(frmLabs.pnlLeft));
      Add(StrUserWidth(frmReports.pnlLeft));
      Add(StrUserColumns(frmOrders.hdrOrders));
      //kt //codex original --> Add(StrUserColumns(frmMeds.hdrMedsIn));
      if Assigned(frmMeds) then Add(StrUserColumns(frmMeds.hdrMedsIn));  //kt //codex 8/25/26
      //kt //codex original --> Add(StrUserColumns(frmMeds.hdrMedsOut));
      if Assigned(frmMeds) then Add(StrUserColumns(frmMeds.hdrMedsOut));  //kt //codex 8/25/26
      Add(StrUserString(SpellCheckerSettingName, SpellCheckerSettings));
      Add(StrUserBounds2(TemplateEditorSplitters, tmplEditorSplitterMiddle,
          tmplEditorSplitterProperties, tmplEditorSplitterMain, tmplEditorSplitterBoil));
      Add(StrUserBounds2(TemplateEditorSplitters2, tmplEditorSplitterNotes, 0, 0, 0));
      Add(StrUserBounds2(ReminderTreeName, RemTreeDlgLeft, RemTreeDlgTop, RemTreeDlgWidth, RemTreeDlgHeight));
      Add(StrUserBounds2(RemDlgName, RemDlgLeft, RemDlgTop, RemDlgWidth, RemDlgHeight));
      Add(StrUserBounds2(RemDlgSplitters, RemDlgSpltr1, RemDlgSpltr2, 0 ,0));

      //v26.47 - RV - access violation if Surgery Tab not enabled.  Set to designer height as default.
      if Assigned(frmSurgery) then SurgTempHt := frmSurgery.Drawers.pnlTemplates.Height else SurgTempHt := 85;

      {//kt 8/24/26 original, removing DCSummaries
      Add(StrUserBounds2(DrawerSplitters, frmNotes.Drawers.LastOpenSize,
                         frmConsults.Drawers.LastOpenSize,
                         IfThen(Assigned(frmDCSumm), frmDCSumm.Drawers.LastOpenSize, 0),  //kt //codex 8/25/26
                         SurgTempHt)); // last parameter = CQ7315
      }
      Add(StrUserBounds2(DrawerSplitters, frmNotes.Drawers.LastOpenSize,
                         frmConsults.Drawers.LastOpenSize,
                         0,  //kt //codex 8/25/26
                         SurgTempHt)); // last parameter = CQ7315

      Add(StrUserBounds2(CoverSplitters1,
          frmCover.pnl_1.Width,
          frmCover.pnl_3.Width,
          frmCover.pnlTop.Height,
          frmCover.pnl_4.Width));
      Add(StrUserBounds2(CoverSplitters2,
          frmCover.pnlBottom.Height,
          frmCover.pnl_6.Width,
          frmCover.pnl_8.Width,
          0));

      //Meds Tab Splitters
      //kt //codex original --> Add(StrUserBounds2(frmMeds.Name+'Split',frmMeds.pnlBottom.Height,frmMeds.pnlMedIn.Height,0,0));
      if Assigned(frmMeds) then Add(StrUserBounds2(frmMeds.Name+'Split',frmMeds.pnlBottom.Height,frmMeds.pnlMedIn.Height,0,0));  //kt //codex 8/25/26

      //Meds Tab Non-VA meds columns
      //kt //codex original --> Add(StrUserColumns(fMeds.frmMeds.hdrMedsNonVA)); //CQ7314
      if Assigned(frmMeds) then Add(StrUserColumns(fMeds.frmMeds.hdrMedsNonVA)); //CQ7314  //kt //codex 8/25/26

      //Orders Tab columns
      Add(StrUserColumns(fOrders.frmOrders.hdrOrders)); //CQ6328

      if EnduringPtSelSplitterPos <> 0 then
        Add(StrUserBounds2('frmPtSel.sptVert', EnduringPtSelSplitterPos, 0, 0, 0));
      if EnduringPtSelColumns <> '' then
        Add('C^frmPtSel.lstvAlerts^' + EnduringPtSelColumns);
    end;
    //Add sizes for forms that used SaveUserBounds() to save thier positions
    SizeHolder.AddSizesToStrList(SizeList);
    //Send the SizeList to the Database
    SaveUserSizes(SizeList);
  finally
    SizeList.Free;
  end;
end;

procedure TfrmFrame.ResizeTabs(AutoFixSideTab: boolean = true);  //kt-tabs 11/26/22
//kt-tabs 7/25/21  - split out of Resize event handler FormResize()

  procedure DoMove(APage : TFrmpage);
  var height, width: integer;
  begin
    if not assigned(APage) then exit;
    height := APage.Parent.ClientHeight;
    width := APage.Parent.ClientWidth;
    MoveWindow(APage.Handle, 0, 0, width, height, True);
  end;

begin
  if FTerminate or FClosing then Exit;
  if csDestroying in ComponentState then Exit;
  if AutoFixSideTab then begin //kt
    pnlMainL.Width := MainSideTabWidthTarget(FTabPageOpenMode);
  end;

  DoMove(frmCover);
  DoMove(frmProblems);
  //kt //codex original --> DoMove(frmMeds);
  if Assigned(frmMeds) then DoMove(frmMeds);  //kt //codex 8/25/26
  DoMove(frmOrders);
  DoMove(frmNotes);
  DoMove(frmConsults);
  //kt //codex original --> DoMove(frmDCSumm);
  if Assigned(frmDCSumm) then DoMove(frmDCSumm);  //kt //codex 8/25/26
  DoMove(frmSurgery);
  DoMove(frmLabs);
  DoMove(frmReports);
  DoMove(frmImagingReports); //kt //codex 11/17/26
  DoMove(frmMailbox);

  {//kt 8/24/26 removing, we don't use.
  //kt 9/11 -- start addition --
  for i := CT_WEBTAB1 to CT_LAST_WEBTAB do begin
    index := i-CT_WEBTAB1;
    if index>=WebTabsList.Count then break;  //kt 8/24/26
    tempFrmWebTab := TfrmWebTab(WebTabsList[index]);
    DoMove(tempFrmWebTab);
  end;
  }
  PositionSplitterHandle;
  //kt 9/11 -- end addition --
  with stsArea do begin
    Panels[1].Width := stsArea.Width - FFixedStatusWidth;
    FNextButtonL := Panels[0].Width + Panels[1].Width;
    FNextButtonR := FNextButtonL + Panels[2].Width;
  end;
  SetUpResizeButtons; //kt 4/28/21
  if Notifications.Active then SetUpNextButton;
  lstCIRNLocations.Left  := FNextButtonL - ScrollBarWidth - 100;
  lstCIRNLocations.Width := ClientWidth - lstCIRNLocations.Left;
  //cq: 15641
  if frmFrame.FNextButtonActive then begin// keeps button alligned if cancel is pressed
    FNextButton.Left := FNextButtonL;
    FNextButton.Top := stsArea.Top;
  end;
  FitToolBar;  //kt added 11/26/22
  if (TabPageID(tpsRight) = CT_ORDERS) then PositionSideTabTextOrderDialog(uOrderDialog);
  Self.Repaint;
end;

procedure TfrmFrame.PositionSideTabTextOrderDialog(Dialog : TForm);
var
  PosPt : TPoint;  //kt-tabs added

begin
  if not Assigned(Dialog) then exit;
  Dialog.borderStyle := bsSizeToolWin;
  //overlap frmOrders.lstOrders object.
  PosPt := frmOrders.lstOrders.ClientToScreen(Point(0,0));
  Dialog.Top := Abs(PosPt.Y);
  Dialog.Left := Abs(PosPt.X);
  Dialog.Width := frmOrders.lstOrders.Width;
  Dialog.Height := frmOrders.lstOrders.Height;
end;

procedure TfrmFrame.FormResize(Sender: TObject);
{ need to resize tab forms specifically since they don't inherit resize event (because they
  are derived from TForm itself) }
begin
  ResizeTabs;
end;

procedure TfrmFrame.frameLRSplitterMoved(Sender: TObject);//kt-tabs
begin
  //kt-tabs added 7/23/21
  inherited;
  ResizeTabs(false);
end;

procedure TfrmFrame.PositionSplitterHandle;  //kt-tabs

  procedure SetBtnBitmap(index : integer);
  var BMP : TBitmap;
  begin
    BMP := TBitmap.Create;
    try
      BMP.SetSize(ImageListSplitterHandle.Width, ImageListSplitterHandle.Height);
      ImageListSplitterHandle.GetBitmap(index, BMP);
      btnSplitterHandle.Glyph.Assign(BMP);
    finally
      BMP.free
    end;
  end;

begin
  btnSplitterHandle.Left := frameLRSplitter.Left;
  {case FTabPageOpenMode of
    tpoOpen :  begin
                 btnSplitterHandle.Left := frameLRSplitter.Left;
               end;
    tpoClosed: begin
                 btnSplitterHandle.Left := frameLRSplitter.Left - btnSplitterHandle.Width + frameLRSplitter.Width;
               end;
  end; }
  SetBtnBitmap(ord(FTabPageOpenMode));
  btnSplitterHandle.Top := Floor((pnlPageL.Height - btnSplitterHandle.Height)/2);
end;

procedure TfrmFrame.frameLRSplitterMouseEnter(Sender: TObject);  //kt-tabs
//kt-tabs added 7/23/21
begin
  inherited;
  btnSplitterHandle.Visible := true;
  frameLRSplitter.Color := clSkyBlue; //clBtnHighlight;
end;

procedure TfrmFrame.frameLRSplitterMouseLeave(Sender: TObject);  //kt-tabs
//kt-tabs added 7/23/21
begin
  inherited;
  timHideSplitterHandle.Enabled := false;
  timHideSplitterHandle.Enabled := true;  //reset timer
end;

function TfrmFrame.ToggleTabPageOpenMode(Mode: TTabPageOpenMode) : TTabpageOpenMode; //kt-tabs
begin
  if Mode = tpoOpen then Result := tpoClosed else Result := tpoOpen;
end;

procedure TfrmFrame.btnSplitterHandleClick(Sender: TObject);  //kt-tabs
//kt-tabs added 7/23/21
var NewMode: TTabPageOpenMode;
begin
  inherited;
  NewMode := ToggleTabPageOpenMode(FTabPageOpenMode);
  SetTabOpenMode(NewMode);
  ResizeTabs(false);
end;

procedure TfrmFrame.timHideSplitterHandleTimer(Sender: TObject);  //kt-tabs
begin
  inherited;
  btnSplitterHandle.Visible := false;
  timHideSplitterHandle.Enabled := false;
  if FTabPageOpenMode = tpoClosed then begin
    frameLRSplitter.Color := clBtnFace;
  end;
  tabPageR.Visible := (FTabPageOpenMode = tpoOpen) or (pnlMainL.Width < MainSideTabWidthTarget(tpoClosed));
end;

procedure TfrmFrame.btnSplitterHandleMouseEnter(Sender: TObject);  //kt-tabs
begin
  inherited;
  timHideSplitterHandle.Enabled := false;
  frameLRSplitter.Color := clSkyBlue; //clBtnHighlight;
  tabPageR.Visible := true;
end;

procedure TfrmFrame.btnSplitterHandleMouseLeave(Sender: TObject);
begin
  inherited;
  timHideSplitterHandle.Enabled := false;
  timHideSplitterHandle.Enabled := true;  //reset timer
end;

procedure TfrmFrame.ChangeFont(NewFontSize: Integer);
{ Makes changes in all components whenever the font size is changed.  This is hardcoded and
  based on MS Sans Serif for now, as only the font size may be selected. Courier New is used
  wherever non-proportional fonts are required. }
const
  TAB_VOFFSET = 7;
var
  OldFont: TFont;
  ASide: TTabPageSide;  //kt-tabs
begin
// Ho ho!  ResizeAnchoredFormToFont(self) doesn't work here because the
// Form size is aliased with MainFormSize.
  OldFont := TFont.Create;
  try
    DisableAlign;
    try
      OldFont.Assign(Font);
      with Self           do Font.Size := NewFontSize;
      with lblPtName      do Font.Size := NewFontSize;   // must change BOLDED labels by hand
      with lblPtSSN       do Font.Size := NewFontSize;
      with lblPtAge       do Font.Size := NewFontSize;
      with lblPtLocation  do Font.Size := NewFontSize;
      with lblPtProvider  do Font.Size := NewFontSize;
      with lblPtPostings  do Font.Size := NewFontSize;
      with lblPtCare      do Font.Size := NewFontSize;
      with lblPtAttending do Font.Size := NewFontSize;
      with lblPtMHTC      do Font.Size := NewFontSize;
      with lblFlag        do Font.Size := NewFontSize;
      with lblPtCWAD      do Font.Size := NewFontSize;
      with lblCIRN        do Font.Size := NewFontSize;
      with lblVistaWeb    do Font.Size := NewFontSize;
      with lstCIRNLocations do begin
        Font.Size := NewFontSize;
        ItemHeight := NewFontSize + 6;
      end;
      for ASide := tpsLeft to tpsRight do begin  //kt-tabs mod
        with FTabPages[ASide] do Font.Size := NewFontSize;
        FTabPages[ASide].Height := MainFontHeight + TAB_VOFFSET;   // resize tab selector
      end;

      with laMHV          do Font.Size := NewFontSize; //VAA
      with laVAA2         do Font.Size := NewFontSize; //VAA

      frmFrameHeight := frmFrame.Height;
      pnlPatientSelectedHeight := pnlPatientSelected.Height;
      FitToolbar;                                       // resize toolbar
      stsArea.Font.Size := NewFontSize;
      stsArea.Height := MainFontHeight + TAB_VOFFSET;
      stsArea.Panels[0].Width := ResizeWidth( OldFont, Font, stsArea.Panels[0].Width);
      stsArea.Panels[2].Width := ResizeWidth( OldFont, Font, stsArea.Panels[2].Width);

      //VAA CQ8271
      if ((fCover.PtIsVAA and fCover.PtIsMHV)) then begin
        laMHV.Height := (pnlToolBar.Height div 2) -1;
        with laVAA2 do begin
          Top := laMHV.Top + laMHV.Height;
          Height := (pnlToolBar.Height div 2) -1;
        end;
      end;
      //end VAA

      RefreshFixedStatusWidth;
      FormResize( self );
    finally
      EnableAlign;
    end;
  finally
    OldFont.Free;
  end;

  case (NewFontSize) of
     8: mnu8pt.Checked := true;
    10: mnu10pt1.Checked := true;
    12: mnu12pt1.Checked := true;
    14: mnu14pt1.Checked := true;
    18: mnu18pt1.Checked := true;
    24: mnu24pt1.Checked := true;  //kt //codex 9/3/26
  end;

  //Now that the form elements are resized, the pages will know what size to take.
  frmCover.SetFontSize(NewFontSize);                // child pages lack a ParentFont property
  //kt //codex original --> frmProblems.SetFontSize(NewFontSize);
  if Assigned(frmProblems) then begin  //kt //codex 12/16/26
    frmProblems.SetFontSize(NewFontSize);  //kt //codex 12/16/26
  end;  //kt //codex 12/16/26
  //kt //codex original --> frmMeds.SetFontSize(NewFontSize);
  if Assigned(frmMeds) then frmMeds.SetFontSize(NewFontSize);  //kt //codex 8/25/26
  frmOrders.SetFontSize(NewFontSize);
  frmNotes.SetFontSize(NewFontSize);
  frmConsults.SetFontSize(NewFontSize);
  //kt //codex original --> frmDCSumm.SetFontSize(NewFontSize);
  if Assigned(frmDCSumm) then frmDCSumm.SetFontSize(NewFontSize);  //kt //codex 8/25/26
  if Assigned(frmSurgery) then frmSurgery.SetFontSize(NewFontSize);
  frmLabs.SetFontSize(NewFontSize);
  frmReports.SetFontSize(NewFontSize);
  if Assigned(frmImagingReports) then begin //kt //codex 11/17/26
    frmImagingReports.SetFontSize(NewFontSize); //kt //codex 11/17/26
  end; //kt //codex 11/17/26
  TfrmIconLegend.SetFontSize(NewFontSize);
  uOrders.SetFontSize(NewFontSize);
  if Assigned(frmRemDlg) then frmRemDlg.SetFontSize;
  if Assigned(frmReminderTree) then frmReminderTree.SetFontSize(NewFontSize);
  if Assigned(frmImages) then frmImages.SetFontSize(NewFontSize); //kt 9/11
  if GraphFloat <> nil then ResizeAnchoredFormToFont(GraphFloat);
end;

procedure TfrmFrame.FitToolBar;
{ resizes and repositions the panels & labels used in the toolbar }
const
  PATIENT_WIDTH = 29;
  VISIT_WIDTH   = 36;
  POSTING_WIDTH = 11.5;
  FLAG_WIDTH    = 5;
  CV_WIDTH      = 15; //14; WAT
  CIRN_WIDTH    = 11;
  MHV_WIDTH     = 6;
  LINES_HIGH2   = 2;
  LINES_HIGH3   = 3;    //lblPtMHTC line change
  M_HORIZ       = 4;
  M_MIDDLE      = 2;
  M_NVERT       = 4;
  M_WVERT       = 6;
  TINY_MARGIN   = 2;
var
  //WidthNeeded: integer;
  LeftWidthUsed, RightWidthUsed, CenterWidth  : integer; //tmg
  AControl : TControl; //tmg
  i : integer; //tmg
begin
  if lblPtMHTC.caption = '' then begin
    lblPtMHTC.Visible := false;
    pnlToolbar.Height  := (LINES_HIGH2 * lblPtName.Height) + M_HORIZ + M_MIDDLE + M_HORIZ + M_MIDDLE
  end else begin
    if (lblPtAttending.Caption <> '') and (lblPtAttending.Caption <> lblPtMHTC.Caption) then begin
      lblPtMHTC.Visible := true;
      pnlToolbar.Height  := (LINES_HIGH3 * lblPtName.Height) + M_HORIZ + M_MIDDLE + M_HORIZ + M_HORIZ;
    end;
    if lblPtAttending.Caption = '' then begin
      lblPtAttending.Caption := lblPtMHTC.Caption;
      lblPtMHTC.Visible := false;
      pnlToolbar.Height  := (LINES_HIGH2 * lblPtName.Height) + M_HORIZ + M_MIDDLE + M_HORIZ + M_MIDDLE;
    end;
  end;
  pnlPatient.Width   := HigherOf(PATIENT_WIDTH * MainFontWidth, lblPtName.Width + (M_WVERT * 2));
  lblPtSSN.Top       := M_HORIZ + lblPtName.Height + M_MIDDLE;
  lblPtAge.Top       := lblPtSSN.Top;
  lblPtAge.Left      := pnlPatient.Width - lblPtAge.Width - M_WVERT;
  pnlVisit.Width     := HigherOf(LowerOf(VISIT_WIDTH * MainFontWidth,
                                         HigherOf(lblPtProvider.Width + (M_WVERT * 2),
                                                  lblPtLocation.Width + (M_WVERT * 2))),
                                 PATIENT_WIDTH * MainFontWidth);
  lblPtProvider.Top  := lblPtSSN.Top;
  lblPtAttending.Top := lblPtSSN.Top;
  lblPtMHTC.Top      := M_MIDDLE + lblPtSSN.Height + lblPtSSN.Top;
  pnlPostings.Width  := Round(POSTING_WIDTH * MainFontWidth);
  if btnCombatVet.Visible then begin
    pnlCVnFlag.Width    := Round(CV_WIDTH * MainFontWidth);
    pnlFlag.Width       := Round(CV_WIDTH * MainFontWidth);
    btnCombatVet.Height := Round(pnlCVnFlag.Height div 2);
  end else begin
    pnlCVnFlag.Width   := Round(FLAG_WIDTH * MainFontWidth);
    pnlFlag.Width      := Round(FLAG_WIDTH * MainFontWidth);
  end;
  pnlRemoteData.Width := Round(CIRN_WIDTH * MainFontWidth) + M_WVERT;
  pnlVistaWeb.Height  := pnlRemoteData.Height div 2;
  paVAA.Width         := Round(MHV_WIDTH * MainFontWidth) + M_WVERT + 2;
  with lblPtPostings do
    SetBounds(M_WVERT, M_HORIZ, pnlPostings.Width-M_WVERT-M_WVERT, lblPtName.Height);
  with lblPtCWAD     do
    SetBounds(M_WVERT, lblPtSSN.Top, lblPtPostings.Width, lblPtName.Height);
  //Low resolution handling: First, try to fit everything on by shrinking fields
  pnlPrimaryCare.Width := 350;
  if pnlPrimaryCare.Width < HigherOf( lblPtCare.Left + lblPtCare.Width, HigherOf(lblPtAttending.Left + lblPtAttending.Width,lblPtMHTC.Left + lblPtMHTC.Width)) + TINY_MARGIN then
  //if pnlPrimaryCare.Width < HigherOf( lblPtCare.Left + lblPtCare.Width, lblPtAttending.Left + lblPtAttending.Width) + TINY_MARGIN then
  begin
    lblPtAge.Left      := lblPtAge.Left - (lblPtName.Left - TINY_MARGIN);
    lblPtName.Left     := TINY_MARGIN;
    lblPTSSN.Left      := TINY_MARGIN;
    pnlPatient.Width   := HigherOf( lblPtName.Left + lblPtName.Width, lblPtAge.Left + lblPtAge.Width)+ TINY_MARGIN;
    lblPtLocation.Left := TINY_MARGIN;
    lblPtProvider.Left := TINY_MARGIN;
    pnlVisit.Width     := HigherOf( lblPtLocation.Left + lblPtLocation.Width, lblPtProvider.Left + lblPtProvider.Width)+ TINY_MARGIN;
  end;
  pnlSchedule.Width := round(pnlPrimaryCare.Width/2);
  //pnlSchedule.Width := pnlPrimaryCare.Width;

  //txtSchedule.Caption :=
  //If that is not enough, add scroll bars to form
  {if pnlPrimaryCare.Width < HigherOf( lblPtCare.Left + lblPtCare.Width, lblPtAttending.Left + lblPtAttending.Width) + TINY_MARGIN then
  begin
    WidthNeeded := HigherOf( lblPtCare.Left + lblPtCare.Width, lblPtAttending.Left + lblPtAttending.Width) + TINY_MARGIN - pnlPrimaryCare.Width;
    HorzScrollBar.Range := ClientWidth + WidthNeeded;
    Width := Width + WidthNeeded;
  end
  else }   // commented out - BA
    HorzScrollBar.Range := 0;

  //tmg begin mod 11/26/22
  //+<<<<<<<<+<<<<<<<<<<<<<<<<+<<<<<<<<<<<+<<<<<<<<<+<<<<<<<<<<<<<<<+------------+>>>>>>>+>>>>>>>>>>>+>>>>>>>>>+>>>>>>>>>>>>>>+>>>>>>>>>>>>>+>>>>>>>>>>>>+
  //  alLeft      alLeft        alLeft      alLeft       alLeft       alClient    alRight  alRight     alRight     alRight       alRight      alRight
  //+--------+----------------+-----------+---------+---------------+------------+-------+-----------+---------+--------------+-------------+------------+
  //|pnlCCOW |pnlPatientImage |pnlPatient |pnlVisit |pnlPrimaryCare |pnlSchedule |pnlVAA |pnlCVnFlag |pnlTimer |pnlRemoteData |pnlReminders |pnlPostings |
  //+--------+----------------+-----------+---------+---------------+------------+-------+-----------+---------+--------------+-------------+------------+
  //Code below handles situation when pnlToolbar is too narrow to accomodate all panels.
  //Left side panels are left aligned, Right side panels are right aligned, and pnlSchedule is alClient to fill available.
  //  But if there is not enough room for pnlSchedule, it is hidden, and pnlPrimaryCare is shrunk.
  RightWidthUsed := 0;
  LeftWidthUsed := 0;
  for i := 0 to pnlToolBar.ControlCount-1 do begin
    AControl := pnlToolBar.Controls[i];
    if not (AControl is tPanel) then continue;
    if AControl.Visible = false then continue;
    if AControl.Align = alRight then RightWidthUsed := RightWidthUsed + AControl.Width;
    if AControl.Align = alLeft  then LeftWidthUsed  := LeftWidthUsed  + AControl.Width;
  end;
  CenterWidth := pnlToolbar.Width - leftWidthUsed - RightWidthUsed;
  if CenterWidth < 0 then begin  //no room left for pnlSchedule
    pnlSchedule.Visible := false;
    pnlPrimaryCare.Width := pnlPrimaryCare.Width + CenterWidth;  //(CenterWidth here is NEGATIVE)
  end else begin
    pnlSchedule.Visible := true;
  end;
  //tmg end mod

end;

{ Temporary Calls -------------------------------------------------------------------------- }

procedure TfrmFrame.ToggleMenuItemChecked(Sender: TObject);
begin
  with (Sender as TMenuItem) do begin
    if not Checked then
      Checked := true
    else
      Checked := false;
  end;
end;

procedure TfrmFrame.mnuFontSizeClick(Sender: TObject);
begin
  if (frmRemDlg <> nil) then
    ShowMsg('Please close the reminder dialog before changing font sizes.')
  else
    if (dlgProbs <> nil) then begin
      ShowMsg('Font size cannot be changed while adding or editing a problem.')
    end
  else begin
    with (Sender as TMenuItem) do begin
      ToggleMenuItemChecked(Sender);
      fMeds.oldFont := MainFontSize; //CQ9182
      ChangeFont(Tag);
    end;
  end;
end;

procedure TfrmFrame.mnuEditClick(Sender: TObject);
var
  IsReadOnly: Boolean;
begin
  FEditCtrl := nil;
  if Screen.ActiveControl is TCustomEdit then FEditCtrl := TCustomEdit(Screen.ActiveControl);
  if FEditCtrl <> nil then begin
    if      FEditCtrl is TMemo     then IsReadOnly := TMemo(FEditCtrl).ReadOnly
    else if FEditCtrl is TEdit     then IsReadOnly := TEdit(FEditCtrl).ReadOnly
    else if FEditCtrl is TRichEdit then IsReadOnly := TRichEdit(FEditCtrl).ReadOnly
    else IsReadOnly := True;

    mnuEditRedo.Enabled := FEditCtrl.Perform(EM_CANREDO, 0, 0) <> 0;
    mnuEditUndo.Enabled := (FEditCtrl.Perform(EM_CANUNDO, 0, 0) <> 0) and (FEditCtrl.Perform(EM_CANREDO, 0, 0) = 0);

    mnuEditCut.Enabled := FEditCtrl.SelLength > 0;
    mnuEditCopy.Enabled := mnuEditCut.Enabled;
    mnuEditPaste.Enabled := (IsReadOnly = False) and Clipboard.HasFormat(CF_TEXT);
  end else begin
    mnuEditUndo.Enabled  := False;
    mnuEditCut.Enabled   := False;
    mnuEditCopy.Enabled  := False;
    mnuEditPaste.Enabled := False;
  end;
end;

procedure TfrmFrame.mnuEditUndoClick(Sender: TObject);
begin
  FEditCtrl.Perform(EM_UNDO, 0, 0);
end;

procedure TfrmFrame.mnuExportChartClick(Sender: TObject);
begin
  inherited;
  fTMGChartExporter.ExportOneChart(0);
end;

procedure TfrmFrame.mnuExportHistoryClick(Sender: TObject);
begin
  inherited;
  ViewChartExportHistory;
end;

procedure TfrmFrame.mnuEditRedoClick(Sender: TObject);
begin
  FEditCtrl.Perform(EM_REDO, 0, 0);
end;

procedure TfrmFrame.mnuEditCutClick(Sender: TObject);
begin
  FEditCtrl.CutToClipboard;
end;

procedure TfrmFrame.mnuEditCopyClick(Sender: TObject);
begin
  FEditCtrl.CopyToClipboard;
end;

procedure TfrmFrame.mnuEditPasteClick(Sender: TObject);
begin
  FEditCtrl.SelText := Clipboard.AsText;
  //FEditCtrl.PasteFromClipboard;  // use AsText to prevent formatting from being pasted
end;

procedure TfrmFrame.mnuFilePrintClick(Sender: TObject);
begin
  case mnuFilePrint.Tag of       //note: this is set in the DisplayPage function of the various tab pages forms.
  CT_NOTES:    frmNotes.RequestPrint;
  CT_CONSULTS: frmConsults.RequestPrint;
  //kt 8/24/26 CT_DCSUMM:   frmDCSumm.RequestPrint;
  CT_REPORTS:  frmReports.RequestPrint;
  CT_IMAGING:  frmImagingReports.RequestPrint; //kt //codex 11/17/26
  CT_LABS:     frmLabs.RequestPrint;
  CT_ORDERS:   frmOrders.RequestPrint;
  //kt //codex original --> CT_PROBLEMS: frmProblems.RequestPrint;
  CT_PROBLEMS: if Assigned(frmProblems) then begin  //kt //codex 12/16/26
    frmProblems.RequestPrint;  //kt //codex 12/16/26
  end;  //kt //codex 12/16/26
  CT_SURGERY:  if Assigned(frmSurgery) then frmSurgery.RequestPrint;
  {//kt 8/24/26
  CT_WEBTAB1..CT_LAST_WEBTAB:  begin                                                     //kt 9/11
                 tempFrmWebTab := TfrmWebTab(WebTabsList[mnuFilePrint.Tag-CT_WEBTAB1]);   //kt 9/11
                 if tempFrmWebTab <> nil then tempFrmWebTab.RequestPrint;                //kt 9/11
               end;
  }
  end;
end;

procedure TfrmFrame.WMSysCommand(var Message: TMessage);
var PageID : TPageID; //kt-tabs
begin
  PageID := TabIndexToPageID(TabCtrlClickedSide, tabPage.TabIndex);
  //kt tabs original -> case TabToPageID(tabPage.TabIndex) of
  case PageID of
    CT_NOTES: begin
      if Assigned(Screen.ActiveControl.Parent) and (Screen.ActiveControl.Parent.Name = 'cboCosigner') then begin
        with Message do begin
          SendMessage(frmNotes.Handle, Msg, WParam, LParam);
          Result := 0;
        end;
      end else inherited;
    end;
    CT_DCSUMM: begin
      if Assigned(Screen.ActiveControl.Parent) and (Screen.ActiveControl.Parent.Name = 'cboAttending') then begin
        with Message do begin
          //kt //codex original --> SendMessage(frmDCSumm.Handle, Msg, WParam, lParam);
          if Assigned(frmDCSumm) then SendMessage(frmDCSumm.Handle, Msg, WParam, lParam);  //kt //codex 8/25/26
          Result := 0;
        end;
      end else inherited;
    end;
    CT_CONSULTS: begin
      if Assigned(Screen.ActiveControl.Parent) and (Screen.ActiveControl.Parent.Name = 'cboCosigner') then begin
        with Message do begin
          SendMessage(frmConsults.Handle, Msg, WParam, lParam);
          Result := 0;
        end;
      end else inherited;
    end;
    else //case
      inherited;
  end; //case
  if Message.WParam = SC_MAXIMIZE then begin
    // form becomes maximized;
    frmOrders.mnuOptimizeFieldsClick(self);
    //kt //codex original --> frmProblems.mnuOptimizeFieldsClick(self);
    if Assigned(frmProblems) then begin  //kt //codex 12/16/26
      frmProblems.mnuOptimizeFieldsClick(self);  //kt //codex 12/16/26
    end;  //kt //codex 12/16/26
    //kt //codex original --> frmMeds.mnuOptimizeFieldsClick(self);
    if Assigned(frmMeds) then frmMeds.mnuOptimizeFieldsClick(self);  //kt //codex 8/25/26
  end else if Message.WParam = SC_MINIMIZE then begin
    // form becomes maximized;
  end else if Message.WParam = SC_RESTORE then begin
    // form is restored (from maximized);
    frmOrders.mnuOptimizeFieldsClick(self);
    //kt //codex original --> frmProblems.mnuOptimizeFieldsClick(self);
    if Assigned(frmProblems) then begin  //kt //codex 12/16/26
      frmProblems.mnuOptimizeFieldsClick(self);  //kt //codex 12/16/26
    end;  //kt //codex 12/16/26
    //kt //codex original --> frmMeds.mnuOptimizeFieldsClick(self);
    if Assigned(frmMeds) then frmMeds.mnuOptimizeFieldsClick(self);  //kt //codex 8/25/26
  end;
end;

procedure TfrmFrame.RemindersChanged(Sender: TObject);
var
  ImgName: string;
begin
  pnlReminders.tag := HAVE_REMINDERS;
  pnlReminders.Hint := 'Click to display reminders';
  case GetReminderStatus of
    rsUnknown: begin
        ImgName := 'BMP_REMINDERS_UNKNOWN';
        pnlReminders.Caption := 'Reminders';
      end;
    rsDue: begin
        ImgName := 'BMP_REMINDERS_DUE';
        pnlReminders.Caption := 'Due Reminders';
      end;
    rsApplicable: begin
        ImgName := 'BMP_REMINDERS_APPLICABLE';
        pnlReminders.Caption := 'Applicable Reminders';
      end;
    rsNotApplicable: begin
        ImgName := 'BMP_REMINDERS_OTHER';
        pnlReminders.Caption := 'Other Reminders';
      end;
    else //case
      begin
        ImgName := 'BMP_REMINDERS_NONE';
        pnlReminders.Hint := 'There are currently no reminders available';
        pnlReminders.Caption := pnlReminders.Hint;
        pnlReminders.tag := NO_REMINDERS;
      end;
  end; //case
  if(RemindersEvaluatingInBackground) then begin
    if(anmtRemSearch.ResName = '') then begin
      TORExposedAnimate(anmtRemSearch).OnMouseDown := pnlRemindersMouseDown;
      TORExposedAnimate(anmtRemSearch).OnMouseUp   := pnlRemindersMouseUp;
      anmtRemSearch.ResHandle := 0;
      anmtRemSearch.ResName := 'REMSEARCHAVI';
    end;
    imgReminder.Visible := FALSE;
    anmtRemSearch.Active := TRUE;
    anmtRemSearch.Visible := TRUE;
    if(pnlReminders.Hint <> '') then
      pnlReminders.Hint := CRLF + pnlReminders.Hint + '.';
    pnlReminders.Hint := 'Evaluating Reminders...  ' + pnlReminders.Hint;
    pnlReminders.Caption := pnlReminders.Hint;
  end else begin
    anmtRemSearch.Visible := FALSE;
    imgReminder.Visible := TRUE;
    imgReminder.Picture.Bitmap.LoadFromResourceName(hInstance, ImgName);
    anmtRemSearch.Active := FALSE;
  end;
  mnuViewReminders.Enabled := (pnlReminders.tag = HAVE_REMINDERS);
end;

procedure TfrmFrame.pnlRemindersMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if(not InitialRemindersLoaded) then
    StartupReminders;
  if(pnlReminders.tag = HAVE_REMINDERS) then
    pnlReminders.BevelOuter := bvLowered;
end;

procedure TfrmFrame.pnlRemindersMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  pnlReminders.BevelOuter := bvRaised;
  if(pnlReminders.tag = HAVE_REMINDERS) then
    ViewInfo(mnuViewReminders);
end;

//kt //codex original --> procedure TfrmFrame.pnlScheduleClick(Sender: TObject);
//kt //codex original --> begin
//kt //codex original -->   inherited;
//kt //codex original -->   Showmessage('Schedule report coming soon.');
//kt //codex original --> end;

procedure TfrmFrame.pnlTimerMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited;
end;

//--------------------- CIRN-related procedures --------------------------------

procedure TfrmFrame.SetUpCIRN;
var
  i: integer;
  aAutoQuery: string;
  ASite: TRemoteSite;
begin
  uUseVistaWeb := false;
  with RemoteSites do begin
    ChangePatient(Patient.DFN);
    lblCIRN.Caption := ' Remote Data';
    lblCIRN.Alignment := taCenter;
    pnlVistaWeb.BevelOuter := bvRaised;
    if RemoteDataExists and (RemoteSites.Count > 0) then begin
      lblCIRN.Enabled     := True;
      pnlCIRN.TabStop     := True;
      lblCIRN.Font.Color  := Get508CompliantColor(clBlue);
      lstCIRNLocations.Font.Color  := Get508CompliantColor(clBlue);
      lblCIRN.Caption := 'Remote Data';
      pnlCIRN.Hint := 'Click to display other facilities having data for this patient.';
      lblVistaWeb.Font.Color := Get508CompliantColor(clBlue);
      pnlVistaWeb.Hint := 'Click to go to VistaWeb to see data from other facilities for this patient.';
      if RemoteSites.Count > 0 then
        lstCIRNLocations.Items.Add('0' + U + 'All Available Sites');
      for i := 0 to RemoteSites.Count - 1 do begin
        ASite := TRemoteSite(SiteList[i]);
        lstCIRNLocations.Items.Add(ASite.SiteID + U + ASite.SiteName + U +
                                   FormatFMDateTime('mmm dd yyyy hh:nn', ASite.LastDate));
      end;
    end else begin
      lblCIRN.Font.Color  := clWindowText;
      lblVistaWeb.Font.Color := clWindowText;
      lblCIRN.Enabled     := False;
      pnlCIRN.TabStop     := False;
      pnlCIRN.Hint := NoDataReason;
    end;
    aAutoQuery := AutoRDV;        //Check to see if Remote Queries should be used for all available sites
    if (aAutoQuery = '1') and (lstCIRNLocations.Count > 0) then begin
      lstCIRNLocations.ItemIndex := 1;
      lstCIRNLocations.Checked[1] := true;
      lstCIRNLocationsClick(self);
    end;
  end;
end;

procedure TfrmFrame.pnlCIRNClick(Sender: TObject);
begin
  ViewInfo(mnuViewRemoteData);
end;

procedure TfrmFrame.lstCIRNLocationsClick(Sender: TObject);
var
  iIndex,j,iAll,iCur: integer;
  aMsg,s: string;
  AccessStatus: integer;
begin
  iAll := 1;
  AccessStatus := 0;
  iIndex := lstCIRNLocations.ItemIndex;
  if not CheckHL7TCPLink then begin
    InfoBox('Local HL7 TCP Link is down.' + CRLF + 'Unable to retrieve remote data.', TC_DGSR_ERR, MB_OK);
    lstCIRNLocations.Checked[iIndex] := false;
    Exit;
  end;
  if lstCIRNLocations.Items.Count > 1 then begin
    if piece(lstCIRNLocations.Items[1],'^',1) = '0' then begin
      iAll := 2;
    end;
  end;
  with frmReports do begin
    if piece(uRemoteType,'^',2) = 'V' then begin
      lvReports.Items.BeginUpdate;
      lvReports.Items.Clear;
      lvReports.Columns.Clear;
      lvReports.Items.EndUpdate;
    end;
  end; //with

  //kt //codex original --> uReportInstruction := '';
  frmReports.uReportInstruction := ''; //kt //codex 11/17/26
  frmReports.TabControl1.Tabs.Clear;
  frmLabs.TabControl1.Tabs.Clear;
  frmReports.TabControl1.Tabs.AddObject('Local',nil);
  frmLabs.TabControl1.Tabs.AddObject('Local',nil);
  StatusText('Checking Remote Sites...');
  if piece(lstCIRNLocations.Items[iIndex],'^',1) = '0' then begin// All sites have been clicked
    if lstCIRNLocations.Checked[iIndex] = false then begin// All selection is being turned off
      with RemoteSites.SiteList do begin
        for j := 0 to Count - 1 do begin
          if lstCIRNLocations.Checked[j+1] = true then begin
            lstCIRNLocations.Checked[j+1] := false;
            TRemoteSite(RemoteSites.SiteList[j]).Selected := false;
            TRemoteSite(RemoteSites.SiteList[j]).ReportClear;
            TRemoteSite(RemoteSites.SiteList[j]).LabClear;
          end;
        end;
      end;
    end else begin
      with RemoteSites.SiteList do begin
        for j := 0 to Count - 1 do begin
          Screen.Cursor := crAppStart;  //kt 9/11.  was crHourGlass;
          //CheckRemotePatient(aMsg, Patient.DFN + ';' + Patient.ICN,TRemoteSite(Items[j]).SiteID,  AccessStatus);
          Screen.Cursor := crDefault;
          aMsg := aMsg + ' at site: ' + TRemoteSite(Items[j]).SiteName;
          s := lstCIRNLocations.Items[j+1];
          lstCIRNLocations.Items[j+1] := pieces(s, '^', 1, 3);
          case AccessStatus of
            DGSR_FAIL: begin
                         if piece(aMsg,':',1) = 'RPC name not found at site' then begin//Allow for backward compatibility
                           lstCIRNLocations.Checked[j+1] := true;
                           TRemoteSite(RemoteSites.SiteList[j]).ReportClear;
                           TRemoteSite(RemoteSites.SiteList[j]).LabClear;
                           TRemoteSite(Items[j]).Selected := true;
                         end else begin
                           InfoBox(aMsg, TC_DGSR_ERR, MB_OK);
                           lstCIRNLocations.Checked[j+1] := false;
                           lstCIRNLocations.Items[j+1] := pieces(s, '^', 1, 3) + '^' + TC_DGSR_ERR;
                           TRemoteSite(Items[j]).Selected := false;
                           Continue;
                         end;
                       end;
            DGSR_NONE: begin
                         lstCIRNLocations.Checked[j+1] := true;
                         TRemoteSite(RemoteSites.SiteList[j]).ReportClear;
                         TRemoteSite(RemoteSites.SiteList[j]).LabClear;
                         TRemoteSite(Items[j]).Selected := true;
                       end;
            DGSR_SHOW: begin
                         InfoBox(AMsg, TC_DGSR_SHOW, MB_OK);
                         lstCIRNLocations.Checked[j+1] := true;
                         TRemoteSite(RemoteSites.SiteList[j]).ReportClear;
                         TRemoteSite(RemoteSites.SiteList[j]).LabClear;
                         TRemoteSite(Items[j]).Selected := true;
                       end;
            DGSR_ASK:  if InfoBox(AMsg + TX_DGSR_YESNO, TC_DGSR_SHOW, MB_YESNO or MB_ICONWARNING or MB_DEFBUTTON2) = IDYES then begin
                         lstCIRNLocations.Checked[j+1] := true;
                         TRemoteSite(RemoteSites.SiteList[j]).ReportClear;
                         TRemoteSite(RemoteSites.SiteList[j]).LabClear;
                         TRemoteSite(Items[j]).Selected := true;
                       end else begin
                         lstCIRNLocations.Checked[j+1] := false;
                         lstCIRNLocations.Items[j+1] := pieces(s, '^', 1, 3) + '^' + TC_DGSR_SHOW;
                         TRemoteSite(Items[j]).Selected := false;
                         Continue;
                       end;
            else       begin
                         InfoBox(AMsg, TC_DGSR_DENY, MB_OK);
                         lstCIRNLocations.Checked[j+1] := false;
                         lstCIRNLocations.Items[j+1] := pieces(s, '^', 1, 3) + '^' + TC_DGSR_DENY;
                         TRemoteSite(Items[j]).Selected := false;
                         Continue;
                       end;
          end; // case
        end; //for
      end; //with
    end;
  end else begin
    if iIndex > 0 then begin
      iCur := iIndex - iAll;
      TRemoteSite(RemoteSites.SiteList[iCur]).Selected := lstCIRNLocations.Checked[iIndex];
      if lstCIRNLocations.Checked[iIndex] = true then begin
        with RemoteSites.SiteList do begin
          Screen.Cursor := crAppStart;  //kt 9/11 was crHourGlass;
          //CheckRemotePatient(aMsg, Patient.DFN + ';' + Patient.ICN,TRemoteSite(Items[iCur]).SiteID,  AccessStatus);
          Screen.Cursor := crDefault;
          aMsg := aMsg + ' at site: ' + TRemoteSite(Items[iCur]).SiteName;
          s := lstCIRNLocations.Items[iIndex];
          lstCIRNLocations.Items[iIndex] := pieces(s, '^', 1, 3);
          case AccessStatus of
            DGSR_FAIL: begin
                         if piece(aMsg,':',1) = 'RPC name not found at site' then begin//Allow for backward compatibility
                           lstCIRNLocations.Checked[iIndex] := true;
                           TRemoteSite(RemoteSites.SiteList[iCur]).ReportClear;
                           TRemoteSite(RemoteSites.SiteList[iCur]).LabClear;
                           TRemoteSite(Items[iCur]).Selected := true;
                         end else begin
                           InfoBox(aMsg, TC_DGSR_ERR, MB_OK);
                           lstCIRNLocations.Checked[iIndex] := false;
                           lstCIRNLocations.Items[iIndex] := pieces(s, '^', 1, 3) + '^' + TC_DGSR_ERR;
                           TRemoteSite(Items[iCur]).Selected := false;
                         end;
                       end;
            DGSR_NONE: begin
                         lstCIRNLocations.Checked[iIndex] := true;
                         TRemoteSite(RemoteSites.SiteList[iCur]).ReportClear;
                         TRemoteSite(RemoteSites.SiteList[iCur]).LabClear;
                         TRemoteSite(Items[iCur]).Selected := true;
                       end;
            DGSR_SHOW: begin
                         InfoBox(AMsg, TC_DGSR_SHOW, MB_OK);
                         lstCIRNLocations.Checked[iIndex] := true;
                         TRemoteSite(RemoteSites.SiteList[iCur]).ReportClear;
                         TRemoteSite(RemoteSites.SiteList[iCur]).LabClear;
                         TRemoteSite(Items[iCur]).Selected := true;
                       end;
            DGSR_ASK:  if InfoBox(AMsg + TX_DGSR_YESNO, TC_DGSR_SHOW, MB_YESNO or MB_ICONWARNING or MB_DEFBUTTON2) = IDYES then begin
                         lstCIRNLocations.Checked[iIndex] := true;
                         TRemoteSite(RemoteSites.SiteList[iCur]).ReportClear;
                         TRemoteSite(RemoteSites.SiteList[iCur]).LabClear;
                         TRemoteSite(Items[iCur]).Selected := true;
                       end else begin
                         lstCIRNLocations.Checked[iIndex] := false;
                         lstCIRNLocations.Items[iIndex] := pieces(s, '^', 1, 3) + '^' + TC_DGSR_SHOW;
                       end;
            else       begin
                         InfoBox(AMsg, TC_DGSR_DENY, MB_OK);
                         lstCIRNLocations.Checked[iIndex] := false;
                         lstCIRNLocations.Items[iIndex] := pieces(s, '^', 1, 3) + '^' + TC_DGSR_DENY;
                         TRemoteSite(Items[iCur]).Selected := false;
                       end;
          end; //case
          with frmReports do begin
            if piece(uRemoteType,'^',1) = '1' then begin
              if not(piece(uRemoteType,'^',2) = 'V') then begin
                TabControl1.Visible := true;
                pnlRightTop.Height := lblTitle.Height + TabControl1.Height;
              end;
            end;
          end;
          with frmLabs do begin
            if piece(uRemoteType,'^',1) = '1' then begin
              if not(piece(uRemoteType,'^',2) = 'V') then begin
                TabControl1.Visible := true;
                pnlRightTop.Height := lblTitle.Height + TabControl1.Height;
              end;
            //if lstReports.ItemIndex > -1 then
            //  if piece(lstReports.Items[lstReports.ItemIndex],'^',3) = '1' then
            //    if not(piece(lstReports.Items[lstReports.ItemIndex],'^',5) = 'V') then
            //      TabControl1.Visible := true;
            end;
          end; //with
        end; //with
      end; //if lstCIRNLocations.Checked[iIndex] = true
    end; //if iIndex > 0
  end;


  with RemoteSites.SiteList do begin
    for j := 0 to Count - 1 do begin
      if TRemoteSite(Items[j]).Selected then begin
        frmReports.TabControl1.Tabs.AddObject(TRemoteSite(Items[j]).SiteName,
                                              TRemoteSite(Items[j]));
        frmLabs.TabControl1.Tabs.AddObject(TRemoteSite(Items[j]).SiteName,
                                           TRemoteSite(Items[j]));
      end;
    end;
  end;
  //uReportID, uLabRepID = Report ID's set when report is selected (from file 101.24)
  //kt //codex original --> if not(Piece(uReportID,':',1) = 'OR_VWAL')
  if not(Piece(frmReports.uReportID,':',1) = 'OR_VWAL') //kt //codex 11/17/26
    //kt //codex original --> and not(Piece(uReportID,':',1) = 'OR_VWRX')
    and not(Piece(frmReports.uReportID,':',1) = 'OR_VWRX') //kt //codex 11/17/26
    //kt //codex original --> and not(Piece(uReportID,':',1) = 'OR_VWVS')
    and not(Piece(frmReports.uReportID,':',1) = 'OR_VWVS') //kt //codex 11/17/26
    and (frmReports.tvReports.SelectionCount > 0) then frmReports.tvReportsClick(self);
  if not(uLabRepID = '6:GRAPH') and not(uLabRepID = '5:WORKSHEET')
    and not(uLabRepID = '4:SELECTED TESTS BY DATE')
    and (frmLabs.tvReports.SelectionCount > 0) then frmLabs.tvReportsClick(self);
  //if frmLabs.lstReports.ItemIndex > -1 then frmLabs.ExtlstReportsClick(self, true);
  StatusText('');
end;

procedure TfrmFrame.popCIRNCloseClick(Sender: TObject);
begin
  lstCIRNLocations.Visible := False;
  lstCirnLocations.SendToBack;
  pnlCIRN.BevelOuter := bvRaised;
end;

procedure TfrmFrame.popCIRNSelectAllClick(Sender: TObject);
begin
  lstCIRNLocations.ItemIndex := 0;
  lstCIRNLocations.Checked[0] := true;
  lstCIRNLocations.OnClick(Self);
end;

procedure TfrmFrame.popCIRNSelectNoneClick(Sender: TObject);
begin
  lstCIRNLocations.ItemIndex := 0;
  lstCIRNLocations.Checked[0] := false;
  lstCIRNLocations.OnClick(Self);
end;

procedure TfrmFrame.mnuFilePrintSetupClick(Sender: TObject);
var
  CurrPrt: string;
begin
  CurrPrt := SelectDevice(Self, Encounter.Location, True, 'Print Device Selection');
  User.CurrentPrinter := Piece(CurrPrt, U, 1);
end;

procedure TfrmFrame.lstCIRNLocationsChange(Sender: TObject);
begin
  {if lstCIRNLocations.ItemIndex > 0 then
    if (lstCIRNLocations.Selected[lstCIRNLocations.ItemIndex] = true) and (uUpdateStat = false) then
      if not (piece(lstCIRNLocations.Items[1],'^',1) = '0') then
        lstCIRNLocations.OnClick(nil);
  // Causing Access Violations}
end;

procedure TfrmFrame.LabInfo1Click(Sender: TObject);
begin
  ExecuteLabInfo;
end;

procedure TfrmFrame.mnuFileNotifRemoveClick(Sender: TObject);
const
  TC_REMOVE_ALERT  = 'Remove Current Alert';
  TX_REMOVE_ALERT1 = 'This action will delete the alert you are currently processing; the alert will ' + CRLF +
        'disappear automatically when all orders have been acted on, but this action may' + CRLF +
        'be used to remove the alert if some orders are to be left unchanged.' + CRLF + CRLF +
        'Your ';
  TX_REMOVE_ALERT2 = ' alert for ';
  TX_REMOVE_ALERT3 = ' will be deleted!' + CRLF + CRLF + 'Are you sure?';
var
  AlertMsg, AlertType: string;

  procedure StopProcessingNotifs;
  begin
    Notifications.Clear;
    FNextButtonActive := False;
    stsArea.Panels[2].Bevel := pbLowered;
    mnuFileNext.Enabled := False;
    mnuFileNotifRemove.Enabled := False;
  end;

begin
  if not Notifications.Active then Exit;
  case Notifications.Followup of
    NF_MEDICATIONS_EXPIRING_INPT    : AlertType := 'Expiring Medications';
    NF_MEDICATIONS_EXPIRING_OUTPT   : AlertType := 'Expiring Medications';
    NF_ORDER_REQUIRES_ELEC_SIGNATURE: AlertType := 'Unsigned Orders';
    NF_FLAGGED_ORDERS               : AlertType := 'Flagged Orders (for clarification)';
    NF_UNVERIFIED_MEDICATION_ORDER  : AlertType := 'Unverified Medication Order';
    NF_UNVERIFIED_ORDER             : AlertType := 'Unverified Order';
    NF_FLAGGED_OI_EXP_INPT          : AlertType := 'Flagged Orderable Item (INPT)';
    NF_FLAGGED_OI_EXP_OUTPT         : AlertType := 'Flagged Orderable Item (OUTPT)';
  else
    Exit;
  end;
  AlertMsg := TX_REMOVE_ALERT1 + AlertType + TX_REMOVE_ALERT2 + Patient.Name + TX_REMOVE_ALERT3;
  if InfoBox(AlertMsg, TC_REMOVE_ALERT, MB_YESNO) = ID_YES then begin
    Notifications.DeleteForCurrentUser;
    Notifications.Next;   // avoid prompt if no more alerts selected to process  {v14a RV}
    if Notifications.Active then begin
      if (InfoBox(TX_NOTIF_STOP, TC_NOTIF_STOP, MB_YESNO) = ID_NO) then begin
        Notifications.Prior;
        mnuFileNextClick(Self);
      end else begin
        StopProcessingNotifs;
      end;
    end else begin
      StopProcessingNotifs;
    end;
  end;
end;

procedure TfrmFrame.mnuToolsOptionsClick(Sender: TObject);
// personal preferences - changes may need to be applied to chart
var
  i: integer;
begin
  i := 0;
  DialogOptions(i);
end;

procedure TfrmFrame.mnuUploadImagesClick(Sender: TObject);
begin
  inherited;
  TurnOnUploads := True;
end;

procedure TfrmFrame.LoadUserPreferences;
begin
  LoadSizesForUser;
  GetUserTemplateDefaults(TRUE);
end;

procedure TfrmFrame.SaveUserPreferences;
begin
  SaveSizesForUser;         // position & size settings
  SaveUserTemplateDefaults;
end;

procedure TfrmFrame.sbtnFontChangeClick(Sender: TObject);
//kt added entire function 4/28/21
//Input: It is expected that the TSpeedButtons that have this as OnClick event handler
//       will have .tag property with value of -1, 0, or 1
type
  TSizeMode = (smSmaller=-1, smNormal=0, smLarger=1);
const
  //kt //codex original --> NUM_SIZES = 5;
  NUM_SIZES = 6;  //kt //codex 9/3/26
  //kt //codex original --> ALLOWED_SIZES : array[1..NUM_SIZES] of integer = (8, 10, 12, 14, 18);
  ALLOWED_SIZES : array[1..NUM_SIZES] of integer = (8, 10, 12, 14, 18, 24);  //kt //codex 9/3/26
var
  ATag              : integer;
  SizeMode          : TSizeMode;
  i                 : integer;
  SizeIdx           : integer;
  CurSize, NewSize  : integer;
  FakeMenuItem      : TMenuItem;

begin
  inherited;
  ATag := TSpeedButton(Sender).Tag;
  if (ATag < -1) or (ATag > 1) then exit; //shouldn't happen.
  SizeMode := TSizeMode(ATag);
  CurSize := MainFontSize();
  NewSize := 0;
  SizeIdx := -1;
  for i := 1 to NUM_SIZES do begin
    if ALLOWED_SIZES[i] <> CurSize then continue;
    SizeIdx := i;
    break;
  end;
  if SizeIdx = -1 then exit;  //shouldn't happen.
  case SizeMode of
    smSmaller : begin
                  Dec(SizeIdx);
                  if SizeIdx < 1 then exit;
                  NewSize := ALLOWED_SIZES[SizeIdx];
                end;
    smNormal  : NewSize := TMGInitialFontSize;
    smLarger  : begin
                   Inc(SizeIdx);
                   if SizeIdx > NUM_SIZES then exit;
                   NewSize := ALLOWED_SIZES[SizeIdx];
                end;
  end; {case}
  FakeMenuItem := TMenuItem.Create(Self);
  try
    FakeMenuItem.Tag := NewSize;
    mnuFontSizeClick(FakeMenuItem);
  finally
    FakeMenuItem.Free;
  end;
end;

procedure TfrmFrame.mnuFileRefreshClick(Sender: TObject);
begin
  if frmNotes.NonModalEncounterDialogActive() then exit; //kt 5/23/23  
  FRefreshing := TRUE;
  try
    mnuFileOpenClick(Self);
  finally
    FRefreshing := FALSE;
    OrderPrintForm := FALSE;
  end;
end;

procedure TfrmFrame.AppActivated(Sender: TObject);
begin
  if assigned(FOldActivate) then begin
    FOldActivate(Sender);
  end;
  SetActiveWindow(Application.Handle);
  if ScreenReaderSystemActive and assigned(Patient) and (Patient.Name <> '') and (Patient.Status <> '') then begin
    SpeakTabAndPatient;
  end;
end;

// close Treatment Factor hint window if alt-tab pressed.
procedure TfrmFrame.AppDeActivated(Sender: TObject);
begin
  if FRVTFhintWindowActive then begin
    FRVTFHintWindow.ReleaseHandle;
    FRVTFHintWindowActive := False;
  end else if FOSTFHintWndActive then begin
    FOSTFhintWindow.ReleaseHandle;
    FOSTFHintWndActive := False ;
  end;
  if FHintWinActive then begin   // graphing - hints on values
    FHintWin.ReleaseHandle;
    FHintWinActive := false;
  end;
end;

function TfrmFrame.PageName(APage : TFrmPage) : string;
//kt-tabs Added entire function 1/16/23
var i : integer;
begin
  Result := '';
  i := FfrmPagesList.IndexOfObject(APage);
  if i > -1 then Result := FfrmPagesList.Strings[i];
end;


//kt //codex original --> procedure TfrmFrame.CreateTab(ASide: TTabPageSide; APageID: integer; ALabel: string; visible : boolean = true);  //kt-tabs
procedure TfrmFrame.CreateTab(ASide: TTabPageSide; APageID: integer; ALabel: string; AColor: TColor; visible : boolean = true); //kt //codex 12/31/26
//note: This is overloaded version of code below. Later combine to avoid duplicate code
var HolderPanel : TPanel;        //kt-tabs
    ATabPage : TTabControl;      //kt-tabs
    APageSide: TTabPageSide;     //kt-tabs
begin
  if (APageID = CT_SURGERY) and (ShowSurgeryTab = false) then exit;  //kt added
  HolderPanel := PnlPages[ASide]; //kt-tabs
  if not assigned(FfrmPagesList) then FfrmPagesList := TStringList.Create; //kt-tabs
  case APageID of
    CT_PROBLEMS : begin
                    frmProblems := TfrmProblems.Create(Self);
                    frmProblems.Parent := HolderPanel;
                    FfrmPagesList.AddObject(frmProblems.Name, frmProblems);  //kt-tabs
                  end;
    {//kt 8/24/26
    CT_MEDS     : begin
                    frmMeds := TfrmMeds.Create(Self);
                    frmMeds.Parent := HolderPanel;
                    frmMeds.InitfMedsSize;
                    FfrmPagesList.AddObject(frmMeds.Name, frmMeds);     //kt-tabs
                  end;
    }
    CT_ORDERS   : begin
                    frmOrders := TfrmOrders.Create(Self);
                    frmOrders.Parent := HolderPanel;
                    FfrmPagesList.AddObject(frmOrders.Name, frmOrders);  //kt-tabs
                  end;
    CT_HP       : begin
                    // not yet
                  end;
    CT_NOTES    : begin
                    frmNotes := TfrmNotes.Create(Self);
                    frmNotes.Parent := HolderPanel;
                    //kt Note: The following two lines must be done **AFTER**
                    //         the assigment of Parent to HolderPanel.  Otherwise
                    //         the ActiveX object looses its attachement point
                    //         or something and the document objects turns nil.
                    frmNotes.HtmlViewer.Loaded;  //kt 9/11
                    frmNotes.HtmlEditor.Loaded;  //kt 9/11
                    FfrmPagesList.AddObject(frmNotes.Name, frmNotes);   //kt-tabs
                  end;
    CT_CONSULTS : begin
                    frmConsults := TfrmConsults.Create(Self);
                    frmConsults.Parent := HolderPanel;
                    FfrmPagesList.AddObject(frmConsults.Name, frmConsults);   //kt-tabs
                  end;
    {//kt 8/24/26
    CT_DCSUMM   : begin
                    frmDCSumm := TfrmDCSumm.Create(Self);
                    frmDCSumm.Parent := HolderPanel;
                    FfrmPagesList.AddObject(frmDCSumm.Name, frmDCSumm);  //kt-tabs
                  end;
    }
    CT_LABS     : begin
                    frmLabs := TfrmLabs.Create(Self);
                    frmLabs.Parent := HolderPanel;
                    FfrmPagesList.AddObject(frmLabs.Name, frmLabs);  //kt-tabs
                  end;
    CT_REPORTS  : begin
                    frmReports := TfrmReports.Create(Self);
                    frmReports.Parent := HolderPanel;
                    FfrmPagesList.AddObject(frmReports.Name, frmReports);  //kt-tabs
                  end;
    CT_IMAGING  : begin //kt //codex 11/17/26
                    frmImagingReports := TfrmReports.Create(nil); //kt //codex 11/17/26
                    frmImagingReports.Name := 'frmImagingReports'; //kt //codex 11/17/26
                    frmImagingReports.ConfigureImagingMode; //kt //codex 11/17/26
                    frmImagingReports.Parent := HolderPanel; //kt //codex 11/17/26
                    FfrmPagesList.AddObject(frmImagingReports.Name, frmImagingReports); //kt //codex 11/17/26
                  end; //kt //codex 11/17/26
    CT_SURGERY  : begin
                    frmSurgery := TfrmSurgery.Create(Self);
                    frmSurgery.Parent := HolderPanel;
                    FfrmPagesList.AddObject(frmSurgery.Name, frmSurgery);   //kt-tabs
                  end;
    CT_COVER    : begin
                    frmCover := TfrmCover.Create(Self);
                    frmCover.Parent := HolderPanel;
                    FfrmPagesList.AddObject(frmCover.Name, frmCover);  //kt-tabs
                  end;
    CT_IMAGES  : begin                                                //kt 9/11
                    frmImages := TfrmImages.Create(Self);             //kt 9/11
                    frmImages.Parent := HolderPanel;                  //kt 9/11
                    FfrmPagesList.AddObject(frmImages.Name, frmImages);      //kt-tabs
                  end;                                                //kt 9/11
    CT_MAILBOX : begin                                                //kt 9/11
                    frmMailbox := TfrmMailbox.Create(Self);           //kt 9/11
                    frmMailbox.Parent := HolderPanel;                 //kt 9/11
                    FfrmPagesList.AddObject(frmMailbox.Name, frmMailbox);   //kt-tabs
                  end;
    CT_DASHBOARD : begin                                                //kt 9/11
                    frmDashboard := TfrmDashboard.Create(Self);         //kt 9/11
                    frmDashboard.Parent := HolderPanel;                 //kt 9/11
                    FfrmPagesList.AddObject(frmDashboard.Name, frmDashboard);   //kt-tabs
                  end;
    CT_POPHEALTH : begin                                                //kt 9/11
                    frmPopHealth := TfrmPopHealth.Create(Self);         //kt 9/11
                    frmPopHealth.Parent := HolderPanel;                 //kt 9/11
                    FfrmPagesList.AddObject(frmPopHealth.Name, frmPopHealth);   //kt-tabs
                  end;                                                                 //kt 9/11
    CT_TOPICS : begin                                                   //kt //codex 9/14/26
                    frmTopics := TfrmTopics.Create(Self);              //kt //codex 9/14/26
                    frmTopics.Parent := HolderPanel;                    //kt //codex 9/14/26
                    FfrmPagesList.AddObject(frmTopics.Name, frmTopics); //kt //codex 9/14/26
                  end;                                                   //kt //codex 9/14/26
    CT_TABLEDATA: begin //kt //codex 12/20/26
                    frmTableData := TfrmTableData.Create(Self); //kt //codex 12/20/26
                    frmTableData.PageID := CT_TABLEDATA; //kt //codex 12/20/26
                    frmTableData.Parent := HolderPanel; //kt //codex 12/20/26
                    FfrmPagesList.AddObject(frmTableData.Name, frmTableData); //kt //codex 12/20/26
                  end; //kt //codex 12/20/26
    CT_NOTEMEDS: begin //kt //codex 12/21/26
                   frmNoteMeds := TfrmTableData.Create(nil); //kt //codex 12/21/26
                   frmNoteMeds.Name := 'frmNoteMeds'; //kt //codex 12/21/26
                   InsertComponent(frmNoteMeds); //kt //codex 12/21/26
                   frmNoteMeds.PageID := CT_NOTEMEDS; //kt //codex 12/21/26
                   frmNoteMeds.Parent := HolderPanel; //kt //codex 12/21/26
                   FfrmPagesList.AddObject(frmNoteMeds.Name, frmNoteMeds); //kt //codex 12/21/26
                 end; //kt //codex 12/21/26
    CT_RXHISTORY : begin  //kt //codex 11/2/26
                    frmRxHistory := TfrmRxHistory.Create(Self);  //kt //codex 11/2/26
                    frmRxHistory.Parent := HolderPanel;  //kt //codex 11/2/26
                    FfrmPagesList.AddObject(frmRxHistory.Name, frmRxHistory);  //kt //codex 11/2/26
                  end;  //kt //codex 11/2/26
    {//kt 8/24/26
    CT_WEBTAB1..CT_LAST_WEBTAB : begin                                //kt 9/11
                    TempFrmWebTab := TfrmWebTab.Create(Self);         //kt 9/11
                    TempFrmWebTab.Parent := HolderPanel;              //kt 9/11
                    Application.ProcessMessages;                      //kt 8/5/17
                    //12/6/22 TempFrmWebTab.WebBrowser.Loaded;        //kt 8/5/17
                    TempFrmWebTab.NagivateTo('about:blank');          //kt 8/5/17
                    FfrmPagesList.AddObject(TempFrmWebTab.Name, TempFrmWebTab);    //kt-tabs
                    WebTabsList[APageID-CT_WEBTAB1] := TempFrmWebTab;  //kt 9/11
                  end;                                                //kt 9/11
    }
    else {case}
      Exit;
  end; {case}

  if Visible then for APageSide := tpsLeft to tpsRight do begin  //insert all tabs into both tab controllers.       //kt-tabs
    //kt //codex original -->     //only allow specified tabs to be on right side.
    //kt //codex original -->     if (APageSide = tpsRight )and not (APageID in [CT_DASHBOARD,
    //kt //codex original -->                                                    CT_COVER,
    //kt //codex original -->                                                    CT_PROBLEMS,
    //kt //codex original -->                                                    //CT_MEDS,
    //kt //codex original -->                                                    CT_ORDERS,
    //kt //codex original -->                                                    CT_NOTES, //kt //codex 11/20/26
    //kt //codex original -->                                                    CT_LABS,
    //kt //codex original -->                                                    CT_REPORTS,   //kt //codex 9/14/26
    //kt //codex original -->                                                    CT_IMAGING,   //kt //codex 11/17/26
    //kt //codex original -->                                                    CT_TOPICS,    //kt //codex 9/14/26
    //kt //codex original -->                                                    CT_RXHISTORY  //kt //codex 11/2/26
    //kt //codex original -->                                                    //CT_WEBTAB1,
    //kt //codex original -->                                                    //CT_WEBTAB2,
    //kt //codex original -->                                                    //CT_WEBTAB3]
    //kt //codex original -->                                                    ])  then continue;
    if (APageSide = tpsRight) and (APageID = CT_NOTES) then begin //kt //codex 11/24/26
      {NOTE: We spent a long time debugging to find the following:
           When frmNotes is changed from left to right side, it changes the .Parent from one tabsheet to the other
           In the background, when a parent is changed, it is initially removed, then the new value is set.
           When the parent is set to nil, then all the controls are deleted by Delphi code.
           Then, with the new parent, it attempts to recreate them.
           The problem is that the original TTreeView is a TORTreeView, filled with TORTreeNodes.  But after
           Delphi "automagically" recreates it, it instantiates only a plain TTreeView with plain TTreeNodes,
           and the .datastring and other data gets lost and it doesn't work.  Why it does this is annoying
           and mysterious.  But to avoid the problem, I will just prevent frmNotes from switching sides.
      }
      Continue; //kt //codex 11/24/26
    end; //kt //codex 11/24/26
    ATabPage := FTabPages[APageSide];
    FTabList[APageSide].AddObject(IntToStr(APageID), pointer(ATabPage.Tabs.Count)); //   .Add(IntToStr(ATabID));
    ATabPage.Tabs.Add(ALabel);
    ATabPage.TabIndex := 0;
  end;
  //kt //codex original --> TabColorsList.Add(IntToStr(APageID)); //kt 9/11
  TabColorsList.AddObject(IntToStr(APageID), TObject(NativeInt(AColor))); //kt //codex 12/31/26
end;


procedure TfrmFrame.LoadTabColors(ColorsList : TStringList);
//kt 9/11 added
var i : integer;
    sValue : string;
    value : longword;
    DefColor : integer;
const
  DEF_COLORS : array[0..12] of integer =
    (65535,
     255,
     33023,
     16711935,
     65280,
     65535,
     65535,
     8388736,
     16776960,
     16512,
     65535,
     65535,
     65535 );
begin
  value :=0;
  TabColorsEnabled := uTMGOptions.ReadBool('TAB_COLORS ENABLE',true);
  for i := 0 to ColorsList.Count-1 do begin
    if i <= 11 then DefColor := DEF_COLORS[i]
    else DefColor := ($00FFFF);
    sValue := uTMGOptions.ReadString('Tab '+IntToStr(i)+' Color',inttostr(DefColor));
    try
      value := StrToInt(sValue)
    except
      on EConvertError do value := $00FFFF;
    end;
    ColorsList.Objects[i] := pointer(value);
  end;
end;

procedure TfrmFrame.SaveTabColors(ColorsList : TStringList);
//kt 9/11 added
var i : integer;
begin
  for i := 0 to ColorsList.Count-1 do begin
    uTMGOptions.WriteInteger('Tab '+IntToStr(i)+' Color',longword(ColorsList.Objects[i]));
  end;
  uTMGOptions.WriteBool('TAB_COLORS ENABLE',TabColorsEnabled); //kt 8/09
end;

procedure TfrmFrame.ShowHideChartTabMenus(AMenuItem: TMenuItem);
var
  i: integer;
  APageID : TPageID;
begin
  for i := 0 to AMenuItem.Count - 1 do begin
    APageID := AMenuItem.Items[i].Tag;  //values for .Tag are the same as CT_COVER, CT_PROBLEMS, etc., defined in uConst.pas
    AMenuItem.Items[i].Visible := TabExists(APageID);
  end;
end;

function TfrmFrame.TabExists(APageID: TPageID): boolean;
begin
  Result := (FTabList[tpsLeft].IndexOf(IntToStr(APageID))  > -1) or
            (FTabList[tpsRight].IndexOf(IntToStr(APageID)) > -1);
end;

procedure TfrmFrame.ReportsOnlyDisplay;
begin
  // Configure "Edit" menu:
  menuHideAllBut(mnuEdit, mnuEditPref);     // Hide everything under Edit menu except Preferences.
  menuHideAllBut(mnuEditPref, Prefs1); // Hide everything under Preferences menu except Fonts.

  // Remaining pull-down menus:
  mnuView.visible := false;
  mnuFileRefresh.visible := false;
  mnuFileEncounter.visible := false;
  mnuFileReview.visible := false;
  mnuFileNext.visible := false;
  mnuFileNotifRemove.visible := false;
  mnuHelpBroker.visible := false;
  mnuHelpLists.visible := false;
  mnuHelpSymbols.visible := false;

  // Top panel components:
  pnlVisit.hint := 'Provider/Location';
  pnlVisit.onMouseDown := nil;
  pnlVisit.onMouseUp := nil;

  // Forms for other tabs:
  frmCover.visible := false;
  //kt //codex original --> frmProblems.visible := false;
  if Assigned(frmProblems) then begin  //kt //codex 12/16/26
    frmProblems.visible := false;  //kt //codex 12/16/26
  end;  //kt //codex 12/16/26
  //kt //codex original --> frmMeds.visible := false;
  if Assigned(frmMeds) then frmMeds.visible := false;  //kt //codex 8/25/26
  frmOrders.visible := false;
  frmNotes.visible := false;
  frmConsults.visible := false;
  //kt //codex original --> frmDCSumm.visible := false;
  if Assigned(frmDCSumm) then frmDCSumm.visible := false;  //kt //codex 8/25/26
  if Assigned(frmSurgery) then
    frmSurgery.visible := false;
  frmLabs.visible := false;

  // Other tabs (so to speak):
  FTabPages[tpsLeft].tabs.clear;
  FTabPages[tpsRight].tabs.clear;
  FTabPages[tpsLeft].tabs.add('Reports');
end;

procedure TfrmFrame.UpdatePtInfoOnRefresh;
var
  tmpDFN: string;
begin
  tmpDFN := Patient.DFN;
  Patient.Clear;
  Patient.DFN := tmpDFN;
  uCore.TempEncounterLoc := 0;  //hds7591  Clinic/Ward movement.
  uCore.TempEncounterLocName := ''; //hds7591  Clinic/Ward movement.
  uCore.TempEncounterText := '';
  uCore.TempEncounterDateTime := 0;
  uCore.TempEncounterVistCat := #0;
  if (not FRefreshing) and (FReviewClick = false) then DoNotChangeEncWindow := false;
  if (FPrevInPatient and Patient.Inpatient) then begin                //transfering inside hospital
    if FReviewClick = True then begin
      ucore.TempEncounterLoc := Encounter.Location;
      uCore.TempEncounterLocName := Encounter.LocationName;
      uCore.TempEncounterText := Encounter.LocationText;
      uCore.TempEncounterDateTime := Encounter.DateTime;
      uCore.TempEncounterVistCat := Encounter.VisitCategory;
    end else if (patient.Location <> encounter.Location) and (OrderPrintForm = false) then begin
      frmPrintLocation.SwitchEncounterLoction(Encounter.Location, Encounter.locationName, Encounter.LocationText,
                                              Encounter.DateTime, Encounter.VisitCategory);
      DisplayEncounterText;
      exit;
    end else if (patient.Location <> encounter.Location) and (OrderPrintForm = True) then begin
      OrderPrintForm := false;
      Exit;
    end;
    if orderprintform = false then Encounter.Location := Patient.Location;
  end else if (FPrevInPatient and (not Patient.Inpatient)) then begin     //patient was discharged
    Encounter.Inpatient := False;
    Encounter.Location := 0;
    FPrevInPatient := False;
    lblPtName.Caption := '';
    lblPtName.Caption := Patient.Name + Patient.NickName + Patient.Status; //CQ #17491: Refresh patient status indicator in header bar on discharge.     //TMG added nickname 8/29/22
  end else if ((not FPrevInPatient) and Patient.Inpatient) then begin     //patient was admitted
    Encounter.Inpatient := True;
    uCore.TempEncounterLoc := Encounter.Location;  //hds7591  Clinic/Ward movement.
    uCore.TempEncounterLocName := Encounter.LocationName; //hds7591  Clinic/Ward movement.
    uCore.TempEncounterText := Encounter.LocationText;
    uCore.TempEncounterDateTime := Encounter.DateTime;
    uCore.TempEncounterVistCat := Encounter.VisitCategory;
    lblPtName.Caption := '';
    lblPtName.Caption := Patient.Name + Patient.NickName + Patient.Status; //CQ #17491: Refresh patient status indicator in header bar on admission.    //tmg added nickanem 8/29/22
    if (FReviewClick = False) and (encounter.Location <> patient.Location) and (OrderPrintForm = false) then begin
      frmPrintLocation.SwitchEncounterLoction(Encounter.Location, Encounter.locationName, Encounter.LocationText,
                                            Encounter.DateTime, Encounter.VisitCategory);
      //agp values are reset depending on the user process
      uCore.TempEncounterLoc := 0;  //hds7591  Clinic/Ward movement.
      uCore.TempEncounterLocName := ''; //hds7591  Clinic/Ward movement.
      uCore.TempEncounterText := '';
      uCore.TempEncounterDateTime := 0;
      uCore.TempEncounterVistCat := #0;
    end else if OrderPrintForm = false then begin
      Encounter.Location := Patient.Location;
      Encounter.DateTime := Patient.AdmitTime;
      Encounter.VisitCategory := 'H';
    end;
    FPrevInPatient := True;
  end;
  //if User.IsProvider then Encounter.Provider := ;
  DisplayEncounterText;
end;

procedure TfrmFrame.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  NewTabIndex: integer;
begin
  inherited;
  //if (GetKeyState(VK_LWIN)<0) and (Key=91) then begin

  FCtrlTabUsed := FALSE;
  //CQ2844: Toggle Remote Data button using Alt+R
   case Key of
     82,114:  if (ssAlt in Shift) then
                 frmFrame.pnlCIRNClick(Sender);
     //83,115:      if (ssCtrl in Shift) then  //kt tmg added 10/9/23
     //            menuPatientTaskClick(Sender);
     end;

  if (Key = VK_TAB) then begin
    if (ssCtrl in Shift) then begin
      FCtrlTabUsed := TRUE;
      if not (ActiveControl is TCustomMemo) or not TMemo(ActiveControl).WantTabs then begin
        NewTabIndex := tabPage.TabIndex;
        if ssShift in Shift then begin
          dec(NewTabIndex)
        end else begin
          inc(NewTabIndex);
        end;
        if NewTabIndex >= tabPage.Tabs.Count then begin
          dec(NewTabIndex,tabPage.Tabs.Count)
        end else if NewTabIndex < 0 then begin
          inc(NewTabIndex,tabPage.Tabs.Count);
        end;
        tabPage.TabIndex := NewTabIndex;
        tabPageChange(tabPage);
        Key := 0;
      end;
    end;
  end;
end;

procedure TfrmFrame.FormActivate(Sender: TObject);
var Location: string;
begin
  //kt begin mod ------------------
  //if PersonHasKey(user.DUZ,'VEFA ADT ACCESS') then begin
  //  mnuADT.enabled := True;
  //end else begin
   // mnuADT.enabled := false;
  //end;
  //Location := uTMGOptions.ReadString('SpecialLocation','');
  Location := TMGSpecialLocation;  //kt 10/15
  if Location='INTRACARE' then begin  //kt 9/11
    mnuPrintAdmissionLabel.Visible := True;                      //kt 9/11
    mnuADT.visible := True;                                    //kt 9/11
    mnuBillableItems.visible := False;
  end else begin                                               //kt 9/11
    mnuPrintAdmissionLabel.Visible := False;                     //kt 9/11
   // mnuADT.visible := False;                                   //kt 9/11
    mnuBillableItems.visible := True;
  end;
  if (Location='MSP') OR (Location='INTRACARE') then begin  //erx 2/14
    N2.Visible := true;
    eprescribing1.visible := true;
    eprescribing1.Enabled := True;
  end;
  if (Location='FPG') OR (Location='INTRACARE') then begin
    mnuChangeES.Visible := True;
  end else begin
    mnuChangeES.Visible := False;
  end;
  //kt end mod ------------------
  //kt-tabs mod
  if Assigned(FLastPages[tpsLeft]) then begin
    FLastPages[tpsLeft].FocusFirstControl;
  end;

end;

procedure TfrmFrame.pnlPrimaryCareEnter(Sender: TObject);
begin
  with Sender as TPanel do begin
    if (ControlCount > 0) and (Controls[0] is TSpeedButton) and (TSpeedButton(Controls[0]).Down) then begin
      BevelInner := bvLowered
    end else begin
      BevelInner := bvRaised;
    end;
  end;
end;

procedure TfrmFrame.pnlPrimaryCareExit(Sender: TObject);
var
  ShiftIsDown,TabIsDown : boolean;
begin
  with Sender as TPanel do begin
    BevelInner := bvNone;
    //Make the lstCIRNLocations act as if between pnlCIRN & pnlReminders
    //in the Tab Order
    if (lstCIRNLocations.CanFocus) then begin
      ShiftIsDown := Boolean(Hi(GetKeyState(VK_SHIFT)));
      TabIsDown := Boolean(Hi(GetKeyState(VK_TAB)));
      if TabIsDown then begin
        if (ShiftIsDown) and (Name = 'pnlReminders') then begin
          lstCIRNLocations.SetFocus
        end else if Not (ShiftIsDown) and (Name = 'pnlCIRN') then begin
          lstCIRNLocations.SetFocus;
        end;
      end;
    end;
  end;
end;

procedure TfrmFrame.pnlPatientClick(Sender: TObject);
begin
  Screen.Cursor := crHourglass; //wat cq 18425 added hourglass and disabled mnuFileOpen
  mnuFileOpen.Enabled := False;
  try
    pnlPatient.Enabled := false;
    ViewInfo(mnuViewDemo);
    pnlPatient.Enabled := true;
  finally
    Screen.Cursor := crDefault;
    mnuFileOpen.Enabled := True;
  end;
end;

procedure TfrmFrame.pnlVisitClick(Sender: TObject);
begin
  if frmNotes.NonModalEncounterDialogActive() then exit; //kt 5/23/23  
 //if (not User.IsReportsOnly) then // Reports Only tab.
 //  mnuFileEncounterClick(Self);
  ViewInfo(mnuViewVisits);
end;

procedure TfrmFrame.pnlPrimaryCareClick(Sender: TObject);
//begin
  //ReportBox(DetailPrimaryCare(Patient.DFN), 'Primary Care', True);
  //elh   3/20/17  ViewInfo(mnuViewPrimaryCare);
  
  procedure ParseOneLine(s : string; Lines : TStrings);
  var FMStr : string;
      TempS : string;
  begin
    FMStr := piece(s,'^',1);
    TempS := 'Note on ' + FormatFMDateTime('MM/DD/YY', MakeFMDateTime(FMStr));
    TempS := TempS + ' --> ';
    FMStr := piece(s,'^',2);
    if FMStr = '1' then FMStr := 'Inexact '
    else if FMStr = '-1' then FMStr := '??/??/??'
    else FMStr := FormatFMDateTime('MM/DD/YY', MakeFMDateTime(FMStr));
    TempS := TempS + 'followup due: ' + FMStr;
    //Lines.Add(TempS);
    TempS := TempS + '  "' + piece(s,'^',3) + '"';
    Lines.Add(TempS);
  end;

var i,j : integer;
    OneLine : String;
    frmMemoEdit: TfrmMemoEdit;

begin
  inherited;
  //MessageDlg('Here I can display info',mtInformation,[mbOK],0);
  frmMemoEdit := TfrmMemoEdit.Create(Self);
  frmMemoEdit.lblMessage.Caption := 'Upcoming appointment and follow up detail below.';
  frmMemoEdit.Caption := 'Upcoming appointment and follow up details.';
  //frmMemoEdit.memEdit.Lines.add('Upcoming appt information:');
  for j := 1 to NumPieces(lblPtCare.Caption,';') do begin
    frmMemoEdit.memEdit.Lines.add(piece(lblPtCare.Caption,';',j));
  end;
  frmMemoEdit.memEdit.Lines.add(' ');
  frmMemoEdit.memEdit.Lines.add('Follow up detail:');
  for i := Patient.DueInfo.Count - 1 downto 2 do begin
    OneLine := Patient.DueInfo.Strings[i];
    ParseOneLine(OneLine, frmMemoEdit.memEdit.Lines);
  end;
  if frmMemoEdit.memEdit.Lines.Count = 0 then begin
    frmMemoEdit.memEdit.Lines.Add('(No information to display)');
  end;
  frmMemoEdit.memEdit.ScrollBars := ssBoth;
  frmMemoEdit.memEdit.WordWrap := False;
  frmMemoEdit.ShowModal;
  FreeAndNil(frmMemoEdit);
end;

procedure TfrmFrame.pnlRemindersClick(Sender: TObject);
begin
  if(pnlReminders.tag = HAVE_REMINDERS) then begin
    ViewInfo(mnuViewReminders);
  end;
end;

procedure TfrmFrame.pnlPostingsClick(Sender: TObject);
begin
  ViewInfo(mnuViewPostings);
end;

//=========================== CCOW main changes ========================

procedure TfrmFrame.HandleCCOWError(AMessage: string);
begin
  {$ifdef DEBUG}
    ShowMsg(AMessage);
  {$endif}
  InfoBox(TX_CCOW_ERROR, TC_CCOW_ERROR, MB_ICONERROR or MB_OK);
  FCCOWInstalled := False;
  imgCCOW.Picture.BitMap.LoadFromResourceName(hInstance, 'BMP_CCOW_BROKEN');
  pnlCCOW.Hint := TX_CCOW_BROKEN;
  mnuFileResumeContext.Visible := True;
  mnuFileResumeContext.Enabled := False;
  mnuFileBreakContext.Visible := True;
  mnuFileBreakContext.Enabled := False;
  FCCOWError := True;
end;

function TfrmFrame.AllowCCOWContextChange(var CCOWResponse: UserResponse; NewDFN: string): boolean;
//kt made formatting changes.
var
  PtData : IContextItemCollection;
  PtDataItem2, PtDataItem3, PtDataItem4 : IContextItem;
  response : UserResponse;
  StationNumber: string;
  IsProdAcct: boolean;
begin
  Result := False;
  response := 0;
  try
    // Start a context change transaction
    if FCCOWInstalled then begin
      FCCOWError := False;
      imgCCOW.Picture.BitMap.LoadFromResourceName(hInstance, 'BMP_CCOW_CHANGING');
      pnlCCOW.Hint := TX_CCOW_CHANGING;
      try
        ctxContextor.StartContextChange();
      except
        on E: Exception do HandleCCOWError(E.Message);
      end;
      if FCCOWError then begin
        Result := False;
        Exit;
      end;
      // Set the new proposed context data.
      PtData := CoContextItemCollection.Create();
      StationNumber := User.StationNumber;
      IsProdAcct := User.IsProductionAccount;

      {$IFDEF CCOWBROKER}
      //IsProdAcct := RPCBrokerV.Login.IsProduction;  //not yet
      {$ENDIF}

      PtDataItem2 := CoContextItem.Create();
      PtDataItem2.Set_Name('Patient.co.PatientName');                // Patient.Name
      PtDataItem2.Set_Value(Piece(Patient.Name, ',', 1) + U + Piece(Patient.Name, ',', 2) + '^^^^');
      PtData.Add(PtDataItem2);

      PtDataItem3 := CoContextItem.Create();
      if not IsProdAcct then begin
        PtDataItem3.Set_Name('Patient.id.MRN.DFN_' + StationNumber + '_TEST')    // Patient.DFN
      end else begin
        PtDataItem3.Set_Name('Patient.id.MRN.DFN_' + StationNumber);             // Patient.DFN
      end;
      PtDataItem3.Set_Value(Patient.DFN);
      PtData.Add(PtDataItem3);

      if Patient.ICN <> '' then begin
        PtDataItem4 := CoContextItem.Create();
        if not IsProdAcct then begin
          PtDataItem4.Set_Name('Patient.id.MRN.NationalIDNumber_TEST')   // Patient.ICN
        end else begin
          PtDataItem4.Set_Name('Patient.id.MRN.NationalIDNumber');       // Patient.ICN
        end;
        PtDataItem4.Set_Value(Patient.ICN);
        PtData.Add(PtDataItem4);
      end;

      // End the context change transaction.
      FCCOWError := False;
      try
        response := ctxContextor.EndContextChange(true, PtData);
      except
        on E: Exception do HandleCCOWError(E.Message);
      end;
      if FCCOWError then begin
        HideEverything;
        Result := False;
        Exit;
      end;
    end else begin //response := urBreak;
      Result := True;
      Exit;
    end;

    CCOWResponse := response;
    if (response = UrCommit) then begin
      // New context is committed.
      //Show508Message('Response was Commit');
      mnuFileResumeContext.Enabled := False;
      mnuFileBreakContext.Enabled := True;
      FCCOWIconName := 'BMP_CCOW_LINKED';
      pnlCCOW.Hint := TX_CCOW_LINKED;
      imgCCOW.Picture.BitMap.LoadFromResourceName(hInstance, FCCOWIconName);
      Result := True;
    end else if (response = UrCancel) then begin
      // Proposed context change is canceled. Return to the current context.
      PtData.RemoveAll;
      mnuFileResumeContext.Enabled := False;
      mnuFileBreakContext.Enabled := True;
      imgCCOW.Picture.BitMap.LoadFromResourceName(hInstance, FCCOWIconName);
      Result := False;
    end else if (response = UrBreak) then begin
      // The contextor has broken the link by suspending.  This app should
      // update the Clinical Link icon, enable the Resume menu item, and
      // disable the Suspend menu item.
      PtData.RemoveAll;
      mnuFileResumeContext.Enabled := True;
      mnuFileBreakContext.Enabled := False;
      FCCOWIconName := 'BMP_CCOW_BROKEN';
      pnlCCOW.Hint := TX_CCOW_BROKEN;
      imgCCOW.Picture.BitMap.LoadFromResourceName(hInstance, FCCOWIconName);
      if Patient.Inpatient then begin
        Encounter.Inpatient := True;
        Encounter.Location := Patient.Location;
        Encounter.DateTime := Patient.AdmitTime;
        Encounter.VisitCategory := 'H';
      end;
      if User.IsProvider then Encounter.Provider := User.DUZ;
      SetupPatient;
      SelectChartTab(tpsLeft, User.InitialTab);
      Result := False;
    end;
  except
    on exc : EOleException do begin
      //Show508Message('EOleException: ' + exc.Message + ' - ' + string(exc.ErrorCode) );
      ShowMsg('EOleException: ' + exc.Message);
    end;
  end;
end;

procedure TfrmFrame.ctxContextorCanceled(Sender: TObject);
begin
  // Application should maintain its state as the current (existing) context.
  imgCCOW.Picture.BitMap.LoadFromResourceName(hInstance, FCCOWIconName);
end;

procedure TfrmFrame.ctxContextorPending(Sender: TObject;
  const aContextItemCollection: IDispatch);
var
  Reason, HyperLinkReason: string;
  PtChanged: boolean;
{$IFDEF CCOWBROKER}
  UserChanged: boolean;
{$ENDIF}
begin
  // If the app would lose data, or have other problems changing context at
  // this time, it should return a message using SetSurveyReponse. Note that the
  // user may decide to commit the context change anyway.
  //
  // if (cannot-change-context-without-a-problem) then
  //   contextor.SetSurveyResponse('Conditional accept reason...');
  if FCCOWBusy then begin
    Sleep(10000);
  end;

  FCCOWError := False;
  try
    CheckForDifferentPatient(aContextItemCollection, PtChanged);
{$IFDEF CCOWBROKER}
    CheckForDifferentUser(aContextItemCollection, UserChanged);
{$ENDIF}
  except
    on E: Exception do HandleCCOWError(E.Message);
  end;
  if FCCOWError then begin
    HideEverything;
    Exit;
  end;

{$IFDEF CCOWBROKER}
  if PtChanged or UserChanged then begin
{$ELSE}
  if PtChanged then begin
{$ENDIF}
    FCCOWContextChanging := True;
    imgCCOW.Picture.BitMap.LoadFromResourceName(hInstance, 'BMP_CCOW_CHANGING');
    pnlCCOW.Hint := TX_CCOW_CHANGING;
    AllowContextChangeAll(Reason);
  end;
  CheckHyperlinkResponse(aContextItemCollection, HyperlinkReason);
  Reason := HyperlinkReason + Reason;
  if Pos('COM_OBJECT_ACTIVE', Reason) > 0 then begin
    Sleep(12000)
  end else if Length(Reason) > 0 then begin
    ctxContextor.SetSurveyResponse(Reason)
  end else begin
    imgCCOW.Picture.BitMap.LoadFromResourceName(hInstance, 'BMP_CCOW_LINKED');
    pnlCCOW.Hint := TX_CCOW_LINKED;
  end;
  FCCOWContextChanging := False;
end;

procedure TfrmFrame.ctxContextorCommitted(Sender: TObject);
var
  Reason: string;
  PtChanged: boolean;
  i: integer;
begin
  // Application should now access the new context and update its state.
  FCCOWError := False;
  try
  {$IFDEF CCOWBROKER}
    with RPCBrokerV do if (WasUserDefined and IsUserCleared and (ctxContextor.CurrentContext.Present(CCOW_USER_NAME) = nil)) then begin   // RV 05/11/04
      Reason := 'COMMIT';
      if AllowContextChangeAll(Reason) then begin
        Close;
        Exit;
      end;
    end;
  {$ENDIF}
    CheckForDifferentPatient(ctxContextor.CurrentContext, PtChanged);
  except
    on E: Exception do HandleCCOWError(E.Message);
  end;
  if FCCOWError then begin
    HideEverything;
    Exit;
  end;
  if not PtChanged then exit;
  // HideEverything('Retrieving information - please wait....'); // v27 (pending) RV
  FCCOWDrivedChange := True;
  i := 0;
  while Length(Screen.Forms[i].Name) > 0 do begin
    if fsModal in Screen.Forms[i].FormState then begin
      Screen.Forms[i].ModalResult := mrCancel;
      i := i + 1;
    end else begin  // the fsModal forms always sequenced prior to the none-fsModal forms
      Break;
    end;
  end;
  Reason := 'COMMIT';
  if AllowContextChangeAll(Reason) then UpdateCCOWContext;
  FCCOWIconName := 'BMP_CCOW_LINKED';
  pnlCCOW.Hint := TX_CCOW_LINKED;
  imgCCOW.Picture.BitMap.LoadFromResourceName(hInstance, FCCOWIconName);
  // ShowEverything;    // v27 (pending) RV
end;

//function TfrmFrame.FindBestCCOWDFN(var APatientName: string): string;
function TfrmFrame.FindBestCCOWDFN: string;
var
  data: IContextItemCollection;
  anItem: IContextItem;
  StationNumber, tempDFN: string;
  IsProdAcct:  Boolean;

  procedure FindNextBestDFN;
  begin
    StationNumber := User.StationNumber;
    if IsProdAcct then begin
      anItem := data.Present('Patient.id.MRN.DFN_' + StationNumber)
    end else begin
      anItem := data.Present('Patient.id.MRN.DFN_' + StationNumber + '_TEST');
    end;
    if anItem <>  nil then tempDFN := anItem.Get_Value();
  end;

begin
  if uCore.User = nil then begin
    Result := '';
    exit;
  end;
  IsProdAcct := User.IsProductionAccount;
  {$IFDEF CCOWBROKER}
  //IsProdAcct := RPCBrokerV.Login.IsProduction;  //not yet
  {$ENDIF}
  // Get an item collection of the current context
  FCCOWError := False;
  try
    data := ctxContextor.CurrentContext;
  except
    on E: Exception do HandleCCOWError(E.Message);
  end;
  if FCCOWError then begin
    HideEverything;
    Exit;
  end;
  // Retrieve the ContextItem name and value as strings
  if IsProdAcct then begin
    anItem := data.Present('Patient.id.MRN.NationalIDNumber')
  end else begin
    anItem := data.Present('Patient.id.MRN.NationalIDNumber_TEST');
  end;
  if anItem <> nil then begin
    tempDFN := GetDFNFromICN(anItem.Get_Value());			 // "Public" RPC call
    if tempDFN = '-1' then FindNextBestDFN;
  end else begin
    FindNextBestDFN;
  end;
  Result := tempDFN;
(*  anItem := data.Present('Patient.co.PatientName');
  if anItem <> nil then APatientName := anItem.Get_Value();*)
  data := nil;
  anItem := nil;
end;

procedure TfrmFrame.UpdateCCOWContext;
var
  PtDFN(*, PtName*): string;
begin
  if not FCCOWInstalled then exit;
  DoNotChangeEncWindow := false;
  //PtDFN := FindBestCCOWDFN(PtName);
  PtDFN := FindBestCCOWDFN;
  if StrToInt64Def(PtDFN, 0) > 0 then begin
    // Select new patient based on context value
    if Patient.DFN = PtDFN then exit;
    //kt //codex original --> if bTimerOn then begin //kt //codex 11/10/26
    //kt //codex original -->   btnTimerResetClick(nil); //kt //codex 11/10/26
    //kt //codex original --> end; //kt //codex 11/10/26
    DetermineNextTab(tpsLeft); //kt //codex 11/16/26
    PreparePatientChange(PtDFN); //kt //codex 11/16/26
    Patient.DFN := PtDFN;
    FPrevInPatient := Patient.Inpatient; //kt //codex 11/16/26
    //if (Patient.Name = '-1') or (PtName <> Piece(Patient.Name, ',', 1) + U + Piece(Patient.Name, ',', 2) + '^^^^') then
    if (Patient.Name = '-1') then begin
      HideEverything;
      exit;
    end else
      ShowEverything;
    Encounter.Clear;
    if Patient.Inpatient then begin
      Encounter.Inpatient := True;
      Encounter.Location := Patient.Location;
      Encounter.DateTime := Patient.AdmitTime;
      Encounter.VisitCategory := 'H';
    end;
    if User.IsProvider then Encounter.Provider := User.DUZ;
    if not FFirstLoad then SetupPatient;
    frmCover.UpdateVAAButton; //VAA
    //kt-mod    
    //kt //codex original --> DetermineNextTab(tpsLeft);
    SelectChartTab(tpsLeft, NextTabs[tpsLeft]);
    FinishPatientTransition; //kt //codex 11/16/26
  end else
    HideEverything;
end;

procedure TfrmFrame.mnuFileBreakContextClick(Sender: TObject);
begin
  FCCOWError := False;
  FCCOWIconName := 'BMP_CCOW_CHANGING';
  pnlCCOW.Hint := TX_CCOW_CHANGING;
  imgCCOW.Picture.BitMap.LoadFromResourceName(hInstance, FCCOWIconName);
  try
    ctxContextor.Suspend;
  except
    on E: Exception do HandleCCOWError(E.Message);
  end;
  if FCCOWError then exit;
  FCCOWIconName := 'BMP_CCOW_BROKEN';
  pnlCCOW.Hint := TX_CCOW_BROKEN;
  imgCCOW.Picture.BitMap.LoadFromResourceName(hInstance, FCCOWIconName);
  mnuFileResumeContext.Enabled := True;
  mnuFileBreakContext.Enabled := False;
end;

procedure TfrmFrame.mnuFileResumeContextGetClick(Sender: TObject);
var
  Reason: string;
begin
  Reason := '';
  if not AllowContextChangeAll(Reason) then exit;
  FCCOWIconName := 'BMP_CCOW_CHANGING';
  pnlCCOW.Hint := TX_CCOW_CHANGING;
  imgCCOW.Picture.BitMap.LoadFromResourceName(hInstance, FCCOWIconName);
  FCCOWError := False;
  try
    ctxContextor.Resume;
  except
    on E: Exception do HandleCCOWError(E.Message);
  end;
  if FCCOWError then exit;
  UpdateCCOWContext;
  if not FNoPatientSelected then begin
    FCCOWIconName := 'BMP_CCOW_LINKED';
    pnlCCOW.Hint := TX_CCOW_LINKED;
    imgCCOW.Picture.BitMap.LoadFromResourceName(hInstance, FCCOWIconName);
    mnuFileResumeContext.Enabled := False;
    mnuFileBreakContext.Visible := True;
    mnuFileBreakContext.Enabled := True;
  end;
end;

procedure TfrmFrame.mnuFileResumeContextSetClick(Sender: TObject);
var
  CCOWResponse: UserResponse;
  Reason: string;
begin
  Reason := '';
  if not AllowContextChangeAll(Reason) then exit;
  FCCOWIconName := 'BMP_CCOW_CHANGING';
  pnlCCOW.Hint := TX_CCOW_CHANGING;
  imgCCOW.Picture.BitMap.LoadFromResourceName(hInstance, FCCOWIconName);
  FCCOWError := False;
  try
    ctxContextor.Resume;
  except
    on E: Exception do HandleCCOWError(E.Message);
  end;
  if FCCOWError then exit;
  if (AllowCCOWContextChange(CCOWResponse, Patient.DFN)) then begin
    mnuFileResumeContext.Enabled := False;
    mnuFileBreakContext.Visible := True;
    mnuFileBreakContext.Enabled := True;
    FCCOWIconName := 'BMP_CCOW_LINKED';
    pnlCCOW.Hint := TX_CCOW_LINKED;
    imgCCOW.Picture.BitMap.LoadFromResourceName(hInstance, FCCOWIconName);
  end else begin
    mnuFileResumeContext.Enabled := True;
    mnuFileBreakContext.Enabled := False;
    FCCOWIconName := 'BMP_CCOW_BROKEN';
    pnlCCOW.Hint := TX_CCOW_BROKEN;
    imgCCOW.Picture.BitMap.LoadFromResourceName(hInstance, FCCOWIconName);
    try
      if ctxContextor.State in [csParticipating] then ctxContextor.Suspend;
    except
      on E: Exception do HandleCCOWError(E.Message);
    end;
  end;
  SetupPatient;
  SelectChartTab(tpsLeft, User.InitialTab);
end;

procedure TfrmFrame.CheckForDifferentPatient(aContextItemCollection: IDispatch; var PtChanged: boolean);
var
  data : IContextItemCollection;
  anItem: IContextItem;
  PtDFN, PtName: string;
begin
  if uCore.Patient = nil then begin
    PtChanged := False;
    Exit;
  end;
  data := IContextItemCollection(aContextItemCollection) ;
  //PtDFN := FindBestCCOWDFN(PtName);
  PtDFN := FindBestCCOWDFN;
  // Retrieve the ContextItem name and value as strings
  anItem := data.Present('Patient.co.PatientName');
  if anItem <> nil then PtName := anItem.Get_Value();
  PtChanged := not ((PtDFN = Patient.DFN) and (PtName = Piece(Patient.Name, ',', 1) + U + Piece(Patient.Name, ',', 2) + '^^^^'));
end;

{$IFDEF CCOWBROKER}
procedure TfrmFrame.CheckForDifferentUser(aContextItemCollection: IDispatch; var UserChanged: boolean);
var
  data : IContextItemCollection;
begin
  if uCore.User = nil then begin
    UserChanged := False;
    Exit;
  end;
  data := IContextItemCollection(aContextItemCollection) ;
  UserChanged := RPCBrokerV.IsUserContextPending(data);
end;
{$ENDIF}

procedure TfrmFrame.CheckHyperlinkResponse(aContextItemCollection: IDispatch; var HyperlinkReason: string);
//kt made formatting changes.
var
  data : IContextItemCollection;
  anItem : IContextItem;
  itemvalue: string;
  PtSubject: string;
begin
  data := IContextItemCollection(aContextItemCollection) ;
  anItem := data.Present('[hds_med_domain]request.id.name');
  // Retrieve the ContextItem name and value as strings
  if anItem <> nil then begin
    itemValue := anItem.Get_Value();
    if itemValue = 'GetWindowHandle' then begin
      PtSubject := 'patient.id.mrn.dfn_' + User.StationNumber;
      if not User.IsProductionAccount then PtSubject := PtSubject + '_test';
      if data.Present(PtSubject) <> nil then begin
        HyperlinkReason := '!@#$' + IntToStr(Self.Handle) + ':0:'
      end else begin
        HyperlinkReason := '';
      end;
    end;
  end;
end;

//kt //codex original --> procedure TfrmFrame.HideEverything(AMessage: string = 'No patient is currently selected.');
procedure TfrmFrame.HideEverything(AMessage: string; ShowDashboard: Boolean); //kt //codex 11/16/26
var MessageArr:TStringList;
begin
  FPatientTransitionInProgress := not ShowDashboard; //kt //codex 11/16/26
  timUpdateNoPat.Enabled := False; //kt //codex 12/8/26
  FNoPatientSelected := TRUE;
  //kt //codex original --> //pnlNoPatientSelected.Caption := AMessage;
  //kt //codex original --> MessageArr := TStringList.Create();
  //kt //codex original --> tCallV(MessageArr,'TMG CPRS NO PATIENT SELECTED',[User.DUZ]);
  //kt //codex original --> WBLoadHTML(wbNoPatientSelected, MessageArr.TEXT);
  //kt //codex original --> MessageArr.Free;
  wbNoPatientSelected.Visible := False; //kt //codex 11/16/26
  pnlNoPatientSelected.Caption := AMessage; //kt //codex 11/16/26
  if ShowDashboard then begin //kt //codex 11/16/26
    MessageArr := TStringList.Create(); //kt //codex 11/16/26
    try //kt //codex 11/16/26
      tCallV(MessageArr,'TMG CPRS NO PATIENT SELECTED',[User.DUZ]); //kt //codex 11/16/26
      WBLoadHTML(wbNoPatientSelected, MessageArr.TEXT); //kt //codex 11/16/26
    finally //kt //codex 11/16/26
      MessageArr.Free; //kt //codex 11/16/26
    end; //kt //codex 11/16/26
    wbNoPatientSelected.Visible := True; //kt //codex 11/16/26
  end; //kt //codex 11/16/26
  pnlNoPatientSelected.Visible := True;
  pnlNoPatientSelected.BringToFront;
  mnuFileReview.Enabled := False;
  mnuFilePrint.Enabled := False;
  mnuFilePrintSelectedItems.Enabled := False;
  mnuFileEncounter.Enabled := False;
  mnuFileNext.Enabled := False;
  mnuFileRefresh.Enabled := False;
  mnuFilePrintSetup.Enabled := False;
  mnuFilePrintSelectedItems.Enabled := False;
  mnuFileNotifRemove.Enabled := False;
  mnuFileResumeContext.Enabled := False;
  mnuFileBreakContext.Enabled := False;
  mnuEdit.Enabled := False;
  mnuView.Enabled := False;
  mnuTools.Enabled := False;
  if FNextButtonActive then FNextButton.Visible := False;
  mnuClosePatient.Enabled := False; //kt 11/16/20
  mnuEditDemographics.Enabled := false; //kt 11/16/20
  mnuExportChart.Enabled := false; //kt 11/16/20
  mnuPrintLabels.Enabled := false; //kt 11/16/20
  mnuPrintAdmissionLabel.Enabled := false; //kt 11/16/20
  if assigned(mnuPrintFormLetters) then mnuPrintFormLetters.Enabled := false; //kt 11/16/20
  if assigned(frmPatientPhotoID) then frmPatientPhotoID.hide;  //6/7/22
  timUpdateNoPat.Enabled := ShowDashboard and FNoPatientSelected and not FPatientTransitionInProgress; //kt //codex 12/8/26
end;

procedure TfrmFrame.FinishPatientTransition;
//kt //codex added entire procedure 11/16/26
begin
  if (not FPatientTransitionInProgress) or FNoPatientSelected then begin
    Exit;
  end;
  FPatientTransitionInProgress := False;
  pnlNoPatientSelected.Caption := '';
  pnlNoPatientSelected.Visible := False;
  pnlNoPatientSelected.SendToBack;
  timUpdateNoPat.Enabled := False;
end;

procedure TfrmFrame.ShowEverything;
begin
  FNoPatientSelected := FALSE;
  //kt //codex original --> pnlNoPatientSelected.Caption := '';
  //kt //codex original --> pnlNoPatientSelected.Visible := False;
  //kt //codex original --> pnlNoPatientSelected.SendToBack;
  if not FPatientTransitionInProgress then begin //kt //codex 11/16/26
    pnlNoPatientSelected.Caption := ''; //kt //codex 11/16/26
    pnlNoPatientSelected.Visible := False; //kt //codex 11/16/26
    pnlNoPatientSelected.SendToBack; //kt //codex 11/16/26
  end; //kt //codex 11/16/26
  mnuFileReview.Enabled := True;
  mnuFilePrint.Enabled := True;
  mnuFileEncounter.Enabled := True;
  mnuFileNext.Enabled := True;
  mnuFileRefresh.Enabled := True;
  mnuFilePrintSetup.Enabled := True;
  mnuFilePrintSelectedItems.Enabled := True;
  mnuFileNotifRemove.Enabled := True;
  if not FCCOWError then begin
    if FCCOWIconName= 'BMP_CCOW_BROKEN' then begin
      mnuFileResumeContext.Enabled := True;
      mnuFileBreakContext.Enabled := False;
    end else begin
      mnuFileResumeContext.Enabled := False;
      mnuFileBreakContext.Enabled := True;
    end;
  end;
  mnuEdit.Enabled := True;
  mnuView.Enabled := True;
  mnuTools.Enabled := True;
  if FNextButtonActive then FNextButton.Visible := True;
  mnuClosePatient.Enabled := true; //kt 11/16/20
  mnuEditDemographics.Enabled := true; //kt 11/16/20
  mnuExportChart.Enabled := true; //kt 11/16/20
  mnuPrintLabels.Enabled := true; //kt 11/16/20
  mnuPrintAdmissionLabel.Enabled := true; //kt 11/16/20
  if assigned(mnuPrintFormLetters) then mnuPrintFormLetters.Enabled := true; //kt 11/16/20
  timUpdateNoPat.Enabled := False;
end;


procedure TfrmFrame.pnlFlagMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  pnlFlag.BevelOuter := bvLowered;
end;

procedure TfrmFrame.pnlFlagMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  pnlFlag.BevelOuter := bvRaised;
end;

procedure TfrmFrame.pnlMainRResize(Sender: TObject);  //kt added
begin
  inherited;
  tabPageR.Visible := (FTabPageOpenMode = tpoOpen) or (pnlMainL.Width < MainSideTabWidthTarget(tpoClosed));
end;

procedure TfrmFrame.pnlFlagClick(Sender: TObject);
begin
  //ShowFlags;
  ViewInfo(mnuViewFlags);
end;

procedure TfrmFrame.mnuFilePrintSelectedItemsClick(Sender: TObject);
var PageID : TPageID; //kt-tabs
begin
  PageID := TabIndexToPageID(TabCtrlClickedSide,tabPage.TabIndex);
  case PageID of
    CT_NOTES:    frmNotes.LstNotesToPrint;
    CT_CONSULTS: frmConsults.LstConsultsToPrint;
    CT_DCSUMM:   frmDCSumm.LstSummsToPrint;
  end; {case}
end;

procedure TfrmFrame.mnuAlertRenewClick(Sender: TObject);
var XQAID: string;
begin
  XQAID := Piece(Notifications.RecordID, '^', 2);
  RenewAlert(XQAID);
end;

procedure TfrmFrame.mnuAnticoagulationToolClick(Sender: TObject);
//kt added 4/2018
var
  frmAnticoagulate: TfrmAnticoagulate;
begin
  inherited;
  frmAnticoagulate := TfrmAnticoagulate.Create(Self);
  frmAnticoagulate.Initialize(Patient.DFN);
  frmAnticoagulate.ShowModal;
  frmAnticoagulate.Free;
end;

procedure TfrmFrame.mnuBillableItemsClick(Sender: TObject);
//tmg added entire function  4/9/15  //kt
var
  frmBillableItems: TfrmBillableItems;
begin
  inherited;
  frmBillableItems := TfrmBillableItems.Create(Self);
  frmBillableItems.ShowModal;
  frmBillableItems.Free;
end;

procedure TfrmFrame.menuNurseNoteClick(Sender: TObject);
begin
  inherited;
  fSingleNote.CreateSingleNote(snmNurse,False);
end;

procedure TfrmFrame.menuPatientTaskClick(Sender: TObject);
begin
  inherited;
  fSingleNote.CreateSingleNote(snmMessenger,False);
end;

procedure TfrmFrame.menuRecordsTaskClick(Sender: TObject);
begin
  inherited;
  fSingleNote.CreateSingleNote(snmRecordsRequest,False);
end;

procedure TfrmFrame.mnuAddSuspectCondClick(Sender: TObject);
begin
  inherited;
  AddSuspectMedicalConditions;
end;

procedure TfrmFrame.mnuAlertForwardClick(Sender: TObject);
var
  XQAID, AlertMsg: string;
begin
  XQAID := Piece(Notifications.RecordID,'^', 2);
  AlertMsg := Piece(Notifications.RecordID, '^', 1);
  RenewAlert(XQAID);  // must renew/restore an alert before it can be forwarded
  ForwardAlertTo(XQAID + '^' + AlertMsg);
end;

procedure TfrmFrame.mnuGECStatusClick(Sender: TObject);
var
ans, Result,str,str1,title: string;
cnt,i: integer;
fin: boolean;

begin
  Result := sCallV('ORQQPXRM GEC STATUS PROMPT', [Patient.DFN]);
  if Piece(Result,U,1) <> '0' then begin
    title := Piece(Result,U,2);
    if pos('~',Piece(Result,U,1))>0 then begin
      str:='';
      str1 := Piece(Result,U,1);
      cnt := DelimCount(str1, '~');
      for i:=1 to cnt+1 do begin
        if i = 1 then str := Piece(str1,'~',i);
        if i > 1 then str :=str+CRLF+Piece(str1,'~',i);
      end;
    end else str := Piece(Result,U,1);
    if Piece(Result,U,3)='1' then begin
      fin := (InfoBox(str,title, MB_YESNO or MB_DEFBUTTON2)=IDYES);
      if fin = true then ans := '1';
      if fin = false then ans := '0';
      CallV('ORQQPXRM GEC FINISHED?',[Patient.DFN,ans]);
    end else InfoBox(str,title, MB_OK);
  end;
end;

procedure TfrmFrame.pnlFlagEnter(Sender: TObject);
begin
  pnlFlag.BevelInner := bvRaised;
  pnlFlag.BevelOuter := bvNone;
  pnlFlag.BevelWidth := 3;
end;

procedure TfrmFrame.pnlFlagExit(Sender: TObject);
begin
  pnlFlag.BevelWidth := 2;
  pnlFlag.BevelInner := bvNone;
  pnlFlag.BevelOuter := bvRaised;
end;

procedure TfrmFrame.TabMoveOtherPaneClick(Sender: TObject);
//kt //codex added entire procedure 11/20/26
var
  SourceSide, DestSide: TTabPageSide;
  //kt //codex original --> PageID, SourceIndex, DestIndex, SelectedID, FallbackID, I, OldIndex: Integer;
  PageID, SourceIndex, DestIndex, FallbackID: Integer; //kt //codex 11/22/26
  IsSnapshot: Boolean;
  TabLabel: string;
begin
  if not Assigned(frmNotes) or frmNotes.FLoadingNotes then begin
    Exit;
  end;
  SourceSide := FTabContextSide;
  if not (SourceSide in [tpsLeft, tpsRight]) then begin
    Exit;
  end;
  DestSide := OtherPageSide(SourceSide);
  PageID := FTabContextPageID;
  SourceIndex := PageIDToTabIndex(SourceSide, PageID);
  if (SourceIndex < 0) or (SourceIndex >= FTabPages[SourceSide].Tabs.Count) then begin
    Exit;
  end;
  IsSnapshot := Assigned(FNoteSnapshots) and (FNoteSnapshots.IndexOf(IntToStr(PageID)) >= 0);
  if IsSnapshot and (FSnapshotPatientDFN <> Patient.DFN) then begin
    Exit;
  end;
  DestIndex := PageIDToTabIndex(DestSide, PageID);
  if (DestIndex < 0) and not IsSnapshot then begin
    Exit;
  end;
  if IsSnapshot and (DestIndex < 0) then begin
    TabLabel := FTabPages[SourceSide].Tabs[SourceIndex];
    DestIndex := FTabPages[DestSide].Tabs.Count;
    FTabList[DestSide].AddObject(IntToStr(PageID), Pointer(DestIndex));
    FTabPages[DestSide].Tabs.Add(TabLabel);
  end;
  if (DestSide = tpsRight) and (FTabPageOpenMode = tpoClosed) then begin
    SetTabOpenMode(tpoOpen, False);
    ResizeTabs(False);
  end;
  if TabPageID(SourceSide) = PageID then begin
    FallbackID := CT_COVER;
    if (FallbackID = PageID) or (FallbackID = TabPageID(DestSide)) then begin
      FallbackID := CT_ORDERS;
    end;
    if (FallbackID = PageID) or (FallbackID = TabPageID(DestSide)) then begin
//kt //codex original -->       FallbackID := CT_NOTES;
      if SourceSide = tpsRight then begin //kt //codex 11/24/26
        FallbackID := CT_LABS; //kt //codex 11/24/26
      end else begin //kt //codex 11/24/26
        FallbackID := CT_NOTES; //kt //codex 11/24/26
      end; //kt //codex 11/24/26
    end;
    if (FallbackID = PageID) or (FallbackID = TabPageID(DestSide)) or //kt //codex 11/24/26
       (PageIDToTabIndex(SourceSide, FallbackID) < 0) then begin //kt //codex 11/24/26
      FallbackID := CT_NOPAGE; //kt //codex 11/24/26
    end; //kt //codex 11/24/26
    SelectChartTab(SourceSide, FallbackID);
  end;
  //kt //codex original --> if IsSnapshot then begin
  //kt //codex original --> SelectedID := TabPageID(SourceSide);
  //kt //codex original --> FTabPages[SourceSide].Tabs.Delete(SourceIndex);
  //kt //codex original --> I := 0;
  //kt //codex original --> while I < FTabList[SourceSide].Count do begin
  //kt //codex original --> OldIndex := Integer(FTabList[SourceSide].Objects[I]);
  //kt //codex original --> if FTabList[SourceSide].Strings[I] = IntToStr(PageID) then begin
  //kt //codex original --> FTabList[SourceSide].Delete(I);
  //kt //codex original --> Continue;
  //kt //codex original --> end;
  //kt //codex original --> if OldIndex > SourceIndex then begin
  //kt //codex original --> FTabList[SourceSide].Objects[I] := Pointer(OldIndex - 1);
  //kt //codex original --> end;
  //kt //codex original --> Inc(I);
  //kt //codex original --> end;
  //kt //codex original --> FTabPages[SourceSide].TabIndex := PageIDToTabIndex(SourceSide, SelectedID);
  //kt //codex original --> if LastTabPageID[SourceSide] = PageID then begin
  //kt //codex original --> LastTabPageID[SourceSide] := SelectedID;
  //kt //codex original --> end;
  //kt //codex original --> if NextTabs[SourceSide] = PageID then begin
  //kt //codex original --> NextTabs[SourceSide] := SelectedID;
  //kt //codex original --> end;
  //kt //codex original --> if ChangingTabs[SourceSide] = PageID then begin
  //kt //codex original --> ChangingTabs[SourceSide] := SelectedID;
  //kt //codex original --> end;
  //kt //codex original --> end;
  SelectChartTab(DestSide, PageID);
end;

procedure TfrmFrame.tabPageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ATabPage : TTabControl;
  ASide : TTabPageSide;
  I: Integer; //kt //codex 11/20/26
  Position: TPoint; //kt //codex 11/20/26
  MoveItem: TMenuItem; //kt //codex 11/20/26
begin
  if not (sender is TTabControl) then exit;
  ATabPage := TTabControl(sender);
  ASide := TabSide(ATabPage);
  LastTabPageID[ASide] := TabIndexToPageID(ASide, ATabPage.TabIndex);
  TabCtrlClicked := True;  //used in fProbs.
  TabCtrlClickedSide := ASide; //used in fProbs.
  if Button = mbRight then begin //kt //codex 11/20/26
    for I := 0 to ATabPage.Tabs.Count - 1 do begin //kt //codex 11/20/26
      if PtInRect(ATabPage.TabRect(I), Point(X, Y)) then begin //kt //codex 11/20/26
        FTabContextSide := ASide; //kt //codex 11/20/26
        FTabContextPageID := TabIndexToPageID(ASide, I); //kt //codex 11/20/26
        if (FTabContextPageID = CT_NOPAGE) or User.IsReportsOnly then begin //kt //codex 11/20/26
          Exit; //kt //codex 11/20/26
        end; //kt //codex 11/20/26
        if not Assigned(FTabContextMenu) then begin //kt //codex 11/20/26
          FTabContextMenu := TPopupMenu.Create(Self); //kt //codex 11/20/26
          MoveItem := TMenuItem.Create(FTabContextMenu); //kt //codex 11/20/26
          MoveItem.Caption := 'Open in other pane'; //kt //codex 11/20/26
          MoveItem.OnClick := TabMoveOtherPaneClick; //kt //codex 11/20/26
          FTabContextMenu.Items.Add(MoveItem); //kt //codex 11/20/26
        end; //kt //codex 11/20/26
        FTabContextMenu.Items[0].Enabled := //kt //codex 11/24/26
          (PageIDToTabIndex(OtherPageSide(ASide), FTabContextPageID) >= 0) or //kt //codex 11/24/26
          (Assigned(FNoteSnapshots) and (FNoteSnapshots.IndexOf(IntToStr(FTabContextPageID)) >= 0)); //kt //codex 11/24/26
        Position := ATabPage.ClientToScreen(Point(X, Y)); //kt //codex 11/20/26
        FTabContextMenu.Popup(Position.X, Position.Y); //kt //codex 11/20/26
        Break; //kt //codex 11/20/26
      end; //kt //codex 11/20/26
    end; //kt //codex 11/20/26
  end; //kt //codex 11/20/26
end;

procedure TfrmFrame.tabPageLChanging(Sender: TObject; var AllowChange: Boolean);  //ELH added 6/9/26
begin
  inherited;
  if frmNotes.FLoadingNotes then begin
      AllowChange := False;
      exit;
  end;
end;

procedure TfrmFrame.tabPageMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
//kt note: I don't think this event is used
begin
  inherited;
  TabCtrlClicked := True;
end;

procedure TfrmFrame.lstCIRNLocationsExit(Sender: TObject);
begin
    //Make the lstCIRNLocations act as if between pnlCIRN & pnlReminders
    //in the Tab Order
  if Boolean(Hi(GetKeyState(VK_TAB))) then begin
    if Boolean(Hi(GetKeyState(VK_SHIFT))) then begin
      pnlCIRN.SetFocus
    end else begin
      pnlReminders.SetFocus;
    end;
  end;
end;

procedure TfrmFrame.AppEventsActivate(Sender: TObject);
begin
  FJustEnteredApp := True;
end;

procedure TfrmFrame.ScreenActiveFormChange(Sender: TObject);
begin
  if(assigned(FOldActiveFormChange)) then begin
    FOldActiveFormChange(Sender);
  end;
  //Focus the Form that Stays on Top after the Application Regains focus.
  if FJustEnteredApp then begin
    FocusApplicationTopForm;
  end;
  FJustEnteredApp := false;
end;

procedure TfrmFrame.FocusApplicationTopForm;
var I : integer;
begin
  for I := (Screen.FormCount-1) downto 0 do begin //Set the last one opened last
    with Screen.Forms[I] do begin
      if (FormStyle = fsStayOnTop) and (Enabled) and (Visible) then begin
        SetFocus;
      end;
    end;
  end;
end;

procedure TfrmFrame.AppEventsShortCut(var Msg: TWMKey; var Handled: Boolean);
begin
  if ((Boolean(Hi(GetKeyState(VK_MENU{ALT})))) and (Msg.CharCode = VK_F1)) then begin
    FocusApplicationTopForm;
    Handled := True;
  end;
end;

procedure TfrmFrame.mnuToggleSidePanelClick(Sender: TObject);      //kt-tabs
var NewMode: TTabPageOpenMode;
begin
  inherited;
  NewMode := ToggleTabPageOpenMode(FTabPageOpenMode);
  SetTabOpenMode(NewMode);
  ResizeTabs(false);
end;

procedure TfrmFrame.mnuToolsGraphingClick(Sender: TObject);
var
  contexthint: string;
begin
  Screen.Cursor := crHourGlass;
  contexthint := mnuToolsGraphing.Hint;
  if GraphFloat = nil then begin
    // new graph
    GraphFloat := TfrmGraphs.Create(self);
    try
      with GraphFloat do begin
        if btnClose.Tag = 1 then begin
          Screen.Cursor := crDefault;
          exit;
        end;
        Initialize;
        Caption := 'CPRS Graphing - Patient: ' + MixedCase(Patient.Name);
        BorderIcons := [biSystemMenu, biMaximize, biMinimize];
        BorderStyle := bsSizeable;
        BorderWidth := 1;
        // context sensitive       type (tabPage.TabIndex)  & [item]
        ResizeAnchoredFormToFont(GraphFloat);
        GraphFloat.pnlFooter.Hint := contexthint;   // context from lab most recent
        Show;
      end;
    finally
      if GraphFloat.btnClose.Tag = 1 then begin
        GraphFloatActive := false;
        GraphFloat.Free;
        GraphFloat := nil;
      end else begin
        GraphFloatActive := true;
      end;
    end;
  end else begin
    GraphFloat.Caption := 'CPRS Graphing - Patient: ' + MixedCase(Patient.Name);
    GraphFloat.pnlFooter.Hint := contexthint;   // context from lab most recent
    if GraphFloat.btnClose.Tag = 1 then begin
      Screen.Cursor := crDefault;
      exit;
    //kt //codex original --> end else if GraphFloatActive and (frmGraphData.pnlData.Hint = Patient.DFN) then begin
    end else if GraphFloatActive and (not GraphFloat.NeedsPatientInitialization) and (frmGraphData.pnlData.Hint = Patient.DFN) then begin //kt //codex 11/16/26
      if length(GraphFloat.pnlFooter.Hint) > 1 then begin
        GraphFloat.Close;
        GraphFloatActive := true;
        GraphFloat.Show;
      end;
      GraphFloat.BringToFront;             // graph is active, same patient
    //kt //codex original --> end else if frmGraphData.pnlData.Hint = Patient.DFN then begin
    end else if (not GraphFloat.NeedsPatientInitialization) and (frmGraphData.pnlData.Hint = Patient.DFN) then begin //kt //codex 11/16/26
      // graph is not active, same patient
      // context sensitive
      GraphFloat.Show;
      GraphFloatActive := true;
    end else begin
      // new patient
      GraphFloat.InitialRetain;
      GraphFloatActive := false;
      GraphFloat.Free;
      GraphFloat := nil;
      mnuToolsGraphingClick(self);          // delete and recurse
    end;
  end;
  mnuToolsGraphing.Hint := '';
  Screen.Cursor := crDefault;
end;

procedure TfrmFrame.pnlCIRNMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  pnlCIRN.BevelOuter := bvLowered;
end;

procedure TfrmFrame.pnlCIRNMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  pnlCIRN.BevelOuter := bvRaised;
end;

procedure TfrmFrame.laMHVClick(Sender: TObject);
begin
  //if laMHV.Caption = 'MHV' then
  //  ShellExecute(Handle, 'open', PChar('http://www.doma.domain.ext/'), '', '', SW_NORMAL);
  ViewInfo(mnuViewMyHealtheVet);
end;

procedure TfrmFrame.laVAA2Click(Sender: TObject);
{var
  InsuranceSubscriberName: string;
  ReportString: TStringList; //CQ7782 }
begin
  {if fCover.VAAFlag[0] <> '0' then //'0' means subscriber not found
     begin
     InsuranceSubscriberName := fCover.VAAFlag[12];
     //CQ7782
     //ReportString := TStringList.Create;
     ReportString := VAAFlag;
     ReportString[0] := '';
     ReportBox(ReportString, InsuranceSubscriberName, True);
     //end CQ7782
     end;}
  ViewInfo(mnuInsurance);
end;

procedure TfrmFrame.lblLoadSequelPatClick(Sender: TObject);
begin
  inherited;
  CurSequelPat := TCurrentSequelPat.Create();
  //if (CurSequelPat.New) and (CurSequelPat.DFN<>Patient.DFN) then begin
  if (CurSequelPat.DFN<>'') and (CurSequelPat.DFN<>Patient.DFN) then begin
     if messagedlg('Would you like to open '+CurSequelPat.Name+'''s chart?',mtConfirmation,[mbYes,mbNo],0)=mrYes then begin
        OpenChartByDFN(CurSequelPat.DFN);
     end;
  end else if CurSequelPat.DFN=Patient.DFN then begin
    Showmsg('Patient is already open in CPRS');
  end;
           
  CurSequelPat.Free;
end;

procedure TfrmFrame.lblPtProviderClick(Sender: TObject);
var ReturnArr:TStringList;
begin
  inherited;
  ReturnArr := TStringList.create();
  tCallV(ReturnArr,'TMG CPRS GET PCP WHY',[Patient.DFN,User.DUZ]);
  messagedlg(ReturnArr.Text,mtInformation,[mbOk],0);
  ReturnArr.free;
end;

procedure TfrmFrame.ViewAuditTrail1Click(Sender: TObject);
var
  frmPtAuditLog: TfrmPtAuditLog;
begin
  inherited;
  frmPtAuditLog := TfrmPtAuditLog.Create(self);
  frmPtAuditLog.Caption := 'View Audit Log For: '+Patient.Name;
  frmPtAuditLog.ShowModal;
  FreeandNil(frmPtAuditLog);
end;

procedure TfrmFrame.ViewInfo(Sender: TObject);
var
  SelectNew: Boolean;
  InsuranceSubscriberName: string;
  ReportString: TStringList;
  aAddress: string;
begin
  case (Sender as TMenuItem).Tag of
    1:begin { displays patient inquiry report (which optionally allows new patient to be selected) }
        StatusText(TX_PTINQ);
        PatientInquiry(SelectNew);
        //kt-tabs mod
        if Assigned(FLastPages[tpsLeft]) then
          FLastPages[tpsLeft].FocusFirstControl;
        StatusText('');
        if SelectNew then mnuFileOpenClick(mnuViewDemo);
      end;
    2:begin
        if (not User.IsReportsOnly) then begin// Reports Only tab.
          mnuFileEncounterClick(Self);
        end;
      end;
    3:begin
        //kt //codex original --> ReportBox(DetailPrimaryCare(Patient.DFN), 'Primary Care', True);
        ReportString := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
        try
          DetailPrimaryCare(Patient.DFN, ReportString);
          ReportBox(ReportString, 'Primary Care', True);
        finally
          ReportString.Free;
        end; //kt //codex 11/27/26 -- end mod --
      end;
    4:begin
        if laMHV.Caption = 'MHV' then begin
          ShellExecute(laMHV.Handle, 'open', PChar('http://www.doma.domain.ext/'), '', '', SW_NORMAL);
        end;
      end;
    5:begin
        if fCover.VAAFlag[0] <> '0' then begin //'0' means subscriber not found
         //  CQ:15534-GE  Remove leading spaces from Patient Name
          InsuranceSubscriberName := ( (Piece(fCover.VAAFlag[12],':',1)) + ':  ' +
                                     (TRIM(Piece(fCover.VAAFlag[12],':',2)) ));//fCover.VAAFlag[12];
          ReportString := VAAFlag;
          ReportString[0] := '';
          ReportBox(ReportString, InsuranceSubscriberName, True);
        end;
      end;
    6:begin
        ShowFlags;
      end;
    7:begin
        if uUseVistaWeb = true then begin
          lblCIRN.Alignment := taCenter;
          lstCIRNLocations.Visible := false;
          lstCIRNLocations.SendToBack;
          aAddress := GetVistaWebAddress(Patient.DFN);
          ShellExecute(pnlCirn.Handle, 'open', PChar(aAddress), PChar(''), '', SW_NORMAL);
          pnlCIRN.BevelOuter := bvRaised;
          Exit;
        end;
        if not RemoteSites.RemoteDataExists then Exit;
        if (not lstCIRNLocations.Visible) then begin
          pnlCIRN.BevelOuter := bvLowered;
          lstCIRNLocations.Visible := True;
          lstCIRNLocations.BringToFront;
          lstCIRNLocations.SetFocus;
          pnlCIRN.Hint := 'Click to close list.';
        end else begin
          pnlCIRN.BevelOuter := bvRaised;
          lstCIRNLocations.Visible := False;
          lstCIRNLocations.SendToBack;
          pnlCIRN.Hint := 'Click to display other facilities having data for this patient.';
        end;
      end;
    8:begin
        ViewReminderTree;
      end;
    9:begin { displays the window that shows crisis notes, warnings, allergies, & advance directives }
        ShowCWAD;
      end;
  end;
end;

procedure TfrmFrame.wbNoPatientSelectedBeforeNavigate2(ASender: TObject; const pDisp: IDispatch; const URL, Flags,
  TargetFrameName, PostData, Headers: OleVariant; var Cancel: WordBool);
var //MsgType:string;
    DFN:string;

begin
  //MsgType := piece(piece(URL,'^',1),':',2);  //trim out the about: and the command
  if pos('OTHERPAT',URL)>0 then begin
    frmFrame.mnuFileOpenClick(frmFrame.mnuFileOpen);
    Cancel := True;
  end else if pos('DFN-',URL)>0 then begin
    DFN := piece2(URL,'DFN-',2);
    //Patient.DFN := '0';
    //kt //codex original --> pnlNoPatientSelected.Visible := False;
    //kt //codex original --> pnlNoPatientSelected.SendToBack;
    //ShowEverything;
    //kt //codex original --> Patient.DFN := DFN;     // The patient object in uCore must have been created already!
    //kt //codex original --> try
      //Encounter.Clear;
      //Changes.Clear;
      //frmFrame.UpdatePtInfoOnRefresh;
      //if Patient.Inpatient then Encounter.VisitCategory := 'H';

      //kt //codex original --> mnuFileOpenClick(Self);
      OpenAPatient(DFN); //kt //codex 11/10/26
      //DisplayEncounterText;
    //kt //codex original --> finally
      //OrderPrintForm := FALSE;
    //kt //codex original --> end;
    Cancel := True;
  end;


  {
  MsgVerb := nvNone;
  if MsgType='NoteSelect' then MsgVerb := nvNoteSelect;   //<--this needs to be changed to convert the string to a type or nvNone
  case MsgVerb of
    nvNoteSelect: begin
      ItemIEN := piece(URL,'^',2);
      Cancel := True;
      //if pos(',',ItemIEN)>0 then begin
        //ItemIEN := SelectNote(ItemIEN);
      //ViewNotes(ItemIEN);  
        //if ItemIEN='-1' then exit;
      //end;
      //ChangeToNote(ItemIEN);
    end;
  end;        }
  //if MsgType<>'TIUIEN' then exit;
end;

procedure TfrmFrame.mnuViewInformationClick(Sender: TObject);
begin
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

procedure TfrmFrame.mnuViewInsurancesClick(Sender: TObject);
begin
  inherited;
  ViewInfo(mnuInsurance);
end;

procedure TfrmFrame.CallERx(action: Integer);     //ERx //kt 9/4/12  added entire function
var
  results, headers: TStringList;
  line, s: string;
  varUrl, varFlags, varTarget, varPostData, varHeaders: OleVariant;
  dynData: TByteDynArray;
  i: Integer;
begin
  //kt if uTMGOptions.ReadString('SpecialLocation','')='INTRACARE' then begin
  if AtIntracareLoc() then begin
    if Encounter.NeedVisit then begin    //TMG added if block
      UpdateVisit(Font.Size, DfltTIULocation);
      frmFrame.DisplayEncounterText;
    end;
    CallV('VEFA SET LOCATION',[User.DUZ,Encounter.Location]);
  end;
  //End TMG add
  if assigned(ePrescribing) then begin
    ePrescribing.BringToFront;
    Exit;
  end;

  if Patient.DFN = '' then begin
    MessageDlg('No patient is selected.', mtWarning, [mbOK], 0);
    Exit;
  end;
  try
    results := TStringList.Create;
    headers := TStringList.Create;
    try
      case action of
        ERX_ACTION_ORDER:
          //kt //codex original --> CallV('C0P ERX ORDER RPC', [User.DUZ, Patient.DFN]);
          tCallV(results, 'C0P ERX ORDER RPC', [User.DUZ, Patient.DFN]); //kt //codex 11/28/26
        ERX_ACTION_ALERT:
          //kt //codex original --> CallV('C0P ERX ALERT RPC', [User.DUZ, Patient.DFN, 1, Notifications.RecordID]);
          tCallV(results, 'C0P ERX ALERT RPC', [User.DUZ, Patient.DFN, 1, Notifications.RecordID]); //kt //codex 11/28/26
        Else
          Exit;
      end; {case}
      //kt //codex original --> s := AnsiReplaceStr(RPCBrokerV.Results.Text, '^M', sLineBreak);
      s := AnsiReplaceStr(results.Text, '^M', sLineBreak); //kt //codex 11/28/26

      results.Text := s;
      //results.SaveToFile('rpcresults.txt');

      varUrl := Null;
      while (results.Count > 0) and not AnsiStartsText('RxInput=', results[0]) do begin
        line := Trim(results[0]);
        results.Delete(0);
        if line = '' then continue;
        if AnsiStartsText('POST ', line) then begin
          varUrl := Piece(line,' ',2);
          continue;
        end;
        headers.values[Piece(line,':',1)] := Trim(Piece(line,':',2));
      end; {while}

      if VarIsNull(varUrl) then Exit;

      s := results.Text;
      SetLength(dynData, Length(s));
      Move(s[1], dynData[0], Length(s));
      DynArrayToVariant(Variant(varPostData), dynData, TypeInfo(TByteDynArray));

      headers.Values['Content-Length'] := IntToStr(Length(s));

      varHeaders := '';
{$IFDEF VER140}    //  Lets Delphi 6 compile and run correctly (RV)
      for i := 0 to headers.Count - 1 do begin
        varHeaders := varHeaders + headers.Names[i] + ': ' + Piece(headers[i], '=', 2) + sLineBreak;
      end;
{$ELSE}   //  Delphi 7 version
      for i := 0 to headers.Count - 1 do begin
        varHeaders := varHeaders + headers.Names[i] + ': ' + headers.ValueFromIndex[i] + sLineBreak;
      end;
{$ENDIF}

      varFlags := Null;
      varTarget := Null;
      ePrescribing := TEPrescribeForm.Create(Application);
      ePrescribing.browser.Navigate2(varUrl, varFlags, varTarget, varPostData, varHeaders);
      ePrescribing.ShowModal;
    finally
      results.Free;
      headers.Free;
    end;
  except
    on e: Exception do
      MessageDlg('An error occurred: ' + e.Message, mtError, [mbOK], 0);
  end;
  SendMessage(Application.MainForm.Handle, UM_NEWORDER, ORDER_SIGN, 0);
end;


procedure TfrmFrame.EPrescribing1Click(Sender: TObject);  //ERx 9/4/12
begin
 CallERx(ERX_ACTION_ORDER);
end;


//kt //codex 11/28/26 -- prior code below --
//kt //codex original --> function TfrmFrame.CheckForRPC(RPCName: string): boolean;
//kt //codex original --> //kt 9/11 added
//kt //codex original --> var
//kt //codex original -->     RPCResult              : string;
//kt //codex original --> begin
//kt //codex original -->   RPCBrokerV.remoteprocedure := 'XWB IS RPC AVAILABLE';
//kt //codex original -->   RPCBrokerV.Param[0].Value := RPCName;
//kt //codex original -->   RPCBrokerV.Param[0].ptype := literal;
//kt //codex original -->   RPCBrokerV.Param[1].Value := 'R';
//kt //codex original -->   RPCBrokerV.Param[1].ptype := literal;
//kt //codex original -->   CallBroker;
//kt //codex original -->   if RPCBrokerV.Results.Count>0 then begin
//kt //codex original -->     RPCResult := RPCBrokerV.Results.Strings[0];
//kt //codex original -->     result := (StrToInt(RPCResult) = 1);
//kt //codex original -->   end else begin
//kt //codex original -->     result := False;
//kt //codex original -->   end;
//kt //codex original --> end;
function TfrmFrame.CheckForRPC(RPCName: string): boolean; //kt //codex 11/28/26 -- begin mod --
//kt 9/11 added
var
  BrokerResults: TStringList;
begin
  Result := False;
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'XWB IS RPC AVAILABLE', [RPCName, 'R']);
    if BrokerResults.Count > 0 then begin
      Result := StrToInt(BrokerResults[0]) = 1;
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/28/26 -- end mod --

procedure TfrmFrame.mnuEditDemographicsClick(Sender: TObject);
//kt 9/11 added
var  EditResult: integer;
begin
  //EditResult := frmPtDemoEdit.ShowModal;
  EditResult := EditPatientDemographics;
  if EditResult <> mrCancel then mnuFileRefreshClick(Sender);
end;

procedure TfrmFrame.TabHoverMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
//kt //codex added entire procedure 12/31/26
var
  TabControl: TTabControl;
  Side: TTabPageSide;
  I, Hovered: Integer;
begin
  TabControl := TTabControl(Sender);
  Side := TabSide(TabControl);
  Hovered := 0;
  for I := 0 to TabControl.Tabs.Count - 1 do begin
    if PtInRect(TabControl.TabRect(I), Point(X, Y)) then begin
      Hovered := I + 1;
      Break;
    end;
  end;
  if FHoveredTab[Side] <> Hovered then begin
    FHoveredTab[Side] := Hovered;
    TabControl.Invalidate;
  end;
end;

procedure TfrmFrame.TabHoverMouseLeave(Sender: TObject);
//kt //codex added entire procedure 12/31/26
var
  TabControl: TTabControl;
  Side: TTabPageSide;
begin
  TabControl := TTabControl(Sender);
  Side := TabSide(TabControl);
  if FHoveredTab[Side] <> 0 then begin
    FHoveredTab[Side] := 0;
    TabControl.Invalidate;
  end;
end;

procedure TfrmFrame.tabPageDrawTab(Control: TCustomTabControl; TabIndex: Integer; const Rect: TRect; Active: Boolean);
//kt 9/11 added.  OnDrawTab Event handler for TTabControl
var ALabel : string;
    color : TColor;
    ColorIndex: Integer; //kt //codex 12/31/26
begin
  if TabColorsEnabled then begin
    ALabel := TTabControl(Control).Tabs[TabIndex];
    //kt //codex original --> color := TColor(TabColorsList.Objects[TabIndex]);
    if Assigned(FNoteSnapshots) and (FNoteSnapshots.IndexOf(IntToStr(TabIndexToPageID(TabSide(TTabControl(Control)), TabIndex))) >= 0) then begin //kt //codex 11/20/26
      //kt //codex original --> color := clNavy; //kt //codex 11/20/26
      color := TAB_COLOR_SNAPSHOT; //kt //codex 12/31/26
    //kt //codex original --> end else if TabIndex < TabColorsList.Count then begin //kt //codex 11/20/26
    //kt //codex original -->   color := TColor(TabColorsList.Objects[TabIndex]); //kt //codex 11/20/26
    //kt //codex original --> end else begin //kt //codex 11/20/26
    //kt //codex original -->   color := clNavy; //kt //codex 11/20/26
    //kt //codex original --> end; //kt //codex 11/20/26
    end else begin //kt //codex 12/31/26
      ColorIndex := TabColorsList.IndexOf(IntToStr(TabIndexToPageID(TabSide(TTabControl(Control)), TabIndex))); //kt //codex 12/31/26
      if ColorIndex >= 0 then begin //kt //codex 12/31/26
        color := TColor(NativeInt(TabColorsList.Objects[ColorIndex])); //kt //codex 12/31/26
      end else begin //kt //codex 12/31/26
        color := TAB_COLOR_SNAPSHOT; //kt //codex 12/31/26
      end; //kt //codex 12/31/26
    end; //kt //codex 12/31/26
    DrawTab(Control,TabIndex,Rect,color,Active);
  end else begin
    //this isn't working... This is not what I want.  Fix later...
    //For now, TabColorsEnabled should always be TRUE.
    //Control.Canvas.FillRect(Rect);   //elh   we will try to alter the OwnerDraw property here
    //TabPage.OwnerDraw := TabColorsEnabled;
  end;
end;

procedure TfrmFrame.DrawTab(Control: TCustomTabControl; TabIndex: Integer;
                           const Rect: TRect; Color : TColor; Active: Boolean);
//kt 9/11 added
  var
    oRect         : TRect;
    sCaption,temp : String;
    iTop          : Integer;
    iLeft         : Integer;
    i             : integer;
    TabControl    : TTabControl;
    lf            : TLogFont;  //Windows native font structure
    tf            : TFont;
    Degrees       : integer;
    inactiveColor : TColor;
    Hovered: Boolean; //kt //codex 12/31/26

  begin
    oRect    := Rect;
    inactiveColor := Darken(Color,75);  //75%

    TabControl := TTabControl(Control);
    Hovered := FHoveredTab[TabSide(TabControl)] = TabIndex + 1; //kt //codex 12/31/26
    if TabControl.Tabs.Count=0 then exit;
    sCaption := TabControl.Tabs.Strings[TabIndex];
    for i := 1 to length(temp) do begin
      if temp[i] <> '&' then sCaption := sCaption + temp[i];
    end;

    Control.Canvas.Font.Name := 'Tahoma';
    if Active then begin
      Control.Canvas.Font.Style := Control.Canvas.Font.Style + [fsBold];
      Control.Canvas.Font.Color := clBlack
    end else begin
      Control.Canvas.Font.Style := Control.Canvas.Font.Style - [fsBold];
      //kt //codex original --> Control.Canvas.Font.Color := clWhite;
      if Hovered then begin //kt //codex 12/31/26
        Control.Canvas.Font.Color := clBlack; //kt //codex 12/31/26
      end else begin //kt //codex 12/31/26
        Control.Canvas.Font.Color := clWhite; //kt //codex 12/31/26
      end; //kt //codex 12/31/26
    end;

    if (TabControl.TabPosition = tpLeft) or (TabControl.TabPosition = tpRight) then begin

      if (TabControl.TabPosition = tpLeft) then begin
        iTop     := Rect.Bottom-4;
        if Active then iTop := iTop - 2;
        iLeft    := Rect.Left + 1;
        Degrees  := 90;
      end else begin
        iTop     := Rect.Top  + 4;
        if Active then iTop := iTop + 2;
        iLeft    := Rect.Right - 2;
        Degrees  := 270;
      end;
      tf := TFont.Create;
      try
        tf.Assign(Control.Canvas.Font);
        GetObject(tf.Handle, sizeof(lf), @lf);
        lf.lfEscapement := 10 * Degrees;  //degrees of desired rotation
        lf.lfHeight := Control.Canvas.Font.Height - 2;
        tf.Handle := CreateFontIndirect(lf);
        Control.Canvas.Font.Assign(tf);
      finally
        tf.Free;
      end;

    end else begin
      iTop     := Rect.Top  + ((Rect.Bottom - Rect.Top  - Control.Canvas.TextHeight(sCaption)) div 2) + 1;
      iLeft    := Rect.Left + ((Rect.Right  - Rect.Left - Control.Canvas.TextWidth (sCaption)) div 2) + 1;
    end;

    if (TabControl.TabPosition = tpBottom) and (not Active) then begin
      iTop := iTop - 2;
    end;

    //kt //codex original --> if Active then begin
    if Active or Hovered then begin //kt //codex 12/31/26
      Control.Canvas.Brush.Color := Color;  //Test2
    end else begin
      Control.Canvas.Brush.Color := inactiveColor;  //Test2
    end;
    Control.Canvas.FillRect(Rect);
    Control.Canvas.TextOut(iLeft,iTop,sCaption);
end;

procedure TfrmFrame.mnuPrintLabelsClick(Sender: TObject);
//kt 9/11 added
var  frmPtLabelPrint: TfrmPtLabelPrint;
begin
  frmPtLabelPrint := TfrmPtLabelPrint.Create(Self); //kt 10/15
  //if frmPtLabelPrint <> nil then begin    //kt 10/15
    frmPtLabelPrint.PrepDialog(Patient);
    frmPtLabelPrint.ShowModal;
  //end;
  frmPtLabelPrint.Free;  //kt 10/15
end;

procedure TfrmFrame.mnuReminderNoteClick(Sender: TObject);
begin
  inherited;
  fSingleNote.CreateSingleNote(snmReminder,False,'');
end;

procedure TfrmFrame.mnuResetTimerPromptClick(Sender: TObject);
begin
  inherited;
  StartTimer := 0;
  mnuResetTimerSetting.visible := False;
  mnuResetTimerPrompt.Visible := false;
end;

procedure TfrmFrame.mnuResetTimerSettingClick(Sender: TObject);
begin
  inherited;
  StartTimer := 0;
  mnuResetTimerSetting.visible := False;
  mnuResetTimerPrompt.Visible := false;
end;

procedure TfrmFrame.mnuSendMessageClick(Sender: TObject);
var InitialMsg:string;
begin
  inherited;
  //InitialMsg := sCallV('TMG CPRS GET PT MSG STRING',[Patient.DFN]);
  InitialMsg := Patient.TMGMsgString;
  SendMessenger(InitialMsg);
end;

procedure TfrmFrame.mnuShowTodaysReportClick(Sender: TObject);
begin
  inherited;
  ShowTimerReport;
end;

procedure TfrmFrame.mnuPrintAdmissionLabelClick(Sender: TObject);
//kt 9/11 added
var
  frmIntracarePtAdmLbl: TfrmIntracarePtAdmLbl;
begin
  frmIntracarePtAdmLbl:= TfrmIntracarePtAdmLbl.Create(Self);
  frmIntracarePtAdmLbl.ShowModal;
  frmIntracarePtAdmLbl.Free;
end;


procedure TfrmFrame.SetActiveTab(PageID: TPageID);
begin
  SelectChartTab(PageID);
end;

function TfrmFrame.GetActiveTab: TPageID;  //kt added 6/15
begin
  Result := TabPageID(TabCtrlClickedSide);
end;

procedure TfrmFrame.NextButtonClick(Sender: TObject);
begin
  if FProccessingNextClick then Exit;
  FProccessingNextClick := true;
  popAlerts.AutoPopup := TRUE;
  mnuFileNext.Enabled := True;
  mnuFileNextClick(Self);
  FProccessingNextClick := false;
end;

procedure TfrmFrame.NextButtonMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
begin
   popAlerts.AutoPopup := TRUE;
end;

procedure TfrmFrame.SetUpNextButton;
begin
  if FNextButton <> nil then begin
    FNextButton.free;
    FNextButton := nil;
  end;
  FNextButton := TBitBtn.Create(self);
  FNextButton.Parent:= frmFrame;
  FNextButton.Glyph := FNextButtonBitmap;
  FNextButton.OnMouseDown := NextButtonMouseDown;
  FNextButton.OnClick := NextButtonClick;
  //kt FNextButton.Caption := '&Next';
  FNextButton.Caption := 'Next';
  FNextButton.PopupMenu := popAlerts;
  FNextButton.Top := stsArea.Top;
  FNextButton.Left := FNextButtonL;
  FNextButton.Height := stsArea.Height;
  FNextButton.Width := stsArea.Panels[2].Width;
  FNextButton.TabStop := True;
  FNextButton.TabOrder := 1;
  FNextButton.show;
end;

procedure TfrmFrame.SetUpResizeButtons;  //kt 4/28/21
var
  FontSmallerLPos: Integer;
  FontNormalLPos: Integer;
  FontLargerLPos: Integer;
  Top : integer;
begin
  sbtnFontSmaller.Parent := stsArea;
  sbtnFontNormal.Parent := stsArea;
  sbtnFontLarger.Parent := stsArea;

  with stsArea do begin
    FontLargerLPos := Panels[0].Width + Panels[1].Width - sbtnFontLarger.Width - 2;
    FontNormalLPos := FontLargerLPos - sbtnFontNormal.Width;
    FontSmallerLPos := FontNormalLPos - sbtnFontSmaller.Width;
  end;
  sbtnFontSmaller.Left := FontSmallerLPos;
  sbtnFontNormal.Left := FontNormalLPos;
  sbtnFontLarger.Left := FontLargerLPos;
  Top := 1;
  sbtnFontSmaller.Top := Top;
  sbtnFontNormal.Top := Top;
  sbtnFontLarger.Top := Top;
end;

procedure TfrmFrame.WMDropFiles(var Msg: TMessage); //kt 4/15/14
//from here: http://www.delphipages.com/forum/showthread.php?t=8535
var
  //N: Integer;
  NumFiles: Word;
  TheFile: array[0..512] of Char;
  //s : string;
  Where: TPoint;
  //OKToAccept : boolean;
begin
  // gets position of mouse when file(s) dropped
  DragQueryPoint(THandle(Msg.WParam), Where);

  // gets the number of dropped files
  NumFiles := DragQueryFile(THandle(Msg.WParam), $FFFFFFFF, nil, 0);
  if (NumFiles > 1) then begin
    MessageDlg('Please drag-and-drop only ONE file!', mtError, [mbOK],0);
  end else begin
    // gets dropped filenames
    DragQueryFile(THandle(Msg.WParam), 0, TheFile, SizeOf(TheFile));
    FDragAndDropFName := TheFile;
    PatientImageClick(Self);
  end;
  DragFinish(THandle(Msg.WParam));
end;

procedure TfrmFrame.OpenChartByDFN(NewDFN:string)  ;  //TMG added entire function 6/11/18
var Reason: string; //kt //codex 11/10/26
begin
  if NewDFN=Patient.DFN then exit;
  if not CanOpenPatientByDFN(NewDFN) then begin //kt //codex 11/16/26
    Exit; //kt //codex 11/16/26
  end; //kt //codex 11/16/26
  if frmNotes.NonModalEncounterDialogActive() then begin //kt //codex 11/10/26
    Exit; //kt //codex 11/10/26
  end; //kt //codex 11/10/26
  if not AllowContextChangeAll(Reason) then begin //kt //codex 11/10/26
    Exit; //kt //codex 11/10/26
  end; //kt //codex 11/10/26
  //kt //codex original --> if bTimerOn then begin //kt //codex 11/10/26
  //kt //codex original -->   btnTimerResetClick(nil); //kt //codex 11/10/26
  //kt //codex original --> end; //kt //codex 11/10/26
  DetermineNextTab(tpsLeft); //kt //codex 11/16/26
  PreparePatientChange(NewDFN); //kt //codex 11/16/26
  Patient.DFN := NewDFN;     // The patient object in uCore must have been created already!
  FRefreshing := TRUE;
  FOpeningDirectPatient := True; //kt //codex 11/16/26
  try
    Encounter.Clear;
    Changes.Clear;
    //frmFrame.UpdatePtInfoOnRefresh;
    //kt //codex original --> if Patient.Inpatient then Encounter.VisitCategory := 'H';
    if Patient.Inpatient then begin //kt //codex 11/16/26
      Encounter.Inpatient := True; //kt //codex 11/16/26
      Encounter.Location := Patient.Location; //kt //codex 11/16/26
      Encounter.DateTime := Patient.AdmitTime; //kt //codex 11/16/26
      Encounter.VisitCategory := 'H'; //kt //codex 11/16/26
    end; //kt //codex 11/16/26
    if User.IsProvider then begin //kt //codex 11/16/26
      Encounter.Provider := User.DUZ; //kt //codex 11/16/26
    end; //kt //codex 11/16/26
    mnuFileOpenClick(Self);
    //DisplayEncounterText;
  finally
    FOpeningDirectPatient := False; //kt //codex 11/16/26
    FRefreshing := FALSE;
    OrderPrintForm := FALSE;
  end;
end;

procedure TfrmFrame.WMCopyData(var Msg: TWMCopyData) ;  //TMG 7/10/18
begin
  //Showmsg(PChar(Msg.CopyDataStruct.lpData));
  TMG_WM_API.HandleCopyDataMsg(Msg, Self.Handle);
  //msg.result := 2006;
end;

procedure TfrmFrame.ClickOneAppointment(Sender:TObject);
var messagetext,DFN,Name:string;
    response:integer;
begin
  messagetext := TProgressBarWithText(Sender).HelpKeyword;
  DFN := piece(messagetext,'~',1);
  Name := piece(messagetext,'~',2);
  response := messagedlg('Do you want to open the chart for '+Name+'?',mtConfirmation,[mbYes,mbNo],0);
  if response=mrYes then OpenAPatient(DFN);
  
end;

procedure TfrmFrame.OpenAPatient(NewDFN:string);  //TMG added 1/24/22
var Reason: string; //kt //codex 11/10/26
begin
  if NewDFN=Patient.DFN then exit;
  if not CanOpenPatientByDFN(NewDFN) then begin //kt //codex 11/16/26
    Exit; //kt //codex 11/16/26
  end; //kt //codex 11/16/26
  if frmNotes.NonModalEncounterDialogActive() then begin //kt //codex 11/10/26
    Exit; //kt //codex 11/10/26
  end; //kt //codex 11/10/26
  if not AllowContextChangeAll(Reason) then begin //kt //codex 11/10/26
    Exit; //kt //codex 11/10/26
  end; //kt //codex 11/10/26
  //kt //codex original --> if bTimerOn then begin //kt //codex 11/10/26
  //kt //codex original -->   btnTimerResetClick(nil); //kt //codex 11/10/26
  //kt //codex original --> end; //kt //codex 11/10/26
  DetermineNextTab(tpsLeft); //kt //codex 11/16/26
  PreparePatientChange(NewDFN); //kt //codex 11/16/26
  Patient.DFN := NewDFN;     // The patient object in uCore must have been created already!
  FRefreshing := TRUE;
  FOpeningDirectPatient := True; //kt //codex 11/16/26
  //kt //codex original --> FDirectOpenToNotes := True; //kt //codex 11/16/26
  try
    Encounter.Clear;
    Changes.Clear;
    //frmFrame.UpdatePtInfoOnRefresh;
    //kt //codex original --> if Patient.Inpatient then Encounter.VisitCategory := 'H';
    if Patient.Inpatient then begin //kt //codex 11/16/26
      Encounter.Inpatient := True; //kt //codex 11/16/26
      Encounter.Location := Patient.Location; //kt //codex 11/16/26
      Encounter.DateTime := Patient.AdmitTime; //kt //codex 11/16/26
      Encounter.VisitCategory := 'H'; //kt //codex 11/16/26
    end; //kt //codex 11/16/26
    if User.IsProvider then begin //kt //codex 11/16/26
      Encounter.Provider := User.DUZ; //kt //codex 11/16/26
    end; //kt //codex 11/16/26

    mnuFileOpenClick(Self);
    //DisplayEncounterText;
    //kt //codex original --> SelectChartTab(tpsLeft, CT_NOTES);
  finally
    //kt //codex original --> FDirectOpenToNotes := False; //kt //codex 11/16/26
    FOpeningDirectPatient := False; //kt //codex 11/16/26
    FRefreshing := FALSE;
    OrderPrintForm := FALSE;
  end;
end;

initialization
  SpecifyFormIsNotADialog(TfrmFrame);
  NoPatientIDPhotoIcon := TBitmap.Create;  //kt 4/14/14

finalization
  //put finalization code here
  NoPatientIDPhotoIcon.Free;   //kt 4/14/14

end.


