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

unit MikDefGenMainForm;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ComCtrls,
  ExtCtrls,
  PluginUtils, MikDefGenInDefPlugins, MikDefGenInPlugins, MikDefGenLibraryProcessor,
  MikDefGenModuleOutPlugins, MikDefGenOutDef,
  LibMatrix;

type

  { TfrmMikDefGen }

  TfrmMikDefGen = class(TForm)
    btnBrowsePICDefInPlugin: TButton;
    btnBrowsePICModuleOutPluginPas: TButton;
    btnBrowsePICModuleOutPluginBas: TButton;
    btnBrowsePICModuleOutPluginC: TButton;
    btnBrowsePICFile: TButton;
    btnBrowseOutputDir: TButton;
    btnGenerateFromPIC: TButton;
    btnBrowsePICModuleInPlugin: TButton;
    btnReloadPluginInfo: TButton;
    btnDetectBitSize: TButton;
    btnBrowseLibMatrix: TButton;
    chkAutoDetectBitSize: TCheckBox;
    chkAskToOverwrite: TCheckBox;
    chkgrpOutputLanguages: TCheckGroup;
    grpManualEntries: TGroupBox;
    lbePathToLibMatrix: TLabeledEdit;
    lblInWork: TLabel;
    lbl__CONST_FAR_PREFIX0x: TLabel;
    lbe__CONST_FAR_PREFIX: TLabeledEdit;
    lblPluginPathsInfo: TLabel;
    lblPICModuleOutPluginCName: TLabel;
    lblPICModuleOutPluginPasName: TLabel;
    lblPICModuleInPluginName: TLabel;
    lblPICDefInPluginName: TLabel;
    lblPICModuleOutPluginBasName: TLabel;
    lblPluginInfo: TLabel;
    lbeOutputDir: TLabeledEdit;
    lbeInputPICFile: TLabeledEdit;
    lbePICModuleInPlugin: TLabeledEdit;
    lbePICDefInPlugin: TLabeledEdit;
    lbePICModuleOutPluginPas: TLabeledEdit;
    lbePICModuleOutPluginBas: TLabeledEdit;
    lbePICModuleOutPluginC: TLabeledEdit;
    memLog: TMemo;
    OpenDialog1: TOpenDialog;
    OpenDialog2: TOpenDialog;
    PageControl1: TPageControl;
    rdgrpArchBitSize: TRadioGroup;
    SelectDirectoryDialog1: TSelectDirectoryDialog;
    TabSheet1: TTabSheet;
    TabSheet2: TTabSheet;
    TabSheet3: TTabSheet;
    tmrStartup: TTimer;
    procedure btnBrowseLibMatrixClick(Sender: TObject);
    procedure btnBrowseOutputDirClick(Sender: TObject);
    procedure btnBrowsePICDefInPluginClick(Sender: TObject);
    procedure btnBrowsePICFileClick(Sender: TObject);
    procedure btnBrowsePICModuleInPluginClick(Sender: TObject);
    procedure btnBrowsePICModuleOutPluginBasClick(Sender: TObject);
    procedure btnBrowsePICModuleOutPluginCClick(Sender: TObject);
    procedure btnBrowsePICModuleOutPluginPasClick(Sender: TObject);
    procedure btnDetectBitSizeClick(Sender: TObject);
    procedure btnGenerateFromPICClick(Sender: TObject);
    procedure btnReloadPluginInfoClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure rdgrpArchBitSizeClick(Sender: TObject);
    procedure tmrStartupTimer(Sender: TObject);
  private
    FLibMatrix: TLibMatrixArr;

    function GetSettingsFilePath: string;
    procedure LoadSettingsFromFile;
    procedure SaveSettingsToFile;
    function GetOutLangCheckedCount: Integer;
    function ResolvePathWithReplacements(APath: string): string;
    procedure UpdateGenericPluginInfo(APluginPath: string; APluginNameLabel: TLabel);
    procedure GenerateDefinitionsFiles(AInDefPlugin: PInDefPlugin; AInPlugin: PInPlugin; ADevRAMInfo: TDevRAMInfo; ADeviceName, ADeviceNamePrefix: string; ACurrentArchitecture: TArcBitSizeType; ALanguage: TOutputLanguage; var ALibMatrix: TLibMatrixArr);
    procedure SaveLibrary(APlugin: PModOutPlugin; AFileName, ADeviceName: string);
    procedure SaveLibraryByLanguage(var OutPlugins: TPModOutPluginWithLangArr; ALanguage: TOutputLanguage; ADeviceName: string);
    procedure GetListOfModOutPlugins(AListOfModOutPlugins: TStringList);
    procedure GenerateLibraries(var OutPlugins: TPModOutPluginWithLangArr; ADeviceName: string);
    procedure LoadLibMatrix;
  public

  end;

