{
    MikDefGen  - Tool for adding device support to compilers
    Copyright (C) 2021 VCC
    initial release date: 02 Dec 2021
    initial author: VCC

    This file is part of MikDefGen project.

    Permission is hereby granted, free of charge, to any person obtaining a copy
    of this software and associated documentation files (the "Software"),
    to deal in the Software without restriction, including without limitation
    the rights to use, copy, modify, merge, publish, distribute, sublicense,
    and/or sell copies of the Software, and to permit persons to whom the
    Software is furnished to do so, subject to the following conditions:

    The above copyright notice and this permission notice shall be included
    in all copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
    EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
    MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
    IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM,
    DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT,
    TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE
    OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
}

unit PICCFG;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, PICCFGTypes;


procedure LoadCFGBits; cdecl;
procedure ReleaseCFGBits; cdecl;
function GetCFGBitCount: Integer; cdecl;
function GetCFGBitFieldCount(ACFGBitIndex: Integer): Integer; cdecl;
function GetCFGBitSettingCount(ACFGBitIndex, AFieldIndex: Integer): Integer; cdecl;

procedure GetCFGBitInfo(ACFGBitIndex: Integer; ACFGBitInfo: PSerializedCFGBitInfo); cdecl;
procedure GetCFGBitFieldInfo(ACFGBitIndex, AFieldIndex: Integer; ACFGBitFieldInfo: PSerializedFieldInfo); cdecl;
procedure GetCFGBitSettingInfo(ACFGBitIndex, AFieldIndex, ASettingIndex: Integer; ACFGBitSettingInfo: PSerializedSettingInfo); cdecl;


implementation


uses
  MikDefGenConsts, PluginInternals, PICUtils, PluginUtils, DOM;


threadvar
  CFGBits: TCFGBitArr;


procedure LoadCFGBits; cdecl;  //- should be called before calling other CFGBits functions
var
  ConfigSectorNode, DCRDefNode, DCRModeNode, DCRModeListNode, DCRFieldDef, DCRFieldSemanticNode: TDOMNode;
  ConfigBitCount, FieldCount, SettingCount, i, j, k: Integer;
  WVALUEStr: string;
  WVALUETemp: DWord;
  BitOffset: Integer;
  PosSemiColon: Integer;
