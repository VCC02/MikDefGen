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

unit MikDefGenLibraryProcessor;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, MikDefGenInPlugins, MikDefGenModuleOutPlugins, PluginUtils;


type
  TPModOutPluginWithLang = record
    Plugin: PModOutPlugin;
    FileName: string;
    Language: TOutputLanguage;
  end;

  TPModOutPluginWithLangArr = array of TPModOutPluginWithLang;


  T16bitRAMEntries = record
    C__XRAM_RAM_SIZE: string;
    C__XRAM_RAM_START: string;
    C__YRAM_RAM_SIZE: string;
    C__YRAM_RAM_START: string;
    C__DMA_RAM_SIZE: string;
    C__DMA_RAM_START: string;
  end;

  TFlashConstants = record
    BootFlashSize: string;
    FlashSize: string;
    FlashEraseSize: string;
    FlashWriteLatchSize: string;
  end;

  TDevLibContent = record
    SFRNames, Sizes, BitAvailabilities, Addresses, BitNames, RegExtensions: TStringList;
    CurrentArchitecture: TArcBitSizeType;
    DeviceName: string;
    FlashConstants: TFlashConstants;
    CurrentInstructionSet: string;
    PrimaryInterruptsList, AlternateInterruptsList: string;
    RamEntries: T16bitRAMEntries;
  end;


function GetDeviceContent(AInPlugin: PInPlugin; var ADeviceContent: TDevLibContent): string;
function GenerateLibrary(var ADeviceContent: TDevLibContent; var AOutPlugins: TPModOutPluginWithLangArr; AFARPrefix: string): string;


implementation

uses
  Forms;

type
  TLangDataTypes = (dt8bit, dt16Bit, dt32bit, dt8bitPointer, dt8bitCodePointer);
  TLangDataTypesArrStr = array[TLangDataTypes] of string;
  PLangDataTypesArrStr = ^TLangDataTypesArrStr;


const
  CLangDataTypesPas: TLangDataTypesArrStr = ('byte', 'word', 'dword', '^byte', '^const byte');
  CLangDataTypesBas: TLangDataTypesArrStr = ('byte', 'word', 'longword', '^byte', '^const byte');
  CLangDataTypesC: TLangDataTypesArrStr = ('short', 'int', 'long', 'short *', 'const short *'); // 'const short *' is replaced in plugin

  CDataTypesByLanguage: array[TOutputLanguage] of PLangDataTypesArrStr = (@CLangDataTypesPas, @CLangDataTypesBas, @CLangDataTypesC);
  C16bitIntegerDataTypesByLanguage: array[TOutputLanguage] of string = ('Integer', 'integer', 'signed int');


function GetSFRDataType(SFRName: string; SFRBitSize: Integer; ACurrentArch: TArcBitSizeType; ACurrentLang: TOutputLanguage): string;
begin
  Result := '';

  if ACurrentArch = abs8bit then
  begin
    if (SFRName = 'TBLPTR') then
      Result := CDataTypesByLanguage[ACurrentLang]^[dt8bitCodePointer] //'^const byte'
    else
      if (SFRName = 'FSR0PTR') or
         (SFRName = 'FSR1PTR') or
         (SFRName = 'FSR2PTR') then
        Result := CDataTypesByLanguage[ACurrentLang]^[dt8bitPointer];//'^byte';
  end;

  if Result = '' then
    if SFRBitSize > CArcBitSize[abs16bit] then
      Result := CDataTypesByLanguage[ACurrentLang]^[dt32bit] //'dword'
    else
      if SFRBitSize > CArcBitSize[abs8bit] then
        Result := CDataTypesByLanguage[ACurrentLang]^[dt16bit] //'word'
      else
        Result := CDataTypesByLanguage[ACurrentLang]^[dt8bit] //'byte';
end;


procedure Add16bitRAMEntries(AOutPlugin: PModOutPlugin; ARAMEntries: T16bitRAMEntries; ACurrentArchitecture: TArcBitSizeType; ACurrentLang: TOutputLanguage);
var
  DataType: string;
