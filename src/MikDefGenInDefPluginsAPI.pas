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

unit MikDefGenInDefPluginsAPI;

{$mode ObjFPC}{$H+}
{$ModeSwitch advancedrecords}{$H+}    //allows record with methods

interface

uses
  Classes, SysUtils, MikDefGenPluginLoader, PluginUtils,
  PICCFGTypes, PICSFRTypes;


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
    
  TIn_GetDeviceName_Proc = function(ADeviceName: Pointer): Integer; cdecl;
  TIn_GetMemoryInfo_Proc = function(AMemoryInfo: Pointer): Integer; cdecl;
  TIn_GetVoltages_Proc = function(AListOfVoltages: Pointer): Integer; cdecl;
  TIn_GetMaxCallStack_Proc = function: Integer; cdecl;
  TIn_GetBadRAM_Proc = function(ABadRAM: Pointer; AddUnmarkedEndpoints: LongBool): Integer; cdecl;
  TIn_GetAccessBank_Proc = function(AAccessBank: Pointer): Integer; cdecl;
  TIn_GetListOfDPRs_Proc = procedure(AList: PSerializedDPRs); cdecl;

  TIn_LoadCFGBits_Proc = procedure; cdecl;
  TIn_ReleaseCFGBits_Proc = procedure; cdecl;

  TIn_GetCFGBitCount_Proc = function: Integer; cdecl;
  TIn_GetCFGBitFieldCount_Proc = function(ACFGBitIndex: Integer): Integer; cdecl;
  TIn_GetCFGBitSettingCount_Proc = function(ACFGBitIndex, AFieldIndex: Integer): Integer; cdecl;

  TIn_GetCFGBitInfo_Proc = procedure(ACFGBitIndex: Integer; ACFGBitInfo: PSerializedCFGBitInfo); cdecl;
  TIn_GetCFGBitFieldInfo_Proc = procedure(ACFGBitIndex, AFieldIndex: Integer; ACFGBitFieldInfo: PSerializedFieldInfo); cdecl;
  TIn_GetCFGBitSettingInfo_Proc = procedure(ACFGBitIndex, AFieldIndex, ASettingIndex: Integer; ACFGBitSettingInfo: PSerializedSettingInfo); cdecl;
  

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
    
    GetDeviceNameProc: TIn_GetDeviceName_Proc;
    GetMemoryInfoProc: TIn_GetMemoryInfo_Proc;
    GetVoltagesProc: TIn_GetVoltages_Proc;
    GetMaxCallStackProc: TIn_GetMaxCallStack_Proc;
    GetBadRAMProc: TIn_GetBadRAM_Proc;
    GetAccessBankProc: TIn_GetAccessBank_Proc;
    GetListOfDPRsProc: TIn_GetListOfDPRs_Proc;

    LoadCFGBitsProc: TIn_LoadCFGBits_Proc;
    ReleaseCFGBitsProc: TIn_ReleaseCFGBits_Proc;

    GetCFGBitCountProc: TIn_GetCFGBitCount_Proc;
    GetCFGBitFieldCountProc: TIn_GetCFGBitFieldCount_Proc;
    GetCFGBitSettingCountProc: TIn_GetCFGBitSettingCount_Proc;

    GetCFGBitInfoProc: TIn_GetCFGBitInfo_Proc;
    GetCFGBitFieldInfoProc: TIn_GetCFGBitFieldInfo_Proc;
    GetCFGBitSettingInfoProc: TIn_GetCFGBitSettingInfo_Proc;
  end;


  TInDefPlugin = record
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

    function GetDeviceName: string;
    function GetMemoryInfo: string;
    function GetVoltages: string;
    function GetMaxCallStack: Integer;
    function GetBadRAM(AddUnmarkedEndpoints: Boolean): string;
    function GetAccessBank: string;
    procedure GetListOfDPRs(AListOfSFRNames, AListOfAddresses, AListOfRegExtensions, AListOfRegionID: TStringList);

    procedure LoadCFGBits;
    procedure ReleaseCFGBits;
    function GetCFGBitCount: Integer;
    function GetCFGBitFieldCount(ACFGBitIndex: Integer): Integer;
    function GetCFGBitSettingCount(ACFGBitIndex, AFieldIndex: Integer): Integer;

    procedure GetCFGBitInfo(ACFGBitIndex: Integer; var ACFGBitInfo: TCFGBitRetRec);
    procedure GetCFGBitFieldInfo(ACFGBitIndex, AFieldIndex: Integer; var ACFGBitFieldInfo: TFieldRetRec);
    procedure GetCFGBitSettingInfo(ACFGBitIndex, AFieldIndex, ASettingIndex: Integer; var ACFGBitSettingInfo: TSetting);
  end;