begin
  PluginLastError := '';
  try
    ConfigSectorNode := GetConfigSectorNode;

    if ConfigSectorNode = nil then
    begin
      SetLength(CFGBits, 0);
      PluginLastError := 'Can''t get ConfigSectorNode';
      Exit;
    end;

    ConfigBitCount := 0;
    for i := 0 to ConfigSectorNode.ChildNodes.Count - 1 do
    begin
      if ConfigSectorNode.ChildNodes.Item[i].NodeName = 'edc:DCRDef' then
      begin
        Inc(ConfigBitCount);
        SetLength(CFGBits, ConfigBitCount);
        DCRDefNode := ConfigSectorNode.ChildNodes.Item[i];

        CFGBits[ConfigBitCount - 1].SKEY := GetPotentialNodeValue(DCRDefNode.Attributes.GetNamedItem('edc:cname'), '');
        CFGBits[ConfigBitCount - 1].WADDR := HexToInt(GetPotentialNodeValue(DCRDefNode.Attributes.GetNamedItem('edc:_addr'), ''));
        CFGBits[ConfigBitCount - 1].WUNUSED := (not HexToInt(GetPotentialNodeValue(DCRDefNode.Attributes.GetNamedItem('edc:impl'), ''))) and $FF; // $FFFF  $FFFFFFFF     may not be valid approach for all devices
        CFGBits[ConfigBitCount - 1].DEFVALUE := GetPotentialNodeValue(DCRDefNode.Attributes.GetNamedItem('edc:default'), '');

        DCRModeNode := nil;
        if DCRDefNode.ChildNodes.Count > 0 then
        begin
          DCRModeListNode := DCRDefNode.FindNode('edc:DCRModeList');

          if DCRModeListNode <> nil then
          begin
            if DCRModeListNode.ChildNodes.Count > 0 then
              DCRModeNode := DCRModeListNode.FindNode('edc:DCRMode');
          end;
        end;

        if DCRModeNode <> nil then
        begin
          BitOffset := 0;
          FieldCount := 0;
          for j := 0 to DCRModeNode.ChildNodes.Count - 1 do
          begin
            if DCRModeNode.ChildNodes.Item[j].NodeName = 'edc:DCRFieldDef' then
              if Pos('RESERVED', GetPotentialNodeValue(DCRModeNode.ChildNodes.Item[j].Attributes.GetNamedItem('edc:cname'), '')) = 0 then
                if GetPotentialNodeValue(DCRModeNode.ChildNodes.Item[j].Attributes.GetNamedItem('edc:isidehidden'), '') <> 'true' then
                begin
                  Inc(FieldCount);
                  DCRFieldDef := DCRModeNode.ChildNodes.Item[j];
                  SetLength(CFGBits[ConfigBitCount - 1].FIELD, FieldCount);

                  CFGBits[ConfigBitCount - 1].FIELD[FieldCount - 1].SKEY := GetPotentialNodeValue(DCRFieldDef.Attributes.GetNamedItem('edc:cname'), '');
                  CFGBits[ConfigBitCount - 1].FIELD[FieldCount - 1].WMASK := HexToInt(GetPotentialNodeValue(DCRFieldDef.Attributes.GetNamedItem('edc:mask'), '')) shl BitOffset;
                  CFGBits[ConfigBitCount - 1].FIELD[FieldCount - 1].SDESC := GetPotentialNodeValue(DCRFieldDef.Attributes.GetNamedItem('edc:desc'), '');
                  CFGBits[ConfigBitCount - 1].FIELD[FieldCount - 1].WINIT := CFGBits[ConfigBitCount - 1].FIELD[FieldCount - 1].WMASK; ///////////////////////////// should be one of the available settings, or none of them   (to be none, the field has to be converted to string)    may also be edc:access combined with edc:default/edc:factorydefault

                  if GetPotentialNodeValue(DCRFieldDef.Attributes.GetNamedItem('edc:ishidden'), '') = 'true' then //not sure if this is the rule
                    CFGBits[ConfigBitCount - 1].FIELD[FieldCount - 1].SFLAGS := 'h';    //also, not sure when to set the "x" flag, as in "xh".

                  CFGBits[ConfigBitCount - 1].FIELD[FieldCount - 1].WMIN := 0; ///////////////////////////// TBD
                  CFGBits[ConfigBitCount - 1].FIELD[FieldCount - 1].WFUSEADDR := 0; ///////////probably, address of WORMHole (+ reg offset) + bit offset
                  CFGBits[ConfigBitCount - 1].FIELD[FieldCount - 1].WFUSEMASK := CFGBits[ConfigBitCount - 1].FIELD[FieldCount - 1].WMASK; ////////////////// TBD

                  SettingCount := 0;
                  for k := 0 to DCRFieldDef.ChildNodes.Count - 1 do
                  begin
                    DCRFieldSemanticNode := DCRFieldDef.ChildNodes.Item[k];

                    if DCRFieldDef.ChildNodes.Item[k].NodeName = 'edc:DCRFieldSemantic' then
                      if Pos('RESERVED', GetPotentialNodeValue(DCRFieldSemanticNode.Attributes.GetNamedItem('edc:cname'), '')) = 0 then
                        if GetPotentialNodeValue(DCRFieldSemanticNode.Attributes.GetNamedItem('edc:isidehidden'), '') <> 'true' then
                        begin
                          Inc(SettingCount);
                          SetLength(CFGBits[ConfigBitCount - 1].FIELD[FieldCount - 1].SETTING, SettingCount);

                          CFGBits[ConfigBitCount - 1].FIELD[FieldCount - 1].SETTING[SettingCount - 1].SDESC := GetPotentialNodeValue(DCRFieldSemanticNode.Attributes.GetNamedItem('edc:desc'), '');
                          PosSemiColon := Pos(';', CFGBits[ConfigBitCount - 1].FIELD[FieldCount - 1].SETTING[SettingCount - 1].SDESC);
                          Delete(CFGBits[ConfigBitCount - 1].FIELD[FieldCount - 1].SETTING[SettingCount - 1].SDESC, PosSemiColon, MaxInt);

                          CFGBits[ConfigBitCount - 1].FIELD[FieldCount - 1].SETTING[SettingCount - 1].WREQ := CFGBits[ConfigBitCount - 1].FIELD[FieldCount - 1].WMASK; /////looks weird

                          WVALUEStr := GetPotentialNodeValue(DCRFieldSemanticNode.Attributes.GetNamedItem('edc:when'), '');
                          WVALUEStr := Copy(WVALUEStr, Pos('== ', WVALUEStr) + 3, MaxInt);
                          WVALUETemp := HexToInt(WVALUEStr) shl BitOffset;

                          CFGBits[ConfigBitCount - 1].FIELD[FieldCount - 1].SETTING[SettingCount - 1].WVALUE := WVALUETemp;
                        end;
                  end; //for k

                  BitOffset := BitOffset + Integer(HexToInt(GetPotentialNodeValue(DCRFieldDef.Attributes.GetNamedItem('edc:nzwidth'), '0')));

                  //delete the whole field if it contains no settings
                  if SettingCount = 0 then
                  begin
                    Dec(FieldCount);
                    SetLength(CFGBits[ConfigBitCount - 1].FIELD, FieldCount);
                  end;
                end; //DCRFieldDef

            if DCRModeNode.ChildNodes.Item[j].NodeName = 'edc:AdjustPoint' then
            begin
              DCRFieldDef := DCRModeNode.ChildNodes.Item[j];
              BitOffset := BitOffset + Integer(HexToInt(GetPotentialNodeValue(DCRFieldDef.Attributes.GetNamedItem('edc:offset'), '0')));
            end;
          end; //for j
        end
        else
          AddToLog('can''t find edc:DCRMode');

        if FieldCount = 0 then
        begin
          Dec(ConfigBitCount);
          SetLength(CFGBits, ConfigBitCount);
        end;
      end; //for if
    end; //for i
  except
    on E: Exception do
    begin
      PluginLastError := 'LoadCFGBits exception: ' + E.Message;
      AddToLog(PluginLastError);
    end;
  end;
