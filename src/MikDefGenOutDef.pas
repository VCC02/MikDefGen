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

unit MikDefGenOutDef;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, MikDefGenInDefPlugins, MikDefGenInPlugins, PluginUtils, LibMatrix,
  MikDefGenOutUtils;


procedure GenerateMlk(AStringList: TStringList; AInDefPlugin: PInDefPlugin; AInPlugin: PInPlugin; ADevRAMInfo: TDevRAMInfo; ADeviceName, ADeviceNamePrefix: string; ACurrentArchitecture: TArcBitSizeType; ALanguage: TOutputLanguage; var ALibMatrix: TLibMatrixArr; AGenerateFullContent: Boolean = True);
procedure GenerateStat(AStringList: TStringList; AInDefPlugin: PInDefPlugin; AInPlugin: PInPlugin; ADevRAMInfo: TDevRAMInfo; ADeviceName, ADeviceNamePrefix: string; ACurrentArchitecture: TArcBitSizeType; ALanguage: TOutputLanguage; var ALibMatrix: TLibMatrixArr; AGenerateFullContent: Boolean = True);


implementation


uses
  PICCFGTypes, IniFiles;


procedure GenerateROMSectionAsXML(AStringList: TStringList; AMemoryInfo: string);
var
  MemoryInfo: TStringList;
  MinFlashAddr, MaxFlashAddr: string;
  MinExtFlashAddr, MaxExtFlashAddr: string;
begin
  MemoryInfo := TStringList.Create;
  try
    MemoryInfo.Text := AMemoryInfo;
    MinFlashAddr := MemoryInfo.Values['__FLASH_min_addr'];
    MaxFlashAddr := MemoryInfo.Values['__FLASH_max_addr'];
    MinExtFlashAddr := MemoryInfo.Values['__EXTFLASH_min_addr'];
    MaxExtFlashAddr := MemoryInfo.Values['__EXTFLASH_max_addr'];

    AStringList.Add('	<ROM>');
    AStringList.Add('		<MIN_ADDR>0x' + IntToHex(HexToInt(MinFlashAddr), 8) + '</MIN_ADDR>');
    AStringList.Add('		<MAX_ADDR>0x' + IntToHex(HexToInt(MaxFlashAddr) - 1, 8) + '</MAX_ADDR>');
    AStringList.Add('	</ROM>');

    if MinExtFlashAddr <> '' then
    begin
      AStringList.Add('	<EXT_ROM>');
      AStringList.Add('		<MIN_ADDR>' + MinExtFlashAddr + '</MIN_ADDR>');
      AStringList.Add('		<MAX_ADDR>' + MaxExtFlashAddr + '</MAX_ADDR>');
      AStringList.Add('	</EXT_ROM>');
    end;
  finally
    MemoryInfo.Free;
  end;
end;


procedure GenerateVDDSectionAsXML(AStringList: TStringList; AVoltages: string);
var
  VoltagesInfo: TStringList;
  MinVoltage, MaxVoltage: string;
  NominalVoltage: string;
begin
  VoltagesInfo := TStringList.Create;
  try
    VoltagesInfo.Text := AVoltages;
    MinVoltage := VoltagesInfo.Values['MinVoltage'];
    MaxVoltage := VoltagesInfo.Values['MaxVoltage'];
    NominalVoltage := VoltagesInfo.Values['NominalVoltage'];

    AStringList.Add('	<VDD>');
    AStringList.Add('		<RANGE>');
    AStringList.Add('			<MIN_VALUE>' + MinVoltage + '</MIN_VALUE>');
    AStringList.Add('			<MAX_VALUE>' + MaxVoltage + '</MAX_VALUE>');
    AStringList.Add('		</RANGE>');
    AStringList.Add('		<NOMINAL>' + NominalVoltage + '</NOMINAL>');
    AStringList.Add('	</VDD>');
  finally
    VoltagesInfo.Free;
  end;
end;


function GetDeviceSeriesNumber(ADeviceName: string): string;
var
  SeriesPrefixPos, i: Integer;
begin
  Result := '';
  if (Pos('P10', ADeviceName) = 1) or
     (Pos('P12', ADeviceName) = 1) or
     (Pos('P16', ADeviceName) = 1) then
    Delete(ADeviceName, 1, 3);

  SeriesPrefixPos := Pos('F', ADeviceName);   //can have an 'L' prefix
  if SeriesPrefixPos = 0 then
  begin
    SeriesPrefixPos := Pos('C', ADeviceName);
    if SeriesPrefixPos = 0 then
      SeriesPrefixPos := Pos('HV', ADeviceName) + 1;  // +1, to point to the next character
  end;

  if SeriesPrefixPos > 0 then
  begin
    Delete(ADeviceName, 1, SeriesPrefixPos);  //after this, ADeviceName should contain only numbers and maybe an extension
    for i := Length(ADeviceName) downto 1 do
      if not (ADeviceName[i] in ['0'..'9']) then
        Delete(ADeviceName, i, 1);

    Result := ADeviceName;
  end;
end;


procedure Generate8bitRAMSectionAsXML(AStringList: TStringList; AMemoryInfo, ADeviceName, SeriesNumber: string);
var
  MemoryInfo: TStringList;
  //MinRAMAddr: string;
  MaxRAMAddr: string;
  MaxAddr: Integer;
  i: Integer;
  BankDiv: Byte;
begin
  MemoryInfo := TStringList.Create;
  try
    MemoryInfo.Text := AMemoryInfo;
    //MinRAMAddr := MemoryInfo.Values['RAM_min_addr'];     ////////// not sure yet if RAM always starts at 0, or there is an offset (e.g. special registers)
    MaxRAMAddr := MemoryInfo.Values['RAM_max_addr'];

    if Pos('P18', ADeviceName) = 1 then
      BankDiv := 8
    else
    begin
      BankDiv := 7; //P10, P12, P16Fxxx, P16Fxxxx
      if (Length(SeriesNumber) = 2) or (Length(SeriesNumber) = 3) then //this expects that two and three digit series are low RAM devices with a maximum of 4 banks
        MaxRAMAddr := '0x200';
    end;

    MaxAddr := HexToInt(MaxRAMAddr);
    for i := 0 to MaxAddr shr BankDiv - 1 do
    begin
      AStringList.Add('	<BANK>');
      AStringList.Add('		<MIN_ADDR>0x' + IntToHex(i shl BankDiv, 4) + '</MIN_ADDR>');
      AStringList.Add('		<MAX_ADDR>0x' + IntToHex((i + 1) shl BankDiv - 1, 4) + '</MAX_ADDR>');
      AStringList.Add('		<NUMBER>' + IntToStr(i) + '</NUMBER>');
      AStringList.Add('	</BANK>');
    end;

  finally
    MemoryInfo.Free;
  end;
end;


