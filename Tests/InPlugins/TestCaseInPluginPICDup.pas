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

unit TestCaseInPluginPICDup;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  MikDefGenInPlugins, MikDefGenTestUtils;

type
  TInPluginsPICDup = class(TTestCase)
  private
    function Get8bitTestDataFilePath: string;

  protected
    procedure SetUp; override;
    procedure TearDown; override;

  published
    procedure BeforeAll_EnabledRequired;  //this has to be the first "test" and should always stay enabled

    procedure TestFileLoading;
    procedure TestGettingSFRNames;
    procedure TestGettingSFRs;

    procedure AfterAll_EnabledRequired;  //this has to be the last "test" and should always stay enabled
  end;

implementation

uses
  PluginUtils, ExpectedTestDataPICDup, InPluginsCommonPICTests;

var
  FListOfPlugins: TStringList;
  FPlugin: PInPlugin;


procedure TInPluginsPICDup.SetUp;
begin
  if (TestName = 'BeforeAll_EnabledRequired') or
     (TestName = 'AfterAll_EnabledRequired') then
    Exit;

  FPlugin^.LoadInputFile(Get8bitTestDataFilePath);
end;


procedure TInPluginsPICDup.TearDown;
begin
  if (TestName = 'BeforeAll_EnabledRequired') or
     (TestName = 'AfterAll_EnabledRequired') then
    Exit;

  FPlugin^.UnloadInputFile;
end;


function TInPluginsPICDup.Get8bitTestDataFilePath: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + '..' + PathDelim + 'TestData' + PathDelim + 'PIC_8bit3.xml';
end;


procedure TInPluginsPICDup.BeforeAll_EnabledRequired;
begin
  FListOfPlugins := TStringList.Create;
  FListOfPlugins.Add(ExtractFilePath(ParamStr(0)) + '..' + PathDelim + '..' + PathDelim + '..' + PathDelim + 'MikDefGenBinaries' + PathDelim + 'bin' + PathDelim + 'InPlugins' + PathDelim + 'MikDefGenInPIC.dll');
  LoadInPlugins(FListOfPlugins);
  FPlugin := GetInPluginByIndex(0);

  FPlugin^.SetArcBitSizeType(abs8bit);
end;


procedure TInPluginsPICDup.AfterAll_EnabledRequired;
begin
  FreeAndNil(FListOfPlugins);
  UnloadInPlugins;
end;


procedure TInPluginsPICDup.TestFileLoading;
begin
  Expect(FPlugin^.GetPluginLastError).ToBe('');
end;


procedure TInPluginsPICDup.TestGettingSFRNames;
begin
  CommonTestGettingSFRNames(FPlugin, @CExpectedHLSFRNames, Length(CExpectedHLSFRNames));
end;


procedure TInPluginsPICDup.TestGettingSFRs;
begin
  CommonTestGettingSFRs(FPlugin, @CExpectedSFRNames, @CExpectedSizes, @CExpectedBitAvailabilities, @CExpectedAddresses, @CExpectedBitNames, @CExpectedRegExtensions, Length(CExpectedSFRNames));
end;


initialization

  RegisterTest(TInPluginsPICDup);
end.

