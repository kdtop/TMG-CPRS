unit rODAllergy;

{$O-}

interface

uses SysUtils, Classes, ORNet, ORFn, rCore, uCore, TRPCB, dialogs, rMisc,fNotes ;

type
  TAllergyRec = record
    Changed:             boolean;
    IEN:                 Integer;
    CausativeAgent:      string;
    AllergyType:         string;
    NatureOfReaction:    string;
    SignsSymptoms:       TStringList;
    Originator:          int64;
    OriginatorName:      string;
    Originated:          TFMDateTime;
    Comments:            TStringList;
    IDBandMarked:        TStringList;
    ChartMarked:         TStringList;
    Verifier:            int64;
    VerifierName:        string;
    Verified:            boolean;
    VerifiedDateTime:    TFMDateTime;
    EnteredInError:      boolean;
    DateEnteredInError:  TFMDateTime;
    UserEnteringInError: int64;
    ErrorComments:       TStringList;
    Observed_Historical: string;
    Observations:        TStringList;
    ReactionDate:        TFMDateTime;
    Severity:            string;
    NoKnownAllergies:    Boolean;
    NewComments:         TStringList;
  end;

  TARTPatchInstalled = record
    PatchInstalled: boolean;
    PatchChecked: boolean;
  end;

  TGMRASiteParams = record
    MarkIDBandFlag:              Boolean;
    OriginatorCommentsRequired:  Boolean;
    ErrorCommentsEnabled:        Boolean;
    ParamsSet:                   Boolean;
  end;

  TARTClinUser = record
    IsClinUser: boolean;
    ReasonFailed: string;
    AccessChecked: boolean;
  end;