procedure Generate8bitRAMRangeSectionAsXML(AStringList: TStringList; AMemoryInfo: string);
var
  MemoryInfo: TStringList;
  //MinRAMAddr: string;
  MaxRAMAddr: string;
  MaxAddr: Integer;
begin
  MemoryInfo := TStringList.Create;
  try
    MemoryInfo.Text := AMemoryInfo;
    //MinRAMAddr := MemoryInfo.Values['RAM_min_addr'];     ////////// not sure yet if RAM always starts at 0, or there is an offset (e.g. special registers)
    MaxRAMAddr := MemoryInfo.Values['RAM_max_addr'];

    MaxAddr := HexToInt(MaxRAMAddr);
    AStringList.Add('	<RAM>');
    AStringList.Add('		<MIN_ADDR>0x0015</MIN_ADDR>');
    AStringList.Add('		<MAX_ADDR>0x' + IntToHex(MaxAddr - 1, 4) + '</MAX_ADDR>');
    AStringList.Add('	</RAM>');
  finally
    MemoryInfo.Free;
  end;
end;


procedure Generate8bitMaxCallStackValueAsXML(AStringList: TStringList; AMaxCallStack: Integer);
begin
  AStringList.Add('	<CALLSTACK>');
  AStringList.Add('		<MAX>0x' + IntToHex(AMaxCallStack, 1) + '</MAX>');
  AStringList.Add('	</CALLSTACK>');
end;


procedure GenerateBadRAMSectionAsXML(AStringList: TStringList; ABadRAM: string);
var
  ListOfBadRAM: TStringList;
  i: Integer;
  BeginAddr, EndAddr, RAMItem: string;
  SeparatorPos: Integer;
begin
  ListOfBadRAM := TStringList.Create;
  try
    ListOfBadRAM.Text := ABadRAM;

    for i := 0 to ListOfBadRAM.Count - 1 do
    begin
      RAMItem := ListOfBadRAM.Strings[i];
      SeparatorPos := Pos(CBitNamesSeparator, RAMItem);
      BeginAddr := Copy(RAMItem, 1, SeparatorPos - 1);
      EndAddr := Copy(RAMItem, SeparatorPos + Length(CBitNamesSeparator), MaxInt);

      AStringList.Add('	<BADRAM>');
      AStringList.Add('		<MIN_ADDR>' + BeginAddr + '</MIN_ADDR>');
      AStringList.Add('		<MAX_ADDR>' + EndAddr + '</MAX_ADDR>');
      AStringList.Add('	</BADRAM>');
    end;
  finally
    ListOfBadRAM.Free;
  end;
end;


procedure Generate8bitDefaultInterruptAsXML(AStringList: TStringList);
begin
  AStringList.Add('	<IVT>');
  AStringList.Add('		<INT>');
  AStringList.Add('			<ADDRESS>0x0004</ADDRESS>');
  AStringList.Add('			<ILEVEL>0x0000</ILEVEL>');
  AStringList.Add('			<NAME>Interrupt</NAME>');
  AStringList.Add('		</INT>');
  AStringList.Add('	</IVT>');
end;


procedure Generate8bitPriorityInterruptAsXML(AStringList: TStringList);  //PIC18
begin
  AStringList.Add('	<IVT>');
  AStringList.Add('		<INT>');
  AStringList.Add('			<ADDRESS>0x000008</ADDRESS>');
  AStringList.Add('			<ILEVEL>0x0000</ILEVEL>');
  AStringList.Add('			<NAME>High Priority Interrupt</NAME>');
  AStringList.Add('		</INT>');
  AStringList.Add('		<INT>');
  AStringList.Add('			<ADDRESS>0x000018</ADDRESS>');
  AStringList.Add('			<ILEVEL>0x0001</ILEVEL>');
  AStringList.Add('			<NAME>Low Priority Interrupt</NAME>');
  AStringList.Add('		</INT>');
  AStringList.Add('	</IVT>');
end;


//ATagPrefix can be '' or 'M', or 'A"   ('A' for AIVT, 'M' for MIVT)
procedure GenerateNumberedInterruptsFromListAsXML(AStringList: TStringList; AInterruptsList: string; ATagPrefix: string = ''; ANameSuffix: string = '');
var
  i: Integer;
  InterruptName, InterruptValue: string;
  ListOfInterrupts: TStringList;
begin
  ListOfInterrupts := TStringList.Create;
  try
    ListOfInterrupts.Text := AInterruptsList;
    AStringList.Add('	<' + ATagPrefix + 'IVT>');

    for i := 0 to ListOfInterrupts.Count - 1 do
    begin
      InterruptName := ListOfInterrupts.Names[i] + ANameSuffix;
      InterruptValue := ListOfInterrupts.ValueFromIndex[i];

      if Pos('0x', InterruptValue) > 0 then
        InterruptValue := IntToStr(HexToInt(InterruptValue));

      AStringList.Add('		<INT>');
      AStringList.Add('			<VECTOR>' + InterruptValue + '</VECTOR>');
      AStringList.Add('			<NAME>' + InterruptName + '</NAME>');
      AStringList.Add('		</INT>');
    end;

    AStringList.Add('	</' + ATagPrefix + 'IVT>');

  finally
    ListOfInterrupts.Free;
  end;
end;


//ATagPrefix can be '' or 'M', or 'A"   ('A' for AIVT, 'M' for MIVT)
procedure GenerateAddressedInterruptsFromListAsXML(AStringList: TStringList; AInterruptsList: string; ATagPrefix: string = '');
var
  i: Integer;
  InterruptName, InterruptValue: string;
  ListOfInterrupts: TStringList;
begin
  ListOfInterrupts := TStringList.Create;
  try
    ListOfInterrupts.Text := AInterruptsList;
    AStringList.Add('	<' + ATagPrefix + 'IVT>');

    for i := 0 to ListOfInterrupts.Count - 1 do
    begin
      InterruptName := ListOfInterrupts.Names[i];
      InterruptName := StringReplace(InterruptName, 'IVT_ADDR_', '', [rfReplaceAll]);
      InterruptName := StringReplace(InterruptName, 'INTERRUPT', 'Interrupt', [rfReplaceAll]);
      InterruptName := StringReplace(InterruptName, 'AALT', 'Alt', [rfReplaceAll]);

      InterruptValue := ListOfInterrupts.ValueFromIndex[i];

      AStringList.Add('		<INT>');
      AStringList.Add('			<ADDRESS>' + InterruptValue + '</ADDRESS>');
      AStringList.Add('			<NAME>' + InterruptName + '</NAME>');
      AStringList.Add('		</INT>');
    end;

    AStringList.Add('	</' + ATagPrefix + 'IVT>');

  finally
    ListOfInterrupts.Free;
  end;
end;


procedure GeneratePIC32RAMSectionAsXML(AStringList: TStringList; AMemoryInfo: string);
var
  MemoryInfo: TStringList;
  MaxRAMAddr: string;
