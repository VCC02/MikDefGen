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

unit PICSFRs;

{$mode ObjFPC}{$H+}
{$WARN 4104 off : Implicit string type conversion from "$1" to "$2"}
{$WARN 4105 off : Implicit string type conversion with potential data loss from "$1" to "$2"}
interface

uses
  Classes, SysUtils, PICSFRTypes, PluginUtils;


function GetListOfSFRNames(AListOfNames: Pointer): Integer; cdecl;
procedure GetListOfSFRs(AList: PSerializedSFRs); cdecl;
procedure GetListOfDPRs(AList: PSerializedDPRs); cdecl;


implementation


uses
  PICUtils, DOM, MikDefGenConsts, PluginInternals, IniFiles;


threadvar
  ListOfOffsetBitNames: TStringList;
  ListOfOffsetBitNameOffsets: TStringList;


function IsReservedWord(AName: string): Boolean;
const
  CResWords: array[0..26] of string = ('BIT', 'SBIT', 'IN', 'OUT', 'ON', 'MOD', 'DIV', 'UNIT', 'MODULE', 'INT', 'PROGRAM',
                                       'REPEAT', 'AS', 'OF', 'IS', 'CSTR', 'DIM', 'IF', 'DO', 'TO', 'BEGIN', 'END',
                                       'LO', 'LOW', 'HI', 'HIGH', 'DATA');
var
  i: Integer;
  ANameUpperCase: string;
begin
  Result := False;
  ANameUpperCase := UpperCase(AName);

  for i := 0 to High(CResWords) do
    if ANameUpperCase = CResWords[i] then
    begin
      Result := True;
      Exit;
    end;
end;


procedure AddAliasListAsSFR(AListOfSFRs: TStringList; ASFRDefNode: TDOMNode);
var
  i: Integer;
  AliasList: TDOMNodeList;
  AliasListNode: TDOMNode;
begin
  AliasListNode := ASFRDefNode.FindNode('edc:AliasList');
  if AliasListNode <> nil then
  begin
    AliasList := AliasListNode.GetChildNodes;
    for i := 0 to AliasList.Count - 1 do
      if AliasList.Item[i].NodeName = 'edc:LegacyAlias' then
        AListOfSFRs.Add(GetPotentialNodeValue(AliasList.Item[i].Attributes.GetNamedItem('edc:cname'), 'unknown_alias'));
  end;
end;


//Only top level SFRs are added to the list  (i.e. TOSL, TOSH, TOSU, which are part of TOS, will not be added).
function GetListOfSFRNames(AListOfNames: Pointer): Integer; cdecl;
var
  SFRs: TStringList;
  SFRsAsString: string;
  i, j: Integer;
  RegardlessOfModeNode: TDOMNode;
  RegardlessOfModeNodes: TDOMNodeList;
  SFRDataSectorNodes: TDOMNodeList;
  SFRName: string;
begin
  SFRs := TStringList.Create;
  try
    try
      try
        RegardlessOfModeNode := GetSFRDataSectorNodeContainer;
        if RegardlessOfModeNode = nil then
          SFRs.Add('Can''t get RegardlessOfMode node');
      except
        on E: Exception do
        begin
          SFRs.Add('Can''t get RegardlessOfMode node. Exception: ' + E.Message);
          Exit;
        end;
      end;

      RegardlessOfModeNodes := RegardlessOfModeNode.ChildNodes;
      for i := 0 to RegardlessOfModeNodes.Count - 1 do
        if RegardlessOfModeNodes.Item[i].NodeName = 'edc:SFRDataSector' then
        begin
          SFRDataSectorNodes := RegardlessOfModeNodes.Item[i].ChildNodes;

          for j := 0 to SFRDataSectorNodes.Count - 1 do
          begin
            if (SFRDataSectorNodes.Item[j].NodeName = 'edc:SFRDef') or
               (SFRDataSectorNodes.Item[j].NodeName = 'edc:JoinedSFRDef') then
              begin
                SFRName := GetPotentialNodeValue(SFRDataSectorNodes.Item[j].Attributes.GetNamedItem('edc:cname'), '');

                if IsReservedWord(SFRName) then
                  SFRName := SFRName + '_REG';

                SFRs.Add(SFRName);
                AddAliasListAsSFR(SFRs, SFRDataSectorNodes.Item[j]);
              end;
          end;
        end;
    finally
      SFRsAsString := SFRs.Text;
      Result := SetPointedContentFromString(SFRsAsString, AListOfNames, CMaxSharedStringLengthForSFRs);
    end;
  finally
    SFRs.Free;
  end;
