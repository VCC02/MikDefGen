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

unit TestCaseInPluginPIC;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  MikDefGenInPlugins, MikDefGenTestUtils;

type
  TInPluginsPIC = class(TTestCase)
  private
    function Get8bitTestDataFilePath: string;
    function Get8bitTestDataFilePath2: string;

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
    procedure TestGetListOfInterruptsK42;

    procedure AfterAll_EnabledRequired;  //this has to be the last "test" and should always stay enabled
  end;

implementation

uses
  PluginUtils, ExpectedTestDataPIC, InPluginsCommonPICTests;

var
  FListOfPlugins: TStringList;
  FPlugin: PInPlugin;


procedure TInPluginsPIC.SetUp;
begin
  if TestName = 'TestGetListOfInterruptsK42' then
  begin
    FPlugin^.LoadInputFile(Get8bitTestDataFilePath2);
    Exit;
  end;

  if (TestName = 'BeforeAll_EnabledRequired') or
     (TestName = 'AfterAll_EnabledRequired') then
    Exit;

  FPlugin^.LoadInputFile(Get8bitTestDataFilePath);
end;


procedure TInPluginsPIC.TearDown;
begin
  if TestName = 'TestGetListOfInterruptsK42' then
  begin
    FPlugin^.UnloadInputFile;
    Exit;
  end;

  if (TestName = 'BeforeAll_EnabledRequired') or
     (TestName = 'AfterAll_EnabledRequired') then
    Exit;

  FPlugin^.UnloadInputFile;
end;


function TInPluginsPIC.Get8bitTestDataFilePath: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + '..' + PathDelim + 'TestData' + PathDelim + 'PIC_8bit.xml';
end;


function TInPluginsPIC.Get8bitTestDataFilePath2: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + '..' + PathDelim + 'TestData' + PathDelim + 'PIC_8bit2.xml';
end;


procedure TInPluginsPIC.BeforeAll_EnabledRequired;
begin
  FListOfPlugins := TStringList.Create;
  FListOfPlugins.Add(ExtractFilePath(ParamStr(0)) + '..' + PathDelim + '..' + PathDelim + '..' + PathDelim + 'MikDefGenBinaries' + PathDelim + 'bin' + PathDelim + 'InPlugins' + PathDelim + 'MikDefGenInPIC.dll');
  LoadInPlugins(FListOfPlugins);
  FPlugin := GetInPluginByIndex(0);

  FPlugin^.SetArcBitSizeType(abs8bit);
end;


procedure TInPluginsPIC.AfterAll_EnabledRequired;
begin
  FreeAndNil(FListOfPlugins);
  UnloadInPlugins;
end;


procedure TInPluginsPIC.TestFileLoading;
begin
  Expect(FPlugin^.GetPluginLastError).ToBe('');
end;


procedure TInPluginsPIC.TestGettingSFRNames;
begin
  CommonTestGettingSFRNames(FPlugin, @CExpectedHLSFRNames, Length(CExpectedHLSFRNames));
end;


procedure TInPluginsPIC.TestGettingSFRs;
begin
  CommonTestGettingSFRs(FPlugin, @CExpectedSFRNames, @CExpectedSizes, @CExpectedBitAvailabilities, @CExpectedAddresses, @CExpectedBitNames, @CExpectedRegExtensions, Length(CExpectedSFRNames));
end;


procedure TInPluginsPIC.TestGetDeviceName;
begin
  Expect(FPlugin^.GetDeviceName).ToBe(CExpectedDeviceName);
end;


procedure TInPluginsPIC.TestGetInstructionSet;
begin
  Expect(FPlugin^.GetInstructionSet).ToBe(CExpectedInstructionSet);
end;


procedure TInPluginsPIC.TestGetMemoryInfo;
begin
  Expect(FPlugin^.GetMemoryInfo).ToBe(CExpectedGetMemoryInfo);
end;


procedure TInPluginsPIC.TestGetListOfInterrupts;
begin
  Expect(FPlugin^.GetListOfInterrupts(False, False)).ToBe(ExpectedGetListOfInterrupts);
end;


procedure TInPluginsPIC.TestGetListOfAlternateInterrupts;
begin
  Expect(FPlugin^.GetListOfInterrupts(True, False)).ToBe(ExpectedGetListOfAlternateInterrupts);
end;


procedure TInPluginsPIC.TestGetListOfInterruptsK42;
begin
  Expect(FPlugin^.GetListOfInterrupts(False, False)).ToBe(ExpectedGetListOfInterrupts2);
end;


initialization

  RegisterTest(TInPluginsPIC);
end.

