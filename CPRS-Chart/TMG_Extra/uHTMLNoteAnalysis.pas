unit uHTMLNoteAnalysis;
//kt //codex added entire unit 10/20/26


(*
  Produces a non-mutating JSON map of a CPRS HTML note.  All offsets refer to
  the exact input string: they are zero-based UTF-16 code-unit offsets, and
  end offsets are exclusive.  This matches Delphi string indexing after adding
  one, and avoids offsets based on rendered DOM text.

  HPI topics are recognized in the two current local note formats:
    * <LI><U>Topic</U> ...       (Kevin)
    * <P>... * <U>Topic</U> ... (Dee)

  Tables are recognized everywhere in the note from their canonical
  -- [Table Name] --------- header.  A table range includes the header and its
  body; HeaderEndOffset is supplied for code that wants to replace only the
  body.

  AnalyzeHTMLNote(HTML) uses the current date.  Supply AsOfDate when editing a
  note whose clinical date differs from the current date.

  Representative result (offset values are examples only):

  {
    "offsetUnit": "zero-based UTF-16 code units; end offsets are exclusive",
    "sourceLength": 18420,
    "asOfDate": "2026-10-20",
    "hpi": {
      "found": true,
      "startOffset": 3820,
      "contentStartOffset": 3864,
      "endOffset": 11970
    },
    "topics": [
      {
        "name": "Hypertension",
        "bulletStyle": "html-li",
        "startOffset": 5150,
        "titleStartOffset": 5157,
        "titleEndOffset": 5169,
        "narrativeStartOffset": 5173,
        "textEndOffset": 6250,
        "endOffset": 7115,
        "insertionOffset": 6250,
        "asOfDateOffset": -1,
        "requiresAsOfDate": true,
        "asOfDateText": "10/20/26",
        "datePrefixWhenMissing": "10/20/26: ",
        "insertionRule": "Append after topic narrative and before its first table or next topic.",
        "htmlSuffixAfterInsertedText": "<BR>"
      }
    ],
    "tables": [
      {
        "name": "HYPERTENSION",
        "startOffset": 6250,
        "headerEndOffset": 6272,
        "bodyStartOffset": 6272,
        "bodyEndOffset": 7040,
        "endOffset": 7040,
        "inHPI": true,
        "topicName": "Hypertension"
      }
    ],
    "warnings": []
  }

  insertionOffset is where future code inserts HTML for a topic.  If
  requiresAsOfDate is true, datePrefixWhenMissing should precede the inserted
  text.  A table's body replacement range is [bodyStartOffset, bodyEndOffset).
*)

interface

uses
  System.SysUtils, System.Classes, System.JSON; //kt //codex 12/14/26

function AnalyzeHTMLNote(const AHTML: string): TJSONObject; overload;
function AnalyzeHTMLNote(const AHTML: string; const AsOfDate: TDateTime): TJSONObject; overload;
function FormatNoteTables(const AHTML: string; out Converted: Integer; Skipped: TStrings; //kt //codex 12/21/26
  const OnlyNames: TStrings = nil): string; //kt //codex 12/21/26
function RestoreNoteTextTables(const AHTML: string; out Converted: Integer): string; //kt //codex 12/14/26
function HasTaggedNoteTables(const AHTML: string): Boolean; //kt //codex 12/20/26

const
  NoteTableClass = 'cprs-note-table'; //kt //codex 12/14/26
  NoteTableIDAttribute = 'data-cprs-table-id'; //kt //codex 12/20/26
  NoteTableOriginalAttribute = 'data-cprs-table-original'; //kt //codex 12/20/26
  NoteTableIndentAttribute = 'data-cprs-table-indent'; //kt //codex 12/20/26
  NoteTableRowIndentAttribute = 'data-cprs-row-indent'; //kt //codex 12/20/26
  NoteTableEditURL = 'about:CPRSNoteTableEdit^'; //kt //codex 12/14/26
  NoteTableDeleteURL = 'about:CPRSNoteTableDelete^'; //kt //codex 12/14/26

function NoteTableRowMarkup(const RowHTML: string; IndentOverride: Integer = -1): string; //kt //codex 12/20/26
function NoteTableRowIndent(const RowMarkup: string): Integer; //kt //codex 12/20/26

implementation

uses
  System.StrUtils, System.NetEncoding, System.RegularExpressions; //kt //codex 12/14/26

type
  THTMLTableRange = record
    Name: string;
    StartOffset: Integer;
    HeaderEndOffset: Integer;
    EndOffset: Integer;
  end;

  THTMLTableRanges = array of THTMLTableRange;

  THTMLTopicRange = record
    Name: string;
    BulletStyle: string;
    StartOffset: Integer;
    TitleStartOffset: Integer;
    TitleEndOffset: Integer;
    NarrativeStartOffset: Integer;
    EndOffset: Integer;
    TextEndOffset: Integer;
    InsertionOffset: Integer;
    AsOfDateOffset: Integer;
  end;

  THTMLTopicRanges = array of THTMLTopicRange;

procedure AddInteger(AObject: TJSONObject; const AName: string; const AValue: Integer);
begin
  AObject.AddPair(AName, TJSONNumber.Create(IntToStr(AValue)));
end;

procedure AddBoolean(AObject: TJSONObject; const AName: string; const AValue: Boolean);
begin
  AObject.AddPair(AName, TJSONBool.Create(AValue));
end;

