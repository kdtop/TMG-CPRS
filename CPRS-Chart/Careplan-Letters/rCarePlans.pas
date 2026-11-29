unit rCarePlans;
//VEFA-261 added entire unit.  Derived from rTemplates

interface

  uses SysUtils, Classes, ORNet, ORFn, rCore, uCore, uConst, TRPCB, uTIU;

  { CarePlans }
  procedure GetCarePlanLinkedDx(NeededDxs : TStringList);  //VEFA-261
  //kt //codex original --> procedure GetCarePlanChildren(ID: string; FilteringICDCode : string);
  procedure GetCarePlanChildren(ID: string; FilteringICDCode: string; BrokerResults: TStrings); //kt //codex 11/27/26
  function UpdateCarePlanTemplateLinkedDxs(CarePlanIEN : string; FLinkedDxs : TStringList; NoDel : string) : string;  //VEFA-261
  function GetOneCarePlanTemplate(IEN8927 : string) : string;
  function GetProblemICD(ProbIEN : string) : string;  //VEFA-261
  function SaveNewCarePlan(DFN, Goal, IEN8927, ICDCode: String) : string;
  function SetCarePlanActiveStatus(VEFA19008 : String; Active : boolean) : string;
  procedure ReadCarePlans(DFN, ICDCode : string; HideInactive : boolean; DestSL : TStringList);
  function UpdateCarePlan(IEN19008, IEN8925 : string) : string;
  function UpdateCarePlanTemplate(ID: string; Fields: TStrings): string;
  //kt //codex original --> function GetCarePlanResults(PatientDFN, CPTemplateIEN : string; StartDateS : string = ''; EndDateS : String=''): TStrings;
  procedure GetCarePlanResults(BrokerResults: TStrings; PatientDFN, CPTemplateIEN: string; StartDateS: string = ''; EndDateS: string = ''); //kt //codex 11/27/26
  //kt //codex original --> function GetProbListInfo(PatientDFN: String; ICDList: TStringList): TStrings;
  procedure GetProbListInfo(PatientDFN: string; ICDList: TStringList; BrokerResults: TStrings); //kt //codex 11/27/26
  procedure PatientHasLinkedDx(RPCResults: TStringList; DFN, IEN8927 : String);
  function FindOrCreateCarePlan(DFN, Goal, IEN8927, ICDCode: String) : string;
  function DeleteCarePlan(DFN: string) : string;
  procedure CheckLinkedCPsForTIU (TIUIEN : string; Dest:TStrings);
  {Template math, object}
  function GetRPCTIUObj(TIUObjName : string) : string;


