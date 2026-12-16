unit uTemplateSearch;
//kt //codex 12/15/26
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
  MSHTML, fDrawers;

type
  TSearchMode = (TsmTemplate, TsmDialog, TsmAll, TsmTempOnly, TsmTopic);

  TTemplateSearchMatch = record
    Mode: TSearchMode;
    Name: string;
    DisplayText: string;
    SelectionPath: string;
    Breadcrumb: string;
  end;

  TTemplateSearchMatches = array of TTemplateSearchMatch;

function SearchTemplateMatches(Drawers: TfrmDrawers; Mode: TSearchMode;
  const SearchText: string): TTemplateSearchMatches;
function FindUniqueTemplateMatch(const Matches: TTemplateSearchMatches;
  const SearchText: string): Integer;
procedure ApplyTemplateSearchMatch(Drawers: TfrmDrawers; const Match: TTemplateSearchMatch;
  const PrefixRange: IHTMLTxtRange = nil; const PrefixText: string = '');
function InsertTemplateByName(Drawers: TfrmDrawers; const TemplateName: string): Boolean;

implementation

uses
  SysUtils, Classes, ComCtrls, ORFn, ORNet, ORCtrls, uCore, uTemplates, rTIU,
  uReminders, fReminderDialog, TMGHTML2;

const
  MatchSeparator = '#@@#';

procedure DecodeSelectionPath(const Source: string; out SelectionPath, Breadcrumb: string);
//kt //codex added entire procedure 12/15/26
var
  Index: Integer;
  Part: string;
begin
  SelectionPath := '';
  Breadcrumb := '';
  for Index := NumPieces(Source, U) downto 1 do begin
    Part := Piece(Source, U, Index);
    if SelectionPath <> '' then begin
      SelectionPath := SelectionPath + U;
    end;
    SelectionPath := SelectionPath + Piece(Part, ';', 1);
    if Breadcrumb <> '' then begin
      Breadcrumb := Breadcrumb + '/';
    end;
    Breadcrumb := Breadcrumb + Piece(Part, ';', 2);
  end;
end;

function TemplateResultName(const Source: string): string;
//kt //codex added entire function 12/15/26
begin
  Result := Piece(Piece(Source, U, 1), ';', 2);
end;

function SearchTemplateMatches(Drawers: TfrmDrawers; Mode: TSearchMode;
  const SearchText: string): TTemplateSearchMatches;
//kt //codex added entire function 12/15/26
var
  Rows, RawResults: TStringList;
  Row, Kind: string;
  Index: Integer;

  procedure AppendRows(const Kind: string; ResultMode: TSearchMode);
  var
    Source, Name: string;
  begin
    for Source in RawResults do begin
      if ResultMode = TsmTopic then begin
        Name := Piece(Source, U, 1);
      end else begin
        Name := TemplateResultName(Source);
      end;
      Rows.AddObject(Name + MatchSeparator + Source + MatchSeparator + Kind,
        TObject(NativeInt(Ord(ResultMode))));
    end;
  end;

begin
  Rows := TStringList.Create;
  RawResults := TStringList.Create;
  try
    if Mode in [TsmTemplate, TsmTempOnly, TsmAll] then begin
      if Piece(TMGSearchTemplates(RawResults, SearchText, User.DUZ), U, 1) = '1' then begin
        AppendRows('TEMPLATE', TsmTemplate);
      end;
    end;
    if Mode in [TsmDialog, TsmAll] then begin
      RawResults.Clear;
      Drawers.ReminderSearch(RawResults, SearchText);
      AppendRows('DIALOG', TsmDialog);
    end;
    if Mode in [TsmTopic, TsmAll] then begin
      RawResults.Clear;
      tCallV(RawResults, 'TMG CPRS PATIENT TOPIC SEARCH', [Patient.DFN, SearchText]);
      AppendRows('PATIENT-SPECIFIC TOPIC', TsmTopic);
    end;
    Rows.Sort;
    SetLength(Result, Rows.Count);
    for Index := 0 to Rows.Count - 1 do begin
      Row := Rows[Index];
      Result[Index].Mode := TSearchMode(NativeInt(Rows.Objects[Index]));
      Result[Index].Name := Piece2(Row, MatchSeparator, 1);
      Result[Index].DisplayText := Result[Index].Name;
      if Mode = TsmAll then begin
        Kind := Piece2(Row, MatchSeparator, 3);
        Result[Index].DisplayText := Result[Index].DisplayText + ' (' + Kind + ')';
      end;
      DecodeSelectionPath(Piece2(Row, MatchSeparator, 2),
        Result[Index].SelectionPath, Result[Index].Breadcrumb);
    end;
  finally
    RawResults.Free;
    Rows.Free;
  end;
end;

function FindUniqueTemplateMatch(const Matches: TTemplateSearchMatches;
  const SearchText: string): Integer;
