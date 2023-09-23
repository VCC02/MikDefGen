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

unit MikDefGenOutUtils;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, MikDefGenInPlugins, MikDefGenInDefPlugins, PluginUtils;


type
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

  TDevRAMInfo = record
    SFRNames, Addresses, RegExtensions, RegionIDs: TStringList;
    MinCFGAddr, MaxCFGAddr: DWord;
    CurrentInstructionSet: string;
  end;


procedure Get16bitRAMEntries(var ARAMEntries: T16bitRAMEntries; AListOfMemoryInfo: TStringList);
function GetOscPerCycle(ACurrentInstructionSet: string): string;
function GetDeviceContent(AInPlugin: PInPlugin; var ADeviceContent: TDevLibContent; AGenerateFullContent: Boolean = True): string;
procedure GetDevRAMInfoFromDevLibContent(var ADeviceContent: TDevLibContent; var ADevRAMInfo: TDevRAMInfo);
procedure AddDevRAMInfoFromPlugin(AInDefPlugin: PInDefPlugin; var ADevRAMInfo: TDevRAMInfo);


implementation


procedure Get16bitRAMEntries(var ARAMEntries: T16bitRAMEntries; AListOfMemoryInfo: TStringList);
begin
  ARAMEntries.C__XRAM_RAM_SIZE := AListOfMemoryInfo.Values['__XRAM_RAM_SIZE'];
  ARAMEntries.C__XRAM_RAM_START := AListOfMemoryInfo.Values['__XRAM_RAM_START'];
  ARAMEntries.C__YRAM_RAM_SIZE := AListOfMemoryInfo.Values['__YRAM_RAM_SIZE'];
  ARAMEntries.C__YRAM_RAM_START := AListOfMemoryInfo.Values['__YRAM_RAM_START'];
  ARAMEntries.C__DMA_RAM_SIZE := AListOfMemoryInfo.Values['__DMA_RAM_SIZE'];
  ARAMEntries.C__DMA_RAM_START := AListOfMemoryInfo.Values['__DMA_RAM_START'];
end;


function GetOscPerCycle(ACurrentInstructionSet: string): string;
begin
  if (ACurrentInstructionSet = 'dspic') or (ACurrentInstructionSet = 'pic24') then
    Result := '4'
  else //dspicv2, pic24v2, lightning
    Result := '2';
end;


function GetDeviceContent(AInPlugin: PInPlugin; var ADeviceContent: TDevLibContent; AGenerateFullContent: Boolean = True): string;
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

      if AGenerateFullContent then
        with ADeviceContent do
          AInPlugin^.GetListOfSFRs(SFRNames, Sizes, BitAvailabilities, Addresses, BitNames, RegExtensions);

      MemoryInfo.Text := AInPlugin^.GetMemoryInfo;
      ADeviceContent.FlashConstants.FlashSize := MemoryInfo.Values['__FLASH_SIZE'];
      ADeviceContent.FlashConstants.BootFlashSize := MemoryInfo.Values['__BOOT_FLASH_SIZE'];
      ADeviceContent.FlashConstants.FlashEraseSize := MemoryInfo.Values['FlashEraseSize'];
      ADeviceContent.FlashConstants.FlashWriteLatchSize := MemoryInfo.Values['FlashWriteLatchSize'];

      if ADeviceContent.CurrentArchitecture = abs16bit then
        Get16bitRAMEntries(ADeviceContent.RamEntries, MemoryInfo);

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


procedure GetDevRAMInfoFromDevLibContent(var ADeviceContent: TDevLibContent; var ADevRAMInfo: TDevRAMInfo);
var
  i: Integer;
