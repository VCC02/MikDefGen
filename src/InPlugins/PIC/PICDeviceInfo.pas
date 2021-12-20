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

unit PICDeviceInfo;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils;

function GetDeviceName(ADeviceName: Pointer): Integer; cdecl;
function GetInstructionSet(AInstructionSet: Pointer): Integer; cdecl;
function GetMemoryInfo(AMemoryInfo: Pointer): Integer; cdecl;
function GetVoltages(AListOfVoltages: Pointer): Integer; cdecl;
function GetArchDefName: string;
function GetMaxCallStack: Integer; cdecl;
function GetBadRAM(ABadRAM: Pointer; AddUnmarkedEndpoints: LongBool): Integer; cdecl;
function GetAccessBank(AAccessBank: Pointer): Integer; cdecl;

procedure SetArcBitSizeTypeByArcName;


implementation

uses
  PluginUtils, PICUtils, DOM, PluginInternals, MikDefGenConsts;


type
  TArchGetMemoryInfo = procedure(AListOfMemoryInfo: TStringList);
  TArchGetBadRAMInfo = procedure(AListOfMemoryInfo: TStringList; AddUnmarkedEndpoints: LongBool);


function GetDevName: string;
var
  PICNodeList: TDOMNodeList;
  PICNode: TDOMNode;
begin
  if PICFile = nil then
  begin
    Result := 'PICFile not loaded.';
    Exit;
  end;

  PICNodeList := PICFile.GetElementsByTagName('edc:PIC');

  if PICNodeList.Count = 0 then
    Exit;

  PICNode := PICNodeList.Item[0];
  Result := GetPotentialNodeValue(PICNode.Attributes.GetNamedItem('edc:name'), '');
end;


function GetArchDefNode: TDOMNode;
var
  ArchDefNodeList: TDOMNodeList;
begin
  ArchDefNodeList := PICFile.GetElementsByTagName('edc:ArchDef');

  if ArchDefNodeList.Count = 0 then
  begin
    Result := nil;
    Exit;
  end;

  Result := ArchDefNodeList.Item[0];
end;


function GetArchDefName: string;
var
  ArchDefNode: TDOMNode;
begin
  if PICFile = nil then
  begin
    Result := 'PICFile not loaded.';
    Exit;
  end;

  ArchDefNode := GetArchDefNode;

  if ArchDefNode = nil then
  begin
    PluginLastError := 'Can''t find ArchDefNode. The .PIC file should contain a tag, named: "edc:ArchDef".';
    Result := PluginLastError;
    AddToLog('PluginLastError: ' + PluginLastError);
    Exit;
  end;

  Result := GetPotentialNodeValue(ArchDefNode.Attributes.GetNamedItem('edc:name'), 'ArchDefNode not found.');
end;


//This function assumes that the string is already allocated and is big enough to fit the content
//The input file has to be loaded prior to calling this function.
function GetDeviceName(ADeviceName: Pointer): Integer; cdecl;   //some devices will have a different name than the filename (see DSPIC33EDV64MC205.PIC  (edc version: 1.3.77))
var
  DevName: string;
begin
  DevName := '';
  PluginLastError := '';

  try
    try
      DevName := GetDevName;
    except
      on E: Exception do
      begin
        DevName := 'Exception on getting device name: ' + E.Message;
        PluginLastError := DevName;
      end;
    end;
  finally
    if DevName = '' then
      DevName := 'unknown';
    Result := SetPointedContentFromString(DevName, ADeviceName);
  end;
end;

//This function assumes that the string is already allocated and is big enough to fit the content
//Returns a CRLF / LF separated list of instruction sets  (PIC32 can have multiple values, e.g.: mips32r2, micromips, dspr2)
//This is useful to find devices with similar capabililities.
//The input file has to be loaded prior to calling this function.
function GetInstructionSet(AInstructionSet: Pointer): Integer; cdecl;
var
  InstructionSets: string;
  InstructionSetNodeList: TDOMNodeList;
  InstructionSetNode: TDOMNode;
  i: Integer;
begin
  InstructionSets := '';
  PluginLastError := '';

  try
    try
      if PICFile = nil then
      begin
        InstructionSets := 'PICFile not loaded.';
        Exit;
      end;

      InstructionSetNodeList := PICFile.GetElementsByTagName('edc:InstructionSet');

      if InstructionSetNodeList.Count = 0 then
        Exit;

      InstructionSetNode := InstructionSetNodeList.Item[0];
      InstructionSets := GetPotentialNodeValue(InstructionSetNode.Attributes.GetNamedItem('edc:instructionsetid'), '');

      if InstructionSets = '' then  //PIC32MZ has multiple sets
      begin
        InstructionSetNodeList := InstructionSetNode.ChildNodes;
        for i := 0 to InstructionSetNodeList.Count - 1 do
        begin
          InstructionSetNode := InstructionSetNodeList.Item[i];
          if InstructionSetNode.NodeName = 'edc:InstructionSet' then
            InstructionSets := InstructionSets + GetPotentialNodeValue(InstructionSetNode.Attributes.GetNamedItem('edc:instructionsetid'), '') + LineEnding;
        end;
      end;
    except
      on E: Exception do
      begin
        InstructionSets := 'Exception on getting instruction set(s): ' + E.Message;
        PluginLastError := InstructionSets;
      end;
    end;
  finally
    if InstructionSets = '' then
      InstructionSets := 'unknown';
    Result := SetPointedContentFromString(InstructionSets, AInstructionSet);
  end;
end;


procedure AddEEPROMAddresses(AListOfMemoryInfo: TStringList);
var
  EEPROMSectorNode: TDOMNode;
  BeginAddrStr, EndAddrStr: string;
begin
  try
    EEPROMSectorNode := GetEEPROMDataSectorNode;
  except
    on E: Exception do
    begin
      AListOfMemoryInfo.Add(E.Message);   //not all devices will have EEPROM
      EEPROMSectorNode := nil;
    end;
  end;

  if EEPROMSectorNode <> nil then
  begin
    BeginAddrStr := GetPotentialNodeValue(EEPROMSectorNode.Attributes.GetNamedItem('edc:beginaddr'), '');
    EndAddrStr := GetPotentialNodeValue(EEPROMSectorNode.Attributes.GetNamedItem('edc:endaddr'), '');

    AListOfMemoryInfo.Add('EEPROM_min_addr=0x' + IntToHex(HexToInt(BeginAddrStr), 1));
    AListOfMemoryInfo.Add('EEPROM_max_addr=0x' + IntToHex(HexToInt(EndAddrStr) - 1, 1));
  end;
end;


procedure GetPIC8bitMemoryInfo(AListOfMemoryInfo: TStringList);
var
  BeginAddrStr, EndAddrStr: string;
  MinExtFlashAddr, MaxExtFlashAddr: string;
  CodeSectorNode, DataSectorNode, RegardlessNode: TDOMNode;
  i: Integer;