function IsTagDelimiter(const ACharacter: Char): Boolean;
begin
  Result := (ACharacter = '>') or (ACharacter = ' ') or
    (ACharacter = #9) or (ACharacter = #10) or (ACharacter = #13) or
    (ACharacter = '/');
end;

function FindTag(const AUpperHTML, ATag: string; const AStart, ALimit: Integer): Integer;

var
  Candidate: Integer;
  AfterTag: Integer;
  SearchText: string;
begin
  Result := 0;
  SearchText := '<' + ATag;
  Candidate := PosEx(SearchText, AUpperHTML, AStart);
  while (Candidate > 0) and (Candidate <= ALimit) do begin
    AfterTag := Candidate + Length(SearchText);
    if (AfterTag > Length(AUpperHTML)) or
       IsTagDelimiter(AUpperHTML[AfterTag]) then begin
      Result := Candidate;
      Exit;
    end;
    Candidate := PosEx(SearchText, AUpperHTML, Candidate + 1);
  end;
end;

function FindTagEnd(const AHTML: string; const ATagStart, ALimit: Integer): Integer;

begin
  Result := PosEx('>', AHTML, ATagStart);
  if (Result = 0) or (Result > ALimit) then begin
    Result := 0;
  end;
end;

function SkipVisualWhitespace(const AHTML, AUpperHTML: string; APosition, ALimit: Integer): Integer;

begin
  Result := APosition;
  while Result <= ALimit do begin
    if CharInSet(AHTML[Result], [' ', #9, #10, #13, #160]) then begin
      Inc(Result);
    end else if Copy(AUpperHTML, Result, 6) = '&NBSP;' then begin
      Inc(Result, 6);
    end else begin
      Exit;
    end;
  end;
end;

function FindBlankLine(const AHTML, AUpperHTML: string; const AStart, ALimit: Integer): Integer;
var
  FirstBreak: Integer;
  FirstBreakEnd: Integer;
  NextPosition: Integer;
  SecondBreak: Integer;
begin
  Result := 0;
  FirstBreak := FindTag(AUpperHTML, 'BR', AStart, ALimit);
  while FirstBreak > 0 do begin
    FirstBreakEnd := FindTagEnd(AHTML, FirstBreak, ALimit);
    if FirstBreakEnd = 0 then begin
      Exit;
    end;
    NextPosition := SkipVisualWhitespace(AHTML, AUpperHTML,
      FirstBreakEnd + 1, ALimit);
    SecondBreak := FindTag(AUpperHTML, 'BR', NextPosition, ALimit);
    if SecondBreak = NextPosition then begin
      Result := FirstBreak;
      Exit;
    end;
    FirstBreak := FindTag(AUpperHTML, 'BR', FirstBreakEnd + 1, ALimit);
  end;
end;

procedure ConsiderBoundary(const ACandidate: Integer; var ABest: Integer);
begin
  if (ACandidate > 0) and ((ABest = 0) or (ACandidate < ABest)) then begin
    ABest := ACandidate;
  end;
end;

function FindTableBoundary(const AHTML, AUpperHTML: string; const AStart, ALimit: Integer): Integer;
begin
  Result := 0;
  ConsiderBoundary(FindBlankLine(AHTML, AUpperHTML, AStart, ALimit), Result);
  ConsiderBoundary(FindTag(AUpperHTML, 'LI', AStart, ALimit), Result);
  ConsiderBoundary(FindTag(AUpperHTML, '/LI', AStart, ALimit), Result);
  ConsiderBoundary(FindTag(AUpperHTML, 'P', AStart, ALimit), Result);
  ConsiderBoundary(FindTag(AUpperHTML, '/P', AStart, ALimit), Result);
  ConsiderBoundary(FindTag(AUpperHTML, '/UL', AStart, ALimit), Result);
  ConsiderBoundary(FindTag(AUpperHTML, '/BODY', AStart, ALimit), Result);
end;

function DecodeBasicHTMLEntities(const AValue: string): string;
begin
  Result := StringReplace(AValue, '&nbsp;', ' ', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '&amp;', '&', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '&lt;', '<', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '&gt;', '>', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '&quot;', '"', [rfReplaceAll, rfIgnoreCase]);
end;

function TextBetweenTags(const AHTML: string; const AStart, AEnd: Integer): string;
var
  Position: Integer;
  TagEnd: Integer;
begin
  Result := '';
  Position := AStart;
  while Position <= AEnd do begin
    if AHTML[Position] = '<' then begin
      TagEnd := PosEx('>', AHTML, Position);
      if (TagEnd = 0) or (TagEnd > AEnd) then begin
        Break;
      end;
      Position := TagEnd + 1;
    end else begin
      Result := Result + AHTML[Position];
      Inc(Position);
    end;
  end;
  Result := DecodeBasicHTMLEntities(Result);
end;

procedure AddTableRange(var ATables: THTMLTableRanges;
  const AName: string; const AStartOffset, AHeaderEndOffset: Integer);

var
  Index: Integer;
begin
  Index := Length(ATables);
  SetLength(ATables, Index + 1);
  ATables[Index].Name := AName;
  ATables[Index].StartOffset := AStartOffset;
  ATables[Index].HeaderEndOffset := AHeaderEndOffset;
  ATables[Index].EndOffset := AHeaderEndOffset;
end;

procedure FindTables(const AHTML, AUpperHTML: string;
  out ATables: THTMLTableRanges);

var
  SearchPosition: Integer;
  HeaderStart: Integer;
  OpenBracket: Integer; //kt //codex 11/4/26
  CloseBracket: Integer;
  Cursor: Integer;
  DashCount: Integer;
  Index: Integer;
  Limit: Integer;
  Boundary: Integer;
begin
  SetLength(ATables, 0);
  SearchPosition := 1;
  while SearchPosition <= Length(AHTML) do begin
    //kt //codex original --> HeaderStart := PosEx('-- [', AUpperHTML, SearchPosition);
    HeaderStart := PosEx('--', AUpperHTML, SearchPosition); //kt //codex 11/4/26
    if HeaderStart = 0 then begin
      Break;
    end;
    OpenBracket := SkipVisualWhitespace(AHTML, AUpperHTML, HeaderStart + 2, Length(AHTML)); //kt //codex 11/4/26
    if (OpenBracket = HeaderStart + 2) or (OpenBracket > Length(AHTML)) or //kt //codex 11/4/26
       (AHTML[OpenBracket] <> '[') then begin //kt //codex 11/4/26
      SearchPosition := HeaderStart + 2; //kt //codex 11/4/26
      Continue; //kt //codex 11/4/26
    end; //kt //codex 11/4/26
    //kt //codex original --> CloseBracket := PosEx(']', AHTML, HeaderStart + 4);
    CloseBracket := PosEx(']', AHTML, OpenBracket + 1); //kt //codex 11/4/26
    if CloseBracket = 0 then begin
      Break;
    end;
    //kt //codex original --> Cursor := CloseBracket + 1;
    //kt //codex original --> while (Cursor <= Length(AHTML)) and
    //kt //codex original -->       CharInSet(AHTML[Cursor], [' ', #9, #10, #13]) do begin
    //kt //codex original -->   Inc(Cursor);
    //kt //codex original --> end;
    Cursor := SkipVisualWhitespace(AHTML, AUpperHTML, CloseBracket + 1, Length(AHTML)); //kt //codex 11/3/26
    DashCount := 0;
    while (Cursor <= Length(AHTML)) and (AHTML[Cursor] = '-') do begin
      Inc(DashCount);
      Inc(Cursor);
    end;
    if DashCount >= 5 then begin
      AddTableRange(ATables,
        //kt //codex original --> DecodeBasicHTMLEntities(Copy(AHTML, HeaderStart + 4,
        //kt //codex original -->   CloseBracket - HeaderStart - 4)), HeaderStart - 1, Cursor - 1);
        DecodeBasicHTMLEntities(Copy(AHTML, OpenBracket + 1, //kt //codex 11/4/26
          CloseBracket - OpenBracket - 1)), HeaderStart - 1, Cursor - 1); //kt //codex 11/4/26
      SearchPosition := Cursor;
    end else begin
      //kt //codex original --> SearchPosition := HeaderStart + 4;
      SearchPosition := OpenBracket + 1; //kt //codex 11/4/26
    end;
  end;

  for Index := Low(ATables) to High(ATables) do begin
    Limit := Length(AHTML);
    if Index < High(ATables) then begin
      Limit := ATables[Index + 1].StartOffset;
    end;
    Boundary := FindTableBoundary(AHTML, AUpperHTML,
      ATables[Index].HeaderEndOffset + 1, Limit);
    if Boundary = 0 then begin
      ATables[Index].EndOffset := Limit;
    end else begin
      ATables[Index].EndOffset := Boundary - 1;
    end;
  end;
end;

function HasTaggedNoteTables(const AHTML: string): Boolean;
//kt //codex added entire function 12/20/26
var
  Tables: THTMLTableRanges;
begin
  FindTables(AHTML, UpperCase(AHTML), Tables);
  Result := Length(Tables) > 0;
end;

function StripNoteTableIndent(const RowHTML: string; out Spaces: Integer): string;
//kt //codex added entire function 12/20/26
const
  SpaceEntity = '^&(?:nbsp|#0*32|#0*160|#x0*20|#x0*a0);';
var
  Position, TagEnd: Integer;
  Entity: TMatch;
begin
  Spaces := 0;
  Position := 1;
  Result := RowHTML;
  while Position <= Length(Result) do begin
    if Result[Position] = '<' then begin
      TagEnd := PosEx('>', Result, Position + 1);
      if TagEnd = 0 then begin
        Break;
      end;
      Position := TagEnd + 1;
    end else if CharInSet(Result[Position], [' ', #160]) then begin
      Delete(Result, Position, 1);
      Inc(Spaces);
    end else if Result[Position] = '&' then begin
      Entity := TRegEx.Match(Copy(Result, Position, 12), SpaceEntity, [roIgnoreCase]);
      if not Entity.Success then begin
        Break;
      end;
      Delete(Result, Position, Entity.Length);
      Inc(Spaces);
    end else begin
      Break;
    end;
  end;
end;

function NoteTableRowMarkup(const RowHTML: string; IndentOverride: Integer): string; //kt //codex 12/20/26
//kt //codex added entire function 12/14/26
const
  CellStyle = ' style="display:block;font:12px Consolas,Courier New,monospace;' + //kt //codex 12/20/26
    'line-height:1.1;padding:1px 8px;white-space:pre">'; //kt //codex 12/20/26
var //kt //codex 12/20/26
  CellStart, Content: string; //kt //codex 12/20/26
  RemovedSpaces: Integer; //kt //codex 12/20/26
begin
  CellStart := '<code'; //kt //codex 12/20/26 -- begin mod --
  if IndentOverride >= 0 then begin
    CellStart := CellStart + ' ' + NoteTableRowIndentAttribute + '="' + IntToStr(IndentOverride) + '"';
  end;
  CellStart := CellStart + CellStyle;
  Content := StripNoteTableIndent(RowHTML, RemovedSpaces);
  if Content = '' then begin
    Result := CellStart + '&nbsp;</code>';
  end else begin
    Result := CellStart + Content + '</code>';
  end; //kt //codex 12/20/26 -- end mod --
end;

function ReadNoteTableRows(const SourceHTML: string; HeaderLength: Integer; out RowMarkup, Reason: string; //kt //codex 12/14/26
  out EndsWithBreak: Boolean; out TableIndent: Integer): Boolean; //kt //codex 12/20/26
//kt //codex added entire function 12/14/26
const
  InlineTags = ' A B BIG CODE EM FONT I MARK S SMALL SPAN STRIKE STRONG SUB SUP TT U ';
var
  BodyHTML, TagName, RowHTML, RowText, TextPart, Formatting: string;
  Tag, NextTag, Highlight: TMatch;
  Tags, OpenFormatting: TStringList;
  Rows: TStringBuilder;
  Position, Index: Integer;
  AfterHeader: Boolean;

  procedure CloseFormatting(FormatIndex: Integer);
  begin
    if OpenFormatting[FormatIndex] <> '' then begin
      RowHTML := RowHTML + '</' + Tags[FormatIndex] + '>';
    end;
    Tags.Delete(FormatIndex);
    OpenFormatting.Delete(FormatIndex);
  end;

  procedure FinishRow;
  var
    FormatIndex: Integer;
    RowIndent: Integer; //kt //codex 12/20/26
  begin
    for FormatIndex := Tags.Count - 1 downto 0 do begin //kt //codex 12/14/26 -- begin mod --
      if OpenFormatting[FormatIndex] <> '' then begin
        RowHTML := RowHTML + '</' + Tags[FormatIndex] + '>';
      end;
    end;
    //kt //codex original --> Rows.Append(NoteTableRowMarkup(RowHTML));
    if StripNoteTableIndent(RowText, RowIndent) = '' then begin //kt //codex 12/20/26 -- begin mod --
      Rows.Append(NoteTableRowMarkup(''));
      Exit;
    end;
    if TableIndent < 0 then begin
      TableIndent := RowIndent;
    end;
    if RowIndent = TableIndent then begin
      Rows.Append(NoteTableRowMarkup(RowHTML));
    end else begin
      Rows.Append(NoteTableRowMarkup(RowHTML, RowIndent));
    end; //kt //codex 12/20/26 -- end mod --
  end;

begin
  Result := False;
  RowMarkup := '';
  Reason := '';
  EndsWithBreak := False;
  TableIndent := -1; //kt //codex 12/20/26
  BodyHTML := Copy(SourceHTML, HeaderLength + 1, MaxInt);
  // A source newline after BR separates markup and does not indent the next row. //kt //codex 12/20/26
  BodyHTML := TRegEx.Replace(BodyHTML, '(<br\s*/?>)[ \t]*(?:\r\n|\r|\n)', '$1', [roIgnoreCase]); //kt //codex 12/20/26
  BodyHTML := StringReplace(BodyHTML, #13#10, ' ', [rfReplaceAll]);
  BodyHTML := StringReplace(BodyHTML, #13, ' ', [rfReplaceAll]);
  BodyHTML := StringReplace(BodyHTML, #10, ' ', [rfReplaceAll]);
  Tags := TStringList.Create;
  OpenFormatting := TStringList.Create;
  Rows := TStringBuilder.Create;
  try
    Position := 1;
    AfterHeader := True;
    RowHTML := '';
    RowText := '';
    Tag := TRegEx.Match(BodyHTML, '<(/?)([A-Za-z][A-Za-z0-9]*)\b((?:[^<>"'']++|"[^"]*"|''[^'']*'')*)>');
    while Tag.Success do begin
      TextPart := Copy(BodyHTML, Position, Tag.Index - Position);
      if Pos('<', TextPart) > 0 then begin
        Reason := 'Unrecognized HTML between table rows.';
        Exit;
      end;
      RowText := RowText + TextPart;
      RowHTML := RowHTML + TextPart;
      Position := Tag.Index + Tag.Length;
      TagName := UpperCase(Tag.Groups[2].Value);
      if not TRegEx.IsMatch(Tag.Groups[3].Value,
        '^(?:\s+(?:class|color|face|size|style|dir|lang)\s*=\s*(?:"[\w\s:#;,.%+-]*"|''[\w\s:#;,.%+-]*''|[\w:#;,.%+-]+))*\s*/?\s*$',
        [roIgnoreCase]) then begin
        Reason := 'Unsupported attributes on <' + TagName + '>.';
        Exit;
      end;
      if (TagName = 'BR') and (Tag.Groups[1].Value = '') then begin
        EndsWithBreak := True;
        if AfterHeader then begin
          if SkipVisualWhitespace(RowText, UpperCase(RowText), 1, Length(RowText)) <= Length(RowText) then begin
            Reason := 'The table header shares its line with other text.';
            Exit;
          end;
          AfterHeader := False;
        end else begin
          FinishRow;
        end;
        RowText := '';
        RowHTML := '';
        for Index := 0 to OpenFormatting.Count - 1 do begin
          RowHTML := RowHTML + OpenFormatting[Index];
        end;
      end else if Pos(' ' + TagName + ' ', InlineTags) = 0 then begin
        Reason := 'Unsupported <' + TagName + '> inside the table.';
        Exit;
      end else if Tag.Groups[1].Value = '' then begin
        Formatting := '';
        if TagName = 'B' then begin
          Formatting := '<b>';
        end else if TagName = 'FONT' then begin
          Highlight := TRegEx.Match(Tag.Groups[3].Value, '\bbackground-color\s*:\s*(#[a-f0-9]{6})(?=[;\s"'']|$)',
            [roIgnoreCase]);
          if Highlight.Success then begin
            Formatting := '<font style="background-color:' + Highlight.Groups[1].Value + '">';
          end;
        end;
        Tags.Add(TagName);
        OpenFormatting.Add(Formatting);
        RowHTML := RowHTML + Formatting;
      end else begin
        Index := Tags.Count - 1;
        // The server emits <B><FONT> medication highlights closed by </B></FONT>.
        if (Index > 0) and (TagName = 'B') and (Tags[Index] = 'FONT') and
           (Tags[Index - 1] = 'B') and (OpenFormatting[Index] <> '') then begin
          NextTag := Tag.NextMatch;
          if NextTag.Success and (NextTag.Groups[1].Value = '/') and
             SameText(NextTag.Groups[2].Value, 'FONT') and (Trim(NextTag.Groups[3].Value) = '') then begin
            TextPart := Copy(BodyHTML, Position, NextTag.Index - Position);
            if Trim(TextPart) = '' then begin
              CloseFormatting(Index);
              CloseFormatting(Index - 1);
              RowHTML := RowHTML + TextPart;
              RowText := RowText + TextPart;
              Tag := NextTag;
              Position := Tag.Index + Tag.Length;
              Tag := Tag.NextMatch;
              Continue;
            end;
          end;
        end;
        if (Index < 0) or (Tags[Index] <> TagName) then begin
          Reason := 'Unexpected closing </' + TagName + '> inside the table.';
          Exit;
        end;
        CloseFormatting(Index);
      end;
      Tag := Tag.NextMatch;
    end;
    TextPart := Copy(BodyHTML, Position, MaxInt);
    if Pos('<', TextPart) > 0 then begin
      Reason := 'Unrecognized HTML at the end of the table.';
      Exit;
    end;
    if Tags.Count > 0 then begin
      Reason := 'Unclosed <' + Tags[Tags.Count - 1] + '> at the end of the table.';
      Exit;
    end;
    RowText := RowText + TextPart;
    if AfterHeader and (SkipVisualWhitespace(RowText, UpperCase(RowText), 1, Length(RowText)) <= Length(RowText)) then begin
      Reason := 'The table header is missing a line break.';
      Exit;
    end;
    if not AfterHeader and (Trim(RowText) <> '') then begin
      EndsWithBreak := False;
      RowHTML := RowHTML + TextPart;
      FinishRow;
    end;
    RowMarkup := Rows.ToString;
    if TableIndent < 0 then begin //kt //codex 12/20/26
      TableIndent := 0; //kt //codex 12/20/26
    end; //kt //codex 12/20/26
    Result := True;
  finally
    Rows.Free;
    OpenFormatting.Free;
    Tags.Free;
  end;
end;

const
  NoteTableHeaderPattern = '^--(?:\s|&nbsp;|\xA0)+\[([^<>\]]+)\](?:\s|&nbsp;|\xA0)*-{5,}'; //kt //codex 12/14/26

function RenderNoteTable(const SourceHTML: string; HeaderLength: Integer; out Reason: string): string;
//kt //codex added entire function 12/14/26
const
  LinkStyle = ' style="color:#fff;font-size:11px;font-weight:normal;margin-left:12px;text-decoration:underline"';
var
  TableGuid: TGUID;
  Header: TMatch;
  RowMarkup, BreakAttribute, HeadingID, OriginalPayload: string; //kt //codex 12/20/26
  EndsWithBreak: Boolean;
  TableIndent: Integer; //kt //codex 12/20/26
begin
  Result := '';
  Header := TRegEx.Match(SourceHTML, NoteTableHeaderPattern, [roIgnoreCase]);
  if not Header.Success then begin
    Reason := 'Unrecognized table header.';
    Exit;
  end;
  if not ReadNoteTableRows(SourceHTML, HeaderLength, RowMarkup, Reason, EndsWithBreak, TableIndent) then begin //kt //codex 12/20/26
    Exit;
  end;
  BreakAttribute := '';
  if EndsWithBreak then begin
    BreakAttribute := ' data-cprs-table-tail="br"';
  end;
  if CreateGUID(TableGuid) <> 0 then begin
    Reason := 'Could not create the table action links.';
    Exit;
  end;
  HeadingID := 'cprs-table-' + Copy(GuidToString(TableGuid), 2, 36);
  OriginalPayload := TNetEncoding.Base64.EncodeBytesToString(TEncoding.UTF8.GetBytes(SourceHTML)); //kt //codex 12/20/26
  OriginalPayload := StringReplace(OriginalPayload, #13, '', [rfReplaceAll]); //kt //codex 12/20/26
  OriginalPayload := StringReplace(OriginalPayload, #10, '', [rfReplaceAll]); //kt //codex 12/20/26
  // A span keeps the wrapper valid inside both note paragraphs and list items.
  Result := '<span class="' + NoteTableClass + '"' + BreakAttribute + //kt //codex 12/14/26 -- begin mod --
    ' ' + NoteTableIDAttribute + '="' + HeadingID + '"' + //kt //codex 12/20/26
    ' ' + NoteTableIndentAttribute + '="' + IntToStr(TableIndent) + '"' + //kt //codex 12/20/26
    ' ' + NoteTableOriginalAttribute + '="' + //kt //codex 12/20/26
    OriginalPayload + '"' + //kt //codex 12/20/26
    ' contenteditable="false" style="display:block;margin-bottom:1em;overflow-x:auto;overflow-y:hidden;' +
    'border:1px solid #9fbad0;border-radius:4px;background:#fff;color:#202020;padding-bottom:14px">' +
    '<b style="display:block;background:#2f75b5;color:#fff;' +
    'font: bold 12px Segoe UI,Tahoma,Arial,sans-serif;padding:5px 8px">' +
    '<strong id="' + HeadingID + '">' + Header.Groups[1].Value + '</strong>' +
    '<a href="' + NoteTableEditURL + HeadingID + '"' + LinkStyle + '>Edit</a>' +
    '<a href="' + NoteTableDeleteURL + HeadingID + '"' + LinkStyle + '>Delete</a>' +
    '</b>' + RowMarkup + '</span>'; //kt //codex 12/14/26 -- end mod --
end;

function ReadNoteTableIndent(const Tag, Attribute: string; DefaultIndent: Integer): Integer;
//kt //codex added entire function 12/20/26
var
  Indent: TMatch;
begin
  //kt //codex 12/20/26 -- prior code below --
  //kt //codex original --> Indent := TRegEx.Match(Tag, '\s' + Attribute +
  //kt //codex original -->   '\s*=\s*(?:"(\d+)"|''(\d+)''|(\d+)(?=\s|>))', [roIgnoreCase]);
  //kt //codex original --> if Indent.Success then begin
  //kt //codex original -->   Result := StrToIntDef(Indent.Groups[1].Value + Indent.Groups[2].Value + Indent.Groups[3].Value, DefaultIndent);
  Indent := TRegEx.Match(Tag, '\s' + Attribute + //kt //codex 12/20/26 -- begin mod --
    '\s*=\s*(["'']?)([0-9]+)\1(?=\s|/?>)', [roIgnoreCase]);
  if Indent.Success then begin
    Result := StrToIntDef(Indent.Groups[2].Value, DefaultIndent); //kt //codex 12/20/26 -- end mod --
  end else begin
    Result := DefaultIndent;
  end;
end;

function NoteTableRowIndent(const RowMarkup: string): Integer;
//kt //codex added entire function 12/20/26
begin
  Result := ReadNoteTableIndent(RowMarkup, NoteTableRowIndentAttribute, -1);
end;

function NoteTableTextFromMarkup(const Markup: string; EndsWithBreak: Boolean;
  TableIndent: Integer): string; //kt //codex 12/20/26
//kt //codex added entire function 12/14/26
const
  TagAttributes = '(?:[^<>"'']++|"[^"]*"|''[^'']*'')*';
var
  HeaderContainer, Heading, Row: TMatch; //kt //codex 12/14/26
  RowTag: TRegEx;
  UpperMarkup, RowHTML: string;
  Rows: TStringBuilder;
  Position, CloseStart, CloseEnd: Integer;
  RowIndent, RemovedSpaces: Integer; //kt //codex 12/20/26
begin
  Position := 1; //kt //codex 12/14/26 -- begin mod --
  HeaderContainer := TRegEx.Match(Markup, '^\s*<b\b' + TagAttributes + '>', [roIgnoreCase]);
  if HeaderContainer.Success then begin
    Position := HeaderContainer.Index + HeaderContainer.Length;
  end;
  Heading := TRegEx.Match(Copy(Markup, Position, MaxInt),
    '^\s*<strong\b' + TagAttributes + '>([^<>\]]+)</strong\s*>', [roIgnoreCase]);
  if not Heading.Success then begin
    raise EConvertError.Create('A formatted table is missing its heading.');
  end;
  UpperMarkup := UpperCase(Markup);
  Inc(Position, Heading.Index + Heading.Length - 1);
  if HeaderContainer.Success then begin
    CloseStart := FindTag(UpperMarkup, '/B', Position, Length(Markup));
    CloseEnd := 0;
    if CloseStart > 0 then begin
      CloseEnd := FindTagEnd(Markup, CloseStart, Length(Markup));
    end;
    if CloseEnd = 0 then begin
      raise EConvertError.Create('A formatted table is missing the end of its header.');
    end;
    Position := CloseEnd + 1;
  end; //kt //codex 12/14/26 -- end mod --
  RowTag := TRegEx.Create('<code\b' + TagAttributes + '>', [roIgnoreCase]);
  Rows := TStringBuilder.Create;
  try
    Rows.Append('-- [' + Heading.Groups[1].Value + '] ---------');
    Position := SkipVisualWhitespace(Markup, UpperMarkup, Position, Length(Markup));
    while Position <= Length(Markup) do begin
      Row := RowTag.Match(Markup, Position);
      if not Row.Success or (Row.Index <> Position) then begin
        raise EConvertError.Create('A formatted table contains unexpected markup between rows.');
      end;
      Inc(Position, Row.Length);
      CloseStart := FindTag(UpperMarkup, '/CODE', Position, Length(Markup));
      CloseEnd := 0;
      if CloseStart > 0 then begin
        CloseEnd := FindTagEnd(Markup, CloseStart, Length(Markup));
      end;
      if CloseEnd = 0 then begin
        raise EConvertError.Create('A formatted table has an incomplete row.');
      end;
      RowHTML := Copy(Markup, Position, CloseStart - Position);
      if SameText(Trim(RowHTML), '&nbsp;') or (Trim(RowHTML) = #160) then begin
        RowHTML := '';
      end;
      //kt //codex original --> Rows.Append('<BR>' + RowHTML);
      Rows.Append('<BR>'); //kt //codex 12/20/26 -- begin mod --
      RowIndent := NoteTableRowIndent(Row.Value);
      if RowIndent < 0 then begin
        RowIndent := TableIndent;
      end;
      if (RowHTML <> '') and (RowIndent >= 0) then begin
        RowHTML := StripNoteTableIndent(RowHTML, RemovedSpaces);
        if (RowHTML <> '') and (RowIndent > 0) then begin
          Rows.Append(DupeString('&nbsp;', RowIndent));
        end;
      end;
      Rows.Append(RowHTML); //kt //codex 12/20/26 -- end mod --
      Position := SkipVisualWhitespace(Markup, UpperMarkup, CloseEnd + 1, Length(Markup));
    end;
    if EndsWithBreak then begin
      Rows.Append('<BR>');
    end;
    Result := Rows.ToString;
  finally
    Rows.Free;
  end;
end;

function FormatNoteTables(const AHTML: string; out Converted: Integer; Skipped: TStrings; //kt //codex 12/21/26
  const OnlyNames: TStrings): string; //kt //codex 12/21/26
//kt //codex added entire function 12/14/26
var
  Tables: THTMLTableRanges;
  TableRange: THTMLTableRange;
  UpperHTML, SourceHTML, Formatted, Reason: string;
  Index, EndOffset, DivEnd, PreviousOpen, PreviousClose: Integer;
begin
  Result := AHTML;
  Converted := 0;
  Skipped.Clear;
  UpperHTML := UpperCase(AHTML);
  FindTables(AHTML, UpperHTML, Tables);
  for Index := High(Tables) downto Low(Tables) do begin
    TableRange := Tables[Index];
    if Assigned(OnlyNames) and (OnlyNames.IndexOf(Trim(TableRange.Name)) < 0) then begin //kt //codex 12/21/26
      Continue; //kt //codex 12/21/26
    end; //kt //codex 12/21/26
    // Only convert a header in text, never a marker inside an HTML tag.
    PreviousOpen := LastDelimiter('<', Copy(AHTML, 1, TableRange.StartOffset));
    PreviousClose := LastDelimiter('>', Copy(AHTML, 1, TableRange.StartOffset));
    if PreviousOpen > PreviousClose then begin
      Skipped.Insert(0, TableRange.Name + ' - The table header is inside an HTML tag.');
      Continue;
    end;
    EndOffset := TableRange.EndOffset;
    DivEnd := FindTag(UpperHTML, '/DIV', TableRange.HeaderEndOffset + 1, EndOffset);
    if DivEnd > 0 then begin
      EndOffset := DivEnd - 1;
    end;
    SourceHTML := Copy(AHTML, TableRange.StartOffset + 1, EndOffset - TableRange.StartOffset);
    Formatted := RenderNoteTable(SourceHTML,
      TableRange.HeaderEndOffset - TableRange.StartOffset, Reason);
    if Formatted = '' then begin
      Skipped.Insert(0, TableRange.Name + ' - ' + Reason);
      Continue;
    end;
    Delete(Result, TableRange.StartOffset + 1, Length(SourceHTML));
    Insert(Formatted, Result, TableRange.StartOffset + 1);
    Inc(Converted);
  end;
end;

function RestoreNoteTextTables(const AHTML: string; out Converted: Integer): string;
//kt //codex added entire function 12/14/26
var
  Tags: TMatchCollection;
  Wrapper, Payload, Header: TMatch;
  UpperHTML, SourceHTML, RowMarkup, Reason: string;
  Index, ContentStart, CloseStart, CloseEnd, NextSpan: Integer;
  TableIndent, ValidatedIndent: Integer; //kt //codex 12/20/26
  EndsWithBreak: Boolean;
begin
  Result := AHTML;
  Converted := 0;
  UpperHTML := UpperCase(AHTML);
  if (Pos(UpperCase(NoteTableClass), UpperHTML) = 0) and //kt //codex 12/20/26
    (Pos('DATA-CPRS-NOTE-TABLE', UpperHTML) = 0) then begin //kt //codex 12/20/26
    Exit; //kt //codex 12/20/26
  end; //kt //codex 12/20/26
  Tags := TRegEx.Matches(AHTML, '<span\b(?:[^<>"'']++|"[^"]*"|''[^'']*'')*>', [roIgnoreCase]);
  for Index := Tags.Count - 1 downto 0 do begin
    Wrapper := Tags[Index];
    //kt //codex original --> Payload := TRegEx.Match(Wrapper.Value, '\sdata-cprs-note-table\s*=\s*["'']?([A-Za-z0-9+/=]+)', [roIgnoreCase]);
    Payload := TRegEx.Match(Wrapper.Value, //kt //codex 12/20/26
      '\s(?:' + NoteTableOriginalAttribute + '|data-cprs-note-table)\s*=\s*["'']?([A-Za-z0-9+/=]+)', [roIgnoreCase]); //kt //codex 12/20/26
    if not Payload.Success and not TRegEx.IsMatch(Wrapper.Value,
      '\sclass\s*=\s*(?:"cprs-note-table"|''cprs-note-table''|cprs-note-table(?=\s|>))', [roIgnoreCase]) then begin
      Continue;
    end;
    ContentStart := Wrapper.Index + Wrapper.Length;
    CloseStart := FindTag(UpperHTML, '/SPAN', ContentStart, Length(AHTML));
    NextSpan := FindTag(UpperHTML, 'SPAN', ContentStart, Length(AHTML));
    if (CloseStart = 0) or ((NextSpan > 0) and (NextSpan < CloseStart)) then begin
      raise EConvertError.Create('A formatted table wrapper is incomplete.');
    end;
    CloseEnd := FindTagEnd(AHTML, CloseStart, Length(AHTML));
    if CloseEnd = 0 then begin
      raise EConvertError.Create('A formatted table wrapper is incomplete.');
    end;
    if Payload.Success then begin
      // Preserve the original markup of an untouched table, including older drafts. //kt //codex 12/20/26
      SourceHTML := TEncoding.UTF8.GetString(TNetEncoding.Base64.DecodeStringToBytes(Payload.Groups[1].Value));
    end else begin
      EndsWithBreak := TRegEx.IsMatch(Wrapper.Value,
        '\sdata-cprs-table-tail\s*=\s*(?:"br"|''br''|br(?=\s|>))', [roIgnoreCase]);
      //kt //codex original --> SourceHTML := NoteTableTextFromMarkup(Copy(AHTML, ContentStart, CloseStart - ContentStart), EndsWithBreak);
      TableIndent := ReadNoteTableIndent(Wrapper.Value, NoteTableIndentAttribute, -1); //kt //codex 12/20/26
      SourceHTML := NoteTableTextFromMarkup(Copy(AHTML, ContentStart, CloseStart - ContentStart), //kt //codex 12/20/26
        EndsWithBreak, TableIndent); //kt //codex 12/20/26
    end;
    Header := TRegEx.Match(SourceHTML, NoteTableHeaderPattern, [roIgnoreCase]);
    if not Header.Success or not ReadNoteTableRows(SourceHTML, Header.Length, RowMarkup, Reason, //kt //codex 12/20/26
      EndsWithBreak, ValidatedIndent) then begin //kt //codex 12/20/26
      raise EConvertError.Create('A formatted table could not be converted to tagged text. ' + Reason);
    end;
    Delete(Result, Wrapper.Index, CloseEnd - Wrapper.Index + 1);
    Insert(SourceHTML, Result, Wrapper.Index);
    Inc(Converted);
  end;
end;

function IsAsteriskBullet(const AHTML, AUpperHTML: string;
  const AStart, AEnd: Integer): Boolean;

var
  VisibleText: string;
begin
  VisibleText := Trim(TextBetweenTags(AHTML, AStart, AEnd));
  Result := VisibleText = '*';
end;

function TryFindTopicTitle(const AHTML, AUpperHTML: string;
  const ATagStart, ATagEnd, ALimit: Integer; const ARequireAsterisk: Boolean;
  out ATitle: string; out ATitleStart, ATitleEnd, ANarrativeStart: Integer): Boolean;

var
  UStart: Integer;
  UStartEnd: Integer;
  UEnd: Integer;
  UEndEnd: Integer;
begin
  Result := False;
  ATitle := '';
  ATitleStart := 0;
  ATitleEnd := 0;
  ANarrativeStart := 0;
  UStart := FindTag(AUpperHTML, 'U', ATagEnd + 1, ALimit);
  if UStart = 0 then begin
    Exit;
  end;
  if ARequireAsterisk and not IsAsteriskBullet(AHTML, AUpperHTML,
    ATagEnd + 1, UStart - 1) then begin
    Exit;
  end;
  UStartEnd := FindTagEnd(AHTML, UStart, ALimit);
  UEnd := FindTag(AUpperHTML, '/U', UStartEnd + 1, ALimit);
  if UEnd = 0 then begin
    Exit;
  end;
  UEndEnd := FindTagEnd(AHTML, UEnd, ALimit);
  if (UStartEnd = 0) or (UEndEnd = 0) then begin
    Exit;
  end;
  ATitle := Trim(StringReplace(DecodeBasicHTMLEntities(Copy(AHTML,
    UStartEnd + 1, UEnd - UStartEnd - 1)), #160, ' ', [rfReplaceAll]));
  if ATitle = '' then begin
    Exit;
  end;
  ATitleStart := UStartEnd;
  ATitleEnd := UEnd - 1;
  ANarrativeStart := UEndEnd;
  Result := True;
end;

procedure AddTopicRange(var ATopics: THTMLTopicRanges; const AName,
  ABulletStyle: string; const AStartOffset, ATitleStartOffset,
  ATitleEndOffset, ANarrativeStartOffset: Integer);
var
  Index: Integer;
begin
  Index := Length(ATopics);
  SetLength(ATopics, Index + 1);
  ATopics[Index].Name := AName;
  ATopics[Index].BulletStyle := ABulletStyle;
  ATopics[Index].StartOffset := AStartOffset;
  ATopics[Index].TitleStartOffset := ATitleStartOffset;
  ATopics[Index].TitleEndOffset := ATitleEndOffset;
  ATopics[Index].NarrativeStartOffset := ANarrativeStartOffset;
  ATopics[Index].EndOffset := ANarrativeStartOffset;
  ATopics[Index].TextEndOffset := ANarrativeStartOffset;
  ATopics[Index].InsertionOffset := ANarrativeStartOffset;
  ATopics[Index].AsOfDateOffset := -1;
end;

procedure FindTopics(const AHTML, AUpperHTML: string; const AHPIContentStart, AHPIEnd: Integer; out ATopics: THTMLTopicRanges);
var
  SearchPosition: Integer;
  LIStart: Integer;
  PStart: Integer;
  TagStart: Integer;
  TagEnd: Integer;
  TitleStart: Integer;
  TitleEnd: Integer;
  NarrativeStart: Integer;
  Title: string;
  IsParagraph: Boolean;
  NextLI: Integer;
  NextP: Integer;
  TitleLimit: Integer;
  Index: Integer;
begin
  SetLength(ATopics, 0);
  SearchPosition := AHPIContentStart + 1;
  while SearchPosition <= AHPIEnd do begin
    LIStart := FindTag(AUpperHTML, 'LI', SearchPosition, AHPIEnd);
    PStart := FindTag(AUpperHTML, 'P', SearchPosition, AHPIEnd);
    if (LIStart = 0) and (PStart = 0) then begin
      Break;
    end;
    IsParagraph := (PStart > 0) and ((LIStart = 0) or (PStart < LIStart));
    if IsParagraph then begin
      TagStart := PStart;
    end else begin
      TagStart := LIStart;
    end;
    TagEnd := FindTagEnd(AHTML, TagStart, AHPIEnd);
    if TagEnd = 0 then begin
      Break;
    end;
    NextLI := FindTag(AUpperHTML, 'LI', TagEnd + 1, AHPIEnd);
    NextP := FindTag(AUpperHTML, 'P', TagEnd + 1, AHPIEnd);
    TitleLimit := AHPIEnd;
    if NextLI > 0 then begin
      TitleLimit := NextLI - 1;
    end;
    if (NextP > 0) and (NextP - 1 < TitleLimit) then begin
      TitleLimit := NextP - 1;
    end;
    if TryFindTopicTitle(AHTML, AUpperHTML, TagStart, TagEnd, TitleLimit,
      IsParagraph, Title, TitleStart, TitleEnd, NarrativeStart) then begin
      if IsParagraph then begin
        AddTopicRange(ATopics, Title, 'asterisk-paragraph', TagStart - 1,
          TitleStart, TitleEnd, NarrativeStart);
      end else begin
        AddTopicRange(ATopics, Title, 'html-li', TagStart - 1,
          TitleStart, TitleEnd, NarrativeStart);
      end;
    end;
    SearchPosition := TagEnd + 1;
  end;

  for Index := Low(ATopics) to High(ATopics) do begin
    if Index < High(ATopics) then begin
      ATopics[Index].EndOffset := ATopics[Index + 1].StartOffset;
    end else begin
      ATopics[Index].EndOffset := AHPIEnd;
    end;
  end;
end;

function FindAsOfDate(const AHTML, AUpperHTML: string; const AStartOffset,
  AEndOffset: Integer; const AsOfDate: TDateTime): Integer;

var
  Variants: array[0..3] of string;
  Index: Integer;
  Candidate: Integer;
  Best: Integer;
  AfterDate: Integer;
begin
  Variants[0] := FormatDateTime('m/d/yy', AsOfDate);
  Variants[1] := FormatDateTime('mm/dd/yy', AsOfDate);
  Variants[2] := FormatDateTime('m/d/yyyy', AsOfDate);
  Variants[3] := FormatDateTime('mm/dd/yyyy', AsOfDate);
  Best := 0;
  for Index := Low(Variants) to High(Variants) do begin
    Candidate := PosEx(UpperCase(Variants[Index]), AUpperHTML,
      AStartOffset + 1);
    while (Candidate > 0) and (Candidate <= AEndOffset) do begin
      AfterDate := Candidate + Length(Variants[Index]);
      if (AfterDate <= Length(AHTML)) and (AfterDate <= AEndOffset + 1) and
         (AHTML[AfterDate] = ':') then begin
        if (Best = 0) or (Candidate > Best) then begin
          Best := Candidate;
        end;
        Break;
      end;
      Candidate := PosEx(UpperCase(Variants[Index]), AUpperHTML,
        Candidate + 1);
    end;
  end;
  if Best = 0 then begin
    Result := -1;
  end else begin
    Result := Best - 1;
  end;
end;

function FindVisibleAsOfDate(const AHTML: string; const AStartOffset,
  AEndOffset: Integer; const AsOfDate: TDateTime): Integer;
//kt //codex added entire function 11/1/26
var
  VisibleText: string;
  SourceOffsets: array of Integer;
  Position: Integer;
  TagEnd: Integer;
  EntityEnd: Integer;
  Candidate: Integer;
  AfterDate: Integer;
  VariantIndex: Integer;
  VisibleLength: Integer;
  Variants: array[0..7] of string;
  Token: string;
  Value: Char;
begin
  Result := -1;
  SetLength(VisibleText, Length(AHTML));
  SetLength(SourceOffsets, Length(AHTML));
  VisibleLength := 0;
  Position := AStartOffset + 1;
  while (Position <= AEndOffset) and (Position <= Length(AHTML)) do begin
    if AHTML[Position] = '<' then begin
      TagEnd := PosEx('>', AHTML, Position + 1);
      if (TagEnd = 0) or (TagEnd > AEndOffset) then begin
        Break;
      end;
      Position := TagEnd + 1;
      Continue;
    end;
    Value := AHTML[Position];
    if Value = '&' then begin
      EntityEnd := PosEx(';', AHTML, Position + 1);
      if (EntityEnd > 0) and (EntityEnd <= AEndOffset) and
         (EntityEnd - Position <= 10) then begin
        Token := Copy(AHTML, Position, EntityEnd - Position + 1);
        if SameText(Token, '&nbsp;') or SameText(Token, '&#160;') or
           SameText(Token, '&#xA0;') then begin
          Value := ' ';
        end else begin
          Value := #1;
        end;
        Inc(VisibleLength);
        SourceOffsets[VisibleLength - 1] := Position - 1;
        VisibleText[VisibleLength] := Value;
        Position := EntityEnd + 1;
        Continue;
      end;
    end;
    Inc(VisibleLength);
    SourceOffsets[VisibleLength - 1] := Position - 1;
    VisibleText[VisibleLength] := Value;
    Inc(Position);
  end;
  SetLength(VisibleText, VisibleLength);
  Variants[0] := FormatDateTime('m/d/yy', AsOfDate);
  Variants[1] := FormatDateTime('mm/d/yy', AsOfDate);
  Variants[2] := FormatDateTime('m/dd/yy', AsOfDate);
  Variants[3] := FormatDateTime('mm/dd/yy', AsOfDate);
  Variants[4] := FormatDateTime('m/d/yyyy', AsOfDate);
  Variants[5] := FormatDateTime('mm/d/yyyy', AsOfDate);
  Variants[6] := FormatDateTime('m/dd/yyyy', AsOfDate);
  Variants[7] := FormatDateTime('mm/dd/yyyy', AsOfDate);
  for VariantIndex := Low(Variants) to High(Variants) do begin
    Candidate := PosEx(Variants[VariantIndex], VisibleText, 1);
    while Candidate > 0 do begin
      AfterDate := Candidate + Length(Variants[VariantIndex]);
      if ((Candidate = 1) or not CharInSet(VisibleText[Candidate - 1], ['0'..'9', '/'])) and
         (AfterDate <= Length(VisibleText)) and (VisibleText[AfterDate] = ':') then begin
        Result := SourceOffsets[Candidate - 1];
        Exit;
      end;
      Candidate := PosEx(Variants[VariantIndex], VisibleText, Candidate + 1);
    end;
  end;
end;

procedure CompleteTopicRanges(const AHTML, AUpperHTML: string; const AsOfDate: TDateTime; const ATables: THTMLTableRanges; var ATopics: THTMLTopicRanges);
var
  TopicIndex: Integer;
  TableIndex: Integer;
begin
  for TopicIndex := Low(ATopics) to High(ATopics) do begin
    ATopics[TopicIndex].TextEndOffset := ATopics[TopicIndex].EndOffset;
    for TableIndex := Low(ATables) to High(ATables) do begin
      if (ATables[TableIndex].StartOffset >=
          ATopics[TopicIndex].NarrativeStartOffset) and
         (ATables[TableIndex].StartOffset < ATopics[TopicIndex].EndOffset) then begin
        ATopics[TopicIndex].TextEndOffset := ATables[TableIndex].StartOffset;
        Break;
      end;
    end;
    ATopics[TopicIndex].InsertionOffset :=
      ATopics[TopicIndex].TextEndOffset;
    //kt //codex original --> ATopics[TopicIndex].AsOfDateOffset := FindAsOfDate(AHTML, AUpperHTML,
    ATopics[TopicIndex].AsOfDateOffset := FindVisibleAsOfDate(AHTML, //kt //codex 11/1/26
      ATopics[TopicIndex].NarrativeStartOffset,
      ATopics[TopicIndex].TextEndOffset, AsOfDate);
  end;
end;

function IsOffsetInHPI(const AOffset, AHPIContentStart, AHPIEnd: Integer): Boolean;
begin
  Result := (AHPIContentStart >= 0) and (AOffset >= AHPIContentStart) and
    (AOffset < AHPIEnd);
end;

function TopicNameForOffset(const AOffset: Integer;
  const ATopics: THTMLTopicRanges): string;

var
  Index: Integer;
begin
  Result := '';
  for Index := Low(ATopics) to High(ATopics) do begin
    if (AOffset >= ATopics[Index].StartOffset) and
       (AOffset < ATopics[Index].EndOffset) then begin
      Result := ATopics[Index].Name;
      Exit;
    end;
  end;
end;

procedure AddTopicJSON(AArray: TJSONArray; const ATopic: THTMLTopicRange;
  const AsOfDate: TDateTime);

var
  Item: TJSONObject;
begin
  Item := TJSONObject.Create;
  Item.AddPair('name', ATopic.Name);
  Item.AddPair('bulletStyle', ATopic.BulletStyle);
  AddInteger(Item, 'startOffset', ATopic.StartOffset);
  AddInteger(Item, 'titleStartOffset', ATopic.TitleStartOffset);
  AddInteger(Item, 'titleEndOffset', ATopic.TitleEndOffset);
  AddInteger(Item, 'narrativeStartOffset', ATopic.NarrativeStartOffset);
  AddInteger(Item, 'textEndOffset', ATopic.TextEndOffset);
  AddInteger(Item, 'endOffset', ATopic.EndOffset);
  AddInteger(Item, 'insertionOffset', ATopic.InsertionOffset);
  AddInteger(Item, 'asOfDateOffset', ATopic.AsOfDateOffset);
  AddBoolean(Item, 'requiresAsOfDate', ATopic.AsOfDateOffset < 0);
  Item.AddPair('asOfDateText', FormatDateTime('m/d/yy', AsOfDate));
  if ATopic.AsOfDateOffset < 0 then begin
    Item.AddPair('datePrefixWhenMissing',
      FormatDateTime('m/d/yy', AsOfDate) + ': '); //kt //codex 10/20/26
  end else begin
    Item.AddPair('datePrefixWhenMissing', ''); //kt //codex 10/20/26
  end;
  Item.AddPair('insertionRule',
    'Append after topic narrative and before its first table or next topic.'); //kt //codex 10/20/26
  Item.AddPair('htmlSuffixAfterInsertedText', '<BR>');
  AArray.AddElement(Item);
end;

procedure AddTableJSON(AArray: TJSONArray; const ATable: THTMLTableRange;
  const AHPIContentStart, AHPIEnd: Integer; const ATopics: THTMLTopicRanges);

var
  Item: TJSONObject;
begin
  Item := TJSONObject.Create;
  Item.AddPair('name', ATable.Name);
  AddInteger(Item, 'startOffset', ATable.StartOffset);
  AddInteger(Item, 'headerEndOffset', ATable.HeaderEndOffset);
  AddInteger(Item, 'bodyStartOffset', ATable.HeaderEndOffset);
  AddInteger(Item, 'bodyEndOffset', ATable.EndOffset);
  AddInteger(Item, 'endOffset', ATable.EndOffset);
  AddBoolean(Item, 'inHPI', IsOffsetInHPI(ATable.StartOffset,
    AHPIContentStart, AHPIEnd));
  Item.AddPair('topicName', TopicNameForOffset(ATable.StartOffset, ATopics));
  AArray.AddElement(Item);
end;

function AnalyzeHTMLNote(const AHTML: string): TJSONObject;

begin
  Result := AnalyzeHTMLNote(AHTML, Date);
end;

function AnalyzeHTMLNote(const AHTML: string;
  const AsOfDate: TDateTime): TJSONObject;

const
  HPI_MARKER = 'HISTORY OF PRESENT ILLNESS (HPI):';
  PMH_MARKER = 'PAST MEDICAL HISTORY (PMH)';
var
  UpperHTML: string;
  HPIStart: Integer;
  HPIContentStart: Integer;
  HPIEnd: Integer;
  MarkerTagEnd: Integer;
  Tables: THTMLTableRanges;
  Topics: THTMLTopicRanges;
  TopicsJSON: TJSONArray;
  TablesJSON: TJSONArray;
  WarningsJSON: TJSONArray;
  HPIJSON: TJSONObject;
  Index: Integer;
begin
  Result := TJSONObject.Create;
  try
    UpperHTML := UpperCase(AHTML);
    FindTables(AHTML, UpperHTML, Tables);
    HPIStart := Pos(HPI_MARKER, UpperHTML);
    HPIContentStart := -1;
    HPIEnd := -1;
    SetLength(Topics, 0);
    if HPIStart > 0 then begin
      MarkerTagEnd := PosEx('>', AHTML, HPIStart + Length(HPI_MARKER) - 1);
      if MarkerTagEnd = 0 then begin
        HPIContentStart := HPIStart + Length(HPI_MARKER) - 1;
      end else begin
        HPIContentStart := MarkerTagEnd;
      end;
      HPIEnd := PosEx(PMH_MARKER, UpperHTML, HPIContentStart + 1);
      if HPIEnd = 0 then begin
        HPIEnd := Length(AHTML) + 1;
      end;
      Dec(HPIEnd);
      FindTopics(AHTML, UpperHTML, HPIContentStart, HPIEnd, Topics);
      CompleteTopicRanges(AHTML, UpperHTML, AsOfDate, Tables, Topics);
    end;

    Result.AddPair('offsetUnit', 'zero-based UTF-16 code units; end offsets are exclusive');
    AddInteger(Result, 'sourceLength', Length(AHTML));
    Result.AddPair('asOfDate', FormatDateTime('yyyy-mm-dd', AsOfDate));

    HPIJSON := TJSONObject.Create;
    AddBoolean(HPIJSON, 'found', HPIStart > 0);
    AddInteger(HPIJSON, 'startOffset', HPIStart - 1);
    AddInteger(HPIJSON, 'contentStartOffset', HPIContentStart);
    AddInteger(HPIJSON, 'endOffset', HPIEnd);
    Result.AddPair('hpi', HPIJSON);

    TopicsJSON := TJSONArray.Create;
    for Index := Low(Topics) to High(Topics) do begin
      AddTopicJSON(TopicsJSON, Topics[Index], AsOfDate);
    end;
    Result.AddPair('topics', TopicsJSON);

    TablesJSON := TJSONArray.Create;
    for Index := Low(Tables) to High(Tables) do begin
      AddTableJSON(TablesJSON, Tables[Index], HPIContentStart, HPIEnd, Topics);
    end;
    Result.AddPair('tables', TablesJSON);

    WarningsJSON := TJSONArray.Create;
    if HPIStart = 0 then begin
      WarningsJSON.AddElement(TJSONString.Create('HPI start marker was not found.'));
    end else if PosEx(PMH_MARKER, UpperHTML, HPIContentStart + 1) = 0 then begin
      WarningsJSON.AddElement(TJSONString.Create('PMH start marker was not found; HPI extends to the end of the source.'));
    end;
    Result.AddPair('warnings', WarningsJSON);
  except
    Result.Free;
    raise;
  end;
end;

end.
