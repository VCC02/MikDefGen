{
    MikDefGen  - Tool for adding device support to compilers
    Copyright (C) 2021 VCC
    initial release date: 02 Dec 2021
    initial author: VCC

    This file is part of MikDefGen project.

    MikDefGen.LibSelMatrix  - Tool used to manage libray usage for devices.
    MikDefGen uses LibSel projects to generate "<LIBRARIES>" sections in mlk files.
    initial release date: 06 Dec 2021
    initial author: VCC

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

unit LibMatrix;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, PluginUtils;

type
  TLibMatrix = record
    FileName: string; //not full path, only the file name  - the file is expected to be in the same directory as the ini file mentioning it
    Language: TOutputLanguage;
    ArchitectureBitSize: TArcBitSizeType;
  end;

  TLibMatrixArr = array of TLibMatrix;


procedure LoadLibMatrixFromFile(AFileName: string; var ALibMatrix: TLibMatrixArr);
procedure SaveLibMatrixToFile(AFileName: string; var ALibMatrix: TLibMatrixArr);


implementation


uses
  IniFiles;


procedure LoadLibMatrixFromFile(AFileName: string; var ALibMatrix: TLibMatrixArr);
var
  Ini: TMemIniFile;
  i, n: Integer;
  Suffix: string;
begin
  Ini := TMemIniFile.Create(AFileName);
  try
    n := Ini.ReadInteger('Tables', 'Count', 0);
    SetLength(ALibMatrix, n);

    for i := 0 to n - 1 do
    begin
      Suffix := IntToStr(i);
      ALibMatrix[i].FileName := Ini.ReadString('Tables', 'FileName_' + Suffix, '');
      ALibMatrix[i].Language := TOutputLanguage(Ini.ReadInteger('Tables', 'Language_' + Suffix, 0));
      ALibMatrix[i].ArchitectureBitSize := TArcBitSizeType(Ini.ReadInteger('Tables', 'Architecture_' + Suffix, 0));
    end;
  finally
    Ini.Free;
  end;
end;


procedure SaveLibMatrixToFile(AFileName: string; var ALibMatrix: TLibMatrixArr);
var
  Ini: TMemIniFile;
  i, n: Integer;
  Suffix: string;
begin
  Ini := TMemIniFile.Create(AFileName);
  try
    n := Length(ALibMatrix);
    Ini.WriteInteger('Tables', 'Count', n);

    for i := 0 to n - 1 do
    begin
      Suffix := IntToStr(i);
      Ini.WriteString('Tables', 'FileName_' + Suffix, ALibMatrix[i].FileName);
      Ini.WriteInteger('Tables', 'Language_' + Suffix, Ord(ALibMatrix[i].Language));
      Ini.WriteInteger('Tables', 'Architecture_' + Suffix, Ord(ALibMatrix[i].ArchitectureBitSize));
    end;

    Ini.UpdateFile;
  finally
    Ini.Free;
  end;
end;

end.

