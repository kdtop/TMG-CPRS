unit fTemplateSearch;
//kt added entire unit 10/26/14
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

  Windows, Messages, Classes, Controls, Forms, StdCtrls, ComCtrls, ExtCtrls, Buttons,
  fDrawers, MSHTML, uTemplateSearch; //kt //codex 12/15/26

type
  //kt //codex 12/15/26: TSearchMode and the match data are defined in uTemplateSearch.

  TfrmTemplateSearch = class(TForm)
    Timer: TTimer;
    PageControl1: TPageControl;
    tsTemplates: TTabSheet;
    tsReminders: TTabSheet;
    edtTemSearchTerms: TEdit;
    btnTemAccept: TBitBtn;
    btnTemCancel: TBitBtn;
    lbTemMatches: TListBox;
    StatusBar: TStatusBar;
    tsTopics: TTabSheet;
    tsAll: TTabSheet;
    procedure FormShow(Sender: TObject);
    procedure PageControl1Change(Sender: TObject);
    procedure btnTemAcceptClick(Sender: TObject);
    procedure lbTemMatchesEnter(Sender: TObject);
    procedure TimerTimer(Sender: TObject);
    procedure lbTemMatchesDblClick(Sender: TObject);
    procedure lbTemMatchesClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure edtTemSearchTermsChange(Sender: TObject);
    procedure edtTemSearchTermsKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);  //kt //codex 12/6/26
  private
    { Private declarations }
    FMatches: TTemplateSearchMatches; //kt //codex 12/15/26
    FSelectedMatch: TTemplateSearchMatch; //kt //codex 12/15/26
    FSearchMode: TSearchMode; //kt //codex 12/15/26
    FDrawers: TfrmDrawers;  //kt //codex 12/6/26
    FDotPhraseSearch: Boolean;  //kt //codex 12/6/26
    FDotPhraseSourceWindow: HWND;  //kt //codex 12/6/26
    FPreviousOnMessage: TMessageEvent;  //kt //codex 12/6/26
    //kt //codex original --> CaseSensitiveStr : string;  //should be "0" or "1"
    procedure RouteDotPhraseKeys(var Msg: TMsg; var Handled: Boolean);  //kt //codex 12/6/26
    procedure RestoreMessageHandler;  //kt //codex 12/6/26
    procedure GetSearchResults; //kt //codex 12/15/26
  end;

  procedure LaunchTemplateSearch(Drawers: TfrmDrawers; Mode: TSearchMode;  //kt //codex 12/6/26
    const InitialSearch: string = ''; const PrefixRange: IHTMLTxtRange = nil); forward;  //kt //codex 12/6/26
  //kt //codex 12/15/26: InsertTemplateByName is defined in uTemplateSearch.


implementation

{$R *.dfm}
uses
  fFrame, uTMGOptions; //kt //codex 12/15/26

const
  TIMER_DELAY = 200; //kt //codex 12/15/26

  //kt //codex 12/15/26: Template search, node lookup and insertion moved to uTemplateSearch.

  procedure LaunchTemplateSearch(Drawers: TfrmDrawers; Mode: TSearchMode;  //kt //codex 12/6/26
    const InitialSearch: string; const PrefixRange: IHTMLTxtRange);  //kt //codex 12/6/26
  var
    frmTemplateSearch: TfrmTemplateSearch; //kt //codex 12/15/26
    SelectedMatch: TTemplateSearchMatch; //kt //codex 12/15/26
    ModalResult: Integer;
    SourceWindow: HWND;  //kt //codex 12/6/26
  begin
    SourceWindow := 0;  //kt //codex 12/6/26
    if Assigned(PrefixRange) then begin  //kt //codex 12/6/26
      SourceWindow := Windows.GetFocus;  //kt //codex 12/6/26
    end;  //kt //codex 12/6/26
    frmTemplateSearch := TfrmTemplateSearch.Create(frmFrame);
    try //kt //codex 12/15/26
      frmTemplateSearch.FSearchMode := Mode; //kt //codex 12/15/26
      frmTemplateSearch.FDrawers := Drawers;  //kt //codex 12/6/26
      if Mode=TsmTempOnly then begin
        frmTemplateSearch.tsAll.TabVisible := false;
        frmTemplateSearch.tsReminders.TabVisible := false;
      end;  //kt //codex 12/6/26
      if (Mode = TsmTempOnly) or Assigned(PrefixRange) then begin  //kt //codex 12/6/26
        frmTemplateSearch.PageControl1.ActivePage := frmTemplateSearch.tsTemplates;
      end else begin
        if uTMGOptions.ReadBool('TemplateReminder Search Begins With All',False) then begin
          frmTemplateSearch.PageControl1.ActivePage := frmTemplateSearch.tsAll;
        end else begin
          if Mode=TsmDialog then
            frmTemplateSearch.PageControl1.ActivePage := frmTemplateSearch.tsReminders
          else if Mode=TsmDialog then
            frmTemplateSearch.PageControl1.ActivePage := frmTemplateSearch.tsTopics
          else
            frmTemplateSearch.PageControl1.ActivePage := frmTemplateSearch.tsTemplates;
        end;
      end;
      if Assigned(PrefixRange) then begin  //kt //codex 12/6/26
        frmTemplateSearch.Caption := 'Search Templates';  //kt //codex 12/6/26
        frmTemplateSearch.edtTemSearchTerms.AutoSelect := False;  //kt //codex 12/6/26
        frmTemplateSearch.edtTemSearchTerms.Text := InitialSearch;  //kt //codex 12/6/26
        frmTemplateSearch.FDotPhraseSearch := True;  //kt //codex 12/6/26
        frmTemplateSearch.FDotPhraseSourceWindow := SourceWindow;  //kt //codex 12/6/26
      end else begin  //kt //codex 12/6/26
        frmTemplateSearch.PageControl1Change(nil);  //kt //codex 12/6/26
      end;  //kt //codex 12/6/26
      ModalResult := frmTemplateSearch.ShowModal;  //kt //codex 12/6/26
      SelectedMatch := frmTemplateSearch.FSelectedMatch; //kt //codex 12/15/26
    finally  //kt //codex 12/6/26
      //kt //codex original --> frmTemplateSearch.RestoreMessageHandler;
      frmTemplateSearch.Free;  //kt //codex 12/6/26
    end;  //kt //codex 12/6/26
    if ModalResult = mrOK then begin //kt //codex 12/15/26 -- begin mod --
      ApplyTemplateSearchMatch(Drawers, SelectedMatch, PrefixRange, '.' + InitialSearch);
    end; //kt //codex 12/15/26 -- end mod --
  end;

