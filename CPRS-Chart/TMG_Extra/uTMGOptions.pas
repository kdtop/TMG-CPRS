unit uTMGOptions;
//kt Added entire unit.  2/10/10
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
  IniFiles, SysUtils, Forms, uCore, ORFn,  ORNet, Trpcb;

var
  USE_SERVER_INI : boolean;
  Initialized : boolean;

  Procedure WriteBool(const Key: String; Value: Boolean; AsDefault : boolean = false);
  Procedure WriteInteger(const Key: String; Value: Integer; AsDefault : boolean = false);
  Procedure WriteString(const Key: String; Value: String; AsDefault : boolean = false);
  Function ReadBool(const Key: String; Default: Boolean): Boolean;
  Function ReadInteger(const Key: String; Default: Integer): Integer;
  Function ReadString(const Key: String; Default: String): String;

implementation

uses
  Classes;

const
  DEFAULT_SECTION = 'DEFAULT';

var
  StrList : TStringList;
  OptionsIniFile : TIniFile;  //kt 8/09
  
  procedure TMGOptionsInitialize;
  var //kt //codex 11/28/26
    BrokerResults: TStringList; //kt //codex 11/28/26
  begin
    OptionsIniFile := TIniFile.Create(ChangeFileExt(Application.ExeName, '.INI'));  //kt
    StrList := TStringList.Create;

    //if RPC exists, use in lieu of INI file
    //kt //codex 11/28/26 -- prior code below --
    //kt //codex original -->     RPCBrokerV.remoteprocedure := 'XWB IS RPC AVAILABLE';
    //kt //codex original -->     RPCBrokerV.Param[0].Value := 'TMG INIFILE GET';
    //kt //codex original -->     RPCBrokerV.Param[0].ptype := literal;
    //kt //codex original -->     RPCBrokerV.Param[1].Value := 'R';
    //kt //codex original -->     RPCBrokerV.Param[1].ptype := literal;
    //kt //codex original -->     //RPCResult := RPCBrokerV.StrCall;
    //kt //codex original -->     CallBroker;
    //kt //codex original -->     if RPCBrokerV.Results.Count >0 then begin
    //kt //codex original -->       USE_SERVER_INI := StrToBool(RPCBrokerV.Results.Strings[0]);  {returns 1 if available, 0 if not available}
    //kt //codex original -->     end else begin
    //kt //codex original -->       USE_SERVER_INI := false;
    //kt //codex original -->     end;
    BrokerResults := TStringList.Create; //kt //codex 11/28/26 -- begin mod --
    try
      tCallV(BrokerResults, 'XWB IS RPC AVAILABLE', ['TMG INIFILE GET', 'R']);
      if BrokerResults.Count > 0 then begin
        USE_SERVER_INI := StrToBool(BrokerResults[0]);
      end else begin
        USE_SERVER_INI := false;
      end;
    finally
      BrokerResults.Free;
    end; //kt //codex 11/28/26 -- end mod --
    Initialized := true;
  end;

  procedure CallIniRPC(Dest: TStrings; const RPCName, Section, Key, Value: string);
  //kt //codex added entire procedure 11/28/26
  var
    Parameters: TComponent;
    SectionParam, KeyParam, ValueParam: TParamRecord;
  begin
    // Preserve literal strings, including values that start with ORNet's reference prefix.
    Parameters := TComponent.Create(nil);
    try
      SectionParam := TParamRecord.Create(Parameters);
      SectionParam.PType := literal;
      SectionParam.Value := Section;
      KeyParam := TParamRecord.Create(Parameters);
      KeyParam.PType := literal;
      KeyParam.Value := Key;
      ValueParam := TParamRecord.Create(Parameters);
      ValueParam.PType := literal;
      ValueParam.Value := Value;
      if Dest = nil then begin
        CallV(RPCName, [SectionParam, KeyParam, ValueParam]);
      end else begin
        tCallV(Dest, RPCName, [SectionParam, KeyParam, ValueParam]);
      end;
    finally
      Parameters.Free;
    end;
  end;

  procedure WriteRPCStr(const Section, Key: String; Value: String);
  begin
    //kt //codex 11/28/26 -- prior code below --
    //kt //codex original -->     RPCBrokerV.remoteprocedure := 'TMG INIFILE SET';
    //kt //codex original -->     RPCBrokerV.Param[0].Value := Section;
    //kt //codex original -->     RPCBrokerV.Param[0].ptype := literal;
    //kt //codex original -->     RPCBrokerV.Param[1].Value := Key;
    //kt //codex original -->     RPCBrokerV.Param[1].ptype := literal;
    //kt //codex original -->     RPCBrokerV.Param[2].Value := Value;
    //kt //codex original -->     RPCBrokerV.Param[2].ptype := literal;
    //kt //codex original -->     //RPCBrokerV.Call;
    //kt //codex original -->     CallBroker;
    CallIniRPC(nil, 'TMG INIFILE SET', Section, Key, Value); //kt //codex 11/28/26
  end;

  function ReadRPCStr(const Section, Key, Default: String) : string;
  var //kt //codex 11/28/26
    BrokerResults: TStringList; //kt //codex 11/28/26
  begin
    //kt //codex 11/28/26 -- prior code below --
    //kt //codex original -->     RPCBrokerV.remoteprocedure := 'TMG INIFILE GET';
    //kt //codex original -->     RPCBrokerV.param[0].ptype := literal;
    //kt //codex original -->     RPCBrokerV.param[0].value := Section;
    //kt //codex original -->     RPCBrokerV.Param[1].ptype := literal;
    //kt //codex original -->     RPCBrokerV.param[1].value := Key;
    //kt //codex original -->     RPCBrokerV.Param[2].ptype := literal;
    //kt //codex original -->     RPCBrokerV.param[2].value := Default;
    //kt //codex original -->     //Result := Piece(RPCBrokerV.StrCall,'^',2);
    //kt //codex original -->     CallBroker;
    //kt //codex original -->     if RPCBrokerV.Results.Count > 0 then begin
    //kt //codex original -->       Result := Piece(RPCBrokerV.Results.Strings[0],'^',2);
    //kt //codex original -->     end else begin
    //kt //codex original -->       Result := Default;
    //kt //codex original -->     end;
    BrokerResults := TStringList.Create; //kt //codex 11/28/26 -- begin mod --
    try
      CallIniRPC(BrokerResults, 'TMG INIFILE GET', Section, Key, Default);
      if BrokerResults.Count > 0 then begin
        Result := Piece(BrokerResults[0], '^', 2);
      end else begin
        Result := Default;
      end;
    finally
      BrokerResults.Free;
    end; //kt //codex 11/28/26 -- end mod --
  end;


  Procedure WriteBool(const Key: String; Value: Boolean; AsDefault : boolean = false);
  begin
    if Initialized = False then TMGOptionsInitialize;
    if AsDefault then begin
      if USE_SERVER_INI then begin
        WriteRPCStr(DEFAULT_SECTION,Key,BoolToStr(Value));
      end else begin
        OptionsIniFile.WriteBool(DEFAULT_SECTION,Key,Value);
      end;
    end else begin
      if USE_SERVER_INI then begin
        WriteRPCStr(User.Name,Key,BoolToStr(Value));
      end else begin
        OptionsIniFile.ReadSection(DEFAULT_SECTION,StrList);
        if (StrList.IndexOf(Key)=-1) or (OptionsIniFile.ReadBool(DEFAULT_SECTION,Key,false)<>Value) then begin
          OptionsIniFile.WriteBool(User.Name,Key,Value);  //Only write user value if differs from default value
        end;
      end;
    end;
  end;

  Procedure WriteInteger(const Key: String; Value: Integer; AsDefault : boolean = false);
  begin
   if Initialized = False then TMGOptionsInitialize;
    if AsDefault then begin
      if USE_SERVER_INI then begin
        WriteRPCStr(DEFAULT_SECTION,Key,IntToStr(Value));
      end else begin
        OptionsIniFile.WriteInteger(DEFAULT_SECTION,Key,Value);
      end;
    end else begin
      if USE_SERVER_INI then begin
        WriteRPCStr(User.Name,Key,IntToStr(Value));
      end else begin
        OptionsIniFile.ReadSection(DEFAULT_SECTION,StrList);
        if (StrList.IndexOf(Key)=-1) or (OptionsIniFile.ReadInteger(DEFAULT_SECTION,Key,-999)<>Value) then begin
          OptionsIniFile.WriteInteger(User.Name,Key,Value);  //Only write user value if differs from default value
        end;
      end;
    end;
  end;

  Procedure WriteString(const Key: String; Value: String; AsDefault : boolean = false);
  begin
    if Initialized = False then TMGOptionsInitialize;
    if AsDefault then begin
      if USE_SERVER_INI then begin
        WriteRPCStr(DEFAULT_SECTION,Key,Value);
      end else begin
        OptionsIniFile.WriteString(DEFAULT_SECTION,Key,Value);
      end;
    end else begin
      if USE_SERVER_INI then begin
        WriteRPCStr(User.Name,Key,Value);
      end else begin
        OptionsIniFile.ReadSection(DEFAULT_SECTION,StrList);
        if (StrList.IndexOf(Key)=-1) or (OptionsIniFile.ReadString(DEFAULT_SECTION,Key,'xxx')<>Value) then begin
          OptionsIniFile.WriteString(User.Name,Key,Value);  //Only write user value if differs from default value
        end;
      end;
    end;
  end;

  Function ReadBool(const Key: String; Default: Boolean): Boolean;
  begin
    if Initialized = False then TMGOptionsInitialize;
    if USE_SERVER_INI then begin
      Result := StrToBool(ReadRPCStr(User.Name,Key,BoolToStr(Default)));
    end else begin
      OptionsIniFile.ReadSection(User.Name,StrList);
      if StrList.IndexOf(Key) > -1 then begin
        Result := OptionsIniFile.ReadBool(User.Name,Key,Default);
      end else begin
        Result := OptionsIniFile.ReadBool(DEFAULT_SECTION,Key,Default);
      end;
    end;
  end;

  Function ReadInteger(const Key: String; Default: Integer): Integer;
  begin
    if Initialized = False then TMGOptionsInitialize;
    if USE_SERVER_INI then begin
      Result := StrToInt(ReadRPCStr(User.Name,Key,IntToStr(Default)));
    end else begin
      OptionsIniFile.ReadSection(User.Name,StrList);
      if StrList.IndexOf(Key) > -1 then begin
        Result := OptionsIniFile.ReadInteger(User.Name,Key,Default);
      end else begin
        Result := OptionsIniFile.ReadInteger(DEFAULT_SECTION,Key,Default);
      end;
    end;
  end;

  Function ReadString(const Key: String; Default: String): String;
  begin
    if Initialized = False then TMGOptionsInitialize;
    if USE_SERVER_INI then begin
      Result := ReadRPCStr(User.Name,Key,Default);
    end else begin
      OptionsIniFile.ReadSection(User.Name,StrList);
      if StrList.IndexOf(Key) > -1 then begin
        Result := OptionsIniFile.ReadString(User.Name,Key,Default);
      end else begin
        Result := OptionsIniFile.ReadString(DEFAULT_SECTION,Key,Default);
      end;
    end;
  end;


initialization
  Initialized := false;


finalization
  OptionsIniFile.Free;  //kt 8/09
  StrList.Free;

end.