var
  frmMikDefGen: TfrmMikDefGen;

implementation

{$R *.frm}

uses
  IniFiles,
  MikDefGenGenericPluginInfo

  {$IFDEF OutPreview}       //OutPreview is a project-level definition, available in the "Out Preview" version of the application.
    , MikDefGenOutPreviewForm
  {$ENDIF}
  ;

const
  CAppDirReplacement = '$AppDir$';

{ TfrmMikDefGen }


function TfrmMikDefGen.GetSettingsFilePath: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + 'MikDefGen.ini';
end;


function TfrmMikDefGen.ResolvePathWithReplacements(APath: string): string;
begin
  Result := StringReplace(APath, CAppDirReplacement, ExtractFileDir(ParamStr(0)), [rfReplaceAll]);
end;



procedure TfrmMikDefGen.LoadSettingsFromFile;
var
  Ini: TMemIniFile;
  i: Integer;
begin
  Ini := TMemIniFile.Create(GetSettingsFilePath);
  try
    Left := Ini.ReadInteger('Window', 'Left', Left);
    Top := Ini.ReadInteger('Window', 'Top', Top);
    Width := Ini.ReadInteger('Window', 'Width', Width);
    Height := Ini.ReadInteger('Window', 'Height', Height);

    lbePICModuleInPlugin.Text := Ini.ReadString('Plugins', 'PICModuleIn', CAppDirReplacement + '\InPlugins\MikDefGenInPIC.dll');
    lbePICDefInPlugin.Text := Ini.ReadString('Plugins', 'PICDefIn', CAppDirReplacement + '\InPlugins\MikDefGenInDefPIC.dll');

    lbePICModuleOutPluginPas.Text := Ini.ReadString('Plugins', 'PICModuleOutPICPas', CAppDirReplacement + '\OutPlugins\MikDefGenOutPICPas.dll');
    lbePICModuleOutPluginBas.Text := Ini.ReadString('Plugins', 'PICModuleOutPICBas', CAppDirReplacement + '\OutPlugins\MikDefGenOutPICBas.dll');
    lbePICModuleOutPluginC.Text := Ini.ReadString('Plugins', 'PICModuleOutPICC', CAppDirReplacement + '\OutPlugins\MikDefGenOutPICC.dll');

    lbeInputPICFile.Text := Ini.ReadString('Settings', 'InputPICFile', '');
    lbeOutputDir.Text := Ini.ReadString('Settings', 'OutputDir', '');

    rdgrpArchBitSize.ItemIndex := Ini.ReadInteger('Settings', 'ArchBitSize', Ord(abs8bit));
    chkAutoDetectBitSize.Checked := Ini.ReadBool('Settings', 'AutoDetectBitSize', chkAutoDetectBitSize.Checked);

    for i := 0 to chkgrpOutputLanguages.Items.Count - 1 do
      chkgrpOutputLanguages.Checked[i] := Ini.ReadBool('Settings', 'OutputLanguage_' + chkgrpOutputLanguages.Items.Strings[i], chkgrpOutputLanguages.Checked[i]);

    chkAskToOverwrite.Checked := Ini.ReadBool('Settings', 'AskToOverwrite', chkAskToOverwrite.Checked);
    lbePathToLibMatrix.Text := Ini.ReadString('Settings', 'LibMatrix', CAppDirReplacement + '\Tools\LibMatrix\LibMatrix.ini');
  finally
    Ini.Free;
  end;
end;


procedure TfrmMikDefGen.SaveSettingsToFile;
var
  Ini: TMemIniFile;
  i: Integer;
begin
  Ini := TMemIniFile.Create(GetSettingsFilePath);
  try
    Ini.WriteInteger('Window', 'Left', Left);
    Ini.WriteInteger('Window', 'Top', Top);
    Ini.WriteInteger('Window', 'Width', Width);
    Ini.WriteInteger('Window', 'Height', Height);

    Ini.WriteString('Plugins', 'PICModuleIn', lbePICModuleInPlugin.Text);
    Ini.WriteString('Plugins', 'PICDefIn', lbePICDefInPlugin.Text);

    Ini.WriteString('Plugins', 'PICModuleOutPICPas', lbePICModuleOutPluginPas.Text);
    Ini.WriteString('Plugins', 'PICModuleOutPICBas', lbePICModuleOutPluginBas.Text);
    Ini.WriteString('Plugins', 'PICModuleOutPICC', lbePICModuleOutPluginC.Text);

    Ini.WriteString('Settings', 'InputPICFile', lbeInputPICFile.Text);
    Ini.WriteString('Settings', 'OutputDir', lbeOutputDir.Text);

    Ini.WriteInteger('Settings', 'ArchBitSize', rdgrpArchBitSize.ItemIndex);
    Ini.WriteBool('Settings', 'AutoDetectBitSize', chkAutoDetectBitSize.Checked);

    for i := 0 to chkgrpOutputLanguages.Items.Count - 1 do
      Ini.WriteBool('Settings', 'OutputLanguage_' + chkgrpOutputLanguages.Items.Strings[i], chkgrpOutputLanguages.Checked[i]);

    Ini.WriteBool('Settings', 'AskToOverwrite', chkAskToOverwrite.Checked);
    Ini.WriteString('Settings', 'LibMatrix', lbePathToLibMatrix.Text);

    Ini.UpdateFile;
  finally
    Ini.Free;
  end;