begin
  MemoryInfo := TStringList.Create;
  try
    MemoryInfo.Text := AMemoryInfo;
    MaxRAMAddr := MemoryInfo.Values['RAM_max_addr'];

    AStringList.Add('	<RAM>');
    AStringList.Add('		<MIN_ADDR>0x00000000</MIN_ADDR>');
    AStringList.Add('		<MAX_ADDR>0x' + IntToHex(HexToInt(MaxRAMAddr) - 1, 8) + '</MAX_ADDR>');
    AStringList.Add('	</RAM>');
  finally
     MemoryInfo.Free;
  end;
end;


procedure GeneratePIC8bitRXSectionAsXML(AStringList: TStringList; ADeviceName: string);
begin
  AStringList.Add('	<!-- stack range-->');
  AStringList.Add('	<RX>');
  AStringList.Add('		<MIN_ADDR>0x0000</MIN_ADDR>');
  AStringList.Add('		<MAX_ADDR>0x0014</MAX_ADDR>');
  AStringList.Add('	</RX>');
end;


procedure GeneratePIC16bitRXSectionAsXML(AStringList: TStringList);
begin
  AStringList.Add('	<!-- stack range-->');
  AStringList.Add('	<RX>');
  AStringList.Add('		<MIN_ADDR>0x0000</MIN_ADDR>');
  AStringList.Add('		<MAX_ADDR>0x001F</MAX_ADDR>');
  AStringList.Add('	</RX>');
end;


procedure GeneratePIC32bitRXSectionAsXML(AStringList: TStringList);
begin
  AStringList.Add('	<!-- stack range-->');
  AStringList.Add('	<RX>');
  AStringList.Add('		<MIN_ADDR>0x0000</MIN_ADDR>');
  AStringList.Add('		<MAX_ADDR>0x007F</MAX_ADDR>');
  AStringList.Add('	</RX>');
end;


procedure GeneratePIC32BootSectionAsXML(AStringList: TStringList; AMemoryInfo, ADeviceName: string);
var
  MemoryInfo: TStringList;
  BootMinAddr, BootMaxAddr: string;
  LowerBootAliasMinAddr1, LowerBootAliasMaxAddr1: string;
  LowerBootAliasMinAddr2, LowerBootAliasMaxAddr2: string;
  UpperBootAliasMinAddr, UpperBootAliasMaxAddr: string;
begin
  MemoryInfo := TStringList.Create;
  try
    MemoryInfo.Text := AMemoryInfo;

    if (Pos('P32MX', ADeviceName) = 1) or
       (Pos('P32MM', ADeviceName) = 1) or
       (Pos('P32CM', ADeviceName) = 1) or
       (Pos('P32CX', ADeviceName) = 1) then
    begin
      BootMinAddr := MemoryInfo.Values['bootconfig_min_addr'];
      BootMaxAddr := MemoryInfo.Values['bootconfig_max_addr'];

      AStringList.Add('	<BOOTROM>');
      AStringList.Add('		<MIN_ADDR>' + BootMinAddr + '</MIN_ADDR>');
      AStringList.Add('		<MAX_ADDR>' + BootMaxAddr + '</MAX_ADDR>');
      AStringList.Add('	</BOOTROM>');
    end
    else
    begin
      LowerBootAliasMinAddr1 := MemoryInfo.Values['lowerbootalias_min_addr'];
      LowerBootAliasMaxAddr1 := MemoryInfo.Values['lowerbootalias_max_addr'];
      LowerBootAliasMinAddr2 := MemoryInfo.Values['lowerbootaliaslastpage_min_addr'];
      LowerBootAliasMaxAddr2 := MemoryInfo.Values['lowerbootaliaslastpage_max_addr'];
      UpperBootAliasMinAddr := MemoryInfo.Values['upperbootalias_min_addr'];
      UpperBootAliasMaxAddr := MemoryInfo.Values['upperbootalias_max_addr'];

      AStringList.Add('	<!-- Lower Boot Alias-->');
      AStringList.Add('	<BOOTROM>');
      AStringList.Add('		<MIN_ADDR>' + LowerBootAliasMinAddr1 + '</MIN_ADDR>');
      AStringList.Add('		<MAX_ADDR>' + LowerBootAliasMaxAddr1 + '</MAX_ADDR>');
      AStringList.Add('	</BOOTROM>');
      AStringList.Add('	<BOOTROM>');
      AStringList.Add('		<MIN_ADDR>' + LowerBootAliasMinAddr2 + '</MIN_ADDR>');
      AStringList.Add('		<MAX_ADDR>' + LowerBootAliasMaxAddr2 + '</MAX_ADDR>');
      AStringList.Add('	</BOOTROM>');

      AStringList.Add('	<!-- Upper Boot Alias-->');
      AStringList.Add('	<BOOTROM>');
      AStringList.Add('		<MIN_ADDR>' + UpperBootAliasMinAddr + '</MIN_ADDR>');
      AStringList.Add('		<MAX_ADDR>' + UpperBootAliasMaxAddr + '</MAX_ADDR>');
      AStringList.Add('	</BOOTROM>');
    end;
  finally
     MemoryInfo.Free;
  end;
end;



procedure GenerateCFGSectionAsXML(AStringList: TStringList; AInDefPlugin: PInDefPlugin; ACurrentArchitecture: TArcBitSizeType);
const
  CFormattingZeroCount: array[TArcBitSizeType] of Integer = (1, 8, 8);
  CFormattingZeroCount2: array[TArcBitSizeType] of Integer = (2, 8, 8); //two digits on 8-bit
var
  i, j, k: Integer;
  CFGBitCount, CFGBitFieldCount, CFGSettingsCount: Integer;
  CFGBitInfo: TCFGBitRetRec;
  CFGBitFieldInfo: TFieldRetRec;
  CFGBitFieldSettings: TSetting;
