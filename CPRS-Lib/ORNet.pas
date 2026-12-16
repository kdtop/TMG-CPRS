unit ORNet;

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



{$DEFINE CCOWBROKER}

interface

uses SysUtils, Windows, Classes, Forms, Controls, ORFn, TRPCB, RPCConf1, Dialogs
{$IFDEF CCOWBROKER}, CCOWRPCBroker {$ENDIF} ;  //, SharedRPCBroker;

type //kt //codex 12/6/26
  // Runs on the VCL thread. Copy any results needed after the callback returns. //kt //codex 12/6/26
  // Results is nil if retrieval failed. ErrorMessage also reports cleanup failures. //kt //codex 12/6/26
  TDeferredRPCCallback = reference to procedure(Results: TStrings; const ErrorMessage: string); //kt //codex 12/6/26
  TDeferredRPCScalarCallback = reference to procedure(const Value, ErrorMessage: string); //kt //codex 12/6/26

procedure SetBrokerServer(const AName: string; APort: Integer; WantDebug: Boolean);
function AuthorizedOption(const OptionName: string): Boolean;
function ConnectToServer(const OptionName: string): Boolean;
function MRef(glvn: string): string;
procedure CallV(const RPCName: string; const AParam: array of const; ReplyTimeoutMS: Integer = 0); //kt //codex 12/15/26
function sCallV(const RPCName: string; const AParam: array of const): string;  // Call the broker and return a scalar value.
procedure tCallV(ReturnData: TStrings; const RPCName: string; const AParam: array of const); overload;  //kt //codex 11/29/26
procedure tCallV(ReturnData: TStrings; const RPCName: string; const AParam: array of const; RaiseBrokerErrors: Boolean); overload;  //kt //codex 11/29/26

// Call on the VCL thread. Submission errors are raised before a callback is registered. //kt //codex 12/6/26
procedure Async_tCallV(const RPCName: string; const AParam: array of const;                          //kt //codex 12/6/26
                       const Callback: TDeferredRPCCallback; PollIntervalMS: Cardinal = 500);        //kt //codex 12/6/26
procedure Async_sCallV(const RPCName: string; const AParam: array of const;                          //kt //codex 12/6/26
                       const Callback: TDeferredRPCScalarCallback; PollIntervalMS: Cardinal = 500);  //kt //codex 12/6/26

function UpdateContext(NewContext: string; Force: Boolean = False): boolean;  //kt //codex 11/29/26
function IsBaseContext: boolean;
procedure CallBrokerInContext;
procedure CallBroker;
function RetainedRPCCount: Integer;
function IndexOfRPCID(ID : integer) : integer;
function IDOfRPCIndex(Index : integer) : integer;
procedure SetRetainedRPCMax(Value: Integer);
function GetRPCMax: integer;
procedure LoadRPCData(Dest: TStrings; ID: Integer);
function AccessRPCDataByIndex(Index : integer; var ID: Integer) : TStringList; //kt 9/9/23 added  -- Caller DOESN'T own object
function AccessRPCData(ID: Integer) : TStringList; //kt 9/11 added  -- Caller DOESN'T own object
function RPCDataChanged : boolean; //kt 9/23
procedure SetRPCDataAsReviewed; //kt 9/23
function PrevRPCDataID(CurrentID : integer) : integer; //kt
function NextRPCDataID(CurrentID : integer) : integer; //kt
function DottedIPStr: string;
procedure CallRPCWhenIdle(CallProc: TORIdleCallProc; Msg: String);
function ShowRPCList: Boolean;
procedure RPCCallsClear;  //kt 9/11 added
function RPCBrokerBusy : boolean; //kt added 11/4/21
procedure EnsureBroker;
function BrokerConnected: Boolean;  //kt //codex 11/28/26
function BrokerUserName: string;  //kt //codex 11/28/26
function BrokerFMNow: TFMDateTime; //kt //codex 12/6/26

(*
function pCallV(const RPCName: string; const AParam: array of const): PChar;
procedure wCallV(AControl: TControl; const RPCName: string; const AParam: array of const);
procedure WrapWP(Buf: pChar);
*)

var
{NOTICE!!
 Because RPCBrokerV is public, it is possible to use it to call RPC's directly.
 DON'T DO THIS, and instead use callV, sCallV, or tCallV.

 The reason is if event-triggered RPC's are called when the broker is in the middle of
 a different call, then things will break.  The callV() functions have guards against this.

 RPCBrokerBusy() can be used to determine if the broker is in the middle of a call.

 //kt 11/29/26
}


{$IFDEF CCOWBROKER}
  RPCBrokerV: TCCOWRPCBroker;
{$ELSE}
  RPCBrokerV: TRPCBroker;
  //RPCBrokerV: TSharedRPCBroker;
{$ENDIF}
  RPCLastCall: string;

  //kt //codex original -->   AppStartedCursorForm: TForm = nil;
  FilteredRPCCalls : TStringList;  //kt 9/11 Any RPC calls with names held in this list held will not be logged

implementation

uses
  DateUtils, //kt 9/11
  ExtCtrls, Generics.Collections, //kt //codex 12/6/26
  Winsock;

type
  TRPCCallList = class(TStringList)  //kt added class 9/9/23
    //The purpose of this class is to all each RPC call data record to have an ID
    //   that doesn't change when the list fills up and old records start getting
    //   deleted.
    //NOTE: obj.strings[i] will hold ID value
    //      obj.objects[i] will hold pointer to TStringList for 1 RPC call
    private
      FLastID : integer;
      FReviewedID : integer;
      function GetNextID : integer;
      function GetSL(ID : integer) : TStringList;
      function GetSLByIndex(Index : integer) : TStringList;
    public
      constructor Create();
      destructor Destroy(); override; //kt //codex 8/30/26
      function Add(AStringList : TStringList) : integer; reintroduce;  //returns ID //kt //codex 8/30/26
      procedure DeleteAndFree(ID : Integer);  //this will delete entry and free contained TStringList, if ID is valid;
      procedure DeleteAndFreeIndex(Index : integer);
      procedure ClearAndFree;
      procedure SetAsReviewed;
      function ModifiedSinceLastReview : boolean;
      function IndexOfID(ID : integer): integer;
      function IDofIndex(index : integer) : integer;
      property ItemsByIndex[AnIndex : Integer]: TStringList read GetSLByIndex;
      property Items[ID: Integer]: TStringList read GetSL;
      property LastID : integer read FLastID;
  end;