end;


procedure TfrmMikDefGen.UpdateGenericPluginInfo(APluginPath: string; APluginNameLabel: TLabel);
var
  Info: TGenericPluginInformation;
begin
  Info := GetGenericPluginInformation(ResolvePathWithReplacements(APluginPath));
  APluginNameLabel.Caption := 'Name: ' + Info.PluginName;
  APluginNameLabel.Hint := 'Version: ' + IntToStr(Info.PluginVersion);
end;


procedure TfrmMikDefGen.btnReloadPluginInfoClick(Sender: TObject);
begin
  UpdateGenericPluginInfo(lbePICModuleInPlugin.Text, lblPICModuleInPluginName);
  UpdateGenericPluginInfo(lbePICDefInPlugin.Text, lblPICDefInPluginName);
  UpdateGenericPluginInfo(lbePICModuleOutPluginPas.Text, lblPICModuleOutPluginPasName);
  UpdateGenericPluginInfo(lbePICModuleOutPluginBas.Text, lblPICModuleOutPluginBasName);
  UpdateGenericPluginInfo(lbePICModuleOutPluginC.Text, lblPICModuleOutPluginCName);
end;


procedure TfrmMikDefGen.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  try
    SaveSettingsToFile;
  except
    on E: Exception do
      MessageDlg('Error saving settings file: ' + E.Message, mtError, [mbOK], 0);
  end;
end;


function TfrmMikDefGen.GetOutLangCheckedCount: Integer;
var
  i: Integer;
begin
  Result := 0;
  for i := 0 to chkgrpOutputLanguages.Items.Count - 1 do
    if chkgrpOutputLanguages.Checked[i] then
      Inc(Result);
end;


procedure TfrmMikDefGen.FormCreate(Sender: TObject);
begin
  tmrStartup.Enabled := True;
  chkgrpOutputLanguages.CheckEnabled[chkgrpOutputLanguages.Items.IndexOf('Json')] := False;
  SetLength(FLibMatrix, 0);
end;


procedure TfrmMikDefGen.FormDestroy(Sender: TObject);
begin
  SetLength(FLibMatrix, 0);
end;


procedure TfrmMikDefGen.rdgrpArchBitSizeClick(Sender: TObject);
begin
  lbe__CONST_FAR_PREFIX.Visible := TArcBitSizeType(rdgrpArchBitSize.ItemIndex) = abs16bit;
  lbl__CONST_FAR_PREFIX0x.Visible := lbe__CONST_FAR_PREFIX.Visible;
end;


procedure TfrmMikDefGen.tmrStartupTimer(Sender: TObject);
begin
  tmrStartup.Enabled := False;
  {$IFDEF OutPreview}
    Caption := 'MikDefGen Preview';
  {$ENDIF}
  LoadSettingsFromFile;
  LoadLibMatrix;
end;


function GetResultOfOutputPluginFileContentByName(AName: string; var OutPlugins: TPModOutPluginWithLangArr): string;
var
  i: Integer;
begin
  Result := '';
  for i := 0 to Length(OutPlugins) - 1 do
    if OutPlugins[i].Plugin^.GetPluginName = AName then
    begin
      Result := OutPlugins[i].Plugin^.GetFileContent;
      Break;
    end;
end;


function GetOutputFileName(ADir, AMlkDir, ADeviceName, AExt: string): string;
begin
  Result := ADir;
  if Result > '' then
    if Result[Length(Result)] = PathDelim then
      Delete(Result, Length(Result), 1);

  Result := Result + PathDelim + AMlkDir + PathDelim + ADeviceName + AExt;
end;