end;


function GetBitNameOffset(BitName: string; out Index: Integer): Integer;
begin
  Index := ListOfOffsetBitNames.IndexOf(BitName);
  if Index = -1 then
    Result := 0
  else
    Result := StrToIntDef(ListOfOffsetBitNameOffsets.Strings[Index], 0);
end;


//BitNameOffset is the bit counting value (e.g. SIGNEXT_7, SIGNEXT_8, SIGNEXT9), while BitNameOffset_ListIndex is the index in ListOfOffsetBitNames list
procedure AddBitNameToBitNameOffsetList(BitName: string; BitNameOffset, BitNameOffset_ListIndex: Integer);
begin
  if BitNameOffset_ListIndex = -1 then
  begin
    ListOfOffsetBitNames.Add(BitName);
    ListOfOffsetBitNameOffsets.Add(IntToStr(BitNameOffset));
  end
  else
  begin
    ListOfOffsetBitNames.Strings[BitNameOffset_ListIndex] := BitName;
    ListOfOffsetBitNameOffsets.Strings[BitNameOffset_ListIndex] := IntToStr(BitNameOffset);
  end;
end;


function GetArchBasedUnderScore(ARegisterName: string): string;
begin
  if ARegisterName = '' then
  begin
    Result := '_';
    Exit;
  end;

  if ARegisterName[Length(ARegisterName)] in ['0'..'9'] then
    Result := '_'
  else
    Result := CArcBitIndexSeparator[PluginArcBitSizeType];
end;


function GetBitSizeFromNode(ASFRNode: TDOMNode; AAttrName: string): Integer;
var
  SizeStr: string;
begin
  SizeStr := GetPotentialNodeValue(ASFRNode.Attributes.GetNamedItem(AAttrName), '1');
  if Pos('0x', SizeStr) = 1 then
    Result := HexToInt(SizeStr)
  else
    Result := StrToIntDef(SizeStr, 0);
end;


//This function is far from perfect. For now, it attempts to be a working code.
function GetBitsList(ASFRModeList: TDOMNode; RegisterName, ARegBitAvail: string; AFullRegSize: Integer): string;
var
  SFRModeListNodes: TDOMNodeList;
  i, j, k: Integer;
  BitsSections: TDOMNodeList;
  BitsList, BitName: string;
  BitSize: Integer;  //when a bitname spans over multiple bits (e.g. ECCCON0 and ECCCON1)
  RegBitNameArr: array of string;
  OverridableName: array of Boolean;
  BitIndex: Integer;
  BitNameOffset_ListIndex, BitNameOffset: Integer;

  procedure AdjustArrLen(NewLen: Integer);
  begin
    if Length(RegBitNameArr) < NewLen then
    begin
      SetLength(RegBitNameArr, NewLen + 2);    // "+ 2", because of accessing by BitSize, instead of BitSize - 1
      SetLength(OverridableName, NewLen + 2);
    end;
  end;
