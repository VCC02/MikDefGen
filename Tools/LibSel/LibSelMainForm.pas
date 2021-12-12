{
    MikDefGen  - Tool for adding device support to compilers
    Copyright (C) 2021 VCC
    initial release date: 02 Dec 2021
    initial author: VCC

    This file is part of MikDefGen project.

    MikDefGen.LibSel  - Tool used to manage libray usage for devices.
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

unit LibSelMainForm;

{$mode objfpc}{$H+}
{$WARN 4105 off : Implicit string type conversion with potential data loss from "$1" to "$2"}
interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Menus, ComCtrls, VirtualTrees, MikDefGenInPlugins;

type

  TDeviceRec = record
    Name: string;
    Category: string; //usually the PIC family, like 'PIC18F-Q_DFP' from  '\packs\Microchip\PIC18F-Q_DFP\1.11.185\edc'. It is used to reduce the search space.
    ISA: string; //Can have multiple strings (e.g. for PIC32MZ)
    MemInfo: string; //will have multiple strings
    LibSel: string; //The length of this string should match the available library count. Each character is a library selection. A '1' means the library is selected.
    FileName: string; //Not saved in the list of devices. Will be '' on loading the file.
  end;

  TDeviceRecArr = array of TDeviceRec;


  TDevSection = record
    Name: string; //category name
    FileName: string;
    Devices: TStringList;
  end;

  TDevSectionArr = array of TDevSection;

  { TfrmLibSelMain }

  TfrmLibSelMain = class(TForm)
    btnBrowseForPlugin: TButton;
    btnBrowseSourcesBaseDir: TButton;
    btnPluginInfo: TButton;
    chkAutoLoadDevicesInfo: TCheckBox;
    chkDisplayLibraryAliasesAndTypes: TCheckBox;
    imglstUsedLibs: TImageList;
    lbeSourcesBaseDir: TLabeledEdit;
    lbeSearchForMemoryInfo: TLabeledEdit;
    lbeSearchForCategory: TLabeledEdit;
    lbePICModuleInPlugin: TLabeledEdit;
    lbeSearchForLibrary: TLabeledEdit;
    lblLibraries: TLabel;
    lbeSearchForDevice: TLabeledEdit;
    lbeSearchForInstructionset: TLabeledEdit;
    lblDevices: TLabel;
    MenuItemCopyPathsOfSelectedDeviceFiles: TMenuItem;
    MenuItemSpaceCopyDev: TMenuItem;
    MenuItemRefreshDeviceInformationEntireList: TMenuItem;
    MenuItemRefreshDeviceInformationStartAtSelected: TMenuItem;
    MenuItemRefreshDeviceInformation: TMenuItem;
    MenuItemSpaceRefreshDevInfo: TMenuItem;
    MenuItemPasteDevLibrarySelectionOverwriteStartingWithFirstSel: TMenuItem;
    MenuItemPasteDevLibrarySelectionOverwriteFirstSelectedDevices: TMenuItem;
    MenuItemPasteDevLibrarySelection: TMenuItem;
    MenuItemCopyDevLibrarySelection: TMenuItem;
    MenuItemCopyPasteDevSeparator: TMenuItem;
    MenuItemPluginInfoGetArcBitSizeType: TMenuItem;
    MenuItemPluginInfoGetPluginVersion: TMenuItem;
    MenuItemPluginInfoLogToClipboard: TMenuItem;
    MenuItemPluginInfoGetPluginLastError: TMenuItem;
    MenuItemSetAliasesAndTypes: TMenuItem;
    MenuItemLibSeparator: TMenuItem;
    MenuItemExit: TMenuItem;
    N2: TMenuItem;
    MenuItemSaveAs: TMenuItem;
    MenuItemSave: TMenuItem;
    MenuItemLibraries: TMenuItem;
    MenuItemDevices: TMenuItem;
    MenuItemOpenFile: TMenuItem;
    MenuItemNewFile: TMenuItem;
    MenuItemFile: TMenuItem;
    mmMain: TMainMenu;
    MenuItemRemoveSelectedLibraries: TMenuItem;
    MenuItemAddLibraries: TMenuItem;
    MenuItemSetLibraryUsageByMlkFiles: TMenuItem;
    MenuItemAddDevicesToList: TMenuItem;
    MenuItemSetDeviceCategory: TMenuItem;
    MenuItemRemoveSelectedDevices: TMenuItem;
    N1: TMenuItem;
    MenuItemLibrarySelection: TMenuItem;
    OpenDialog1: TOpenDialog;
    pmDevices: TPopupMenu;
    pmLibraries: TPopupMenu;
    pmPluginInfo: TPopupMenu;
    prbMisc: TProgressBar;
    tmrSearchForDevice: TTimer;
    tmrSearchForLibrary: TTimer;
    tmrStartup: TTimer;
    vstLibraries: TVirtualStringTree;
    vstDevices: TVirtualStringTree;
    procedure btnBrowseForPluginClick(Sender: TObject);
    procedure btnBrowseSourcesBaseDirClick(Sender: TObject);
    procedure btnPluginInfoClick(Sender: TObject);
    procedure chkDisplayLibraryAliasesAndTypesChange(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure lbeSearchForCategoryChange(Sender: TObject);
    procedure lbeSearchForDeviceChange(Sender: TObject);
    procedure lbeSearchForInstructionsetChange(Sender: TObject);
    procedure lbeSearchForLibraryChange(Sender: TObject);
    procedure lbeSearchForMemoryInfoChange(Sender: TObject);
    procedure MenuItemAddDevicesToListClick(Sender: TObject);
    procedure MenuItemAddLibrariesClick(Sender: TObject);
    procedure MenuItemCopyDevLibrarySelectionClick(Sender: TObject);
    procedure MenuItemCopyPathsOfSelectedDeviceFilesClick(Sender: TObject);
    procedure MenuItemExitClick(Sender: TObject);
    procedure MenuItemLibrarySelectionClick(Sender: TObject);
    procedure MenuItemNewFileClick(Sender: TObject);
    procedure MenuItemOpenFileClick(Sender: TObject);
    procedure MenuItemPasteDevLibrarySelectionOverwriteFirstSelectedDevicesClick
      (Sender: TObject);
    procedure MenuItemPasteDevLibrarySelectionOverwriteStartingWithFirstSelClick
      (Sender: TObject);
    procedure MenuItemPluginInfoGetArcBitSizeTypeClick(Sender: TObject);
    procedure MenuItemPluginInfoGetPluginLastErrorClick(Sender: TObject);
    procedure MenuItemPluginInfoGetPluginVersionClick(Sender: TObject);
    procedure MenuItemPluginInfoLogToClipboardClick(Sender: TObject);
    procedure MenuItemRefreshDeviceInformationEntireListClick(Sender: TObject);
    procedure MenuItemRefreshDeviceInformationStartAtSelectedClick(
      Sender: TObject);
    procedure MenuItemRemoveSelectedDevicesClick(Sender: TObject);
    procedure MenuItemRemoveSelectedLibrariesClick(Sender: TObject);
    procedure MenuItemSaveAsClick(Sender: TObject);
    procedure MenuItemSaveClick(Sender: TObject);
    procedure MenuItemSetAliasesAndTypesClick(Sender: TObject);
    procedure MenuItemSetDeviceCategoryClick(Sender: TObject);
    procedure MenuItemSetLibraryUsageByMlkFilesClick(Sender: TObject);
    procedure tmrSearchForDeviceTimer(Sender: TObject);
    procedure tmrSearchForLibraryTimer(Sender: TObject);
    procedure tmrStartupTimer(Sender: TObject);
    procedure vstDevicesGetImageIndex(Sender: TBaseVirtualTree;
      Node: PVirtualNode; Kind: TVTImageKind; Column: TColumnIndex;
      var Ghosted: Boolean; var ImageIndex: Integer);
    procedure vstDevicesGetText(Sender: TBaseVirtualTree; Node: PVirtualNode;
      Column: TColumnIndex; TextType: TVSTTextType; var CellText: String);
    procedure vstDevicesKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure vstLibrariesGetText(Sender: TBaseVirtualTree; Node: PVirtualNode;
      Column: TColumnIndex; TextType: TVSTTextType; var CellText: String);
    procedure vstLibrariesKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);

  private
    FLibraries: TStringList;
    FLibraryAliases: TStringList; //LibFile=Alias  - not sorted
    FLibraryTypes: TStringList;   //LibFile=Type   - not sorted
    FLibraryPackageNames: TStringList;  //used on official libraries, which come installed as packages. e.g. "Memory manager dlmalloc" in mikroC

    FDevices: TDeviceRecArr;
    FDeviceCategories: TStringList;

    FFixedColCount: Integer;
    FDevicesInitDir: string;
    FLibrariesInitDir: string;
    FMlkInitDir: string;
    FProjectInitDir: string;

    FInPlugin: PInPlugin;

    FProjectFileName: string;
    FModified: Boolean;

    procedure SetModified(Value: Boolean);
    procedure SetProjectFileName(Value: string);
    procedure SetAppCaption;

    function GetSettingsFileName: string;
    function GetDeviceCategoriesFileName: string;
    procedure LoadSettingFromIni;
    procedure SaveSettingsToIni;
    procedure LoadDeviceCategoriesFromIni;
    procedure SaveDeviceCategoriesToIni;

    procedure DevicesAsSections(var ASections: TDevSectionArr);

    procedure NewFile;
    procedure OpenProjectFile(AFileName: string);
    procedure SaveProjectFile(AFileName: string);

    procedure NewFileWithDialogs;
    function SaveNewFileWithDialogs: Boolean;

    function GetFileFilter: string;

    function GetDeviceIndex(ADeviceName: string): Integer;
    procedure GetListOfFilesFromDir(AList: TStringList; ADir, AExtension: string);

    procedure RemoveExtensionFromFileNames(AList: TStringList; AExt: string);
    procedure RemovePICExtensionFromDevices(AList: TStringList);
    procedure GetListOfPICDevicesFromDir(AList: TStringList; ADir: string);
    procedure AddNewColumns(AInitialLibraries: TStringList);

    procedure SearchForLibrary;
    procedure SearchForDevice;
    function ResolvePathWithReplacements(APath: string): string;
    procedure DeleteDeviceFromList(AIndex: Integer);
    procedure RemoveSelectedDevices;
    procedure GetInfoFromNewDevices(AInitialDeviceIndex: Integer);
    procedure AddDevicesToList(AListOfFiles: TStrings; ADevCategory: string);
    procedure RemoveLibrary(AIndex: Integer);
    procedure RemoveSelectedLibraries;
    procedure SetLibrariesAdditionalInfoFromMlkFiles(AMlkDir: string; AStartNode: PVirtualNode; ASearchAllLibraries: Boolean);
    procedure SetLibraryUsageByMlkFiles(AMlkDir: string);
    procedure SearchForDeviceLabeledEditChange(Sender: TObject);
    procedure RecreateDevicesColumns;
    function PastedLibraryListMatchesCurrentList(APastedList: TStringList): Boolean;
  protected
    property Modified: Boolean read FModified write SetModified;
    property ProjectFileName: string read FProjectFileName write SetProjectFileName;
  public

  end;

var
  frmLibSelMain: TfrmLibSelMain;

implementation

{$R *.frm}


uses
  IniFiles, LibSelCatSelForm, LibSelChkForm, LCLType, DOM, XMLRead,
  Clipbrd, PluginUtils;

const
  CPICPrefix = 'PIC';  //keep this uppercase
  CPICExt = '.' + CPICPrefix;
  CLibFilterExtensions: array[0..4] of string = ('.mcl', '.emcl', '.mpas', '.mbas', '.c');
  CNoLibStr{: Char} = '_';
  CLibSet{: Char} = '1';    //shared with MikDefGen
  CAppDirReplacement = '$AppDir$';
  CCategoryPrefix = 'Cat.'; //used in project files, to identify categories
  CProjectExt = '.mdglib';
  CProjectFileFilter = 'MikDefGen LibSel files (*' + CProjectExt + ')|*' + CProjectExt + '|All Files (*.*)|*.*';

  CLibrariesIniSection = 'Libraries';
  CLibSelIniSection = 'LibSel';


function RemoveExtensionFromDeviceName(ADeviceName, AExt: string): string;
var
  PosExt: Integer;
begin
  PosExt := Pos(AExt, ADeviceName);
  if PosExt > 0 then
    Result := Copy(ADeviceName, 1, PosExt - 1)
  else
    Result := ADeviceName;
end;


function ReplacePICPrefix(ADevName: string): string;
var
  PosPIC: Integer;
begin
  Result := ADevName;
  PosPIC := Pos(CPICPrefix, ADevName);

  if PosPIC > 0 then
    Result := 'P' + Copy(ADevName, PosPIC + Length(CPICPrefix), MaxInt);    //this will also remove 'DS' from 'DSPIC'
end;


procedure GetListOfLibrariesFromMlkFile(AMlkFileName: string; AListOfLibraries: TStringList; AListOfAliases: TStringList = nil; AListOfLibTypes: TStringList = nil; AListOfLibPackageNames: TStringList = nil);
var
  MCUNode, LibrariesNode, LibFileNode: TDOMNode;
  MlkFile: TXMLDocument;
  i: Integer;
begin
  try
    try
      ReadXMLFile(MlkFile, AMlkFileName);

      AListOfLibraries.Clear;
      MCUNode := MlkFile.FindNode('MCU');
      if MCUNode = nil then
        Exit;

      LibrariesNode := MCUNode.FindNode('LIBRARIES');

      if LibrariesNode <> nil then
        for i := 0 to LibrariesNode.ChildNodes.Count - 1 do
          if LibrariesNode.ChildNodes.Item[i].NodeName = 'LIB' then
          begin
            LibFileNode := LibrariesNode.ChildNodes.Item[i].FindNode('FILE');
            if LibFileNode <> nil then
              AListOfLibraries.Add(string(LibFileNode.FirstChild.NodeValue))  //the actual value is in a hidden child node
            else
              AListOfLibraries.Add('Unknown_Lib_' + IntToStr(i));

            if AListOfAliases <> nil then
            begin
              LibFileNode := LibrariesNode.ChildNodes.Item[i].FindNode('ALIAS');
              if LibFileNode <> nil then
                AListOfAliases.Add(string(LibFileNode.FirstChild.NodeValue))  //the actual value is in a hidden child node
              else
                AListOfAliases.Add('');
            end;

            if AListOfLibTypes <> nil then
            begin
              LibFileNode := LibrariesNode.ChildNodes.Item[i].FindNode('TYPE');
              if LibFileNode <> nil then
                AListOfLibTypes.Add(string(LibFileNode.FirstChild.NodeValue))  //the actual value is in a hidden child node
              else
                AListOfLibTypes.Add('');
            end;

            if AListOfLibPackageNames <> nil then
            begin
              LibFileNode := LibrariesNode.ChildNodes.Item[i].FindNode('PACKAGE_NAME');
              if LibFileNode <> nil then
                AListOfLibPackageNames.Add(string(LibFileNode.FirstChild.NodeValue))  //the actual value is in a hidden child node
              else
                AListOfLibPackageNames.Add('');
            end;
          end;
    finally
      FreeAndNil(MlkFile);
    end;
  except
    on E: Exception do
      //do nothing for now
  end;
end;


{ TfrmLibSelMain }


procedure TfrmLibSelMain.FormCreate(Sender: TObject);
begin
  FLibraries := TStringList.Create;
  FLibraryAliases := TStringList.Create;
  FLibraryTypes := TStringList.Create;
  FLibraryPackageNames := TStringList.Create;

  FDeviceCategories := TStringList.Create;
  SetLength(FDevices, 0);
  FFixedColCount := vstDevices.Header.Columns.Count;

  FProjectFileName := '';
  FModified := False;
  tmrStartup.Enabled := True;
end;


procedure TfrmLibSelMain.FormDestroy(Sender: TObject);
begin
  FLibraries.Free;
  FLibraryAliases.Free;
  FLibraryTypes.Free;
  FLibraryPackageNames.Free;

  SetLength(FDevices, 0);
  try
    SaveSettingsToIni;
  except
  end;

  FDeviceCategories.Free;

  try
    UnloadInPlugins;
  except
  end;
end;


procedure TfrmLibSelMain.LoadSettingFromIni;
var
  Ini: TMemIniFile;
begin
  Ini := TMemIniFile.Create(GetSettingsFileName);
  try
    Left := Ini.ReadInteger('Window', 'Left', Left);
    Top := Ini.ReadInteger('Window', 'Top', Top);
    Width := Ini.ReadInteger('Window', 'Width', Width);
    Height := Ini.ReadInteger('Window', 'Height', Height);

    FDevicesInitDir := Ini.ReadString('Settings', 'DevicesInitDir', '');
    FLibrariesInitDir := Ini.ReadString('Settings', 'LibrariesInitDir', '');
    FMlkInitDir := Ini.ReadString('Settings', 'MlkInitDir', '');
    FProjectInitDir := Ini.ReadString('Settings', 'ProjectInitDir', '');
    lbeSourcesBaseDir.Text := Ini.ReadString('Settings', 'SourceFilesBaseDir', lbeSourcesBaseDir.Text); //can be path to MBPLABX
    chkDisplayLibraryAliasesAndTypes.Checked := Ini.ReadBool('Settings', 'DisplayLibraryAliasesAndTypes', chkDisplayLibraryAliasesAndTypes.Checked);
    chkAutoLoadDevicesInfo.Checked := Ini.ReadBool('Settings', 'AutoLoadDevicesInfo', chkAutoLoadDevicesInfo.Checked);

    lbePICModuleInPlugin.Text := Ini.ReadString('Plugins', 'PICModuleIn', CAppDirReplacement + '\..\InPlugins\MikDefGenInPIC.dll');
  finally
    Ini.Free;
  end;

  LoadDeviceCategoriesFromIni;
end;


procedure TfrmLibSelMain.SaveSettingsToIni;
var
  Ini: TMemIniFile;
begin
  Ini := TMemIniFile.Create(GetSettingsFileName);
  try
    Ini.WriteInteger('Window', 'Left', Left);
    Ini.WriteInteger('Window', 'Top', Top);
    Ini.WriteInteger('Window', 'Width', Width);
    Ini.WriteInteger('Window', 'Height', Height);

    Ini.WriteString('Settings', 'DevicesInitDir', FDevicesInitDir);
    Ini.WriteString('Settings', 'LibrariesInitDir', FLibrariesInitDir);
    Ini.WriteString('Settings', 'MlkInitDir', FMlkInitDir);
    Ini.WriteString('Settings', 'ProjectInitDir', FProjectInitDir);
    Ini.WriteString('Settings', 'SourceFilesBaseDir', lbeSourcesBaseDir.Text);
    Ini.WriteBool('Settings', 'DisplayLibraryAliasesAndTypes', chkDisplayLibraryAliasesAndTypes.Checked);
    Ini.WriteBool('Settings', 'AutoLoadDevicesInfo', chkAutoLoadDevicesInfo.Checked);

    Ini.WriteString('Plugins', 'PICModuleIn', lbePICModuleInPlugin.Text);

    Ini.UpdateFile;
  finally
    Ini.Free;
  end;

  SaveDeviceCategoriesToIni;
end;


procedure TfrmLibSelMain.LoadDeviceCategoriesFromIni;
var
  Ini: TMemIniFile;
  i, CategoriesCount: Integer;
begin
  Ini := TMemIniFile.Create(GetDeviceCategoriesFileName);
  try
    CategoriesCount := Ini.ReadInteger('DeviceCategories', 'Count', 0);

    for i := 0 to CategoriesCount - 1 do
      FDeviceCategories.Add(Ini.ReadString('DeviceCategories', 'Item_' + IntToStr(i), 'DevCat'));
  finally
    Ini.Free;
  end;
end;


procedure TfrmLibSelMain.SaveDeviceCategoriesToIni;
var
  Ini: TMemIniFile;
  i, CategoriesCount: Integer;
begin
  Ini := TMemIniFile.Create(GetDeviceCategoriesFileName);
  try
    CategoriesCount := FDeviceCategories.Count;
    Ini.WriteInteger('DeviceCategories', 'Count', CategoriesCount);

    for i := 0 to CategoriesCount - 1 do
      Ini.WriteString('DeviceCategories', 'Item_' + IntToStr(i), FDeviceCategories.Strings[i]);

    Ini.UpdateFile;
  finally
    Ini.Free;
  end;
end;


procedure TfrmLibSelMain.SetModified(Value: Boolean);
begin
  if FModified <> Value then
  begin
    FModified := Value;
    SetAppCaption;
  end;
end;


procedure TfrmLibSelMain.SetProjectFileName(Value: string);
begin
  if FProjectFileName <> Value then
  begin
    FProjectFileName := Value;
    SetAppCaption;
  end;
end;


procedure TfrmLibSelMain.SetAppCaption;
begin
  Caption := 'MikDefGen - Library Selector';
  if FProjectFileName <> '' then
    Caption := Caption + '(' + FProjectFileName + ')';

  if FModified then
    Caption := Caption + '  - modified';
end;


procedure TfrmLibSelMain.SearchForLibrary;
var
  SearchText: string;
  Node: PVirtualNode;
  Visibility: Boolean;
  DevCol: TVirtualTreeColumn;
begin
  SearchText := UpperCase(lbeSearchForLibrary.Text);

  Node := vstLibraries.GetFirst;
  if Node = nil then
    Exit;

  vstLibraries.BeginUpdate;
  vstDevices.BeginUpdate;
  try
    repeat
      Visibility := (SearchText = '') or (Pos(SearchText, UpperCase(FLibraries.Strings[Node^.Index])) > 0);

      vstLibraries.IsVisible[Node] := Visibility;
      DevCol := vstDevices.Header.Columns.Items[Integer(Node^.Index) + FFixedColCount];

      if Visibility then
        DevCol.Options := DevCol.Options + [coVisible]
      else
        DevCol.Options := DevCol.Options - [coVisible];

      Node := Node^.NextSibling;
    until Node = nil;
  finally
    vstLibraries.EndUpdate;
    vstDevices.EndUpdate;
  end;
end;


procedure TfrmLibSelMain.SearchForDevice;
var
  DevNameSearchText, ISASearchText, CategoryText, MemoryInfoText: string;
  Node: PVirtualNode;
  Visibility: Boolean;

  function MemInfoTextFound: Boolean;
  var
    i: Integer;
    MemInfoLines: TStringList;
    FoundCount: Integer;
  begin
    MemInfoLines := TStringList.Create;
    try
      if Pos(' ', MemoryInfoText) = 0 then
        Result := Pos(MemoryInfoText, UpperCase(FDevices[Node^.Index].MemInfo)) > 0
      else
      begin
        MemInfoLines.Text := StringReplace(MemoryInfoText, ' ', LineEnding, [rfReplaceAll]);

        FoundCount := 0;
        for i := 0 to MemInfoLines.Count - 1 do
          if Pos(MemInfoLines.Strings[i], UpperCase(FDevices[Node^.Index].MemInfo)) > 0 then
            Inc(FoundCount);

        Result := FoundCount = MemInfoLines.Count; //all of them have to be found (Operation: AND)
      end;
    finally
      MemInfoLines.Free;
    end;
  end;

begin
  DevNameSearchText := UpperCase(lbeSearchForDevice.Text);
  CategoryText := UpperCase(lbeSearchForCategory.Text);
  ISASearchText := UpperCase(lbeSearchForInstructionset.Text);
  MemoryInfoText := UpperCase(lbeSearchForMemoryInfo.Text);


  Node := vstDevices.GetFirst;
  if Node = nil then
    Exit;

  vstDevices.BeginUpdate;
  try
    repeat
      Visibility := ((DevNameSearchText = '') or (Pos(DevNameSearchText, UpperCase(FDevices[Node^.Index].Name)) > 0)) and
                    ((CategoryText = '') or (Pos(CategoryText, UpperCase(FDevices[Node^.Index].Category)) > 0)) and
                    ((ISASearchText = '') or (Pos(ISASearchText, UpperCase(FDevices[Node^.Index].ISA)) > 0)) and
                    ((MemoryInfoText = '') or MemInfoTextFound);

      vstDevices.IsVisible[Node] := Visibility;
      Node := Node^.NextSibling;
    until Node = nil;
  finally
    vstDevices.EndUpdate;
  end;
end;


procedure TfrmLibSelMain.lbeSearchForLibraryChange(Sender: TObject);
begin
  tmrSearchForLibrary.Enabled := True;

  if lbeSearchForLibrary.Text = '' then
    lbeSearchForLibrary.Color := clDefault
  else
    lbeSearchForLibrary.Color := clYellow;
end;


procedure TfrmLibSelMain.MenuItemAddDevicesToListClick(Sender: TObject);
var
  OpenDialog: TOpenDialog;
  DevCategory: string;
begin
  OpenDialog := TOpenDialog.Create(nil);
  try
    OpenDialog.Filter := 'PIC files (*.PIC)|*.PIC|All files (*.*)|*.*';
    OpenDialog.Options := OpenDialog.Options + [ofAllowMultiSelect];
    OpenDialog.InitialDir := FDevicesInitDir;

    if not OpenDialog.Execute then
      Exit;

    FDevicesInitDir := ExtractFileDir(OpenDialog.FileName);

    DevCategory := OpenDialog.FileName;
    if not SelectDeviceCategory(FDeviceCategories, FDevicesInitDir, DevCategory) then
      Exit;

    AddDevicesToList(OpenDialog.Files, DevCategory);
    Modified := True;
  finally
    OpenDialog.Free;
  end;
end;


procedure TfrmLibSelMain.RecreateDevicesColumns;
var
  i: Integer;
  Col: TVirtualTreeColumn;
begin
  for i := vstDevices.Header.Columns.Count - 1 downto FFixedColCount do
    vstDevices.Header.Columns.Delete(i);

  for i := 0 to FLibraries.Count - 1 do
  begin
    Col := vstDevices.Header.Columns.Add;
    Col.Text := FLibraries.Strings[i];
    Col.MinWidth := vstDevices.Canvas.TextWidth(Col.Text) + 20;
  end;
end;


procedure TfrmLibSelMain.MenuItemAddLibrariesClick(Sender: TObject);
var
  OpenDialog: TOpenDialog;
  i: Integer;
  NewLibraries: TStringList;
  InitialLibraries: TStringList;
begin
  OpenDialog := TOpenDialog.Create(Self);
  try
    OpenDialog.Filter := GetFileFilter;
    OpenDialog.Options := OpenDialog.Options + [ofAllowMultiSelect];
    OpenDialog.InitialDir := FLibrariesInitDir;
    OpenDialog.Title := '.mcl or .emcl files from "Uses" directory or its subdirectories...';

    if not OpenDialog.Execute then
      Exit;

    FLibrariesInitDir := ExtractFileDir(OpenDialog.FileName);

    NewLibraries := TStringList.Create;
    InitialLibraries := TStringList.Create;
    try
      NewLibraries.AddStrings(OpenDialog.Files);

      for i := 0 to NewLibraries.Count - 1 do
        NewLibraries.Strings[i] := ExtractFileName(NewLibraries.Strings[i]);

      NewLibraries.Sort;

      RemoveExtensionFromFileNames(NewLibraries, CLibFilterExtensions[OpenDialog.FilterIndex - 1]);

      InitialLibraries.AddStrings(FLibraries);
      FLibraries.Sorted := True;
      FLibraries.Sort;
      FLibraries.Duplicates := dupIgnore;
      FLibraries.AddStrings(NewLibraries);
      FLibraries.Sort;

      vstLibraries.TreeOptions.PaintOptions := vstLibraries.TreeOptions.PaintOptions - [toShowBackground];
      vstLibraries.RootNodeCount := FLibraries.Count;
      vstLibraries.Repaint;

      if FLibraries.Count <> InitialLibraries.Count then
      begin
        AddNewColumns(InitialLibraries);
        RecreateDevicesColumns;
      end;

      for i := 0 to NewLibraries.Count - 1 do
      begin
        FLibraryAliases.Add(NewLibraries.Strings[i] + '='); //add empty key
        FLibraryTypes.Add(NewLibraries.Strings[i] + '='); //add empty key
        FLibraryPackageNames.Add(NewLibraries.Strings[i] + '='); //add empty key
      end;
    finally
      NewLibraries.Free;
      InitialLibraries.Free;
    end;

  finally
    OpenDialog.Free;
  end;

  Modified := True;
end;


procedure TfrmLibSelMain.MenuItemCopyDevLibrarySelectionClick(Sender: TObject);
var
  Node: PVirtualNode;
  Content: TStringList;
  i: Integer;
begin
  Node := vstDevices.GetFirstSelected;

  if Node = nil then
  begin
    MessageDlg('Please select at least one device.', mtInformation, [mbOK], 0);
    Exit;
  end;

  Content := TStringList.Create;
  try
    Content.Add('[' + CLibrariesIniSection + ']');

    for i := 0 to FLibraries.Count - 1 do
      Content.Add(FLibraries.Strings[i] + '=');

    Content.Add('');
    Content.Add('[' + CLibSelIniSection + ']');

    repeat
      if vstDevices.Selected[Node] then
        Content.Add(FDevices[Node^.Index].Name + '=' + FDevices[Node^.Index].LibSel);

      Node := Node^.NextSibling;
    until Node = nil;

    Clipboard.AsText := Content.Text;
  finally
    Content.Free;
  end;
end;


procedure TfrmLibSelMain.MenuItemCopyPathsOfSelectedDeviceFilesClick(
  Sender: TObject);
var
  Node: PVirtualNode;
  ListOfPaths: TStringList;
begin
  Node := vstDevices.GetFirstSelected;

  if Node = nil then
  begin
    MessageDlg('Please select at least one device.', mtInformation, [mbOK], 0);
    Exit;
  end;

  ListOfPaths := TStringList.Create;
  try
    repeat
      if vstDevices.Selected[Node] then
        ListOfPaths.Add(FDevices[Node^.Index].FileName);

      Node := Node^.NextSibling;
    until Node = nil;

    Clipboard.AsText := ListOfPaths.Text;
  finally
    ListOfPaths.Free;
  end;
end;


function TfrmLibSelMain.PastedLibraryListMatchesCurrentList(APastedList: TStringList): Boolean;
begin
  if APastedList.Count <> FLibraries.Count then
  begin
    Result := False;
    Exit;
  end;

  Result := APastedList.Text = FLibraries.Text;
end;


procedure CleanLibrarySelectionContents(AListOfSelections: TStringList; AExpectedLength: Integer);
var
  i, j: Integer;
  s: string;
  Modif: Boolean;
begin
  for i := 0 to AListOfSelections.Count - 1 do
  begin
    s := AListOfSelections.Strings[i];
    Modif := False;

    for j := 1 to Length(s) do
      if not (s[j] in [CNoLibStr, CLibSet]) then
      begin
        Modif := True;
        s[j] := CNoLibStr;
      end;

    if Length(s) < AExpectedLength then
    begin
      Modif := True;
      for j := Length(s) to AExpectedLength - 1 do
        s := s + CNoLibStr;
    end;

    if Modif then
      AListOfSelections.Strings[i] := s;
  end;
end;


procedure DecodePastedLibrarySelection(AListOfLibraries, AListOfSelections: TStringList);
var
  Ini: TMemIniFile;
  MemStream: TMemoryStream;
  ClipboardContent: string;
  LibrariesSel: TStringList;
  i: Integer;
begin
  MemStream := TMemoryStream.Create;
  try
    ClipboardContent := Clipboard.AsText;
    MemStream.Write(ClipboardContent[1], Length(ClipboardContent));
    MemStream.Position := 0;

    Ini := TMemIniFile.Create(MemStream);
    try
      Ini.ReadSection(CLibrariesIniSection, AListOfLibraries);

      LibrariesSel := TStringList.Create;
      try
        Ini.ReadSectionValues(CLibSelIniSection, LibrariesSel);

        for i := 0 to LibrariesSel.Count - 1 do
          AListOfSelections.Add(LibrariesSel.ValueFromIndex[i]);

        CleanLibrarySelectionContents(AListOfSelections, AListOfLibraries.Count);
      finally
        LibrariesSel.Free;
      end;
    finally
      Ini.Free;
    end;
  finally
    MemStream.Free;
  end;
end;


procedure TfrmLibSelMain.MenuItemPasteDevLibrarySelectionOverwriteFirstSelectedDevicesClick
  (Sender: TObject);
var
  PastedLibraries, PastedSelections: TStringList;
  i: Integer;
  Node: PVirtualNode;
begin
  Node := vstDevices.GetFirstSelected;

  if Node = nil then
  begin
    MessageDlg('Please select at least one device to be updated.', mtInformation, [mbOK], 0);
    Exit;
  end;

  PastedLibraries := TStringList.Create;
  PastedSelections := TStringList.Create;
  try
    DecodePastedLibrarySelection(PastedLibraries, PastedSelections);

    if not PastedLibraryListMatchesCurrentList(PastedLibraries) then
    begin
      MessageDlg('The pasted library list does not match the current available list. This content cannot be pasted.', mtError, [mbOK], 0);
      Exit;  //It is also possible to rematch by name instead of aborting the paste operation.
    end;

    i := 0;
    repeat
      if vstDevices.Selected[Node] then
      begin
        FDevices[Node^.Index].LibSel := PastedSelections.Strings[i];
        Inc(i);
      end;

      Node := Node^.NextSibling;
    until (i >= PastedSelections.Count) or (Node = nil);

    vstDevices.Repaint;
    Modified := True;
  finally
    PastedLibraries.Free;
    PastedSelections.Free;
  end;
end;


//same as above, but only the first item should be selected
procedure TfrmLibSelMain.MenuItemPasteDevLibrarySelectionOverwriteStartingWithFirstSelClick
  (Sender: TObject);
var
  PastedLibraries, PastedSelections: TStringList;
  i: Integer;
  Node: PVirtualNode;
begin
  Node := vstDevices.GetFirstSelected;

  if Node = nil then
  begin
    MessageDlg('Please select at least one device to be updated.', mtInformation, [mbOK], 0);
    Exit;
  end;

  PastedLibraries := TStringList.Create;
  PastedSelections := TStringList.Create;
  try
    DecodePastedLibrarySelection(PastedLibraries, PastedSelections);

    if not PastedLibraryListMatchesCurrentList(PastedLibraries) then
    begin
      MessageDlg('The pasted library list does not match the current available list. This content cannot be pasted.', mtError, [mbOK], 0);
      Exit;  //It is also possible to rematch by name instead of aborting the paste operation.
    end;

    i := 0;
    repeat
      FDevices[Node^.Index].LibSel := PastedSelections.Strings[i];
      Inc(i);

      Node := Node^.NextSibling;
    until (i >= PastedSelections.Count) or (Node = nil);

    vstDevices.Repaint;
    Modified := True;
  finally
    PastedLibraries.Free;
    PastedSelections.Free;
  end;
end;


procedure TfrmLibSelMain.MenuItemLibrarySelectionClick(Sender: TObject);
const
  CTCheckStateToLibSel: array[TCheckState] of Char = (CNoLibStr, 'u', CLibSet, 'c', 'm', 'x');
var
  Selection: TLibrarySelectionArr;
  Node: PVirtualNode;
  i: Integer;
  SelMix: array of Byte;
begin
  if vstDevices.RootNodeCount = 0 then
    Exit;

  Node := vstDevices.GetFirstSelected;

  if Node = nil then
  begin
    MessageDlg('Please select at least one device.', mtInformation, [mbOK], 0);
    Exit;
  end;

  SetLength(Selection, FLibraries.Count);
  SetLength(SelMix, FLibraries.Count);
  FillChar(SelMix[0], Length(SelMix), 0);
  try
    vstDevices.BeginUpdate;
    try
      repeat
        if vstDevices.Selected[Node] then
        begin
          for i := 0 to Length(SelMix) - 1 do
            SelMix[i] := SelMix[i] or Ord(FDevices[Node^.Index].LibSel[i + 1]);
        end;

        Node := Node^.NextSibling;
      until Node = nil;
    finally
      vstDevices.EndUpdate;
    end;

    for i := 0 to Length(SelMix) - 1 do
    begin
      Selection[i].Name := FLibraries.Strings[i];

      case SelMix[i] of
        Ord('_'):
          Selection[i].CheckState := csUncheckedNormal;

        Ord('1'):
          Selection[i].CheckState := csCheckedNormal;

        else
          Selection[i].CheckState := csMixedNormal;
      end;
    end;

    if SelectLibraries(Selection) then
    begin
      Node := vstDevices.GetFirstSelected;
      vstDevices.BeginUpdate;
      try
        repeat
          if vstDevices.Selected[Node] then
          begin
            for i := 0 to Length(Selection) - 1 do
            begin
              case Selection[i].CheckState of
                csUncheckedNormal, csCheckedNormal:
                  FDevices[Node^.Index].LibSel[i + 1] := CTCheckStateToLibSel[Selection[i].CheckState];

                else
                  ;
              end;
            end;
          end;

          Node := Node^.NextSibling;
        until Node = nil;
      finally
        vstDevices.EndUpdate;
      end;

      Modified := True;
    end;
  finally
    SetLength(SelMix, 0);
  end;
end;


function GetSectionIndex(ASectionName: string; var ASections: TDevSectionArr): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := 0 to Length(ASections) - 1 do
    if ASectionName = ASections[i].Name then
    begin
      Result := i;
      Exit;
    end;
end;


procedure TfrmLibSelMain.DevicesAsSections(var ASections: TDevSectionArr);
var
  CurrentSection: string;
  i, SectionIndex: Integer;
begin
  CurrentSection := '\\//\\//' + #8; //some unlikely name
  SectionIndex := -1;

  for i := 0 to Length(FDevices) - 1 do
  begin
    if FDevices[i].Category = '' then
      FDevices[i].Category := 'NoCategory';  //it has to be some valid name

    if CurrentSection <> FDevices[i].Category then
    begin
      SectionIndex := GetSectionIndex(FDevices[i].Category, ASections);
      if SectionIndex = -1 then
      begin
        SetLength(ASections, Length(ASections) + 1);
        SectionIndex := Length(ASections) - 1;
        ASections[SectionIndex].Name := FDevices[i].Category;
        ASections[SectionIndex].FileName := FDevices[i].FileName;  //the last device from the current category, decides the filename  - assume that all are part of the same directory.
        ASections[SectionIndex].Devices := TStringList.Create;
      end;
    end;

    if (SectionIndex < 0) or (SectionIndex > Length(ASections) - 1) then
      raise Exception.Create('SectionIndex out of bounds.');

    ASections[SectionIndex].Devices.Add(FDevices[i].Name + '=' + FDevices[i].LibSel);
  end;
end;


procedure TfrmLibSelMain.MenuItemSetAliasesAndTypesClick(Sender: TObject);
var
  Node: PVirtualNode;
  SearchAllLibraries: Boolean;
  SelDirDlg: TSelectDirectoryDialog;
begin
  Node := vstLibraries.GetFirstSelected;
  if Node = nil then
  begin
    Node := vstLibraries.GetFirst;
    if Node = nil then
      Exit;

    MessageDlg('All libraries will be searched in .mlk files, to get their aliases and types.', mtInformation, [mbOK], 0);
    SearchAllLibraries := True;
  end
  else
  begin
    MessageDlg('The selected libraries will be searched in .mlk files, to get their aliases and types.', mtInformation, [mbOK], 0);
    SearchAllLibraries := False;  //selected only
  end;

  SelDirDlg := TSelectDirectoryDialog.Create(nil);
  try
    SelDirDlg.InitialDir := FMlkInitDir;
    SelDirDlg.Title := 'Browse for .mlk files (Defs directory)...';
    if not SelDirDlg.Execute then
      Exit;

    FMlkInitDir := SelDirDlg.FileName;
    SetLibrariesAdditionalInfoFromMlkFiles(SelDirDlg.FileName, Node, SearchAllLibraries);
  finally
    SelDirDlg.Free;
  end;

  Modified := True;
end;


procedure TfrmLibSelMain.NewFile;
begin
  vstDevices.RootNodeCount := 0;
  SetLength(FDevices, 0);

  vstLibraries.RootNodeCount := 0;
  FLibraries.Clear;
  FLibraryAliases.Clear;
  FLibraryTypes.Clear;
  FLibraryPackageNames.Clear;

  vstDevices.TreeOptions.PaintOptions := vstDevices.TreeOptions.PaintOptions + [toShowBackground];
  vstLibraries.TreeOptions.PaintOptions := vstLibraries.TreeOptions.PaintOptions + [toShowBackground];

  RecreateDevicesColumns;
  Modified := False;
  ProjectFileName := '';
end;


procedure TfrmLibSelMain.OpenProjectFile(AFileName: string);
var
  i, j: Integer;
  Ini: TMemIniFile;
  IniSections: TStringList;
  IniDevices: TStringList;
  IniDeviceCategories: TStringList;
  CurrentCategory, DevFileName, LocalDevFileName: string;
begin
  NewFile;

  Ini := TMemIniFile.Create(AFileName);
  try
    FLibraries.Sorted := True;
    FLibraries.Duplicates := dupIgnore;
    Ini.ReadSection('Libraries', FLibraries);
    FLibraries.Sort;

    for i := 0 to FLibraries.Count - 1 do
    begin
      FLibraryAliases.Add(FLibraries.Strings[i] + '=' + Ini.ReadString('Libraries', FLibraries.Strings[i], ''));
      FLibraryTypes.Add(FLibraries.Strings[i] + '=' + Ini.ReadString('LibraryTypes', FLibraries.Strings[i], ''));
      FLibraryPackageNames.Add(FLibraries.Strings[i] + '=' + Ini.ReadString('LibraryPackageNames', FLibraries.Strings[i], ''));
    end;

    vstLibraries.RootNodeCount := FLibraries.Count;

    IniDeviceCategories := TStringList.Create;
    try
      Ini.ReadSectionRaw('CategoryPaths', IniDeviceCategories);

      IniSections := TStringList.Create;
      try
        Ini.ReadSections(IniSections);
        for i := IniSections.Count - 1 downto 0 do
          if Pos(CCategoryPrefix, IniSections.Strings[i]) <> 1 then
            IniSections.Delete(i); //remove '[Libraries]' and '[LibraryTypes]'

        for i := 0 to IniSections.Count - 1 do //not sure how to deal with category names not found in memory
        begin
          IniDevices := TStringList.Create;
          try
            Ini.ReadSectionRaw(IniSections.Strings[i], IniDevices);
            for j := 0 to IniDevices.Count - 1 do
            begin
              SetLength(FDevices, Length(FDevices) + 1);

              LocalDevFileName := IniDevices.Names[j];

              FDevices[Length(FDevices) - 1].Name := LocalDevFileName;
              FDevices[Length(FDevices) - 1].LibSel := IniDevices.ValueFromIndex[j];

              CurrentCategory := Copy(IniSections.Strings[i], Length(CCategoryPrefix) + 1, MaxInt);
              DevFileName := lbeSourcesBaseDir.Text + IniDeviceCategories.Values[CurrentCategory] + LocalDevFileName + CPICExt;
                                                                                                    //hardcoded to .PIC, for now
              FDevices[Length(FDevices) - 1].Category := CurrentCategory;
              FDevices[Length(FDevices) - 1].FileName := DevFileName;
            end;
          finally
            IniDevices.Free;
          end;
        end;
      finally
        IniSections.Free;
      end;
    finally
      IniDeviceCategories.Free;
    end;
  finally
    Ini.Free;
  end;

  vstDevices.RootNodeCount := Length(FDevices);
  vstDevices.TreeOptions.PaintOptions := vstDevices.TreeOptions.PaintOptions - [toShowBackground];
  vstLibraries.TreeOptions.PaintOptions := vstLibraries.TreeOptions.PaintOptions - [toShowBackground];
  RecreateDevicesColumns;

  if chkAutoLoadDevicesInfo.Checked then
    GetInfoFromNewDevices(0);

  Modified := False;
end;


procedure TfrmLibSelMain.SaveProjectFile(AFileName: string);
var
  i, j: Integer;
  Content: TStringList;
  Sections: TDevSectionArr;
  CategoryPath: string;
begin
  if ExtractFileExt(AFileName) = '' then
  begin
    AFileName := AFileName + CProjectExt;
    ProjectFileName := AFileName;
  end;

  Content := TStringList.Create;
  try
    Content.Add('[Libraries]');
    for i := 0 to FLibraries.Count - 1 do
      Content.Add(FLibraries.Strings[i] + '=' + FLibraryAliases.Values[FLibraries.Strings[i]]);

    Content.Add('');
    Content.Add('[LibraryTypes]');

    for i := 0 to FLibraries.Count - 1 do
      Content.Add(FLibraries.Strings[i] + '=' + FLibraryTypes.Values[FLibraries.Strings[i]]);

    Content.Add('');
    Content.Add('[LibraryPackageNames]');

    for i := 0 to FLibraries.Count - 1 do
      Content.Add(FLibraries.Strings[i] + '=' + FLibraryPackageNames.Values[FLibraries.Strings[i]]);

    Content.Add('');

    DevicesAsSections(Sections);
    try
      Content.Add('[CategoryPaths]');  //e.g. paths to .PIC files, which include category names
      for i := 0 to Length(Sections) - 1 do
      begin                                   //Assume all devices can be found under the same base path. Otherwise, use different projects.
        CategoryPath := Copy(Sections[i].FileName, Length(lbeSourcesBaseDir.Text) + 1, MaxInt);  //discard base path
        CategoryPath := ExtractFilePath(CategoryPath); //discard .PIC file
        Content.Add(Sections[i].Name + '=' + CategoryPath);
      end;

      Content.Add('');

      for i := 0 to Length(Sections) - 1 do
      begin
        Content.Add('[' + CCategoryPrefix + Sections[i].Name + ']');

        for j := 0 to Sections[i].Devices.Count - 1 do
          Content.Add(Sections[i].Devices.Strings[j]);

        Content.Add('');
      end;
    finally
      for i := 0 to Length(Sections) - 1 do
        Sections[i].Devices.Free;

      SetLength(Sections, 0);
    end;

    Content.SaveToFile(AFileName);
  finally
    Content.Free;
  end;

  FProjectInitDir := ExtractFileDir(AFileName);
  Modified := False;
end;


function TfrmLibSelMain.SaveNewFileWithDialogs: Boolean;
var
  SaveDialog: TSaveDialog;
begin
  Result := True;
  SaveDialog := TSaveDialog.Create(nil);
  try
    SaveDialog.Filter := CProjectFileFilter;
    SaveDialog.InitialDir := FProjectInitDir;
    if not SaveDialog.Execute then
    begin
      Result := False;
      Exit;
    end;

    while FileExists(SaveDialog.FileName) do
    begin
      if //(SaveDialog.FileName <> FProjectFileName) and
         (MessageDlg('File already exists. Do you want to overwrite it?', mtConfirmation, [mbYes, mbNo], 0) = IDNO) then
      begin
        if SaveDialog.Execute then
          Continue
        else
        begin
          Result := False;
          Exit;
        end;
      end
      else
        Break;
    end;

    SaveProjectFile(SaveDialog.FileName); //yes, overwrite or write a new file
    ProjectFileName := SaveDialog.FileName;
  finally
    SaveDialog.Free;
  end;
end;


procedure TfrmLibSelMain.NewFileWithDialogs;
begin
  if FModified then
  begin
    if MessageDlg('Do you want to save the current project?', mtConfirmation, [mbYes, mbNo], 0) = IDYES then
      if FileExists(FProjectFileName) then
        SaveProjectFile(FProjectFileName)
      else
        SaveNewFileWithDialogs;
  end;

  FProjectFileName := '';
  NewFile;
end;


procedure TfrmLibSelMain.MenuItemNewFileClick(Sender: TObject);
begin
  NewFileWithDialogs;
end;


procedure TfrmLibSelMain.MenuItemOpenFileClick(Sender: TObject);
var
  OpenDialog: TOpenDialog;
begin
  if FModified then
    if MessageDlg('Do you want to save the current project?', mtConfirmation, [mbYes, mbNo], 0) = IDYES then
    begin
      if FileExists(FProjectFileName) then
        SaveProjectFile(FProjectFileName)
      else
        SaveNewFileWithDialogs;
    end;

  OpenDialog := TOpenDialog.Create(nil);
  try
    OpenDialog.Filter := CProjectFileFilter;
    OpenDialog.InitialDir := FProjectInitDir;
    if not OpenDialog.Execute then
      Exit;

    FProjectInitDir := ExtractFileDir(OpenDialog.FileName);
    OpenProjectFile(OpenDialog.FileName);
    ProjectFileName := OpenDialog.FileName;
  finally
    OpenDialog.Free;
  end;
end;


procedure TfrmLibSelMain.MenuItemSaveClick(Sender: TObject);
begin
  if FModified then
  begin
    if FileExists(FProjectFileName) then
      SaveProjectFile(FProjectFileName)
    else
      SaveNewFileWithDialogs;
  end;
end;


procedure TfrmLibSelMain.MenuItemSaveAsClick(Sender: TObject);
begin
  SaveNewFileWithDialogs;
end;


procedure TfrmLibSelMain.MenuItemExitClick(Sender: TObject);
begin
  Close;
end;


procedure TfrmLibSelMain.MenuItemPluginInfoGetPluginLastErrorClick(
  Sender: TObject);
var
  Err: string;
begin
  Err := FInPlugin^.GetPluginLastError;
  MessageDlg(Err, mtInformation, [mbOK], 0);
end;


procedure TfrmLibSelMain.MenuItemPluginInfoLogToClipboardClick(Sender: TObject);
begin
  Clipboard.AsText := FInPlugin^.GetLogContent(0);
end;


procedure TfrmLibSelMain.MenuItemRefreshDeviceInformationStartAtSelectedClick(
  Sender: TObject);
var
  Node: PVirtualNode;
begin
  Node := vstDevices.GetFirstSelected;
  if Node <> nil then
    GetInfoFromNewDevices(Node^.Index);
end;


procedure TfrmLibSelMain.MenuItemRefreshDeviceInformationEntireListClick(
  Sender: TObject);
begin
  GetInfoFromNewDevices(0);
end;


procedure TfrmLibSelMain.MenuItemPluginInfoGetPluginVersionClick(Sender: TObject);
var
  Version: Integer;
  PluginName: string;
begin
  Version := FInPlugin^.GetPluginVersion;
  PluginName := FInPlugin^.GetPluginName;
  MessageDlg(PluginName + ' version: ' + IntToStr(Version), mtInformation, [mbOK], 0);
end;


procedure TfrmLibSelMain.MenuItemPluginInfoGetArcBitSizeTypeClick(
  Sender: TObject);
const
  CArcBitSizeStr: array[TArcBitSizeType] of string = ('8-bit', '16-bit', '32-bit');
var
  Arch: TArcBitSizeType;
begin
  Arch := FInPlugin^.GetArcBitSizeType;
  MessageDlg('Current architecture: ' + CArcBitSizeStr[Arch], mtInformation, [mbOK], 0);
end;


procedure TfrmLibSelMain.DeleteDeviceFromList(AIndex: Integer);
var
  i: Integer;
begin
  if (AIndex < 0) or (AIndex > Length(FDevices) - 1) then
    Exit;

  for i := AIndex to Length(FDevices) - 2 do
    FDevices[i] := FDevices[i + 1];

  SetLength(FDevices, Length(FDevices) - 1);
end;


procedure TfrmLibSelMain.RemoveSelectedDevices;
var
  Node: PVirtualNode;
begin
  if vstDevices.RootNodeCount = 0 then
    Exit;

  Node := vstDevices.GetFirstSelected;

  if Node = nil then
  begin
    MessageDlg('Please select devices to be removed from list.', mtInformation, [mbOK], 0);
    Exit;
  end;

  if MessageDlg('Are you sure you want to remove the selected devices from list?', mtConfirmation, [mbYes, mbNo], 0) = IDNO then
    Exit;

  vstDevices.BeginUpdate;
  try
    Node := vstDevices.GetLast;
    repeat
      if vstDevices.Selected[Node] then
        DeleteDeviceFromList(Node^.Index);

      Node := Node^.PrevSibling;
    until Node = nil;

    vstDevices.RootNodeCount := Length(FDevices);
  finally
    vstDevices.EndUpdate;
  end;

  vstDevices.ClearSelection;
  vstDevices.Repaint;

  if vstDevices.RootNodeCount = 0 then
    vstDevices.TreeOptions.PaintOptions := vstDevices.TreeOptions.PaintOptions + [toShowBackground];

  Modified := True;
end;


procedure TfrmLibSelMain.MenuItemRemoveSelectedDevicesClick(Sender: TObject);
begin
  RemoveSelectedDevices;
end;


procedure TfrmLibSelMain.RemoveLibrary(AIndex: Integer);
var
  i, AliasIndex, TypeIndex, PackageNameIndex: Integer;
begin
  vstDevices.BeginUpdate;
  try
    AliasIndex := FLibraryAliases.IndexOfName(FLibraries.Strings[AIndex]);
    TypeIndex := FLibraryTypes.IndexOfName(FLibraries.Strings[AIndex]);  //should be the same as AliasIndex
    PackageNameIndex := FLibraryPackageNames.IndexOfName(FLibraries.Strings[AIndex]);  //should be the same as AliasIndex

    FLibraries.Delete(AIndex);
    for i := 0 to Length(FDevices) - 1 do
      Delete(FDevices[i].LibSel, AIndex + 1, 1);

    FLibraryAliases.Delete(AliasIndex);
    FLibraryTypes.Delete(TypeIndex);
    FLibraryPackageNames.Delete(PackageNameIndex);

    vstDevices.Header.Columns.Delete(AIndex + FFixedColCount);
  finally
    vstDevices.EndUpdate;
  end;
end;


procedure TfrmLibSelMain.RemoveSelectedLibraries;
var
  Node: PVirtualNode;
begin
  Node := vstLibraries.GetFirstSelected;

  if Node = nil then
    Exit;

  if MessageDlg('Are you sure you want to remove the selected libraries from list?', mtConfirmation, [mbYes, mbNo], 0) = IDNO then
    Exit;

  Node := vstLibraries.GetLast;

  repeat
    if vstLibraries.Selected[Node] then
      RemoveLibrary(Node^.Index);

    Node := Node^.PrevSibling;
  until Node = nil;

  vstLibraries.RootNodeCount := FLibraries.Count;
  vstLibraries.ClearSelection;
  Modified := True;
end;


procedure TfrmLibSelMain.MenuItemRemoveSelectedLibrariesClick(Sender: TObject);
begin
  RemoveSelectedLibraries;
end;


procedure TfrmLibSelMain.MenuItemSetDeviceCategoryClick(Sender: TObject);
var
  Node: PVirtualNode;
  NewCategory: string;
begin
  Node := vstDevices.GetFirstSelected;
  if Node = nil then
  begin
    MessageDlg('Please select at least one device from the list.', mtInformation, [mbOK], 0);
    Exit;
  end;

  NewCategory := FDevices[Node^.Index].Category;
  if SelectDeviceCategory(FDeviceCategories, FDevices[Node^.Index].FileName, NewCategory) then
  begin
    repeat
      if vstDevices.Selected[Node] then
        FDevices[Node^.Index].Category := NewCategory;

      Node := Node^.NextSibling;
    until Node = nil;

    vstDevices.Repaint;
  end;

  Modified := True;
end;


procedure TfrmLibSelMain.SetLibrariesAdditionalInfoFromMlkFiles(AMlkDir: string; AStartNode: PVirtualNode; ASearchAllLibraries: Boolean);
var
  Node: PVirtualNode;
  MlkFileName: string;
  ListOfLibraries, ListOfAliases, ListOfLibTypes, ListOfLibPackageNames: TStringList;
  LibIndex: Integer;
  CurrentLibName: string;
  ListOfMlkFiles: TStringList;
  i: Integer;
begin
  Node := AStartNode;
  if Node = nil then
    Exit;

  ListOfMlkFiles := TStringList.Create;
  try
    GetListOfFilesFromDir(ListOfMlkFiles, AMlkDir, '.mlk');

    prbMisc.Max := vstLibraries.RootNodeCount;
    prbMisc.Show;
    Enabled := False;  //this may not allow stopping
    try
      repeat
        if ASearchAllLibraries or vstDevices.Selected[Node] then
          for i := 0 to ListOfMlkFiles.Count - 1 do
          begin
            MlkFileName := AMlkDir + DirectorySeparator + ListOfMlkFiles.Strings[i];
            if FileExists(MlkFileName) then
            begin
              ListOfLibraries := TStringList.Create;
              ListOfAliases := TStringList.Create;
              ListOfLibTypes := TStringList.Create;
              ListOfLibPackageNames := TStringList.Create;
              try
                GetListOfLibrariesFromMlkFile(MlkFileName, ListOfLibraries, ListOfAliases, ListOfLibTypes, ListOfLibPackageNames);
                CurrentLibName := FLibraries[Node^.Index];
                LibIndex := ListOfLibraries.IndexOf(CurrentLibName);

                if LibIndex <> -1 then
                begin
                  FLibraryAliases.Values[CurrentLibName] := ListOfAliases.Strings[LibIndex]; //FLibraryAliases is not sorted, so it uses keys
                  FLibraryTypes.Values[CurrentLibName] := ListOfLibTypes.Strings[LibIndex];  //FLibraryTypes is not sorted, so it uses keys
                  FLibraryPackageNames.Values[CurrentLibName] := ListOfLibPackageNames.Strings[LibIndex];  //FLibraryPackageNames is not sorted, so it uses keys
                end;
              finally
                ListOfLibraries.Free;
                ListOfAliases.Free;
                ListOfLibTypes.Free;
                ListOfLibPackageNames.Free;
              end;
            end;
          end;

        prbMisc.Position := Node^.Index;
        Application.ProcessMessages;
        Node := Node^.NextSibling;
      until Node = nil;
    finally
      prbMisc.Hide;
      Enabled := True;
    end;
  finally
    ListOfMlkFiles.Free;
  end;
end;


procedure TfrmLibSelMain.SetLibraryUsageByMlkFiles(AMlkDir: string);
var
  Node: PVirtualNode;
  MlkFileName: string;
  ListOfLibraries: TStringList;
  LibIndex, i: Integer;
begin
  Node := vstDevices.GetFirstSelected;
  if Node = nil then
    Exit;

  repeat
    if vstDevices.Selected[Node] then
    begin
      MlkFileName := AMlkDir + DirectorySeparator + ReplacePICPrefix(FDevices[Node^.Index].Name) + '.mlk';
      if FileExists(MlkFileName) then
      begin
        ListOfLibraries := TStringList.Create;
        try
          GetListOfLibrariesFromMlkFile(MlkFileName, ListOfLibraries);

          for i := 0 to ListOfLibraries.Count - 1 do
          begin
            LibIndex := FLibraries.IndexOf(ListOfLibraries.Strings[i]);
            if LibIndex <> -1 then
              FDevices[Node^.Index].LibSel[LibIndex + 1] := CLibSet;
          end;
        finally
          ListOfLibraries.Free;
        end;
      end;
    end;

    Node := Node^.NextSibling;
  until Node = nil;
end;


procedure TfrmLibSelMain.MenuItemSetLibraryUsageByMlkFilesClick(Sender: TObject);
var
  SelDirDlg: TSelectDirectoryDialog;
  Node: PVirtualNode;
begin
  Node := vstDevices.GetFirstSelected;

  if Node = nil then
  begin
    MessageDlg('Please select at least one device from the list.', mtInformation, [mbOK], 0);
    Exit;
  end;

  SelDirDlg := TSelectDirectoryDialog.Create(nil);
  try
    SelDirDlg.InitialDir := FMlkInitDir;
    SelDirDlg.Title := 'Browse for .mlk files (Defs directory)...';
    if not SelDirDlg.Execute then
      Exit;

    FMlkInitDir := SelDirDlg.FileName;
    SetLibraryUsageByMlkFiles(SelDirDlg.FileName);
  finally
    SelDirDlg.Free;
  end;

  Modified := True;
end;


procedure TfrmLibSelMain.SearchForDeviceLabeledEditChange(Sender: TObject);
var
  LabeledEdit: TLabeledEdit;
begin
  tmrSearchForDevice.Enabled := True;
  LabeledEdit := Sender as TLabeledEdit;

  if LabeledEdit.Text = '' then
    LabeledEdit.Color := clDefault
  else
    LabeledEdit.Color := clYellow;
end;


procedure TfrmLibSelMain.lbeSearchForDeviceChange(Sender: TObject);
begin
  SearchForDeviceLabeledEditChange(Sender);
end;


procedure TfrmLibSelMain.lbeSearchForCategoryChange(Sender: TObject);
begin
  SearchForDeviceLabeledEditChange(Sender);
end;


procedure TfrmLibSelMain.lbeSearchForInstructionsetChange(Sender: TObject);
begin
  SearchForDeviceLabeledEditChange(Sender);
end;


procedure TfrmLibSelMain.lbeSearchForMemoryInfoChange(Sender: TObject);
begin
  SearchForDeviceLabeledEditChange(Sender);
end;


procedure TfrmLibSelMain.tmrSearchForDeviceTimer(Sender: TObject);
begin
  tmrSearchForDevice.Enabled := False;
  SearchForDevice;
end;


procedure TfrmLibSelMain.tmrSearchForLibraryTimer(Sender: TObject);
begin
  tmrSearchForLibrary.Enabled := False;
  SearchForLibrary;
end;


procedure TfrmLibSelMain.tmrStartupTimer(Sender: TObject);
var
  ListOfModInPlugins: TStringList;
  PluginFileName: string;
  i, j: Integer;
  TempMenuItem: TMenuItem;
begin
  tmrStartup.Enabled := False;

  LoadSettingFromIni;

  ListOfModInPlugins := TStringList.Create;
  try
    PluginFileName := ResolvePathWithReplacements(lbePICModuleInPlugin.Text);

    if not FileExists(PluginFileName) then
    begin
      MessageDlg('Input plugin not found. Please set its path.', mtError, [mbOK], 0);
      Exit;
    end;

    ListOfModInPlugins.Add(PluginFileName);
    LoadInPlugins(ListOfModInPlugins);

    FInPlugin := GetInPluginByIndex(0);

    if not FInPlugin^.Info.Initialized then
    begin
      MessageDlg('Input (module) plugin is not initialized. ' + FInPlugin^.Info.LoadingError, mtError, [mbOK], 0);
      Exit;
    end;
  finally
    ListOfModInPlugins.Free;
  end;

  for i := 0 to pmDevices.Items.Count - 1 do
  begin
    TempMenuItem := TMenuItem.Create(mmMain);
    TempMenuItem.Caption := pmDevices.Items[i].Caption;
    TempMenuItem.OnClick := pmDevices.Items[i].OnClick;
    mmMain.Items[1].Add(TempMenuItem);

    if pmDevices.Items[i].Count > 0 then
      for j := 0 to pmDevices.Items[i].Count - 1 do
      begin
        TempMenuItem := TMenuItem.Create(mmMain);
        TempMenuItem.Caption := pmDevices.Items[i].Items[j].Caption;
        TempMenuItem.OnClick := pmDevices.Items[i].Items[j].OnClick;
        mmMain.Items[1].Items[mmMain.Items[1].Count - 1].Add(TempMenuItem);
      end;
  end;

  for i := 0 to pmLibraries.Items.Count - 1 do
  begin
    TempMenuItem := TMenuItem.Create(mmMain);
    TempMenuItem.Caption := pmLibraries.Items[i].Caption;
    TempMenuItem.OnClick := pmLibraries.Items[i].OnClick;
    mmMain.Items[2].Add(TempMenuItem);
  end;
end;


function TfrmLibSelMain.ResolvePathWithReplacements(APath: string): string;
begin
  Result := StringReplace(APath, CAppDirReplacement, ExtractFileDir(ParamStr(0)), [rfReplaceAll]);
end;


function TfrmLibSelMain.GetSettingsFileName: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + 'LibSel.ini';
end;


function TfrmLibSelMain.GetDeviceCategoriesFileName: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + 'LibSelDevCat.ini';
end;


function TfrmLibSelMain.GetFileFilter: string;
var
  i: Integer;
begin
  Result := '';
  for i := 0 to High(CLibFilterExtensions) do
  begin
    Result := Result + CLibFilterExtensions[i] + ' files (*' + CLibFilterExtensions[i] + ')|*' + CLibFilterExtensions[i];
    if i < High(CLibFilterExtensions) then
      Result := Result + '|';
  end;
end;


procedure TfrmLibSelMain.vstLibrariesGetText(Sender: TBaseVirtualTree;
  Node: PVirtualNode; Column: TColumnIndex; TextType: TVSTTextType;
  var CellText: String);
var
  CurrentLibName: string;
begin
  try
    case Column of
      0:
        CellText := FLibraries.Strings[Node^.Index];

      1:
      begin
        CurrentLibName := FLibraries[Node^.Index];  //this can be cached in before paint
        CellText := FLibraryAliases.Values[CurrentLibName];
      end;

      2:
      begin
        CurrentLibName := FLibraries[Node^.Index];  //this can be cached in before paint
        CellText := FLibraryTypes.Values[CurrentLibName];
      end;

      3:
      begin
        CurrentLibName := FLibraries[Node^.Index];  //this can be cached in before paint
        CellText := FLibraryPackageNames.Values[CurrentLibName];
      end;
    end;

  except
    CellText := 'bug';
  end;
end;


procedure TfrmLibSelMain.vstLibrariesKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_DELETE then
    RemoveSelectedLibraries;
end;


procedure TfrmLibSelMain.vstDevicesGetImageIndex(Sender: TBaseVirtualTree;
  Node: PVirtualNode; Kind: TVTImageKind; Column: TColumnIndex;
  var Ghosted: Boolean; var ImageIndex: Integer);
begin
  if Column < FFixedColCount then
    Exit;

  try
    case FDevices[Node^.Index].LibSel[Column - FFixedColCount + 1] of
      CNoLibStr:
        ImageIndex := 0;

      CLibSet:
        ImageIndex := 1;

      else
        ImageIndex := -1;
    end;
  except
  end;
end;


procedure TfrmLibSelMain.vstDevicesGetText(Sender: TBaseVirtualTree;
  Node: PVirtualNode; Column: TColumnIndex; TextType: TVSTTextType;
  var CellText: String);
begin
  try
    case Column of
      0: CellText := FDevices[Node^.Index].Name;
      1: CellText := FDevices[Node^.Index].Category;
      2: CellText := FDevices[Node^.Index].ISA;
      3: CellText := FDevices[Node^.Index].MemInfo;
      else
        CellText := ''; //FDevices[Node^.Index].LibSel[Column - FFixedColCount + 1];
    end;
  except
    CellText := 'bug';
  end;
end;


procedure TfrmLibSelMain.vstDevicesKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_DELETE then
    RemoveSelectedDevices;
end;


function IndexOfWithStart(AList: TStringList; ASearchString: string; AStartIndex: Integer): Integer;
var
  i: Integer;
  UpperCaseSearchString: string;
begin
  Result := -1;
  UpperCaseSearchString := UpperCase(ASearchString);
  for i := AStartIndex to AList.Count - 1 do
    if UpperCase(AList.Strings[i]) = UpperCaseSearchString then
    begin
      Result := i;
      Exit;
    end;
end;


procedure TfrmLibSelMain.AddNewColumns(AInitialLibraries: TStringList);
type
  TInsertPos = record
    Index, Count: Integer;
  end;
  TInsertPosArr = array of TInsertPos;

var
  i, j: Integer;
  s: string;
  DestList: TStringList;
  FoundBlank: Boolean;
  InsertPositions: TInsertPosArr;
begin
  DestList := TStringList.Create;
  try
    DestList.AddStrings(FLibraries);

    //create a list of blanks where the new libraries should be added
    for i := 0 to FLibraries.Count - 1 do
      if IndexOfWithStart(AInitialLibraries, FLibraries.Strings[i], 0) = -1 then
        DestList.Strings[i] := '';  // a list wth empty spaces where the new names should be

    //create an array of positions and lengths, where the string should insert new characters
    FoundBlank := False;
    SetLength(InsertPositions, 0);
    for i := 0 to DestList.Count - 1 do
      if DestList.Strings[i] = '' then
      begin
        if not FoundBlank then
        begin
          FoundBlank := True;
          SetLength(InsertPositions, Length(InsertPositions) + 1);
          InsertPositions[Length(InsertPositions) - 1].Index := i;
        end;

        Inc(InsertPositions[Length(InsertPositions) - 1].Count);
      end
      else  //found a lib name again
        FoundBlank := False; //reset couting for a new index

    //do the inserting
    for i := 0 to Length(InsertPositions) - 1 do
    begin
      SetLength(s, InsertPositions[i].Count);
      FillChar(s[1], Length(s), CNoLibStr);

      for j := 0 to Length(FDevices) - 1 do
        Insert(s, FDevices[j].LibSel, InsertPositions[i].Index + 1);
    end;
  finally
    DestList.Free;
  end;
end;


procedure TfrmLibSelMain.btnBrowseForPluginClick(Sender: TObject);
var
  OpenDialog: TOpenDialog;
begin
  OpenDialog := TOpenDialog.Create(nil);
  try
    OpenDialog.Filter := 'DLL Files (*.dll)|*.dll|SO Files (*.so)|*.so|All Files (*.*)|*.*';
    if not OpenDialog.Execute then
      Exit;

    lbePICModuleInPlugin.Text := OpenDialog.FileName;

  finally
    OpenDialog.Free;
  end;
end;


procedure TfrmLibSelMain.btnBrowseSourcesBaseDirClick(Sender: TObject);
var
  SelDirDlg: TSelectDirectoryDialog;
begin
  SelDirDlg := TSelectDirectoryDialog.Create(nil);
  try
    SelDirDlg.Title := 'Set a common directory to source files...';
    SelDirDlg.InitialDir := lbeSourcesBaseDir.Text;
    if not SelDirDlg.Execute then
      Exit;

    lbeSourcesBaseDir.Text := SelDirDlg.FileName;
  finally
    SelDirDlg.Free;
  end;
end;


procedure TfrmLibSelMain.btnPluginInfoClick(Sender: TObject);
begin
  pmPluginInfo.PopUp(Left + btnPluginInfo.Left, Top + btnPluginInfo.Top);
end;


procedure TfrmLibSelMain.chkDisplayLibraryAliasesAndTypesChange(Sender: TObject);
begin
  if chkDisplayLibraryAliasesAndTypes.Checked then
  begin
    vstLibraries.Header.Columns.Items[1].Options := vstLibraries.Header.Columns.Items[1].Options + [coVisible];
    vstLibraries.Header.Columns.Items[2].Options := vstLibraries.Header.Columns.Items[2].Options + [coVisible];
  end
  else
  begin
    vstLibraries.Header.Columns.Items[1].Options := vstLibraries.Header.Columns.Items[1].Options - [coVisible];
    vstLibraries.Header.Columns.Items[2].Options := vstLibraries.Header.Columns.Items[2].Options - [coVisible];
  end;
end;


procedure TfrmLibSelMain.FormClose(Sender: TObject;
  var CloseAction: TCloseAction);
begin
  if FModified then
    if MessageDlg('Do you want to save the current project?', mtConfirmation, [mbYes, mbNo], 0) = IDYES then
    begin
      if FileExists(FProjectFileName) then
        SaveProjectFile(FProjectFileName)
      else
        SaveNewFileWithDialogs;
    end;
end;


function TfrmLibSelMain.GetDeviceIndex(ADeviceName: string): Integer;
var
  i: Integer;
  UpperCaseDevName: string;
begin
  Result := -1;
  UpperCaseDevName := UpperCase(ADeviceName);

  for i := 0 to Length(FDevices) - 1 do
    if UpperCase(FDevices[i].Name) = UpperCaseDevName then
    begin
      Result := i;
      Exit;
    end;
end;


procedure TfrmLibSelMain.GetInfoFromNewDevices(AInitialDeviceIndex: Integer);
var
  i: Integer;
begin
  if FInPlugin^.Info.Initialized then
  begin
    prbMisc.Max := Length(FDevices) - AInitialDeviceIndex;
    prbMisc.Show;
    Enabled := False;
    try
      for i := AInitialDeviceIndex to Length(FDevices) - 1 do
        if FDevices[i].ISA = '' then
        begin
          try
            FInPlugin^.LoadInputFile(FDevices[i].FileName);
            try
              FDevices[i].ISA := StringReplace(FInPlugin^.GetInstructionSet, LineEnding, '  ', [rfReplaceAll]);
              FDevices[i].MemInfo := StringReplace(FInPlugin^.GetMemoryInfo, LineEnding, '  ', [rfReplaceAll]);
            finally
              FInPlugin^.UnloadInputFile;
            end;
          except
            on E: Exception do
              FDevices[i].MemInfo := E.Message + '   ' + FDevices[i].MemInfo;
          end;

          prbMisc.Position := i - AInitialDeviceIndex;

          if i and $F = $F then
          begin
            vstDevices.Repaint;
            Application.ProcessMessages;
          end;
        end;
    finally
      vstDevices.Repaint;
      prbMisc.Hide;
      Enabled := True;
    end;
  end;
end;


procedure TfrmLibSelMain.AddDevicesToList(AListOfFiles: TStrings; ADevCategory: string);
var
  i, n: Integer;
  DevName: string;
  InitialDevicesLength: Integer;
begin
  InitialDevicesLength := Length(FDevices);
  for i := 0 to AListOfFiles.Count - 1 do
  begin
    DevName := RemoveExtensionFromDeviceName(ExtractFileName(AListOfFiles.Strings[i]), CPICExt);

    if GetDeviceIndex(DevName) = -1 then
    begin
      n := Length(FDevices);
      SetLength(FDevices, n + 1);
      FDevices[n].Name := DevName;
      FDevices[n].Category := ADevCategory;
      FDevices[n].ISA := '';
      FDevices[n].FileName := AListOfFiles.Strings[i];

      if FLibraries.Count > 0 then
      begin
        SetLength(FDevices[n].LibSel, FLibraries.Count);
        FillChar(FDevices[n].LibSel[1], FLibraries.Count, CNoLibStr);
      end;
    end;
  end;

  vstDevices.TreeOptions.PaintOptions := vstDevices.TreeOptions.PaintOptions - [toShowBackground];
  vstDevices.RootNodeCount := Length(FDevices);
  vstDevices.Repaint;

  if chkAutoLoadDevicesInfo.Checked then
    GetInfoFromNewDevices(InitialDevicesLength);
end;


procedure TfrmLibSelMain.GetListOfFilesFromDir(AList: TStringList; ADir, AExtension: string);
var
  SearchRec: TSearchRec;
  Res: Integer;
begin
  Res := FindFirst(ADir + '\*' + AExtension, faArchive + faReadOnly, SearchRec);

  while Res = 0 do
  begin
    if (SearchRec.Name <> '.') and (SearchRec.Name <> '..') then
      AList.Add(SearchRec.Name);

    Res := FindNext(SearchRec);
  end;
end;


procedure TfrmLibSelMain.RemoveExtensionFromFileNames(AList: TStringList; AExt: string);
var
  i, PosExt: Integer;
begin
  for i := 0 to AList.Count - 1 do
  begin
    PosExt := Pos(AExt, AList.Strings[i]); //better ask than assume
    if PosExt > 0 then
      AList.Strings[i] := Copy(AList.Strings[i], 1, PosExt - 1);  //if there is something else after extension, it won't be seen
  end;
end;


procedure TfrmLibSelMain.RemovePICExtensionFromDevices(AList: TStringList);
begin
  RemoveExtensionFromFileNames(AList, CPICExt);
end;


procedure TfrmLibSelMain.GetListOfPICDevicesFromDir(AList: TStringList; ADir: string);
const
  CPICExt = '.PIC';
begin
  AList.Clear;
  GetListOfFilesFromDir(AList, ADir, CPICExt);
  RemovePICExtensionFromDevices(AList);
end;

end.