begin
  DataType := GetSFRDataType('', CArcBitSize[abs32bit], ACurrentArchitecture, ACurrentLang);

  if ACurrentLang = olC then
    DataType := 'unsigned ' + DataType;

  with ARAMEntries do
  begin
    AOutPlugin^.AddLibConst('__XRAM_RAM_SIZE', DataType, C__XRAM_RAM_SIZE, '', Length('__XRAM_RAM_SIZE') + 1, Length(C__XRAM_RAM_SIZE) + 1);
    AOutPlugin^.AddLibConst('__XRAM_RAM_START', DataType, C__XRAM_RAM_START, '', Length('__XRAM_RAM_START') + 1, Length(C__XRAM_RAM_START) + 1);

    if C__YRAM_RAM_START <> '' then
    begin
      AOutPlugin^.AddLibConst('__YRAM_RAM_SIZE', DataType, C__YRAM_RAM_SIZE, '', Length('__YRAM_RAM_SIZE') + 1, Length(C__YRAM_RAM_SIZE) + 1);
      AOutPlugin^.AddLibConst('__YRAM_RAM_START', DataType, C__YRAM_RAM_START, '', Length('__YRAM_RAM_START') + 1, Length(C__YRAM_RAM_START) + 1);
    end;

    if C__DMA_RAM_START <> '' then
    begin
      AOutPlugin^.AddLibConst('__DMA_RAM_SIZE', DataType, C__DMA_RAM_SIZE, '', Length('__DMA_RAM_SIZE') + 1, Length(C__DMA_RAM_SIZE) + 1);
      AOutPlugin^.AddLibConst('__DMA_RAM_START', DataType, C__DMA_RAM_START, '', Length('__DMA_RAM_START') + 1, Length(C__DMA_RAM_START) + 1);
    end;
  end;
end;


procedure Add16bitAdditionalConstants(AOutPlugin: PModOutPlugin; AFARPrefix: string; ACurrentInstructionSet: string; ACurrentArchitecture: TArcBitSizeType; ACurrentLang: TOutputLanguage);
var
  OscPerCycle: string;
  DataType: string;
begin
  DataType := GetSFRDataType('', CArcBitSize[abs32bit], ACurrentArchitecture, ACurrentLang);

  AFARPrefix := '0x' + AFARPrefix;
  AOutPlugin^.AddLibConst('__CONST_FAR_PREFIX', DataType, AFARPrefix, '', Length('__CONST_FAR_PREFIX') + 1, Length(AFARPrefix) + 1);
  AOutPlugin^.AddEmptyLine;
  AOutPlugin^.AddCommentLine('//////////////////// ToDo:  __CONST_FAR_PREFIX will have a value > 0 for some devices.');
  AOutPlugin^.AddEmptyLine;

  if (ACurrentInstructionSet = 'dspic') or (ACurrentInstructionSet = 'pic24') then
    OscPerCycle := '4'
  else //dspicv2, pic24v2, lightning
    OscPerCycle := '2';

  DataType := '';
  if ACurrentLang = olC then
    DataType := 'char';

  AOutPlugin^.AddLibConst('__FOSC_PER_CYC', DataType, OscPerCycle, '', Length('__FOSC_PER_CYC') + 1, 2);
  //OutPlugin^.AddCommentLine('CurrentInstructionSet: ' + CurrentInstructionSet);
end;


procedure Add32bitSConstants(AOutPlugin: PModOutPlugin; ACurrentArchitecture: TArcBitSizeType; ACurrentLang: TOutputLanguage);
var
  i: Integer;
  DataType: string;
begin
  DataType := GetSFRDataType('', CArcBitSize[ACurrentArchitecture], ACurrentArchitecture, ACurrentLang);

  if ACurrentLang = olC then
    DataType := 'unsigned ' + DataType;

  for i := 0 to 31 do
    AOutPlugin^.AddLibConst('S' + IntToStr(i), DataType, '0x' + IntToHex(i shl 3, 4), 'register', 4, 7);
end;


procedure AddPrimaryInterrupts(AOutPlugin: PModOutPlugin; APrimaryInterruptsList: string; ACurrentArchitecture: TArcBitSizeType; ACurrentLang: TOutputLanguage);
var
  ListOfInterrupts: TStringList;
  i: Integer;
  InterruptName, InterruptValue: string;
  TempDataType: string;