begin
  try
    CodeSectorNode := GetCodeSectorNode;
  except
    on E: Exception do
      AListOfMemoryInfo.Add(E.Message);
  end;

  if CodeSectorNode <> nil then
  begin
    BeginAddrStr := GetPotentialNodeValue(CodeSectorNode.Attributes.GetNamedItem('edc:beginaddr'), '');
    EndAddrStr := GetPotentialNodeValue(CodeSectorNode.Attributes.GetNamedItem('edc:endaddr'), '');
    AListOfMemoryInfo.Add('__FLASH_SIZE=0x' + IntToHex(HexToInt(EndAddrStr) - HexToInt(BeginAddrStr), 8));

    AListOfMemoryInfo.Add('__FLASH_min_addr=' + BeginAddrStr);
    AListOfMemoryInfo.Add('__FLASH_max_addr=' + EndAddrStr);
    //AddToLog('BeginAddrStr: ' + BeginAddrStr + '   EndAddrStr: ' + EndAddrStr);

    /////////////////////////////// ToDo: find a way to get ext flash min/max values for PIC18FxxK42  or PIC18FxxQxx
    MinExtFlashAddr := '';
    MaxExtFlashAddr := '';
    AListOfMemoryInfo.Add('__EXTFLASH_min_addr=' + MinExtFlashAddr);
    AListOfMemoryInfo.Add('__EXTFLASH_max_addr=' + MaxExtFlashAddr);
  end
  else
    AddToLog('CodeSector not found even on ProgramSubspace');

  try
    DataSectorNode := GetDataSpaceNode;
  except
    on E: Exception do
    begin
      DataSectorNode := nil;
      AListOfMemoryInfo.Add(E.Message);
    end;
  end;

  if DataSectorNode <> nil then
  begin
    EndAddrStr := GetPotentialNodeValue(DataSectorNode.Attributes.GetNamedItem('edc:endaddr'), '');

    if EndAddrStr = '' then
    begin
      RegardlessNode := GetSFRDataSectorNodeContainer(DataSectorNode);
      for i := 0 to RegardlessNode.ChildNodes.Count - 1 do
        if RegardlessNode.ChildNodes.Item[i].NodeName = 'edc:SFRDataSector' then
          EndAddrStr := GetPotentialNodeValue(RegardlessNode.ChildNodes.Item[i].Attributes.GetNamedItem('edc:endaddr'), '');  //end with the highest value
    end;

    AListOfMemoryInfo.Add('RAM_max_addr=' + EndAddrStr);
  end;

  AddEEPROMAddresses(AListOfMemoryInfo);
end;


procedure GetPIC16bitMemoryInfo(AListOfMemoryInfo: TStringList);
var
  DataSpaceNode, DataSpaceSubNode, SFRSpaceSubNode, SFRDataSectorNodeContainer, CodeSectorNode, GPRDataSector: TDOMNode;
  i: Integer;
  XRAMBeginAddrStr, YRAMBeginAddrStr, DMABeginAddrStr, FlashBeginAddrStr, EndAddrStr, SFREndAddrStr: string;
begin
  try
    CodeSectorNode := GetCodeSectorNode;
  except
    on E: Exception do
      AListOfMemoryInfo.Add(E.Message);
  end;

  if CodeSectorNode <> nil then
  begin
    FlashBeginAddrStr := GetPotentialNodeValue(CodeSectorNode.Attributes.GetNamedItem('edc:beginaddr'), '');
    EndAddrStr := GetPotentialNodeValue(CodeSectorNode.Attributes.GetNamedItem('edc:endaddr'), '');
    AListOfMemoryInfo.Add('__FLASH_SIZE=' + HexCeilToClosestMSB(EndAddrStr, 8));  //This size may include unusable areas, so that it is bigger than max-min.
    AListOfMemoryInfo.Add('__FLASH_min_addr=' + FlashBeginAddrStr);
    AListOfMemoryInfo.Add('__FLASH_max_addr=' + EndAddrStr);
  end
  else
    AddToLog('CodeSector not found even on ProgramSubspace');

  DataSpaceNode := GetDataSpaceNode;
  GPRDataSector := nil;
  XRAMBeginAddrStr := '';
  YRAMBeginAddrStr := '';

  if DataSpaceNode <> nil then
  begin
    XRAMBeginAddrStr := GetPotentialNodeValue(DataSpaceNode.Attributes.GetNamedItem('edc:xbeginaddr'), '');
    YRAMBeginAddrStr := GetPotentialNodeValue(DataSpaceNode.Attributes.GetNamedItem('edc:ybeginaddr'), '');

    if XRAMBeginAddrStr = '' then // see PIC24FJ128GL406.PIC
    begin
      GPRDataSector := GetSFRDataSectorNodeContainer(DataSpaceNode);
      if GPRDataSector <> nil then
        GPRDataSector := GPRDataSector.FindNode('edc:GPRDataSector');

      if GPRDataSector <> nil then
      begin
        XRAMBeginAddrStr := GetPotentialNodeValue(GPRDataSector.Attributes.GetNamedItem('edc:beginaddr'), '');
        //AddToLog('XRAMBeginAddrStr: ' + XRAMBeginAddrStr);
      end;
    end;

    if XRAMBeginAddrStr <> '' then
    begin
      AListOfMemoryInfo.Add('__XRAM_RAM_START=0x' + IntToHex(HexToInt(XRAMBeginAddrStr), 8));

      if YRAMBeginAddrStr <> '' then
      begin
        AListOfMemoryInfo.Add('__YRAM_RAM_START=0x' + IntToHex(HexToInt(YRAMBeginAddrStr), 8));
        AListOfMemoryInfo.Add('__XRAM_RAM_max_addr=0x' + IntToHex(HexToInt(YRAMBeginAddrStr) - 1, 8));
        AListOfMemoryInfo.Add('__XRAM_RAM_SIZE=0x' + IntToHex(HexToInt(YRAMBeginAddrStr) - HexToInt(XRAMBeginAddrStr), 8));
      end
      else    //there is no YRAM, so XRAM_max can be read  and __XRAM_RAM_SIZE will be computed differently
      begin
        if GPRDataSector <> nil then
          EndAddrStr := GetPotentialNodeValue(GPRDataSector.Attributes.GetNamedItem('edc:endaddr'), '')
        else
          EndAddrStr := GetPotentialNodeValue(DataSpaceNode.Attributes.GetNamedItem('edc:xendaddr'), '');

        //AddToLog('__XRAM_RAM_max_addr: ' + EndAddrStr);

        AListOfMemoryInfo.Add('__XRAM_RAM_max_addr=0x' + IntToHex(HexToInt(EndAddrStr) - 1, 8));
        AListOfMemoryInfo.Add('__XRAM_RAM_SIZE=0x' + IntToHex(HexToInt(EndAddrStr) - HexToInt(XRAMBeginAddrStr), 8));
      end;
    end; //XRAMBeginAddrStr <> ''
  end;

  SFRDataSectorNodeContainer := GetSFRDataSectorNodeContainer;    //a.k.a "RegardlessOfMode". This contains DPRDataSector (DMA).
  if SFRDataSectorNodeContainer = nil then
    Exit;

  DMABeginAddrStr := '';
  for i := 0 to SFRDataSectorNodeContainer.ChildNodes.Count - 1 do
  begin
    DataSpaceSubNode := SFRDataSectorNodeContainer.ChildNodes.Item[i];
    if DataSpaceSubNode.NodeName = 'edc:DPRDataSector' then   //DMA
    begin
      DMABeginAddrStr := GetPotentialNodeValue(DataSpaceSubNode.Attributes.GetNamedItem('edc:beginaddr'), '');
      EndAddrStr := GetPotentialNodeValue(DataSpaceSubNode.Attributes.GetNamedItem('edc:endaddr'), '');

      if YRAMBeginAddrStr <> '' then
      begin
        AListOfMemoryInfo.Add('__YRAM_RAM_max_addr=0x' + IntToHex(HexToInt(DMABeginAddrStr) - 1, 8));
        AListOfMemoryInfo.Add('__YRAM_RAM_SIZE=0x' + IntToHex(HexToInt(DMABeginAddrStr) - HexToInt(YRAMBeginAddrStr), 8));   //DMAmin - __YRAM_RAM_START
      end;

      AListOfMemoryInfo.Add('__DMA_RAM_SIZE=0x' + IntToHex(HexToInt(EndAddrStr) - HexToInt(DMABeginAddrStr), 8));
      AListOfMemoryInfo.Add('__DMA_RAM_START=0x' + IntToHex(HexToInt(DMABeginAddrStr), 8));
      AListOfMemoryInfo.Add('__DMA_RAM_max_addr=0x' + IntToHex(HexToInt(EndAddrStr) - 1, 8));
      Break;
    end
  end;

  if (DMABeginAddrStr = '') and (YRAMBeginAddrStr <> '') then
  begin
    EndAddrStr := GetPotentialNodeValue(DataSpaceNode.Attributes.GetNamedItem('edc:xendaddr'), '');
    AListOfMemoryInfo.Add('__YRAM_RAM_max_addr=0x' + IntToHex(HexToInt(EndAddrStr) - 1, 8));
    AListOfMemoryInfo.Add('__YRAM_RAM_SIZE=0x' + IntToHex(HexToInt(EndAddrStr) - HexToInt(YRAMBeginAddrStr), 8));
  end;

  AddEEPROMAddresses(AListOfMemoryInfo);

  for i := 0 to SFRDataSectorNodeContainer.ChildNodes.Count - 1 do
  begin
    SFRSpaceSubNode := SFRDataSectorNodeContainer.ChildNodes.Item[i];
    if SFRSpaceSubNode.NodeName = 'edc:SFRDataSector' then   //SFR
      if GetPotentialNodeValue(SFRSpaceSubNode.Attributes.GetNamedItem('edc:regionid'), '') = 'sfrs' then
      begin
        SFREndAddrStr := GetPotentialNodeValue(SFRSpaceSubNode.Attributes.GetNamedItem('edc:endaddr'), '');
        AListOfMemoryInfo.Add('SFR_max_addr=0x' + IntToHex(HexToInt(SFREndAddrStr) - 1, 4));
        Break;
      end;
  end;
