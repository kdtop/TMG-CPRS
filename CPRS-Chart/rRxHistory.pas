unit rRxHistory;
//kt //codex 11/2/26 -- Added entire unit

interface

uses
  System.Classes, uCore, ORFn, ORNet;

function ListRxHistory(Dest: TStrings; SDT: TFMDateTime = 0; EDT: TFMDateTime = 9999999): string;
function ListRxHistoryForNote(Dest: TStrings; const TIUIEN: string): string; //kt //codex 11/3/26
function ListRxHistorySummary(Dest: TStrings; UseParsedText: Boolean = False; SDT: TFMDateTime = 0; EDT: TFMDateTime = 9999999): string;
function ListRxHistoryNotes(Dest: TStrings; const MedicationIEN: string; SDT: TFMDateTime = 0; EDT: TFMDateTime = 9999999): string;

implementation

function RxHistoryCommand(Dest: TStrings; const Params: string; SDT, EDT: TFMDateTime): string;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original --> Index: Integer;
//kt //codex original --> begin
//kt //codex original --> Result := '-1^A destination for medication history was not supplied.';
//kt //codex original --> if not Assigned(Dest) then begin
//kt //codex original --> Exit;
//kt //codex original --> end;
//kt //codex original --> Dest.Clear;
//kt //codex original --> Result := sCallV('TMG RPC RXHX CMD', [Patient.DFN, Params, SDT, EDT]);
//kt //codex original --> if Result = '' then begin
//kt //codex original --> Result := '-1^The medication history RPC returned no status.';
//kt //codex original --> Exit;
//kt //codex original --> end;
//kt //codex original --> if Result = '1^OK' then begin
//kt //codex original --> for Index := 1 to RPCBrokerV.Results.Count - 1 do begin
//kt //codex original --> Dest.Add(RPCBrokerV.Results[Index]);
//kt //codex original --> end;
//kt //codex original --> end;
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  Index: Integer;
  BrokerResults: TStringList;
begin
  Result := '-1^A destination for medication history was not supplied.';
  if not Assigned(Dest) then begin
    Exit;
  end;
  Dest.Clear;
  BrokerResults := TStringList.Create;
  try
    tCallV(BrokerResults, 'TMG RPC RXHX CMD', [Patient.DFN, Params, SDT, EDT]);
    if BrokerResults.Count > 0 then begin
      Result := BrokerResults[0];
    end else begin
      Result := '';
    end;
    if Result = '' then begin
      Result := '-1^The medication history RPC returned no status.';
      Exit;
    end;
    if Result = '1^OK' then begin
      for Index := 1 to BrokerResults.Count - 1 do begin
        Dest.Add(BrokerResults[Index]);
      end;
    end;
  finally
    BrokerResults.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

function ListRxHistory(Dest: TStrings; SDT, EDT: TFMDateTime): string;
// TMGRESULT(#)="0^<TIU document IEN>^<document FMDT>" -- table metadata.
//     NOTE: Each 0 line applies to subsequent medication lines until the next 0 line.
// TMGRESULT(#)="1^<medication line>" -- 1 line entry from an incoming table.  (repeat for each line of the med list)
// TMGRESULT(#)="2^<medication line>" -- 1 line entry from final table.        (repeat for each line of the med list)
// Each Medication line syntax-> original text^parsed text^medication IEN^name^strength^units.
begin
  Result := RxHistoryCommand(Dest, 'LIST ALL', SDT, EDT);
end;

function ListRxHistoryForNote(Dest: TStrings; const TIUIEN: string): string;
//kt //codex added entire function 11/3/26
// Returns LIST ALL format for one note belonging to the current patient.
begin
  Result := RxHistoryCommand(Dest, 'LIST 1 TIU:' + TIUIEN, 0, 9999999);
end;

function ListRxHistorySummary(Dest: TStrings; UseParsedText: Boolean; SDT, EDT: TFMDateTime): string;
//Get grouped info, by drug name, summarized over potentially many notes.
//If UserParseText=TRUE, then a parse version of text is returned.  If FALSE, then raw text as found in note returned.
//NOTE: observations of identical text, not proof of continuous use.

 // TMGRESULT(#)="0^<medication name>" <-- heading; blank for unmatched lines.
 // TMGRESULT(#)="1^<medication text>^<first FMDT>^<last FMDT>".
 //kt //codex original --> TMGRESULT(#)="1.5^<TIU IEN>^<note title>^<note FMDT>" (one line per note).
 // TMGRESULT(#)="1.5^<TIU IEN>^<note title>^<note FMDT>^<author name>" (one per note). //kt //codex 11/3/26
 // TMGRESULT(#)="2^<medication IEN>^<name>^<strength>^<units>".
 //kt //codex original --> Type 2 lines apply to the preceding type 1 line and may be repeated.
 // Types 1.5 and 2 apply to the preceding type 1 line and may be repeated. //kt //codex 11/3/26
 // Incoming and final observations are combined; dates are first and last

var
  Params: string;
begin
  Params := 'LIST SUMMARY';
  if UseParsedText then begin
    Params := Params + ':PARSED';
  end;
  Result := RxHistoryCommand(Dest, Params, SDT, EDT);
end;

function ListRxHistoryNotes(Dest: TStrings; const MedicationIEN: string; SDT, EDT: TFMDateTime): string;
//Return a list of TIU notes that contain the specified medication.

  //  TMGRESULT(#)="<TIU document IEN>^<document FMDT>".
  //  Each matching note is returned once, even if multiple table lines match.

begin
  Result := RxHistoryCommand(Dest, 'LIST TIU:' + MedicationIEN, SDT, EDT);
end;

end.
