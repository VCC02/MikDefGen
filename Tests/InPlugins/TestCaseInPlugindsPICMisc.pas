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

unit TestCaseInPlugindsPICMisc;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  MikDefGenInPlugins, MikDefGenTestUtils;

type
  TInPluginsdsPICMisc = class(TTestCase)
  private
    function Get16bitTestDataFileBasePath: string;
    function Get16bitTestDataFilePath2: string;
    function Get16bitTestDataFilePath3: string;
    function Get16bitTestDataFilePath4: string;
    function Get16bitTestDataFilePath5: string;

  published
    procedure BeforeAll_EnabledRequired;  //this has to be the first "test" and should always stay enabled

    procedure TestFileLoading;

    procedure TestGetMemoryInfoOnDualFlashPartition;
    procedure TestGetMemoryInfoWithNoYRAM;
    procedure TestGetMemoryInfoWithYRAMAndNoDMA;
    procedure TestGetMemoryInfoWithNoYRAMAndNoDMA; //see expected data for the difference from TestGetMemoryInfoOnDualFlashPartition test

    procedure TestGetListOfInterrupts;
    procedure TestGetListOfAlternateInterrupts;

    procedure AfterAll_EnabledRequired;  //this has to be the last "test" and should always stay enabled
  end;

implementation

uses
  PluginUtils, ExpectedTestDatadsPIC;

var
  FListOfPlugins: TStringList;
  FPlugin: PInPlugin;


function TInPluginsdsPICMisc.Get16bitTestDataFileBasePath: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + '..' + PathDelim + 'TestData' + PathDelim;
end;


function TInPluginsdsPICMisc.Get16bitTestDataFilePath2: string;
begin
  Result := Get16bitTestDataFileBasePath + 'PIC_16bit2.xml';
end;


function TInPluginsdsPICMisc.Get16bitTestDataFilePath3: string;
begin
  Result := Get16bitTestDataFileBasePath + 'PIC_16bit3.xml';
end;


function TInPluginsdsPICMisc.Get16bitTestDataFilePath4: string;
begin
  Result := Get16bitTestDataFileBasePath + 'PIC_16bit4.xml';
end;


function TInPluginsdsPICMisc.Get16bitTestDataFilePath5: string;
begin
  Result := Get16bitTestDataFileBasePath + 'PIC_16bit5.xml';
end;



procedure TInPluginsdsPICMisc.BeforeAll_EnabledRequired;
begin
  FListOfPlugins := TStringList.Create;
  FListOfPlugins.Add(ExtractFilePath(ParamStr(0)) + '..' + PathDelim + '..' + PathDelim + '..' + PathDelim + 'MikDefGenBinaries' + PathDelim + 'bin' + PathDelim + 'InPlugins' + PathDelim + 'MikDefGenInPIC.dll');
  LoadInPlugins(FListOfPlugins);
  FPlugin := GetInPluginByIndex(0);

  FPlugin^.SetArcBitSizeType(abs16bit);
end;


procedure TInPluginsdsPICMisc.AfterAll_EnabledRequired;
begin
  FreeAndNil(FListOfPlugins);
  UnloadInPlugins;
end;


procedure TInPluginsdsPICMisc.TestFileLoading;
begin
  FPlugin^.LoadInputFile(Get16bitTestDataFilePath2);
  try
    Expect(FPlugin^.GetPluginLastError).ToBe('');
  finally
    FPlugin^.UnloadInputFile;
  end;
end;


procedure TInPluginsdsPICMisc.TestGetMemoryInfoOnDualFlashPartition;
begin
  FPlugin^.LoadInputFile(Get16bitTestDataFilePath2);
  try
    Expect(FPlugin^.GetMemoryInfo).ToBe(CExpectedGetMemoryInfo2);
  finally
    FPlugin^.UnloadInputFile;
  end;
end;


procedure TInPluginsdsPICMisc.TestGetMemoryInfoWithNoYRAM;
begin
  FPlugin^.LoadInputFile(Get16bitTestDataFilePath3);
  try
    Expect(FPlugin^.GetMemoryInfo).ToBe(CExpectedGetMemoryInfo3);
  finally
    FPlugin^.UnloadInputFile;
  end;
end;


procedure TInPluginsdsPICMisc.TestGetMemoryInfoWithYRAMAndNoDMA;
begin
  FPlugin^.LoadInputFile(Get16bitTestDataFilePath4);
  try
    Expect(FPlugin^.GetMemoryInfo).ToBe(CExpectedGetMemoryInfo4);
  finally
    FPlugin^.UnloadInputFile;
  end;
end;


procedure TInPluginsdsPICMisc.TestGetMemoryInfoWithNoYRAMAndNoDMA;
begin
  FPlugin^.LoadInputFile(Get16bitTestDataFilePath5);
  try
    Expect(FPlugin^.GetMemoryInfo).ToBe(CExpectedGetMemoryInfo5);
  finally
    FPlugin^.UnloadInputFile;
  end;
end;


procedure TInPluginsdsPICMisc.TestGetListOfInterrupts;
begin
  FPlugin^.LoadInputFile(Get16bitTestDataFilePath2);
  try
    Expect(FPlugin^.GetListOfInterrupts(False, True)).ToBe(ExpectedGetListOfInterrupts2);
  finally
    FPlugin^.UnloadInputFile;
  end;
end;


procedure TInPluginsdsPICMisc.TestGetListOfAlternateInterrupts;
begin
  FPlugin^.LoadInputFile(Get16bitTestDataFilePath2);
  try
    Expect(FPlugin^.GetListOfInterrupts(True, True)).ToBe(CNoContent);
  finally
    FPlugin^.UnloadInputFile;
  end;
end;


initialization

  RegisterTest(TInPluginsdsPICMisc);
end.