end;


procedure AddPIC32bitEraseWriteSize(AListOfMemoryInfo: TStringList);
var
  ProgrammingNodeList: TDOMNodeList;
  ProgrammingNode, ProgrammingRowSizeNode: TDOMNode;
  PageSize, RowSize: string;
  FlashEraseSize, FlashWriteLatchSize: string;
  i: Integer;
  DeviceName, Series: string;
begin
  ProgrammingNodeList := PICFile.GetElementsByTagName('edc:Programming');

  if ProgrammingNodeList.Count = 0 then
  begin
    AListOfMemoryInfo.Add('Can''t find Programming tag');
    Exit;
  end;

  FlashEraseSize := '';
  FlashWriteLatchSize := '';
  DeviceName := GetDevName;

  if (Pos('PIC32MZ', DeviceName) > 0) and (Pos('W1', DeviceName) > 0) then
  begin
    //from DS60001145 (version AA), Table 5.1
    AListOfMemoryInfo.Add('FlashEraseSize=0x1000');      //0x1000 = 4096 = 4 * 1024  = 4 * pagesize
    AListOfMemoryInfo.Add('FlashWriteLatchSize=0x0400'); //0x0400 = 1024 = 4 * 256  = 4 * ProgrammingRowSize
    Exit;
  end;

  if (Pos('PIC32MZ', DeviceName) > 0) or (Pos('PIC32MM', DeviceName) > 0) then
  begin
    ProgrammingNode := ProgrammingNodeList.Item[0]; //<edc:Programming
    PageSize := GetPotentialNodeValue(ProgrammingNode.Attributes.GetNamedItem('edc:erasepagesize'), '');  //PIC32MZ

    if PageSize <> '' then
    begin
      FlashEraseSize := '0x' + IntToHex(StrToIntDef(PageSize, 0) shl 2, 4);
      AListOfMemoryInfo.Add('FlashEraseSize=' + FlashEraseSize);

      for i := 0 to ProgrammingNode.ChildNodes.Count - 1 do
        if ProgrammingNode.ChildNodes.Item[i].NodeName = 'edc:ProgrammingRowSize' then
        begin
          ProgrammingRowSizeNode := ProgrammingNode.ChildNodes.Item[i];
          if GetPotentialNodeValue(ProgrammingRowSizeNode.Attributes.GetNamedItem('edc:progop'), '') = 'pgm' then
          begin
            RowSize := GetPotentialNodeValue(ProgrammingRowSizeNode.Attributes.GetNamedItem('edc:nzsize'), '');
            if RowSize <> '' then
            begin
              FlashWriteLatchSize := '0x' + IntToHex(StrToIntDef(RowSize, 0) shl 2, 4);
              AListOfMemoryInfo.Add('FlashWriteLatchSize=' + FlashWriteLatchSize);
            end;
          end;
        end;
    end;

    if (FlashEraseSize = '') and (FlashWriteLatchSize = '') then
    begin
      if (Pos('PIC32MZ', DeviceName) > 0) and (Pos('EC', DeviceName) > 0) then
      begin
        //from DS60001145 (version AA), Table 5.1
        AListOfMemoryInfo.Add('FlashEraseSize=0x4000');      //0x4000 = 16384 = 4 * 4096  = 4 * pagesize
        AListOfMemoryInfo.Add('FlashWriteLatchSize=0x0800'); //0x0800 = 2048 = 4 * 512  = 4 * ProgrammingRowSize
        Exit;
      end;
    end;

    Exit;
  end;

   //from DS60001145 (version AA), Table 5.1
  if Pos('PIC32MX', DeviceName) > 0 then
  begin
    Series := Copy(DeviceName, Length('PIC32MX') + 1, MaxInt);
    Series := Copy(Series, 1, Pos('F', Series) - 1);

    case StrToIntDef(Series, 0) of
      110, 120, 130, 150, 170, 210, 220, 230, 250, 270, //350,   //the 350 series appears in two rows of the table (probably it's wrong in the first one)
      530, 550, 570, 151..159, 171..179, 251..259, 271..279:
      begin
        AListOfMemoryInfo.Add('FlashEraseSize=0x0400');      //0x0400 = 1024 = 4 * 256  = 4 * pagesize
        AListOfMemoryInfo.Add('FlashWriteLatchSize=0x0080'); //0x0080 = 128 = 4 * 32  = 4 * ProgrammingRowSize
      end;

      330, 350, 370, 430, 450, 470,
      320, 340, 360, 420, 440, 460,
      534, 564, 664, 764,
      575, 675, 695, 795,
      775:  //775 is missing from the table
      begin
        AListOfMemoryInfo.Add('FlashEraseSize=0x1000');      //0x1000 = 4096 = 4 * 1024  = 4 * pagesize
        AListOfMemoryInfo.Add('FlashWriteLatchSize=0x0200'); //0x0200 = 512 = 4 * 128  = 4 * ProgrammingRowSize
      end;
    else
      AListOfMemoryInfo.Add('Unknown PIC32MX series=' + Series);
    end;

    Exit;
  end;

  if Pos('PIC32MK', DeviceName) > 0 then
  begin
    //from DS60001145 (version AA), Table 5.1
    AListOfMemoryInfo.Add('FlashEraseSize=0x1000');      //0x1000 = 4096 = 4 * 1024  = 4 * pagesize
    AListOfMemoryInfo.Add('FlashWriteLatchSize=0x0200'); //0x0200 = 512 = 4 * 128  = 4 * ProgrammingRowSize
    Exit;
  end;

  AListOfMemoryInfo.Add('Unknown PIC32 series=' + Series);