begin
  ListOfInterrupts := TStringList.Create;
  try
    ListOfInterrupts.Text := APrimaryInterruptsList;

    //if ACurrentArchitecture = abs8bit then
      if APrimaryInterruptsList = CNoContent then
        Exit;

    case ACurrentArchitecture of
      abs8bit:
        AOutPlugin^.AddCommentLine('Interrupt Vector Table Constants');

      abs16bit:
        AOutPlugin^.AddCommentLine('Primary Interrupt Vector Table Constants');

      abs32bit:
        ;
    end;

    AOutPlugin^.AddEmptyLine;

    for i := 0 to ListOfInterrupts.Count - 1 do
    begin
      InterruptName := ListOfInterrupts.Names[i];
      InterruptValue := ListOfInterrupts.ValueFromIndex[i];

      case ACurrentArchitecture of
        abs8bit:
          AOutPlugin^.AddLibConst(InterruptName, '', InterruptValue, '', 26, Length(InterruptValue) + 1);

        abs16bit:
        begin
          if ACurrentLang = olC then
            TempDataType := 'unsigned'
          else
            TempDataType := GetSFRDataType('', CArcBitSize[ACurrentArchitecture], ACurrentArchitecture, ACurrentLang);

          AOutPlugin^.AddLibConst(InterruptName, TempDataType, InterruptValue, '', 34, Length(InterruptValue) + 1);
        end;

        abs32bit:
        begin
          TempDataType := GetSFRDataType('', CArcBitSize[abs16bit], ACurrentArchitecture, ACurrentLang);
          if ACurrentLang = olC then
            TempDataType := 'unsigned ' + TempDataType;

          AOutPlugin^.AddLibConst(InterruptName, TempDataType, InterruptValue, '', 34, Length(InterruptValue) + 1);
        end;
      end;
    end;

    if ACurrentArchitecture = abs8bit then
    begin
      TempDataType := GetSFRDataType('', CArcBitSize[abs16bit], ACurrentArchitecture, ACurrentLang);
      if ACurrentLang = olC then
        TempDataType := 'unsigned ' + TempDataType;

      AOutPlugin^.AddLibConst('IVT_DEFAULT', TempDataType, '0xFFFF', '', Length('IVT_DEFAULT') + 1, Length('0xFFFF     ') + 1);
    end;
  finally
    ListOfInterrupts.Free;
  end;
end;


procedure AddAlternateInterrupts(AOutPlugin: PModOutPlugin; AAlternateInterruptsList: string; ACurrentArchitecture: TArcBitSizeType; ACurrentLang: TOutputLanguage);
var
  ListOfInterrupts: TStringList;
  i: Integer;
  InterruptName, InterruptValue: string;
  TempDataType: string;
begin
  AOutPlugin^.AddEmptyLine;
  AOutPlugin^.AddCommentLine('Alternate Interrupt Vector Table Constants');

  ListOfInterrupts := TStringList.Create;
  try
    ListOfInterrupts.Text := AAlternateInterruptsList;
    for i := 0 to ListOfInterrupts.Count - 1 do
    begin
      InterruptName := ListOfInterrupts.Names[i];
      InterruptValue := ListOfInterrupts.ValueFromIndex[i];
      TempDataType := GetSFRDataType('', CArcBitSize[ACurrentArchitecture], ACurrentArchitecture, ACurrentLang);

      AOutPlugin^.AddLibConst(InterruptName, TempDataType, InterruptValue, '', 35, Length(InterruptValue) + 1);
    end;
  finally
    ListOfInterrupts.Free;
  end;
end;


function GetPortToTrisOffset(ASFRNames, AAddresses: TStringList): string;
const
  CMaxOtherNames = 2;
  COtherPortNames: array[0..CMaxOtherNames - 1] of string = ('GPIO', 'GPIO');
  COtherTrisNames: array[0..CMaxOtherNames - 1] of string = ('TRIS', 'TRISIO');