begin
  SFRModeListNodes := ASFRModeList.GetChildNodes;

  SetLength(RegBitNameArr, CArcBitSize[PluginArcBitSizeType] + 1);   //Make bigger arrays than register sizes, because some offset calculations end up outside array bounds.
  SetLength(OverridableName, CArcBitSize[PluginArcBitSizeType] + 1); //This is an ugly fix, because BitIndex + k may be greater than array bounds. Probably the whole logic has to be fixed.
  try
    for i := 0 to Length(OverridableName) - 1 do
      OverridableName[i] := True; //start with True, then set to False when the bit name should not change

    try
      for i := 0 to SFRModeListNodes.Count - 1 do
        if SFRModeListNodes.Item[i].NodeName = 'edc:SFRMode' then
        begin
          BitsSections := SFRModeListNodes.Item[i].GetChildNodes;

          if BitsSections = nil then
            raise Exception.Create('Can''t get bit definitions.  No "edc:SFRMode" section found.');

          BitIndex := 0;
          k := -1;
          for j := 0 to BitsSections.Count - 1 do     //number of SFRMode sections
          begin
            if BitsSections[j].NodeName = 'edc:SFRFieldDef' then
            begin
              BitSize := GetBitSizeFromNode(BitsSections[j], 'edc:nzwidth');
              BitName := GetPotentialNodeValue(BitsSections[j].Attributes.GetNamedItem('edc:cname'), 'noname');
              AdjustArrLen(BitSize);

              if BitSize = 1 then
              begin
                if (RegBitNameArr[BitIndex] = '') or OverridableName[BitIndex] then
                begin
                  BitNameOffset := GetBitNameOffset(BitName, BitNameOffset_ListIndex);
                  if BitNameOffset_ListIndex > -1 then
                    RegBitNameArr[BitIndex] := BitName + '_' + RegisterName
                  else
                    RegBitNameArr[BitIndex] := BitName;

                  AddBitNameToBitNameOffsetList(BitName, BitSize, BitNameOffset_ListIndex);

                  OverridableName[BitIndex] := False;
                end;

                Inc(BitIndex);
              end
              else
              begin
                //the searching for duplicated registers will slow down the processing, but it is required to ensure unique names
                BitNameOffset := GetBitNameOffset(BitName, BitNameOffset_ListIndex); //see SIGNEXT subregister from ACCA and ACCB
                AdjustArrLen(BitIndex + BitSize);

                for k := 0 to BitSize - 1 do
                  if RegBitNameArr[BitIndex + k] = '' then
                  begin
                    if BitNameOffset > 0 then //the name is already used
                      RegBitNameArr[BitIndex + k] := BitName + CArcBitIndexSeparator[PluginArcBitSizeType] + IntToStr(k) + '_' + RegisterName
                    else
                      RegBitNameArr[BitIndex + k] := BitName + CArcBitIndexSeparator[PluginArcBitSizeType] + IntToStr(k);

                    //RegBitNameArr[BitIndex + k] := BitName + CArcBitIndexSeparator[PluginArcBitSizeType] + IntToStr(k + BitNameOffset); //this gives a bitname with incremented offset across multiple registers
                    //OverridableName[BitIndex + k] := True; ////// not sure if this has to be set again
                  end;

                Inc(BitIndex, BitSize);

                AdjustArrLen(BitSize);
                AddBitNameToBitNameOffsetList(BitName, BitSize, BitNameOffset_ListIndex);  //this will prevent some duplicated nambes, but it also prevents bit numbering across registers
              end;
            end
            else
              if BitsSections[j].NodeName = 'edc:AdjustPoint' then
              begin
                BitSize := GetBitSizeFromNode(BitsSections[j], 'edc:offset');
                AdjustArrLen(BitIndex + BitSize);  //for joined registers, BitSize can be even 3 times greater than architecture bit size, i.e. 3 concatenated registers

                for k := 0 to BitSize - 1 do
                  if RegBitNameArr[BitIndex + k] = '' then
                    RegBitNameArr[BitIndex + k] := RegisterName + GetArchBasedUnderScore(RegisterName) + IntToStr(BitIndex + k);

                Inc(BitIndex, BitSize);
              end;

          end; //for j
        end; //for i, if  'edc:SFRMode'

      BitsList := '';
      for j := 0 to AFullRegSize - 1 do
      begin
        if (RegBitNameArr[j] = '') and (ARegBitAvail[AFullRegSize - j] <> '-') then
          RegBitNameArr[j] := RegisterName + CArcBitIndexSeparator[PluginArcBitSizeType] + IntToStr(j);

        if IsReservedWord(RegBitNameArr[j]) then
          RegBitNameArr[j] := RegisterName + '_' + RegBitNameArr[j];   //not sure which option is easier to have in code: <reg>_<bit> or <bit>_<reg>.

        BitsList := StringReplace(RegBitNameArr[j], 'n', 'NOT_', [rfReplaceAll]) + CBitNamesSeparator + BitsList;
      end;

      //Result := 'abc'; //debug code
      Result := BitsList
    except
      on E: Exception do
        Result := 'BitsList Exception: "' + E.Message +
                  '"  RegisterName = ' + RegisterName +
                  '  BitIndex = ' + IntToStr(BitIndex) +
                  '  i = ' + IntToStr(i) +
                  '  j = ' + IntToStr(j) +
                  '  k = ' + IntToStr(k) +
                  '  BitName = ' + BitName +
                  '  BitSize = ' + IntToStr(BitSize) +
                  '  Current architecture bitness: ' + IntToStr(CArcBitSize[PluginArcBitSizeType]) + '-bit.' +
                  '  Also, make sure that the current temp arrays are large enough to accept a "too big" index.' + // see RegBitNameArr[BitIndex + k]
                  '  Length(RegBitNameArr): ' + IntToStr(Length(RegBitNameArr)) +
                  '  BitIndex + k = ' + IntToStr(BitIndex + k);
    end;
  finally
    SetLength(RegBitNameArr, 0);
    SetLength(OverridableName, 0);
  end;

  //AddToLog('ListOfOffsetBitNames: ' + ListOfOffsetBitNames.Text);