//kt //codex added entire function 12/15/26
var
  Index: Integer;
  Name: string;
begin
  Result := -1;
  Name := Trim(SearchText);
  for Index := 0 to High(Matches) do begin
    if (Matches[Index].Mode <> TsmTemplate) or not SameText(Matches[Index].Name, Name) then begin
      Continue;
    end;
    if Result >= 0 then begin
      Exit(-1);
    end;
    Result := Index;
  end;
end;

function SelectTemplateNodePath(Drawers: TfrmDrawers; const IENPath: string): TTreeNode;
//kt //codex added entire function 12/15/26
var
  Index, NodeCount: Integer;
  Node: TTreeNode;
  IEN: string;
begin
  Result := nil;
  if Drawers.tvTemplates.Items.Count = 0 then begin
    Drawers.ReloadTemplates;
  end;
  NodeCount := NumPieces(IENPath, U);
  for Index := 1 to NodeCount do begin
    if Result = nil then begin
      Node := Drawers.tvTemplates.Items.GetFirstNode;
    end else begin
      Node := Result.GetFirstChild;
    end;
    IEN := Piece(IENPath, U, Index);
    while Assigned(Node) do begin
      if TTemplate(Node.Data).ID = IEN then begin
        Break;
      end;
      Node := Node.GetNextSibling;
    end;
    if not Assigned(Node) then begin
      Exit(nil);
    end;
    Result := Node;
    if Index <> NodeCount then begin
      Drawers.ExpandParentNode(Node);
    end;
  end;
end;

function SelectTemplate(Drawers: TfrmDrawers; const SelectionPath: string): Boolean;
//kt //codex added entire function 12/15/26
var
  Node: TTreeNode;
begin
  Node := SelectTemplateNodePath(Drawers, SelectionPath);
  Result := Assigned(Node);
  if Result then begin
    Drawers.tvTemplates.Selected := Node;
    Drawers.tvTemplatesClick(nil);
  end;
end;

function InsertTemplateByName(Drawers: TfrmDrawers; const TemplateName: string): Boolean;
//kt //codex added entire function 12/15/26
var
  RawResults: TStringList;
  Source, SelectionPath, Breadcrumb: string;
begin
  Result := False;
  RawResults := TStringList.Create;
  try
    if Piece(TMGSearchTemplates(RawResults, TemplateName, User.DUZ, '1'), U, 1) <> '1' then begin
      Exit;
    end;
    for Source in RawResults do begin
      if TemplateResultName(Source) = TemplateName then begin
        DecodeSelectionPath(Source, SelectionPath, Breadcrumb);
        if (SelectionPath <> '') and SelectTemplate(Drawers, SelectionPath) then begin
          Drawers.tvTemplatesDblClick(nil);
          Result := True;
        end;
        Exit;
      end;
    end;
  finally
    RawResults.Free;
  end;
end;

procedure ApplyTemplateSearchMatch(Drawers: TfrmDrawers; const Match: TTemplateSearchMatch;
  const PrefixRange: IHTMLTxtRange; const PrefixText: string);
//kt //codex added entire procedure 12/15/26
var
  CurrentRange: IHTMLTxtRange;
  RemNode: TORTreeNode;
  TopicText: TStringList;
begin
  case Match.Mode of
    TsmTemplate: begin
      if not SelectTemplate(Drawers, Match.SelectionPath) then begin
        Exit;
      end;
      try
        Drawers.ApplySelectedTemplate(nil, PrefixRange, PrefixText);
      finally
        // A template that was not inserted can leave the prefix selected.
        if Assigned(PrefixRange) and (PrefixRange.Text = PrefixText) then begin
          CurrentRange := Drawers.HTMLEditControl.GetTextRange;
          if Assigned(CurrentRange) and CurrentRange.IsEqual(PrefixRange) then begin
            CurrentRange.Collapse(False);
            CurrentRange.Select;
          end;
        end;
      end;
    end;
    TsmDialog: begin
      RemNode := ReminderNode(Drawers.tvReminders.FindPieceNode(Piece(Match.SelectionPath, U, 2), 1));
      if Assigned(RemNode) then begin
        if Drawers.TheOpenDrawer = odReminders then begin
          Drawers.tvReminders.Selected := RemNode;
        end;
        ViewReminderDialog(RemNode);
      end;
    end;
    TsmTopic: begin
      TopicText := TStringList.Create;
      try
        tCallV(TopicText, 'TMG CPRS GET ONE PATIENT TOPIC',
          [Piece(Match.SelectionPath, U, 2), Piece(Match.SelectionPath, U, 3), IntToStr(User.DUZ)]);
        Drawers.HTMLEditControl.InsertHTMLAtCaret(TopicText.Text);
      finally
        TopicText.Free;
      end;
    end;
  end;
end;

end.