//kt //codex original --> function SearchForAllergies(StringToMatch: string): TStrings;
procedure SearchForAllergies(StringToMatch: string; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function SubsetofSymptoms(const StartFrom: string; Direction: Integer): TStrings;
procedure SubsetofSymptoms(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function ODForAllergies: TStrings;
procedure ODForAllergies(Dest: TStrings); //kt //codex 11/27/26
function GetCWADInfo(const DFN: string): string;
function SaveAllergy(EditRec: TAllergyRec): string;
function LoadAllergyForEdit(AllergyIEN: integer): TAllergyRec;
function SendARTBulletin(AFreeTextEntry: string; AComment: TStringList): string;
function RPCEnterNKAForPatient: string;

// site parameter functions
function ARTPatchInstalled: boolean;
function GetSiteParams: TGMRASiteParams;
function MarkIDBand: boolean;
function RequireOriginatorComments: boolean;
function EnableErrorComments: boolean;
function IsARTClinicalUser(var AMessage: string): boolean;
function GetAllergyTitleText: string;

implementation

const
  NO_YES: array[Boolean] of string = ('NO', 'YES');

var
  uARTPatchInstalled: TARTPatchInstalled;
  uGMRASiteParams: TGMRASiteParams;
  uARTClinUser: TARTClinUser;

//kt //codex original --> function ODForAllergies: TStrings;
procedure ODForAllergies(Dest: TStrings); //kt //codex 11/27/26
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original --> CallV('ORWDAL32 DEF',[nil]);
//kt //codex original --> Result := RPCBrokerV.Results;
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  tCallV(Dest, 'ORWDAL32 DEF', [nil]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex original --> function SearchForAllergies(StringToMatch: string): TStrings;
procedure SearchForAllergies(StringToMatch: string; Dest: TStrings); //kt //codex 11/27/26
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original --> CallV('ORWDAL32 ALLERGY MATCH',[StringToMatch]);
//kt //codex original --> Result := RPCBrokerV.Results;
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  tCallV(Dest, 'ORWDAL32 ALLERGY MATCH', [StringToMatch]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex original --> function SubsetofSymptoms(const StartFrom: string; Direction: Integer): TStrings;
procedure SubsetofSymptoms(const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> begin
//kt //codex original --> Callv('ORWDAL32 SYMPTOMS',[StartFrom, Direction]);
//kt //codex original --> Result := RPCBrokerV.Results;
//kt //codex original --> end;
begin //kt //codex 11/27/26 -- begin mod --
  tCallV(Dest, 'ORWDAL32 SYMPTOMS', [StartFrom, Direction]);
end; //kt //codex 11/27/26 -- end mod --

function GetCWADInfo(const DFN: string): string;
begin
  Result := sCallV('ORWPT CWAD',[DFN]);
end;

function LoadAllergyForEdit(AllergyIEN: integer): TAllergyRec;
var
  Dest: TStringList;
  EditRec: TAllergyRec;
  x: string;
begin
  Dest := TStringList.Create;
  try
    tCallV(Dest, 'ORWDAL32 LOAD FOR EDIT', [AllergyIEN]) ;
    //kt //codex original --> if Piece(RPCBrokerV.Results[0], U, 1) <> '-1' then
    if Piece(Dest[0], U, 1) <> '-1' then //kt //codex 11/27/26
    begin
      with EditRec do
        begin
          Changed             := False;
          IEN                 := AllergyIEN;
          CausativeAgent      := ExtractDefault(Dest, 'CAUSATIVE AGENT');
          AllergyType         := ExtractDefault(Dest, 'ALLERGY TYPE');
          NatureOfReaction    := ExtractDefault(Dest, 'NATURE OF REACTION');
          SignsSymptoms       := TStringList.Create;
          ExtractItems(SignsSymptoms, Dest, 'SIGN/SYMPTOMS');
          MixedCaseByPiece(SignsSymptoms, U, 4);
          x                   := ExtractDefault(Dest, 'ORIGINATOR');
          Originator          := StrToInt64Def(Piece(x, U, 1), 0);
          OriginatorName      := Piece(x, U, 2);
          Originated          := StrToFMDateTime(ExtractDefault(Dest, 'ORIGINATED'));
          Comments            := TStringList.Create;
          ExtractText(Comments, Dest, 'COMMENTS');
          IDBandMarked        := TStringList.Create;
          ExtractItems(IDBandMarked, Dest, 'ID BAND MARKED');
          ChartMarked         := TStringList.Create;
          ExtractItems(ChartMarked, Dest, 'CHART MARKED');
          //x                   := ExtractDefault(Dest, 'VERIFIER');
          //Verifier            := StrToInt64Def(Piece(x, U, 1), 0);
          //VerifierName        := Piece(x, U, 2);
          //x                   := ExtractDefault(Dest, 'VERIFIED');
          //Verified            := Piece(x, U, 1) = 'YES';
          //if Verified then
          //  VerifiedDateTime  := StrToFMDateTime(Piece(x, U, 2));
          x                   := ExtractDefault(Dest, 'ENTERED IN ERROR');
          EnteredInError      := Piece(x, U, 1) = 'YES';
          DateEnteredInError  := StrToFloatDef(Piece(x, U, 2), 0);
          UserEnteringInError := StrToInt64Def(Piece(x, U, 3), 0);
          ErrorComments       := TStringList.Create;
          Observed_Historical := ExtractDefault(Dest, 'OBS/HIST');
          Observations        := TStringList.Create;
          ExtractText(Observations, Dest, 'OBSERVATIONS');
          //ReactionDate        := StrToFMDateTime(Piece(ExtractDefault(Dest, 'REACTDT'), U, 3));
          //Severity            := Piece(ExtractDefault(Dest, 'SEVERITY'), U, 3);
          NoKnownAllergies    := (StrToIntDef(Piece(ExtractDefault(Dest, 'NKA'), U, 3), 0) > 0);
          NewComments         := TStringList.Create;
        end;
    end
    else
      EditRec.IEN := -1;
    Result := EditRec;
  finally
    Dest.Free;
  end;
end;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SaveAllergy(EditRec: TAllergyRec): string;
//kt //codex original --> var
//kt //codex original -->   i: integer;
//kt //codex original --> begin
//kt //codex original -->
//kt //codex original -->   with RPCBrokerV, EditRec do
//kt //codex original -->     begin
//kt //codex original -->       ClearParameters := True;
//kt //codex original -->       RemoteProcedure := 'ORWDAL32 SAVE ALLERGY';
//kt //codex original -->       Param[0].PType := literal;
//kt //codex original -->       Param[0].Value := IntToStr(IEN);
//kt //codex original -->       Param[1].PType := literal;
//kt //codex original -->       Param[1].Value := Patient.DFN;
//kt //codex original -->       Param[2].PType := list;
//kt //codex original -->       with Param[2] do
//kt //codex original -->         begin
//kt //codex original -->           if NoKnownAllergies then
//kt //codex original -->             Mult['"GMRANKA"']  := NO_YES[NoKnownAllergies];
//kt //codex original -->           if CausativeAgent <> '' then
//kt //codex original -->             Mult['"GMRAGNT"']  := CausativeAgent;
//kt //codex original -->           if AllergyType <> '' then
//kt //codex original -->             Mult['"GMRATYPE"'] := AllergyType ;
//kt //codex original -->           if NatureOfReaction <> '' then
//kt //codex original -->             Mult['"GMRANATR"'] := NatureOfReaction ;
//kt //codex original -->           if Originator > 0 then
//kt //codex original -->             Mult['"GMRAORIG"'] := IntToStr(Originator);
//kt //codex original -->           if Originated > 0 then
//kt //codex original -->             Mult['"GMRAORDT"'] := FloatToStr(Originated);
//kt //codex original -->           with SignsSymptoms do if Count > 0 then
//kt //codex original -->             begin
//kt //codex original -->               Mult['"GMRASYMP",0'] := IntToStr(Count);
//kt //codex original -->               for i := 0 to Count - 1 do
//kt //codex original -->                 Mult['"GMRASYMP",' + IntToStr(i+1)] := Pieces(Strings[i], U, 1, 5);
//kt //codex original -->             end;
//kt //codex original -->           //if Verified then
//kt //codex original -->           //  Mult['"GMRAVER"']  := NO_YES[Verified];
//kt //codex original -->           //if Verifier > 0 then
//kt //codex original -->           //  Mult['"GMRAVERF"'] := IntToStr(Verifier);
//kt //codex original -->           //if VerifiedDateTime > 0 then
//kt //codex original -->           //  Mult['"GMRAVERD"'] := FloatToStr(VerifiedDateTime);
//kt //codex original -->           if EnteredInError then
//kt //codex original -->             begin
//kt //codex original -->               Mult['"GMRAERR"']  := NO_YES[EnteredInError];
//kt //codex original -->               Mult['"GMRAERRBY"']  := IntToStr(UserEnteringInError);
//kt //codex original -->               Mult['"GMRAERRDT"']  := FloatToStr(DateEnteredInError);
//kt //codex original -->               with ErrorComments do if Count > 0 then
//kt //codex original -->                 begin
//kt //codex original -->                   Mult['"GMRAERRCMTS",0'] := IntToStr(Count);
//kt //codex original -->                   for i := 0 to Count - 1 do
//kt //codex original -->                     Mult['"GMRAERRCMTS",' + IntToStr(i+1)] := Strings[i];
//kt //codex original -->                 end;
//kt //codex original -->
//kt //codex original -->             end ;
//kt //codex original -->           with ChartMarked do if Count > 0 then
//kt //codex original -->             begin
//kt //codex original -->               Mult['"GMRACHT",0'] := IntToStr(Count);
//kt //codex original -->               for i := 0 to Count - 1 do
//kt //codex original -->                 Mult['"GMRACHT",' + IntToStr(i+1)] := Strings[i];
//kt //codex original -->             end;
//kt //codex original -->           with IDBandMarked do if Count > 0 then
//kt //codex original -->             begin
//kt //codex original -->               Mult['"GMRAIDBN",0'] := IntToStr(Count);
//kt //codex original -->               for i := 0 to Count - 1 do
//kt //codex original -->                 Mult['"GMRAIDBN",' + IntToStr(i+1)] := Strings[i];
//kt //codex original -->             end;
//kt //codex original -->           if Length(Observed_Historical) > 0 then
//kt //codex original -->             Mult['"GMRAOBHX"'] :=  Observed_Historical;
//kt //codex original -->           if ReactionDate > 0 then
//kt //codex original -->             Mult['"GMRARDT"']  :=  FloatToStr(ReactionDate);
//kt //codex original -->           if Length(Severity) > 0 then
//kt //codex original -->             Mult['"GMRASEVR"'] :=  Severity;
//kt //codex original -->           with NewComments do if Count > 0 then
//kt //codex original -->             begin
//kt //codex original -->               Mult['"GMRACMTS",0'] := IntToStr(Count);
//kt //codex original -->               for i := 0 to Count - 1 do
//kt //codex original -->                 Mult['"GMRACMTS",' + IntToStr(i+1)] := Strings[i];
//kt //codex original -->             end;
//kt //codex original -->         end;
//kt //codex original -->         CallBroker;
//kt //codex original -->         Result := Results[0];
//kt //codex original -->         // Include "Allergy Entered in Error" items require signature list.
//kt //codex original -->         //cq-8002  -piece 2 is Allergy Entered in Error (IEN)
//kt //codex original -->        // code added allowing v27 GUI changes to continue if M change is not released prior.
//kt //codex original -->        //cq-14842 -  add observed/drug allergies to the fReview/fSignOrders forms for signature.
//kt //codex original -->        if Length(Piece(Result,'^',2))> 0 then
//kt //codex original -->          Changes.Add(10, Piece(Result,'^',2), GetAllergyTitleText, '', 1)
//kt //codex original -->        else
//kt //codex original -->           exit;
//kt //codex original -->         end;
//kt //codex original --> end;
function SaveAllergy(EditRec: TAllergyRec): string; //kt //codex 11/27/26 -- begin mod --
var
  i: integer;
  RPCParam: TParamRecord;
  BrokerResults: TStringList;
begin
  BrokerResults := TStringList.Create;
  try
    RPCParam := TParamRecord.Create(nil);
    try
      RPCParam.PType := list;
      with EditRec, RPCParam do
      begin
        if NoKnownAllergies then begin
          Mult['"GMRANKA"']  := NO_YES[NoKnownAllergies];
        end;
        if CausativeAgent <> '' then begin
          Mult['"GMRAGNT"']  := CausativeAgent;
        end;
        if AllergyType <> '' then begin
          Mult['"GMRATYPE"'] := AllergyType ;
        end;
        if NatureOfReaction <> '' then begin
          Mult['"GMRANATR"'] := NatureOfReaction ;
        end;
        if Originator > 0 then begin
          Mult['"GMRAORIG"'] := IntToStr(Originator);
        end;
        if Originated > 0 then begin
          Mult['"GMRAORDT"'] := FloatToStr(Originated);
        end;
        with SignsSymptoms do if Count > 0 then begin
            Mult['"GMRASYMP",0'] := IntToStr(Count);
            for i := 0 to Count - 1 do begin
              Mult['"GMRASYMP",' + IntToStr(i+1)] := Pieces(Strings[i], U, 1, 5);
            end;
          end;
        //if Verified then
        //  Mult['"GMRAVER"']  := NO_YES[Verified];
        //if Verifier > 0 then
        //  Mult['"GMRAVERF"'] := IntToStr(Verifier);
        //if VerifiedDateTime > 0 then
        //  Mult['"GMRAVERD"'] := FloatToStr(VerifiedDateTime);
        if EnteredInError then begin
            Mult['"GMRAERR"']  := NO_YES[EnteredInError];
            Mult['"GMRAERRBY"']  := IntToStr(UserEnteringInError);
            Mult['"GMRAERRDT"']  := FloatToStr(DateEnteredInError);
            with ErrorComments do if Count > 0 then begin
                Mult['"GMRAERRCMTS",0'] := IntToStr(Count);
                for i := 0 to Count - 1 do begin
                  Mult['"GMRAERRCMTS",' + IntToStr(i+1)] := Strings[i];
                end;
              end;

          end;
        with ChartMarked do if Count > 0 then begin
            Mult['"GMRACHT",0'] := IntToStr(Count);
            for i := 0 to Count - 1 do begin
              Mult['"GMRACHT",' + IntToStr(i+1)] := Strings[i];
            end;
          end;
        with IDBandMarked do if Count > 0 then begin
            Mult['"GMRAIDBN",0'] := IntToStr(Count);
            for i := 0 to Count - 1 do begin
              Mult['"GMRAIDBN",' + IntToStr(i+1)] := Strings[i];
            end;
          end;
        if Length(Observed_Historical) > 0 then begin
          Mult['"GMRAOBHX"'] :=  Observed_Historical;
        end;
        if ReactionDate > 0 then begin
          Mult['"GMRARDT"']  :=  FloatToStr(ReactionDate);
        end;
        if Length(Severity) > 0 then begin
          Mult['"GMRASEVR"'] :=  Severity;
        end;
        with NewComments do if Count > 0 then begin
            Mult['"GMRACMTS",0'] := IntToStr(Count);
            for i := 0 to Count - 1 do begin
              Mult['"GMRACMTS",' + IntToStr(i+1)] := Strings[i];
            end;
          end;
      end;
      tCallV(BrokerResults, 'ORWDAL32 SAVE ALLERGY', [IntToStr(EditRec.IEN), Patient.DFN, RPCParam]);
      Result := BrokerResults[0];
    finally
      RPCParam.Free;
    end;
  finally
    BrokerResults.Free;
  end;
  // Include "Allergy Entered in Error" items require signature list.
  //cq-8002  -piece 2 is Allergy Entered in Error (IEN)
  // code added allowing v27 GUI changes to continue if M change is not released prior.
  //cq-14842 -  add observed/drug allergies to the fReview/fSignOrders forms for signature.
  if Length(Piece(Result, '^', 2)) > 0 then begin
    Changes.Add(10, Piece(Result, '^', 2), GetAllergyTitleText, '', 1);
  end;
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function RPCEnterNKAForPatient: string;
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->     begin
//kt //codex original -->       ClearParameters := True;
//kt //codex original -->       RemoteProcedure := 'ORWDAL32 SAVE ALLERGY';
//kt //codex original -->       Param[0].PType := literal;
//kt //codex original -->       Param[0].Value := '0';
//kt //codex original -->       Param[1].PType := literal;
//kt //codex original -->       Param[1].Value := Patient.DFN;
//kt //codex original -->       Param[2].PType := list;
//kt //codex original -->       with Param[2] do
//kt //codex original -->         Mult['"GMRANKA"']  := 'YES';
//kt //codex original -->       CallBroker;
//kt //codex original -->       Result := Results[0];
//kt //codex original -->     end;
//kt //codex original --> end;
function RPCEnterNKAForPatient: string;
var
  RPCParam: TParamRecord; //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    RPCParam := TParamRecord.Create(nil);
    try
      RPCParam.PType := list;
      RPCParam.Mult['"GMRANKA"'] := 'YES';
      tCallV(BrokerResults, 'ORWDAL32 SAVE ALLERGY', ['0', Patient.DFN, RPCParam]);
      Result := BrokerResults[0];
    finally
      RPCParam.Free;
    end;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;


//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SendARTBulletin(AFreeTextEntry: string; AComment: TStringList): string;
//kt //codex original --> var
//kt //codex original -->   i: integer;
//kt //codex original --> begin
//kt //codex original -->   with RPCBrokerV do
//kt //codex original -->     begin
//kt //codex original -->       ClearParameters := True;
//kt //codex original -->       RemoteProcedure := 'ORWDAL32 SEND BULLETIN';
//kt //codex original -->       Param[0].PType := literal;
//kt //codex original -->       Param[0].Value := User.DUZ;
//kt //codex original -->       Param[1].PType := literal;
//kt //codex original -->       Param[1].Value := Patient.DFN;
//kt //codex original -->       Param[2].PType := literal;
//kt //codex original -->       Param[2].Value := AFreeTextEntry;
//kt //codex original -->       if AComment.Count > 0 then with Param[3] do
//kt //codex original -->         begin
//kt //codex original -->           PType := list;
//kt //codex original -->           for i := 0 to AComment.Count - 1 do
//kt //codex original -->             Mult[IntToStr(Succ(i)) + ',0'] := AComment[i];
//kt //codex original -->           Mult['0'] := '^^' + IntToStr(AComment.Count);
//kt //codex original -->         end;
//kt //codex original -->       CallBroker;
//kt //codex original -->       Result := Results[0];
//kt //codex original -->     end;
//kt //codex original --> end;
function SendARTBulletin(AFreeTextEntry: string; AComment: TStringList): string;
var
  i: integer;
  RPCParam, TextParam: TParamRecord; //kt //codex 11/27/26
  BrokerResults: TStringList; //kt //codex 11/27/26
begin
  BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
  try
    TextParam := TParamRecord.Create(nil);
    try
      TextParam.PType := literal;
      TextParam.Value := AFreeTextEntry;
      RPCParam := TParamRecord.Create(nil);
      try
        RPCParam.PType := undefined; // Initial default.  The Broker skips this argument when there are no comments.
        if AComment.Count > 0 then begin
          RPCParam.PType := list;  //Change to list since there are comments.
          for i := 0 to AComment.Count - 1 do begin
            RPCParam.Mult[IntToStr(Succ(i)) + ',0'] := AComment[i];
          end;
          RPCParam.Mult['0'] := '^^' + IntToStr(AComment.Count);
        end;
        tCallV(BrokerResults, 'ORWDAL32 SEND BULLETIN', [User.DUZ, Patient.DFN, TextParam, RPCParam]);
      finally
        RPCParam.Free;
      end; //kt //codex 11/27/26 -- end mod --
      Result := BrokerResults[0];
    finally
      TextParam.Free;
    end;
  finally
    BrokerResults.Free;
  end; //kt //codex 11/27/26 -- end mod --
end;

// Site parameter functions

function ARTPatchInstalled: boolean;
begin
  with uARTPatchInstalled do
    if not PatchChecked then
      begin
        PatchInstalled := ServerHasPatch('GMRA*4.0*21');
        PatchChecked := True;
      end;
  Result := uARTPatchInstalled.PatchInstalled;
end;

function GetSiteParams: TGMRASiteParams;
var
  x: string;
begin
  with uGMRASiteParams do
    if not ParamsSet then
      begin
        x := sCallV('ORWDAL32 SITE PARAMS', [nil]);
        MarkIDBandFlag := (Piece(x, U, 5) <> '0');
        OriginatorCommentsRequired := (Piece(x, U, 4) = '1');
        ErrorCommentsEnabled := (Piece(x, U, 11) = '1');
        ParamsSet := True;
      end;
  Result := uGMRASiteParams;
end;

function MarkIDBand: boolean;
begin
  Result := GetSiteParams.MarkIDBandFlag;
end;

function RequireOriginatorComments: boolean;
begin
  Result := GetSiteParams.OriginatorCommentsRequired;
end;

function EnableErrorComments: boolean;
begin
  Result := GetSiteParams.ErrorCommentsEnabled;
end;

(*function IsARTClinicalUser(var AMessage: string): boolean;
const
  TX_NO_AUTH = 'You are not authorized to perform this action.' + CRLF +
               'Either the ORES or ORELSE key is required.';
begin
  Result := (User.UserClass > UC_CLERK);     // User has ORES or ORELSE key
  if not Result then AMessage := TX_NO_AUTH else AMessage := '';
end;*)

function IsARTClinicalUser(var AMessage: string): boolean;
const
  TX_NO_AUTH = 'You are not authorized to perform this action.' + CRLF;
var
  x: string;
begin
  with uARTClinUser do
  begin
    if not AccessChecked then
      begin
        x := sCallV('ORWDAL32 CLINUSER',[nil]);
        IsClinUser := (Piece(x, U, 1) = '1');
        if not IsClinUser then ReasonFailed := TX_NO_AUTH + Piece(x, U, 2) else ReasonFailed := '';
        AccessChecked := True;
      end;
    Result   := IsClinUser;
    AMessage := ReasonFailed ;
  end;
end;

function GetAllergyTitleText: string;
begin
    Result := FormatFMDateTime('mmm dd,yy', MakeFMDateTime(floatToStr(FMToday))) +
              '  ' + 'Adverse React/Allergy' + ', ' + Encounter.LocationName + ', ' + User.Name;
end;

end.
