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

unit MikDefGenModuleOutPlugins;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, MikDefGenPluginLoader, MikDefGenModuleOutPluginsAPI;


type
  PModOutPlugin = ^TModOutPlugin;
  PModOutPluginArr = array of PModOutPlugin;


procedure LoadModOutPlugins(APluginPaths: TStringList);
function GetModOutPluginByIndex(APluginIndex: Integer): PModOutPlugin;
procedure UnloadModOutPlugins;


implementation

uses
  dynlibs;

var
  ModuleOutputPlugins: PModOutPluginArr;


procedure SetProcAddresses(APlugin: PModOutPlugin);
var
  PluginInfoAddr: PBasePluginInfo;
begin
  PluginInfoAddr := @APlugin^.Info;

  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetPluginNameProc), 'GetPluginName', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetPluginVersionProc), 'GetPluginVersion', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetPluginLastErrorProc), 'GetPluginLastError', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetPluginOutputLanguageProc), 'GetPluginOutputLanguage', PluginInfoAddr);

  SetProcedureAddr(Pointer(APlugin^.LibProcs.InitFileProc), 'InitFile', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.DoneFileProc), 'DoneFile', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetFileContentProc), 'GetFileContent', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetArcBitSizeTypeProc), 'GetArcBitSizeType', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.SetArcBitSizeTypeProc), 'SetArcBitSizeType', PluginInfoAddr);

  SetProcedureAddr(Pointer(APlugin^.LibProcs.AddDeviceNameToFileProc), 'AddDeviceNameToFile', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.AddEmptyLineProc), 'AddEmptyLine', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.AddPlainLineProc), 'AddPlainLine', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.AddCommentLineProc), 'AddCommentLine', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.AddIndividualBitAccessConstantsProc), 'AddIndividualBitAccessConstants', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.AddLibConstProc), 'AddLibConst', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.AddWorkingSpaceRegistersProc), 'AddWorkingSpaceRegisters', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.AddVarHeaderProc), 'AddVarHeader', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.AddSFRProc), 'AddSFR', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.AddSFRBitsWithExtraNameProc), 'AddSFRBitsWithExtraName', PluginInfoAddr);
end;


procedure LoadModOutPlugins(APluginPaths: TStringList);
var
  i: Integer;
begin
  SetLength(ModuleOutputPlugins, APluginPaths.Count);

  for i := 0 to APluginPaths.Count - 1 do
  begin
    New(ModuleOutputPlugins[i]);

    LoadPlugin(@ModuleOutputPlugins[i]^.Info, APluginPaths.Strings[i]);
    if ModuleOutputPlugins[i]^.Info.Loaded then
      SetProcAddresses(ModuleOutputPlugins[i]);
  end;
end;


function GetModOutPluginByIndex(APluginIndex: Integer): PModOutPlugin;
begin
  if (APluginIndex < 0) or (APluginIndex > Length(ModuleOutputPlugins) - 1) then
    raise Exception.Create('Plugin index out of bounds when getting a plugin.');

  Result := ModuleOutputPlugins[APluginIndex];
end;


procedure UnloadModOutPlugins;
var
  i: Integer;
begin
  for i := 0 to Length(ModuleOutputPlugins) - 1 do
  begin
    try
      UnloadPlugin(@ModuleOutputPlugins[i]^.Info);
    finally
      Dispose(ModuleOutputPlugins[i]);
    end;
  end;

  SetLength(ModuleOutputPlugins, 0);
end;

end.