end;


procedure AddSFRAliasesInfoToLists(SFRNode: TDOMNode; ASFRs, ASizes, ABitAvailabilities, AAddresses, ABitNames, ARegExtensions: TStringList; ASizeToAdd, ABitAvailToAdd, AAddrToAdd: string);
var
  ListOfSFRAliases: TStringList;
  i: Integer;
begin
  ListOfSFRAliases := TStringList.Create;
  try
    AddAliasListAsSFR(ListOfSFRAliases, SFRNode);
    for i := 0 to ListOfSFRAliases.Count - 1 do
    begin
      ASFRs.Add(ListOfSFRAliases.Strings[i]);
      ASizes.Add(ASizeToAdd);
      ABitAvailabilities.Add(ABitAvailToAdd);
      AAddresses.Add(AAddrToAdd);
      ABitNames.Add('');  //the excutable expects this string to be '' for aliases
      ARegExtensions.Add('- - -');
    end;
  finally
    ListOfSFRAliases.Free;
  end;
end;


procedure ClearBitAvailability(var BitAvail: string);
var
  i: Integer;
begin
  for i := 1 to Length(BitAvail) do
    BitAvail[i] := '-';
end;


procedure AddSFRInfoToLists(SFRNode: TDOMNode; ASFRs, ASizes, ABitAvailabilities, AAddresses, ABitNames, ARegExtensions: TStringList);
var
  TempSize, TempAddr, TempPortals, RegisterName, TempBitAvail: string;
  SFRModeList: TDOMNode;
  FullRegSize: Integer;
begin
  try
    RegisterName := GetPotentialNodeValue(SFRNode.Attributes.GetNamedItem('edc:cname'), '===UnknownReg');

    if IsReservedWord(RegisterName) then
      RegisterName := RegisterName + '_REG';

    ASFRs.Add(RegisterName);

    TempSize := GetPotentialNodeValue(SFRNode.Attributes.GetNamedItem('edc:nzwidth'), '0x0');
    if Pos('0x', TempSize) = 0 then
      TempSize := '0x' + IntToHex(StrToIntDef(TempSize, 0), 1);  //hex is the default one

    ASizes.Add(TempSize);
    FullRegSize := HexToInt(TempSize);

    TempAddr := GetPotentialNodeValue(SFRNode.Attributes.GetNamedItem('edc:_addr'), '===UnknownAddress');

    case PluginArcBitSizeType of
      abs8bit, abs16bit:
        TempAddr := '0x' + IntToHex(HexToInt(TempAddr), 4);   //probably, it would be faster to generate 1, 2 or 3 '0's, and concatenate them, instead of converting to/from hex

      abs32bit:
        TempAddr := '0x' + IntToHex(HexToInt(TempAddr) or $A0000000, 8);  //convert to kseg
    end;

    AAddresses.Add(TempAddr);

    TempBitAvail := GetPotentialNodeValue(SFRNode.Attributes.GetNamedItem('edc:access'), ''); //'===UnknownBitAvailabilities'
    ABitAvailabilities.Add(TempBitAvail);

    SFRModeList := SFRNode.FindNode('edc:SFRModeList');
    if SFRModeList = nil then
      ABitNames.Add(RegisterName + '_bits')
    else
      ABitNames.Add(GetBitsList(SFRModeList, RegisterName, TempBitAvail, FullRegSize));

    TempPortals := GetPotentialNodeValue(SFRNode.Attributes.GetNamedItem('edc:portals'), '- - -');
    ARegExtensions.Add(TempPortals);

    ClearBitAvailability(TempBitAvail);    //set none for aliases
    AddSFRAliasesInfoToLists(SFRNode, ASFRs, ASizes, ABitAvailabilities, AAddresses, ABitNames, ARegExtensions, TempSize, TempBitAvail, TempAddr);
  except
    on E: Exception do
      PluginLastError := 'Exception on AddSFRInfoToLists: ' + E.Message;
  end;
