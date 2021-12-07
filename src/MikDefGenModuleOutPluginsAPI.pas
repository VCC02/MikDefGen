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

unit MikDefGenModuleOutPluginsAPI;

{$mode ObjFPC}{$H+}
{$ModeSwitch advancedrecords}{$H+}    //allows record with methods

interface

uses
  Classes, SysUtils, MikDefGenPluginLoader, PluginUtils;


type
  TModOut_GetPluginName_Proc = function(APluginName: Pointer): Integer; cdecl;
  TModOut_GetPluginVersion_Proc = function: Integer; cdecl;
  TModOut_GetPluginLastError_Proc = function(ALastError: Pointer): Integer; cdecl;
  TModOut_GetPluginOutputLanguage_Proc = function: Byte; cdecl;

  TModOut_InitFile_Proc = procedure(AFileName: Pointer); cdecl;
  TModOut_DoneFile_Proc = procedure(ASaveFile: LongBool); cdecl;
  TModOut_GetFileContent_Proc = function(AFileContent: Pointer): Integer; cdecl;
  TIn_GetArcBitSizeType_Proc = function: Byte; cdecl;
  TIn_SetArcBitSizeType_Proc = procedure(AArcBitSizeType: Byte); cdecl;

  TModOut_AddDeviceNameToFile_Proc = procedure(ADeviceName: Pointer); cdecl;
  TModOut_AddEmptyLine_Proc = procedure; cdecl;    //it's a bit faster to call AddEmptyLine than calling AddPlainLine(nil)
  TModOut_AddPlainLine_Proc = procedure(APlainLine: Pointer); cdecl;
  TModOut_AddCommentLine_Proc = procedure(AComment: Pointer); cdecl;
  TModOut_AddIndividualBitAccessConstants_Proc = procedure; cdecl;
  TModOut_AddLibConst_Proc = procedure(AName, AType, AValue, AQualifier: Pointer; ATotalNameLength, ATotalValueLength: Integer); cdecl;
  TModOut_AddWorkingSpaceRegisters_Proc = procedure; cdecl;
  TModOut_AddVarHeader_Proc = procedure; cdecl;
  TModOut_AddSFR_Proc = procedure(AName, AType, AQualifiers, AAddress: Pointer; ATotalNameLength, ATotalQualifierLength: Integer); cdecl;
  TModOut_AddSFRBitsWithExtraName_Proc = procedure(ARegisterName, AListOfBits, AListOfBitNames: Pointer; ABitOrder: Byte); cdecl;


  TModOutLibProcs = record
    GetPluginNameProc: TModOut_GetPluginName_Proc;
    GetPluginVersionProc: TModOut_GetPluginVersion_Proc;
    GetPluginLastErrorProc: TModOut_GetPluginLastError_Proc;
    GetPluginOutputLanguageProc: TModOut_GetPluginOutputLanguage_Proc;

    InitFileProc: TModOut_InitFile_Proc;
    DoneFileProc: TModOut_DoneFile_Proc;
    GetFileContentProc: TModOut_GetFileContent_Proc;
    GetArcBitSizeTypeProc: TIn_GetArcBitSizeType_Proc;
    SetArcBitSizeTypeProc: TIn_SetArcBitSizeType_Proc;

    AddDeviceNameToFileProc: TModOut_AddDeviceNameToFile_Proc;
    AddEmptyLineProc: TModOut_AddEmptyLine_Proc;
    AddPlainLineProc: TModOut_AddPlainLine_Proc;
    AddCommentLineProc: TModOut_AddCommentLine_Proc;
    AddIndividualBitAccessConstantsProc: TModOut_AddIndividualBitAccessConstants_Proc;
    AddLibConstProc: TModOut_AddLibConst_Proc;
    AddWorkingSpaceRegistersProc: TModOut_AddWorkingSpaceRegisters_Proc;
    AddVarHeaderProc: TModOut_AddVarHeader_Proc;
    AddSFRProc: TModOut_AddSFR_Proc;
    AddSFRBitsWithExtraNameProc: TModOut_AddSFRBitsWithExtraName_Proc;
  end;


  TModOutPlugin = record
    Info: TBasePluginInfo;
    LibProcs: TModOutLibProcs;

    function GetPluginName: string;
    function GetPluginVersion: Integer;
    function GetPluginLastError: string;
    function GetPluginOutputLanguage: TOutputLanguage;

    procedure InitFile(AFileName: string);
    procedure DoneFile(ASaveFile: LongBool);
    function GetFileContent: string;
    function GetArcBitSizeType: TArcBitSizeType;
    procedure SetArcBitSizeType(AArcBitSizeType: TArcBitSizeType);

    procedure AddDeviceNameToFile(ADeviceName: string);
    procedure AddEmptyLine;
    procedure AddPlainLine(APlainLine: string);
    procedure AddCommentLine(AComment: string);
    procedure AddIndividualBitAccessConstants;
    procedure AddLibConst(AName, AType, AValue, AQualifier: string; ATotalNameLength, ATotalValueLength: Integer);
    procedure AddWorkingSpaceRegisters;
    procedure AddVarHeader;
    procedure AddSFR(AName, AType, AQualifiers, AAddress: string; ATotalNameLength, ATotalQualifierLength: Integer);
    procedure AddSFRBitsWithExtraName(ARegisterName, AListOfBits, AListOfBitNames: string; ABitOrder: TBitOrder);
  end;

implementation


uses
  MikDefGenConsts;