procedure TfrmMikDefGen.GenerateDefinitionsFiles(AInDefPlugin: PInDefPlugin; AInPlugin: PInPlugin; ADevRAMInfo: TDevRAMInfo; ADeviceName, ADeviceNamePrefix: string; ACurrentArchitecture: TArcBitSizeType; ALanguage: TOutputLanguage; var ALibMatrix: TLibMatrixArr);
{$IFNDEF OutPreview}
  const
    COutDirByLanguage: array[TOutputLanguage] of string = ('def_pas', 'def_bas', 'def_c');
{$ENDIF}
var
  Mlk: TStringList;
  {$IFNDEF OutPreview}
    FileName: string;
  {$ENDIF}
begin
  Mlk := TStringList.Create;
  try
    GenerateMlk(Mlk, AInDefPlugin, AInPlugin, ADevRAMInfo, ADeviceName, ADeviceNamePrefix, ACurrentArchitecture, ALanguage, ALibMatrix);
    {$IFDEF OutPreview}
      PreviewGeneratedMlk(Mlk, ALanguage);
    {$ELSE}
      if chkgrpOutputLanguages.Checked[chkgrpOutputLanguages.Items.IndexOf('Mlk')] then
      begin
        FileName := GetOutputFileName(lbeOutputDir.Text, COutDirByLanguage[ALanguage], ADeviceName, '.mlk');

        if not DirectoryExists(ExtractFileDir(FileName)) then
          CreateDir(ExtractFileDir(FileName));

        if FileExists(FileName) then
          if chkAskToOverwrite.Checked then
            if MessageDlg('File already exists: ' + LineEnding + FileName + LineEnding + 'Do you want to overwrite it?', mtWarning, mbYesNo, 0) = mrNo then
              Exit;

        Mlk.SaveToFile(FileName);
      end;
    {$ENDIF}
  finally
    Mlk.Free;
  end;
end;


procedure TfrmMikDefGen.SaveLibrary(APlugin: PModOutPlugin; AFileName, ADeviceName: string);
begin
  if FileExists(AFileName) then
    if chkAskToOverwrite.Checked then
      if MessageDlg('File already exists: ' + LineEnding + AFileName + LineEnding + 'Do you want to overwrite it?', mtWarning, mbYesNo, 0) = mrNo then
      begin
        APlugin^.DoneFile(False);
        Exit;
      end;

  APlugin^.DoneFile(True);
end;


function GetPluginIndexByLanguage(var OutPlugins: TPModOutPluginWithLangArr; ALanguage: TOutputLanguage): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := 0 to Length(OutPlugins) - 1 do
    if OutPlugins[i].Language = ALanguage then
    begin
      Result := i;
      Exit;
    end;
end;


procedure TfrmMikDefGen.SaveLibraryByLanguage(var OutPlugins: TPModOutPluginWithLangArr; ALanguage: TOutputLanguage; ADeviceName: string);
var
  PluginIndex: Integer;
begin
  PluginIndex := GetPluginIndexByLanguage(OutPlugins, ALanguage);
  if PluginIndex <> -1 then
    SaveLibrary(OutPlugins[PluginIndex].Plugin, OutPlugins[PluginIndex].FileName, ADeviceName);
end;


//requires refactoring
procedure TfrmMikDefGen.GenerateLibraries(var OutPlugins: TPModOutPluginWithLangArr; ADeviceName: string);
{$IFDEF OutPreview}
  var
    Pas_Result, Bas_Result, C_Result: TStringList;
{$ENDIF}
begin
  if chkgrpOutputLanguages.Checked[chkgrpOutputLanguages.Items.IndexOf('Pascal')] then
  begin
    {$IFDEF OutPreview}
      Pas_Result := TStringList.Create;
      try
        Pas_Result.Text := GetResultOfOutputPluginFileContentByName('MikDefGenOutPICPas', OutPlugins);
        PreviewGeneratedPas(Pas_Result);
      finally
        Pas_Result.Free;
      end;
    {$ELSE}
       SaveLibraryByLanguage(OutPlugins, olPas, ADeviceName);
    {$ENDIF}
  end;

  if chkgrpOutputLanguages.Checked[chkgrpOutputLanguages.Items.IndexOf('Basic')] then
  begin
    {$IFDEF OutPreview}
      Bas_Result := TStringList.Create;
      try
        Bas_Result.Text := GetResultOfOutputPluginFileContentByName('MikDefGenOutPICBas', OutPlugins);
        PreviewGeneratedBas(Bas_Result);
      finally
        Pas_Result.Free;
      end;
    {$ELSE}
      SaveLibraryByLanguage(OutPlugins, olBas, ADeviceName);
    {$ENDIF}
  end;

  if chkgrpOutputLanguages.Checked[chkgrpOutputLanguages.Items.IndexOf('C')] then
  begin
    {$IFDEF OutPreview}
      C_Result := TStringList.Create;
      try
        C_Result.Text := GetResultOfOutputPluginFileContentByName('MikDefGenOutPICC', OutPlugins);
        PreviewGeneratedC(C_Result);
      finally
        C_Result.Free;
      end;
    {$ELSE}
      SaveLibraryByLanguage(OutPlugins, olC, ADeviceName);
    {$ENDIF}
  end;