implementation

uses
  MikDefGenConsts;


function TInDefPlugin.GetPluginName: string;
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


function TInDefPlugin.GetPluginVersion: Integer;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetPluginVersionProc), 'GetPluginVersionProc');
  Result := LibProcs.GetPluginVersionProc();
end;


function TInDefPlugin.GetPluginLastError: string;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetPluginLastErrorProc), 'GetPluginLastErrorProc');

  SetLength(Result, CMaxSharedStringLength); //preallocate  - assume the plugin name won't be that long
  SetLength(Result, LibProcs.GetPluginLastErrorProc(@Result[1]));  //set content and reallocate
end;


function TInDefPlugin.GetLogContent(StartAtLine: Integer = 0): string;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetLogContentProc), 'GetLogContentProc');

  SetLength(Result, CMaxSharedStringLengthForLog); //preallocate  - assume the plugin content won't be that long
  SetLength(Result, LibProcs.GetLogContentProc(@Result[1], StartAtLine));  //set content and reallocate
end;


procedure TInDefPlugin.ClearLog;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.ClearLogProc), 'ClearLogProc');
  LibProcs.ClearLogProc();
end;


procedure TInDefPlugin.EnableLogTimestamps;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.EnableLogTimestampsProc), 'EnableLogTimestampsProc');
  LibProcs.EnableLogTimestampsProc();
end;


procedure TInDefPlugin.DisableLogTimestamps;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.DisableLogTimestampsProc), 'DisableLogTimestampsProc');
  LibProcs.DisableLogTimestampsProc();
end;


procedure TInDefPlugin.LoadInputFile(AFileName: string);
begin
  if not Info.Initialized then
    raise Exception.Create('Plugin not initialized on calling LoadInputFile.');

  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.LoadInputFileProc), 'LoadInputFileProc');
  LibProcs.LoadInputFileProc(@AFileName[1]);
end;


procedure TInDefPlugin.UnloadInputFile;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.UnloadInputFileProc), 'UnloadInputFileProc');
  LibProcs.UnloadInputFileProc();
end;


function TInDefPlugin.GetArcBitSizeType: TArcBitSizeType;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetArcBitSizeTypeProc), 'GetArcBitSizeTypeProc');
  Result := TArcBitSizeType(LibProcs.GetArcBitSizeTypeProc());
end;




function TInDefPlugin.GetDeviceName: string;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetDeviceNameProc), 'GetDeviceNameProc');

  SetLength(Result, CMaxSharedStringLength); //preallocate  - assume the content won't be that long
  SetLength(Result, LibProcs.GetDeviceNameProc(@Result[1]));  //set content and reallocate
end;


function TInDefPlugin.GetMemoryInfo: string;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetMemoryInfoProc), 'GetMemoryInfoProc');

  SetLength(Result, CMaxSharedStringLength); //preallocate  - assume the content won't be that long
  SetLength(Result, LibProcs.GetMemoryInfoProc(@Result[1]));  //set content and reallocate
end;


function TInDefPlugin.GetVoltages: string;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetVoltagesProc), 'GetVoltagesProc');

  SetLength(Result, CMaxSharedStringLength); //preallocate  - assume the content won't be that long
  SetLength(Result, LibProcs.GetVoltagesProc(@Result[1]));  //set content and reallocate
end;


function TInDefPlugin.GetMaxCallStack: Integer;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetMaxCallStackProc), 'GetMaxCallStackProc');
  Result := LibProcs.GetMaxCallStackProc();
end;


