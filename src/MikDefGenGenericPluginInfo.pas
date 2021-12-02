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

unit MikDefGenGenericPluginInfo;

//This unit is a reimplementation of plugin info API from MikDefGenInPluginsAPI or MikDefGenModuleOutPlugins.
//All plugins (either used for data input or data output) should export at least "GetPluginName" and "GetPluginVersion" functions.

{$mode ObjFPC}{$H+}
{$ModeSwitch advancedrecords}{$H+}    //allows record with methods

interface

uses
  Classes, SysUtils;

type
  TGenericPluginInformation = record
    PluginName: string;
    PluginVersion: Integer;
  end;

function GetGenericPluginInformation(APluginPath: string): TGenericPluginInformation;


implementation


uses
  MikDefGenConsts, MikDefGenPluginLoader, dynlibs;


type
  TGeneric_GetPluginName_Proc = function(APluginName: Pointer): Integer; cdecl;
  TGeneric_GetPluginVersion_Proc = function: Integer; cdecl;

  TGenericLibProcs = record
    GetPluginNameProc: TGeneric_GetPluginName_Proc;
    GetPluginVersionProc: TGeneric_GetPluginVersion_Proc;
  end;

  TGenericPlugin = record
    Info: TBasePluginInfo;
    LibProcs: TGenericLibProcs;

    function GetPluginName: string;
    function GetPluginVersion: Integer;
  end;

  PGenericPlugin = ^TGenericPlugin;


function TGenericPlugin.GetPluginName: string;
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


function TGenericPlugin.GetPluginVersion: Integer;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetPluginVersionProc), 'GetPluginVersionProc');
  Result := LibProcs.GetPluginVersionProc();
end;


procedure SetProcAddresses(APlugin: PGenericPlugin);
var
  PluginInfoAddr: PBasePluginInfo;
begin
  PluginInfoAddr := @APlugin^.Info;

  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetPluginNameProc), 'GetPluginName', PluginInfoAddr);
  SetProcedureAddr(Pointer(APlugin^.LibProcs.GetPluginVersionProc), 'GetPluginVersion', PluginInfoAddr);
end;


function GetGenericPluginInformation(APluginPath: string): TGenericPluginInformation;
var
  Plugin: PGenericPlugin;
  Err: string;
begin
  try
    New(Plugin);
    try
      LoadPlugin(@Plugin^.Info, APluginPath);
      if Plugin^.Info.Loaded then
      begin
        try
          SetProcAddresses(Plugin);
          Result.PluginName := Plugin^.GetPluginName;
          Result.PluginVersion := Plugin^.GetPluginVersion;
          Err := Plugin^.Info.LoadingError;
        finally
          UnloadPlugin(@Plugin^.Info);
        end;
      end
      else
        Result.PluginName := Plugin^.Info.LoadingError;
    finally
      Dispose(Plugin);
    end;
  except
    Result.PluginName := Err;
  end;
end;

end.

