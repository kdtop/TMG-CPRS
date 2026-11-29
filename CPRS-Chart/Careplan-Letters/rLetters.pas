unit rLetters;
//VEFA-261 added entire unit.

interface

  uses
  System.UITypes,
 SysUtils, Classes, ORNet, ORFn, rCore, uCore, uConst, TRPCB, uTIU;

  procedure GetLetterList(LetterList : TStringList);
  procedure GetLetterText(BoilerPlate, OutputLines: TStrings; DFN : string);
  //kt //codex original --> procedure GetLetterPath(LetterIEN : string; var ExpandStr, SelectStr : string);
  function GetLetterPath(LetterIEN: string; var ExpandStr, SelectStr: string): Boolean; //kt //codex 11/27/26
  //kt //codex original --> function GetListTypes: TStrings;
  procedure GetListTypes(BrokerResults: TStrings); //kt //codex 11/27/26
  //kt //codex original --> function GetPatientList(IEN19008d2, ListIEN: int64): TStrings;
  procedure GetPatientList(IEN19008d2, ListIEN: int64; BrokerResults: TStrings); //kt //codex 11/27/26
  //kt //codex original --> function GetListOfPatientLists(IEN19008d2: int64): TStrings;
  procedure GetListOfPatientLists(IEN19008d2: int64; BrokerResults: TStrings); //kt //codex 11/27/26
  function CreateTIUDocument(DFN,NoteType,Visit: string; MemoText: TStrings): string;

