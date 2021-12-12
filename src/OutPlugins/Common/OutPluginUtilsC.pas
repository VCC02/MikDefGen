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

unit OutPluginUtilsC;

//for PIC, dsPIC, PIC32

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, PluginUtils, PluginInternals;

const
  CWorkingSpaceRegCountPIC: array[TArcBitSizeType] of Word = (21, 16, 32);


procedure AddDeviceNameToFile_C(AFileContent: TStringList; ADeviceName: string);
procedure AddComment_C(AFileContent: TStringList; AComment: string);
procedure AddIndividualBitAccessConstants_C(AFileContent: TStringList; AArcBitCount: Integer);
procedure AddLibConst_C(AFileContent: TStringList; AConstName, AConstType, AConstValue, AConstQualifier: string; ATotalNameLength, ATotalValueLength: Integer);
procedure AddWorkingSpaceRegisters_C(AFileContent: TStringList);
procedure AddSFR_C(AFileContent: TStringList; ASFRName, ASFRType, ASFRQualifiers, ASFRAddress: string; ATotalNameLength, ATotalQualifierLength: Integer);
procedure AddSFRBitsWithExtraName_C(AFileContent: TStringList; ARegisterName, AListOfBits, AListOfBitNames: string; ABitOrder: TBitOrder);


implementation


procedure AddDeviceNameToFile_C(AFileContent: TStringList; ADeviceName: string);
begin
  AddComment_C(AFileContent, ('Definition file for ' + ADeviceName));
end;


procedure AddComment_C(AFileContent: TStringList; AComment: string);
begin
  AFileContent.Add('// ' + AComment);
end;


procedure AddIndividualBitAccessConstants_C(AFileContent: TStringList; AArcBitCount: Integer);
var
  i: Integer;
  BitStr: string;
begin
  AddComment_C(AFileContent, 'Individual bit access constants');

  for i := 0 to AArcBitCount - 1 do
  begin
    BitStr := IntToStr(i);
    AFileContent.Add('const char B' + BitStr + ' = ' + BitStr + ';');
  end;
end;


procedure AddLibConst_C(AFileContent: TStringList; AConstName, AConstType, AConstValue, AConstQualifier: string; ATotalNameLength, ATotalValueLength: Integer);
var
  Res: string;
begin
  //example:  const __FLASH_WRITE_LATCH : word = _FLASH_WRITE_LATCH;
  Res := 'const ';
  if AConstQualifier <> '' then
    Res := Res + AConstQualifier + ' ';

  if AConstType <> '' then
    Res := Res + ' ' + AConstType + ' ';

  Res := Res + AConstName + GenBlanks(ATotalNameLength - Length(AConstName));
  Res := Res + '=' +  GenBlanks(ATotalValueLength - Length(AConstValue)) + AConstValue + ';';

  AFileContent.Add(Res);
end;


procedure AddWorkingSpaceRegisters_C(AFileContent: TStringList);
const
  CPrefix: array[TArcBitSizeType] of Char = ('R', 'W', 'R');
  CRegType: array[TArcBitSizeType] of string = ('short', 'int', 'long');
var
  i: Integer;
  FormatSpace: string;
  AArcBitShift: TArcBitSizeType;
begin
  AArcBitShift := PluginArcBitSizeType;
  AddComment_C(AFileContent, 'Working space registers');

  FormatSpace := '  ';
  for i := 0 to CWorkingSpaceRegCountPIC[AArcBitShift] - 1 do
  begin
    if i > 9 then
      FormatSpace := ' ';

    //example:  R0  : byte; absolute 0x0000; rx;
    AFileContent.Add('  rx unsigned ' + CRegType[AArcBitShift] + ' ' + CPrefix[AArcBitShift] + IntToStr(i) + FormatSpace + ' absolute 0x' + IntToHex(i shl CArcBitShift[AArcBitShift], 4) + ';');
  end;

  if AArcBitShift = abs32bit then
  begin
    AFileContent.Add('');
    AFileContent.Add('rx unsigned long GP absolute 0x0004');
    AFileContent.Add('rx unsigned long SP absolute 0x0074');
    AFileContent.Add('rx unsigned long RA absolute 0x007C');
  end;
