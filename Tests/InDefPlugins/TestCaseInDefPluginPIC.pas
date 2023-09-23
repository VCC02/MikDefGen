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

unit TestCaseInDefPluginPIC;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry;

type

  TInDefPluginsPIC = class(TTestCase)
  private
    function Get8bitTestDataFilePath: string;

  protected
    procedure SetUp; override;
    procedure TearDown; override;

  published
    procedure BeforeAll_EnabledRequired;  //this has to be the first "test" and should always stay enabled

    procedure TestFileLoading;
    procedure TestGetDeviceName;

    procedure TestLoadCFGBits;
    procedure TestReleaseCFGBits;
    procedure TestGetCFGBitCount;
    procedure TestGetCFGBitFieldCount;
    procedure TestGetCFGBitFieldCount_OutOfRange;
    procedure TestGetCFGBitSettingCount;
    procedure TestGetCFGBitSettingCount_OutOfRange;

    procedure TestGetCFGBitInfo;
    procedure TestGetCFGBitFieldInfo;
    procedure TestGetCFGBitSettingInfo;

    procedure AfterAll_EnabledRequired;  //this has to be the last "test" and should always stay enabled
  end;

implementation


uses
  PluginUtils, MikDefGenInDefPlugins, MikDefGenTestUtils, PICCFGTypes{, ExpectedTestDataPIC};

var
  FListOfPlugins: TStringList;
  FPlugin: PInDefPlugin;


procedure TInDefPluginsPIC.SetUp;
begin
  if (TestName = 'BeforeAll_EnabledRequired') or
     (TestName = 'AfterAll_EnabledRequired') then
    Exit;

  FPlugin^.LoadInputFile(Get8bitTestDataFilePath);
end;


procedure TInDefPluginsPIC.TearDown;
begin
  if (TestName = 'BeforeAll_EnabledRequired') or
     (TestName = 'AfterAll_EnabledRequired') then
    Exit;

  FPlugin^.UnloadInputFile;
end;


function TInDefPluginsPIC.Get8bitTestDataFilePath: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + '..' + PathDelim + 'TestData' + PathDelim + 'PICDef_8bit.xml';
end;


procedure TInDefPluginsPIC.BeforeAll_EnabledRequired;
begin
  FListOfPlugins := TStringList.Create;
  FListOfPlugins.Add(ExtractFilePath(ParamStr(0)) + '..' + PathDelim + '..' + PathDelim + '..' + PathDelim + 'MikDefGenBinaries' + PathDelim + 'bin' + PathDelim + 'InPlugins' + PathDelim + 'MikDefGenInDefPIC.dll');
  LoadInDefPlugins(FListOfPlugins);

  FPlugin := GetInDefPluginByIndex(0);

  Expect(FPlugin^.Info.LoadingError).ToBe('');
  Expect(FPlugin^.GetPluginLastError).ToBe('');
end;


procedure TInDefPluginsPIC.AfterAll_EnabledRequired;
begin
  FreeAndNil(FListOfPlugins);
  UnloadInDefPlugins;
end;


procedure TInDefPluginsPIC.TestFileLoading;
begin
  //Expect(FPlugin^.GetLogContent).ToBe('');
  Expect(FPlugin^.GetPluginLastError).ToBe('');
end;


procedure TInDefPluginsPIC.TestGetDeviceName;
begin
  Expect(FPlugin^.GetDeviceName).ToBe('PIC-8bit');
end;


procedure TInDefPluginsPIC.TestLoadCFGBits;
begin
  FPlugin^.LoadCFGBits;
  Expect(FPlugin^.GetPluginLastError).ToBe('');
end;


procedure TInDefPluginsPIC.TestReleaseCFGBits;
begin
  FPlugin^.ReleaseCFGBits;
  Expect(FPlugin^.GetPluginLastError).ToBe('');
end;


procedure TInDefPluginsPIC.TestGetCFGBitCount;
begin
  FPlugin^.LoadCFGBits;
  try
    Expect(FPlugin^.GetCFGBitCount).ToBe(2);
  finally
    FPlugin^.ReleaseCFGBits;
  end;
end;