begin
  ADevRAMInfo.SFRNames.AddStrings(ADeviceContent.SFRNames);
  ADevRAMInfo.Addresses.AddStrings(ADeviceContent.Addresses);
  ADevRAMInfo.RegExtensions.AddStrings(ADeviceContent.RegExtensions);

  for i := ADevRAMInfo.SFRNames.Count - 1 downto 0 do
    if ADeviceContent.BitNames.Strings[i] = '' then  //aliases have no bits
    begin
      ADevRAMInfo.SFRNames.Delete(i);
      ADevRAMInfo.Addresses.Delete(i);
      ADevRAMInfo.RegExtensions.Delete(i);
    end;

  for i := ADevRAMInfo.SFRNames.Count - 1 downto 1 do  //yes, downto 1
    if ADevRAMInfo.Addresses.Strings[i] = ADevRAMInfo.Addresses.Strings[i - 1] then  //these should be the muxed registers
    begin
      ADevRAMInfo.SFRNames.Delete(i);
      ADevRAMInfo.Addresses.Delete(i);
      ADevRAMInfo.RegExtensions.Delete(i);
    end;

  for i := 0 to ADevRAMInfo.SFRNames.Count - 1 do
    ADevRAMInfo.RegionIDs.Add('');

  ADevRAMInfo.CurrentInstructionSet := ADeviceContent.CurrentInstructionSet;
end;


procedure ComputeCFGMinMaxAddr(AListOfAddresses, AListOfRegionIDs: TStringList; var ADevRAMInfo: TDevRAMInfo);
var
  i: Integer;
  TempAddr: DWord;
  CurrentRegionID, LastIDOnMax: string;
begin
  ADevRAMInfo.MinCFGAddr := $FFFFFFFF;
  ADevRAMInfo.MaxCFGAddr := 0;
  LastIDOnMax := '';

  for i := 0 to AListOfAddresses.Count - 1 do
  begin
    CurrentRegionID := AListOfRegionIDs.Strings[i];

    if (CurrentRegionID = 'config') or
       (CurrentRegionID = 'lowerbootaliasconfig') or
       (CurrentRegionID = 'lowerbootaliasaltconfig') then
    begin
      TempAddr := HexToInt(AListOfAddresses.Strings[i]);

      if ADevRAMInfo.MinCFGAddr > TempAddr then
        ADevRAMInfo.MinCFGAddr := TempAddr;

      if ADevRAMInfo.MaxCFGAddr < TempAddr then
      begin
        ADevRAMInfo.MaxCFGAddr := TempAddr;
        LastIDOnMax := CurrentRegionID;
      end;
    end;
  end;

  if LastIDOnMax = 'config' then
    if ADevRAMInfo.MaxCFGAddr and $F > 0 then
      ADevRAMInfo.MaxCFGAddr := ADevRAMInfo.MaxCFGAddr or $F;  //not sure if this is needed, but it makes the value look like the one from PIC32MX
end;


procedure AddDevRAMInfoFromPlugin(AInDefPlugin: PInDefPlugin; var ADevRAMInfo: TDevRAMInfo);
var
  ListOfDPRNames, ListOfAddresses, ListOfRegExtensions, ListOfRegionIDs: TStringList;
begin
  CreateStringLists([@ListOfDPRNames, @ListOfAddresses, @ListOfRegExtensions, @ListOfRegionIDs]);
  try
    AInDefPlugin^.GetListOfDPRs(ListOfDPRNames, ListOfAddresses, ListOfRegExtensions, ListOfRegionIDs);

    ADevRAMInfo.SFRNames.AddStrings(ListOfDPRNames);
    ADevRAMInfo.Addresses.AddStrings(ListOfAddresses);
    ADevRAMInfo.RegExtensions.AddStrings(ListOfRegExtensions);
    ADevRAMInfo.RegionIDs.AddStrings(ListOfRegionIDs);

    ComputeCFGMinMaxAddr(ListOfAddresses, ListOfRegionIDs, ADevRAMInfo);
  finally
    FreeStringLists([@ListOfDPRNames, @ListOfAddresses, @ListOfRegExtensions, @ListOfRegionIDs]);
  end;
end;

end.

