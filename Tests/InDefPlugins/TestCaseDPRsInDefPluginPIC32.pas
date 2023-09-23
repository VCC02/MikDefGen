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

unit TestCaseDPRsInDefPluginPIC32;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry;

type

  TInDefPluginsPIC32DPRs = class(TTestCase)
  private
    //function Get8bitTestDataFilePath_GPR_DPR_SFR: string;
    function Get32bitTestDataFilePath_DPR: string;

  protected
    procedure SetUp; override;
    procedure TearDown; override;

  published
    procedure BeforeAll_EnabledRequired;  //this has to be the first "test" and should always stay enabled

    procedure TestFileLoading;
    procedure TestGettingDPRs;

    procedure AfterAll_EnabledRequired;  //this has to be the last "test" and should always stay enabled
  end;

implementation


uses
  PluginUtils, MikDefGenInDefPlugins, MikDefGenTestUtils,
  ExpectedTestDataPIC32DPRs;

var
  FListOfPlugins: TStringList;
  FPlugin: PInDefPlugin;


procedure TInDefPluginsPIC32DPRs.SetUp;
begin
  if (TestName = 'BeforeAll_EnabledRequired') or
     (TestName = 'AfterAll_EnabledRequired') then
    Exit;
end;


procedure TInDefPluginsPIC32DPRs.TearDown;
begin
  if (TestName = 'BeforeAll_EnabledRequired') or
     (TestName = 'AfterAll_EnabledRequired') then
    Exit;
end;


function TInDefPluginsPIC32DPRs.Get32bitTestDataFilePath_DPR: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + '..' + PathDelim + 'TestData' + PathDelim + 'PICDef_32bit_DPR.xml';
end;


procedure TInDefPluginsPIC32DPRs.BeforeAll_EnabledRequired;
begin
  FListOfPlugins := TStringList.Create;
  FListOfPlugins.Add(ExtractFilePath(ParamStr(0)) + '..' + PathDelim + '..' + PathDelim + '..' + PathDelim + 'MikDefGenBinaries' + PathDelim + 'bin' + PathDelim + 'InPlugins' + PathDelim + 'MikDefGenInDefPIC.dll');
  LoadInDefPlugins(FListOfPlugins);

  FPlugin := GetInDefPluginByIndex(0);

  Expect(FPlugin^.Info.LoadingError).ToBe('');
  Expect(FPlugin^.GetPluginLastError).ToBe('');
end;


procedure TInDefPluginsPIC32DPRs.AfterAll_EnabledRequired;
begin
  FreeAndNil(FListOfPlugins);
  UnloadInDefPlugins;
end;


procedure TInDefPluginsPIC32DPRs.TestFileLoading;
begin
  FPlugin^.LoadInputFile(Get32bitTestDataFilePath_DPR);
  try
    Expect(FPlugin^.GetPluginLastError).ToBe('');
  finally
    FPlugin^.UnloadInputFile;
  end;
end;


function GetPluginLastErr(APlugin: PInDefPlugin): string;
begin
  try
    Result := APlugin^.GetPluginLastError;
  except
    Result := 'The plugin might not be loaded.';
  end;
end;


function GetPluginLog(APlugin: PInDefPlugin): string;
begin
  try
    Result := APlugin^.GetLogContent;
  except
    Result := 'The plugin might not be loaded.';
  end;
end;


procedure CommonTestGettingDPRs(APlugin: PInDefPlugin; AExpectedSFRNames, AExpectedAddresses, AExpectedRegExtensions, AExpectedRegionIDs: PStrArr; AArraysLength: Integer);
var
  SFRNames, Addresses, RegExtensions, RegionIDs: TStringList;
  LastErr, Log: string;
begin
  CreateStringLists([@SFRNames, @Addresses, @RegExtensions, @RegionIDs]);

  try
    try
      APlugin^.GetListOfDPRs(SFRNames, Addresses, RegExtensions, RegionIDs);
      LastErr := GetPluginLastErr(APlugin);
      Log := GetPluginLog(APlugin);
    except
      on E: Exception do
      begin
        LastErr := GetPluginLastErr(APlugin);
        Log := GetPluginLog(APlugin);
        raise Exception.Create('Exception calling GetListOfDPRs: ' + E.Message +
                               '.  This is usually a plugin bug.  PluginLastError: ' + LastErr + LineEnding +
                               'Plugin log: ' + LineEnding + Log);
      end;
    end;

    Expect(SFRNames).ToMatchContentOfStringArray(AExpectedSFRNames, AArraysLength, 'List=DPRNames  PluginLastError: ' + LastErr);
    Expect(Addresses).ToMatchContentOfStringArray(AExpectedAddresses, AArraysLength, 'List=Addresses  PluginLastError: ' + LastErr);
    Expect(RegExtensions).ToMatchContentOfStringArray(AExpectedRegExtensions, AArraysLength, 'List=RegExtensions  PluginLastError: ' + LastErr);
    Expect(RegionIDs).ToMatchContentOfStringArray(AExpectedRegionIDs, AArraysLength, 'List=RegionIDs  PluginLastError: ' + LastErr);
  finally
    FreeStringLists([@SFRNames, @Addresses, @RegExtensions, @RegionIDs]);
  end;
end;


procedure TInDefPluginsPIC32DPRs.TestGettingDPRs;
begin
  FPlugin^.LoadInputFile(Get32bitTestDataFilePath_DPR);
  try
    CommonTestGettingDPRs(FPlugin, @CExpectedDPRNames, @CExpectedAddresses, @CExpectedRegExtensions, @CExpectedRegionIDs, Length(CExpectedDPRNames));
  finally
    FPlugin^.UnloadInputFile;
  end;
end;


initialization

  RegisterTest(TInDefPluginsPIC32DPRs);

end.

