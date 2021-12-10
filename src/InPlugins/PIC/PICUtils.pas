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

unit PICUtils;

{$mode ObjFPC}{$H+}
{$WARN 4105 off : Implicit string type conversion with potential data loss from "$1" to "$2"}
interface

uses
  Classes, SysUtils, DOM, PluginUtils;


threadvar
  PICFile: TXMLDocument;


function GetPotentialNodeValue(ANode: TDOMNode; AErrValue: string): string;
function HexCeilToClosestMSB(AValue: string; Digits: Integer = 1): string;

function GetDataSpaceNode: TDOMNode;
function GetSFRDataSectorNodeContainer(ADataSpaceNode: TDOMNode = nil): TDOMNode;
function GetCodeSectorNode: TDOMNode;
function GetConfigSectorNode: TDOMNode;
function GetEEPROMDataSectorNode: TDOMNode;


implementation


uses
  PluginInternals;


function GetPotentialNodeValue(ANode: TDOMNode; AErrValue: string): string;
begin
  if ANode <> nil then
    Result := ANode.NodeValue
  else
    Result := AErrValue;
end;


function CountBitsFromHexNumber(AValue: string): Integer;
var
  n: Integer;
  FirstDigit: Byte;
begin
  Result := 0;

  if Pos('0x', AValue) = 1 then
    Delete(AValue, 1, 2);

  if AValue = '' then
    Exit;

  //Delete useless 0s
  while Pos('0', AValue) = 1 do
    Delete(AValue, 1, 1);

  if AValue = '' then
    Exit;

  FirstDigit := HexToInt(AValue[1]);

  n := 0;
  repeat
    FirstDigit := FirstDigit shr 1;
    Inc(n);
  until FirstDigit = 0;

  Result := n + Length(Copy(AValue, 2, MaxInt)) shl 2;
end;


//0x55800 is rounded to 0x80000
//0x2ac00 is rounded to 0x40000
function HexCeilToClosestMSB(AValue: string; Digits: Integer = 1): string;
begin
  Result := '0x' + IntToHex((1 shl CountBitsFromHexNumber(AValue)), Digits);
end;


function GetDataSpaceNode: TDOMNode;
var
  TempNodeList: TDOMNodeList;
begin
  Result := nil;

  if PICFile = nil then
    raise Exception.Create('PICFile not loaded.');

  TempNodeList := PICFile.GetElementsByTagName('edc:DataSpace');
  if TempNodeList.Count = 0 then //no DataSpace
    Result := nil
  else
    Result := TempNodeList.Item[0];

  if Result = nil then
  begin
    TempNodeList := PICFile.GetElementsByTagName('edc:PhysicalSpace');
    if TempNodeList.Count = 0 then //no PhysicalSpace
      Result := nil
    else
      Result := TempNodeList.Item[0];
  end;
end;


function GetSFRDataSectorNodeContainer(ADataSpaceNode: TDOMNode = nil): TDOMNode;
begin
  if ADataSpaceNode = nil then
    ADataSpaceNode := GetDataSpaceNode;

  if ADataSpaceNode = nil then
    raise Exception.Create('Can''t get DataSpace node');

  Result := ADataSpaceNode.FindNode('edc:RegardlessOfMode');

  if (Result = nil) and (PluginArcBitSizeType in [abs8bit, abs16bit])  then  // do not exit for PIC32, there is no RegardlessOfMode
    raise Exception.Create('Can''t get RegardlessOfMode node')
  else
    if PluginArcBitSizeType = abs32bit then
      Result := ADataSpaceNode;
end;


function GetCodeSectorNodeFromNodeList(AProgramSpaceNodeList: TDOMNodeList): TDOMNode;
var
  i: Integer;
  ProgramSpaceNode: TDOMNode;
  RegionID: string;
begin
  Result := nil;
  for i := AProgramSpaceNodeList.Count - 1 downto 0 do
  begin
    ProgramSpaceNode := AProgramSpaceNodeList.Item[i];
    RegionID := GetPotentialNodeValue(ProgramSpaceNode.Attributes.GetNamedItem('edc:regionid'), '');

    if (ProgramSpaceNode.NodeName = 'edc:CodeSector') and
       (RegionID <> 'reserved') and
       (RegionID <> '_reserved') then
    begin
      Result := ProgramSpaceNode;
      Break; //can break, because it goes bottom-top. The highest value is expected first.
    end
  end; //for
end;


function GetConfigSectorNodeFromNodeList(AProgramSpaceNodeList: TDOMNodeList): TDOMNode;
var
  i: Integer;
  ProgramSpaceNode: TDOMNode;
  RegionID: string;
begin
  Result := nil;
  for i := AProgramSpaceNodeList.Count - 1 downto 0 do
  begin
    ProgramSpaceNode := AProgramSpaceNodeList.Item[i];
    RegionID := GetPotentialNodeValue(ProgramSpaceNode.Attributes.GetNamedItem('edc:regionid'), '');

    if ((ProgramSpaceNode.NodeName = 'edc:ConfigFuseSector') and ((RegionID = 'config') or (RegionID = '.config') or (RegionID = 'cfgmem'))) or
       ((ProgramSpaceNode.NodeName = 'edc:WORMHoleSector') and (RegionID = 'cfgmem')) or
       ((ProgramSpaceNode.NodeName = 'edc:ConfigFuseSector') and (RegionID = 'lowerbootaliasconfig'))  then
    begin
      Result := ProgramSpaceNode;
      Break; //can break, because it goes bottom-top. The highest value is expected first.
    end
  end; //for
