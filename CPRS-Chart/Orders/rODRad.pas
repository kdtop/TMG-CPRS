unit rODRad;

interface

uses SysUtils, Classes, ORNet, ORFn, rCore, uCore, TRPCB, dialogs ;

     { Radiology Ordering Calls }
//kt //codex original --> function ODForRad(const PatientDFN, AnEventDiv: string; ImagingType: integer): TStrings;  //*DFN*
procedure ODForRad(const PatientDFN, AnEventDiv: string; ImagingType: integer; Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function SubsetOfRadProcs(ImagingType: integer; const StartFrom: string; Direction: Integer): TStrings;
procedure SubsetOfRadProcs(ImagingType: integer; const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26
function ImagingMessage(AnIEN: Integer): string;
function PatientOnIsolationProcedures(const PatientDFN: string): boolean ;  //*DFN*
//kt //codex original --> function SubsetOfRadiologists: TStrings;
procedure SubsetOfRadiologists(Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function SubsetOfImagingTypes: TStrings;
procedure SubsetOfImagingTypes(Dest: TStrings); //kt //codex 11/27/26
//kt //codex original --> function SubsetOfRadSources(SrcType: string): TStrings;
procedure SubsetOfRadSources(SrcType: string; Dest: TStrings); //kt //codex 11/27/26
function LocationType(Location: integer): string;
function ReasonForStudyCarryOn: Boolean;

implementation

uses   rODBase;
(*    fODBase, rODBase, fODRad;*)


//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function ODForRad(const PatientDFN, AnEventDiv: string; ImagingType: integer): TStrings;  //*DFN*
//kt //codex original --> { Returns init values for radiology dialog.  The results must be used immediately. }
//kt //codex original --> begin
//kt //codex original -->   CallV('ORWDRA32 DEF', [PatientDFN, AnEventDiv, ImagingType]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end;
procedure ODForRad(const PatientDFN, AnEventDiv: string; ImagingType: integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWDRA32 DEF', [PatientDFN, AnEventDiv, ImagingType]);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubsetOfRadProcs(ImagingType: integer; const StartFrom: string; Direction: Integer): TStrings;
//kt //codex original -->   // Needed separate call because of 'RA REQUIRE DETAILED' divisional parameter.
//kt //codex original -->   // Screens out 'Broad' procedures if parameter true.
//kt //codex original --> begin
//kt //codex original -->   Callv('ORWDRA32 RAORDITM',[StartFrom, Direction, ImagingType]);
//kt //codex original -->   Result := RPCBrokerV.Results;
//kt //codex original --> end ;
procedure SubsetOfRadProcs(ImagingType: integer; const StartFrom: string; Direction: Integer; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWDRA32 RAORDITM',[StartFrom, Direction, ImagingType]);
end; //kt //codex 11/27/26 -- end mod --

function ImagingMessage(AnIEN: Integer): string;
var
   x: string ;
   i: integer ;
   BrokerResults: TStringList; //kt //codex 11/27/26
begin
    //kt //codex 11/27/26 -- prior code below --
    //kt //codex original --> CallV('ORWDRA32 PROCMSG', [AnIEN]);
    //kt //codex original --> for i := 0 to RPCBrokerV.Results.Count-1 do
    //kt //codex original -->    x := x + RPCBrokerV.Results[i] + #13#10 ;
    //kt //codex original --> Result := x ;
    BrokerResults := TStringList.Create; //kt //codex 11/27/26 -- begin mod --
    try
      tCallV(BrokerResults, 'ORWDRA32 PROCMSG', [AnIEN]);
      for i := 0 to BrokerResults.Count-1 do begin
        x := x + BrokerResults[i] + #13#10;
      end;
      Result := x;
    finally
      BrokerResults.Free;
    end; //kt //codex 11/27/26 -- end mod --
end;

function PatientOnIsolationProcedures(const PatientDFN: string): boolean ;  //*DFN*
begin
  Result := (StrToInt(Piece(sCallV('ORWDRA32 ISOLATN', [PatientDFN]),U,1)) > 0) ;
end ;

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubsetOfRadiologists: TStrings;
//kt //codex original --> begin
//kt //codex original -->   Callv('ORWDRA32 APPROVAL',['']);
//kt //codex original -->   Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure SubsetOfRadiologists(Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWDRA32 APPROVAL',['']);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubsetOfImagingTypes: TStrings;
//kt //codex original --> begin
//kt //codex original -->   Callv('ORWDRA32 IMTYPSEL',['']);
//kt //codex original -->   Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure SubsetOfImagingTypes(Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWDRA32 IMTYPSEL',['']);
end; //kt //codex 11/27/26 -- end mod --

//kt //codex 11/27/26 -- prior code below --
//kt //codex original --> function SubsetOfRadSources(SrcType: string): TStrings;
//kt //codex original --> begin
//kt //codex original -->   Callv('ORWDRA32 RADSRC',[SrcType]);
//kt //codex original -->   Result := RPCBrokerV.Results ;
//kt //codex original --> end ;
procedure SubsetOfRadSources(SrcType: string; Dest: TStrings); //kt //codex 11/27/26 -- begin mod --
begin
  tCallV(Dest, 'ORWDRA32 RADSRC',[SrcType]);
end; //kt //codex 11/27/26 -- end mod --

function LocationType(Location: integer): string;
begin
  Result := sCallV('ORWDRA32 LOCTYPE',[Location]);
end;

function ReasonForStudyCarryOn: Boolean;
begin
  Result := sCallV('ORWDXM1 SVRPC',['']) = '1';
end;

end.