end;


procedure ReleaseCFGBits; cdecl; //clear memory   - should be called after finishing calling other CFGBits functions
var
  i, j: Integer;
begin
  try
    for i := 0 to Length(CFGBits) - 1 do
    begin
      for j := 0 to Length(CFGBits[i].FIELD) - 1 do
        SetLength(CFGBits[i].FIELD[j].SETTING, 0);

      SetLength(CFGBits[i].FIELD, 0);
    end;

    SetLength(CFGBits, 0);
  except
    on E: Exception do
      PluginLastError := 'Can''t unload CFG bits: ' + E.Message;
  end;
end;


function GetCFGBitCount: Integer; cdecl;
begin
  Result := Length(CFGBits);
end;


procedure AddErrorToLog_CFGBitIndex_OutOfBounds(ACFGBitIndex: Integer);
begin
  PluginLastError := 'Indexing list of cfg bit fields out of bounds. CFGBitIndex: ' + IntToStr(ACFGBitIndex) +
                     '  Length(CFGBits): ' + IntToStr(Length(CFGBits));

  AddToLog(PluginLastError);
end;


procedure AddErrorToLog_CFGBitFieldIndex_OutOfBounds(ACFGBitIndex, AFieldIndex: Integer);
begin
  PluginLastError := 'Indexing list of cfg bit fields out of bounds. FieldIndex: ' + IntToStr(AFieldIndex) +
                     '  Length(CFGBits): ' + IntToStr(Length(CFGBits[ACFGBitIndex].FIELD));

  AddToLog(PluginLastError);
end;


procedure AddErrorToLog_CFGBitFieldSettingIndex_OutOfBounds(ACFGBitIndex, AFieldIndex, ASettingIndex: Integer);
begin
  PluginLastError := 'Indexing list of cfg bit field settings out of bounds. FieldIndex: ' + IntToStr(AFieldIndex) +
                     '  Length(CFGBits): ' + IntToStr(Length(CFGBits[ACFGBitIndex].FIELD[AFieldIndex].SETTING));

  AddToLog(PluginLastError);
end;


