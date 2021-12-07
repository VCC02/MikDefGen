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

unit LibSelMatrixMainForm;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  VirtualTrees, LibMatrix;

type

  { TfrmLibSelMatrixMain }

  TfrmLibSelMatrixMain = class(TForm)
    btnOpenLibMatrix: TButton;
    btnSaveLibMatrix: TButton;
    btnAddTable: TButton;
    btnUpdateTable: TButton;
    btnRemoveTable: TButton;
    btnBrowseMdgLib: TButton;
    cmbLanguage: TComboBox;
    cmbArchitectureBitSize: TComboBox;
    grpTable: TGroupBox;
    lblArchitectureBitSize: TLabel;
    lblLanguage: TLabel;
    lbeMdglibFile: TLabeledEdit;
    vstLibMatrix: TVirtualStringTree;
    procedure btnAddTableClick(Sender: TObject);
    procedure btnBrowseMdgLibClick(Sender: TObject);
    procedure btnOpenLibMatrixClick(Sender: TObject);
    procedure btnRemoveTableClick(Sender: TObject);
    procedure btnSaveLibMatrixClick(Sender: TObject);
    procedure btnUpdateTableClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure vstLibMatrixGetText(Sender: TBaseVirtualTree; Node: PVirtualNode;
      Column: TColumnIndex; TextType: TVSTTextType; var CellText: String);
    procedure vstLibMatrixKeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure vstLibMatrixMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
  private
    FLibMatrix: TLibMatrixArr;

    function GetTableIndexByName(AName: string): Integer;
    procedure LoadLibMatrix;
    procedure SaveLibMatrix;
    procedure UpdateControls;
  public

  end;

var
  frmLibSelMatrixMain: TfrmLibSelMatrixMain;

implementation

{$R *.frm}


uses
  PluginUtils;

const
  CProjectExt = '.mdglib';
  CProjectFileFilter = 'MikDefGen LibSel files (*' + CProjectExt + ')|*' + CProjectExt + '|All Files (*.*)|*.*';


{ TfrmLibSelMatrixMain }

function TfrmLibSelMatrixMain.GetTableIndexByName(AName: string): Integer;
var
  i: Integer;
  UpperCaseName: string;
begin
  Result := -1;

  UpperCaseName := UpperCase(AName);
  for i := 0 to Length(FLibMatrix) - 1 do
    if UpperCase(FLibMatrix[i].FileName) = UpperCaseName then
    begin
      Result := i;
      Exit;
    end;
end;


procedure TfrmLibSelMatrixMain.LoadLibMatrix;
var
  OpenDialog: TOpenDialog;
begin
  OpenDialog := TOpenDialog.Create(nil);
  try
    OpenDialog.Filter := 'Ini files (*.ini)|*.ini|All files (*.*)|*.*';
    if not OpenDialog.Execute then
      Exit;

    LoadLibMatrixFromFile(OpenDialog.FileName, FLibMatrix);
    vstLibMatrix.RootNodeCount := Length(FLibMatrix);
    vstLibMatrix.Repaint;
  finally
    OpenDialog.Free;
  end;
end;


procedure TfrmLibSelMatrixMain.SaveLibMatrix;
var
  SaveDialog: TSaveDialog;
begin
  SaveDialog := TSaveDialog.Create(nil);
  try
    SaveDialog.Filter := 'Ini files (*.ini)|*.ini|All files (*.*)|*.*';
    if not SaveDialog.Execute then
      Exit;

    SaveLibMatrixToFile(SaveDialog.FileName, FLibMatrix);
  finally
    SaveDialog.Free;
  end;
end;


procedure TfrmLibSelMatrixMain.UpdateControls;
var
  Node: PVirtualNode;
begin
  Node := vstLibMatrix.GetFirstSelected;
  if Node = nil then
    Exit;

  lbeMdglibFile.Text := FLibMatrix[Node^.Index].FileName;
  cmbLanguage.ItemIndex := Ord(FLibMatrix[Node^.Index].Language);
  cmbArchitectureBitSize.ItemIndex := Ord(FLibMatrix[Node^.Index].ArchitectureBitSize);
end;


procedure TfrmLibSelMatrixMain.btnBrowseMdgLibClick(Sender: TObject);
var
  OpenDialog: TOpenDialog;
begin
  OpenDialog := TOpenDialog.Create(nil);
  try
    OpenDialog.Filter := CProjectFileFilter;
    if not OpenDialog.Execute then
      Exit;

    lbeMdglibFile.Text := ExtractFileName(OpenDialog.FileName);
  finally
    OpenDialog.Free;
  end;