end;


procedure ExtractPICDeviceName(AFullDeviceName: string; out AShortDeviceName, APrefix: string);
begin
  AShortDeviceName := Copy(AFullDeviceName, Pos('PIC', AFullDeviceName) + 3, MaxInt);
  APrefix := Copy(AFullDeviceName, 1, Length(AFullDeviceName) - Length(AShortDeviceName));
  AShortDeviceName := 'P' + AShortDeviceName;
end;


procedure TfrmMikDefGen.GetListOfModOutPlugins(AListOfModOutPlugins: TStringList);
begin
  if chkgrpOutputLanguages.Checked[chkgrpOutputLanguages.Items.IndexOf('Pascal')] then
  begin
    memLog.Lines.Add('Pas plugin: ' + ResolvePathWithReplacements(lbePICModuleOutPluginPas.Text));
    AListOfModOutPlugins.Add(ResolvePathWithReplacements(lbePICModuleOutPluginPas.Text));
  end;

  if chkgrpOutputLanguages.Checked[chkgrpOutputLanguages.Items.IndexOf('Basic')] then
  begin
    memLog.Lines.Add('Bas plugin: ' + ResolvePathWithReplacements(lbePICModuleOutPluginBas.Text));
    AListOfModOutPlugins.Add(ResolvePathWithReplacements(lbePICModuleOutPluginBas.Text));
  end;

  if chkgrpOutputLanguages.Checked[chkgrpOutputLanguages.Items.IndexOf('C')] then
  begin
    memLog.Lines.Add('C plugin: ' + ResolvePathWithReplacements(lbePICModuleOutPluginC.Text));
    AListOfModOutPlugins.Add(ResolvePathWithReplacements(lbePICModuleOutPluginC.Text));
  end;
end;


procedure GetDevRAMInfoFromDevLibContent(var ADeviceContent: TDevLibContent; var ADevRAMInfo: TDevRAMInfo);
var
  i: Integer;
begin
  ADevRAMInfo.SFRNames.AddStrings(ADeviceContent.SFRNames);
  ADevRAMInfo.Addresses.AddStrings(ADeviceContent.Addresses);
  ADevRAMInfo.RegExtensions.AddStrings(ADeviceContent.RegExtensions);

  for i := ADevRAMInfo.SFRNames.Count - 1 downto 0 do
    if ADeviceContent.BitNames.Strings[i] = '' then  //aliases have no bits
    begin
      ADevRAMInfo.SFRNames.Delete(i);
      ADevRAMInfo.Addresses.Delete(i);
      ADevRAMInfo.RegExtensions.Delete(i);
    end;

  for i := ADevRAMInfo.SFRNames.Count - 1 downto 1 do  //yes, downto 1
    if ADevRAMInfo.Addresses.Strings[i] = ADevRAMInfo.Addresses.Strings[i - 1] then  //these should be the muxed registers
    begin
      ADevRAMInfo.SFRNames.Delete(i);
      ADevRAMInfo.Addresses.Delete(i);
      ADevRAMInfo.RegExtensions.Delete(i);
    end;

  for i := 0 to ADevRAMInfo.SFRNames.Count - 1 do
    ADevRAMInfo.RegionIDs.Add('');
end;


procedure ComputeCFGMinMaxAddr(AListOfAddresses, AListOfRegionIDs: TStringList; var ADevRAMInfo: TDevRAMInfo);
var
  i: Integer;
  TempAddr: DWord;
  CurrentRegionID, LastIDOnMax: string;
begin
  ADevRAMInfo.MinCFGAddr := $FFFFFFFF;
  ADevRAMInfo.MaxCFGAddr := 0;
  LastIDOnMax := '';

  for i := 0 to AListOfAddresses.Count - 1 do
  begin
    CurrentRegionID := AListOfRegionIDs.Strings[i];

    if (CurrentRegionID = 'config') or
       (CurrentRegionID = 'lowerbootaliasconfig') or
       (CurrentRegionID = 'lowerbootaliasaltconfig') then
    begin
      TempAddr := HexToInt(AListOfAddresses.Strings[i]);

      if ADevRAMInfo.MinCFGAddr > TempAddr then
        ADevRAMInfo.MinCFGAddr := TempAddr;

      if ADevRAMInfo.MaxCFGAddr < TempAddr then
      begin
        ADevRAMInfo.MaxCFGAddr := TempAddr;
        LastIDOnMax := CurrentRegionID;
      end;
    end;
  end;

  if LastIDOnMax = 'config' then
    if ADevRAMInfo.MaxCFGAddr and $F > 0 then
      ADevRAMInfo.MaxCFGAddr := ADevRAMInfo.MaxCFGAddr or $F;  //not sure if this is needed, but it makes the value look like the one from PIC32MX