function GetCFGBitFieldCount(ACFGBitIndex: Integer): Integer; cdecl;
begin
  PluginLastError := '';
  if (ACFGBitIndex < 0) or (ACFGBitIndex > Length(CFGBits) - 1) then
  begin
    Result := -1;
    AddErrorToLog_CFGBitIndex_OutOfBounds(ACFGBitIndex);
    Exit;
  end;

  Result := Length(CFGBits[ACFGBitIndex].FIELD);
end;


function GetCFGBitSettingCount(ACFGBitIndex, AFieldIndex: Integer): Integer; cdecl;
begin
  PluginLastError := '';
  if (ACFGBitIndex < 0) or (ACFGBitIndex > Length(CFGBits) - 1) then
  begin
    Result := -1;
    AddErrorToLog_CFGBitIndex_OutOfBounds(ACFGBitIndex);
    Exit;
  end;

  if (AFieldIndex < 0) or (AFieldIndex > Length(CFGBits[ACFGBitIndex].FIELD) - 1) then
  begin
    Result := -1;
    AddErrorToLog_CFGBitFieldIndex_OutOfBounds(ACFGBitIndex, AFieldIndex);
    Exit;
  end;

  Result := Length(CFGBits[ACFGBitIndex].FIELD[AFieldIndex].SETTING);
end;


//Returns all fields except the "FIELD" field, which is an array. Instead, it returns the length of "FIELD" field.
procedure GetCFGBitInfo(ACFGBitIndex: Integer; ACFGBitInfo: PSerializedCFGBitInfo); cdecl;
var
  TempItem: PCFGBit;
begin
  PluginLastError := '';
  if (ACFGBitIndex < 0) or (ACFGBitIndex > Length(CFGBits) - 1) then    //all these index validations will slow down the reading, but it's worth doing them
  begin
    AddErrorToLog_CFGBitIndex_OutOfBounds(ACFGBitIndex);

    ACFGBitInfo^.LengthOfSKEY := SetPointedContentFromString(PluginLastError, ACFGBitInfo^.SKEY, CMaxSharedStringLength);
    ACFGBitInfo^.LengthOfDEFVALUE := SetPointedContentFromString(PluginLastError, ACFGBitInfo^.SKEY, CMaxSharedStringLength);
    ACFGBitInfo^.WADDR := 0;
    ACFGBitInfo^.WUNUSED := 0;
    ACFGBitInfo^.FIELD_Len := 0;

    Exit;
  end;

  try
    TempItem := @CFGBits[ACFGBitIndex];   //this pointer is valid until an item is added to the CFGBits array, so do not call this function unil all data is read from *.PIC file

    ACFGBitInfo^.LengthOfSKEY := SetPointedContentFromString(TempItem^.SKEY, ACFGBitInfo^.SKEY, CMaxSharedStringLength);
    ACFGBitInfo^.LengthOfDEFVALUE := SetPointedContentFromString(TempItem^.DEFVALUE, ACFGBitInfo^.DEFVALUE, CMaxSharedStringLength);
    ACFGBitInfo^.WADDR := TempItem^.WADDR;
    ACFGBitInfo^.WUNUSED := TempItem^.WUNUSED;
    ACFGBitInfo^.FIELD_Len := Length(TempItem^.FIELD);
  except
    on E: Exception do
      PluginLastError := 'Can''t get CFGBitInfo: ' + E.Message;
  end;
end;


procedure GetCFGBitFieldInfo(ACFGBitIndex, AFieldIndex: Integer; ACFGBitFieldInfo: PSerializedFieldInfo); cdecl;
  procedure SetError;
  begin
    ACFGBitFieldInfo^.LengthOfSKEY := SetPointedContentFromString(PluginLastError, ACFGBitFieldInfo^.SKEY, CMaxSharedStringLength);
    ACFGBitFieldInfo^.LengthOfSDESC := SetPointedContentFromString(PluginLastError, ACFGBitFieldInfo^.SDESC, CMaxSharedStringLength);
    ACFGBitFieldInfo^.LengthOfSFLAGS := SetPointedContentFromString(PluginLastError, ACFGBitFieldInfo^.SFLAGS, CMaxSharedStringLength);
    ACFGBitFieldInfo^.WFUSEADDR := 0;
    ACFGBitFieldInfo^.WFUSEMASK := 0;
    ACFGBitFieldInfo^.SETTING_Len := 0;
  end;