implementation

  uses StrUtils, uCarePlan, uTemplates, Dialogs;

  procedure ShowFMError(ErrStr : string);
  begin
    MessageDlg(ErrStr,mtError,[mbOK],0);
  end;

  procedure GetLetterList(LetterList : TStringList);
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original --> var i : integer;
  //kt //codex original --> begin
  //kt //codex original --> LetterList.Clear;
  //kt //codex original --> CallV('VEFA LETTERS GET',[nil]);
  //kt //codex original --> //finish ... needs error state handling.
  //kt //codex original --> RPCBrokerV.Results.Delete(0);
  //kt //codex original --> for i:=0 to RPCBrokerV.Results.Count-1 do begin
  //kt //codex original --> RPCBrokerV.Results.Strings[i] := AnsiReplaceText(RPCBrokerV.Results.Strings[i], NAMESPACE_TAG_FOR_MODE[cptemLetter]+'-','');
  //kt //codex original --> end;
  //kt //codex original --> LetterList.Assign(RPCBrokerV.Results);
  //kt //codex original --> end;
  var //kt //codex 11/27/26 -- begin mod --
    i: Integer;
    Status: string;
  begin
    LetterList.Clear;
    tCallV(LetterList, 'VEFA LETTERS GET', [nil]);
    if LetterList.Count = 0 then begin
      ShowFMError('No result returned from RPC: VEFA LETTERS GET');
      Exit;
    end;
    Status := LetterList[0];
    LetterList.Delete(0);
    if Piece(Status, '^', 1) = '-1' then begin
      LetterList.Clear;
      ShowFMError(Copy(Status, Pos('^', Status) + 1, MaxInt));
      Exit;
    end;
    for i := 0 to LetterList.Count - 1 do begin
      LetterList[i] := AnsiReplaceText(LetterList[i], NAMESPACE_TAG_FOR_MODE[cptemLetter] + '-', '');
    end;
  end; //kt //codex 11/27/26 -- end mod --

  procedure GetLetterText(BoilerPlate, OutputLines: TStrings; DFN : string);
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original --> var
  //kt //codex original --> i: integer;
  //kt //codex original --> begin
  //kt //codex original --> with RPCBrokerV do begin
  //kt //codex original --> ClearParameters := True;
  //kt //codex original --> RemoteProcedure := 'TIU TEMPLATE GETTEXT';
  //kt //codex original --> Param[0].PType := literal;
  //kt //codex original --> Param[0].Value := DFN;
  //kt //codex original --> Param[1].PType := literal;
  //kt //codex original --> Param[1].Value := ''; //Encounter.VisitStr;
  //kt //codex original --> Param[2].PType := list;
  //kt //codex original --> for i := 0 to BoilerPlate.Count-1 do begin
  //kt //codex original --> Param[2].Mult[IntToStr(i+1)+',0'] := BoilerPlate[i];
  //kt //codex original --> end;
  //kt //codex original --> CallBroker;
  //kt //codex original --> RPCBrokerV.Results.Delete(0);
  //kt //codex original --> FastAssign(RPCBrokerV.Results, OutputLines);
  //kt //codex original --> RPCBrokerV.Results.Clear;
  //kt //codex original --> end;
  //kt //codex original --> end;
  var //kt //codex 11/27/26 -- begin mod --
    i: Integer;
    TextParam: TParamRecord;
  begin
    TextParam := TParamRecord.Create(nil);
    try
      TextParam.PType := list;
      for i := 0 to BoilerPlate.Count - 1 do begin
        TextParam.Mult[IntToStr(i + 1) + ',0'] := BoilerPlate[i];
      end;
      tCallV(OutputLines, 'TIU TEMPLATE GETTEXT', [DFN, '', TextParam]);
      OutputLines.Delete(0);
    finally
      TextParam.Free;
    end;
  end; //kt //codex 11/27/26 -- end mod --

  //kt //codex original --> procedure GetLetterPath(LetterIEN : string; var ExpandStr, SelectStr : string);
  function GetLetterPath(LetterIEN: string; var ExpandStr, SelectStr: string): Boolean; //kt //codex 11/27/26
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original --> begin
  //kt //codex original --> CallV('VEFA GET XP STRING',[LetterIEN]);
  //kt //codex original --> //finish ... needs error state handling.
  //kt //codex original --> //Will crash if [0] doesn't exist
  //kt //codex original --> if piece(RPCBrokerV.Results.Strings[0],'^',1)='1' then begin
  //kt //codex original --> SelectStr := RPCBrokerV.Results.Strings[1];
  //kt //codex original --> ExpandStr := RPCBrokerV.Results.Strings[2];
  //kt //codex original --> end else begin
  //kt //codex original --> SelectStr := '';   //'-1^'+piece(RPCBrokerV.Results.Strings[0],'^',2);
  //kt //codex original --> ExpandStr := '';   //'-1^'+piece(RPCBrokerV.Results.Strings[0],'^',2);
  //kt //codex original --> end;
  //kt //codex original --> end;
  var //kt //codex 11/27/26 -- begin mod --
    BrokerResults: TStringList;
    Status: string;
  begin
    Result := False;
    ExpandStr := '';
    SelectStr := '';
    BrokerResults := TStringList.Create;
    try
      tCallV(BrokerResults, 'VEFA GET XP STRING', [LetterIEN]);
      if BrokerResults.Count = 0 then begin
        ShowFMError('No result returned from RPC: VEFA GET XP STRING');
        Exit;
      end;
      Status := BrokerResults[0];
      if Piece(Status, '^', 1) = '-1' then begin
        ShowFMError(Copy(Status, Pos('^', Status) + 1, MaxInt));
        Exit;
      end;
      if Piece(Status, '^', 1) <> '1' then begin
        ShowFMError('Unexpected result from RPC: VEFA GET XP STRING');
        Exit;
      end;
      if BrokerResults.Count < 3 then begin
        ShowFMError('Incomplete result returned from RPC: VEFA GET XP STRING');
        Exit;
      end;
      SelectStr := BrokerResults[1];
      ExpandStr := BrokerResults[2];
      Result := True;
    finally
      BrokerResults.Free;
    end;
  end; //kt //codex 11/27/26 -- end mod --

  //kt //codex original --> function GetListTypes: TStrings;
  procedure GetListTypes(BrokerResults: TStrings); //kt //codex 11/27/26
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original --> var ResultStr : string;
  //kt //codex original --> begin
  //kt //codex original --> CallV('VEFA GET LIST TYPES',[]);
  //kt //codex original --> Result := RPCBrokerV.Results;
  //kt //codex original --> if RPCBrokerV.Results.Count > 0 then begin
  //kt //codex original --> ResultStr := RPCBrokerV.Results.Strings[0];
  //kt //codex original --> Result.Delete(0);
  //kt //codex original --> if piece(ResultStr,'^',1)='-1' then begin
  //kt //codex original --> ShowFMError(piece(ResultStr,'^',2));
  //kt //codex original --> Result.Clear;
  //kt //codex original --> Result.Add('0^No data -- Contact IRM');
  //kt //codex original --> end;
  //kt //codex original --> end;
  //kt //codex original --> end;
  var //kt //codex 11/27/26 -- begin mod --
    ResultStr: string;
  begin
    tCallV(BrokerResults, 'VEFA GET LIST TYPES', []);
    if BrokerResults.Count > 0 then begin
      ResultStr := BrokerResults[0];
      BrokerResults.Delete(0);
      if Piece(ResultStr, '^', 1) = '-1' then begin
        ShowFMError(Piece(ResultStr, '^', 2));
        BrokerResults.Clear;
        BrokerResults.Add('0^No data -- Contact IRM');
      end;
    end;
  end; //kt //codex 11/27/26 -- end mod --

  //kt //codex original --> function GetPatientList(IEN19008d2, ListIEN: int64): TStrings;
  procedure GetPatientList(IEN19008d2, ListIEN: int64; BrokerResults: TStrings); //kt //codex 11/27/26
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original --> var ResultStr : string;
  //kt //codex original --> begin
  //kt //codex original --> CallV('VEFA GET PATIENT LIST',[ListIEN,IEN19008d2]);
  //kt //codex original --> Result := RPCBrokerV.Results;
  //kt //codex original --> if RPCBrokerV.Results.Count > 0 then begin
  //kt //codex original --> ResultStr := RPCBrokerV.Results.Strings[0];
  //kt //codex original --> RPCBrokerV.Results.Delete(0);
  //kt //codex original --> if piece(ResultStr,'^',1)='-1' then begin
  //kt //codex original --> ShowFMError(piece(ResultStr,'^',2));
  //kt //codex original --> Result.Clear;
  //kt //codex original --> //Result.Add('0^No data -- Contact IRM');
  //kt //codex original --> end else if piece(ResultStr,'^',2) <> '[PATIENT LIST]' then BEGIN
  //kt //codex original --> ShowFMError('Record #'+IntToStr(IEN19008d2)+ ', field 1, in file 19008.2 incorrectly configured.'+#13#10+
  //kt //codex original --> 'List header does not have "[PATIENT LIST]".  Contact IRM');
  //kt //codex original --> Result.Clear;
  //kt //codex original --> //Result.Add('0^No data -- Contact IRM');
  //kt //codex original --> end;
  //kt //codex original --> end;
  //kt //codex original --> end;
  var //kt //codex 11/27/26 -- begin mod --
    ResultStr: string;
  begin
    tCallV(BrokerResults, 'VEFA GET PATIENT LIST', [ListIEN, IEN19008d2]);
    if BrokerResults.Count > 0 then begin
      ResultStr := BrokerResults[0];
      BrokerResults.Delete(0);
      if Piece(ResultStr, '^', 1) = '-1' then begin
        ShowFMError(Piece(ResultStr, '^', 2));
        BrokerResults.Clear;
      end else if Piece(ResultStr, '^', 2) <> '[PATIENT LIST]' then begin
        ShowFMError('Record #' + IntToStr(IEN19008d2) + ', field 1, in file 19008.2 incorrectly configured.' + #13#10 +
                    'List header does not have "[PATIENT LIST]".  Contact IRM');
        BrokerResults.Clear;
      end;
    end;
  end; //kt //codex 11/27/26 -- end mod --

  //kt //codex original --> function GetListOfPatientLists(IEN19008d2: int64): TStrings;
  procedure GetListOfPatientLists(IEN19008d2: int64; BrokerResults: TStrings); //kt //codex 11/27/26
  var ResultStr : string;
  begin
    //kt //codex original --> CallV('VEFA GET LIST OF PATIENT LISTS', [IEN19008d2]);
    tCallV(BrokerResults, 'VEFA GET LIST OF PATIENT LISTS', [IEN19008d2]); //kt //codex 11/27/26

    //kt //codex original --> Result := RPCBrokerV.Results;
    //kt //codex original --> if RPCBrokerV.Results.Count > 0 then begin
    if BrokerResults.Count > 0 then begin //kt //codex 11/27/26
      //kt //codex original --> ResultStr := RPCBrokerV.Results.Strings[0];
      ResultStr := BrokerResults.Strings[0]; //kt //codex 11/27/26
      //kt //codex original --> RPCBrokerV.Results.Delete(0);
      BrokerResults.Delete(0); //kt //codex 11/27/26
      if piece(ResultStr,'^',1)='-1' then begin
        ShowFMError(piece(ResultStr,'^',2));
        //kt //codex original --> Result.Clear;
        BrokerResults.Clear; //kt //codex 11/27/26
        //kt //codex original --> Result.Add('0^No data -- Contact IRM');
        BrokerResults.Add('0^No data -- Contact IRM'); //kt //codex 11/27/26
      end else if piece(ResultStr,'^',2) <> '[LIST OF LISTS]' then BEGIN
        ShowFMError('Record #'+IntToStr(IEN19008d2)+ ', field 2, in file 19008.2 incorrectly configured.'+#13#10+
                    'List header does not have "[LIST OF LISTS]".  Contact IRM');
        //kt //codex original --> Result.Clear;
        BrokerResults.Clear; //kt //codex 11/27/26
        //kt //codex original --> Result.Add('0^No data -- Contact IRM');
        BrokerResults.Add('0^No data -- Contact IRM'); //kt //codex 11/27/26
      end;
    end;
  end;