end;


procedure AddDevRAMInfoFromPlugin(AInDefPlugin: PInDefPlugin; var ADevRAMInfo: TDevRAMInfo);
var
  ListOfDPRNames, ListOfAddresses, ListOfRegExtensions, ListOfRegionIDs: TStringList;
begin
  CreateStringLists([@ListOfDPRNames, @ListOfAddresses, @ListOfRegExtensions, @ListOfRegionIDs]);
  try
    AInDefPlugin^.GetListOfDPRs(ListOfDPRNames, ListOfAddresses, ListOfRegExtensions, ListOfRegionIDs);

    ADevRAMInfo.SFRNames.AddStrings(ListOfDPRNames);
    ADevRAMInfo.Addresses.AddStrings(ListOfAddresses);
    ADevRAMInfo.RegExtensions.AddStrings(ListOfRegExtensions);
    ADevRAMInfo.RegionIDs.AddStrings(ListOfRegionIDs);

    ComputeCFGMinMaxAddr(ListOfAddresses, ListOfRegionIDs, ADevRAMInfo);
  finally
    FreeStringLists([@ListOfDPRNames, @ListOfAddresses, @ListOfRegExtensions, @ListOfRegionIDs]);
  end;
end;


procedure TfrmMikDefGen.btnGenerateFromPICClick(Sender: TObject);
const
  COutFileExtByLanguage: array[TOutputLanguage] of string = ('.mpas', '.mbas', '.c');
var
  ListOfModInPlugins, ListOfModOutPlugins, ListOfDefInPlugins: TStringList;
  InPlugin: PInPlugin;
  OutPlugins: TPModOutPluginWithLangArr;
  InDefPlugin: PInDefPlugin;

  CurrentArchitecture: TArcBitSizeType;
  i: Integer;
  OutDir, DeviceName, DeviceNamePrefix, DestFile: string;
  GenLib: string;
  DeviceContentLog: string;
  ErrorsFound: Boolean;
  DeviceContent: TDevLibContent;
  DevRAMInfo: TDevRAMInfo;