function TModOutPlugin.GetPluginName: string;
begin
  if not Info.Initialized then
  begin
    Result := 'Plugin not initialized.';
    Exit;
  end;

  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetPluginNameProc), 'GetPluginNameProc');

  SetLength(Result, CMaxSharedStringLength); //preallocate  - assume the plugin name won't be that long
  SetLength(Result, LibProcs.GetPluginNameProc(@Result[1]));  //set content and reallocate
end;


function TModOutPlugin.GetPluginVersion: Integer;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetPluginVersionProc), 'GetPluginVersionProc');
  Result := LibProcs.GetPluginVersionProc();
end;


function TModOutPlugin.GetPluginLastError: string;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetPluginLastErrorProc), 'GetPluginLastErrorProc');

  SetLength(Result, CMaxSharedStringLength); //preallocate  - assume the plugin name won't be that long
  SetLength(Result, LibProcs.GetPluginLastErrorProc(@Result[1]));  //set content and reallocate
end;


function TModOutPlugin.GetPluginOutputLanguage: TOutputLanguage;
begin
  if not Info.Initialized then
    raise Exception.Create('Plugin not initialized.' + LineEnding +
                           'Plugin: ' + Info.PluginName + LineEnding +
                           'Proc: GetPluginOutputLanguage');

  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetPluginOutputLanguageProc), 'GetPluginOutputLanguageProc');
  Result := TOutputLanguage(LibProcs.GetPluginOutputLanguageProc());
end;


procedure TModOutPlugin.InitFile(AFileName: string);
begin
  if not Info.Initialized then
    raise Exception.Create('Plugin not initialized.' + LineEnding +
                           'Plugin: ' + Info.PluginName + LineEnding +
                           'Proc: InitFile');

  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.InitFileProc), 'InitFileProc');
  LibProcs.InitFileProc(@AFileName[1]);
end;


procedure TModOutPlugin.DoneFile(ASaveFile: LongBool);
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.DoneFileProc), 'DoneFileProc');
  LibProcs.DoneFileProc(ASaveFile);
end;


function TModOutPlugin.GetFileContent: string;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.DoneFileProc), 'DoneFileProc');

  SetLength(Result, CMaxSharedGeneratedFileContent); //preallocate  - assume the content won't be that long
  SetLength(Result, LibProcs.GetFileContentProc(@Result[1]));  //set content and reallocate
end;


function TModOutPlugin.GetArcBitSizeType: TArcBitSizeType;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.GetArcBitSizeTypeProc), 'GetArcBitSizeTypeProc');
  Result := TArcBitSizeType(LibProcs.GetArcBitSizeTypeProc());
end;


procedure TModOutPlugin.SetArcBitSizeType(AArcBitSizeType: TArcBitSizeType);
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.SetArcBitSizeTypeProc), 'SetArcBitSizeTypeProc');
  LibProcs.SetArcBitSizeTypeProc(CArcBitShift[AArcBitSizeType]);
end;


procedure TModOutPlugin.AddDeviceNameToFile(ADeviceName: string);
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.AddDeviceNameToFileProc), 'AddDeviceNameToFileProc');
  LibProcs.AddDeviceNameToFileProc(@ADeviceName[1]);
end;


procedure TModOutPlugin.AddEmptyLine;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.AddEmptyLineProc), 'AddEmptyLineProc');
  LibProcs.AddEmptyLineProc();
end;


procedure TModOutPlugin.AddPlainLine(APlainLine: string);
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.AddPlainLineProc), 'AddPlainLineProc');
  LibProcs.AddPlainLineProc(@APlainLine[1]);
end;


procedure TModOutPlugin.AddCommentLine(AComment: string);
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.AddCommentLineProc), 'AddCommentLineProc');
  LibProcs.AddCommentLineProc(@AComment[1]);
end;


procedure TModOutPlugin.AddIndividualBitAccessConstants;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.AddIndividualBitAccessConstantsProc), 'AddIndividualBitAccessConstantsProc');
  LibProcs.AddIndividualBitAccessConstantsProc();
end;


procedure TModOutPlugin.AddLibConst(AName, AType, AValue, AQualifier: string; ATotalNameLength, ATotalValueLength: Integer);
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.AddLibConstProc), 'AddLibConstProc');
  LibProcs.AddLibConstProc(@AName[1], @AType[1], @AValue[1], @AQualifier[1], ATotalNameLength, ATotalValueLength);
end;


procedure TModOutPlugin.AddWorkingSpaceRegisters;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.AddWorkingSpaceRegistersProc), 'AddWorkingSpaceRegistersProc');
  LibProcs.AddWorkingSpaceRegistersProc();
end;


procedure TModOutPlugin.AddVarHeader;
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.AddVarHeaderProc), 'AddVarHeaderProc');
  LibProcs.AddVarHeaderProc();
end;


procedure TModOutPlugin.AddSFR(AName, AType, AQualifiers, AAddress: string; ATotalNameLength, ATotalQualifierLength: Integer);
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.AddSFRProc), 'AddSFRProc');
  LibProcs.AddSFRProc(@AName[1], @AType[1], @AQualifiers[1], @AAddress[1], ATotalNameLength, ATotalQualifierLength);
end;


procedure TModOutPlugin.AddSFRBitsWithExtraName(ARegisterName, AListOfBits, AListOfBitNames: string; ABitOrder: TBitOrder);
begin
  RaiseExceptionOnUnassignedProc(Pointer(LibProcs.AddSFRBitsWithExtraNameProc), 'AddSFRBitsWithExtraNameProc');
  LibProcs.AddSFRBitsWithExtraNameProc(@ARegisterName[1], @AListOfBits[1], @AListOfBitNames[1], Byte(ABitOrder));
end;

end.