end;


function GetEEPROMDataNodeFromNodeList(AProgramSpaceNodeList: TDOMNodeList): TDOMNode;
var
  i: Integer;
  ProgramSpaceNode: TDOMNode;
  RegionID: string;
begin
  Result := nil;
  for i := AProgramSpaceNodeList.Count - 1 downto 0 do
  begin
    ProgramSpaceNode := AProgramSpaceNodeList.Item[i];
    RegionID := GetPotentialNodeValue(ProgramSpaceNode.Attributes.GetNamedItem('edc:regionid'), '');

    if (ProgramSpaceNode.NodeName = 'edc:EEDataSector') and
       (RegionID = 'eedata') then
    begin
      Result := ProgramSpaceNode;
      Break; //can break, because it goes bottom-top. The highest value is expected first.
    end
  end; //for
end;


function GetProgramSubspaceNodeList(AProgramSpaceNodeList: TDOMNodeList): TDOMNodeList;
var
  ProgramSpaceNode: TDOMNode;
  i: Integer;
begin
  Result := nil;
  for i := 0 to AProgramSpaceNodeList.Count - 1 do
    begin
      ProgramSpaceNode := AProgramSpaceNodeList.Item[i];
      if (ProgramSpaceNode.NodeName = 'edc:ProgramSubspace') then
      begin
        Result := AProgramSpaceNodeList.Item[i].ChildNodes;
        Break;
      end;
    end;
end;


function GetCodeSectorNode: TDOMNode;
var
  ProgramSpaceNodeList: TDOMNodeList;
begin
  ProgramSpaceNodeList := PICFile.GetElementsByTagName('edc:ProgramSpace');

  if ProgramSpaceNodeList.Count = 0 then
    raise Exception.Create('Can''t find ProgramSpace tag');

  ProgramSpaceNodeList := ProgramSpaceNodeList.Item[0].ChildNodes;  //assume there is only one 'ProgramSpace' node (with or without subspaces)
  Result := GetCodeSectorNodeFromNodeList(ProgramSpaceNodeList);

  if Result = nil then
  begin
    ProgramSpaceNodeList := GetProgramSubspaceNodeList(ProgramSpaceNodeList);
    if ProgramSpaceNodeList = nil then
    begin
      Result := nil;
      Exit;
    end;

    Result := GetCodeSectorNodeFromNodeList(ProgramSpaceNodeList);
  end;
end;


function GetConfigSectorNode: TDOMNode;
var
  ProgramSpaceNodeList: TDOMNodeList;
begin
  ProgramSpaceNodeList := PICFile.GetElementsByTagName('edc:ProgramSpace');

  if ProgramSpaceNodeList.Count = 0 then
    ProgramSpaceNodeList := PICFile.GetElementsByTagName('edc:PhysicalSpace');

  if ProgramSpaceNodeList.Count = 0 then
    raise Exception.Create('Can''t find ProgramSpace tag');

  ProgramSpaceNodeList := ProgramSpaceNodeList.Item[0].ChildNodes;  //assume there is only one 'ProgramSpace' node (with or without subspaces)
  Result := GetConfigSectorNodeFromNodeList(ProgramSpaceNodeList);

  if Result = nil then
  begin
    ProgramSpaceNodeList := GetProgramSubspaceNodeList(ProgramSpaceNodeList);
    if ProgramSpaceNodeList = nil then
    begin
      Result := nil;
      Exit;
    end;

    Result := GetCodeSectorNodeFromNodeList(ProgramSpaceNodeList);
  end;
end;


function GetEEPROMDataSectorNode: TDOMNode;
var
  ProgramSpaceNodeList: TDOMNodeList;
begin
  ProgramSpaceNodeList := PICFile.GetElementsByTagName('edc:ProgramSpace');

  if ProgramSpaceNodeList.Count = 0 then
    ProgramSpaceNodeList := PICFile.GetElementsByTagName('edc:PhysicalSpace');

  if ProgramSpaceNodeList.Count = 0 then
    raise Exception.Create('Can''t find ProgramSpace tag');

  ProgramSpaceNodeList := ProgramSpaceNodeList.Item[0].ChildNodes;  //assume there is only one 'ProgramSpace' node (with or without subspaces)
  Result := GetEEPROMDataNodeFromNodeList(ProgramSpaceNodeList);

  if Result = nil then
  begin
    ProgramSpaceNodeList := GetProgramSubspaceNodeList(ProgramSpaceNodeList);
    if ProgramSpaceNodeList = nil then
    begin
      Result := nil;
      Exit;
    end;

    Result := GetEEPROMDataNodeFromNodeList(ProgramSpaceNodeList);
  end;
end;


begin
  PICFile := nil;

end.