procedure TfrmTemplateSearch.edtTemSearchTermsChange(Sender: TObject);
var //kt //codex 12/15/26 -- begin mod --
  SearchText: string;
begin
  StatusBar.Panels[0].Text := '';
  SearchText := edtTemSearchTerms.Text;
  if FDotPhraseSearch then begin
    FMatches := nil;
    lbTemMatches.Items.Clear;
  end else if Length(SearchText) > 1 then begin
    if SearchText[Length(SearchText)] = ' ' then begin
      GetSearchResults;
      Exit;
    end;
  end else if FSearchMode <> TsmTopic then begin
    Exit;
  end;
  Timer.Interval := TIMER_DELAY;
  Timer.Enabled := True;
end; //kt //codex 12/15/26 -- end mod --

procedure TfrmTemplateSearch.edtTemSearchTermsKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
//kt //codex added entire procedure 12/6/26
begin
  if (Key = VK_DOWN) and (Shift = []) then begin
    Key := 0;
    if Timer.Enabled then begin
      GetSearchResults;
    end;
    if (lbTemMatches.Items.Count > 0) and lbTemMatches.CanFocus then begin
      lbTemMatches.SetFocus;
    end;
  end;
end;

  procedure TfrmTemplateSearch.FormCreate(Sender: TObject);
  var Pos : TPoint;
  begin
    //kt //codex original --> SavedResults := TStringList.Create();
    //kt //codex original --> CaseSensitiveStr := '0';  //later hook into checkbox.
    //kt //codex original -->     if fTemplateSearch.SearchMode=TsmTemplate then
    //kt //codex original -->       DoTemplateSearch()  //fill box initially with ALL templates
    //kt //codex original -->     else
    //kt //codex original -->       DoDialogSearch;
    // LaunchTemplateSearch loads results once the initial tab is selected.  //kt //codex 12/6/26
    Pos := Mouse.CursorPos;
    self.Top := Pos.Y; self.Left := Pos.X;
  end;

  procedure TfrmTemplateSearch.FormDestroy(Sender: TObject);
  begin
    //kt //codex original --> SavedResults.Free
    RestoreMessageHandler; //kt //codex 12/15/26
  end;

procedure TfrmTemplateSearch.RouteDotPhraseKeys(var Msg: TMsg; var Handled: Boolean);
//kt //codex added entire procedure 12/6/26
begin
  // Pending input may still be addressed to the browser that opened the picker.
  if (Msg.hwnd = FDotPhraseSourceWindow) and edtTemSearchTerms.Focused and
    (Msg.message >= WM_KEYDOWN) and (Msg.message <= WM_DEADCHAR) then begin
    Msg.hwnd := edtTemSearchTerms.Handle;
  end;
  if Assigned(FPreviousOnMessage) then begin
    FPreviousOnMessage(Msg, Handled);
  end;
end;

procedure TfrmTemplateSearch.RestoreMessageHandler;
//kt //codex added entire procedure 12/6/26
var
  Handler: TMessageEvent;
begin
  Handler := Application.OnMessage;
  if TObject(TMethod(Handler).Data) = Self then begin
    Application.OnMessage := FPreviousOnMessage;
  end;