var
  ic: Char;
  i: Integer;
  IndexOfPort, IndexOfTris: Integer;
  AddressOfPort, AddressOfTris: Integer;

  function GetOffset: Integer;
  begin
    AddressOfPort := HexToInt(AAddresses[IndexOfPort]);
    AddressOfTris := HexToInt(AAddresses[IndexOfTris]);
    Result := AddressOfTris - AddressOfPort;
  end;

begin
  Result := 'PortToTrisOffset not_found';

  for ic := 'A' to 'I' do
  begin
    IndexOfPort := -1;
    IndexOfTris := -1;

    IndexOfPort := ASFRNames.IndexOf('PORT' + ic);
    IndexOfTris := ASFRNames.IndexOf('TRIS' + ic);

    if (IndexOfPort > -1) and (IndexOfTris > -1) then
    begin
      Result := IntToStr(GetOffset);
      Break;
    end;
  end;

  if (IndexOfPort = -1) or (IndexOfTris = -1) then  //there is no PORTA, PORTB etc
    for i := 0 to CMaxOtherNames - 1 do
    begin
      IndexOfPort := ASFRNames.IndexOf(COtherPortNames[i]);
      IndexOfTris := ASFRNames.IndexOf(COtherTrisNames[i]);

      if (IndexOfPort > -1) and (IndexOfTris > -1) then
      begin
        Result := IntToStr(GetOffset);
        Break;
      end;
    end;
end;


procedure AddArchitectureSpecificRegisters(AOutPlugin: PModOutPlugin; ADeviceName, ADMAStartAddress: string; ASFRNames, AAddresses: TStringList; ACurrentArchitecture: TArcBitSizeType; ACurrentLang: TOutputLanguage);
var
  TempDataType, PortToTrisOffset: string;
begin
  AOutPlugin^.AddEmptyLine;

  case ACurrentArchitecture of
    abs8bit:
    begin
      TempDataType := '';
      if ACurrentLang = olC then
        TempDataType := 'unsigned short int';

      AOutPlugin^.AddLibConst('W', TempDataType, '0', 'register', 7, 2);
      AOutPlugin^.AddLibConst('F', TempDataType, '1', 'register', 7, 2);

      if Pos('PIC18', ADeviceName) = 1 then
      begin
        AOutPlugin^.AddLibConst('FAST', TempDataType, '1', 'register', 7, 2);
        AOutPlugin^.AddLibConst('A', TempDataType, '0', 'register', 7, 2);
        AOutPlugin^.AddLibConst('ACCESS', TempDataType, '0', 'register', 7, 2);
        AOutPlugin^.AddLibConst('BANKED', TempDataType, '1', 'register', 7, 2);
      end;

      PortToTrisOffset := GetPortToTrisOffset(ASFRNames, AAddresses);

      TempDataType := C16bitIntegerDataTypesByLanguage[ACurrentLang];
      AOutPlugin^.AddEmptyLine;
      AOutPlugin^.AddLibConst('PORT_TO_TRIS_OFFSET', TempDataType, PortToTrisOffset, '', Length('PORT_TO_TRIS_OFFSET') + 1, Length(PortToTrisOffset) + 1);
    end;

    abs16bit:
    begin
      TempDataType := CDataTypesByLanguage[ACurrentLang]^[dt8bit];
      if ACurrentLang = olC then
        TempDataType := 'unsigned ' + TempDataType;

      AOutPlugin^.AddLibConst('A', TempDataType, '0', 'register', 2, 2);
      AOutPlugin^.AddLibConst('B', TempDataType, '1', 'register', 2, 2);

      if ADMAStartAddress <> '' then
      begin
        TempDataType := CDataTypesByLanguage[ACurrentLang]^[dt16bit];
        if ACurrentLang = olC then
          TempDataType := 'unsigned ' + TempDataType;

        AOutPlugin^.AddLibConst('DMA_START_ADDRESS', TempDataType, ADMAStartAddress, 'register', Length('DMA_START_ADDRESS') + 1, Length(ADMAStartAddress) + 1);
      end;
    end;

    abs32bit:
    begin

    end;
  end; //case
end;


procedure AddFlashConstants(AOutPlugin: PModOutPlugin; AFlashConstants: TFlashConstants; ACurrentArchitecture: TArcBitSizeType; ACurrentLang: TOutputLanguage);
var
  TempDataType: string;