procedure TInDefPluginsPIC.TestGetCFGBitFieldCount;
begin
  FPlugin^.LoadCFGBits;
  try                                                 //Expect(FPlugin^.GetLogContent).ToBe('NoLog');
    Expect(FPlugin^.GetCFGBitFieldCount(0)).ToBe(3, 'cfgbit[0]');
    Expect(FPlugin^.GetCFGBitFieldCount(1)).ToBe(2, 'cfgbit[1]');
  finally
    FPlugin^.ReleaseCFGBits;
  end;
end;


procedure TInDefPluginsPIC.TestGetCFGBitFieldCount_OutOfRange;
begin
  FPlugin^.LoadCFGBits;
  try
    Expect(FPlugin^.GetCFGBitFieldCount(2)).ToBe(-1);
    Expect(FPlugin^.GetPluginLastError).ToBe('Indexing list of cfg bit fields out of bounds. CFGBitIndex: 2  Length(CFGBits): 2');
  finally
    FPlugin^.ReleaseCFGBits;
  end;
end;


procedure TInDefPluginsPIC.TestGetCFGBitSettingCount;
begin
  FPlugin^.LoadCFGBits;
  try
    Expect(FPlugin^.GetCFGBitSettingCount(0, 0)).ToBe(2, 's[0, 0]');
    Expect(FPlugin^.GetCFGBitSettingCount(0, 1)).ToBe(1, 's[0, 1]');
    Expect(FPlugin^.GetCFGBitSettingCount(0, 2)).ToBe(1, 's[0, 2]');
    Expect(FPlugin^.GetCFGBitSettingCount(1, 0)).ToBe(1, 's[1, 0]');
    Expect(FPlugin^.GetCFGBitSettingCount(1, 1)).ToBe(1, 's[1, 1]');
  finally
    FPlugin^.ReleaseCFGBits;
  end;
end;


procedure TInDefPluginsPIC.TestGetCFGBitSettingCount_OutOfRange;
begin
  FPlugin^.LoadCFGBits;
  try
    Expect(FPlugin^.GetCFGBitSettingCount(2, 0)).ToBe(-1);
    Expect(FPlugin^.GetPluginLastError).ToBe('Indexing list of cfg bit fields out of bounds. CFGBitIndex: 2  Length(CFGBits): 2');

    Expect(FPlugin^.GetCFGBitSettingCount(0, 4)).ToBe(-1);
    Expect(FPlugin^.GetPluginLastError).ToBe('Indexing list of cfg bit fields out of bounds. FieldIndex: 4  Length(CFGBits): 3');

    Expect(FPlugin^.GetCFGBitSettingCount(1, 7)).ToBe(-1);
    Expect(FPlugin^.GetPluginLastError).ToBe('Indexing list of cfg bit fields out of bounds. FieldIndex: 7  Length(CFGBits): 2');
  finally
    FPlugin^.ReleaseCFGBits;
  end;
end;



procedure TInDefPluginsPIC.TestGetCFGBitInfo;
var
  CFGBitRetRec: TCFGBitRetRec;
begin
  FPlugin^.LoadCFGBits;
  try
    FPlugin^.GetCFGBitInfo(0, CFGBitRetRec);
    Expect(CFGBitRetRec.SKEY).ToBe('first SKEY0');
    Expect(CFGBitRetRec.WADDR).ToBe(10);
    Expect(CFGBitRetRec.WUNUSED).ToBe(136);
    Expect(CFGBitRetRec.DEFVALUE).ToBe('0xff');
    Expect(CFGBitRetRec.FIELD_Len).ToBe(3);

    Expect(FPlugin^.GetPluginLastError).ToBe('');

    FPlugin^.GetCFGBitInfo(1, CFGBitRetRec);
    Expect(CFGBitRetRec.SKEY).ToBe('first SKEY1');
    Expect(CFGBitRetRec.WADDR).ToBe(11);
    Expect(CFGBitRetRec.WUNUSED).ToBe(212);
    Expect(CFGBitRetRec.DEFVALUE).ToBe('0xee');
    Expect(CFGBitRetRec.FIELD_Len).ToBe(2);

    Expect(FPlugin^.GetPluginLastError).ToBe('');
  finally
    FPlugin^.ReleaseCFGBits;
  end;
end;


procedure TInDefPluginsPIC.TestGetCFGBitFieldInfo;
var
  CFGBitFieldInfo: TFieldRetRec;
