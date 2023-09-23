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

unit TestCaseInPlugindsPIC;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  MikDefGenInPlugins, MikDefGenTestUtils;

type
  TInPluginsdsPIC = class(TTestCase)
  private
    function Get16bitTestDataFilePath: string;

  protected
    procedure SetUp; override;
    procedure TearDown; override;

  published
    procedure BeforeAll_EnabledRequired;  //this has to be the first "test" and should always stay enabled

    procedure TestFileLoading;
    procedure TestGettingSFRNames;
    procedure TestGettingSFRs;

    procedure TestGetDeviceName;
    procedure TestGetInstructionSet;
    procedure TestGetMemoryInfo;
    procedure TestGetListOfInterrupts;
    procedure TestGetListOfAlternateInterrupts;

    procedure AfterAll_EnabledRequired;  //this has to be the last "test" and should always stay enabled
  end;

implementation

uses
  PluginUtils, ExpectedTestDatadsPIC, InPluginsCommonPICTests;

var
  FListOfPlugins: TStringList;
  FPlugin: PInPlugin;


procedure TInPluginsdsPIC.SetUp;
begin
  if (TestName = 'BeforeAll_EnabledRequired') or
     (TestName = 'AfterAll_EnabledRequired') then
    Exit;

  FPlugin^.LoadInputFile(Get16bitTestDataFilePath);
end;


procedure TInPluginsdsPIC.TearDown;
begin
  if (TestName = 'BeforeAll_EnabledRequired') or
     (TestName = 'AfterAll_EnabledRequired') then
    Exit;

  FPlugin^.UnloadInputFile;
end;


function TInPluginsdsPIC.Get16bitTestDataFilePath: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + '..' + PathDelim + 'TestData' + PathDelim + 'PIC_16bit.xml';
end;


procedure TInPluginsdsPIC.BeforeAll_EnabledRequired;
begin
  FListOfPlugins := TStringList.Create;
  FListOfPlugins.Add(ExtractFilePath(ParamStr(0)) + '..' + PathDelim + '..' + PathDelim + '..' + PathDelim + 'MikDefGenBinaries' + PathDelim + 'bin' + PathDelim + 'InPlugins' + PathDelim + 'MikDefGenInPIC.dll');
  LoadInPlugins(FListOfPlugins);
  FPlugin := GetInPluginByIndex(0);

  FPlugin^.SetArcBitSizeType(abs16bit);
end;


procedure TInPluginsdsPIC.AfterAll_EnabledRequired;
begin
  FreeAndNil(FListOfPlugins);
  UnloadInPlugins;
end;


procedure TInPluginsdsPIC.TestFileLoading;
begin
  Expect(FPlugin^.GetPluginLastError).ToBe('');
end;


procedure TInPluginsdsPIC.TestGettingSFRNames;
begin
  CommonTestGettingSFRNames(FPlugin, @CExpectedHLSFRNames, Length(CExpectedHLSFRNames));
end;


procedure TInPluginsdsPIC.TestGettingSFRs;
begin
  CommonTestGettingSFRs(FPlugin, @CExpectedSFRNames, @CExpectedSizes, @CExpectedBitAvailabilities, @CExpectedAddresses, @CExpectedBitNames, @CExpectedRegExtensions, Length(CExpectedSFRNames));
end;


procedure TInPluginsdsPIC.TestGetDeviceName;
begin
  Expect(FPlugin^.GetDeviceName).ToBe(CExpectedDeviceName);
end;


procedure TInPluginsdsPIC.TestGetInstructionSet;
begin
  Expect(FPlugin^.GetInstructionSet).ToBe(CExpectedInstructionSet);
end;


procedure TInPluginsdsPIC.TestGetMemoryInfo;
begin
  Expect(FPlugin^.GetMemoryInfo).ToBe(CExpectedGetMemoryInfo);
end;


procedure TInPluginsdsPIC.TestGetListOfInterrupts;
begin
  Expect(FPlugin^.GetListOfInterrupts(False, True)).ToBe(ExpectedGetListOfInterrupts);
end;


procedure TInPluginsdsPIC.TestGetListOfAlternateInterrupts;
begin
  Expect(FPlugin^.GetListOfInterrupts(True, True)).ToBe(ExpectedGetListOfAlternateInterrupts);
end;


initialization

  RegisterTest(TInPluginsdsPIC);
end.