begin
  with AFlashConstants do
  begin
    TempDataType := CDataTypesByLanguage[ACurrentLang]^[dt32bit];
    if ACurrentLang = olC then
      TempDataType := 'unsigned ' + TempDataType;

    if BootFlashSize <> '' then
    begin
      AOutPlugin^.AddEmptyLine;
      AOutPlugin^.AddLibConst('__BOOT_FLASH_SIZE', TempDataType, BootFlashSize, '', Length('__BOOT_FLASH_SIZE') + 1, Length(BootFlashSize) + 1);
    end;

    AOutPlugin^.AddEmptyLine;
    AOutPlugin^.AddLibConst('__FLASH_SIZE', TempDataType, FlashSize, '', Length('__FLASH_SIZE') + 1, Length(FlashSize) + 1);

    if ACurrentArchitecture = abs32bit then
    begin
      TempDataType := CDataTypesByLanguage[ACurrentLang]^[dt16bit];  //word
      if ACurrentLang = olC then
        TempDataType := 'unsigned ' + TempDataType;

      AOutPlugin^.AddEmptyLine;

      AOutPlugin^.AddCommentLine('FLASH library legacy constants & requirements');
      AOutPlugin^.AddLibConst('_FLASH_ERASE', TempDataType, FlashEraseSize, '', Length('_FLASH_ERASE') + 1, Length(FlashEraseSize) + 1);
      AOutPlugin^.AddLibConst('_FLASH_WRITE_LATCH', TempDataType, FlashWriteLatchSize, '', Length('_FLASH_WRITE_LATCH') + 1, Length(FlashWriteLatchSize) + 1);
      AOutPlugin^.AddLibConst('__FLASH_ERASE', TempDataType, '_FLASH_ERASE', '', Length('__FLASH_ERASE') + 1, Length('_FLASH_ERASE') + 1);
      AOutPlugin^.AddLibConst('__FLASH_WRITE_LATCH', TempDataType, '_FLASH_WRITE_LATCH', '', Length('__FLASH_WRITE_LATCH') + 1, Length('_FLASH_WRITE_LATCH') + 1);
      AOutPlugin^.AddLibConst('__FLASH_ERASE_BLOCK', TempDataType, '__FLASH_ERASE', '', Length('__FLASH_ERASE_BLOCK') + 1, Length('__FLASH_ERASE') + 1);
      AOutPlugin^.AddLibConst('__FLASH_WRITE_BLOCK', TempDataType, '__FLASH_WRITE_LATCH', '', Length('__FLASH_WRITE_BLOCK') + 1, Length('__FLASH_WRITE_LATCH') + 1);
      AOutPlugin^.AddEmptyLine;
    end;
  end;
end;


procedure AddICSConstants(AOutPlugin: PModOutPlugin; ACurrentArchitecture: TArcBitSizeType; ACurrentLang: TOutputLanguage);
var
  TempDataType: string;
begin
  AOutPlugin^.AddEmptyLine;

  TempDataType := '';
  if ACurrentLang = olC then
  begin
    TempDataType := CDataTypesByLanguage[ACurrentLang]^[dt8bit];
    TempDataType := 'unsigned ' + TempDataType;
  end;

  AOutPlugin^.AddLibConst('ICS_AUTO', TempDataType, '0', '', 19, 5);

  if ACurrentArchitecture = abs32bit then
  begin
    AOutPlugin^.AddLibConst('ICS_SOFT', TempDataType, '1', '', 19, 5);
    AOutPlugin^.AddLibConst('ICS_SRS', TempDataType, '2', '', 19, 5);
  end;

  AOutPlugin^.AddLibConst('ICS_OFF', TempDataType, '3', '', 19, 5);
end;


procedure AddSFRDefinitions(AOutPlugin: PModOutPlugin; ASFRNames, ASFRSizes, ASFRAddresses, ARegExtensions: TStringList; ACurrentArchitecture: TArcBitSizeType; ACurrentLang: TOutputLanguage);
var
  Qualifier: string;
  i: Integer;
  SFRSize: Integer;
