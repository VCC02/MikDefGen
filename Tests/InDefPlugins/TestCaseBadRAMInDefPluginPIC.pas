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

unit TestCaseBadRAMInDefPluginPIC;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry;

type

  TInDefPluginsPICBadRAM = class(TTestCase)
  private
    function Get8bitTestDataFilePath_GPR_DPR_SFR: string;
    function Get8bitTestDataFilePath_SFR_GPR: string;

  protected
    procedure SetUp; override;
    procedure TearDown; override;

  published
    procedure BeforeAll_EnabledRequired;  //this has to be the first "test" and should always stay enabled

    procedure TestFileLoading;
    procedure TestBADRAM_GPR_DPR_SFR;
    procedure TestBADRAM_SFR_GPR;

    procedure AfterAll_EnabledRequired;  //this has to be the last "test" and should always stay enabled
  end;

implementation


uses
  MikDefGenInDefPlugins, MikDefGenTestUtils, ExpectedTestDataPICBadRAM;

var
  FListOfPlugins: TStringList;
  FPlugin: PInDefPlugin;


procedure TInDefPluginsPICBadRAM.SetUp;
begin
  if (TestName = 'BeforeAll_EnabledRequired') or
     (TestName = 'AfterAll_EnabledRequired') then
    Exit;
end;


procedure TInDefPluginsPICBadRAM.TearDown;
begin
  if (TestName = 'BeforeAll_EnabledRequired') or
     (TestName = 'AfterAll_EnabledRequired') then
    Exit;
end;


function TInDefPluginsPICBadRAM.Get8bitTestDataFilePath_GPR_DPR_SFR: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + '..' + PathDelim + 'TestData' + PathDelim + 'PICDef_8bit_GPR_DPR_SFR.xml';
end;


function TInDefPluginsPICBadRAM.Get8bitTestDataFilePath_SFR_GPR: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + '..' + PathDelim + 'TestData' + PathDelim + 'PICDef_8bit_SFR_GPR.xml';
end;


procedure TInDefPluginsPICBadRAM.BeforeAll_EnabledRequired;
begin
  FListOfPlugins := TStringList.Create;
  FListOfPlugins.Add(ExtractFilePath(ParamStr(0)) + '..' + PathDelim + '..' + PathDelim + '..' + PathDelim + 'MikDefGenBinaries' + PathDelim + 'bin' + PathDelim + 'InPlugins' + PathDelim + 'MikDefGenInDefPIC.dll');
  LoadInDefPlugins(FListOfPlugins);

  FPlugin := GetInDefPluginByIndex(0);

  Expect(FPlugin^.Info.LoadingError).ToBe('');
  Expect(FPlugin^.GetPluginLastError).ToBe('');
end;


procedure TInDefPluginsPICBadRAM.AfterAll_EnabledRequired;
begin
  FreeAndNil(FListOfPlugins);
  UnloadInDefPlugins;
end;


procedure TInDefPluginsPICBadRAM.TestFileLoading;
begin
  FPlugin^.LoadInputFile(Get8bitTestDataFilePath_GPR_DPR_SFR);
  try
    Expect(FPlugin^.GetPluginLastError).ToBe('');
  finally
    FPlugin^.UnloadInputFile;
  end;
end;


procedure TInDefPluginsPICBadRAM.TestBADRAM_GPR_DPR_SFR;
begin
  FPlugin^.LoadInputFile(Get8bitTestDataFilePath_GPR_DPR_SFR);
  try
    Expect(FPlugin^.GetBadRAM(False)).ToBe(ExpectedGetBadRAM_GPR_DFR_SFR);
  finally
    FPlugin^.UnloadInputFile;
  end;
end;


procedure TInDefPluginsPICBadRAM.TestBADRAM_SFR_GPR;
begin
  FPlugin^.LoadInputFile(Get8bitTestDataFilePath_SFR_GPR);
  try
    Expect(FPlugin^.GetBadRAM(False)).ToBe(ExpectedGetBadRAM_SFR_GPR);
  finally
    FPlugin^.UnloadInputFile;
  end;
end;


initialization

  RegisterTest(TInDefPluginsPICBadRAM);

end.