var
  TempItem: PField;
begin
  PluginLastError := '';
  if (ACFGBitIndex < 0) or (ACFGBitIndex > Length(CFGBits) - 1) then
  begin
    AddErrorToLog_CFGBitIndex_OutOfBounds(ACFGBitIndex);
    SetError;
    Exit;
  end;

  if (AFieldIndex < 0) or (AFieldIndex > Length(CFGBits[ACFGBitIndex].FIELD) - 1) then
  begin
    AddErrorToLog_CFGBitFieldIndex_OutOfBounds(ACFGBitIndex, AFieldIndex);
    SetError;
    Exit;
  end;

  try
    TempItem := @CFGBits[ACFGBitIndex].FIELD[AFieldIndex];

    ACFGBitFieldInfo^.LengthOfSKEY := SetPointedContentFromString(TempItem^.SKEY, ACFGBitFieldInfo^.SKEY, CMaxSharedStringLength);
    ACFGBitFieldInfo^.LengthOfSDESC := SetPointedContentFromString(TempItem^.SDESC, ACFGBitFieldInfo^.SDESC, CMaxSharedStringLength);
    ACFGBitFieldInfo^.LengthOfSFLAGS := SetPointedContentFromString(TempItem^.SFLAGS, ACFGBitFieldInfo^.SFLAGS, CMaxSharedStringLength);
    ACFGBitFieldInfo^.WMASK := TempItem^.WMASK;
    ACFGBitFieldInfo^.WINIT := TempItem^.WINIT;
    ACFGBitFieldInfo^.WMIN := TempItem^.WMIN;

    ACFGBitFieldInfo^.WFUSEADDR := TempItem^.WFUSEADDR;
    ACFGBitFieldInfo^.WFUSEMASK := TempItem^.WFUSEMASK;
    ACFGBitFieldInfo^.SETTING_Len := Length(TempItem^.SETTING);
  except
    on E: Exception do
      PluginLastError := 'Can''t get CFGBitFieldInfo: ' + E.Message;
  end;
end;


procedure GetCFGBitSettingInfo(ACFGBitIndex, AFieldIndex, ASettingIndex: Integer; ACFGBitSettingInfo: PSerializedSettingInfo); cdecl;
  procedure SetError;
  begin
    ACFGBitSettingInfo^.LengthOfSDESC := SetPointedContentFromString(PluginLastError, ACFGBitSettingInfo^.SDESC, CMaxSharedStringLength);
    ACFGBitSettingInfo^.WREQ := 0;
    ACFGBitSettingInfo^.WVALUE := 0;
  end;

var
  TempItem: PSetting;
begin
  PluginLastError := '';
  if (ACFGBitIndex < 0) or (ACFGBitIndex > Length(CFGBits) - 1) then
  begin
    AddErrorToLog_CFGBitIndex_OutOfBounds(ACFGBitIndex);
    SetError;
    Exit;
  end;

  if (AFieldIndex < 0) or (AFieldIndex > Length(CFGBits[ACFGBitIndex].FIELD) - 1) then
  begin
    AddErrorToLog_CFGBitFieldIndex_OutOfBounds(ACFGBitIndex, AFieldIndex);
    SetError;
    Exit;
  end;

  if (ASettingIndex < 0) or (ASettingIndex > Length(CFGBits[ACFGBitIndex].FIELD[AFieldIndex].SETTING) - 1) then
  begin
    AddErrorToLog_CFGBitFieldSettingIndex_OutOfBounds(ACFGBitIndex, AFieldIndex, ASettingIndex);
    SetError;
    Exit;
  end;

  try
    TempItem := @CFGBits[ACFGBitIndex].FIELD[AFieldIndex].SETTING[ASettingIndex];

    ACFGBitSettingInfo^.LengthOfSDESC := SetPointedContentFromString(TempItem^.SDESC, ACFGBitSettingInfo^.SDESC, CMaxSharedStringLength);
    ACFGBitSettingInfo^.WVALUE := TempItem^.WVALUE;
    ACFGBitSettingInfo^.WREQ := TempItem^.WREQ;
  except
    on E: Exception do
      PluginLastError := 'Can''t get CFGBitSettingInfo: ' + E.Message;
  end;
end;

end.