end;


procedure GetPIC32bitMemoryInfo(AListOfMemoryInfo: TStringList);
var
  ProgramSpaceNodeList: TDOMNodeList;
  ProgramSpaceNode, GPRDataSectorNode: TDOMNode;
  i: Integer;
  BeginAddrStr, EndAddrStr: string;
  CurrentBootSectorName: string;
begin
  ProgramSpaceNodeList := PICFile.GetElementsByTagName('edc:PhysicalSpace');

  if ProgramSpaceNodeList.Count = 0 then
  begin
    AListOfMemoryInfo.Add('Can''t find PhysicalSpace tag');
    Exit;
  end;

  ProgramSpaceNodeList := ProgramSpaceNodeList.Item[0].ChildNodes;
  GPRDataSectorNode := nil;

  for i := 0 to ProgramSpaceNodeList.Count - 1 do
  begin
    ProgramSpaceNode := ProgramSpaceNodeList.Item[i];
    if ProgramSpaceNode.NodeName = 'edc:CodeSector' then   //There are two 'edc:CodeSector' entries on PIC32CM. Not sure at this point which one to use, or to use both.
    begin
      BeginAddrStr := GetPotentialNodeValue(ProgramSpaceNode.Attributes.GetNamedItem('edc:beginaddr'), '');
      EndAddrStr := GetPotentialNodeValue(ProgramSpaceNode.Attributes.GetNamedItem('edc:endaddr'), '');
      AListOfMemoryInfo.Add('__FLASH_SIZE=0x' + IntToHex(HexToInt(EndAddrStr) - HexToInt(BeginAddrStr), 8));
      AListOfMemoryInfo.Add('__FLASH_min_addr=' + BeginAddrStr);
      AListOfMemoryInfo.Add('__FLASH_max_addr=' + EndAddrStr);
      //Break;
    end
    else
      if (ProgramSpaceNode.NodeName = 'edc:BootConfigSector') then
      begin
        CurrentBootSectorName := GetPotentialNodeValue(ProgramSpaceNode.Attributes.GetNamedItem('edc:regionid'), '');
        if (CurrentBootSectorName = 'bootconfig') or       //PIC32MX, PIC32MM
           (CurrentBootSectorName = 'rom') or              //PIC32CX (arm)
           (CurrentBootSectorName = 'lowerbootalias') or   //PIC32MZ, PIC32MK, PIC32MZ-W
           (CurrentBootSectorName = 'lowerbootaliaslastpage') or
           (CurrentBootSectorName = 'upperbootalias') or
           (CurrentBootSectorName = 'otpmemory') then      //PIC32MZ-W

        begin
          BeginAddrStr := GetPotentialNodeValue(ProgramSpaceNode.Attributes.GetNamedItem('edc:beginaddr'), '');
          EndAddrStr := GetPotentialNodeValue(ProgramSpaceNode.Attributes.GetNamedItem('edc:endaddr'), '');

          AListOfMemoryInfo.Add(CurrentBootSectorName + '_min_addr=' + BeginAddrStr);
          AListOfMemoryInfo.Add(CurrentBootSectorName + '_max_addr=0x' + IntToHex(HexToInt(EndAddrStr) - 1, 8));

          if (CurrentBootSectorName = 'bootconfig') or
             (CurrentBootSectorName = 'lowerbootalias') or
             (CurrentBootSectorName = 'rom') then
            AListOfMemoryInfo.Add('__BOOT_FLASH_SIZE=0x' + IntToHex(HexToInt(EndAddrStr) - HexToInt(BeginAddrStr), 8));
        end;
      end
      else
        if ProgramSpaceNode.NodeName = 'edc:GPRDataSector' then
          GPRDataSectorNode := ProgramSpaceNode;
  end;

  AddPIC32bitEraseWriteSize(AListOfMemoryInfo);

  if GPRDataSectorNode <> nil then
  begin
    EndAddrStr := GetPotentialNodeValue(GPRDataSectorNode.Attributes.GetNamedItem('edc:endaddr'), '');
    AListOfMemoryInfo.Add('RAM_max_addr=' + EndAddrStr);
  end;

  AddEEPROMAddresses(AListOfMemoryInfo);
end;


//This function assumes that the string is already allocated and is big enough to fit the plugin name
//Returns a CRLF / LF separated list of flash related values, like __BOOT_FLASH_SIZE, __FLASH_SIZE, _FLASH_ERASE, _FLASH_WRITE_LATCH etc.
//Each line is a "key=value" pair, so that each architecture gets the required data. Some keys will have no value.
function GetMemoryInfo(AMemoryInfo: Pointer): Integer; cdecl;
const
  CArchGetMemoryInfo: array[TArcBitSizeType] of TArchGetMemoryInfo =
    (@GetPIC8bitMemoryInfo, @GetPIC16bitMemoryInfo, @GetPIC32bitMemoryInfo);
var
  ListOfMemoryInfo: TStringList;
  MemoryInfoList: string;
begin
  PluginLastError := '';

  try
    ListOfMemoryInfo := TStringList.Create;
    try
      try
        try
          if PICFile = nil then
          begin
            ListOfMemoryInfo.Add('PICFile not loaded.');
            Exit;
          end;

          CArchGetMemoryInfo[PluginArcBitSizeType](ListOfMemoryInfo);
        except
          on E: Exception do
          begin
            PluginLastError := 'Exception on GetMemoryInfo: ' + E.Message;
            ListOfMemoryInfo.Add(PluginLastError);
          end;
        end;
      finally
        MemoryInfoList := ListOfMemoryInfo.Text;
      end;
    finally
      ListOfMemoryInfo.Free;
    end;
  finally
    Result := SetPointedContentFromString(MemoryInfoList, AMemoryInfo);
  end;
end;


//This function assumes that the string is already allocated and is big enough to fit the content
//Returns a CRLF / LF separated list of voltages: min, max, nominal
//The input file has to be loaded prior to calling this function.
function GetVoltages(AListOfVoltages: Pointer): Integer; cdecl;
var
  Voltages: string;
  PowerNodeList: TDOMNodeList;
  PowerNode, VoltagesNode: TDOMNode;