begin
  AOutPlugin^.AddEmptyLine;
  AOutPlugin^.AddCommentLine('Special function registers (SFRs)');
  AOutPlugin^.AddVarHeader;

  if ASFRNames.Count = 0 then
  begin
    AOutPlugin^.AddCommentLine('CurrentArchitecture: ' + IntToStr(CArcBitSize[ACurrentArchitecture]) + '-bit. Please verify.');
    AOutPlugin^.AddCommentLine('SFRNames.Count: ' + IntToStr(ASFRNames.Count));
  end;

  for i := 0 to ASFRNames.Count - 1 do
  begin
    Qualifier := 'volatile' + LineEnding + 'sfr';
    if ACurrentArchitecture = abs32bit then
      if ARegExtensions.Strings[i] = 'CLR SET INV' then
        Qualifier := Qualifier + LineEnding + 'atomic';

    SFRSize := HexToInt(ASFRSizes.Strings[i]);
    AOutPlugin^.AddSFR(ASFRNames.Strings[i], GetSFRDataType(ASFRNames.Strings[i], SFRSize, ACurrentArchitecture, ACurrentLang), Qualifier, ASFRAddresses.Strings[i], 17, 13);

    if ACurrentArchitecture = abs8bit then
    begin
      case ASFRNames.Strings[i] of
        'FSR0':
          AOutPlugin^.AddSFR('FSR0PTR', GetSFRDataType('FSR0PTR', SFRSize, ACurrentArchitecture, ACurrentLang), 'sfr', ASFRAddresses.Strings[i], 17, 13);

       'FSR1':
          AOutPlugin^.AddSFR('FSR1PTR', GetSFRDataType('FSR1PTR', SFRSize, ACurrentArchitecture, ACurrentLang), 'sfr', ASFRAddresses.Strings[i], 17, 13);

       'FSR2':
          AOutPlugin^.AddSFR('FSR2PTR', GetSFRDataType('FSR2PTR', SFRSize, ACurrentArchitecture, ACurrentLang), 'sfr', ASFRAddresses.Strings[i], 17, 13);

        'PCLAT':
          AOutPlugin^.AddSFR('PC', GetSFRDataType('PC', 8, ACurrentArchitecture, ACurrentLang), 'sfr', ASFRAddresses.Strings[i], 17, 13);
      end; //case
    end;
  end;

  AOutPlugin^.AddEmptyLine;
end;


procedure AddSFRBits(AOutPlugin: PModOutPlugin; ASFRNames, ASFRSizes, ASFRBitAvailabilities, ASFRAddresses, ASFRBitNames, ASFRRegExtensions: TStringList; ACurrentArchitecture: TArcBitSizeType; ACurrentLang: TOutputLanguage);
const
  CRegExtensions: array[0..2] of string = ('CLR', 'SET', 'INV');
  CArchBitOrder: array[TArcBitSizeType] of TBitOrder = (boAsc, boDesc, boAsc); //On 16-bit, bits are added MSB to LSB (e.g. B15, B14 .. B0).
var
  Qualifier: string;
  i, j: Integer;
  RegExtensionFound: Boolean;
  SFRSize: Integer;
begin
  AOutPlugin^.AddEmptyLine;
  Qualifier := 'volatile' + LineEnding + 'sfr';

  for i := 0 to ASFRNames.Count - 1 do
  begin
    if Length(ASFRBitAvailabilities.Strings[i]) = CArcBitSize[ACurrentArchitecture] then
      if StrToIntDef(ASFRSizes.Strings[i], 8) <= CArcBitSize[ACurrentArchitecture] then  ///////////////// quick fix to avoid adding joined registers, which will lead to duplicate names
      begin
        AOutPlugin^.AddSFRBitsWithExtraName(ASFRNames.Strings[i],
                                            ASFRBitAvailabilities.Strings[i],
                                            StringReplace(ASFRBitNames.Strings[i], CBitNamesSeparator, LineEnding, [rfReplaceAll]),
                                            CArchBitOrder[ACurrentArchitecture]);
        AOutPlugin^.AddEmptyLine;
      end;

    if ACurrentArchitecture = abs32bit then
    begin
      RegExtensionFound := False;
      for j := 0 to 2 do
        if Pos(CRegExtensions[j], ASFRRegExtensions.Strings[i]) > 0 then
        begin
          RegExtensionFound := True;
          SFRSize := HexToInt(ASFRSizes.Strings[i]);
          AOutPlugin^.AddSFR(ASFRNames.Strings[i] + CRegExtensions[j], GetSFRDataType(ASFRNames.Strings[i], SFRSize, ACurrentArchitecture, ACurrentLang), Qualifier, '0x' + IntToHex(QWord(HexToInt(ASFRAddresses.Strings[i])) + DWord(j + 1) shl 2, 8), 17, 13);
        end;

      if RegExtensionFound then
        AOutPlugin^.AddEmptyLine;
    end;
  end;