end;


//This function is faster if searching with pos, than unpacking every item into CRLF separated bitnames, then verify each of them.
function IndexOfBitWithPosAndExcludedIndex(AStringList: TStringList; ASearchedBitName: string; AExcludedIndex: Integer): Integer;
var
  i, BitPos, SearchedBitNameLen: Integer;
  CurrentItem: string;
  SearchedBitNameWithSeparator: string;
begin
  SearchedBitNameLen := Length(ASearchedBitName);
  Result := -1;

  if SearchedBitNameLen = 0 then
    Exit;

  SearchedBitNameWithSeparator := ASearchedBitName + CBitNamesSeparator;

  for i := 0 to AStringList.Count - 1 do
    if i <> AExcludedIndex then  //AExcludedIndex is the index where the ASearchedItem might actually be found, so skip this
    begin
      CurrentItem := AStringList.Strings[i];
      BitPos := Pos(SearchedBitNameWithSeparator, CurrentItem);

      if (BitPos = 1) or ((BitPos > 2) and (Copy(CurrentItem, BitPos - 2, 2) = CBitNamesSeparator)) then
      begin
        Result := i;
        Exit;
      end;
    end; //for i, if
end;


procedure FixDuplicatedSFRBitNames(SFRs, BitNames: TStringList);
var
  ListOfSFRBits: TStringList;
  i, j: Integer;
  Found: Boolean;
  CurrentBitName: string;
  LocalSFRs: THashedStringList;
begin
  LocalSFRs := THashedStringList.Create;
  try
    LocalSFRs.AddStrings(SFRs);

    for i := 0 to BitNames.Count - 1 do
    begin
      ListOfSFRBits := TStringList.Create;
      try
        ListOfSFRBits.Text := FastReplaceBitNameSeparatorToCRLF(BitNames.Strings[i]);

        Found := False;
        for j := 0 to ListOfSFRBits.Count - 1 do
        begin
          CurrentBitName := ListOfSFRBits.Strings[j];
          if CurrentBitName <> '' then
          begin
            if (LocalSFRs.IndexOf(CurrentBitName) > -1) or (IndexOfBitWithPosAndExcludedIndex(BitNames, CurrentBitName, i) > -1) then
            begin
              Found := True;
              ListOfSFRBits.Strings[j] := LocalSFRs.Strings[i] + '_' + CurrentBitName;
            end;
          end;
        end;

        if Found then
          BitNames.Strings[i] := FastReplaceCRLFToBitNameSeparator(ListOfSFRBits.Text);
      finally
        ListOfSFRBits.Free;
      end;
    end;
  finally
    LocalSFRs.Free;
  end;

end;


//The following arguments return lists of strings as in a TStringList.Text format  (i.e. CRLF/LF separated strings), of the same length.
//If the list of bit names, for a register, is returned as an empty list, then all bits should be implemented as <RegisterName>.B<BitNumber>.
//The list of bit names in a register requires additional CRLF encoding. For these, CRLF will be replaced with '\/' and LF with '/'.
procedure GetListOfSFRs(AList: PSerializedSFRs); cdecl;
var
  SFRs, Sizes, BitAvailabilities, Addresses, BitNames, RegExtensions: TStringList;
  SFRsAsString, SizesAsString, BitAvailabilitiesAsString, AddressesAsString, BitNamesAsString, RegExtensionsAsString: string;
  i, j, k: Integer;
  RegardlessOfModeNode: TDOMNode;
  RegardlessOfModeNodes: TDOMNodeList;
  SFRDataSectorNodes: TDOMNodeList;
  JoinedNodes, MuxedNodes: TDOMNodeList;

  CurrentNodeName, CurrentSubNodeName: string;
  JoinedBitAvailabilities, JoinedBitNames: string;
  JoinedRegisterIndex: Integer;
  Temp: string;