begin
  Voltages := '';
  PluginLastError := '';

  try
    try
      if PICFile = nil then
      begin
        Voltages := 'PICFile not loaded.';
        Exit;
      end;

      PowerNodeList := PICFile.GetElementsByTagName('edc:Power');

      if PowerNodeList.Count = 0 then
        Exit;

      PowerNode := PowerNodeList.Item[0];
      VoltagesNode := PowerNode.FindNode('edc:VDD');

      if VoltagesNode = nil then
      begin
        Voltages := 'Voltages not found.';
        Exit;
      end;

      Voltages := Voltages + 'MinVoltage=' + GetPotentialNodeValue(VoltagesNode.Attributes.GetNamedItem('edc:minvoltage'), '') + LineEnding;
      Voltages := Voltages + 'MaxVoltage=' + GetPotentialNodeValue(VoltagesNode.Attributes.GetNamedItem('edc:maxvoltage'), '') + LineEnding;
      Voltages := Voltages + 'NominalVoltage=' + GetPotentialNodeValue(VoltagesNode.Attributes.GetNamedItem('edc:nominalvoltage'), '') + LineEnding;
    except
      on E: Exception do
      begin
        Voltages := 'Exception on getting voltages: ' + E.Message;
        PluginLastError := Voltages;
      end;
    end;
  finally
    if Voltages = '' then
      Voltages := 'unknown';
    Result := SetPointedContentFromString(Voltages, AListOfVoltages);
  end;
end;


function GetMaxCallStack: Integer; cdecl;
var
  ArchDefNode, MemTraitsNode: TDOMNode;
  MaxStackStr: string;
begin
  Result := -1;

  if PluginArcBitSizeType in [abs16bit, abs32bit] then
  begin
    AddToLog('GetMaxCallStack is not used on 16-bit and 32-bit devices.');
    Exit;
  end;

  PluginLastError := '';
  try
    ArchDefNode := GetArchDefNode;
    if ArchDefNode = nil then
    begin
      PluginLastError := 'Can''t find ArchDef node in GetMaxCallStack.';
      Exit;
    end;

    MemTraitsNode  := ArchDefNode.FindNode('edc:MemTraits');
    if MemTraitsNode = nil then
    begin
      PluginLastError := 'Can''t find MemTraits node in GetMaxCallStack.';
      Exit;
    end;

    //on PIC18F14K50: edc:hwstackdepth="31"     2^5-1
    //on PIC18F57Q43: edc:hwstackdepth="128"    2^7-0    (the datasheet says STKPTR<6:0>  a.k.a. 0..127, not 128    also from datasheet:  "127-Level Stack", Figure 7-1. Family Block Diagram

    //After the PC is pushed onto the stack 31 times (without popping any values off the stack), the STKFUL bit is set.
    //After the PC is pushed onto the stack 128 times (without popping any values off the stack), the STKOVF bit is set.

    MaxStackStr := GetPotentialNodeValue(MemTraitsNode.Attributes.GetNamedItem('edc:hwstackdepth'), '');
    if Pos('0x', MaxStackStr) = 0 then
      Result := StrToIntDef(MaxStackStr, 0)
    else
      Result := HexToInt(MaxStackStr);

    if Result and $F = 0 then       //correction, used to avoid returning values outside max register value
      Dec(Result);
  finally
    if PluginLastError <> '' then
      AddToLog(PluginLastError);
  end;
end;


procedure GetGPRSFRBoundary(ASFRDataSectorContainerNode: TDOMNode; out AFirstSFRDataSectorIndex, ALastSFRDataSectorIndex, AFirstGPRAddress, ALastGPRAddress: Integer);
var
  FirstGPRSectorNode, LastGPRSectorNode: TDOMNode;
  i: Integer;
  FirstGPRFound: Boolean;
begin
  FirstGPRSectorNode := nil;
  LastGPRSectorNode := nil;
  AFirstSFRDataSectorIndex := -1;
  ALastSFRDataSectorIndex := -1;

  FirstGPRFound := False;
  for i := 0 to ASFRDataSectorContainerNode.ChildNodes.Count - 1 do
  begin
    if ASFRDataSectorContainerNode.ChildNodes.Item[i].NodeName = 'edc:GPRDataSector' then
    begin
      LastGPRSectorNode := ASFRDataSectorContainerNode.ChildNodes.Item[i];
      if not FirstGPRFound then
      begin
        FirstGPRFound := True;
        FirstGPRSectorNode := ASFRDataSectorContainerNode.ChildNodes.Item[i];
      end;
    end
    else
    begin
      if ASFRDataSectorContainerNode.ChildNodes.Item[i].NodeName = 'edc:SFRDataSector' then
      begin
        if AFirstSFRDataSectorIndex = -1 then
          AFirstSFRDataSectorIndex := i;

        ALastSFRDataSectorIndex := i;
      end;
    end;
  end;

  if FirstGPRSectorNode <> nil then
    AFirstGPRAddress := HexToInt(GetPotentialNodeValue(FirstGPRSectorNode.Attributes.GetNamedItem('edc:beginaddr'), ''))
  else
    AFirstGPRAddress := 0;

  if LastGPRSectorNode <> nil then
    ALastGPRAddress := HexToInt(GetPotentialNodeValue(LastGPRSectorNode.Attributes.GetNamedItem('edc:endaddr'), ''))
  else
    ALastGPRAddress := 0;
end;


//similar to GetGPRSFRBoundary, but searches for something else
procedure GetAccessBankRelatedValues(ASFRDataSectorContainerNode: TDOMNode; out AAccessBankValue, ALowMinAddr, ALowMaxAddr, AHighMinAddr, AHighMaxAddr, AGPREndAddr: Integer);
var
  FirstGPRSectorNode, LastGPRSectorNode: TDOMNode;
  FirstSFRSectorNode: TDOMNode;
  AccessSFRSectorNode: TDOMNode;
  i: Integer;
  FirstGPRFound: Boolean;
  FirstSFRFound: Boolean;
  FirstGPRAddress, LastGPRAddress: Integer;
  AccessSFRMinAddress, AccessSFRMaxAddress: Integer;
  //OffsetStr: string;
