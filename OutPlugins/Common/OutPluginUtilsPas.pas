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

unit OutPluginUtilsPas;

//for PIC, dsPIC, PIC32

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, PluginUtils, PluginInternals;

const
  CWorkingSpaceRegCountPIC: array[TArcBitSizeType] of Word = (21, 16, 32);


procedure AddDeviceNameToFile_Pas(AFileContent: TStringList; ADeviceName: string);
procedure AddComment_Pas(AFileContent: TStringList; AComment: string);
procedure AddIndividualBitAccessConstants_Pas(AFileContent: TStringList; AArcBitCount: Integer);
procedure AddLibConst_Pas(AFileContent: TStringList; AConstName, AConstType, AConstValue, AConstQualifier: string; ATotalNameLength, ATotalValueLength: Integer);
procedure AddWorkingSpaceRegisters_Pas(AFileContent: TStringList);
procedure AddSFR_Pas(AFileContent: TStringList; ASFRName, ASFRType, ASFRQualifiers, ASFRAddress: string; ATotalNameLength, ATotalQualifierLength: Integer);
procedure AddSFRBitsWithExtraName_Pas(AFileContent: TStringList; ARegisterName, AListOfBits, AListOfBitNames: string; ABitOrder: TBitOrder);


implementation


procedure AddDeviceNameToFile_Pas(AFileContent: TStringList; ADeviceName: string);
begin
  AFileContent.Add('unit ' + ADeviceName + ';');
end;


procedure AddComment_Pas(AFileContent: TStringList; AComment: string);
begin
  AFileContent.Add('// ' + AComment);
end;


procedure AddIndividualBitAccessConstants_Pas(AFileContent: TStringList; AArcBitCount: Integer);
var
  i: Integer;
  BitStr: string;
begin
  AddComment_Pas(AFileContent, 'Individual bit access constants');

  for i := 0 to AArcBitCount - 1 do
  begin
    BitStr := IntToStr(i);
    AFileContent.Add('const B' + BitStr + ' = ' + BitStr + ';');
  end;
end;


procedure AddLibConst_Pas(AFileContent: TStringList; AConstName, AConstType, AConstValue, AConstQualifier: string; ATotalNameLength, ATotalValueLength: Integer);
var
  Res: string;
begin
  //example:  const __FLASH_WRITE_LATCH : word = _FLASH_WRITE_LATCH;
  Res := 'const ' + AConstName + GenBlanks(ATotalNameLength - Length(AConstName));

  if AConstType <> '' then
    Res := Res + ': ' + AConstType + ' ';

  Res := Res + '=' +  GenBlanks(ATotalValueLength - Length(AConstValue)) + AConstValue + ';';

  if AConstQualifier <> '' then
    Res := Res + ' ' + AConstQualifier + ';';

  AFileContent.Add(Res);
end;


procedure AddWorkingSpaceRegisters_Pas(AFileContent: TStringList);
const
  CPrefix: array[TArcBitSizeType] of Char = ('R', 'W', 'R');
  CRegType: array[TArcBitSizeType] of string = ('byte', 'word', 'dword');
var
  i: Integer;
  FormatSpace: string;
  AArcBitShift: TArcBitSizeType;
begin
  AArcBitShift := PluginArcBitSizeType;
  AddComment_Pas(AFileContent, 'Working space registers');
  AFileContent.Add('var');

  FormatSpace := '  ';
  for i := 0 to CWorkingSpaceRegCountPIC[AArcBitShift] - 1 do
  begin
    if i > 9 then
      FormatSpace := ' ';

    //example:  R0  : byte; absolute 0x0000; rx;
    AFileContent.Add('  ' + CPrefix[AArcBitShift] + IntToStr(i) + FormatSpace + ': ' + CRegType[AArcBitShift] + '; absolute 0x' + IntToHex(i shl CArcBitShift[AArcBitShift], 4) + '; rx;');
  end;

  if AArcBitShift = abs32bit then
  begin
    AFileContent.Add('');
    AFileContent.Add('  GP  : dword; absolute 0x0004; rx;');
    AFileContent.Add('  SP  : dword; absolute 0x0074; rx;');
    AFileContent.Add('  RA  : dword; absolute 0x007C; rx;');
  end;