begin
  CreateStringLists([@SFRs, @Sizes, @BitAvailabilities, @Addresses, @BitNames, @RegExtensions]);
  CreateStringLists([@ListOfOffsetBitNames, @ListOfOffsetBitNameOffsets]);
  try
    try
      try
        RegardlessOfModeNode := GetSFRDataSectorNodeContainer;
        if RegardlessOfModeNode = nil then
        begin
          SFRs.Add('Can''t get RegardlessOfMode node');
          Sizes.Add('0');
          BitAvailabilities.Add('--------');
          Addresses.Add('0x0');
          BitNames.Add('\/\/\/\/\/\/\/\/');
          RegExtensions.Add('- - -');
        end;
      except
        on E: Exception do
        begin
          SFRs.Add('Can''t get RegardlessOfMode node. Exception: ' + E.Message);
          Sizes.Add('0');
          BitAvailabilities.Add('--------');
          Addresses.Add('0x0');
          BitNames.Add('\/\/\/\/\/\/\/\/');
          RegExtensions.Add('- - -');
          Exit;
        end;
      end;

      try
        RegardlessOfModeNodes := RegardlessOfModeNode.ChildNodes;
        for i := 0 to RegardlessOfModeNodes.Count - 1 do
          if RegardlessOfModeNodes.Item[i].NodeName = 'edc:SFRDataSector' then
          begin
            SFRDataSectorNodes := RegardlessOfModeNodes.Item[i].ChildNodes;

            for j := 0 to SFRDataSectorNodes.Count - 1 do
            begin
              CurrentNodeName := SFRDataSectorNodes.Item[j].NodeName;

              try
                if CurrentNodeName = 'edc:SFRDef' then
                  AddSFRInfoToLists(SFRDataSectorNodes.Item[j], SFRs, Sizes, BitAvailabilities, Addresses, BitNames, RegExtensions)
                else
                  if CurrentNodeName = 'edc:JoinedSFRDef' then
                  begin
                    //add joined register   (BitAvailabilities and BitNames are likely not set in this call, because of subregisters
                    AddSFRInfoToLists(SFRDataSectorNodes.Item[j], SFRs, Sizes, BitAvailabilities, Addresses, BitNames, RegExtensions);

                    JoinedRegisterIndex := SFRs.Count - 1;
                    JoinedNodes := SFRDataSectorNodes.Item[j].ChildNodes;

                    JoinedBitAvailabilities := '';
                    JoinedBitNames := '';
                    for k := 0 to JoinedNodes.Count - 1 do
                    begin
                      CurrentSubNodeName := JoinedNodes.Item[k].NodeName;
                      if CurrentSubNodeName = 'edc:SFRDef' then
                      begin
                        Temp := GetPotentialNodeValue(JoinedNodes.Item[k].Attributes.GetNamedItem('edc:access'), '');
                        JoinedBitAvailabilities := Temp + JoinedBitAvailabilities;

                        //add individual subregisters:
                        AddSFRInfoToLists(JoinedNodes.Item[k], SFRs, Sizes, BitAvailabilities, Addresses, BitNames, RegExtensions);
                        JoinedBitNames := BitNames.Strings[BitNames.Count - 1] + JoinedBitNames;
                      end
                    end; //for k

                    //overwrite bit availability in joined register
                    BitAvailabilities.Strings[JoinedRegisterIndex] := JoinedBitAvailabilities;
                    //bit names have to also be updated in joined register
                    BitNames.Strings[JoinedRegisterIndex] := JoinedBitNames;
                  end //if joined
                  else
                    if CurrentNodeName = 'edc:MuxedSFRDef' then
                    begin
                      MuxedNodes := SFRDataSectorNodes.Item[j].ChildNodes;
                      for k := 0 to MuxedNodes.Count - 1 do
                        if MuxedNodes.Item[k].ChildNodes.Count > 0 then
                        begin
                          CurrentSubNodeName := MuxedNodes.Item[k].ChildNodes.Item[0].NodeName;
                          if CurrentSubNodeName = 'edc:SFRDef' then
                            AddSFRInfoToLists(MuxedNodes.Item[k].ChildNodes.Item[0], SFRs, Sizes, BitAvailabilities, Addresses, BitNames, RegExtensions)
                        end;
                    end;
              except
                on E: Exception do
                  PluginLastError := 'Exception processing internal SFRs: ' + E.Message;
              end;
            end; //for j
          end; //data sector

        FixDuplicatedSFRBitNames(SFRs, BitNames);
      except
        on E: Exception do
        begin
          PluginLastError := 'Exception processing SFRs: ' + E.Message;

          SFRs.Add(PluginLastError);
          Sizes.Add('0');
          BitAvailabilities.Add('--------');
          Addresses.Add('0x000');
          BitNames.Add('\/\/\/\/\/\/\/\/');
          RegExtensions.Add('- - -');
        end;
      end;
    finally
      SFRsAsString := SFRs.Text;
      SizesAsString := Sizes.Text;
      BitAvailabilitiesAsString := BitAvailabilities.Text;
      AddressesAsString := Addresses.Text;
      BitNamesAsString := BitNames.Text;
      RegExtensionsAsString := RegExtensions.Text;

      AList^.LengthOfSFRNames := SetPointedContentFromString(SFRsAsString, AList^.ListOfSFRNames, CMaxSharedStringLengthForSFRs);
      AList^.LengthOfSizes := SetPointedContentFromString(SizesAsString, AList^.ListOfSizes, CMaxSharedStringLengthForSFRs);
      AList^.LengthOfBitAvailabilities := SetPointedContentFromString(BitAvailabilitiesAsString, AList^.ListOfBitAvailabilities, CMaxSharedStringLengthForSFRs);
      AList^.LengthOfAddresses := SetPointedContentFromString(AddressesAsString, AList^.ListOfAddresses, CMaxSharedStringLengthForSFRs);
      AList^.LengthOfBitNames := SetPointedContentFromString(BitNamesAsString, AList^.ListOfBitNames, CMaxSharedStringLengthForSFRs);
      AList^.LengthOfRegExtensions := SetPointedContentFromString(RegExtensionsAsString, AList^.ListOfRegExtensions, CMaxSharedStringLengthForSFRs);
    end;
  finally
    FreeStringLists([@SFRs, @Sizes, @BitAvailabilities, @Addresses, @BitNames, @RegExtensions]);
    FreeStringLists([@ListOfOffsetBitNames, @ListOfOffsetBitNameOffsets]);
  end;