begin
  FirstGPRSectorNode := nil;
  LastGPRSectorNode := nil;
  FirstSFRSectorNode := nil;
  AccessSFRSectorNode := nil;

  FirstGPRFound := False;
  FirstSFRFound := False;

  for i := 0 to ASFRDataSectorContainerNode.ChildNodes.Count - 1 do
  begin
    if (ASFRDataSectorContainerNode.ChildNodes.Item[i].NodeName = 'edc:GPRDataSector') or
       (ASFRDataSectorContainerNode.ChildNodes.Item[i].NodeName = 'edc:DPRDataSector') then
    begin
      LastGPRSectorNode := ASFRDataSectorContainerNode.ChildNodes.Item[i];
      if not FirstGPRFound then
      begin
        FirstGPRFound := True;
        FirstGPRSectorNode := ASFRDataSectorContainerNode.ChildNodes.Item[i];
      end;
    end
    else
    begin
      if ASFRDataSectorContainerNode.ChildNodes.Item[i].NodeName = 'edc:SFRDataSector' then
      begin
        if not FirstSFRFound then
        begin
          FirstSFRFound := True;
          FirstSFRSectorNode := ASFRDataSectorContainerNode.ChildNodes.Item[i];
        end;

        if AccessSFRSectorNode = nil then
          if GetPotentialNodeValue(ASFRDataSectorContainerNode.ChildNodes.Item[i].Attributes.GetNamedItem('edc:regionid'), '') = 'accesssfr' then
            AccessSFRSectorNode := ASFRDataSectorContainerNode.ChildNodes.Item[i];
      end;
    end;
  end;

  if FirstGPRSectorNode <> nil then
    FirstGPRAddress := HexToInt(GetPotentialNodeValue(FirstGPRSectorNode.Attributes.GetNamedItem('edc:beginaddr'), ''))
  else
    FirstGPRAddress := 0;

  if LastGPRSectorNode <> nil then
    LastGPRAddress := HexToInt(GetPotentialNodeValue(LastGPRSectorNode.Attributes.GetNamedItem('edc:endaddr'), ''))
  else
    LastGPRAddress := 0;

  if AccessSFRSectorNode <> nil then
  begin
    AccessSFRMinAddress := HexToInt(GetPotentialNodeValue(AccessSFRSectorNode.Attributes.GetNamedItem('edc:beginaddr'), ''));
    AccessSFRMaxAddress := HexToInt(GetPotentialNodeValue(AccessSFRSectorNode.Attributes.GetNamedItem('edc:endaddr'), ''));
  end
  else
  begin
    AccessSFRMinAddress := 0;
    AccessSFRMaxAddress := 0;
    AAccessBankValue := -1;
    Exit;
  end;

  AAccessBankValue := AccessSFRMinAddress and $FF;

  if LastGPRAddress < AccessSFRMinAddress then
  begin
    ALowMinAddr := 0;
    ALowMaxAddr := 0;
    AHighMinAddr := 0;
    AHighMaxAddr := 0;

    if FirstSFRSectorNode <> nil then
    begin
      if (FirstGPRSectorNode = LastGPRSectorNode) and FirstGPRFound then //see PIC18LF1230, where theere is only one GPRDataSector
      begin
        AGPREndAddr := HexToInt(GetPotentialNodeValue(LastGPRSectorNode.Attributes.GetNamedItem('edc:endaddr'), ''));
        AGPREndAddr := AGPREndAddr - 1;
      end
      else
      begin         //not sure when to use FirstSFRSectorNode or LastGPRAddress   (see PIC18F26K42.PIC, which returns a wrong result if using FirstSFRSectorNode)
        {AGPREndAddr := HexToInt(GetPotentialNodeValue(FirstSFRSectorNode.Attributes.GetNamedItem('edc:beginaddr'), ''));
        if FirstSFRSectorNode.ChildNodes.Count > 0 then
          if FirstSFRSectorNode.ChildNodes.Item[0].NodeName = 'edc:AdjustPoint' then   //see PIC18F24K20
          begin
            OffsetStr := GetPotentialNodeValue(FirstSFRSectorNode.ChildNodes.Item[0].Attributes.GetNamedItem('edc:offset'), '');
            if Pos('0x', OffsetStr) = 0 then
              AGPREndAddr := AGPREndAddr + StrToIntDef(OffsetStr, 0)   //assume AGPREndAddr is already set to the same address as AdjustPoint
            else
              AGPREndAddr := AGPREndAddr + Integer(HexToInt(OffsetStr));
          end; }

        AGPREndAddr := LastGPRAddress;  //The current implementation in P18F14K50.mlk, seems wrong, because most banks are not implemented. The above code is compatible with this approach.
        AGPREndAddr := AGPREndAddr - 1;
      end;
    end
    else
    begin
      AGPREndAddr := 0;
      AddToLog('FirstSFRSectorNode is nil in GetAccessBankRelatedValues');  //this would be a bug
    end;
  end
  else
  begin
    ALowMinAddr := AccessSFRMinAddress;
    ALowMaxAddr := AccessSFRMaxAddress - 1;
    AHighMinAddr := AccessSFRMaxAddress;
    AHighMaxAddr := FirstGPRAddress - 1;
    AGPREndAddr := LastGPRAddress;
  end;
end;


procedure AddAccessBankValues(AListOfAccessBankValues: TStringList);
var
  SFRDataSectorContainerNode: TDOMNode;
  AccessBankValue, LowMinAddr, LowMaxAddr, HighMinAddr, HighMaxAddr, GPREndAddr: Integer;
begin
  try
    SFRDataSectorContainerNode := GetSFRDataSectorNodeContainer;
  except
    on E: Exception do
      AListOfAccessBankValues.Add(E.Message);
  end;

  GetAccessBankRelatedValues(SFRDataSectorContainerNode, AccessBankValue, LowMinAddr, LowMaxAddr, HighMinAddr, HighMaxAddr, GPREndAddr);

  if AccessBankValue = -1 then  //this should happen on PIC10F, PIC12F, PIC16F.
    Exit;

  AListOfAccessBankValues.Add('AccessBank=0x' + IntToHex(AccessBankValue, 4));
  if (LowMinAddr <> 0) and (LowMaxAddr <> 0) then
  begin
    AListOfAccessBankValues.Add('AccessBank_LowMinAddr=0x' + IntToHex(LowMinAddr, 4));
    AListOfAccessBankValues.Add('AccessBank_LowMaxAddr=0x' + IntToHex(LowMaxAddr, 4));
    AListOfAccessBankValues.Add('AccessBank_HighMinAddr=0x' + IntToHex(HighMinAddr, 4));
    AListOfAccessBankValues.Add('AccessBank_HighMaxAddr=0x' + IntToHex(HighMaxAddr, 4));
  end;

  AListOfAccessBankValues.Add('AccessBank_GPREndAddr=0x' + IntToHex(GPREndAddr, 4));
end;


procedure GetAdjustPointAddresses(ANode: TDOMNode; AIsFirstAdjustPoint: Boolean; ALastGPRAddress: Integer; AIsLastEntryInSector: Boolean; var BeginAddrStr, EndAddrStr: string);
var
  OffsetStr: string;
  Offset: Integer;
  BeginAddr: Integer;
begin
  BeginAddrStr := GetPotentialNodeValue(ANode.Attributes.GetNamedItem('edc:_addr'), '');
  OffsetStr := GetPotentialNodeValue(ANode.Attributes.GetNamedItem('edc:offset'), '');

  if Pos('0x', OffsetStr) = 0 then
    Offset := StrToIntDef(OffsetStr, 0)
  else
    Offset := HexToInt(OffsetStr);

  BeginAddr := HexToInt(BeginAddrStr);

  if AIsLastEntryInSector then
    EndAddrStr := '0x' + IntToHex(BeginAddr + Offset, 4)
  else
    EndAddrStr := '0x' + IntToHex(BeginAddr + Offset - 1, 4);

  if AIsFirstAdjustPoint then  //when the very first "SFR" is a blank
  begin
    if ALastGPRAddress < BeginAddr then
      BeginAddrStr := '0x' + IntToHex(ALastGPRAddress, 4)       //GPR, then AdjustPoint, then SFR
    else
      BeginAddrStr := '0x' + IntToHex(BeginAddr, 4);            //AdjustPoint, then SFR (probably GPR is somewhere far away, after all SFRs)
  end
  else
    BeginAddrStr := '0x' + IntToHex(BeginAddr, 4);
end;


procedure AddBadRAMEntry(AListOfBadRAM: TStringList; ACurrentNode: TDOMNode;
                         AIsFirstAdjustPoint: Boolean; ALastGPRAddress: Integer; AIsLastEntryInSector: Boolean;
                         AOldBeginAddrStr, AOldEndAddrStr: string; var ABeginAddrStr, AEndAddrStr: string);
var
  OldAddr: Integer;