function TInDefPlugin.GetBadRAM(AddUnmarkedEndpoints: Boolean): string;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetBadRAMProc), 'GetBadRAMProc');

  SetLength(Result, CMaxSharedGeneratedFileContent); //preallocate  - assume the content won't be that long
  SetLength(Result, LibProcs.GetBadRAMProc(@Result[1], AddUnmarkedEndpoints));  //set content and reallocate
end;


function TInDefPlugin.GetAccessBank: string;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetAccessBankProc), 'GetAccessBank');

  SetLength(Result, CMaxSharedStringLength); //preallocate  - assume the content won't be that long
  SetLength(Result, LibProcs.GetAccessBankProc(@Result[1]));  //set content and reallocate
end;


procedure TInDefPlugin.GetListOfDPRs(AListOfSFRNames, AListOfAddresses, AListOfRegExtensions, AListOfRegionID: TStringList);
var
  SFRNames, Addresses, RegExtensions, RegionIDs: string;
  SerializedDPRs: TSerializedDPRs;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetListOfDPRsProc), 'GetListOfDPRsProc');

  SetLength(SFRNames, CMaxSharedStringLengthForSFRs); //preallocate  - assume the content won't be that long
  SetLength(Addresses, CMaxSharedStringLengthForSFRs); //preallocate  - assume the content won't be that long
  SetLength(RegExtensions, CMaxSharedStringLengthForSFRs); //preallocate  - assume the content won't be that long
  SetLength(RegionIDs, CMaxSharedStringLengthForSFRs); //preallocate  - assume the content won't be that long

  SerializedDPRs.ListOfSFRNames := @SFRNames[1];
  SerializedDPRs.ListOfAddresses := @Addresses[1];
  SerializedDPRs.ListOfRegExtensions := @RegExtensions[1];
  SerializedDPRs.ListOfRegionIDs := @RegionIDs[1];

  LibProcs.GetListOfDPRsProc(@SerializedDPRs);  //set content
                                                    //and reallocate
  SetLength(SFRNames, SerializedDPRs.LengthOfSFRNames);
  SetLength(Addresses, SerializedDPRs.LengthOfAddresses);
  SetLength(RegExtensions, SerializedDPRs.LengthOfRegExtensions);
  SetLength(RegionIDs, SerializedDPRs.LengthOfRegionIDs);

  AListOfSFRNames.Text := SFRNames;
  AListOfAddresses.Text := Addresses;
  AListOfRegExtensions.Text := RegExtensions;
  AListOfRegionID.Text := RegionIDs;
end;


procedure TInDefPlugin.LoadCFGBits;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.LoadCFGBitsProc), 'LoadCFGBitsProc');
  LibProcs.LoadCFGBitsProc();
end;


procedure TInDefPlugin.ReleaseCFGBits;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.ReleaseCFGBitsProc), 'ReleaseCFGBitsProc');
  LibProcs.ReleaseCFGBitsProc();
end;


function TInDefPlugin.GetCFGBitCount: Integer;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetCFGBitCountProc), 'GetCFGBitCountProc');
  Result := LibProcs.GetCFGBitCountProc();
end;


function TInDefPlugin.GetCFGBitFieldCount(ACFGBitIndex: Integer): Integer;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetCFGBitFieldCountProc), 'GetCFGBitFieldCountProc');
  Result := LibProcs.GetCFGBitFieldCountProc(ACFGBitIndex);
end;


function TInDefPlugin.GetCFGBitSettingCount(ACFGBitIndex, AFieldIndex: Integer): Integer;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetCFGBitSettingCountProc), 'GetCFGBitSettingCountProc');
  Result := LibProcs.GetCFGBitSettingCountProc(ACFGBitIndex, AFieldIndex);
end;