end;


procedure AddDPRInfoToLists(DPRNode: TDOMNode; ADPRs, AAddresses, ARegExtensions: TStringList);
var
  TempAddr, TempPortals, RegisterName: string;
begin
  try
    RegisterName := GetPotentialNodeValue(DPRNode.Attributes.GetNamedItem('edc:cname'), '===UnknownReg');

    if IsReservedWord(RegisterName) then
      RegisterName := RegisterName + '_REG';

    ADPRs.Add(RegisterName);

    TempAddr := GetPotentialNodeValue(DPRNode.Attributes.GetNamedItem('edc:_addr'), '===UnknownAddress');

    case PluginArcBitSizeType of
      abs8bit, abs16bit:
        TempAddr := '0x' + IntToHex(HexToInt(TempAddr), 4);   //probably, it would be faster to generate 1, 2 or 3 '0's, and concatenate them, instead of converting to/from hex

      abs32bit:
        TempAddr := '0x' + IntToHex(HexToInt(TempAddr) or $A0000000, 8);  //convert to kseg
    end;

    AAddresses.Add(TempAddr);

    TempPortals := GetPotentialNodeValue(DPRNode.Attributes.GetNamedItem('edc:portals'), '- - -');
    ARegExtensions.Add(TempPortals);
  except
    on E: Exception do
      PluginLastError := 'Exception on AddDPRInfoToLists: ' + E.Message;
  end;
end;


function GetDOMNodeByAttribute(ANodeContainer: TDOMNodeList; AAttributeName, ASearchedValue: string): TDOMNode;
var
  i: Integer;
begin
  Result := nil;
  for i := 0 to ANodeContainer.Count - 1 do
    if GetPotentialNodeValue(ANodeContainer.Item[i].Attributes.GetNamedItem(AAttributeName), '') = ASearchedValue then
    begin
      Result := ANodeContainer.Item[i];
      Exit;
    end;
end;

//used on PIC32 ConfigFuseSector and AltConfigFuseSector
//this is a smaller version of GetListOfSFRs, i.e. with only a subset of the info, and also with sorted addresses
procedure GetListOfDPRs(AList: PSerializedDPRs); cdecl;
var
  DPRs, Addresses, RegExtensions, RegionIDs, InitialAddresses: TStringList;
  DPRsAsString, AddressesAsString, RegExtensionsAsString, RegionIDsAsString: string;
  i, j: Integer;
  RegardlessOfModeNode: TDOMNode;
  RegardlessOfModeNodes: TDOMNodeList;
  DPRDataSectorNodes: TDOMNodeList;
  ConfigNodes: array of TDOMNode;

  CurrentNodeName, SectorNodeRegionID: string;