//kt //codex 12/6/26 -- begin mod --
  TDeferredRPCCall = class
    Handle: string;
    Callback: TDeferredRPCCallback;
    PollIntervalMS: Cardinal;
    NextPoll: UInt64;
  end;

  TDeferredRPCPoller = class
  private
    FTimer: TTimer;
    FCalls: TObjectList<TDeferredRPCCall>;
    FPolling: Boolean;
    procedure SchedulePoll;
    procedure PollTimer(Sender: TObject);
  public
    constructor Create;
    destructor Destroy; override;
    procedure Submit(const RPCName: string; const AParam: array of const;
      const Callback: TDeferredRPCCallback; PollIntervalMS: Cardinal);
  end;
//kt //codex 12/6/26 -- end mod --

const
  // *** these are constants from RPCBErr.pas, will broker document them????
  XWB_M_REJECT =  20000 + 2;  // M error
  XWB_BadSignOn = 20000 + 4;  // SignOn 'Error' (happens when cancel pressed)

var
  //kt uCallList: TList;
  TMGCallList : TRPCCallList; //kt 9/9/23
  //kt //codex 12/6/26 -- begin mod --
  ServerClock: record
    Valid: Boolean;
    Socket: Integer;
    ClientTime: TDateTime;
    ClientTick: UInt64;
    Offset: TDateTime;
  end;
  //kt //codex 12/6/26 -- end mod --
  DeferredRPCPoller: TDeferredRPCPoller; //kt //codex 12/6/26
  uMaxCalls: Integer;
  uShowRPCs: Boolean;
  uBaseContext: string = '';
  uCurrentContext: string = '';
  TMGRPCCallInProcess : boolean; //kt 7/2018 //Variable to signal busy status.  Access via RPCBrokerBusy

  //=====================================================================================
  //=====================================================================================

  constructor TRPCCallList.Create();
  //kt added 9/2023
  begin
    inherited Create;
    FLastID := -1;
    SetAsReviewed;
  end;

  destructor TRPCCallList.Destroy();
  begin
    ClearAndFree;
    inherited Destroy;
  end;

  function TRPCCallList.GetNextID : integer;
  //kt added 9/2023
  begin
    inc(FLastID);
    result := FLastID;
  end;

  function TRPCCallList.Add(AStringList : TStringList) : integer;  //returns ID
  //kt added 9/2023
  var ID : integer;
  begin
    ID := GetNextID;
    Self.AddObject(IntToStr(ID), AStringList);
    result := ID;
  end;

  function TRPCCallList.IndexOfID(ID : integer): integer;
  begin
    result := Self.IndexOf(IntToStr(ID));
  end;

  function TRPCCallList.IDofIndex(index : integer) : integer;
  var s : string;
  begin
    if (index >= 0) and (index < self.Count) then begin
      s := self.Strings[index];
      result := StrToIntDef(s, -1);
    end else begin
      result := -1;
    end;
  end;

  function TRPCCallList.GetSLByIndex(Index : integer) : TStringList;
  begin
    if (index >= 0) and (index < self.Count) then begin
      result := TStringList(self.Objects[index]);
    end else begin
      result := nil;
    end;
  end;

  function TRPCCallList.GetSL(ID : integer) : TStringList;
  //kt added 9/2023
  var index : integer;
  begin
    index := IndexOfID(ID);
    if index >= 0 then begin
      result := TStringList(Self.Objects[index]);
    end else begin
      result := nil;
    end;
  end;

  procedure TRPCCallList.SetAsReviewed;
  begin
    FReviewedID := FLastID;
  end;

  function TRPCCallList.ModifiedSinceLastReview : boolean;
  begin
    result := (FReviewedID <> FLastID);
  end;

  procedure TRPCCallList.DeleteAndFreeIndex(Index : integer);
  //kt added 9/2023
  var SL : TStringList;
  begin
    if (Index < 0) or (Index >= Self.Count) then exit;
    SL := TStringList(Self.Objects[Index]);
    SL.Free;
    Self.Delete(Index);
  end;

  procedure TRPCCallList.DeleteAndFree(ID : Integer);  //this will delete entry and free contained TStringList;
  //kt added 9/2023
  var index : integer;
  begin
    index := Self.IndexOf(IntToStr(ID));
    if index < 0 then exit;
    DeleteAndFreeIndex(index);
  end;

  procedure TRPCCallList.ClearAndFree;
  //kt added 9/2023
  var index : integer;
      SL : TStringList;
  begin
    for index := self.Count-1 downto 0 do begin
      SL := TStringList(self.objects[index]);
      SL.Free;
    end;
    inherited Clear;
    FLastID := -1;
  end;

  //=====================================================================================
  //=====================================================================================

function RPCBrokerBusy : boolean;
//kt added 11/4/21
begin
  Result := TMGRPCCallInProcess;
end;

{ private procedures and functions ---------------------------------------------------------- }

procedure EnsureBroker;
{ ensures that a broker object has been created - creates & initializes it if necessary }
begin
  if RPCBrokerV = nil then
  begin
{$IFDEF CCOWBROKER}
    RPCBrokerV := TCCOWRPCBroker.Create(Application);
{$ELSE}
    RPCBrokerV := TRPCBroker.Create(Application);
    //RPCBrokerV := TSharedRPCBroker.Create(Application);
{$ENDIF}
    with RPCBrokerV do
    begin
      KernelLogIn := True;
      Login.Mode  := lmAppHandle;
      ClearParameters := True;
      ClearResults := True;
      DebugMode := False;
    end;
  end;
end;

procedure SetList(AStringList: TStrings; ParamIndex: Integer);
{ places TStrings into RPCBrokerV.Mult[n], where n is a 1-based (not 0-based) index }
var
  i: Integer;
begin
  with RPCBrokerV.Param[ParamIndex] do begin
    PType := list;
	  with AStringList do for i := 0 to Count - 1 do Mult[IntToStr(i+1)] := Strings[i]; //kt //codex 8/30/26
  end;
end;

procedure SetParams(const RPCName: string; const AParam: array of const);
{ takes the params (array of const) passed to xCallV and sets them into RPCBrokerV.Param[i] }
const
  BoolChar: array[boolean] of char = ('0', '1');

