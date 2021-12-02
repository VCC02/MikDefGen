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

unit PICInterrupts;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils;


function GetListOfInterrupts(AInteruptsList: Pointer; GetAlternateVT, AConvertToUpperCase: LongBool): Integer; cdecl;


implementation


uses
  PluginUtils, PICUtils, DOM, PluginInternals;

const
  CArcReservedName: array[TArcBitSizeType] of string = ('RESERVED', 'INTERRUPT', 'RESERVED');


function FormatInterruptsOn8bit(var AllInterrupts: TStringArray): string;
var
  i: Integer;
  IntCount: Integer;
  IntCountStr: string;
begin
  Result := '';
  IntCount:= 0;

  for i := 0 to Length(AllInterrupts) - 1 do
    if AllInterrupts[i] = '' then
    begin
      IntCountStr := IntToStr(IntCount);
      if IntCount < 10 then
        IntCountStr := '0' + IntCountStr;

      AllInterrupts[i] := CArcReservedName[PluginArcBitSizeType] + IntCountStr;
      Inc(IntCount);
    end;

  for i := 0 to Length(AllInterrupts) - 1 do
  begin
    AllInterrupts[i] := 'IVT_' + AllInterrupts[i];
    Result := Result + AllInterrupts[i] + '=' + IntToStr(i) + LineEnding;
  end;
end;


function FormatInterruptsOn16bit(var AllInterrupts: TStringArray; AGetAlternateVT: LongBool; AAIVTOffset: Integer): string;
var
  i: Integer;
begin
  Result := '';

  for i := 0 to Length(AllInterrupts) - 1 do
    if AllInterrupts[i] = '' then
    begin
      AllInterrupts[i] := CArcReservedName[PluginArcBitSizeType] + IntToStr(i - 4 * 2);  //4 is the overall offset,  2 is the step (by 16-bit)
      if AGetAlternateVT then
        AllInterrupts[i] := 'ALT' + AllInterrupts[i];
    end;

  if AGetAlternateVT then
    Dec(AAIVTOffset, 4);

  for i := 0 to Length(AllInterrupts) - 1 do
  begin
    AllInterrupts[i] := 'IVT_ADDR_' + AllInterrupts[i];
    if AGetAlternateVT then
      AllInterrupts[i] := 'A' + AllInterrupts[i];

    Result := Result + AllInterrupts[i] + '=0x' + IntToHex(4 + i shl 1 + AAIVTOffset, 4) + LineEnding;
  end;
end;


function FormatInterruptsOn32bit(var AllInterrupts: TStringArray): string;
var
  i: Integer;
begin
  Result := '';

  for i := 0 to Length(AllInterrupts) - 1 do
    if AllInterrupts[i] = '' then
      AllInterrupts[i] := CArcReservedName[PluginArcBitSizeType] + IntToStr(i);

  for i := 0 to Length(AllInterrupts) - 1 do
  begin
    AllInterrupts[i] := 'IVT_' + AllInterrupts[i];
    Result := Result + AllInterrupts[i] + '=0x' + IntToHex(i, 4) + LineEnding;
  end;
end;


function GetInterruptNode(AGetAlternateVT: LongBool; out AAIVTFound: Boolean; out AAIVTOffset: Integer): TDOMNode;
var
  InterruptNodeList: TDOMNodeList;
  ProgramSpaceNodeList: TDOMNodeList;
  i: Integer;
  AIVTNode: TDOMNode;
begin
  Result := nil;
  InterruptNodeList := PICFile.GetElementsByTagName('edc:InterruptList');
  AAIVTFound := False;

  if InterruptNodeList.Count = 0 then
    Exit;

  if AGetAlternateVT then
  begin
    ProgramSpaceNodeList := PICFile.GetElementsByTagName('edc:ProgramSpace');
    AAIVTFound := False;

    if ProgramSpaceNodeList.Count > 0 then
      for i := 0 to ProgramSpaceNodeList.Item[0].ChildNodes.Count - 1 do
        if ProgramSpaceNodeList.Item[0].ChildNodes.Item[i].NodeName = 'edc:AltVectorSector' then
        begin
          AIVTNode := ProgramSpaceNodeList.Item[0].ChildNodes.Item[i];
          AAIVTOffset := HexToInt(GetPotentialNodeValue(AIVTNode.Attributes.GetNamedItem('edc:beginaddr'), '0'));
          AAIVTFound := True;
          Break;
        end;
  end;

  Result := InterruptNodeList.Item[0];   //  <edc:InterruptList
end;