begin
  FPlugin^.LoadCFGBits;
  try
    FPlugin^.GetCFGBitFieldInfo(0, 0, CFGBitFieldInfo);
    Expect(CFGBitFieldInfo.SKEY).ToBe('field 0 key');
    Expect(CFGBitFieldInfo.SDESC).ToBe('field 0 desc');
    Expect(CFGBitFieldInfo.SFLAGS).ToBe('h');    //'field 0 SFLAGS'
    Expect(CFGBitFieldInfo.WMASK).ToBe(30);
    Expect(CFGBitFieldInfo.WINIT).ToBe(30);      //32
    Expect(CFGBitFieldInfo.WFUSEMASK).ToBe(30);  //30
    Expect(CFGBitFieldInfo.WFUSEADDR).ToBe(0);   //1
    Expect(CFGBitFieldInfo.WMIN).ToBe(0);
    Expect(CFGBitFieldInfo.SETTING_Len).ToBe(2);
    Expect(FPlugin^.GetPluginLastError).ToBe('');

    FPlugin^.GetCFGBitFieldInfo(0, 1, CFGBitFieldInfo);
    Expect(CFGBitFieldInfo.SKEY).ToBe('RSTOSC');
    Expect(CFGBitFieldInfo.SDESC).ToBe('Reset Oscillator Selection');
    Expect(CFGBitFieldInfo.SFLAGS).ToBe('');
    Expect(CFGBitFieldInfo.WMASK).ToBe(112);
    Expect(CFGBitFieldInfo.WINIT).ToBe(112);
    Expect(CFGBitFieldInfo.WFUSEMASK).ToBe(112);
    Expect(CFGBitFieldInfo.WFUSEADDR).ToBe(0);
    Expect(CFGBitFieldInfo.WMIN).ToBe(0);
    Expect(CFGBitFieldInfo.SETTING_Len).ToBe(1);
    Expect(FPlugin^.GetPluginLastError).ToBe('');

    FPlugin^.GetCFGBitFieldInfo(0, 2, CFGBitFieldInfo);
    Expect(CFGBitFieldInfo.SKEY).ToBe('RSTOSCU');
    Expect(CFGBitFieldInfo.SDESC).ToBe('Reset Oscillator Selection');
    Expect(CFGBitFieldInfo.SFLAGS).ToBe('');
    Expect(CFGBitFieldInfo.WMASK).ToBe(896);
    Expect(CFGBitFieldInfo.WINIT).ToBe(896);
    Expect(CFGBitFieldInfo.WFUSEMASK).ToBe(896);
    Expect(CFGBitFieldInfo.WFUSEADDR).ToBe(0);
    Expect(CFGBitFieldInfo.WMIN).ToBe(0);
    Expect(CFGBitFieldInfo.SETTING_Len).ToBe(1);
    Expect(FPlugin^.GetPluginLastError).ToBe('');

    FPlugin^.GetCFGBitFieldInfo(1, 0, CFGBitFieldInfo);
    Expect(CFGBitFieldInfo.SKEY).ToBe('CLKOUTEN');
    Expect(CFGBitFieldInfo.SDESC).ToBe('Clock out Enable bit');
    Expect(CFGBitFieldInfo.SFLAGS).ToBe('');
    Expect(CFGBitFieldInfo.WMASK).ToBe(1);
    Expect(CFGBitFieldInfo.WINIT).ToBe(1);
    Expect(CFGBitFieldInfo.WFUSEMASK).ToBe(1);
    Expect(CFGBitFieldInfo.WFUSEADDR).ToBe(0);
    Expect(CFGBitFieldInfo.WMIN).ToBe(0);
    Expect(CFGBitFieldInfo.SETTING_Len).ToBe(1);
    Expect(FPlugin^.GetPluginLastError).ToBe('');

    FPlugin^.GetCFGBitFieldInfo(1, 1, CFGBitFieldInfo);
    Expect(CFGBitFieldInfo.SKEY).ToBe('PR1WAY');
    Expect(CFGBitFieldInfo.SDESC).ToBe('PRLOCKED One-Way Set Enable bit');
    Expect(CFGBitFieldInfo.SFLAGS).ToBe('');
    Expect(CFGBitFieldInfo.WMASK).ToBe(2);
    Expect(CFGBitFieldInfo.WINIT).ToBe(2);
    Expect(CFGBitFieldInfo.WFUSEMASK).ToBe(2);
    Expect(CFGBitFieldInfo.WFUSEADDR).ToBe(0);
    Expect(CFGBitFieldInfo.WMIN).ToBe(0);
    Expect(CFGBitFieldInfo.SETTING_Len).ToBe(1);
    Expect(FPlugin^.GetPluginLastError).ToBe('');
  finally
    FPlugin^.ReleaseCFGBits;
  end;