begin
  AStringList.Add('	<CFG>');
  AStringList.Add('		<CFGBITS>');

  CFGBitCount := AInDefPlugin^.GetCFGBitCount;
  AStringList.Add('			<COUNT>' + IntToStr(CFGBitCount) + '</COUNT>');

  for i := 0 to CFGBitCount - 1 do
  begin
    AInDefPlugin^.GetCFGBitInfo(i, CFGBitInfo);

    AStringList.Add('			<CFGBITS' + IntToStr(i) + '>');
    AStringList.Add('				<SKEY>' + CFGBitInfo.SKEY + '</SKEY>');
    AStringList.Add('				<WADDR>$' + IntToHex(CFGBitInfo.WADDR, CFormattingZeroCount[ACurrentArchitecture]) + '</WADDR>');
    AStringList.Add('				<WUNUSED>$' + IntToHex(CFGBitInfo.WUNUSED, CFormattingZeroCount2[ACurrentArchitecture]) + '</WUNUSED>');

    if CFGBitInfo.DEFVALUE <> '' then
      AStringList.Add('				<DEFVALUE>$' + IntToHex(HexToInt(CFGBitInfo.DEFVALUE), 2) + '</DEFVALUE>');
    AStringList.Add('				<FIELD>');

    CFGBitFieldCount := CFGBitInfo.FIELD_Len; //InDefPlugin^.GetCFGBitFieldCount(i);
    AStringList.Add('					<COUNT>' + IntToStr(CFGBitFieldCount) + '</COUNT>');

    for j := 0 to CFGBitFieldCount - 1 do
    begin
      AInDefPlugin^.GetCFGBitFieldInfo(i, j, CFGBitFieldInfo);

      AStringList.Add('					<FIELD' + IntToStr(j) + '>');
      AStringList.Add('						<SKEY>' + CFGBitFieldInfo.SKEY + '</SKEY>');
      AStringList.Add('						<WMASK>$' + IntToHex(CFGBitFieldInfo.WMASK, CFormattingZeroCount[ACurrentArchitecture]) + '</WMASK>');
      AStringList.Add('						<SDESC>' + CFGBitFieldInfo.SDESC + '</SDESC>');
      AStringList.Add('						<WINIT>$' + IntToHex(CFGBitFieldInfo.WINIT, CFormattingZeroCount[ACurrentArchitecture]) + '</WINIT>');

      if CFGBitFieldInfo.SFLAGS <> '' then
        AStringList.Add('						<SFLAGS>' + CFGBitFieldInfo.SFLAGS + '</SFLAGS>')
      else
        AStringList.Add('						<SFLAGS/>');

      AStringList.Add('						<WMIN>$' + IntToHex(CFGBitFieldInfo.WMIN, 8) + '</WMIN>');
      AStringList.Add('						<WFUSEADDR>$' + IntToHex(CFGBitFieldInfo.WMIN, 8) + '</WFUSEADDR>');
      AStringList.Add('						<WFUSEMASK>$' + IntToHex(CFGBitFieldInfo.WMIN, 8) + '</WFUSEMASK>');
      AStringList.Add('						<SETTING>');

      CFGSettingsCount := CFGBitFieldInfo.SETTING_Len;

      AStringList.Add('							<COUNT>'  + IntToStr(CFGSettingsCount) + '</COUNT>');

      for k := 0 to CFGSettingsCount - 1 do
      begin
        AInDefPlugin^.GetCFGBitSettingInfo(i, j, k, CFGBitFieldSettings);

        AStringList.Add('							<SETTING' + IntToStr(k) + '>');
        AStringList.Add('								<WREQ>$' + IntToHex(CFGBitFieldSettings.WREQ, CFormattingZeroCount[ACurrentArchitecture]) + '</WREQ>');
        AStringList.Add('								<WVALUE>$' + IntToHex(CFGBitFieldSettings.WVALUE, CFormattingZeroCount[ACurrentArchitecture]) + '</WVALUE>');
        AStringList.Add('								<SDESC>' + CFGBitFieldSettings.SDESC + '</SDESC>');
        AStringList.Add('							</SETTING' + IntToStr(k) + '>');
      end;

      AStringList.Add('						</SETTING>');

      AStringList.Add('					</FIELD' + IntToStr(j) + '>');
    end;

    AStringList.Add('				</FIELD>');
    AStringList.Add('			</CFGBITS' + IntToStr(i) + '>');
  end;

  AStringList.Add('		</CFGBITS>');
  AStringList.Add('	</CFG>');
end;


//returns True if device is found and lists are generated
function GetListOfLibrariesFromMdgLibFile(AMdgLibFileName, AFullDeviceName: string; AListOfLibNames, AListOfLibAliases, AListOfLibTypes, AListOfLibPackageNames: TStringList): Boolean;
const
  CCategoryPrefix = 'Cat.'; //used in project files, to identify categories    ----------- maybe it should be moved to some common file, because it is shared with LibSel tool
  CLibSet{: Char} = '1';  //----------- maybe it should be moved to some common file, because it is shared with LibSel tool
var
  Ini: TMemIniFile;
  AllLibraries, IniSections: TStringList;
  LibSel: string; // a.k.a. library usage
  i: Integer;
  LibName: string;
begin
  Result := False;

  if not FileExists(AMdgLibFileName) then
  begin
    AListOfLibNames.Add('File not found:  ' + AMdgLibFileName);
    AListOfLibAliases.Add('Device: ' +  AFullDeviceName);
    AListOfLibTypes.Add('');
    AListOfLibPackageNames.Add('');
    Exit;
  end;

  Ini := TMemIniFile.Create(AMdgLibFileName);
  try
    AllLibraries := TStringList.Create;
    try
      Ini.ReadSection('Libraries', AllLibraries);

      IniSections := TStringList.Create;
      try
        Ini.ReadSections(IniSections);
        for i := IniSections.Count - 1 downto 0 do
          if Pos(CCategoryPrefix, IniSections.Strings[i]) <> 1 then
            IniSections.Delete(i); //remove '[Libraries]' and '[LibraryTypes]'

        for i := 0 to IniSections.Count - 1 do
        begin
          LibSel := Ini.ReadString(IniSections.Strings[i], AFullDeviceName, '');
          if LibSel <> '' then
          begin
            Result := True;
            Break;
          end;
        end;

        if Result then
        begin
          for i := 1 to Length(LibSel) do
            if LibSel[i] = CLibSet then
            begin
              LibName := AllLibraries.Strings[i - 1];
              AListOfLibNames.Add(LibName);
              AListOfLibAliases.Add(Ini.ReadString('Libraries', LibName, ''));
              AListOfLibTypes.Add(Ini.ReadString('LibraryTypes', LibName, ''));
              AListOfLibPackageNames.Add(Ini.ReadString('LibraryPackageNames', LibName, ''));
            end;
        end
        else  //display some debugging message
          AListOfLibNames.Add('Categories: ' + LineEnding + IniSections.Text);

      finally
        IniSections.Free;
      end;
    finally
       AllLibraries.Free;
    end;
  finally
    Ini.Free;
  end;
end;


procedure GenerateLIBRARIESSectionAsXML(AStringList: TStringList; ADeviceName, ADeviceNamePrefix: string; ACurrentArchitecture: TArcBitSizeType; ALanguage: TOutputLanguage; var ALibMatrix: TLibMatrixArr);
var
  FullDeviceName: string;
  ListOfLibNames, ListOfLibAliases, ListOfALibTypes, ListOfLibPackageNames: TStringList;
  i: Integer;
  DeviceFound: Boolean;