procedure ReadInterruptListFromFile(AInterruptNode: TDOMNode; AGetAlternateVT, AConvertToUpperCase: LongBool; var AllInterrupts: TStringArray);
var
  InterruptName, InterruptIRQ: string;
  i: Integer;
  InterruptIRQInt: Integer;
begin
  if PluginArcBitSizeType = abs16bit then
    SetLength(AllInterrupts, 128 - 2)  //inc by 2 (so, 256/2 = 128), then start at address 4 (2*2)
  else
    SetLength(AllInterrupts, AInterruptNode.ChildNodes.Count);  //Start with the largest available count. Usually this is not enough, because of reserved interrupts.

  for i := 0 to AInterruptNode.ChildNodes.Count - 1 do
  begin
    if AInterruptNode.ChildNodes.Item[i].NodeName = 'edc:Trap' then
    begin
      InterruptName := GetPotentialNodeValue(AInterruptNode.ChildNodes.Item[i].Attributes.GetNamedItem('edc:cname'), '');
      InterruptIRQInt := i;   //this is the case for traps (0..7)

      if AConvertToUpperCase then
        AllInterrupts[i] := UpperCase(InterruptName)
      else
        AllInterrupts[i] := InterruptName;
    end;

    if AInterruptNode.ChildNodes.Item[i].NodeName = 'edc:Interrupt' then
    begin
      InterruptName := GetPotentialNodeValue(AInterruptNode.ChildNodes.Item[i].Attributes.GetNamedItem('edc:cname'), '');
      InterruptIRQ := GetPotentialNodeValue(AInterruptNode.ChildNodes.Item[i].Attributes.GetNamedItem('edc:irq'), '');
      if InterruptIRQ = '' then
        InterruptIRQInt := i
      else
        InterruptIRQInt := StrToIntDef(InterruptIRQ, 512); //512 is some unlikely value

      if PluginArcBitSizeType = abs16bit then
      begin
        if i > 7 then    //traps are 0..7, interupts are 8..255+
          Inc(InterruptIRQInt, 8);   // 8 traps
      end;

      if InterruptIRQInt > Length(AllInterrupts) - 1 then
        SetLength(AllInterrupts, InterruptIRQInt + 1);
    end;

    if AConvertToUpperCase then
      AllInterrupts[InterruptIRQInt] := UpperCase(InterruptName)
    else
      AllInterrupts[InterruptIRQInt] := InterruptName;

    if (PluginArcBitSizeType = abs16bit) and AGetAlternateVT then
      AllInterrupts[InterruptIRQInt] := 'ALT' + AllInterrupts[InterruptIRQInt];
  end; //for
end;


//This function assumes that the string is already allocated and is big enough to fit the content
//The input file has to be loaded prior to calling this function.
//The returned content is a list of CRLF/LF separated key=value pairs.
function GetListOfInterrupts(AInteruptsList: Pointer; GetAlternateVT, AConvertToUpperCase: LongBool): Integer; cdecl;   //some devices will have a different name than the filename (see DSPIC33EDV64MC205.PIC  (edc version: 1.3.77))
var
  InterruptNode: TDOMNode;
  AllInterrupts: TStringArray;
  AllInterruptsStr: string;
  AIVTOffset: Integer;
  AIVTFound: Boolean;
begin
  AllInterruptsStr := '';
  PluginLastError := '';
  AIVTOffset := 0;

  try
    try
      if PICFile = nil then
      begin
        AllInterruptsStr := 'PICFile not loaded.';
        Exit;
      end;

      InterruptNode := GetInterruptNode(GetAlternateVT, AIVTFound, AIVTOffset);

      if (InterruptNode = nil) or (not AIVTFound and GetAlternateVT) then
      begin
        AllInterruptsStr := CNoContent;
        Exit;
      end;

      ReadInterruptListFromFile(InterruptNode, GetAlternateVT, AConvertToUpperCase, AllInterrupts);

      case PluginArcBitSizeType of
        abs8bit:
          AllInterruptsStr := FormatInterruptsOn8bit(AllInterrupts);

        abs16bit:
          AllInterruptsStr := FormatInterruptsOn16bit(AllInterrupts, GetAlternateVT, AIVTOffset);

        abs32bit:
          AllInterruptsStr := FormatInterruptsOn32bit(AllInterrupts);
      end;
    except
      on E: Exception do
      begin
        AllInterruptsStr := 'Exception on getting device name: ' + E.Message;
        PluginLastError := AllInterruptsStr;
      end;
    end;
  finally
    if AllInterruptsStr = '' then
      AllInterruptsStr := CNoContent;

    Result := SetPointedContentFromString(AllInterruptsStr, AInteruptsList);
    SetLength(AllInterrupts, 0);
  end;
end;

end.

