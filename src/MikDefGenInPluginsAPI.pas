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

unit MikDefGenInPluginsAPI;

{$mode ObjFPC}{$H+}
{$ModeSwitch advancedrecords}{$H+}    //allows record with methods

interface

uses
  Classes, SysUtils, MikDefGenPluginLoader, PluginUtils, PICSFRTypes;


type
  TIn_GetPluginName_Proc = function(APluginName: Pointer): Integer; cdecl;
  TIn_GetPluginVersion_Proc = function: Integer; cdecl;
  TIn_GetPluginLastError_Proc = function(ALastError: Pointer): Integer; cdecl;
  TIn_GetLogContent_Proc = function(ALogContent: Pointer; StartAtLine: Integer): Integer; cdecl;
  TIn_ClearLog_Proc = procedure; cdecl;
  TIn_EnableLogTimestamps_Proc = procedure; cdecl;
  TIn_DisableLogTimestamps_Proc = procedure; cdecl;

  TIn_LoadInputFile_Proc = procedure(AFileName: Pointer); cdecl;
  TIn_UnloadInputFile_Proc = procedure; cdecl;
  TIn_GetArcBitSizeType_Proc = function: Byte; cdecl;
  TIn_SetArcBitSizeType_Proc = procedure(AArcBitSizeType: Byte); cdecl;

  TIn_GetListOfSFRNames_Proc = function(AListOfNames: Pointer): Integer; cdecl;
  TIn_GetListOfSFRs_Proc = procedure(AList: PSerializedSFRs); cdecl;

  TIn_GetDeviceName_Proc = function(ADeviceName: Pointer): Integer; cdecl;
  TIn_GetInstructionSet_Proc = function(AInstructionSet: Pointer): Integer; cdecl;
  TIn_GetMemoryInfo_Proc = function(AMemoryInfo: Pointer): Integer; cdecl;
  TIn_GetListOfInterrupts_Proc = function(AInteruptsList: Pointer; GetAlternateVT, AConvertToUpperCase: LongBool): Integer; cdecl;


  TInLibProcs = record
    GetPluginNameProc: TIn_GetPluginName_Proc;
    GetPluginVersionProc: TIn_GetPluginVersion_Proc;
    GetPluginLastErrorProc: TIn_GetPluginLastError_Proc;
    GetLogContentProc: TIn_GetLogContent_Proc;
    ClearLogProc: TIn_ClearLog_Proc;
    EnableLogTimestampsProc: TIn_EnableLogTimestamps_Proc;
    DisableLogTimestampsProc: TIn_DisableLogTimestamps_Proc;

    LoadInputFileProc: TIn_LoadInputFile_Proc;
    UnloadInputFileProc: TIn_UnloadInputFile_Proc;
    GetArcBitSizeTypeProc: TIn_GetArcBitSizeType_Proc;
    SetArcBitSizeTypeProc: TIn_SetArcBitSizeType_Proc;

    GetListOfSFRNamesProc: TIn_GetListOfSFRNames_Proc;
    GetListOfSFRsProc: TIn_GetListOfSFRs_Proc;

    GetDeviceNameProc: TIn_GetDeviceName_Proc;
    GetInstructionSetProc: TIn_GetInstructionSet_Proc;
    GetMemoryInfoProc: TIn_GetMemoryInfo_Proc;
    GetListOfInterruptsProc: TIn_GetListOfInterrupts_Proc;
  end;


  TInPlugin = record
    Info: TBasePluginInfo;
    LibProcs: TInLibProcs;

    function GetPluginName: string;
    function GetPluginVersion: Integer;
    function GetPluginLastError: string;
    function GetLogContent(StartAtLine: Integer = 0): string;
    procedure ClearLog;
    procedure EnableLogTimestamps;
    procedure DisableLogTimestamps;

    procedure LoadInputFile(AFileName: string);
    procedure UnloadInputFile;
    function GetArcBitSizeType: TArcBitSizeType;
    procedure SetArcBitSizeType(AArcBitSizeType: TArcBitSizeType);

    procedure GetListOfSFRNames(AListOfSFRNames: TStringList);
    procedure GetListOfSFRs(AListOfSFRNames, AListOfSizes, AListOfBitAvailabilities, AListOfAddresses, AListOfBitNames, AListOfRegExtensions: TStringList);

    function GetDeviceName: string;
    function GetInstructionSet: string;
    function GetMemoryInfo: string;
    function GetListOfInterrupts(GetAlternateVT, AConvertToUpperCase: LongBool): string;
  end;