end;


//AQualifiers is a CRLF or LF separated strings. They are usually 'volatile', 'sfr', 'atomic'. E.g.:  volatile#13#10sfr#13#10atomic#13#10
procedure AddSFR_C(AFileContent: TStringList; ASFRName, ASFRType, ASFRQualifiers, ASFRAddress: string; ATotalNameLength, ATotalQualifierLength: Integer);
var
  Res: string;
  ListOfSFRQualifiers: TStringList;
  i: Integer;
  PosOfKeyword: Integer;
begin
  Res := '';
  if ASFRQualifiers <> '' then
  begin
    ListOfSFRQualifiers := TStringList.Create;
    try
      ListOfSFRQualifiers.Text := ASFRQualifiers;
      for i := 0 to ListOfSFRQualifiers.Count - 1 do
      begin
        if i = 0 then
          Res := Res + GenBlanks(ATotalQualifierLength - Length(ListOfSFRQualifiers.Strings[i]));

        Res := Res + ' ' + ListOfSFRQualifiers.Strings[i];
      end;
    finally
      ListOfSFRQualifiers.Free;
    end;
  end;

  if ASFRType = 'const short *' then   //for TBLPTR
  begin
    Res := Res + ' const register';
    Res := StringReplace(Res, 'volatile sfr', '', [rfReplaceAll]);
    ASFRType := ' short *';
  end;

  if ASFRType <> 'short *' then
    Res := Res + ' '
  else
  begin
    Res := Res + ' register ';
    PosOfKeyword := Pos('sfr ', Res);

    if PosOfKeyword > 0 then
      Delete(Res, PosOfKeyword, 4);

    PosOfKeyword := Pos(' register', Res);
    if PosOfKeyword > 0 then
      Delete(Res, PosOfKeyword, 1);
  end;

  Res := Res + 'unsigned ' + ASFRType;

  Res := Res + ' ' + ASFRName + GenBlanks(ATotalNameLength - Length(ASFRName)) + ' ';
  Res := Res +  ' absolute ' + ASFRAddress + ';';

  AFileContent.Add(Res);
end;


procedure AddOneSFRBitWithExtraName_C(AFileContent: TStringList; ARegisterName, ABitName: string; BitIndex: Integer);
var
  BitIndexStr: string;
begin
  BitIndexStr := IntToStr(BitIndex);

  AFileContent.Add('    const register unsigned short int ' + ABitName + ' = ' + BitIndexStr + ';');
  AFileContent.Add('    sbit  ' + ABitName + '_bit at ' + ARegisterName + '.B' + BitIndexStr + ';');
end;


//List of bits is expected to be a one-line string of architecture bit length, the MCP format: '----------nnnnnn', MSB...LSB.
//List of bit names is a CRLF or LF separated list of bit names. For unimplemented bits, there are empty lines, also MSB...LSB.
procedure AddSFRBitsWithExtraName_C(AFileContent: TStringList; ARegisterName, AListOfBits, AListOfBitNames: string; ABitOrder: TBitOrder);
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
          AddOneSFRBitWithExtraName_C(AFileContent, ARegisterName, ListOfBitNames.Strings[Length(AListOfBits) - i], i - 1);
    end
    else
    begin
      for i := Length(AListOfBits) downto 1 do
        if AListOfBits[Length(AListOfBits) - i + 1] <> '-' then //if AListOfBits[i] in ['n', 'r', 'w', 'c', '0', '1'] then
          AddOneSFRBitWithExtraName_C(AFileContent, ARegisterName, ListOfBitNames.Strings[Length(AListOfBits) - i], i - 1);
    end;
  finally
    ListOfBitNames.Free;
  end;
end;

end.