function CreateTIUDocument(DFN,NoteType,Visit: string; MemoText: TStrings): string;
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> var
//kt //codex original --> i: integer;
//kt //codex original --> begin
//kt //codex original --> //the following is a temporary test
//kt //codex original --> with RPCBrokerV do begin
//kt //codex original --> ClearParameters := True;
//kt //codex original --> RemoteProcedure := 'TIU CREATE RECORD';
//kt //codex original --> Param[0].PType := literal;
//kt //codex original --> Param[0].Value := DFN; //Patient.DFN;  //*DFN*
//kt //codex original --> Param[1].PType := literal;
//kt //codex original --> Param[1].Value := NoteType; //IntToStr(NoteRec.Title);
//kt //codex original --> Param[2].PType := literal;
//kt //codex original --> Param[2].Value := ''; //FloatToStr(Encounter.DateTime);
//kt //codex original --> Param[3].PType := literal;
//kt //codex original --> Param[3].Value := ''; //IntToStr(Encounter.Location);
//kt //codex original --> Param[4].PType := literal;
//kt //codex original --> Param[4].Value := '';
//kt //codex original --> Param[5].PType := list;
//kt //codex original --> with Param[5] do
//kt //codex original --> begin
//kt //codex original --> if MemoText.Count <> 0 then
//kt //codex original --> for i := 0 to MemoText.Count - 1 do
//kt //codex original --> Mult['"TEXT",' + IntToStr(i+1) + ',0'] := FilteredString(MemoText[i]);
//kt //codex original --> end;
//kt //codex original --> Param[6].PType := literal;
//kt //codex original --> Param[6].Value := '';
//kt //codex original --> Param[7].PType := literal;
//kt //codex original --> Param[7].Value := '1';  // suppress commit logic
//kt //codex original --> CallBroker;
//kt //codex original --> end;
//kt //codex original --> Result := RPCBrokerV.Results.Strings[0];
//kt //codex original --> end;
var //kt //codex 11/27/26 -- begin mod --
  i: Integer;
  TextParam: TParamRecord;
  BrokerResults: TStringList;
begin
  TextParam := TParamRecord.Create(nil);
  try
    TextParam.PType := list;
    for i := 0 to MemoText.Count - 1 do begin
      TextParam.Mult['"TEXT",' + IntToStr(i + 1) + ',0'] := FilteredString(MemoText[i]);
    end;
    BrokerResults := TStringList.Create;
    try
      tCallV(BrokerResults, 'TIU CREATE RECORD', [DFN, NoteType, '', '', '', TextParam, '', '1']);
      Result := BrokerResults.Strings[0];
    finally
      BrokerResults.Free;
    end;
  finally
    TextParam.Free;
  end;
end; //kt //codex 11/27/26 -- end mod --

end.