begin
  btnGenerateFromPIC.Enabled := False;
  try
    if lbeInputPICFile.Text = '' then
    begin
      MessageDlg('No input file is set. Please set an input file (*.PIC).', mtError, [mbOK], 0);
      Exit;
    end;

    //{$IFNDEF OutPreview}
      if lbeOutputDir.Text = '' then
      begin
        MessageDlg('No output directory (Defs) is set. Please set an output directory (where *.mpas, *.mbas, *.c, *.mlk, *.json, are saved).', mtError, [mbOK], 0);
        Exit;
      end;
    //{$ENDIF}

    if GetOutLangCheckedCount = 0 then
    begin
      MessageDlg('No output file type is set. Please check at least one output file type.', mtError, [mbOK], 0);
      Exit;
    end;

    memLog.Lines.Add('Starting..');
    ErrorsFound := False;

    CreateStringLists([@ListOfModInPlugins, @ListOfModOutPlugins, @ListOfDefInPlugins]);
    try
      ListOfModInPlugins.Add(ResolvePathWithReplacements(lbePICModuleInPlugin.Text));
      LoadInPlugins(ListOfModInPlugins);

      ListOfDefInPlugins.Add(ResolvePathWithReplacements(lbePICDefInPlugin.Text));
      LoadInDefPlugins(ListOfDefInPlugins);
      try
        InPlugin := GetInPluginByIndex(0);

        if not InPlugin^.Info.Initialized then
        begin
          memLog.Lines.Add('Input (module) plugin is not initialized. ' + InPlugin^.Info.LoadingError);
          ErrorsFound := True;
          Exit;
        end;

        InDefPlugin := GetInDefPluginByIndex(0);
        if not InDefPlugin^.Info.Initialized then
        begin
          memLog.Lines.Add('Input (definition) plugin is not initialized. ' + InDefPlugin^.Info.LoadingError);
          ErrorsFound := True;
          Exit;
        end;

        InDefPlugin^.LoadInputFile(ResolvePathWithReplacements(lbeInputPICFile.Text));

        CurrentArchitecture := TArcBitSizeType(rdgrpArchBitSize.ItemIndex);
        if chkAutoDetectBitSize.Checked then
        begin
          CurrentArchitecture := InDefPlugin^.GetArcBitSizeType;
          rdgrpArchBitSize.ItemIndex := Ord(CurrentArchitecture);
          rdgrpArchBitSize.Repaint;
        end;

        InPlugin^.LoadInputFile(ResolvePathWithReplacements(lbeInputPICFile.Text));      //same file


        try
          GetListOfModOutPlugins(ListOfModOutPlugins);

          LoadModOutPlugins(ListOfModOutPlugins);
          try
            SetLength(OutPlugins, ListOfModOutPlugins.Count);
            try
              for i := 0 to Length(OutPlugins) - 1 do
              begin
                OutPlugins[i].Plugin := GetModOutPluginByIndex(i);

                if not OutPlugins[i].Plugin^.Info.Initialized then
                begin
                  ErrorsFound := True;
                  Exit;
                end;

                OutPlugins[i].Language := OutPlugins[i].Plugin^.GetPluginOutputLanguage;
              end;

              OutDir := ResolvePathWithReplacements(lbeOutputDir.Text);
              if OutDir[Length(OutDir)] <> PathDelim then
                OutDir := OutDir + PathDelim;

              ExtractPICDeviceName(InPlugin^.GetDeviceName, DeviceName, DeviceNamePrefix);

              try
                for i := 0 to Length(OutPlugins) - 1 do
                begin
                  DestFile := OutDir + DeviceName + COutFileExtByLanguage[OutPlugins[i].Language];
                  memLog.Lines.Add('DestFile: ' + DestFile);
                  OutPlugins[i].FileName := DestFile;
                  OutPlugins[i].Plugin^.InitFile(DestFile);
                end;
              except
                on E: Exception do
                begin
                  ErrorsFound := True;
                  memLog.Lines.Add('Exception on InitFile for plugin: "' + OutPlugins[i].Plugin^.Info.LibPath + '"' + E.Message);
                end;
              end;

              with DeviceContent do
                CreateStringLists([@SFRNames, @Sizes, @BitAvailabilities, @Addresses, @BitNames, @RegExtensions]);

              with DevRAMInfo do
                CreateStringLists([@SFRNames, @Addresses, @RegExtensions, @RegionIDs]);
              try
                DeviceContent.CurrentArchitecture := CurrentArchitecture;
                DeviceContentLog := GetDeviceContent(InPlugin, DeviceContent);
                memLog.Lines.Add(DeviceContentLog);

                GenLib := GenerateLibrary(DeviceContent, OutPlugins, lbe__CONST_FAR_PREFIX.Text);

                GenerateLibraries(OutPlugins, DeviceName);
                GetDevRAMInfoFromDevLibContent(DeviceContent, DevRAMInfo);
                if CurrentArchitecture = abs32bit then
                  AddDevRAMInfoFromPlugin(InDefPlugin, DevRAMInfo);

                for i := 0 to Length(OutPlugins) - 1 do
                  GenerateDefinitionsFiles(InDefPlugin, InPlugin, DevRAMInfo, DeviceName, DeviceNamePrefix, CurrentArchitecture, OutPlugins[i].Language, FLibMatrix);

              finally
                with DeviceContent do
                  FreeStringLists([@SFRNames, @Sizes, @BitAvailabilities, @Addresses, @BitNames, @RegExtensions]);

                with DevRAMInfo do
                  FreeStringLists([@SFRNames, @Addresses, @RegExtensions, @RegionIDs]);
              end;
            finally
              SetLength(OutPlugins, 0);
            end;
          finally
            UnloadModOutPlugins;
          end;
        finally
          InPlugin^.UnloadInputFile;
          InDefPlugin^.UnloadInputFile;
        end;

        memLog.Lines.Add('Generating files...');
        memLog.Lines.Add(GenLib);
        memLog.Lines.Add('Done');
      finally
        UnloadInPlugins;
        UnloadInDefPlugins;
      end;
    finally
      FreeStringLists([@ListOfModInPlugins, @ListOfModOutPlugins, @ListOfDefInPlugins]);

      memLog.Lines.Add('');

      if ErrorsFound then
        MessageDlg('There are errors on generating file(s). See log.', mtError, [mbOK], 0);
    end;
  finally
    btnGenerateFromPIC.Enabled := True;
  end;
end;


procedure TfrmMikDefGen.btnBrowsePICFileClick(Sender: TObject);
begin
  OpenDialog1.InitialDir := ExtractFileDir(lbeInputPICFile.Text);
  if not OpenDialog1.Execute then
    Exit;

  lbeInputPICFile.Text := OpenDialog1.FileName;
end;