end;

procedure TfrmTemplateSearch.FormShow(Sender: TObject);
begin
  edtTemSearchTerms.SetFocus;
  if FDotPhraseSearch then begin  //kt //codex 12/6/26
    edtTemSearchTerms.SelStart := Length(edtTemSearchTerms.Text);  //kt //codex 12/6/26
    edtTemSearchTerms.SelLength := 0;  //kt //codex 12/6/26
    if FDotPhraseSourceWindow <> 0 then begin  //kt //codex 12/6/26
      FPreviousOnMessage := Application.OnMessage;  //kt //codex 12/6/26
      Application.OnMessage := RouteDotPhraseKeys;  //kt //codex 12/6/26
    end;  //kt //codex 12/6/26
    Timer.Interval := TIMER_DELAY;  //kt //codex 12/6/26
    Timer.Enabled := True;  //kt //codex 12/6/26
  end;  //kt //codex 12/6/26
end;

procedure TfrmTemplateSearch.btnTemAcceptClick(Sender: TObject);
var //kt //codex 12/15/26 -- begin mod --
  MatchIndex: Integer;
begin
  if FDotPhraseSearch then begin
    if Timer.Enabled then begin
      GetSearchResults;
    end;
    if (FSearchMode = TsmTemplate) and (lbTemMatches.ItemIndex < 0) then begin
      lbTemMatches.ItemIndex := FindUniqueTemplateMatch(FMatches, edtTemSearchTerms.Text);
    end;
  end;
  MatchIndex := lbTemMatches.ItemIndex;
  if (MatchIndex < 0) or (MatchIndex >= Length(FMatches)) then begin
    ModalResult := mrNone;
    Exit;
  end;
  lbTemMatchesClick(Sender);
  FSelectedMatch := FMatches[MatchIndex];
  ModalResult := mrOK;
end; //kt //codex 12/15/26 -- end mod --

procedure TfrmTemplateSearch.GetSearchResults;
var //kt //codex 12/15/26 -- begin mod --
  Match: TTemplateSearchMatch;
begin
  Timer.Enabled := False;
  FMatches := nil;
  lbTemMatches.Items.Clear;
  FMatches := SearchTemplateMatches(FDrawers, FSearchMode, edtTemSearchTerms.Text);
  for Match in FMatches do begin
    lbTemMatches.Items.Add(Match.DisplayText);
  end;
  if Length(FMatches) = 1 then begin
    lbTemMatches.ItemIndex := 0;
    lbTemMatchesClick(nil);
  end;
end; //kt //codex 12/15/26 -- end mod --

procedure TfrmTemplateSearch.lbTemMatchesClick(Sender: TObject);
var //kt //codex 12/15/26 -- begin mod --
  MatchIndex: Integer;
begin
  StatusBar.Panels[0].Text := '';
  MatchIndex := lbTemMatches.ItemIndex;
  if (MatchIndex >= 0) and (MatchIndex < Length(FMatches)) then begin
    StatusBar.Panels[0].Text := FMatches[MatchIndex].Breadcrumb;
  end;
end; //kt //codex 12/15/26 -- end mod --

  procedure TfrmTemplateSearch.lbTemMatchesDblClick(Sender: TObject);
  begin
    lbTemMatchesClick(Sender);
    btnTemAcceptClick(Sender);
  end;

  procedure TfrmTemplateSearch.lbTemMatchesEnter(Sender: TObject);
  begin
    if Timer.Enabled then begin  //kt //codex 12/6/26
      GetSearchResults;  //kt //codex 12/6/26
    end;  //kt //codex 12/6/26
    if (lbTemMatches.ItemIndex < 0) and (lbTemMatches.Items.Count > 0) then begin  //kt //codex 12/6/26
      lbTemMatches.ItemIndex := 0;  //kt //codex 12/6/26
    end;  //kt //codex 12/6/26
    lbTemMatchesClick(Sender);
  end;

procedure TfrmTemplateSearch.PageControl1Change(Sender: TObject);
begin //kt //codex 12/15/26 -- begin mod --
  StatusBar.Panels[0].Text := '';
  case PageControl1.ActivePageIndex of
    0: begin
      FSearchMode := TsmTemplate;
      Caption := 'Search Templates';
    end;
    1: begin
      FSearchMode := TsmDialog;
      Caption := 'Search Reminder Dialogs';
    end;
    2: begin
      FSearchMode := TsmTopic;
      Caption := 'Search Patient''s Topics';
    end;
    3: begin
      FSearchMode := TsmAll;
      Caption := 'Search Both Reminder Dialogs and Templates';
    end;
  end;
  GetSearchResults;
end; //kt //codex 12/15/26 -- end mod --

procedure TfrmTemplateSearch.TimerTimer(Sender: TObject);
begin
  GetSearchResults; //kt //codex 12/15/26
end;

end.
