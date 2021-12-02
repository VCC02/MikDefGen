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

unit MikDefGenPluginLoader;

{$mode ObjFPC}{$H+}
{$ModeSwitch advancedrecords}{$H+}    //allows record with methods

interface

uses
  Classes, SysUtils, dynlibs;


type
  TBasePluginInfo = record
    PluginName: string;
    LibPath: string;
    Initialized: Boolean;
    LoadingError: string;

    PluginHandle: TLibHandle;

    function Loaded: Boolean;
    procedure SetErrorOnInitialized(ProcName: string; ProcAddress: Pointer);
  end;

  PBasePluginInfo = ^TBasePluginInfo;


procedure LoadPlugin(APluginInfo: PBasePluginInfo; APluginPath: string);
procedure UnloadPlugin(APluginInfo: PBasePluginInfo);
procedure RaiseExceptionOnUnassignedProc(AProc: Pointer; AProcName: string);
procedure SetProcedureAddr(var AProc: Pointer; AProcName: string; APluginInfo: PBasePluginInfo);


implementation


function TBasePluginInfo.Loaded: Boolean;
begin
  Result := PluginHandle <> System.NilHandle;
end;


procedure TBasePluginInfo.SetErrorOnInitialized(ProcName: string; ProcAddress: Pointer);
begin
  Initialized := Initialized and (ProcAddress <> nil);

  if not Initialized then
    LoadingError := LoadingError + {$IFDEF UNIX} #10 {$ELSE} #13#10 {$ENDIF} + ProcName + ' not initialized.';
end;


procedure LoadPlugin(APluginInfo: PBasePluginInfo; APluginPath: string);
begin
  APluginInfo^.LoadingError := '';
  APluginInfo^.LibPath := APluginPath;
  APluginInfo^.Initialized := False;

  if FileExists(APluginInfo^.LibPath) then
  begin
    //Windows will return the same handle for the same dll (from the same path).
    //If multiple instances are expected, the solution is to have the same copy of the dll at different paths (or filenames).
    APluginInfo^.PluginHandle := LoadLibrary(APluginInfo^.LibPath);

    if not APluginInfo^.Loaded then
    begin
      APluginInfo^.LoadingError := GetLoadErrorStr;
      Exit;
    end;

    APluginInfo^.Initialized := True;
  end
  else
  begin
    APluginInfo^.LoadingError := 'Plugin file not found.';
    APluginInfo^.PluginHandle := System.NilHandle;
  end;
end;


procedure UnloadPlugin(APluginInfo: PBasePluginInfo);
begin
  if APluginInfo^.Loaded then
  begin
    UnloadLibrary(APluginInfo^.PluginHandle);
    APluginInfo^.PluginHandle := System.NilHandle;
  end;
end;


procedure RaiseExceptionOnUnassignedProc(AProc: Pointer; AProcName: string);
begin
  if AProc = nil then
    raise Exception.Create(AProcName + ' is not assigned. Please use SetProcAddresses to assign it.');
end;


procedure SetProcedureAddr(var AProc: Pointer; AProcName: string; APluginInfo: PBasePluginInfo);
begin
  AProc := GetProcedureAddress(APluginInfo^.PluginHandle, AProcName);
  APluginInfo^.SetErrorOnInitialized(AProcName, AProc);
end;

end.