begin
  FullDeviceName := ADeviceName;
  if Copy(FullDeviceName, 1, 1) = 'P' then    //PIC or DSPIC
  begin
    Delete(FullDeviceName, 1, 1);
    FullDeviceName := ADeviceNamePrefix + FullDeviceName;
  end;

  ListOfLibNames := TStringList.Create;
  ListOfLibAliases := TStringList.Create;
  ListOfALibTypes := TStringList.Create;
  ListOfLibPackageNames := TStringList.Create;
  try
    AStringList.Add('	<LIBRARIES>');

    DeviceFound := False;
    for i := 0 to Length(ALibMatrix) - 1 do
      if (ALibMatrix[i].Language = ALanguage) and (ALibMatrix[i].ArchitectureBitSize = ACurrentArchitecture) then
        if GetListOfLibrariesFromMdgLibFile(ALibMatrix[i].FileName, FullDeviceName, ListOfLibNames, ListOfLibAliases, ListOfALibTypes, ListOfLibPackageNames) then
        begin
          DeviceFound := True;
          Break;       //It is expected that a device will not be found in two mdglib files, of the same language and bitsize. For 8-bit PICs, it is better to have all devices in a single .mdglib file.
        end;

    if DeviceFound then
    begin
      for i := 0 to ListOfLibNames.Count - 1 do
      begin
        AStringList.Add('		<LIB>');
        AStringList.Add('			<ALIAS>' + ListOfLibAliases.Strings[i] + '</ALIAS>');
        AStringList.Add('			<FILE>' + ListOfLibNames.Strings[i] + '</FILE>');
        AStringList.Add('			<TYPE>' + ListOfALibTypes.Strings[i] + '</TYPE>');

        if ListOfLibPackageNames.Strings[i] <> '' then
          AStringList.Add('			<PACKAGE_NAME>' + ListOfLibPackageNames.Strings[i] + '</PACKAGE_NAME>');

        AStringList.Add('		</LIB>');
      end;
    end
    else
    begin
      AStringList.Add('		<!-- no libraries found for ' + FullDeviceName + ' -->');
      if ListOfLibAliases.Count > 0 then
        AStringList.Add('		<!-- ' + ListOfLibAliases.Text + ' -->');
    end;

    AStringList.Add('	</LIBRARIES>');
  finally
    ListOfLibNames.Free;
    ListOfLibAliases.Free;
    ListOfALibTypes.Free;
    ListOfLibPackageNames.Free;
  end;
end;


procedure GenerateEEPROMSectionAsXML(AStringList: TStringList; AMemoryInfo: string);
var
  MemoryInfo: TStringList;
  MinAddr, MaxAddr: string;
begin
  MemoryInfo := TStringList.Create;
  try
    MemoryInfo.Text := AMemoryInfo;
    MinAddr := MemoryInfo.Values['EEPROM_min_addr'];
    MaxAddr := MemoryInfo.Values['EEPROM_max_addr'];

    if (MinAddr <> '') and (MaxAddr <> '') then
    begin
      AStringList.Add('	<EEPROM>');
      AStringList.Add('		<MIN_ADDR>' + MinAddr + '</MIN_ADDR>');
      AStringList.Add('		<MAX_ADDR>' + MaxAddr + '</MAX_ADDR>');
      AStringList.Add('	</EEPROM>');
    end;
  finally
    MemoryInfo.Free;
  end;
end;


procedure GenerateACCESSBANKSectionAsXML(AStringList: TStringList; AMemoryInfo: string);
var
  MemoryInfo: TStringList;
  AccessBank, {LowMinAddr, LowMaxAddr, HighMinAddr, HighMaxAddr,} GPREndAddr: string;
begin
  MemoryInfo := TStringList.Create;
  try
    MemoryInfo.Text := AMemoryInfo;

    AccessBank := MemoryInfo.Values['AccessBank'];

    if AccessBank = '' then  //not all devices have this information
      Exit;

    //LowMinAddr := MemoryInfo.Values['AccessBank_LowMinAddr'];
    //LowMaxAddr := MemoryInfo.Values['AccessBank_LowMaxAddr'];
    //HighMinAddr := MemoryInfo.Values['AccessBank_HighMinAddr'];
    //HighMaxAddr := MemoryInfo.Values['AccessBank_HighMaxAddr'];
    GPREndAddr := MemoryInfo.Values['AccessBank_GPREndAddr'];

    //if (LowMinAddr = '') and (LowMaxAddr = '') then
      AStringList.Add('	<ACCESSBANK>' + AccessBank + '</ACCESSBANK>');
    //else
    //begin
    //  AStringList.Add('	<!--ACCESSBANK>' + AccessBank + '</ACCESSBANK-->');
    //  AStringList.Add('	<ACCESSBANK>');
    //  AStringList.Add('		<LOW>');
    //  AStringList.Add('			<MIN_ADDR>' + LowMinAddr + '</MIN_ADDR>');
    //  AStringList.Add('			<MAX_ADDR>' + LowMaxAddr + '</MAX_ADDR>');
    //  AStringList.Add('		</LOW>');
    //  AStringList.Add('		<HIGH>');
    //  AStringList.Add('			<MIN_ADDR>' + HighMinAddr + '</MIN_ADDR>');
    //  AStringList.Add('			<MAX_ADDR>' + HighMaxAddr + '</MAX_ADDR>');
    //  AStringList.Add('		</HIGH>');
    //  AStringList.Add('	</ACCESSBANK>');
    //end;

    AStringList.Add('	<GPREND>' + GPREndAddr + '</GPREND>')
  finally
    MemoryInfo.Free;
  end;
end;


procedure Generate32bitCFGREGAsXML(AStringList: TStringList; ADevRAMInfo: TDevRAMInfo);
begin
  AStringList.Add('	<CFGREG>');
  AStringList.Add('		<MIN_ADDR>0x' + IntToHex(ADevRAMInfo.MinCFGAddr xor $A0000000, 8) + '</MIN_ADDR>');
  AStringList.Add('		<MAX_ADDR>0x' + IntToHex(ADevRAMInfo.MaxCFGAddr xor $A0000000, 8) + '</MAX_ADDR>');
  AStringList.Add('	</CFGREG>');
end;


function IndexOfNext32bitSFRFromTheSameInterval(AStartIndex: Integer; ADevRAMInfo: TDevRAMInfo; out AStartAddress, ANextAddress: Int64): Integer;
var
  i: Integer;
  RegExt: string;
  CurrentAddress: Int64;
begin
  Result := AStartIndex;
  AStartAddress := HexToInt(ADevRAMInfo.Addresses.Strings[AStartIndex]);

  for i := AStartIndex to ADevRAMInfo.SFRNames.Count - 2 do
  begin
    CurrentAddress := HexToInt(ADevRAMInfo.Addresses.Strings[i]);
    ANextAddress := HexToInt(ADevRAMInfo.Addresses.Strings[i + 1]);
    RegExt := ADevRAMInfo.RegExtensions.Strings[i];

    if ANextAddress - CurrentAddress = $4 then
      Continue;

    if (RegExt = '- - -') then
    begin
      Result := i + 1;
      ANextAddress := CurrentAddress + $3;
      Exit;
    end
    else
      if ANextAddress - CurrentAddress > $10 then
      begin
        Result := i + 1;
        ANextAddress := CurrentAddress + $F;
        Exit;
      end ;
  end;

  Result := ADevRAMInfo.SFRNames.Count - 1;
  ANextAddress := HexToInt(ADevRAMInfo.Addresses.Strings[Result]);

  if ADevRAMInfo.RegExtensions.Strings[Result] = '- - -' then
    ANextAddress := ANextAddress + $3
  else
    ANextAddress := ANextAddress + $F;