end;


procedure AddEndingSection(AOutPlugin: PModOutPlugin; ACurrentLang: TOutputLanguage);
begin
  AOutPlugin^.AddEmptyLine;

  case ACurrentLang of
    olPas:
    begin
      AOutPlugin^.AddPlainLine('implementation');
      AOutPlugin^.AddEmptyLine;
      AOutPlugin^.AddPlainLine('end.');
    end;

    olBas:
    begin
      AOutPlugin^.AddPlainLine('implements');
      AOutPlugin^.AddEmptyLine;
      AOutPlugin^.AddPlainLine('end.');
    end;

    olC:
      ;
  end;
end;


function GetDeviceContent(AInPlugin: PInPlugin; var ADeviceContent: TDevLibContent): string;
var
  TickCnt: QWord;
  MemoryInfo: TStringList;
begin
  TickCnt := GetTickCount64;
  MemoryInfo := TStringList.Create;
  try
    try
      AInPlugin^.SetArcBitSizeType(ADeviceContent.CurrentArchitecture);

      ADeviceContent.DeviceName := AInPlugin^.GetDeviceName;

      with ADeviceContent do
        AInPlugin^.GetListOfSFRs(SFRNames, Sizes, BitAvailabilities, Addresses, BitNames, RegExtensions);

      MemoryInfo.Text := AInPlugin^.GetMemoryInfo;
      ADeviceContent.FlashConstants.FlashSize := MemoryInfo.Values['__FLASH_SIZE'];
      ADeviceContent.FlashConstants.BootFlashSize := MemoryInfo.Values['__BOOT_FLASH_SIZE'];
      ADeviceContent.FlashConstants.FlashEraseSize := MemoryInfo.Values['FlashEraseSize'];
      ADeviceContent.FlashConstants.FlashWriteLatchSize := MemoryInfo.Values['FlashWriteLatchSize'];

      if ADeviceContent.CurrentArchitecture = abs16bit then
      begin
        ADeviceContent.RamEntries.C__XRAM_RAM_SIZE := MemoryInfo.Values['__XRAM_RAM_SIZE'];
        ADeviceContent.RamEntries.C__XRAM_RAM_START := MemoryInfo.Values['__XRAM_RAM_START'];
        ADeviceContent.RamEntries.C__YRAM_RAM_SIZE := MemoryInfo.Values['__YRAM_RAM_SIZE'];
        ADeviceContent.RamEntries.C__YRAM_RAM_START := MemoryInfo.Values['__YRAM_RAM_START'];
        ADeviceContent.RamEntries.C__DMA_RAM_SIZE := MemoryInfo.Values['__DMA_RAM_SIZE'];
        ADeviceContent.RamEntries.C__DMA_RAM_START := MemoryInfo.Values['__DMA_RAM_START'];
      end;

      ADeviceContent.CurrentInstructionSet := AInPlugin^.GetInstructionSet;
      ADeviceContent.PrimaryInterruptsList := AInPlugin^.GetListOfInterrupts(False, True);
      ADeviceContent.AlternateInterruptsList := AInPlugin^.GetListOfInterrupts(True, True);

      Result := AInPlugin^.GetLogContent;
    except
      on E: Exception do
      begin
        Result := E.Message;
        try
          Result := Result + '   PluginLastError: ' + AInPlugin^.GetPluginLastError;
        except
          on E: Exception do
            Result := Result + '   Can''t get PluginLastError';
        end;
        Exit;
      end;
    end;

  finally
    MemoryInfo.Free;
    Result := 'Done reading input file in ' + IntToStr(GetTickCount64 - TickCnt) + 'ms.';
  end;