begin
  GetAdjustPointAddresses(ACurrentNode, AIsFirstAdjustPoint, ALastGPRAddress, AIsLastEntryInSector, ABeginAddrStr, AEndAddrStr);
  OldAddr := HexToInt(AOldEndAddrStr);

  if {(Integer(HexToInt(ABeginAddrStr)) = OldAddr) or} (Integer(HexToInt(ABeginAddrStr)) = OldAddr + 1) then
  begin    //merge with next entry
    if AListOfBadRAM.Count > 0 then  //overwrite
    begin
      AListOfBadRAM.Strings[AListOfBadRAM.Count - 1] := AOldBeginAddrStr + CBitNamesSeparator + AEndAddrStr;  //old begin, current end
      ABeginAddrStr := AOldBeginAddrStr;
    end;
  end
  else
    AListOfBadRAM.Add(ABeginAddrStr + CBitNamesSeparator + AEndAddrStr);
end;


procedure AddDPRToSFRBadRAM(AListOfBadRAM: TStringList; ADPRNode, ASFRNode: TDOMNode);
var
  i, Size, DPREndAddr, LastPieceSize: Integer;
  DPREndAddrStr, SFRBeginAddrStr: string;
  BadRAMBeginAddrStr, BadRAMEndAddrStr: string;
begin
  DPREndAddrStr := GetPotentialNodeValue(ADPRNode.Attributes.GetNamedItem('edc:endaddr'), '');
  SFRBeginAddrStr := GetPotentialNodeValue(ASFRNode.Attributes.GetNamedItem('edc:beginaddr'), '');
  DPREndAddr := HexToInt(DPREndAddrStr);

  Size := HexToInt(SFRBeginAddrStr) - DPREndAddr;

  for i := 0 to (Size shr 8) - 1 do
  begin
    BadRAMBeginAddrStr := '0x' + IntToHex(DPREndAddr + i shl 8, 4);
    BadRAMEndAddrStr := '0x' + IntToHex(DPREndAddr + (i + 1) shl 8 - 1, 4);
    AListOfBadRAM.Add(BadRAMBeginAddrStr + CBitNamesSeparator + BadRAMEndAddrStr);
  end;

  LastPieceSize := Size - (Size shr 8) shl 8;
  if LastPieceSize > 0 then
  begin
    BadRAMBeginAddrStr := '0x' + IntToHex(DPREndAddr + Size - LastPieceSize, 4);
    BadRAMEndAddrStr := '0x' + IntToHex(DPREndAddr + Size - 1, 4);
    AListOfBadRAM.Add(BadRAMBeginAddrStr + CBitNamesSeparator + BadRAMEndAddrStr);
  end;
end;


procedure GetPIC8bitBadRAM(AListOfBadRAM: TStringList; AddUnmarkedEndpoints: LongBool);
var
  BeginAddrStr, EndAddrStr, OldBeginAddrStr, OldEndAddrStr: string;
  TempBeginAddrStr, TempEndAddrStr: string;
  SFRDataSectorNode, SFRDataSectorContainerNode: TDOMNode;
  CurrentNode, CurrentSubNode: TDOMNode;
  i, j, k: Integer;
  FirstSFRDataSectorIndex, LastSFRDataSectorIndex: Integer;
  FirstGPRAddress, LastGPRAddress: Integer;
  IsFirstAdjustPoint, IsLastEntryInSector, PrevNodeIsGPR: Boolean;
begin
  try
    SFRDataSectorContainerNode := GetSFRDataSectorNodeContainer;
  except
    on E: Exception do
      AListOfBadRAM.Add(E.Message);
  end;

  GetGPRSFRBoundary(SFRDataSectorContainerNode, FirstSFRDataSectorIndex, LastSFRDataSectorIndex, FirstGPRAddress, LastGPRAddress);

  BeginAddrStr := '';
  EndAddrStr := '';

  for j := 0 to SFRDataSectorContainerNode.ChildNodes.Count - 1 do
  begin
    PrevNodeIsGPR := (j > 0) and (SFRDataSectorContainerNode.ChildNodes.Item[j - 1].NodeName = 'edc:GPRDataSector');

    if SFRDataSectorContainerNode.ChildNodes.Item[j].NodeName = 'edc:SFRDataSector' then
    begin
      if (j > 0) and (SFRDataSectorContainerNode.ChildNodes.Item[j - 1].NodeName = 'edc:DPRDataSector') then //see PIC18F14K50.PIC
        AddDPRToSFRBadRAM(AListOfBadRAM,
                          SFRDataSectorContainerNode.ChildNodes.Item[j - 1],
                          SFRDataSectorContainerNode.ChildNodes.Item[j]);

      SFRDataSectorNode := SFRDataSectorContainerNode.ChildNodes.Item[j];

      if SFRDataSectorNode <> nil then
      begin
        if SFRDataSectorNode.ChildNodes.Count = 0 then  //there are empty SFR sectors
        begin
          BeginAddrStr := GetPotentialNodeValue(SFRDataSectorNode.Attributes.GetNamedItem('edc:beginaddr'), '');
          EndAddrStr := '0x' + IntToHex(HexToInt(GetPotentialNodeValue(SFRDataSectorNode.Attributes.GetNamedItem('edc:endaddr'), '')) - 1, 4);
          AListOfBadRAM.Add(BeginAddrStr + CBitNamesSeparator + EndAddrStr);
        end
        else
          for i := 0 to SFRDataSectorNode.ChildNodes.Count - 1 do
          begin
            CurrentNode := SFRDataSectorNode.ChildNodes.Item[i];
            IsLastEntryInSector := i = SFRDataSectorNode.ChildNodes.Count - 1;

            if (CurrentNode.NodeName = 'edc:AdjustPoint') {or (CurrentNode.NodeName = 'edc:SFRDef')} then  /////////////the second condition needs more constraints for the case of having a valid SFR, after a GPR sector with a blank between them.  See PIC18F1230.PIC.
            begin
              IsFirstAdjustPoint := (i = 0) and (j = FirstSFRDataSectorIndex) and PrevNodeIsGPR;
              OldBeginAddrStr := BeginAddrStr;
              OldEndAddrStr := EndAddrStr;

              AddBadRAMEntry(AListOfBadRAM, CurrentNode, IsFirstAdjustPoint, LastGPRAddress, IsLastEntryInSector, OldBeginAddrStr, OldEndAddrStr, BeginAddrStr, EndAddrStr);
            end //AdjustPoint
            else
              if CurrentNode.NodeName = 'edc:JoinedSFRDef' then
              begin
                for k := 0 to CurrentNode.ChildNodes.Count - 1 do
                begin
                  CurrentSubNode := CurrentNode.ChildNodes.Item[k];
                  if CurrentSubNode.NodeName = 'edc:AdjustPoint' then
                  begin
                    IsFirstAdjustPoint := (k = 0) and (j = FirstSFRDataSectorIndex);
                    OldBeginAddrStr := BeginAddrStr;
                    OldEndAddrStr := EndAddrStr;

                    AddBadRAMEntry(AListOfBadRAM, CurrentSubNode, IsFirstAdjustPoint, LastGPRAddress, IsLastEntryInSector and (k = CurrentNode.ChildNodes.Count - 1), OldBeginAddrStr, OldEndAddrStr, BeginAddrStr, EndAddrStr);
                  end //AdjustPoint
                end;
              end; //if


            if AddUnmarkedEndpoints then
              if IsLastEntryInSector then
              begin
                TempBeginAddrStr := GetPotentialNodeValue(CurrentNode.Attributes.GetNamedItem('edc:_addr'), '');
                TempEndAddrStr := '0x' + IntToHex(HexToInt(GetPotentialNodeValue(SFRDataSectorNode.Attributes.GetNamedItem('edc:endaddr'), '')) - 1, 4);

                if HexToInt(TempEndAddrStr) - HexToInt(TempBeginAddrStr) > 0 then
                begin
                  TempBeginAddrStr := '0x' + IntToHex(Integer(HexToInt(TempBeginAddrStr) + 1), 4);
                  AListOfBadRAM.Add(TempBeginAddrStr + CBitNamesSeparator + TempEndAddrStr);
                end;
              end;
          end; //for i
      end; //if
    end; // for j, if
  end; // for j
