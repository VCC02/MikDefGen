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

unit PluginInternals;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, MikDefGenConsts, PluginUtils;


function SetPointedContentFromString(ASrc: string; ADest: Pointer; AMaxLen: Integer = CMaxSharedStringLength): Integer;  //returns number of copied bytes
procedure SetPointedContentToString(ASrc: Pointer; var ADest: string);

function GetPluginName(APluginName: Pointer): Integer; cdecl;
function GetPluginVersion: Integer; cdecl;
function GetPluginLastError(ALastError: Pointer): Integer; cdecl;
procedure EnableLogTimestamps; cdecl;
procedure DisableLogTimestamps; cdecl;
procedure AddToLog(s: string);
function GetLogContent(ALogContent: Pointer; StartAtLine: Integer): Integer; cdecl;
procedure ClearLog; cdecl;

function GetArcBitSizeType: Byte; cdecl;
procedure SetArcBitSizeType(AArcBitSizeType: Byte); cdecl;


threadvar
  PluginLastError: string;
  LogContent: string;
  FPluginName: string;
  PluginArcBitSizeType: TArcBitSizeType;


implementation


threadvar
  LoggingWithTimeStamps: Boolean;


function SetPointedContentFromString(ASrc: string; ADest: Pointer; AMaxLen: Integer = CMaxSharedStringLength): Integer;
begin
  if Length(ASrc) > AMaxLen then
  begin
    ASrc := 'Can''t set the string over its allocated size. Please increase CMaxSharedStringLength to at least ' + IntToStr(Length(ASrc)) + ', or simply pass a bigger value.';
    PluginLastError := ASrc;
  end;

  Result := Length(ASrc);
  if Result > AMaxLen then
    Result := AMaxLen;

  if ASrc = '' then
    ASrc := '0';   //prevent copying from nil

  Move(ASrc[1], ADest^, Result + 1); //use + 1, to copy the null terminating character
end;


procedure SetPointedContentToString(ASrc: Pointer; var ADest: string);
begin
  if ASrc = nil then
  begin
    ADest := '';
    Exit;
  end;

  SetLength(ADest, strlen(ASrc));
  Move(ASrc^, ADest[1], Length(ADest));
end;


//this function assumes that the string is already allocated and is big enough to fit the plugin name
function GetPluginName(APluginName: Pointer): Integer; cdecl;
begin
  Result := SetPointedContentFromString(FPluginName, APluginName);
end;


function GetPluginVersion: Integer; cdecl;
begin
  Result := {$I PluginBuild.inc}
end;


//this function assumes that the string is already allocated and is big enough to fit the plugin name
function GetPluginLastError(ALastError: Pointer): Integer; cdecl;
begin
  Result := SetPointedContentFromString(PluginLastError, ALastError);
end;


procedure EnableLogTimestamps; cdecl;
begin
  LoggingWithTimeStamps := True;
end;


procedure DisableLogTimestamps; cdecl;
begin
  LoggingWithTimeStamps := False;
end;


procedure AddToLog(s: string);
begin
  if LoggingWithTimeStamps then
    s := DateTimeToStr(Now) + '  ' + s;

  LogContent := LogContent + s + LineEnding;
end;


function GetLogContent(ALogContent: Pointer; StartAtLine: Integer): Integer; cdecl;
var
  LogContentList: TStringList;
  TempLogContent: string;
  i: Integer;
begin
  TempLogContent := LogContent;

  if StartAtLine > 0 then
  begin
    LogContentList := TStringList.Create;
    try
      LogContentList.Text := LogContent;

      TempLogContent := '';
      for i := StartAtLine to LogContentList.Count - 1 do
        TempLogContent := TempLogContent + LogContentList.Strings[i] + LineEnding;
    finally
      LogContentList.Free;
    end;
  end;

  Result := SetPointedContentFromString(TempLogContent, ALogContent, CMaxSharedStringLengthForLog);
end;


procedure ClearLog; cdecl;
begin
  LogContent := '';
end;


function GetArcBitSizeType: Byte; cdecl;
begin
  Result := CArcBitShift[PluginArcBitSizeType];
end;


procedure SetArcBitSizeType(AArcBitSizeType: Byte); cdecl;
begin
  PluginArcBitSizeType := TArcBitSizeType(AArcBitSizeType);
end;


begin
  PluginArcBitSizeType := abs8bit;
  PluginLastError := '';
  LoggingWithTimeStamps := True;
  //LogContent := '';    //if the plugin is loaded multiple times, the logging is going to be reset, so better keep this commented

  AddToLog('Plugin loaded. App: ' + ParamStr(0));
  AddToLog('ProcessID: ' + IntToStr(GetProcessID));
end.