implementation

uses
  MikDefGenConsts;


function TInPlugin.GetPluginName: string;
begin
  if not Info.Initialized then
  begin
    Result := 'Plugin not initialized.';
    Exit;
  end;

  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetPluginNameProc), 'GetPluginNameProc');

  SetLength(Result, CMaxSharedStringLength); //preallocate  - assume the plugin name won't be that long
  SetLength(Result, LibProcs.GetPluginNameProc(@Result[1]));  //set content and reallocate
end;


function TInPlugin.GetPluginVersion: Integer;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetPluginVersionProc), 'GetPluginVersionProc');
  Result := LibProcs.GetPluginVersionProc();
end;


function TInPlugin.GetPluginLastError: string;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetPluginLastErrorProc), 'GetPluginLastErrorProc');

  SetLength(Result, CMaxSharedStringLength); //preallocate  - assume the plugin name won't be that long
  SetLength(Result, LibProcs.GetPluginLastErrorProc(@Result[1]));  //set content and reallocate
end;


function TInPlugin.GetLogContent(StartAtLine: Integer = 0): string;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetLogContentProc), 'GetLogContentProc');

  SetLength(Result, CMaxSharedStringLengthForLog); //preallocate  - assume the plugin content won't be that long
  SetLength(Result, LibProcs.GetLogContentProc(@Result[1], StartAtLine));  //set content and reallocate
end;


procedure TInPlugin.ClearLog;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.ClearLogProc), 'ClearLogProc');
  LibProcs.ClearLogProc();
end;


procedure TInPlugin.EnableLogTimestamps;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.EnableLogTimestampsProc), 'EnableLogTimestampsProc');
  LibProcs.EnableLogTimestampsProc();
end;


procedure TInPlugin.DisableLogTimestamps;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.DisableLogTimestampsProc), 'DisableLogTimestampsProc');
  LibProcs.DisableLogTimestampsProc();
end;


procedure TInPlugin.LoadInputFile(AFileName: string);
begin
  if not Info.Initialized then
    raise Exception.Create('Plugin not initialized on calling LoadInputFile.');

  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.LoadInputFileProc), 'LoadInputFileProc');
  LibProcs.LoadInputFileProc(@AFileName[1]);
end;


procedure TInPlugin.UnloadInputFile;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.UnloadInputFileProc), 'UnloadInputFileProc');
  LibProcs.UnloadInputFileProc();
end;


function TInPlugin.GetArcBitSizeType: TArcBitSizeType;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetArcBitSizeTypeProc), 'GetArcBitSizeTypeProc');
  Result := TArcBitSizeType(LibProcs.GetArcBitSizeTypeProc());
end;


procedure TInPlugin.SetArcBitSizeType(AArcBitSizeType: TArcBitSizeType);
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.SetArcBitSizeTypeProc), 'SetArcBitSizeTypeProc');
  LibProcs.SetArcBitSizeTypeProc(CArcBitShift[AArcBitSizeType]);
end;


procedure TInPlugin.GetListOfSFRNames(AListOfSFRNames: TStringList);
var
  ListStr: string;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetListOfSFRNamesProc), 'GetListOfSFRNamesProc');

  SetLength(ListStr, CMaxSharedStringLengthForSFRs); //preallocate  - assume the content won't be that long
  SetLength(ListStr, LibProcs.GetListOfSFRNamesProc(@ListStr[1]));  //set content and reallocate
  AListOfSFRNames.Text := ListStr;
end;