procedure TInDefPlugin.GetCFGBitInfo(ACFGBitIndex: Integer; var ACFGBitInfo: TCFGBitRetRec);
var
  CFGBitInfo: TSerializedCFGBitInfo;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetCFGBitInfoProc), 'GetCFGBitInfoProc');

  SetLength(ACFGBitInfo.SKEY, CMaxSharedStringLength); //preallocate  - assume the content won't be that long
  CFGBitInfo.SKEY := @ACFGBitInfo.SKEY[1];
  SetLength(ACFGBitInfo.DEFVALUE, CMaxSharedStringLength); //preallocate  - assume the content won't be that long
  CFGBitInfo.DEFVALUE := @ACFGBitInfo.DEFVALUE[1];

  LibProcs.GetCFGBitInfoProc(ACFGBitIndex, @CFGBitInfo);
  SetLength(ACFGBitInfo.SKEY, CFGBitInfo.LengthOfSKEY);
  SetLength(ACFGBitInfo.DEFVALUE, CFGBitInfo.LengthOfDEFVALUE);

  ACFGBitInfo.WADDR := CFGBitInfo.WADDR;
  ACFGBitInfo.WUNUSED := CFGBitInfo.WUNUSED;
  ACFGBitInfo.FIELD_Len := CFGBitInfo.FIELD_Len;
end;


procedure TInDefPlugin.GetCFGBitFieldInfo(ACFGBitIndex, AFieldIndex: Integer; var ACFGBitFieldInfo: TFieldRetRec);
var
  CFGBitFieldInfo: TSerializedFieldInfo;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetCFGBitFieldInfoProc), 'GetCFGBitFieldInfoProc');

  SetLength(ACFGBitFieldInfo.SKEY, CMaxSharedStringLength); //preallocate  - assume the content won't be that long
  SetLength(ACFGBitFieldInfo.SDESC, CMaxSharedStringLength); //preallocate  - assume the content won't be that long
  SetLength(ACFGBitFieldInfo.SFLAGS, CMaxSharedStringLength); //preallocate  - assume the content won't be that long
  CFGBitFieldInfo.SKEY := @ACFGBitFieldInfo.SKEY[1];
  CFGBitFieldInfo.SDESC := @ACFGBitFieldInfo.SDESC[1];
  CFGBitFieldInfo.SFLAGS := @ACFGBitFieldInfo.SFLAGS[1];

  LibProcs.GetCFGBitFieldInfoProc(ACFGBitIndex, AFieldIndex, @CFGBitFieldInfo);

  SetLength(ACFGBitFieldInfo.SKEY, CFGBitFieldInfo.LengthOfSKEY);
  SetLength(ACFGBitFieldInfo.SDESC, CFGBitFieldInfo.LengthOfSDESC);
  SetLength(ACFGBitFieldInfo.SFLAGS, CFGBitFieldInfo.LengthOfSFLAGS);

  ACFGBitFieldInfo.WMASK := CFGBitFieldInfo.WMASK;
  ACFGBitFieldInfo.WINIT := CFGBitFieldInfo.WINIT;
  ACFGBitFieldInfo.WMIN := CFGBitFieldInfo.WMIN;
  ACFGBitFieldInfo.WFUSEADDR := CFGBitFieldInfo.WFUSEADDR;
  ACFGBitFieldInfo.WFUSEMASK := CFGBitFieldInfo.WFUSEMASK;
  ACFGBitFieldInfo.SETTING_Len := CFGBitFieldInfo.SETTING_Len;
end;


procedure TInDefPlugin.GetCFGBitSettingInfo(ACFGBitIndex, AFieldIndex, ASettingIndex: Integer; var ACFGBitSettingInfo: TSetting);
var
  CFGBitSettingInfo: TSerializedSettingInfo;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetCFGBitSettingInfoProc), 'GetCFGBitSettingInfoProc');

  SetLength(ACFGBitSettingInfo.SDESC, CMaxSharedStringLength); //preallocate  - assume the content won't be that long
  CFGBitSettingInfo.SDESC := @ACFGBitSettingInfo.SDESC[1];

  LibProcs.GetCFGBitSettingInfoProc(ACFGBitIndex, AFieldIndex, ASettingIndex, @CFGBitSettingInfo);
  SetLength(ACFGBitSettingInfo.SDESC, CFGBitSettingInfo.LengthOfSDESC);

  ACFGBitSettingInfo.WREQ := CFGBitSettingInfo.WREQ;
  ACFGBitSettingInfo.WVALUE := CFGBitSettingInfo.WVALUE;
end;


end.