end;


procedure Generate32bitSFRIntervalsAsXML(AStringList: TStringList; ADevRAMInfo: TDevRAMInfo);
var
  i, NextIndex: Integer;
  StartAddress, NextAddress: Int64;
begin
  AStringList.Add('	<SFR>');

  i := 0;
  repeat
    NextIndex := IndexOfNext32bitSFRFromTheSameInterval(i, ADevRAMInfo, StartAddress, NextAddress);

    if NextIndex = i then
      Inc(i)
    else
      i := NextIndex;

    StartAddress := StartAddress xor $A0000000;
    NextAddress := NextAddress xor $A0000000;

    AStringList.Add('		<SCOPE>');
    AStringList.Add('			<MIN_ADDR>0x' + IntToHex(StartAddress, 8) + '</MIN_ADDR>');
    AStringList.Add('			<MAX_ADDR>0x' + IntToHex(NextAddress, 8) + '</MAX_ADDR>');
    AStringList.Add('		</SCOPE>');
  until i >= ADevRAMInfo.SFRNames.Count - 1;

  AStringList.Add('	</SFR>');
end;


procedure Generate16bitSFRRangeSectionAsXML(AStringList: TStringList; AMemoryInfo: string);
var
  MemoryInfo: TStringList;
  MaxAddr: string;
begin
  MemoryInfo := TStringList.Create;
  try
    MemoryInfo.Text := AMemoryInfo;
    MaxAddr := MemoryInfo.Values['SFR_max_addr'];

    if MaxAddr <> '' then
    begin
      AStringList.Add('	<SFR>');
      AStringList.Add('		<MIN_ADDR>0x0020</MIN_ADDR>');
      AStringList.Add('		<MAX_ADDR>' + MaxAddr + '</MAX_ADDR>');
      AStringList.Add('	</SFR>');
    end;
  finally
    MemoryInfo.Free;
  end;
end;


procedure Generate16bitMemoryInfoSectionsAsXML(AStringList: TStringList; AMemoryInfo: string);
var
  MemoryInfo: TStringList;
  C__XRAM_RAM_START: string;
  C__XRAM_RAM_max: string;
  C__YRAM_RAM_START: string;
  C__YRAM_RAM_max: string;
  C__DMA_RAM_START: string;
  C__DMA_RAM_max: string;
begin
  MemoryInfo := TStringList.Create;
  try
    MemoryInfo.Text := AMemoryInfo;
    C__XRAM_RAM_START := MemoryInfo.Values['__XRAM_RAM_START'];
    C__XRAM_RAM_max := MemoryInfo.Values['__XRAM_RAM_max_addr'];
    C__YRAM_RAM_START := MemoryInfo.Values['__YRAM_RAM_START'];
    C__YRAM_RAM_max := MemoryInfo.Values['__YRAM_RAM_max_addr'];
    C__DMA_RAM_START := MemoryInfo.Values['__DMA_RAM_START'];
    C__DMA_RAM_max := MemoryInfo.Values['__DMA_RAM_max_addr'];

    if C__XRAM_RAM_START <> '' then
    begin
      AStringList.Add('	<XRAM>');
      AStringList.Add('		<MIN_ADDR>' + C__XRAM_RAM_START + '</MIN_ADDR>');
      AStringList.Add('		<MAX_ADDR>' + C__XRAM_RAM_max + '</MAX_ADDR>');
      AStringList.Add('	</XRAM>');
    end;

    if C__YRAM_RAM_START <> '' then
    begin
      AStringList.Add('	<YRAM>');
      AStringList.Add('		<MIN_ADDR>' + C__YRAM_RAM_START + '</MIN_ADDR>');
      AStringList.Add('		<MAX_ADDR>' + C__YRAM_RAM_max + '</MAX_ADDR>');
      AStringList.Add('	</YRAM>');
    end;

    if C__DMA_RAM_START <> '' then
    begin
      AStringList.Add('	<DMA>');
      AStringList.Add('		<MIN_ADDR>' + C__DMA_RAM_START + '</MIN_ADDR>');
      AStringList.Add('		<MAX_ADDR>' + C__DMA_RAM_max + '</MAX_ADDR>');
      AStringList.Add('	</DMA>');
    end;
  finally
    MemoryInfo.Free;
  end;
end;


procedure GenerateMlk(AStringList: TStringList; AInDefPlugin: PInDefPlugin; AInPlugin: PInPlugin; ADevRAMInfo: TDevRAMInfo; ADeviceName, ADeviceNamePrefix: string; ACurrentArchitecture: TArcBitSizeType; ALanguage: TOutputLanguage; var ALibMatrix: TLibMatrixArr; AGenerateFullContent: Boolean = True);
var
  MemoryInfo: string;
  BadRAM: string;
  Interrupts: string;
  AccessBankInfo: string;
  SeriesNumber: string;
  AddUnmarkedEndpoints: Boolean;