procedure TInPlugin.GetListOfSFRs(AListOfSFRNames, AListOfSizes, AListOfBitAvailabilities, AListOfAddresses, AListOfBitNames, AListOfRegExtensions: TStringList);
var
  SFRNames, Sizes, BitAvailabilities, Addresses, BitNames, RegExtensions: string;
  SerializedSFRs: TSerializedSFRs;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetListOfSFRsProc), 'GetListOfSFRsProc');

  SetLength(SFRNames, CMaxSharedStringLengthForSFRs); //preallocate  - assume the content won't be that long
  SetLength(Sizes, CMaxSharedStringLengthForSFRs); //preallocate  - assume the content won't be that long
  SetLength(BitAvailabilities, CMaxSharedStringLengthForSFRs); //preallocate  - assume the content won't be that long
  SetLength(Addresses, CMaxSharedStringLengthForSFRs); //preallocate  - assume the content won't be that long
  SetLength(BitNames, CMaxSharedStringLengthForSFRs); //preallocate  - assume the content won't be that long
  SetLength(RegExtensions, CMaxSharedStringLengthForSFRs); //preallocate  - assume the content won't be that long

  SerializedSFRs.ListOfSFRNames := @SFRNames[1];
  SerializedSFRs.ListOfSizes := @Sizes[1];
  SerializedSFRs.ListOfBitAvailabilities := @BitAvailabilities[1];
  SerializedSFRs.ListOfAddresses := @Addresses[1];
  SerializedSFRs.ListOfBitNames := @BitNames[1];
  SerializedSFRs.ListOfRegExtensions := @RegExtensions[1];

  LibProcs.GetListOfSFRsProc(@SerializedSFRs);  //set content
                                                    //and reallocate
  SetLength(SFRNames, SerializedSFRs.LengthOfSFRNames);
  SetLength(Sizes, SerializedSFRs.LengthOfSizes);
  SetLength(BitAvailabilities, SerializedSFRs.LengthOfBitAvailabilities);
  SetLength(Addresses, SerializedSFRs.LengthOfAddresses);
  SetLength(BitNames, SerializedSFRs.LengthOfBitNames);
  SetLength(RegExtensions, SerializedSFRs.LengthOfRegExtensions);

  AListOfSFRNames.Text := SFRNames;
  AListOfSizes.Text := Sizes;
  AListOfBitAvailabilities.Text := BitAvailabilities;
  AListOfAddresses.Text := Addresses;
  AListOfBitNames.Text := BitNames;
  AListOfRegExtensions.Text := RegExtensions;
end;


function TInPlugin.GetDeviceName: string;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetDeviceNameProc), 'GetDeviceNameProc');

  SetLength(Result, CMaxSharedStringLength); //preallocate  - assume the content won't be that long
  SetLength(Result, LibProcs.GetDeviceNameProc(@Result[1]));  //set content and reallocate
end;


function TInPlugin.GetInstructionSet: string;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetInstructionSetProc), 'GetInstructionSetProc');

  SetLength(Result, CMaxSharedStringLength); //preallocate  - assume the content won't be that long
  SetLength(Result, LibProcs.GetInstructionSetProc(@Result[1]));  //set content and reallocate
end;


function TInPlugin.GetMemoryInfo: string;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetMemoryInfoProc), 'GetMemoryInfoProc');

  SetLength(Result, CMaxSharedStringLength); //preallocate  - assume the content won't be that long
  SetLength(Result, LibProcs.GetMemoryInfoProc(@Result[1]));  //set content and reallocate
end;


function TInPlugin.GetListOfInterrupts(GetAlternateVT, AConvertToUpperCase: LongBool): string;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetListOfInterruptsProc), 'GetListOfInterruptsProc');

  SetLength(Result, CMaxSharedStringLength); //preallocate  - assume the content won't be that long
  SetLength(Result, LibProcs.GetListOfInterruptsProc(@Result[1], GetAlternateVT, AConvertToUpperCase));  //set content and reallocate
end;

end.
