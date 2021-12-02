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

unit PluginUtils;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils;

const
  //this separator is used on bitnames, which are eventually separated by CRLF or LF
  CBitNamesSeparator = {$IFDEF Windows} '\/' {$ELSE} '\' {$ENDIF};  // CRLF  vs.  LF
  CNoContent = 'NoContent'; //plugins may return this string, to tell the executable, that no content is found for a particular section.

type
  TBitOrder = (boAsc, boDesc);
  TArcBitSizeType = (abs8bit, abs16bit, abs32bit);
  TOutputLanguage = (olPas, olBas, olC);

const
  CArcBitShift: array[TArcBitSizeType] of Byte = (0, 1, 2);
  CArcBitSize: array[TArcBitSizeType] of Byte = (8, 16, 32);


function GenBlanks(ACount: Integer): string;
function HexToInt(AHex: string): DWord;


implementation


function GenBlanks(ACount: Integer): string;
var
  i: Integer;
  Temp: array of Byte;
begin
  if ACount < 1 then
  begin
    Result := '';
    Exit;
  end;

  SetLength(Temp, ACount);
  SetLength(Result, ACount);

  for i := 0 to ACount - 1 do   //generate spaces into a temporary buffer, to avoid string concat
    Temp[i] := 32; // ' '

  Move(Temp[0], Result[1], ACount);
end;


function HexToInt(AHex: string): DWord;
var
  i, j: Integer;
  Offset: Byte;
begin
  if Pos('0x', AHex) = 1 then
    Delete(AHex, 1, 2);

  AHex := UpperCase(AHex);

  Result := 0;
  j := 0;
  for i := Length(AHex) downto 1 do
  begin
    if AHex[i] in ['0'..'9'] then
      Offset := 48
    else
      Offset := 65 - 10;

    Result := Result + (Byte(Ord(AHex[i]) - Offset)) shl j;
    Inc(j, 4);
  end;
end;



end.