begin
  AInDefPlugin^.LoadCFGBits;
  try
    AStringList.Add('<?xml version="1.0"?>');
    AStringList.Add('<MCU>');
    AStringList.Add('	<DEVICE_NAME>' + ADeviceName + '</DEVICE_NAME>');

    MemoryInfo := AInDefPlugin^.GetMemoryInfo;
    GenerateROMSectionAsXML(AStringList, MemoryInfo);

    if AGenerateFullContent then
    begin
      GenerateVDDSectionAsXML(AStringList, AInDefPlugin^.GetVoltages);
      AStringList.Add('	<SOCKET>1</SOCKET>'); //////////////////// this can also be 2 or 3.
    end;

    if AGenerateFullContent then
    begin
      SeriesNumber := GetDeviceSeriesNumber(ADeviceName);

      if ACurrentArchitecture = abs8bit then
      begin
        AStringList.Add('	<!-- RAM BANKS. -->');
        Generate8bitRAMSectionAsXML(AStringList, MemoryInfo, ADeviceName, SeriesNumber);
        AStringList.Add('	<!-- CALL stack limitations -->');

        Generate8bitMaxCallStackValueAsXML(AStringList, AInDefPlugin^.GetMaxCallStack);
      end;


      if ACurrentArchitecture in [abs8bit, abs16bit]  then
      begin
        AStringList.Add('	<!-- badram limitations -->');
        AddUnmarkedEndpoints := (Length(SeriesNumber) = 2) or (Length(SeriesNumber) = 3);
        BadRAM := AInDefPlugin^.GetBadRAM(AddUnmarkedEndpoints);
        GenerateBadRAMSectionAsXML(AStringList, BadRAM);
        //memLog.Lines.Add('Plugin log: ' + AInDefPlugin^.GetLogContent);
      end;
    end;


    if ACurrentArchitecture = abs8bit then
    begin
      if AGenerateFullContent then
      begin
        Interrupts := AInPlugin^.GetListOfInterrupts(False, True);
        AStringList.Add('	<!-- interrupt vector table. -->');
        if (Pos('P10', ADeviceName) = 1) or
           (Pos('P12', ADeviceName) = 1) or
           (Pos('P16', ADeviceName) = 1) then
          Generate8bitDefaultInterruptAsXML(AStringList)
        else
          if Pos('P18', ADeviceName) = 1 then
          begin
            Generate8bitPriorityInterruptAsXML(AStringList);

            if Pos(CNoContent, Copy(Interrupts, 1, 20)) = 0 then //at least a CRLF
              GenerateNumberedInterruptsFromListAsXML(AStringList, Interrupts, 'M');
          end;

        GenerateEEPROMSectionAsXML(AStringList, MemoryInfo);

        //MAPPEDMEMORY   //PIC16F1xxxx

        AccessBankInfo := AInDefPlugin^.GetAccessBank;
        GenerateACCESSBANKSectionAsXML(AStringList, AccessBankInfo);
        GeneratePIC8bitRXSectionAsXML(AStringList, ADeviceName);
      end;

      Generate8bitRAMRangeSectionAsXML(AStringList, MemoryInfo);
    end;

    if ACurrentArchitecture = abs16bit then
    begin
      if AGenerateFullContent then
      begin
        Interrupts := AInPlugin^.GetListOfInterrupts(False, False);
        AStringList.Add('	<!-- Primary interrupt vector table. -->');
        GenerateAddressedInterruptsFromListAsXML(AStringList, Interrupts);

        Interrupts := AInPlugin^.GetListOfInterrupts(True, False); //True means AIVT
        if Pos(CNoContent, Copy(Interrupts, 1, 20)) = 0 then //at least a CRLF
        begin
          AStringList.Add('	<!-- Alternate interrupt vector table. -->');
          GenerateAddressedInterruptsFromListAsXML(AStringList, Interrupts, 'A');
        end;

        GenerateEEPROMSectionAsXML(AStringList, MemoryInfo);

        GeneratePIC16bitRXSectionAsXML(AStringList);
        Generate16bitSFRRangeSectionAsXML(AStringList, MemoryInfo);
      end;

      Generate16bitMemoryInfoSectionsAsXML(AStringList, MemoryInfo);
      AStringList.Add('	<FCY>' + GetOscPerCycle(ADevRAMInfo.CurrentInstructionSet) + '</FCY>');
    end;

    if ACurrentArchitecture = abs32bit then
    begin
      GeneratePIC32RAMSectionAsXML(AStringList, MemoryInfo);

      if AGenerateFullContent then
      begin
        //better search for "edc:FPU" tag in *.PIC files
        if (Pos('P32MK', ADeviceName) > 0) or           //////////// eventually, there might be a future PIC32MK series without FPU
           ((Pos('P32MZ', ADeviceName) > 0) and (Pos('EF', ADeviceName) > 0)) then
          AStringList.Add('	<CORE>MICROAPTIV_FP</CORE>')   //MICROAPTIV_F without "E"
        else
          if (Pos('P32MX33', ADeviceName) > 0) or
             (Pos('P32MX35', ADeviceName) > 0) or
             (Pos('P32MX37', ADeviceName) > 0) or
             (Pos('P32MX43', ADeviceName) > 0) or
             (Pos('P32MX45', ADeviceName) > 0) or
             (Pos('P32MX47', ADeviceName) > 0) then
            AStringList.Add('	<CORE>MICROAPTIVE</CORE>');    //MICROAPTIVE with an "E"

        GeneratePIC32bitRXSectionAsXML(AStringList); //all "supported" PIC32 device have the same stack range: 0x0000 to 0x007F
      end; //AGenerateFullContent

      GeneratePIC32BootSectionAsXML(AStringList, MemoryInfo, ADeviceName);
      Generate32bitCFGREGAsXML(AStringList, ADevRAMInfo);

      if AGenerateFullContent then
      begin
        Generate32bitSFRIntervalsAsXML(AStringList, ADevRAMInfo);

        Interrupts := AInPlugin^.GetListOfInterrupts(False, True);
        if Pos(CNoContent, Copy(Interrupts, 1, 20)) = 0 then //at least a CRLF
          GenerateNumberedInterruptsFromListAsXML(AStringList, Interrupts, '', '_VECTOR');

        GenerateEEPROMSectionAsXML(AStringList, MemoryInfo);  //no PIC32 has EEPROM so far, but this is here for possible future devices
      end;
    end;

    if AGenerateFullContent then
    begin
      //Remaining ToDo: /////////////////////////////////////////
      //ICD
      //CODEGRIP_ICD
      //PROG_OPTIONS

      GenerateLIBRARIESSectionAsXML(AStringList, ADeviceName, ADeviceNamePrefix, ACurrentArchitecture, ALanguage, ALibMatrix);
      GenerateCFGSectionAsXML(AStringList, AInDefPlugin, ACurrentArchitecture);
    end;

    AStringList.Add('</MCU>');
  finally
    AInDefPlugin^.ReleaseCFGBits;
  end;
end;


//==========================================================

procedure GenerateMemRangesSectionAsStat(AStringList: TStringList; AMemoryInfo, ADeviceName: string);
var
  MemoryInfo: TStringList;
  MinExtFlashAddr: string;
begin
  MemoryInfo := TStringList.Create;
  try
    MemoryInfo.Text := AMemoryInfo;
    MinExtFlashAddr := MemoryInfo.Values['__EXTFLASH_min_addr'];

    AStringList.Add('ROM_RangeCount=1');
    AStringList.Add('RAM_RangeCount=1');

    if (Pos('P32CM', ADeviceName) = 1) or
       (Pos('P32CX', ADeviceName) = 1) then
      AStringList.Add('BOOTROM_RangeCount=0')
    else
      if (Pos('P32MX', ADeviceName) = 1) or
         (Pos('P32MM', ADeviceName) = 1) or
         (Pos('P32CM', ADeviceName) = 1) or
         (Pos('P32CX', ADeviceName) = 1) then
        AStringList.Add('BOOTROM_RangeCount=1')
      else
        AStringList.Add('BOOTROM_RangeCount=3');

    AStringList.Add('CFG_RangeCount=1');

    if MinExtFlashAddr <> '' then
      AStringList.Add('EXTROM_RangeCount=1');
  finally
    MemoryInfo.Free;
  end;
end;