begin
  CreateStringLists([@DPRs, @Addresses, @RegExtensions, @RegionIDs, @InitialAddresses]);
  try
    try
      try
        RegardlessOfModeNode := GetSFRDataSectorNodeContainer;
        if RegardlessOfModeNode = nil then
        begin
          DPRs.Add('Can''t get RegardlessOfMode node');
          Addresses.Add('0x0');
          RegExtensions.Add('- - -');
          RegionIDs.Add('');
        end;
      except
        on E: Exception do
        begin
          DPRs.Add('Can''t get RegardlessOfMode node. Exception: ' + E.Message);
          Addresses.Add('0x0');
          RegExtensions.Add('- - -');
          RegionIDs.Add('');
          Exit;
        end;
      end;

      try
        RegardlessOfModeNodes := RegardlessOfModeNode.ChildNodes;

        for i := 0 to RegardlessOfModeNodes.Count - 1 do
          if (RegardlessOfModeNodes.Item[i].NodeName = 'edc:AltConfigFuseSector') or
             (RegardlessOfModeNodes.Item[i].NodeName = 'edc:ConfigFuseSector') then
            InitialAddresses.Add(GetPotentialNodeValue(RegardlessOfModeNodes.Item[i].Attributes.GetNamedItem('edc:beginaddr'), 'unknown_' + IntToStr(i)));

        InitialAddresses.Sort;

        SetLength(ConfigNodes, InitialAddresses.Count);
        try
          for i := 0 to InitialAddresses.Count - 1 do
            ConfigNodes[i] := GetDOMNodeByAttribute(RegardlessOfModeNodes, 'edc:beginaddr', InitialAddresses.Strings[i]);

          for i := 0 to Length(ConfigNodes) - 1 do
          begin
            if ConfigNodes[i] <> nil then
            begin
              DPRDataSectorNodes := ConfigNodes[i].ChildNodes;
              SectorNodeRegionID := GetPotentialNodeValue(ConfigNodes[i].Attributes.GetNamedItem('edc:regionid'), '.');

              for j := 0 to DPRDataSectorNodes.Count - 1 do
              begin
                CurrentNodeName := DPRDataSectorNodes.Item[j].NodeName;

                try
                  if CurrentNodeName = 'edc:DCRDef' then
                  begin
                    AddDPRInfoToLists(DPRDataSectorNodes.Item[j], DPRs, Addresses, RegExtensions);
                    RegionIDs.Add(SectorNodeRegionID);
                  end;
                except
                  on E: Exception do
                    PluginLastError := 'Exception processing internal DCRs: ' + E.Message;
                end;
              end; //for j
            end; //data sector
          end;
        finally
          SetLength(ConfigNodes, 0);
        end;
      except
        on E: Exception do
        begin
          PluginLastError := 'Exception processing DPRs: ' + E.Message;

          DPRs.Add(PluginLastError);
          Addresses.Add('0x000');
          RegExtensions.Add('- - -');
          RegionIDs.Add('');
        end;
      end;
    finally
      DPRsAsString := DPRs.Text;
      AddressesAsString := Addresses.Text;
      RegExtensionsAsString := RegExtensions.Text;
      RegionIDsAsString := RegionIDs.Text;

      AList^.LengthOfSFRNames := SetPointedContentFromString(DPRsAsString, AList^.ListOfSFRNames, CMaxSharedStringLengthForSFRs);
      AList^.LengthOfAddresses := SetPointedContentFromString(AddressesAsString, AList^.ListOfAddresses, CMaxSharedStringLengthForSFRs);
      AList^.LengthOfRegExtensions := SetPointedContentFromString(RegExtensionsAsString, AList^.ListOfRegExtensions, CMaxSharedStringLengthForSFRs);
      AList^.LengthOfRegionIDs := SetPointedContentFromString(RegionIDsAsString, AList^.ListOfRegionIDs, CMaxSharedStringLengthForSFRs);
    end;
  finally
    FreeStringLists([@DPRs, @Addresses, @RegExtensions, @InitialAddresses]);
  end;
end;

end.