end;


procedure TInDefPluginsPIC.TestGetCFGBitSettingInfo;
var
  CFGBitSettingInfo: TSetting;
begin
  FPlugin^.LoadCFGBits;
  try
    FPlugin^.GetCFGBitSettingInfo(0, 0, 0, CFGBitSettingInfo);
    Expect(CFGBitSettingInfo.SDESC).ToBe('LP (crystal oscillator) optimized for 32.768 kHz');
    Expect(CFGBitSettingInfo.WREQ).ToBe(30);
    Expect(CFGBitSettingInfo.WVALUE).ToBe(0);
    Expect(FPlugin^.GetPluginLastError).ToBe('');

    FPlugin^.GetCFGBitSettingInfo(0, 0, 1, CFGBitSettingInfo);
    Expect(CFGBitSettingInfo.SDESC).ToBe('XT (crystal oscillator) above 100 kHz, below 8 MHz');
    Expect(CFGBitSettingInfo.WREQ).ToBe(30);
    Expect(CFGBitSettingInfo.WVALUE).ToBe(1);
    Expect(FPlugin^.GetPluginLastError).ToBe('');

    FPlugin^.GetCFGBitSettingInfo(0, 1, 0, CFGBitSettingInfo);
    Expect(CFGBitSettingInfo.SDESC).ToBe('HFINTOSC with HFFRQ = 64 MHz and CDIV = 1:1');
    Expect(CFGBitSettingInfo.WREQ).ToBe(112);
    Expect(CFGBitSettingInfo.WVALUE).ToBe(0);
    Expect(FPlugin^.GetPluginLastError).ToBe('');
                                                  {
    FPlugin^.GetCFGBitSettingInfo(0, 1, 1, CFGBitSettingInfo);
    Expect(CFGBitSettingInfo.SDESC).ToBe('setdesc22');
    Expect(CFGBitSettingInfo.WREQ).ToBe(12340);
    Expect(CFGBitSettingInfo.WVALUE).ToBe(14560);
    Expect(FPlugin^.GetPluginLastError).ToBe('');
                                                }
    FPlugin^.GetCFGBitSettingInfo(0, 2, 0, CFGBitSettingInfo);
    Expect(CFGBitSettingInfo.SDESC).ToBe('HFINTOSC with HFFRQ = 64 MHz and CDIV = 1:1');
    Expect(CFGBitSettingInfo.WREQ).ToBe(896);
    Expect(CFGBitSettingInfo.WVALUE).ToBe(0);
    Expect(FPlugin^.GetPluginLastError).ToBe('');
                                                  {
    FPlugin^.GetCFGBitSettingInfo(0, 2, 1, CFGBitSettingInfo);
    Expect(CFGBitSettingInfo.SDESC).ToBe('setdesc33');
    Expect(CFGBitSettingInfo.WREQ).ToBe(72340);
    Expect(CFGBitSettingInfo.WVALUE).ToBe(74560);
    Expect(FPlugin^.GetPluginLastError).ToBe('');
                                                }
    /////////

    FPlugin^.GetCFGBitSettingInfo(1, 0, 0, CFGBitSettingInfo);
    Expect(CFGBitSettingInfo.SDESC).ToBe('CLKOUT function is disabled');
    Expect(CFGBitSettingInfo.WREQ).ToBe(1);
    Expect(CFGBitSettingInfo.WVALUE).ToBe(1);
    Expect(FPlugin^.GetPluginLastError).ToBe('');

    FPlugin^.GetCFGBitSettingInfo(1, 1, 0, CFGBitSettingInfo);
    Expect(CFGBitSettingInfo.SDESC).ToBe('PRLOCK bit can be cleared and set only once');
    Expect(CFGBitSettingInfo.WREQ).ToBe(2);
    Expect(CFGBitSettingInfo.WVALUE).ToBe(2);
    Expect(FPlugin^.GetPluginLastError).ToBe('');
  finally
    FPlugin^.ReleaseCFGBits;
  end;
end;


initialization

  RegisterTest(TInDefPluginsPIC);
end.