procedure GenerateROMSectionAsStat(AStringList: TStringList; AMemoryInfo: string);
var
  MemoryInfo: TStringList;
  MinFlashAddr, MaxFlashAddr: string;
  MinExtFlashAddr, MaxExtFlashAddr: string;
begin
  MemoryInfo := TStringList.Create;
  try
    MemoryInfo.Text := AMemoryInfo;
    MinFlashAddr := MemoryInfo.Values['__FLASH_min_addr'];
    MaxFlashAddr := MemoryInfo.Values['__FLASH_max_addr'];
    MinExtFlashAddr := MemoryInfo.Values['__EXTFLASH_min_addr'];
    MaxExtFlashAddr := MemoryInfo.Values['__EXTFLASH_max_addr'];

    AStringList.Add('ROM_Min=0x' + IntToHex(HexToInt(MinFlashAddr), 8));
    AStringList.Add('ROM_Max=0x' + IntToHex(HexToInt(MaxFlashAddr) - 1, 8));

    if MinExtFlashAddr <> '' then
    begin
      AStringList.Add('EXTROM_Min=' + MinExtFlashAddr);
      AStringList.Add('EXTROM_Max=0x' + IntToHex(HexToInt(MaxExtFlashAddr) - 1, 8));
    end;
  finally
    MemoryInfo.Free;
  end;
end;


procedure GeneratePIC32RAMSectionAsStat(AStringList: TStringList; AMemoryInfo: string);
var
  MemoryInfo: TStringList;
  MaxRAMAddr: string;
begin
  MemoryInfo := TStringList.Create;
  try
    MemoryInfo.Text := AMemoryInfo;
    MaxRAMAddr := MemoryInfo.Values['RAM_max_addr'];

    AStringList.Add('RAM_Min=0x00000000');
    AStringList.Add('RAM_Max=0x' + IntToHex(HexToInt(MaxRAMAddr) - 1, 8));
  finally
     MemoryInfo.Free;
  end;
end;


procedure GeneratePIC32BootSectionAsStat(AStringList: TStringList; AMemoryInfo, ADeviceName: string);
var
  MemoryInfo: TStringList;
  BootMinAddr, BootMaxAddr: string;
  LowerBootAliasMinAddr1, LowerBootAliasMaxAddr1: string;
  LowerBootAliasMinAddr2, LowerBootAliasMaxAddr2: string;
  UpperBootAliasMinAddr, UpperBootAliasMaxAddr: string;
begin
  MemoryInfo := TStringList.Create;
  try
    MemoryInfo.Text := AMemoryInfo;

    if (Pos('P32MX', ADeviceName) = 1) or
       (Pos('P32MM', ADeviceName) = 1) or
       (Pos('P32CM', ADeviceName) = 1) or
       (Pos('P32CX', ADeviceName) = 1) then
    begin
      BootMinAddr := MemoryInfo.Values['bootconfig_min_addr'];
      BootMaxAddr := MemoryInfo.Values['bootconfig_max_addr'];

      AStringList.Add('BOOTROM_Min=0x' + IntToHex(HexToInt(BootMinAddr), 8));
      AStringList.Add('BOOTROM_Max=0x' + IntToHex(HexToInt(BootMaxAddr), 8));
    end
    else
    begin
      LowerBootAliasMinAddr1 := MemoryInfo.Values['lowerbootalias_min_addr'];
      LowerBootAliasMaxAddr1 := MemoryInfo.Values['lowerbootalias_max_addr'];
      LowerBootAliasMinAddr2 := MemoryInfo.Values['lowerbootaliaslastpage_min_addr'];
      LowerBootAliasMaxAddr2 := MemoryInfo.Values['lowerbootaliaslastpage_max_addr'];
      UpperBootAliasMinAddr := MemoryInfo.Values['upperbootalias_min_addr'];
      UpperBootAliasMaxAddr := MemoryInfo.Values['upperbootalias_max_addr'];

      AStringList.Add('BOOTROM_Min_0=0x' + IntToHex(HexToInt(LowerBootAliasMinAddr1), 8));
      AStringList.Add('BOOTROM_Max_0=0x' + IntToHex(HexToInt(LowerBootAliasMaxAddr1), 8));
      AStringList.Add('BOOTROM_Min_1=0x' + IntToHex(HexToInt(LowerBootAliasMinAddr2), 8));
      AStringList.Add('BOOTROM_Max_1=0x' + IntToHex(HexToInt(LowerBootAliasMaxAddr2), 8));
      AStringList.Add('BOOTROM_Min_2=0x' + IntToHex(HexToInt(UpperBootAliasMinAddr), 8));
      AStringList.Add('BOOTROM_Max_2=0x' + IntToHex(HexToInt(UpperBootAliasMaxAddr), 8));
    end;
  finally
     MemoryInfo.Free;
  end;
end;



procedure Generate32bitCFGREGAsStat(AStringList: TStringList; ADevRAMInfo: TDevRAMInfo);
begin
  AStringList.Add('CFGREG_Min=0x' + IntToHex(ADevRAMInfo.MinCFGAddr xor $A0000000, 8));
  AStringList.Add('CFGREG_Max=0x' + IntToHex(ADevRAMInfo.MaxCFGAddr xor $A0000000, 8));
end;




procedure GenerateStat(AStringList: TStringList; AInDefPlugin: PInDefPlugin; AInPlugin: PInPlugin; ADevRAMInfo: TDevRAMInfo; ADeviceName, ADeviceNamePrefix: string; ACurrentArchitecture: TArcBitSizeType; ALanguage: TOutputLanguage; var ALibMatrix: TLibMatrixArr; AGenerateFullContent: Boolean = True);
var
  MemoryInfo, FullDeviceName: string;
begin
  FullDeviceName := ADeviceName;
  if (Pos('P32', ADeviceName) = 1) or
     (Pos('P33', ADeviceName) = 1) or
     (Pos('P30', ADeviceName) = 1) or
     (Pos('P24', ADeviceName) = 1) or
     (Pos('P18', ADeviceName) = 1) or
     (Pos('P16', ADeviceName) = 1) or
     (Pos('P12', ADeviceName) = 1) or
     (Pos('P10', ADeviceName) = 1) then
  begin
    Delete(FullDeviceName, 1, 1);
    FullDeviceName := 'PIC' + FullDeviceName;
  end;

  MemoryInfo := AInDefPlugin^.GetMemoryInfo;

  AStringList.Add('[' + FullDeviceName + ']');
  GenerateMemRangesSectionAsStat(AStringList, MemoryInfo, ADeviceName);
  GenerateROMSectionAsStat(AStringList, MemoryInfo);
  GeneratePIC32RAMSectionAsStat(AStringList, MemoryInfo);
  GeneratePIC32BootSectionAsStat(AStringList, MemoryInfo, ADeviceName);
  Generate32bitCFGREGAsStat(AStringList, ADevRAMInfo);
end;

end.