end;


//Plugins should already be loaded when calling this procedure.
//Also, the files have to be set (.PIC for input plugin, and .mpas, .mbas, .c or output plugins).
function GenerateLibrary(var ADeviceContent: TDevLibContent; var AOutPlugins: TPModOutPluginWithLangArr; AFARPrefix: string): string;
var
  OutPlugin: PModOutPlugin;
  TickCnt: QWord;
  op: Integer;
  ACurrentLang: TOutputLanguage;
begin
  TickCnt := GetTickCount64;

  Result := 'Done reading input file in ' + IntToStr(GetTickCount64 - TickCnt) + 'ms.';

  Application.ProcessMessages;

  try
    for op := 0 to Length(AOutPlugins) - 1 do
    begin
      TickCnt := GetTickCount64;
      OutPlugin := AOutPlugins[op].Plugin;
      ACurrentLang := OutPlugin^.GetPluginOutputLanguage;

      OutPlugin^.SetArcBitSizeType(ADeviceContent.CurrentArchitecture);

      OutPlugin^.AddDeviceNameToFile('P' + Copy(ADeviceContent.DeviceName, Pos('PIC', ADeviceContent.DeviceName) + 3, MaxInt));
      OutPlugin^.AddEmptyLine;
      OutPlugin^.AddIndividualBitAccessConstants;

      AddFlashConstants(OutPlugin, ADeviceContent.FlashConstants, ADeviceContent.CurrentArchitecture, ACurrentLang);

      if ADeviceContent.CurrentArchitecture = abs16bit then
      begin
        Add16bitRAMEntries(OutPlugin, ADeviceContent.RamEntries, ADeviceContent.CurrentArchitecture, ACurrentLang);
        Add16bitAdditionalConstants(OutPlugin, AFARPrefix, ADeviceContent.CurrentInstructionSet, ADeviceContent.CurrentArchitecture, ACurrentLang);
      end;

      OutPlugin^.AddEmptyLine;

      if ADeviceContent.CurrentArchitecture = abs32bit then
        Add32bitSConstants(OutPlugin, ADeviceContent.CurrentArchitecture, ACurrentLang);

      OutPlugin^.AddEmptyLine;

      AddPrimaryInterrupts(OutPlugin, ADeviceContent.PrimaryInterruptsList, ADeviceContent.CurrentArchitecture, ACurrentLang);

      if ADeviceContent.CurrentArchitecture = abs16bit then
        if ADeviceContent.AlternateInterruptsList <> CNoContent then
          AddAlternateInterrupts(OutPlugin, ADeviceContent.AlternateInterruptsList, ADeviceContent.CurrentArchitecture, ACurrentLang);

      OutPlugin^.AddEmptyLine;

      OutPlugin^.AddEmptyLine;
      OutPlugin^.AddWorkingSpaceRegisters;

      with ADeviceContent do
      begin
        AddArchitectureSpecificRegisters(OutPlugin, DeviceName, RamEntries.C__DMA_RAM_START, SFRNames, Addresses, CurrentArchitecture, ACurrentLang);
        AddICSConstants(OutPlugin, CurrentArchitecture, ACurrentLang);
        AddSFRDefinitions(OutPlugin, SFRNames, Sizes, Addresses, RegExtensions, CurrentArchitecture, ACurrentLang);
        AddSFRBits(OutPlugin, SFRNames, Sizes, BitAvailabilities, Addresses, BitNames, RegExtensions, CurrentArchitecture, ACurrentLang);
      end;

      AddEndingSection(OutPlugin, ACurrentLang);

      Result := Result + LineEnding + 'Generated file [' + IntToStr(op) + ']  in ' + IntToStr(GetTickCount64 - TickCnt) + 'ms.';
      Application.ProcessMessages;
    end;

  except
    on E: Exception do
      Result := Result + LineEnding + E.Message;
  end;
end;

end.

