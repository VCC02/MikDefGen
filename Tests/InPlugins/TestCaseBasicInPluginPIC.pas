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

unit TestCaseBasicInPluginPIC;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  MikDefGenInPlugins, MikDefGenTestUtils;

type

  TBasicInPluginsPIC = class(TTestCase)
  published
    procedure BeforeAll_EnabledRequired;  //this has to be the first "test" and should always stay enabled

    procedure TestGetPluginName;
    procedure TestGetPluginVersion;
    procedure TestGetLogContent;
    procedure TestClearLog;

    procedure TestGetArcBitSizeType;
    procedure TestSetArcBitSizeType;

    procedure AfterAll_EnabledRequired;  //this has to be the last "test" and should always stay enabled
  end;

implementation

uses
  PluginUtils;

var
  FListOfPlugins: TStringList;
  FPlugin: PInPlugin;


procedure TBasicInPluginsPIC.BeforeAll_EnabledRequired;
var
  CPluginPath: string;
begin
  FListOfPlugins := TStringList.Create;
  CPluginPath := ExtractFilePath(ParamStr(0)) + '..' + PathDelim + '..' + PathDelim + '..' + PathDelim + 'MikDefGenBinaries' + PathDelim + 'bin' + PathDelim + 'InPlugins' + PathDelim + 'MikDefGenInPIC.dll';

  FListOfPlugins.Add(CPluginPath);
  LoadInPlugins(FListOfPlugins);

  FPlugin := GetInPluginByIndex(0);

  Expect(FPlugin^.Info.LoadingError).ToBe('');
  Expect(FPlugin^.GetPluginLastError).ToBe('');
end;


procedure TBasicInPluginsPIC.AfterAll_EnabledRequired;
begin
  FreeAndNil(FListOfPlugins);
  UnloadInPlugins;
end;


procedure TBasicInPluginsPIC.TestGetPluginName;
begin
  Expect(FPlugin^.GetPluginName).ToBe('MikDefGenInPIC');
end;


procedure TBasicInPluginsPIC.TestGetPluginVersion;
var
  Version: Integer;
begin
  Version := FPlugin^.GetPluginVersion;
  Expect(Version).ToBeGreaterThan(0);
  Expect(Version).ToBeLessThan(1500);
end;


procedure TBasicInPluginsPIC.TestGetLogContent;
var
  Log: string;
begin
  Log := FPlugin^.GetLogContent;
  Expect(Log).ToContain('Plugin loaded. App: ' + ParamStr(0) + LineEnding);
  Expect(Log).ToContain('ProcessID: ' + IntToStr(GetProcessID) + LineEnding);
end;


procedure TBasicInPluginsPIC.TestClearLog;
var
  Log: string;
begin
  Log := FPlugin^.GetLogContent;
  Expect(Length(Log)).ToBeGreaterThan(0, 'required for clearing');

  FPlugin^.ClearLog;
  Log := FPlugin^.GetLogContent;
  Expect(Log).ToBe('');
end;


procedure TBasicInPluginsPIC.TestGetArcBitSizeType;
begin
  Expect(Ord(FPlugin^.GetArcBitSizeType)).ToBe(CArcBitShift[abs8bit]);
end;


procedure TBasicInPluginsPIC.TestSetArcBitSizeType;
begin
  Expect(FPlugin^.GetArcBitSizeType).ToBe(abs8bit, 'testing inst1 for 8 bit');

  FPlugin^.SetArcBitSizeType(abs16bit);
  Expect(FPlugin^.GetArcBitSizeType).ToBe(abs16bit, 'testing inst1 for 16 bit');

  FPlugin^.SetArcBitSizeType(abs32bit);
  Expect(FPlugin^.GetArcBitSizeType).ToBe(abs32bit, 'testing inst1 for 32 bit');
end;



initialization

  RegisterTest(TBasicInPluginsPIC);
end.