end;


procedure TfrmLibSelMatrixMain.btnOpenLibMatrixClick(Sender: TObject);
begin
  LoadLibMatrix;
end;


procedure TfrmLibSelMatrixMain.btnSaveLibMatrixClick(Sender: TObject);
begin
  SaveLibMatrix;
end;


procedure TfrmLibSelMatrixMain.btnAddTableClick(Sender: TObject);
begin
  if GetTableIndexByName(lbeMdglibFile.Text) > -1 then
  begin
    MessageDlg('The current filename is already in the list.', mtInformation, [mbOK], 0);
    Exit;
  end;

  SetLength(FLibMatrix, Length(FLibMatrix) + 1);
  FLibMatrix[Length(FLibMatrix) - 1].FileName := lbeMdglibFile.Text;
  FLibMatrix[Length(FLibMatrix) - 1].Language := TOutputLanguage(cmbLanguage.ItemIndex);
  FLibMatrix[Length(FLibMatrix) - 1].ArchitectureBitSize := TArcBitSizeType(cmbArchitectureBitSize.ItemIndex);

  vstLibMatrix.RootNodeCount := Length(FLibMatrix);
  vstLibMatrix.Repaint;
end;


procedure TfrmLibSelMatrixMain.btnUpdateTableClick(Sender: TObject);
var
  Node: PVirtualNode;
  FileIndex: Integer;
begin
  Node := vstLibMatrix.GetFirstSelected;
  if Node = nil then
  begin
    MessageDlg('Please select an item to be updated.', mtInformation, [mbOK], 0);
    Exit;
  end;

  FileIndex := GetTableIndexByName(lbeMdglibFile.Text);
  if (FileIndex > -1) and (FileIndex <> Integer(Node^.Index)) then
  begin
    MessageDlg('The current filename is already in the list.', mtInformation, [mbOK], 0);
    Exit;
  end;

  FLibMatrix[Node^.Index].FileName := lbeMdglibFile.Text;
  FLibMatrix[Node^.Index].Language := TOutputLanguage(cmbLanguage.ItemIndex);
  FLibMatrix[Node^.Index].ArchitectureBitSize := TArcBitSizeType(cmbArchitectureBitSize.ItemIndex);
  vstLibMatrix.Repaint;
end;


procedure TfrmLibSelMatrixMain.btnRemoveTableClick(Sender: TObject);
var
  Node: PVirtualNode;
  i: Integer;
begin
  if vstLibMatrix.RootNodeCount = 0 then
    Exit;

  Node := vstLibMatrix.GetFirstSelected;
  if Node = nil then
  begin
    MessageDlg('Please select an item to be removed.', mtInformation, [mbOK], 0);
    Exit;
  end;

  if MessageDlg('Are you sure you want to remove the selected item?.', mtConfirmation, [mbYes, mbNo], 0) = mrNo then
    Exit;

  for i := Node^.Index to Length(FLibMatrix) - 2 do
    FLibMatrix[i] := FLibMatrix[i + 1];

  SetLength(FLibMatrix, Length(FLibMatrix) - 1);
  vstLibMatrix.RootNodeCount := Length(FLibMatrix);
  vstLibMatrix.Repaint;
end;


procedure TfrmLibSelMatrixMain.FormCreate(Sender: TObject);
begin
  SetLength(FLibMatrix, 0);
end;


procedure TfrmLibSelMatrixMain.FormDestroy(Sender: TObject);
begin
  SetLength(FLibMatrix, 0);
end;


procedure TfrmLibSelMatrixMain.vstLibMatrixGetText(Sender: TBaseVirtualTree;
  Node: PVirtualNode; Column: TColumnIndex; TextType: TVSTTextType;
  var CellText: String);
begin
  try
    case Column of
      0:
        CellText := FLibMatrix[Node^.Index].FileName;

      1:
        CellText := cmbLanguage.Items.Strings[Ord(FLibMatrix[Node^.Index].Language)];

      2:
        CellText := cmbArchitectureBitSize.Items.Strings[Ord(FLibMatrix[Node^.Index].ArchitectureBitSize)];
    end;
  except
    CellText := 'bug';
  end;
end;


procedure TfrmLibSelMatrixMain.vstLibMatrixKeyUp(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  UpdateControls;
end;


procedure TfrmLibSelMatrixMain.vstLibMatrixMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  UpdateControls;
end;


end.

