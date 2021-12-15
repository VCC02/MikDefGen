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

unit InPluginsCommonPICTests;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, MikDefGenInPlugins, MikDefGenTestUtils, PluginUtils;

procedure CommonTestGettingSFRNames(APlugin: PInPlugin; AExpectedHLSFRNames: PStrArr; AArraysLength: Integer);
procedure CommonTestGettingSFRs(APlugin: PInPlugin; AExpectedSFRNames, AExpectedSizes, AExpectedBitAvailabilities, AExpectedAddresses, AExpectedBitNames, AExpectedRegExtensions: PStrArr; AArraysLength: Integer);


implementation


function GetPluginLastErr(APlugin: PInPlugin): string;
begin
  try
    Result := APlugin^.GetPluginLastError;
  except
    Result := 'The plugin might not be loaded.';
  end;
end;


function GetPluginLog(APlugin: PInPlugin): string;
begin
  try
    Result := APlugin^.GetLogContent;
  except
    Result := 'The plugin might not be loaded.';
  end;
end;


procedure CommonTestGettingSFRNames(APlugin: PInPlugin; AExpectedHLSFRNames: PStrArr; AArraysLength: Integer);
var
  SFRNames: TStringList;
begin
  SFRNames := TStringList.Create;
  try
    APlugin^.GetListOfSFRNames(SFRNames);
    Expect(SFRNames).ToMatchContentOfStringArray(AExpectedHLSFRNames, AArraysLength);
  finally
    SFRNames.Free;
  end;
end;


procedure CommonTestGettingSFRs(APlugin: PInPlugin; AExpectedSFRNames, AExpectedSizes, AExpectedBitAvailabilities, AExpectedAddresses, AExpectedBitNames, AExpectedRegExtensions: PStrArr; AArraysLength: Integer);
var
  SFRNames, Sizes, BitAvailabilities, Addresses, BitNames, RegExtensions: TStringList;
  LastErr, Log: string;
begin
  CreateStringLists([@SFRNames, @Sizes, @BitAvailabilities, @Addresses, @BitNames, @RegExtensions]);

  try
    try
      APlugin^.GetListOfSFRs(SFRNames, Sizes, BitAvailabilities, Addresses, BitNames, RegExtensions);
      LastErr := GetPluginLastErr(APlugin);
      Log := GetPluginLog(APlugin);
    except
      on E: Exception do
      begin
        LastErr := GetPluginLastErr(APlugin);
        Log := GetPluginLog(APlugin);
        raise Exception.Create('Exception calling GetListOfSFRs: ' + E.Message +
                               '.  This is usually a plugin bug.  PluginLastError: ' + LastErr + LineEnding +
                               'Plugin log: ' + LineEnding + Log);
      end;
    end;

    Expect(SFRNames).ToMatchContentOfStringArray(AExpectedSFRNames, AArraysLength, 'List=SFRNames  PluginLastError: ' + LastErr);
    Expect(Sizes).ToMatchContentOfStringArray(AExpectedSizes, AArraysLength, 'List=Sizes  PluginLastError: ' + LastErr);
    Expect(BitAvailabilities).ToMatchContentOfStringArray(AExpectedBitAvailabilities, AArraysLength, 'List=BitAvailabilities  PluginLastError: ' + LastErr);
    Expect(Addresses).ToMatchContentOfStringArray(AExpectedAddresses, AArraysLength, 'List=Addresses  PluginLastError: ' + LastErr);
    Expect(BitNames).ToMatchContentOfStringArray(AExpectedBitNames, AArraysLength, 'List=BitNames  PluginLastError: ' + LastErr + LineEnding + 'Plugin log: ' + LineEnding + Log);
    Expect(RegExtensions).ToMatchContentOfStringArray(AExpectedRegExtensions, AArraysLength, 'List=RegExtensions  PluginLastError: ' + LastErr);
  finally
    FreeStringLists([@SFRNames, @Sizes, @BitAvailabilities, @Addresses, @BitNames, @RegExtensions]);
  end;
end;

end.