end;


//AQualifiers is a CRLF or LF separated strings. They are usually 'volatile', 'sfr', 'atomic'. E.g.:  volatile#13#10sfr#13#10atomic#13#10
procedure AddSFR_Pas(AFileContent: TStringList; ASFRName, ASFRType, ASFRQualifiers, ASFRAddress: string; ATotalNameLength, ATotalQualifierLength: Integer);
var
  Res: string;
  ListOfSFRQualifiers: TStringList;
  i: Integer;
begin
  Res := '  ' + ASFRName + GenBlanks(ATotalNameLength - Length(ASFRName)) + ':';

  if ASFRType <> '^byte' then
    Res := Res + ' ';

  Res := Res + ASFRType + '; absolute ' + ASFRAddress + ';';

  if ASFRQualifiers <> '' then
  begin
    ListOfSFRQualifiers := TStringList.Create;
    try
      ListOfSFRQualifiers.Text := ASFRQualifiers;
      for i := 0 to ListOfSFRQualifiers.Count - 1 do
      begin
        if i = 0 then
          Res := Res + GenBlanks(ATotalQualifierLength - Length(ListOfSFRQualifiers.Strings[i]));

        Res := Res + ' ' + ListOfSFRQualifiers.Strings[i] + ';';
      end;
    finally
      ListOfSFRQualifiers.Free;
    end;
  end;

  AFileContent.Add(Res);
end;


procedure AddOneSFRBitWithExtraName_Pas(AFileContent: TStringList; ARegisterName, ABitName: string; BitIndex: Integer);
var
  BitIndexStr: string;
begin
  BitIndexStr := IntToStr(BitIndex);

  AFileContent.Add('    const ' + ABitName + ' = ' + BitIndexStr + '; register;');
  AFileContent.Add('    var   ' + ABitName + '_bit : sbit at ' + ARegisterName + '.B' + BitIndexStr + ';');
end;


//List of bits is expected to be a one-line string of architecture bit length, the MCP format: '----------nnnnnn', MSB...LSB.
//List of bit names is a CRLF or LF separated list of bit names. For unimplemented bits, there are empty lines, also MSB...LSB.
procedure AddSFRBitsWithExtraName_Pas(AFileContent: TStringList; ARegisterName, AListOfBits, AListOfBitNames: string; ABitOrder: TBitOrder);
var
  i: Integer;
  ListOfBitNames: TStringList;
begin
  AFileContent.Add('    // ' + ARegisterName + ' bits');

  ListOfBitNames := TStringList.Create;
  try
    ListOfBitNames.Text := AListOfBitNames;

    if ABitOrder = boAsc then
    begin
      for i := 1 to Length(AListOfBits) do
        if AListOfBits[Length(AListOfBits) - i + 1] <> '-' then //if AListOfBits[i] in ['n', 'r', 'w', 'c', '0', '1'] then
          AddOneSFRBitWithExtraName_Pas(AFileContent, ARegisterName, ListOfBitNames.Strings[Length(AListOfBits) - i], i - 1);
    end
    else
    begin
      for i := Length(AListOfBits) downto 1 do
        if AListOfBits[Length(AListOfBits) - i + 1] <> '-' then //if AListOfBits[i] in ['n', 'r', 'w', 'c', '0', '1'] then
          AddOneSFRBitWithExtraName_Pas(AFileContent, ARegisterName, ListOfBitNames.Strings[Length(AListOfBits) - i], i - 1);
    end;
  finally
    ListOfBitNames.Free;
  end;
end;

end.

