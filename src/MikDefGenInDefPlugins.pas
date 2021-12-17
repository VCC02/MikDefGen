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

unit MikDefGenInDefPlugins;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, MikDefGenPluginLoader, MikDefGenInDefPluginsAPI;


type
  PInDefPlugin = ^TInDefPlugin;
  PInDefPluginArr = array of PInDefPlugin;


procedure LoadInDefPlugins(APluginPaths: TStringList);
function GetInDefPluginByIndex(APluginIndex: Integer): PInDefPlugin;
procedure UnloadInDefPlugins;


implementation

uses
  dynlibs;

var
  InputPlugins: PInDefPluginArr;


procedure SetProcAddresses(APlugin: PInDefPlugin);
var
  PluginInfoAddr: PBasePluginInfo;
begin
  PluginInfoAddr := @APlugin^.Info;

  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetPluginNameProc), 'GetPluginName', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetPluginVersionProc), 'GetPluginVersion', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetPluginLastErrorProc), 'GetPluginLastError', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetLogContentProc), 'GetLogContent', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.ClearLogProc), 'ClearLog', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.EnableLogTimestampsProc), 'EnableLogTimestamps', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.DisableLogTimestampsProc), 'DisableLogTimestamps', PluginInfoAddr);

  SetProcedureAddr(Pointer(APlugin^.LibProcs.LoadInputFileProc), 'LoadInputFile', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.UnloadInputFileProc), 'UnloadInputFile', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetArcBitSizeTypeProc), 'GetArcBitSizeType', PluginInfoAddr);

  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetDeviceNameProc), 'GetDeviceName', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetMemoryInfoProc), 'GetMemoryInfo', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetVoltagesProc), 'GetVoltages', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetMaxCallStackProc), 'GetMaxCallStack', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetBadRAMProc), 'GetBadRAM', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetAccessBankProc), 'GetAccessBank', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetListOfDPRsProc), 'GetListOfDPRs', PluginInfoAddr);

  SetProcedureAddr(Pointer(APlugin^.LibProcs.LoadCFGBitsProc), 'LoadCFGBits', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.ReleaseCFGBitsProc), 'ReleaseCFGBits', PluginInfoAddr);

  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetCFGBitCountProc), 'GetCFGBitCount', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetCFGBitFieldCountProc), 'GetCFGBitFieldCount', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetCFGBitSettingCountProc), 'GetCFGBitSettingCount', PluginInfoAddr);

  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetCFGBitInfoProc), 'GetCFGBitInfo', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetCFGBitFieldInfoProc), 'GetCFGBitFieldInfo', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetCFGBitSettingInfoProc), 'GetCFGBitSettingInfo', PluginInfoAddr);
end;


//These proc addresses are cleared in order to raise the "ExceptionOnUnassignedProc" exceptions,
// when calling the functions from a dangling pointer to plugin. This is useful for debugging.
//For sure, the dangling pointer may still point to the freed plugin instance, but the memory where these functions have been available,
//migh already contain something else. If the functions are still there, the exception is raised, which helps debugging the dangling pointer.
//If the memory is reused with somethin else, then an useles access violation is raised.
procedure ClearSomeProcAddresses(APlugin: PInDefPlugin);
begin
  APlugin^.LibProcs.GetDeviceNameProc := nil;
end;


procedure LoadInDefPlugins(APluginPaths: TStringList);
var
  i: Integer;
begin
  SetLength(InputPlugins, APluginPaths.Count);

  for i := 0 to APluginPaths.Count - 1 do
  begin
    New(InputPlugins[i]);

    LoadPlugin(@InputPlugins[i]^.Info, APluginPaths.Strings[i]);
    if InputPlugins[i]^.Info.Loaded then
      SetProcAddresses(InputPlugins[i]);
  end;
end;


function GetInDefPluginByIndex(APluginIndex: Integer): PInDefPlugin;
begin
  if (APluginIndex < 0) or (APluginIndex > Length(InputPlugins) - 1) then
    raise Exception.Create('Plugin index out of bounds when getting a plugin.');

  Result := InputPlugins[APluginIndex];
end;


procedure UnloadInDefPlugins;
var
  i: Integer;
begin
  for i := 0 to Length(InputPlugins) - 1 do
  begin
    try
      UnloadPlugin(@InputPlugins[i]^.Info);
      ClearSomeProcAddresses(InputPlugins[i]);
    finally
      Dispose(InputPlugins[i]);
    end;
  end;

  SetLength(InputPlugins, 0);
end;


end.