implementation

  //kt //codex original --> uses StrUtils;
  uses StrUtils, rTemplates; //kt //codex 11/27/26

  var
    uUserCarePlanDefaults: string = '';
    uCanEditDlgFldChecked: boolean = FALSE;
    //uCanEditDlgFlds: boolean;

  { CarePlan RPCs -------------------------------------------------------------- }

  //kt //codex original --> procedure GetCarePlanChildren(ID: string; FilteringICDCode : string);
  procedure GetCarePlanChildren(ID: string; FilteringICDCode: string; BrokerResults: TStrings); //kt //codex 11/27/26
  begin
  //NOTE: Here we need to access the value of cbShowLinkedPlans.checked and the Dx to determine the proper RPC call to return.  //VEFA-261
    //kt //codex original --> if(ID = '') or (ID = '0') then begin
    //kt //codex original -->   RPCBrokerV.Results.Clear
    //kt //codex original --> end else begin
    //kt //codex original -->   CallV('VEFA CAREPLAN GET ITEMS', [ID,FilteringICDCode]);  //--> GETITEMS^VEFARPC1
    //kt //codex original --> end;
    if (ID = '') or (ID = '0') then begin //kt //codex 11/27/26
      BrokerResults.Clear; //kt //codex 11/27/26
    end else begin //kt //codex 11/27/26
      tCallV(BrokerResults, 'VEFA CAREPLAN GET ITEMS', [ID, FilteringICDCode]); //kt //codex 11/27/26
    end; //kt //codex 11/27/26
  end;

  function GetOneCarePlanTemplate(IEN8927 : string) : string;  //VEFA-261
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original --> begin
  //kt //codex original --> Result := '';
  //kt //codex original --> if(IEN8927 = '') or (IEN8927 = '0') then begin
  //kt //codex original --> RPCBrokerV.Results.Clear
  //kt //codex original --> end else begin
  //kt //codex original --> CallV('VEFA CAREPLAN GET 1 ITEM', [IEN8927]);     // --> GET1ITEM^VEFACP
  //kt //codex original --> end;
  //kt //codex original --> if (RPCBrokerV.Results.Count = 0) then exit;
  //kt //codex original --> Result := RPCBrokerV.Results.Strings[0];
  //kt //codex original --> if piece(Result,'^',1)='-1' then begin
  //kt //codex original --> Result := '';
  //kt //codex original --> exit; //ignore errors, return ''
  //kt //codex original --> end;
  //kt //codex original --> RPCBrokerV.Results.Delete(0);  //Delete success message
  //kt //codex original --> if (RPCBrokerV.Results.Count = 0) then exit;
  //kt //codex original --> Result := RPCBrokerV.Results.Strings[0];
  //kt //codex original --> end;
  var //kt //codex 11/27/26 -- begin mod --
    BrokerResults: TStringList;
  begin
    Result := '';
    if (IEN8927 = '') or (IEN8927 = '0') then begin
      Exit;
    end;
    BrokerResults := TStringList.Create;
    try
      tCallV(BrokerResults, 'VEFA CAREPLAN GET 1 ITEM', [IEN8927]);
      if BrokerResults.Count = 0 then begin
        Exit;
      end;
      Result := BrokerResults.Strings[0];
      if Piece(Result, '^', 1) = '-1' then begin
        Result := '';
        Exit;
      end;
      BrokerResults.Delete(0);
      if BrokerResults.Count = 0 then begin
        Exit;
      end;
      Result := BrokerResults.Strings[0];
    finally
      BrokerResults.Free;
    end;
  end; //kt //codex 11/27/26 -- end mod --


  function UpdateCarePlanTemplateLinkedDxs(CarePlanIEN : string; FLinkedDxs : TStringList; NoDel : string) : string;  //VEFA-261
  //Store Array of linked diagnoses to Care Plan IEN=ID
  //Result: '' if OK, or '-1^Message' if error
  //Expected format of FLinkedDxs: 'ICDcode^ICDName'

  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original --> var
  //kt //codex original --> i : integer;
  //kt //codex original --> s : string;
  //kt //codex original --> begin
  //kt //codex original --> Result := '';
  //kt //codex original --> RPCBrokerV.ClearParameters := True;
  //kt //codex original --> RPCBrokerV.RemoteProcedure := 'VEFA CAREPLAN SET LINKED DX';  // -->  SETCPDX^VEFACP1
  //kt //codex original --> RPCBrokerV.Param[0].PType := literal;
  //kt //codex original --> RPCBrokerV.Param[0].Value := CarePlanIEN;
  //kt //codex original --> RPCBrokerV.Param[1].PType := list;
  //kt //codex original --> for i := 0 to FLinkedDxs.Count - 1 do begin
  //kt //codex original --> s:= FLinkedDxs.Strings[i];
  //kt //codex original --> RPCBrokerV.Param[1].Mult[IntToStr(i+1)] := s;  //Format: 'ICDcode^ICDName'
  //kt //codex original --> end;
  //kt //codex original --> RPCBrokerV.Param[2].PType := literal;
  //kt //codex original --> RPCBrokerV.Param[2].Value := NoDel;
  //kt //codex original --> CallBroker;
  //kt //codex original --> if (RPCBrokerV.Results.Count > 0) then begin
  //kt //codex original --> Result := RPCBrokerV.Results.Strings[0];
  //kt //codex original --> //if piece(Result,U,1) <> '-1' then Result := '';
  //kt //codex original --> end else begin
  //kt //codex original --> Result := '-1^No result returnd from RPC: VEFA CAREPLAN SET LINKED DX';
  //kt //codex original --> end;
  //kt //codex original --> end;
  var //kt //codex 11/27/26 -- begin mod --
    BrokerResults: TStringList;
  begin
    BrokerResults := TStringList.Create;
    try
      tCallV(BrokerResults, 'VEFA CAREPLAN SET LINKED DX', [CarePlanIEN, FLinkedDxs, NoDel]);
      if BrokerResults.Count > 0 then begin
        Result := BrokerResults.Strings[0];
      end else begin
        Result := '-1^No result returnd from RPC: VEFA CAREPLAN SET LINKED DX';
      end;
    finally
      BrokerResults.Free;
    end;
  end; //kt //codex 11/27/26 -- end mod --

  procedure GetCarePlanLinkedDx(NeededDxs : TStringList);  //VEFA-261 added
  //Purpose: to batch return all linked diagnoses for a group of CarePlan IEN's
  //NOTE: NeededDxs -- used for input, and replaced with output
  //Input format: NeededDxs.strings[i]=<IEN of careplan>
  //              NeededDxs.Objects[i]=TCarePlan corresponding to .strings[i]
  //Output format:NeededDxs.strings[i]=<IEN of careplan>^ICD Code~ICD Name^ICD Code~ICD Name^ICD Code~ICD Name^.. (repeat as many times as needed.
  //NOTE: the 1 <--> 1 relationship between the .strings[i] and .objects[i] must remain intact.
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original --> var
  //kt //codex original --> i, j: integer;
  //kt //codex original --> Result,IENStr : string;
  //kt //codex original --> begin
  //kt //codex original --> RPCBrokerV.ClearParameters := True;
  //kt //codex original --> RPCBrokerV.RemoteProcedure := 'VEFA CAREPLAN GET LINKED DX';  // -->  GETCPDX^VEFACP1
  //kt //codex original --> RPCBrokerV.Param[0].PType := list;
  //kt //codex original --> for i := 0 to NeededDxs.Count - 1 do begin
  //kt //codex original --> RPCBrokerV.Param[0].Mult[IntToStr(i+1)] := NeededDxs.Strings[i];
  //kt //codex original --> end;
  //kt //codex original --> CallBroker;
  //kt //codex original --> if (RPCBrokerV.Results.Count > 0) then begin
  //kt //codex original --> Result := RPCBrokerV.Results.Strings[0];
  //kt //codex original --> if piece(Result,'^',1)<>'-1' then begin
  //kt //codex original --> RPCBrokerV.Results.Delete(0);
  //kt //codex original --> for i := 0 to RPCBrokerV.Results.Count - 1 do begin
  //kt //codex original --> Result := RPCBrokerV.Results.Strings[i];
  //kt //codex original --> IENStr := piece(Result,'^',1);
  //kt //codex original --> j := NeededDxs.IndexOf(IENStr);
  //kt //codex original --> if j<0 then continue;
  //kt //codex original --> NeededDxs.Strings[j] := Result;  //Should keep the string and object appropriately linked.
  //kt //codex original --> end;
  //kt //codex original --> end else begin
  //kt //codex original --> NeededDxs.Clear;
  //kt //codex original --> end;
  //kt //codex original --> end else begin
  //kt //codex original --> NeededDxs.Clear;
  //kt //codex original --> end;
  //kt //codex original --> end;
  var //kt //codex 11/27/26 -- begin mod --
    i, j: Integer;
    Result, IENStr: string;
    BrokerResults: TStringList;
  begin
    BrokerResults := TStringList.Create;
    try
      tCallV(BrokerResults, 'VEFA CAREPLAN GET LINKED DX', [NeededDxs]);
      if BrokerResults.Count > 0 then begin
        Result := BrokerResults.Strings[0];
        if Piece(Result, '^', 1) <> '-1' then begin
          BrokerResults.Delete(0);
          for i := 0 to BrokerResults.Count - 1 do begin
            Result := BrokerResults.Strings[i];
            IENStr := Piece(Result, '^', 1);
            j := NeededDxs.IndexOf(IENStr);
            if j < 0 then begin
              Continue;
            end;
            NeededDxs.Strings[j] := Result;
          end;
        end else begin
          NeededDxs.Clear;
        end;
      end else begin
        NeededDxs.Clear;
      end;
    finally
      BrokerResults.Free;
    end;
  end; //kt //codex 11/27/26 -- end mod --

  function GetProblemICD(ProbIEN : string) : string;
  //Purpose: Get ICD code associated with a give problem.
  //Input: ProbIEN = IEN in file 9000011
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original --> begin
  //kt //codex original --> Result := '';
  //kt //codex original --> RPCBrokerV.ClearParameters := True;
  //kt //codex original --> RPCBrokerV.RemoteProcedure := 'VEFA CAREPLAN GET PROB ICD';  // -->  GETPRICD^VEFACP1
  //kt //codex original --> RPCBrokerV.Param[0].PType := literal;
  //kt //codex original --> RPCBrokerV.Param[0].Value := ProbIEN;
  //kt //codex original --> CallBroker;
  //kt //codex original --> if (RPCBrokerV.Results.Count > 0) then begin
  //kt //codex original --> Result := RPCBrokerV.Results.Strings[0];
  //kt //codex original --> end else begin
  //kt //codex original --> Result := '-1^No result returnd from RPC: VEFA CAREPLAN GET PROB ICD';
  //kt //codex original --> end;
  //kt //codex original --> end;
  var //kt //codex 11/27/26 -- begin mod --
    BrokerResults: TStringList;
  begin
    BrokerResults := TStringList.Create;
    try
      tCallV(BrokerResults, 'VEFA CAREPLAN GET PROB ICD', [ProbIEN]);
      if BrokerResults.Count > 0 then begin
        Result := BrokerResults.Strings[0];
      end else begin
        Result := '-1^No result returnd from RPC: VEFA CAREPLAN GET PROB ICD';
      end;
    finally
      BrokerResults.Free;
    end;
  end; //kt //codex 11/27/26 -- end mod --

  function DeleteCarePlan(DFN: string) : string;
  //This saves a new care plan (not a care plan template)
  //Result is VEFA19008^SUCCESSFUL, or -1^Message
  begin
    Result := sCallV('VEFA CAREPLAN DELETE',[DFN]);  // --> SETPTCP^VEFACP1
  end;

  function SaveNewCarePlan(DFN, Goal, IEN8927, ICDCode: String) : string;
  //This saves a new care plan (not a care plan template)
  //Result is VEFA19008^SUCCESSFUL, or -1^Message
  begin
    Result := sCallV('VEFA CAREPLAN SET CAREPLAN',[DFN,Goal,IEN8927,ICDCode]);  // --> SETPTCP^VEFACP1
  end;

  function FindOrCreateCarePlan(DFN, Goal, IEN8927, ICDCode: String) : string;
  //This saves a new care plan (not a care plan template)
  //Result is VEFA19008IEN^GoalName^SUCCESSFUL, or -1^Message
  begin
    Result := sCallV('VEFA CAREPLAN GET OR CREATE',[DFN,Goal,IEN8927,ICDCode]);
  end;

  function SetCarePlanActiveStatus(VEFA19008 : String; Active : boolean) : string;
  //Result is 0^SUCCESSFUL, or -1^Message
  var ActiveS : string;
  begin
    if Active then ActiveS := 'Y' else ActiveS := 'N';
    Result := sCallV('VEFA CAREPLAN SET ACTIVE STAT',[VEFA19008,ActiveS]);  // --> SETCPACT^VEFACP1
  end;

  procedure ReadCarePlans(DFN, ICDCode : string; HideInactive : boolean; DestSL : TStringList);
  //Output format in DestSL:  VEFA19008^IEN8927^GoalName^InactiveStatus
  //  InactiveStatus=1 if inactive template
  var Hide : string;
  begin
    if not assigned(DestSL) then exit;
    DestSL.Clear;
    if HideInactive then Hide:='0' else Hide:='1';
    tCallV(DestSL, 'VEFA CAREPLAN GET CAREPLANS', [DFN, ICDCode, Hide]);   // --> GETPTCP^VEFACP1
  end;

  function UpdateCarePlan(IEN19008, IEN8925: string) : string;
  begin
    Result := sCallV('VEFA CAREPLAN ADD UPDATE',[IEN19008, IEN8925]);     // --> CPUPDATE^VEFACP1
  end;


  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original --> function UpdateTIURec(RPC, ID: string; Fields: TStrings): string;
  //kt //codex original --> var
  //kt //codex original --> i, j: integer;
  //kt //codex original --> begin
  //kt //codex original --> with RPCBrokerV do
  //kt //codex original --> begin
  //kt //codex original --> ClearParameters := True;
  //kt //codex original --> RemoteProcedure := RPC;
  //kt //codex original --> Param[0].PType := literal;
  //kt //codex original --> Param[0].Value := ID;
  //kt //codex original --> Param[1].PType := list;
  //kt //codex original --> for i := 0 to Fields.Count-1 do
  //kt //codex original --> begin
  //kt //codex original --> j := pos('=',Fields[i]);
  //kt //codex original --> if(j > 0) then Param[1].Mult[Fields.Names[i]] := copy(Fields[i],j+1,MaxInt);
  //kt //codex original --> end;
  //kt //codex original --> CallBroker;
  //kt //codex original --> Result := RPCBrokerV.Results[0];
  //kt //codex original --> end;
  //kt //codex original --> end;

  function UpdateCarePlanTemplate(ID: string; Fields: TStrings): string;
  begin
    //kt //codex original --> Result := UpdateTIURec('TIU TEMPLATE CREATE/MODIFY', ID, Fields);
    Result := rTemplates.UpdateTemplate(ID, Fields); //kt //codex 11/27/26
  end;

  //kt //codex original --> function GetCarePlanResults(PatientDFN, CPTemplateIEN : string; StartDateS : string = ''; EndDateS : String=''): TStrings;
  procedure GetCarePlanResults(BrokerResults: TStrings; PatientDFN, CPTemplateIEN: string; StartDateS: string = ''; EndDateS: string = ''); //kt //codex 11/27/26
  //Note: StartDateS, EndDateS can be format like 'T-10Y', or 'NOW', or FM date format, e.g. '3060401.113422'
  begin
    //kt //codex original --> CallV('VEFA CAREPLAN GET RESULTS', [PatientDFN, CPTemplateIEN,StartDateS,EndDateS]);     // -->  GETCDATA^VEFACP3
    //kt //codex original --> Result := RPCBrokerV.Results;
    tCallV(BrokerResults, 'VEFA CAREPLAN GET RESULTS', [PatientDFN, CPTemplateIEN, StartDateS, EndDateS]); //kt //codex 11/27/26
  end;

  //kt //codex original --> function GetProbListInfo(PatientDFN: String; ICDList: TStringList): TStrings;
  procedure GetProbListInfo(PatientDFN: string; ICDList: TStringList; BrokerResults: TStrings); //kt //codex 11/27/26
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original --> var i:integer;
  //kt //codex original --> begin
  //kt //codex original --> with RPCBrokerV do
  //kt //codex original --> begin
  //kt //codex original --> ClearParameters := True;
  //kt //codex original --> RemoteProcedure := 'VEFA CAREPLAN GET PROB INFO';
  //kt //codex original --> Param[0].PType := literal;
  //kt //codex original --> Param[0].Value := PatientDFN;
  //kt //codex original --> Param[1].PType := list;
  //kt //codex original --> for i := 0 to ICDList.Count-1 do
  //kt //codex original --> Param[1].Mult[IntToStr(i+1)+',0'] := ICDList[i];
  //kt //codex original --> CallBroker;
  //kt //codex original --> end;
  //kt //codex original --> Result := RPCBrokerV.Results;
  //kt //codex original --> end;
  var //kt //codex 11/27/26 -- begin mod --
    i: Integer;
    ICDParam: TParamRecord;
  begin
    ICDParam := TParamRecord.Create(nil);
    try
      ICDParam.PType := list;
      for i := 0 to ICDList.Count - 1 do begin
        ICDParam.Mult[IntToStr(i + 1) + ',0'] := ICDList[i];
      end;
      tCallV(BrokerResults, 'VEFA CAREPLAN GET PROB INFO', [PatientDFN, ICDParam]);
    finally
      ICDParam.Free;
    end;
  end; //kt //codex 11/27/26 -- end mod --

  procedure PatientHasLinkedDx(RPCResults: TStringList; DFN, IEN8927 : String);
  //Returns RPCResults
  begin
    tCallV(RPCResults,'VEFA CAREPLAN TP MATCH PL',[DFN,IEN8927]);  // WAS VEFA TEMPLATE MATCH PROBLIST
  end;

  procedure CheckLinkedCPsForTIU (TIUIEN : string; Dest:TStrings);    //VEFA-261  10/18/11  added entire function
  { returns message detailing missing CPs or fields}
  begin
    //kt //codex original --> CallV('VEFA VERIFY CP IN TIU', [TIUIEN, Patient.DFN]);
    //kt //codex original --> FastAssign(RPCBrokerV.Results, Dest);
    tCallV(Dest, 'VEFA VERIFY CP IN TIU', [TIUIEN, Patient.DFN]); //kt //codex 11/27/26
    //Result := RPCBrokerV.Results;
  end;


  //Template Math call.
  function GetRPCTIUObj(TIUObjName : string) : string;
  //VEFA-261 added entire function 3/28/10
  //Based on rTemplates.GetTemplateText(BoilerPlate: TStrings);
  //kt //codex 11/27/26 -- prior code below --
  //kt //codex original --> begin
  //kt //codex original --> TIUObjName := AnsiReplaceText(TIUObjName,'|','');
  //kt //codex original --> with RPCBrokerV do begin
  //kt //codex original --> ClearParameters := True;
  //kt //codex original --> RemoteProcedure := 'TIU TEMPLATE GETTEXT';
  //kt //codex original --> Param[0].PType := literal;
  //kt //codex original --> Param[0].Value := Patient.DFN;
  //kt //codex original --> Param[1].PType := literal;
  //kt //codex original --> Param[1].Value := Encounter.VisitStr;
  //kt //codex original --> Param[2].PType := list;
  //kt //codex original --> Param[2].Mult[IntToStr(1)+',0'] := '|' + TIUObjName + '|';
  //kt //codex original --> CallBroker;
  //kt //codex original --> RPCBrokerV.Results.Delete(0);
  //kt //codex original --> if RPCBrokerV.Results.count > 0 then begin
  //kt //codex original --> Result := RPCBrokerV.Results.Strings[0];
  //kt //codex original --> end else Result := '';
  //kt //codex original --> RPCBrokerV.Results.Clear;
  //kt //codex original --> end;
  //kt //codex original --> end;
  var //kt //codex 11/27/26 -- begin mod --
    TextParam: TParamRecord;
    BrokerResults: TStringList;
  begin
    TIUObjName := AnsiReplaceText(TIUObjName, '|', '');
    TextParam := TParamRecord.Create(nil);
    try
      TextParam.PType := list;
      TextParam.Mult['1,0'] := '|' + TIUObjName + '|';
      BrokerResults := TStringList.Create;
      try
        tCallV(BrokerResults, 'TIU TEMPLATE GETTEXT', [Patient.DFN, Encounter.VisitStr, TextParam]);
        BrokerResults.Delete(0);
        if BrokerResults.Count > 0 then begin
          Result := BrokerResults.Strings[0];
        end else begin
          Result := '';
        end;
      finally
        BrokerResults.Free;
      end;
    finally
      TextParam.Free;
    end;
  end; //kt //codex 11/27/26 -- end mod --



end.