var //kt //codex 7/24/26
  i: integer; //kt //codex 7/24/26
  TmpExt: Extended; //kt //codex 7/24/26
  MultIndex: Integer; //kt //codex 11/27/26
  MultSubscript: string; //kt //codex 11/27/26

  procedure AssignBrokerParam(ParamIndex: Integer; const AValue: string); //kt //codex 8/30/26
  var //kt //codex 7/24/26
    BrokerValue: string; //kt //codex 8/30/26

  begin //kt //codex 7/24/26
    BrokerValue := AValue; //kt //codex 7/24/26
    with RPCBrokerV.Param[ParamIndex] do begin //kt //codex 7/24/26
      if (Length(BrokerValue) > 0) and (BrokerValue[1] = AnsiChar(#1)) then begin //kt //codex 7/24/26
        BrokerValue := Copy(BrokerValue, 2, Length(BrokerValue)); //kt //codex 7/24/26
        PType := reference; //kt //codex 7/24/26
      end; //kt //codex 7/24/26
      Value := BrokerValue; //kt //codex 7/24/26
    end; //kt //codex 7/24/26
  end; //kt //codex 7/24/26

begin //kt //codex 7/24/26
  RPCLastCall := RPCName + ' (SetParam begin)';
  if Length(RPCName) = 0 then raise Exception.Create('No RPC Name');
  EnsureBroker;
  with RPCBrokerV do begin
    ClearParameters := True;
    RemoteProcedure := RPCName;
    for i := 0 to High(AParam) do with AParam[i] do begin
      Param[i].PType := literal;
      case VType of
        vtInteger:    AssignBrokerParam(i, IntToStr(VInteger)); //kt //codex 8/30/26
        vtBoolean:    AssignBrokerParam(i, BoolChar[VBoolean]); //kt //codex 8/30/26
        vtChar:       if VChar = #0 then //kt //codex 7/24/26
                        AssignBrokerParam(i, '') //kt //codex 7/24/26
                      else //kt //codex 7/24/26
                        AssignBrokerParam(i, string(VChar)); //kt //codex 8/30/26
        vtWideChar:   if VWideChar = #0 then //kt //codex 7/24/26
                          AssignBrokerParam(i, '') //kt //codex 7/24/26
                        else //kt //codex 7/24/26
                          AssignBrokerParam(i, VWideChar); //kt //codex 8/30/26
        //vtExtended:   Param[i].Value := FloatToStr(VExtended^);
        vtExtended:   begin //kt //codex 7/24/26
                        TmpExt := VExtended^; //kt //codex 7/24/26
                        if(abs(TmpExt) < 0.0000000000001) then TmpExt := 0; //kt //codex 7/24/26
                          AssignBrokerParam(i, FloatToStr(TmpExt)); //kt //codex 8/30/26
                        end; //kt //codex 7/24/26
        vtString:     AssignBrokerParam(i, string(VString^)); //kt //codex 8/30/26
        vtPChar:      AssignBrokerParam(i, string(VPChar)); //kt //codex 8/30/26
        vtPWideChar:  AssignBrokerParam(i, WideString(VPWideChar)); //kt //codex 8/30/26
        vtPointer:    if VPointer = nil //kt //codex 7/24/26
                        then ClearParameters := True {Param[i].PType := null} //kt //codex 7/24/26
                        else raise Exception.Create('Pointer type must be nil.'); //kt //codex 7/24/26
        //kt //codex original --> vtObject: if VObject is TStrings then SetList(TStrings(VObject), i);
        vtObject: begin //kt //codex 11/27/26 -- begin mod --
          if VObject is TStrings then begin
            SetList(TStrings(VObject), i);
          end else if VObject is TParamRecord then begin
            Param[i].PType := TParamRecord(VObject).PType;
            Param[i].Value := TParamRecord(VObject).Value;
            Param[i].Mult.Sorted := TParamRecord(VObject).Mult.Sorted;
            for MultIndex := 0 to TParamRecord(VObject).Mult.Count - 1 do begin
              MultSubscript := TParamRecord(VObject).Mult.Subscript(MultIndex);
              Param[i].Mult[MultSubscript] := TParamRecord(VObject).Mult[MultSubscript];
            end;
          end;
        end; //kt //codex 11/27/26 -- end mod --
        vtAnsiString: AssignBrokerParam(i, string(AnsiString(VAnsiString))); //kt //codex 8/30/26
        vtWideString: AssignBrokerParam(i, WideString(VWideString)); //kt //codex 8/30/26
        vtUnicodeString: AssignBrokerParam(i, UnicodeString(VUnicodeString)); //kt //codex 8/30/26
        vtInt64:      AssignBrokerParam(i, IntToStr(VInt64^)); //kt //codex 8/30/26
        else raise Exception.Create('Unable to pass parameter type to Broker.');
      end; {case}
    end; {for}
  end; {with}
  RPCLastCall := RPCName + ' (SetParam end)';
end;

{ public procedures and functions ----------------------------------------------------------- }

function BrokerConnected: Boolean;
//kt //codex added entire function 11/28/26
begin
  Result := Assigned(RPCBrokerV) and RPCBrokerV.Connected;
end;

function BrokerUserName: string;
//kt //codex added entire function 11/28/26
begin
  Result := RPCBrokerV.User.Name;
end;

//kt //codex 11/29/26 -- prior code below --
// function UpdateContext(NewContext: string): boolean;
// begin
//   if NewContext = uCurrentContext then
//     Result := TRUE
//   else
//   begin
//     Result := RPCBrokerV.CreateContext(NewContext);
//     if Result then
//       uCurrentContext := NewContext
//     else
//     if (NewContext <> uBaseContext) and RPCBrokerV.CreateContext(uBaseContext) then
//       uCurrentContext := uBaseContext
//     else
//       uCurrentContext := '';
//   end;
// end;
function UpdateContext(NewContext: string; Force: Boolean): boolean;  //kt //codex 11/29/26 -- begin mod --
begin
  if not Force and (NewContext = uCurrentContext) then begin
    Result := True;
  end else begin
    Result := RPCBrokerV.CreateContext(NewContext);
    if Result then begin
      uCurrentContext := NewContext;
    end else if (NewContext <> uBaseContext) and RPCBrokerV.CreateContext(uBaseContext) then begin
      uCurrentContext := uBaseContext;
    end else begin
      uCurrentContext := '';
    end;
  end;
end;  //kt //codex 11/29/26 -- end mod --

function IsBaseContext: boolean;
begin
  Result := ((uCurrentContext = uBaseContext) or (uCurrentContext = ''));
end;

procedure BeginBrokerCall(const RPCName: string);
//kt //codex added entire procedure 11/29/26
begin
  if RPCBrokerBusy then begin
    raise EBrokerError.Create('The RPC Broker is busy. Cannot call "' + RPCName + '".');
  end;
  TMGRPCCallInProcess := True;
end;

procedure EndBrokerCall;
//kt //codex added entire procedure 11/29/26
begin
  TMGRPCCallInProcess := False;
end;

procedure ExecuteBrokerCall(Reply: TStrings);  //kt //codex 11/29/26
var
  AStringList: TStringList;
  i, j: Integer;
  x, y: string;
  Time1,Time2 : TDateTime; //kt 9/11
  TMGFiltered : boolean; //kt 9/11

begin
  //kt //codex 11/29/26 -- prior code below --
  // if TMGRPCCallInProcess then begin  //kt 7/10/18
  //   ShowMessage('Warning: RPC "'+RPCBrokerV.RemoteProcedure+'"'+CRLF+
  //               'being called in midst of another RPC call.');
  // end;
  // TMGRPCCallInProcess := true; //kt
  AStringList := nil; //kt //codex 11/28/26
  Time1 := 0; //kt //codex 11/29/26
  try
    RPCLastCall := RPCBrokerV.RemoteProcedure + ' (CallBroker begin)';
    if uShowRPCs then StatusText(RPCBrokerV.RemoteProcedure);
    with RPCBrokerV do if not Connected then begin  // happens if broker connection is lost
      if Assigned(Reply) then begin  //kt //codex 11/29/26 -- begin mod --
        raise EBrokerError.Create('The RPC Broker is disconnected.');
      end;  //kt //codex 11/29/26 -- end mod --
      ClearResults := True;
      Exit;
    end;
    {//kt
    if uCallList.Count = uMaxCalls then begin
      AStringList := uCallList.Items[0];
      AStringList.Free;
      uCallList.Delete(0);
    end;
    }
    //kt //codex 11/28/26 -- prior code below --
    //kt //codex original -->     if TMGCallList.Count = uMaxCalls then begin  //kt added
    //kt //codex original -->       TMGCallList.DeleteAndFreeIndex(0);
    //kt //codex original -->     end;
    //kt //codex original -->     AStringList := TStringList.Create;
    //kt //codex original -->     TMGFiltered := (FilteredRPCCalls.IndexOf(RPCBrokerV.RemoteProcedure) >= 0); //kt 9/11
    //kt //codex original -->     AStringList.Add(RPCBrokerV.RemoteProcedure);
    //kt //codex original -->     if uCurrentContext <> uBaseContext then
    //kt //codex original -->       AStringList.Add('Context: ' + uCurrentContext);
    //kt //codex original -->     Time1 := GetTime;                                  //kt 9/11
    //kt //codex original -->     AStringList.Add('Called at: '+ TimeToStr(Time1));  //kt 9/11
    //kt //codex original -->     AStringList.Add(' ');
    //kt //codex original -->     AStringList.Add('Params ------------------------------------------------------------------');
    //kt //codex original -->     with RPCBrokerV do for i := 0 to Param.Count - 1 do
    //kt //codex original -->     begin
    //kt //codex original -->       case Param[i].PType of
    //kt //codex original -->       //global:    x := 'global';
    //kt //codex original -->       list:      x := 'list';
    //kt //codex original -->       literal:   x := 'literal';
    //kt //codex original -->       //null:      x := 'null';
    //kt //codex original -->       reference: x := 'reference';
    //kt //codex original -->       undefined: x := 'undefined';
    //kt //codex original -->       //wordproc:  x := 'wordproc';
    //kt //codex original -->       end;
    //kt //codex original -->       AStringList.Add(x + #9 + Param[i].Value);
    //kt //codex original -->       if Param[i].PType = list then begin
    //kt //codex original -->         for j := 0 to Param[i].Mult.Count - 1 do begin
    //kt //codex original -->           x := Param[i].Mult.Subscript(j);
    //kt //codex original -->           y := Param[i].Mult[x];
    //kt //codex original -->           AStringList.Add(#9 + '(' + x + ')=' + y);
    //kt //codex original -->         end;
    //kt //codex original -->       end;
    //kt //codex original -->     end; {with...for}
    TMGFiltered := FilteredRPCCalls.IndexOf(RPCBrokerV.RemoteProcedure) >= 0; //kt //codex 11/28/26 -- begin mod --
    if not TMGFiltered then begin
      if TMGCallList.Count = uMaxCalls then begin  //kt added
        TMGCallList.DeleteAndFreeIndex(0);
      end;
      AStringList := TStringList.Create;
      AStringList.Add(RPCBrokerV.RemoteProcedure);
      if uCurrentContext <> uBaseContext then begin
        AStringList.Add('Context: ' + uCurrentContext);
      end;
      Time1 := GetTime;                                  //kt 9/11
      AStringList.Add('Called at: '+ TimeToStr(Time1));  //kt 9/11
      AStringList.Add(' ');
      AStringList.Add('Params ------------------------------------------------------------------');
      with RPCBrokerV do begin
        for i := 0 to Param.Count - 1 do begin
          case Param[i].PType of
          //global:    x := 'global';
          list:      x := 'list';
          literal:   x := 'literal';
          //null:      x := 'null';
          reference: x := 'reference';
          undefined: x := 'undefined';
          //wordproc:  x := 'wordproc';
          end;
          AStringList.Add(x + #9 + Param[i].Value);
          if Param[i].PType = list then begin
            for j := 0 to Param[i].Mult.Count - 1 do begin
              x := Param[i].Mult.Subscript(j);
              y := Param[i].Mult[x];
              AStringList.Add(#9 + '(' + x + ')=' + y);
            end;
          end;
        end;
      end;
    end; //kt //codex 11/28/26 -- end mod --
    //RPCBrokerV.Call;
    try
      //kt //codex original --> RPCBrokerV.Call;
      if Assigned(Reply) then begin  //kt //codex 11/29/26 -- begin mod --
        RPCBrokerV.lstCall(Reply);
      end else begin
        RPCBrokerV.Call;
      end;  //kt //codex 11/29/26 -- end mod --
    except
      // The broker erroneously sets connected to false if there is any error (including an
      // error on the M side). It should only set connection to false if there is no connection.
      on E:EBrokerError do begin
        if Assigned(Reply) then begin  //kt //codex 11/29/26 -- begin mod --
          raise;
        end;  //kt //codex 11/29/26 -- end mod --
        if E.Code = XWB_M_REJECT then begin
          x := 'An error occurred on the server.' + CRLF + CRLF + E.Action;
          Application.MessageBox(PChar(x), 'Server Error', MB_OK);
        end else begin
          raise;
        end;
      (*
        case E.Code of
        XWB_M_REJECT:  begin
                         x := 'An error occurred on the server.' + CRLF + CRLF + E.Action;
                         Application.MessageBox(PChar(x), 'Server Error', MB_OK);
                       end;
        else           begin
                         x := 'An error occurred with the network connection.' + CRLF +
                              'Action was: ' + E.Action + CRLF + 'Code was: ' + E.Mnemonic +
                              CRLF + CRLF + 'Application cannot continue.';
                         Application.MessageBox(PChar(x), 'Network Error', MB_OK);
                       end;
        end;
        *)
        // make optional later...
        if not RPCBrokerV.Connected then begin
          Application.Terminate;
        end;
      end;
    end;
    //kt //codex 11/28/26 -- prior code below --
    //kt //codex original -->     AStringList.Add(' ');
    //kt //codex original -->     AStringList.Add('Results -----------------------------------------------------------------');
    //kt //codex original -->     FastAddStrings(RPCBrokerV.Results, AStringList);
    //kt //codex original -->     AStringList.Add(' ');  //kt 9/11
    //kt //codex original -->     Time2 := GetTime;      //kt 9/11
    //kt //codex original -->     AStringList.Add('Elapsed Time: ' + IntToStr(Round(MilliSecondSpan(Time2,Time1))) + ' ms');  //kt 9/11
    //kt //codex original -->     if not TMGFiltered then begin //kt 9/11
    //kt //codex original -->       //kt uCallList.Add(AStringList);
    //kt //codex original -->       TMGCallList.Add(AStringList); //kt
    //kt //codex original -->     end;                         //kt 9/11
    if Assigned(AStringList) then begin //kt //codex 11/28/26 -- begin mod --
      AStringList.Add(' ');
      AStringList.Add('Results -----------------------------------------------------------------');
      //kt //codex original --> FastAddStrings(RPCBrokerV.Results, AStringList);
      if Assigned(Reply) then begin  //kt //codex 11/29/26 -- begin mod --
        FastAddStrings(Reply, AStringList);
      end else begin
        FastAddStrings(RPCBrokerV.Results, AStringList);
      end;  //kt //codex 11/29/26 -- end mod --
      AStringList.Add(' ');  //kt 9/11
      Time2 := GetTime;      //kt 9/11
      AStringList.Add('Elapsed Time: ' + IntToStr(Round(MilliSecondSpan(Time2,Time1))) + ' ms');  //kt 9/11
      TMGCallList.Add(AStringList);
      AStringList := nil;
    end; //kt //codex 11/28/26 -- end mod --
    if uShowRPCs then StatusText('');
    RPCLastCall := RPCBrokerV.RemoteProcedure + ' (completed)';
  finally
    AStringList.Free; //kt //codex 11/28/26
    //kt //codex original --> TMGRPCCallInProcess := false; //kt
  end;
end;

procedure CallPreparedRPC(RestoreBaseContext: Boolean);
//kt //codex added entire procedure 11/29/26
begin
  BeginBrokerCall(RPCBrokerV.RemoteProcedure);
  try
    if RestoreBaseContext then begin
      UpdateContext(uBaseContext);
    end;
    ExecuteBrokerCall(nil);
  finally
    //kt //codex original --> TMGRPCCallInProcess := False;
    EndBrokerCall; //kt //codex 11/29/26
  end;
end;

procedure CallBrokerInContext;
//kt //codex added entire procedure 11/29/26
begin
  //kt //codex original --> ExecuteBrokerCall(nil);
  CallPreparedRPC(False); //kt //codex 11/29/26
end;

procedure CallBroker;
begin
  //kt //codex original --> UpdateContext(uBaseContext);
  //kt //codex original --> CallBrokerInContext;
  CallPreparedRPC(True); //kt //codex 11/29/26
end;

procedure SetBrokerServer(const AName: string; APort: Integer; WantDebug: Boolean);
{ makes the initial connection to a server }
begin
  ServerClock.Valid := False; //kt //codex 12/6/26
  EnsureBroker;
  with RPCBrokerV do
  begin
    Server := AName;
    if APort > 0 then ListenerPort := APort;
    DebugMode := WantDebug;
    Connected := True;
  end;
end;

function AuthorizedOption(const OptionName: string): Boolean;
{ checks to see if the user is authorized to use this application }
begin
  EnsureBroker;
  Result := RPCBrokerV.CreateContext(OptionName);
  if Result then
  begin
    if (uBaseContext = '') then
      uBaseContext := OptionName;
    uCurrentContext := OptionName;
  end;
end;

function ConnectToServer(const OptionName: string): Boolean;
{ establish initial connection to server using optional command line parameters and check that
  this application (option) is allowed for this user }
var
  WantDebug: Boolean;
  AServer, APort, x: string;
  i, ModalResult: Integer;
begin
  Result := False;
  WantDebug := False;
  AServer := '';
  APort := '';
  for i := 1 to ParamCount do            // params may be: S[ERVER]=hostname P[ORT]=port DEBUG
  begin
    if UpperCase(ParamStr(i)) = 'DEBUG' then WantDebug := True;
    if UpperCase(ParamStr(i)) = 'SHOWRPCS' then uShowRPCs := True;
    x := UpperCase(Piece(ParamStr(i), '=', 1));
    if (x = 'S') or (x = 'SERVER') then AServer := Piece(ParamStr(i), '=', 2);
    if (x = 'P') or (x = 'PORT') then APort := Piece(ParamStr(i), '=', 2);
  end;
  if (AServer = '') or (APort = '') then
  begin
    ModalResult := GetServerInfo(AServer, APort);
    if ModalResult = mrCancel then Exit;
  end;
  // use try..except to work around errors in the Broker SignOn screen
  try
    SetBrokerServer(AServer, StrToIntDef(APort, 9200), WantDebug);
    Result := AuthorizedOption(OptionName);
    if Result then Result := RPCBrokerV.Connected;
    RPCBrokerV.RPCTimeLimit := 300;
  except
    on E:EBrokerError do
    begin
      if E.Code <> XWB_BadSignOn then InfoBox(E.Message, 'Error', MB_OK or MB_ICONERROR);
      Result := False;
    end;
  end;
end;

function MRef(glvn: string): string;
{ prepends ASCII 1 to string, allows SetParams to interpret as an M reference }
begin
  Result := #1 + glvn;
end;

//kt //codex 12/6/26 -- prior code below --
//kt //codex original --> function GetRPCCursor: TCursor;
//kt //codex original --> var
//kt //codex original -->   pt: TPoint;
//kt //codex original --> begin
//kt //codex original -->   Result := crHourGlass;
//kt //codex original -->   if assigned(AppStartedCursorForm) and (AppStartedCursorForm.Visible) then
//kt //codex original -->   begin
//kt //codex original -->     pt := Mouse.CursorPos;
//kt //codex original -->     if PtInRect(AppStartedCursorForm.BoundsRect, pt) then
//kt //codex original -->       Result := crAppStart;
//kt //codex original -->   end;
//kt //codex original --> end;

//============= CORE RPC CALLING ROUTINES ==============================

function RunRPC(const RPCName: string; const AParam: array of const;
                ReturnData: TStrings; RaiseBrokerErrors: Boolean;
                ReadScalar: Boolean = False; ReplyTimeoutMS: Integer = 0): string; //kt //codex 12/15/26
//kt //codex added entire function 11/29/26
var
  //kt //codex original -->   SavedCursor: TCursor;
  SavedClearParameters: Boolean;
  SavedReplyTimeoutMS: Integer; //kt //codex 12/15/26
  DirectReply: TStrings;
begin
  BeginBrokerCall(RPCName);
  try
    Result := '';
    //kt //codex 12/6/26 -- prior code below --
    //kt //codex original -->     SavedCursor := Screen.Cursor;
    //kt //codex original -->     try
    //kt //codex original -->       Screen.Cursor := GetRPCCursor;
    DirectReply := nil; //kt //codex 12/6/26 -- begin mod --
    SavedClearParameters := False;
    if RaiseBrokerErrors then begin
      ReturnData.Clear;
      EnsureBroker;
      if not BrokerConnected then begin
        raise EBrokerError.Create('The RPC Broker is disconnected.');
      end;
      if not UpdateContext(uBaseContext) then begin
        raise EBrokerError.Create('Unable to restore the CPRS RPC context.');
      end;
      SavedClearParameters := RPCBrokerV.ClearParameters;
      DirectReply := ReturnData;
    end;
    try
      if RaiseBrokerErrors then begin
        RPCBrokerV.Param.Clear;
      end;
      SetParams(RPCName, AParam);
      if not RaiseBrokerErrors then begin
        UpdateContext(uBaseContext);
      end;
      // Scope the reply deadline to this RPC. Context setup above and later
      // calls use their own timeout settings, even when this call raises.
      SavedReplyTimeoutMS := RPCBrokerV.RPCReplyTimeoutMS; //kt //codex 12/15/26 -- begin mod --
      RPCBrokerV.RPCReplyTimeoutMS := ReplyTimeoutMS;
      try
        ExecuteBrokerCall(DirectReply);
      finally
        RPCBrokerV.RPCReplyTimeoutMS := SavedReplyTimeoutMS;
      end; //kt //codex 12/15/26 -- end mod --
      if ReadScalar and (RPCBrokerV.Results.Count > 0) then begin
        Result := RPCBrokerV.Results[0];
      end else if Assigned(ReturnData) and not RaiseBrokerErrors then begin
        FastAssign(RPCBrokerV.Results, ReturnData);
      end;
    finally
      if RaiseBrokerErrors then begin
        RPCBrokerV.ClearParameters := SavedClearParameters;
      end;
    end; //kt //codex 12/6/26 -- end mod --
    //kt //codex original -->     finally
    //kt //codex original -->       Screen.Cursor := SavedCursor;
    //kt //codex original -->     end;
  finally
    //kt //codex original --> TMGRPCCallInProcess := False;
    EndBrokerCall; //kt //codex 11/29/26
  end;
end;

function sCallV(const RPCName: string; const AParam: array of const): string;
// calls the broker and returns a scalar value.
begin
  Result := RunRPC(RPCName, AParam, nil, False, True); //kt //codex 11/29/26
end;


function BrokerFMNow: TFMDateTime;
//kt //codex added entire function 12/6/26
const
  ClockChangeTolerance = 5 / SecsPerDay;
var
  LocalTime: TDateTime;
  Elapsed: TDateTime;
  StartTick, EndTick: UInt64;
  Socket: Integer;
begin
  Result := 0;
  if not BrokerConnected then begin
    ServerClock.Valid := False;
    Exit;
  end;

  Socket := RPCBrokerV.Socket;
  if ServerClock.Valid and (ServerClock.Socket = Socket) then begin
    LocalTime := Now;
    Elapsed := (GetTickCount64 - ServerClock.ClientTick) / MSecsPerDay;
    // Recheck the offset after a wall-clock jump, including a local DST change.
    if RPCBrokerBusy or
       (Abs(LocalTime - ServerClock.ClientTime - Elapsed) <= ClockChangeTolerance) then begin
      Exit(DateTimeToFMDateTime(ServerClock.ClientTime + ServerClock.Offset + Elapsed));
    end;
  end;

  ServerClock.Valid := False;
  StartTick := GetTickCount64;
  Result := StrToFloatDef(sCallV('ORWU DT', ['NOW']), 0);
  EndTick := GetTickCount64;
  LocalTime := Now;
  if (Result <= 0) or not BrokerConnected or (RPCBrokerV.Socket <> Socket) then begin
    Exit;
  end;
  // Use the midpoint of the round trip as the time of the server sample.
  ServerClock.ClientTick := EndTick;
  ServerClock.ClientTime := LocalTime;
  ServerClock.Offset := FMDateTimeToDateTime(Result) - LocalTime +
    (EndTick - StartTick) / (2 * MSecsPerDay);
  ServerClock.Socket := Socket;
  ServerClock.Valid := True;
end;


procedure CallV(const RPCName: string; const AParam: array of const; ReplyTimeoutMS: Integer); //kt //codex 12/15/26
// calls the broker leaving results in results property which must be read by caller
begin
  RunRPC(RPCName, AParam, nil, False, False, ReplyTimeoutMS); //kt //codex 12/15/26
end;


procedure tCallV(ReturnData: TStrings; const RPCName: string; const AParam: array of const); overload;  //kt //codex 11/29/26
// calls the broker and returns TStrings data
begin
  tCallV(ReturnData, RPCName, AParam, False); //kt //codex 11/29/26
end;

procedure tCallV(ReturnData: TStrings; const RPCName: string; const AParam: array of const;
  RaiseBrokerErrors: Boolean); overload;
//kt //codex added entire procedure 11/29/26
begin
  if ReturnData = nil then begin
    raise Exception.Create('TString not created');
  end;
  RunRPC(RPCName, AParam, ReturnData, RaiseBrokerErrors);
end;

constructor TDeferredRPCPoller.Create;
//kt //codex 12/6/26
begin
  inherited Create;
  FCalls := TObjectList<TDeferredRPCCall>.Create;
  FTimer := TTimer.Create(nil);
  FTimer.Enabled := False;
  FTimer.OnTimer := PollTimer;
end;

destructor TDeferredRPCPoller.Destroy;
//kt //codex 12/6/26
begin
  FTimer.Free;
  FCalls.Free;
  inherited Destroy;
end;

procedure TDeferredRPCPoller.SchedulePoll;
//kt //codex added entire procedure 12/6/26
var
  Call: TDeferredRPCCall;
  Earliest, NowTick: UInt64;
begin
  if FPolling or Application.Terminated or (FCalls.Count = 0) then begin
    Exit;
  end;
  Earliest := High(UInt64);
  for Call in FCalls do begin
    if Call.NextPoll < Earliest then begin
      Earliest := Call.NextPoll;
    end;
  end;
  NowTick := GetTickCount64;
  if Earliest > NowTick then begin
    FTimer.Interval := Cardinal(Earliest - NowTick);
  end else begin
    FTimer.Interval := 1;
  end;
  FTimer.Enabled := True;
end;

procedure TDeferredRPCPoller.Submit(const RPCName: string; const AParam: array of const;
  const Callback: TDeferredRPCCallback; PollIntervalMS: Cardinal);
//kt //codex added entire procedure 12/6/26
var
  Args: TArray<TVarRec>;
  Reply: TStringList;
  Call: TDeferredRPCCall;
  I: Integer;
begin
  // The local starter expects the RPC name followed by the target's parameters.
  // Borrow TVarRec values only for the synchronous submission.
  SetLength(Args, Length(AParam) + 1);
  Args[0].VType := vtUnicodeString;
  Args[0].VUnicodeString := Pointer(RPCName);
  for I := 0 to High(AParam) do begin
    Args[I + 1] := AParam[I];
  end;

  Reply := TStringList.Create;
  try
    tCallV(Reply, 'XWB DEFERRED RPC', Args, True);
    for I := 0 to Reply.Count - 1 do begin
      if Piece(Reply[I], '^', 1) = '-1' then begin
        raise EBrokerError.Create(Reply[I]);
      end;
    end;
    if (Reply.Count = 0) or (Reply[0] = '') then begin
      raise EBrokerError.Create('The deferred RPC returned no handle.');
    end;
    Call := TDeferredRPCCall.Create;
    Call.Handle := Reply[0];
    Call.Callback := Callback;
    Call.PollIntervalMS := PollIntervalMS;
    Call.NextPoll := GetTickCount64 + PollIntervalMS;
    FCalls.Add(Call);
  finally
    Reply.Free;
  end;
  SchedulePoll;
end;

procedure TDeferredRPCPoller.PollTimer(Sender: TObject);
//kt //codex added entire procedure 12/6/26
var
  Call, Candidate: TDeferredRPCCall;
  Reply, Results: TStringList;
  NowTick: UInt64;
  Status, ErrorMessage: string;
begin
  FTimer.Enabled := False;
  if FPolling or Application.Terminated then begin
    Exit;
  end;
  if RPCBrokerBusy then begin
    FTimer.Interval := 50;
    FTimer.Enabled := True;
    Exit;
  end;

  NowTick := GetTickCount64;
  Call := nil;
  for Candidate in FCalls do begin
    if Candidate.NextPoll <= NowTick then begin
      Call := Candidate;
      Break;
    end;
  end;
  if Call = nil then begin
    SchedulePoll;
    Exit;
  end;

  Reply := TStringList.Create;
  Results := nil;
  FPolling := True;
  try
    try
      tCallV(Reply, 'XWB DEFERRED STATUS', [Call.Handle], True);
      if Reply.Count = 0 then begin
        raise EBrokerError.Create('The deferred RPC returned no status.');
      end;
      Status := Piece(Reply[0], '^', 1);
      if Status = '0' then begin
        Call.NextPoll := GetTickCount64 + Call.PollIntervalMS;
        Exit;
      end;
      if Status <> '1' then begin
        raise EBrokerError.Create('Deferred RPC status: ' + Reply[0]);
      end;
      tCallV(Reply, 'XWB DEFERRED GETDATA', [Call.Handle], True);
      Results := Reply;
      Reply := nil;
    except
      on E: Exception do begin
        ErrorMessage := E.Message;
      end;
    end;

    try
      if Reply = nil then begin
        Reply := TStringList.Create;
      end;
      tCallV(Reply, 'XWB DEFERRED CLEAR', [Call.Handle], True);
      if (Reply.Count = 0) or (Reply[0] <> '1') then begin
        raise EBrokerError.Create('The server did not confirm cleanup.');
      end;
    except
      on E: Exception do begin
        if ErrorMessage <> '' then begin
          ErrorMessage := ErrorMessage + sLineBreak;
        end;
        ErrorMessage := ErrorMessage + 'Deferred RPC cleanup: ' + E.Message;
      end;
    end;

    FCalls.Extract(Call);
    try
      if not Application.Terminated then begin
        Call.Callback(Results, ErrorMessage);
      end;
    finally
      Call.Free;
    end;
  finally
    Reply.Free;
    Results.Free;
    FPolling := False;
    SchedulePoll;
  end;
end;

procedure Async_tCallV(const RPCName: string; const AParam: array of const; //kt //codex 12/6/26
  const Callback: TDeferredRPCCallback; PollIntervalMS: Cardinal);
//kt //codex added entire procedure 12/6/26
begin
  if GetCurrentThreadId <> MainThreadID then begin
    raise EArgumentException.Create('Async_tCallV requires the VCL thread.'); //kt //codex 12/6/26
  end;
  if (Trim(RPCName) = '') or (Length(AParam) > 10) then begin
    raise EArgumentException.Create('Async_tCallV requires an RPC name and at most ten parameters.'); //kt //codex 12/6/26
  end;
  if (PollIntervalMS = 0) or not Assigned(Callback) then begin
    raise EArgumentException.Create('Async_tCallV requires a callback and a positive poll interval.'); //kt //codex 12/6/26
  end;
  if DeferredRPCPoller = nil then begin
    DeferredRPCPoller := TDeferredRPCPoller.Create;
  end;
  DeferredRPCPoller.Submit(RPCName, AParam, Callback, PollIntervalMS);
end;


procedure Async_sCallV(const RPCName: string; const AParam: array of const;
  const Callback: TDeferredRPCScalarCallback; PollIntervalMS: Cardinal);
//kt //codex added entire procedure 12/6/26
var
  ScalarCallback: TDeferredRPCScalarCallback;
begin
  if not Assigned(Callback) then begin
    raise EArgumentException.Create('Async_sCallV requires a callback.');
  end;
  ScalarCallback := Callback;
  Async_tCallV(RPCName, AParam,
    procedure(Results: TStrings; const ErrorMessage: string)
    var
      Value: string;
    begin
      Value := '';
      if Assigned(Results) and (Results.Count > 0) then begin
        Value := Results[0];
      end;
      ScalarCallback(Value, ErrorMessage);
    end,
    PollIntervalMS);
end;


(*  uncomment if these are needed -

function pCallV(const RPCName: string; const AParam: array of const): PChar;
{ Calls the Broker.  Result is a PChar containing raw Broker data. }
{ -- Caller must dispose the string that is returned -- }
var
  SavedCursor: TCursor;
begin
  SavedCursor := Screen.Cursor;
  Screen.Cursor := GetRPCCursor;
  SetParams(RPCName, AParam);
  RPCBrokerV.Call;
  pCallV := StrNew(RPCBrokerV.Results.GetText);
  Screen.Cursor := SavedCursor;
end;

procedure wCallV(AControl: TControl; const RPCName: string; const AParam: array of const);
{ Calls the Broker.  Places data into control (wrapped). }
var
  BufPtr: PChar;
begin
  BufPtr := pCallV(RPCName, AParam);
  WrapWP(BufPtr);
  AControl.SetTextBuf(BufPtr);
  StrDispose(BufPtr);
end;

procedure WrapWP(Buf: pChar);
{ Iterates through Buf and wraps text in the same way that FM wraps text. }
var
  PSub: PChar;
begin
  PSub := StrScan(Buf, #13);
  while PSub <> nil do
  begin
    if Ord(PSub[2]) > 32 then
    begin
      StrMove(PSub, PSub + SizeOf(Char), StrLen(PSub));
      PSub[0] := #32;
    end
    else repeat Inc(PSub, SizeOf(Char)) until (Ord(PSub[0]) > 32) or (PSub = StrEnd(PSub));
    PSub := StrScan(PSub, #13);
  end;
end;

*)

// ==================================================================================

function RetainedRPCCount: Integer;
begin
  //kt Result := uCallList.Count;
  Result := TMGCallList.Count;  //kt
end;

procedure SetRetainedRPCMax(Value: Integer);
begin
  if Value > 0 then uMaxCalls := Value;
end;

function GetRPCMax: integer;
begin
  Result := uMaxCalls;
end;

procedure LoadRPCData(Dest: TStrings; ID: Integer);
var SL : TStringList;  //kt
begin
  //kt if (ID > -1) and (ID < uCallList.Count) then FastAssign(TStringList(uCallList.Items[ID]), Dest);
  SL := TMGCallList.GetSL(ID);  //kt
  if Assigned(SL) then FastAssign(SL, Dest) else Dest.Clear; //kt
end;

function AccessRPCDataByIndex(Index : integer; var ID: Integer) : TStringList; //kt 9/9/23 added  -- Caller DOESN'T own object
begin
  Result := TMGCallList.GetSLByIndex(Index);
  ID := TMGCallList.IDofIndex(Index);
end;


function AccessRPCData(ID: Integer) : TStringList;
//kt 9/11 added  -- Caller DOESN'T own object
begin
  result := TMGCallList.GetSL(ID);  //kt
  {  //kt 9/9/23
  Result := nil;
  if (ID > -1) and (ID < uCallList.Count) then begin
    Result := TStringList(uCallList.Items[ID]);
  end;
  }
end;

function RPCDataChanged : boolean; //kt 9/23
begin
  result := TMGCallList.ModifiedSinceLastReview;
end;

procedure SetRPCDataAsReviewed; //kt 9/23
begin
  TMGCallList.SetAsReviewed;
end;

function PrevRPCDataID(CurrentID : integer) : integer; //kt
var index: integer;
begin
  index := TMGCallList.IndexOfID(CurrentID);
  if index > 0 then begin
    Result := TMGCallList.IDofIndex(index-1);
  end else begin
    Result := CurrentID;
  end;
end;

function NextRPCDataID(CurrentID : integer) : integer; //kt
var index: integer;
begin
  index := TMGCallList.IndexOfID(CurrentID);
  if index < TMGCallList.Count-1 then begin
    Result := TMGCallList.IDofIndex(index+1);
  end else begin
    Result := CurrentID;
  end;
end;

function IndexOfRPCID(ID : integer) : integer;
begin
  Result := TMGCallList.IndexOfID(ID);
end;

function IDOfRPCIndex(Index : integer) : integer;
begin
  Result := TMGCallList.IDofIndex(Index);
end;

function DottedIPStr: string;
{ return the IP address of the local machine as a string in dotted form: nnn.nnn.nnn.nnn }
const
  WINSOCK1_1 = $0101;      // minimum required version of WinSock
  SUCCESS = 0;             // value returned by WinSock functions if no error
var
  //WSAData: TWSAData;       // structure to hold startup information
  HostEnt: PHostEnt;       // pointer to Host Info structure (see WinSock 1.1, page 60)
  IPAddr: PInAddr;         // pointer to IP address in network order (4 bytes)
  LocalName: array[0..255] of AnsiChar;  // buffer for the name of the client machine
begin
  Result := 'No IP Address';
  // ensure the Winsock DLL has been loaded (should be if there is a broker connection)
  //if WSAStartup(WINSOCK1_1, WSAData) <> SUCCESS then Exit;
  //try
    // get the name of the client machine
    if gethostname(LocalName, SizeOf(LocalName) - 1) <> SUCCESS then Exit;
    // get information about the client machine (contained in a record of type THostEnt)
    HostEnt := gethostbyname(LocalName);
    if HostEnt = nil then Exit;
    // get a pointer to the four bytes that contain the IP address
    // Dereference HostEnt to get the THostEnt record.  In turn, dereference the h_addr_list
    // field to get a pointer to the IP address.  The pointer to the IP address is type PChar,
    // so it needs to be typecast as PInAddr in order to make the call to inet_ntoa.
    IPAddr := PInAddr(HostEnt^.h_addr_list^);
    // Dereference IPAddr (which is a PChar typecast as PInAddr) to get the 4 bytes that need
    // to be passed to inet_ntoa.  A string with the IP address in dotted format is returned.
    Result := string(inet_ntoa(IPAddr^));
  //finally
    // causes the reference counter in Winsock (set by WSAStartup, above) to be decremented
    //WSACleanup;
  //end;
end;

procedure RPCIdleCallDone(Msg: string);
begin
  RPCBrokerV.ClearResults := True; 
end;

procedure CallRPCWhenIdle(CallProc: TORIdleCallProc; Msg: String);
begin
  CallWhenIdleNotifyWhenDone(CallProc, RPCIdleCallDone, Msg);
end;

procedure RPCCallsClear;
//kt 9/11 -- Added entire fuction.
begin
  TMGCallList.ClearAndFree;
  {//kt 9/9/23
  while uCallList.Count > 0 do begin
    TStringList(uCallList.Items[0]).Free;
    uCallList.Delete(0);
  end;
  }
end;

function ShowRPCList: Boolean;
begin
  if uShowRPCS then Result := True
  else Result := False;
end;


initialization
  RPCBrokerV := nil;
  RPCLastCall := 'No RPCs called';
  //kt uCallList := TList.Create;
  TMGCallList := TRPCCallList.Create;
  uMaxCalls := 500;  //kt -- was 100
  uShowRPCs := False;
  FilteredRPCCalls := TStringList.Create;  //kt 9/11
  FilteredRPCCalls.Add('TMG CPRS CHANGE ES'); //kt //codex 11/28/26

finalization
  DeferredRPCPoller.Free; //kt //codex 12/6/26
  { //kt 9/9/23
  while uCallList.Count > 0 do
  begin
    TStringList(uCallList.Items[0]).Free;
    uCallList.Delete(0);
  end;
  uCallList.Free;
  }
  TMGCallList.Destroy; //kt  -- frees all owned TStringLists
  FilteredRPCCalls.Free;  //kt 9/11
end.