end;


procedure GetPIC16bitBadRAM(AListOfBadRAM: TStringList; AddUnmarkedEndpoints: LongBool);
var
  BeginAddrStr, EndAddrStr, OffsetStr: string;
  SFREndAddrStr: string;
  SFRDataSectorNode, SFRDataSectorContainerNode: TDOMNode;

  i, Offset: Integer;
begin
  try
    SFRDataSectorContainerNode := GetSFRDataSectorNodeContainer;
  except
    on E: Exception do
      AListOfBadRAM.Add(E.Message);
  end;

  SFRDataSectorNode := SFRDataSectorContainerNode.FindNode('edc:SFRDataSector');

  if SFRDataSectorNode <> nil then
  begin
    SFREndAddrStr := GetPotentialNodeValue(SFRDataSectorNode.Attributes.GetNamedItem('edc:endaddr'), '');
    if SFREndAddrStr = '' then
      SFREndAddrStr := GetPotentialNodeValue(SFRDataSectorNode.Attributes.GetNamedItem('edc:endaddr'), '');

    for i := 0 to SFRDataSectorNode.ChildNodes.Count - 1 do
      if SFRDataSectorNode.ChildNodes.Item[i].NodeName = 'edc:AdjustPoint' then
      begin
        BeginAddrStr := GetPotentialNodeValue(SFRDataSectorNode.ChildNodes.Item[i].Attributes.GetNamedItem('edc:_addr'), '');
        OffsetStr := GetPotentialNodeValue(SFRDataSectorNode.ChildNodes.Item[i].Attributes.GetNamedItem('edc:offset'), '');

        if Pos('0x', OffsetStr) = 0 then
          Offset := StrToIntDef(OffsetStr, 0)
        else
          Offset := HexToInt(OffsetStr);

        EndAddrStr := '0x' + IntToHex(Integer(HexToInt(BeginAddrStr)) + Offset - 1, 1);
        BeginAddrStr := '0x' + IntToHex(Integer(HexToInt(BeginAddrStr)), 1);

        AListOfBadRAM.Add(BeginAddrStr + CBitNamesSeparator + EndAddrStr);
      end;

    //from SFR to user RAM:
    for i := SFRDataSectorNode.ChildNodes.Count - 1 downto 0 do
      if SFRDataSectorNode.ChildNodes.Item[i].NodeName = 'edc:SFRDef' then
      begin
        BeginAddrStr := GetPotentialNodeValue(SFRDataSectorNode.ChildNodes.Item[i].Attributes.GetNamedItem('edc:_addr'), '');
        BeginAddrStr := '0x' + IntToHex(Integer(HexToInt(BeginAddrStr)) + 2, 1); //next address location after last SFR
        SFREndAddrStr := '0x' + IntToHex(Integer(HexToInt(SFREndAddrStr)) - 1, 1);  //assume that the next section is user RAM / XRAM

        AListOfBadRAM.Add(BeginAddrStr + CBitNamesSeparator + SFREndAddrStr);
        Break; //last SFR
      end;
  end
  else
    AddToLog('SFRDataSectorNode not found');
end;


//This function assumes that the string is already allocated and is big enough to fit the plugin name
//Returns a CRLF / LF separated list of flash related values, like __BOOT_FLASH_SIZE, __FLASH_SIZE, _FLASH_ERASE, _FLASH_WRITE_LATCH etc.
//Each line is a "key=value" pair, so that each architecture gets the required data. Some keys will have no value.
function GetBadRAM(ABadRAM: Pointer; AddUnmarkedEndpoints: LongBool): Integer; cdecl;
const
  CArchGetBadRAM: array[TArcBitSizeType] of TArchGetBadRAMInfo =
    (@GetPIC8bitBadRAM, @GetPIC16bitBadRAM, @GetPIC16bitBadRAM);
var
  ListOfBADRAM: TStringList;
  BADRAMList: string;
begin
  PluginLastError := '';

  try
    ListOfBADRAM := TStringList.Create;
    try
      try
        try
          if PICFile = nil then
          begin
            ListOfBADRAM.Add('PICFile not loaded.');
            Exit;
          end;

          CArchGetBadRAM[PluginArcBitSizeType](ListOfBADRAM, AddUnmarkedEndpoints);
        except
          on E: Exception do
          begin
            PluginLastError := 'Exception on GetBadRAM: ' + E.Message;
            ListOfBADRAM.Add(PluginLastError);
          end;
        end;
      finally
        BADRAMList := ListOfBADRAM.Text;
      end;
    finally
      ListOfBADRAM.Free;
    end;
  finally
    Result := SetPointedContentFromString(BADRAMList, ABadRAM, CMaxSharedGeneratedFileContent);
  end;
end;


//This function assumes that the string is already allocated and is big enough to fit the plugin name
//Returns a CRLF / LF separated list of access bank related values, like AccessBank, LowMin, LowMax, HighMin, HighMax, GPREnd.
//Depending on the address order of SFR and GPR registers, either AccessBank or LowMin, LowMax, HighMin, HighMax values are valid.
//Each line is a "key=value" pair. Some keys will have no value.
function GetAccessBank(AAccessBank: Pointer): Integer; cdecl;
var
  ListOfAccessBank: TStringList;
  AccessBankList: string;
begin
  PluginLastError := '';

  try
    ListOfAccessBank := TStringList.Create;
    try
      try
        try
          if PICFile = nil then
          begin
            ListOfAccessBank.Add('PICFile not loaded.');
            Exit;
          end;

          AddAccessBankValues(ListOfAccessBank);
        except
          on E: Exception do
          begin
            PluginLastError := 'Exception on GetBadRAM: ' + E.Message;
            ListOfAccessBank.Add(PluginLastError);
          end;
        end;
      finally
        AccessBankList := ListOfAccessBank.Text;
      end;
    finally
      ListOfAccessBank.Free;
    end;
  finally
    Result := SetPointedContentFromString(AccessBankList, AAccessBank, CMaxSharedGeneratedFileContent);
  end;
end;


procedure SetArcBitSizeTypeByArcName;
var
  Name: string;
begin
  Name := GetArchDefName;
  case Name of
    '16xxxx', '18xxxx', //10F3xx, 12F 16F, 18F
    '16x5x': //10F2xx, 12F
       PluginArcBitSizeType := abs8bit;

    '24xxxx', '30xxxx', '33xxxx':
      PluginArcBitSizeType := abs16bit;

    '32xxxx',   //PIC32 MX, MM, MK, MZ
    'arm32bit': //PIC32 CM, CX
      PluginArcBitSizeType := abs32bit;

    else
      AddToLog('Found unknown architecture name: ' + Name);
  end;
end;

end.

