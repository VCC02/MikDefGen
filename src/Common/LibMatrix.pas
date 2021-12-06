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