procedure TfrmMikDefGen.btnBrowsePICModuleInPluginClick(Sender: TObject);
begin
  if not OpenDialog2.Execute then
    Exit;

  lbePICModuleInPlugin.Text := OpenDialog2.FileName;
  UpdateGenericPluginInfo(lbePICModuleInPlugin.Text, lblPICModuleInPluginName);
end;


procedure TfrmMikDefGen.btnBrowsePICModuleOutPluginBasClick(Sender: TObject);
begin
  if not OpenDialog2.Execute then
    Exit;

  lbePICModuleOutPluginBas.Text := OpenDialog2.FileName;
  UpdateGenericPluginInfo(lbePICModuleOutPluginBas.Text, lblPICModuleOutPluginBasName);
end;


procedure TfrmMikDefGen.btnBrowsePICModuleOutPluginCClick(Sender: TObject);
begin
  if not OpenDialog2.Execute then
    Exit;

  lbePICModuleOutPluginC.Text := OpenDialog2.FileName;
  UpdateGenericPluginInfo(lbePICModuleOutPluginC.Text, lblPICModuleOutPluginCName);
end;


procedure TfrmMikDefGen.btnBrowsePICModuleOutPluginPasClick(Sender: TObject);
begin
  if not OpenDialog2.Execute then
    Exit;

  lbePICModuleOutPluginPas.Text := OpenDialog2.FileName;
  UpdateGenericPluginInfo(lbePICModuleOutPluginPas.Text, lblPICModuleOutPluginPasName);
end;


procedure TfrmMikDefGen.btnDetectBitSizeClick(Sender: TObject);
var
  ListOfDefInPlugins: TStringList;
  InDefPlugin: PInDefPlugin;
begin
  ListOfDefInPlugins := TStringList.Create;
  try
    ListOfDefInPlugins.Add(ResolvePathWithReplacements(lbePICDefInPlugin.Text));
    LoadInDefPlugins(ListOfDefInPlugins);
    try
      InDefPlugin := GetInDefPluginByIndex(0);
      if not InDefPlugin^.Info.Initialized then
      begin
        memLog.Lines.Add('Input (definition) plugin is not initialized. ' + InDefPlugin^.Info.LoadingError);
        Exit;
      end;

      InDefPlugin^.LoadInputFile(ResolvePathWithReplacements(lbeInputPICFile.Text));
      try
        rdgrpArchBitSize.Enabled := False;
        Sleep(200);
        rdgrpArchBitSize.Repaint;
        rdgrpArchBitSize.ItemIndex := Ord(InDefPlugin^.GetArcBitSizeType);
        rdgrpArchBitSize.Enabled := True;
      finally
        InDefPlugin^.UnloadInputFile;
      end;
    finally
      UnloadInDefPlugins;
    end;
  finally
    ListOfDefInPlugins.Free;
  end;
end;


procedure TfrmMikDefGen.btnBrowseOutputDirClick(Sender: TObject);
begin
  SelectDirectoryDialog1.InitialDir := lbeOutputDir.Text;
  if not SelectDirectoryDialog1.Execute then
    Exit;

  lbeOutputDir.Text := SelectDirectoryDialog1.FileName;
end;


procedure TfrmMikDefGen.btnBrowseLibMatrixClick(Sender: TObject);
var
  SelDirDlg: TSelectDirectoryDialog;
begin
  SelDirDlg := TSelectDirectoryDialog.Create(nil);
  try
    SelDirDlg.InitialDir := lbePathToLibMatrix.Text;
    if not SelDirDlg.Execute then
      Exit;

    lbePathToLibMatrix.Text := SelDirDlg.FileName;
  finally
    SelDirDlg.Free;
  end;
end;


procedure TfrmMikDefGen.btnBrowsePICDefInPluginClick(Sender: TObject);
begin
  if not OpenDialog2.Execute then
    Exit;

  lbePICDefInPlugin.Text := OpenDialog2.FileName;
  UpdateGenericPluginInfo(lbePICDefInPlugin.Text, lblPICDefInPluginName);
end;


procedure TfrmMikDefGen.LoadLibMatrix;
var
  PathToLibMatrix: string;
  i: Integer;
begin
  PathToLibMatrix := ResolvePathWithReplacements(lbePathToLibMatrix.Text);
  LoadLibMatrixFromFile(PathToLibMatrix, FLibMatrix);

  //restore full paths, to be used by mlk generator
  PathToLibMatrix := ExtractFilePath(PathToLibMatrix);
  for i := 0 to Length(FLibMatrix) - 1 do
    FLibMatrix[i].FileName := PathToLibMatrix + FLibMatrix[i].FileName;
end;

end.

