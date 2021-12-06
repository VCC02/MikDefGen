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

unit LibSelCatSelForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Menus,
  ExtCtrls, VirtualTrees;

type

  { TfrmLibSelCatSel }

  TfrmLibSelCatSel = class(TForm)
    btnOK: TButton;
    btnCancel: TButton;
    lblCurrentPathInfo: TLabel;
    lbeSearchForCategory: TLabeledEdit;
    lblInfo: TLabel;
    MenuItemDeleteCategory: TMenuItem;
    MenuItemGenericCategory: TMenuItem;
    MenuItemAddCategory: TMenuItem;
    pmCategories: TPopupMenu;
    tmrStartup: TTimer;
    tmrDoubleClick: TTimer;
    vstDeviceCategories: TVirtualStringTree;
    procedure btnCancelClick(Sender: TObject);
    procedure btnOKClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure lbeSearchForCategoryChange(Sender: TObject);
    procedure MenuItemAddCategoryClick(Sender: TObject);
    procedure MenuItemDeleteCategoryClick(Sender: TObject);
    procedure MenuItemGenericCategoryClick(Sender: TObject);
    procedure tmrDoubleClickTimer(Sender: TObject);
    procedure tmrStartupTimer(Sender: TObject);
    procedure vstDeviceCategoriesDblClick(Sender: TObject);
    procedure vstDeviceCategoriesGetText(Sender: TBaseVirtualTree;
      Node: PVirtualNode; Column: TColumnIndex; TextType: TVSTTextType;
      var CellText: String);
    procedure vstDeviceCategoriesKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure vstDeviceCategoriesMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
  private
    FShouldUpdateListOfCategories: Boolean;
    FNewCategories: string;
    FDeviceCategories: TStringList;

    procedure SelectNodeByIndex(AIndex: Cardinal);
    procedure DeleteSelectedCategory;
    procedure CreateMenuFromDirectories;
  public

  end;


function SelectDeviceCategory(AListOfCategories: TStringList; ADevicePath: string; var ADevCategory: string): Boolean;


implementation

{$R *.frm}


uses
  LCLType;


function SelectDeviceCategory(AListOfCategories: TStringList; ADevicePath: string; var ADevCategory: string): Boolean;
var
  frmLibSelCatSel: TfrmLibSelCatSel;
  SelIndex: Integer;
begin
  Result := False;
  Application.CreateForm(TfrmLibSelCatSel, frmLibSelCatSel);
  frmLibSelCatSel.FDeviceCategories.AddStrings(AListOfCategories);
  frmLibSelCatSel.FNewCategories := ADevicePath;
  frmLibSelCatSel.vstDeviceCategories.RootNodeCount := AListOfCategories.Count;

  SelIndex := AListOfCategories.IndexOf(ADevCategory);
  if SelIndex <> -1 then
  begin
    frmLibSelCatSel.SelectNodeByIndex(SelIndex);
    frmLibSelCatSel.tmrStartup.Enabled := True;
  end;

  frmLibSelCatSel.lblCurrentPathInfo.Caption := ExtractFileName(ADevCategory) + '...';

  frmLibSelCatSel.ShowModal;

  if frmLibSelCatSel.Tag = 1 then
  begin
    Result := True;
    SelIndex := frmLibSelCatSel.vstDeviceCategories.GetFirstSelected^.Index;
    ADevCategory := frmLibSelCatSel.FDeviceCategories.Strings[SelIndex];

    if frmLibSelCatSel.FShouldUpdateListOfCategories then
      AListOfCategories.Text := frmLibSelCatSel.FDeviceCategories.Text;

    frmLibSelCatSel.FDeviceCategories.Free;
  end;
end;

{ TfrmLibSelCatSel }


procedure TfrmLibSelCatSel.btnOKClick(Sender: TObject);
begin
  Tag := 1;
  Close;
end;


procedure TfrmLibSelCatSel.btnCancelClick(Sender: TObject);
begin
  Tag := 0;
  Close;
end;


procedure TfrmLibSelCatSel.FormClose(Sender: TObject;
  var CloseAction: TCloseAction);
begin
  CloseAction := caFree;

  if Tag = 0 then
    Exit;

  if FDeviceCategories.Count = 0 then
  begin
    pmCategories.PopUp(Left + 30, Top + btnOK.Top + 70);
    CloseAction := caNone;
    Exit;
  end;

  if vstDeviceCategories.GetFirstSelected = nil then
  begin
    MessageDlg('Please select a category.', mtInformation, [mbOK], 0);
    CloseAction := caNone;
  end;
end;


procedure TfrmLibSelCatSel.FormCreate(Sender: TObject);
begin
  FShouldUpdateListOfCategories := False;
  FDeviceCategories := TStringList.Create;
end;


procedure TfrmLibSelCatSel.lbeSearchForCategoryChange(Sender: TObject);
var
  Node: PVirtualNode;
  Visibility: Boolean;
  SearchText: string;
begin
  Node := vstDeviceCategories.GetFirst;
  if Node = nil then
    Exit;

  SearchText := UpperCase(lbeSearchForCategory.Text);
  repeat
    Visibility := (SearchText = '') or (Pos(SearchText, UpperCase(FDeviceCategories.Strings[Node^.Index])) > 0);
    vstDeviceCategories.IsVisible[Node] := Visibility;

    Node := Node^.NextSibling;
  until Node = nil;
end;


procedure TfrmLibSelCatSel.DeleteSelectedCategory;
var
  Node: PVirtualNode;
begin
  Node := vstDeviceCategories.GetFirstSelected;
  if Node = nil then
    Exit;

  if MessageDlg('Are you sure you want to delete the selected category?', mtConfirmation, [mbYes, mbNo], 0) = IDNO then
    Exit;

  FDeviceCategories.Delete(Node^.Index);
end;


procedure TfrmLibSelCatSel.CreateMenuFromDirectories;
var
  i: Integer;
  ListOfNewCategories: TStringList;
  TempMenuItem: TMenuItem;
begin
  MenuItemAddCategory.Clear;
  ListOfNewCategories := TStringList.Create;
  try
    lblInfo.Hint := FNewCategories + '\unu\doi';
    ListOfNewCategories.Text := StringReplace(FNewCategories, DirectorySeparator, LineEnding, [rfReplaceAll]);

    for i := 0 to ListOfNewCategories.Count - 1 do
    begin
      TempMenuItem := TMenuItem.Create(MenuItemAddCategory);
      TempMenuItem.Caption := ListOfNewCategories.Strings[i];
      TempMenuItem.OnClick := @MenuItemGenericCategoryClick;
      MenuItemAddCategory.Add(TempMenuItem);
    end;
  finally
    ListOfNewCategories.Free;
  end;
end;


procedure TfrmLibSelCatSel.MenuItemAddCategoryClick(Sender: TObject);
begin
  CreateMenuFromDirectories;
end;


procedure TfrmLibSelCatSel.MenuItemDeleteCategoryClick(Sender: TObject);
begin
  DeleteSelectedCategory;
end;


procedure TfrmLibSelCatSel.SelectNodeByIndex(AIndex: Cardinal);
var
  Node: PVirtualNode;
begin
  Node := vstDeviceCategories.GetLast;  //there is a special case where the last node is selected, so verify this first
  if Node = nil then
    Exit;

  if Node^.Index = AIndex then
  begin
    vstDeviceCategories.Selected[Node] := True;
    Exit;
  end;

  Node := vstDeviceCategories.GetFirst;
  repeat
    if Node^.Index = AIndex then
    begin
      vstDeviceCategories.Selected[Node] := True;
      vstDeviceCategories.ScrollIntoView(Node, True);
      Exit;
    end;

    Node := Node^.NextSibling;
  until Node = nil;
end;


procedure TfrmLibSelCatSel.MenuItemGenericCategoryClick(Sender: TObject);
var
  NewCategory: string;
  NewCategoryIndex: Integer;
begin
  NewCategory := (Sender as TMenuItem).Caption;
  NewCategory := StringReplace(NewCategory, '&', '', [rfReplaceAll]);

  NewCategoryIndex := FDeviceCategories.IndexOf(NewCategory);
  if NewCategoryIndex = -1 then
  begin
    FDeviceCategories.Add(NewCategory);
    FShouldUpdateListOfCategories := True;
    SelectNodeByIndex(FDeviceCategories.Count - 1);
  end
  else
    SelectNodeByIndex(NewCategoryIndex);

  vstDeviceCategories.RootNodeCount := FDeviceCategories.Count;
  vstDeviceCategories.Repaint;
end;


procedure TfrmLibSelCatSel.tmrDoubleClickTimer(Sender: TObject);
begin
  tmrDoubleClick.Enabled := False;
  Tag := 1;
  Close;
end;


procedure TfrmLibSelCatSel.tmrStartupTimer(Sender: TObject);
begin
  tmrStartup.Enabled := False;
  vstDeviceCategories.SetFocus;
end;


procedure TfrmLibSelCatSel.vstDeviceCategoriesDblClick(Sender: TObject);
begin
  tmrDoubleClick.Enabled := True;
end;


procedure TfrmLibSelCatSel.vstDeviceCategoriesGetText(Sender: TBaseVirtualTree;
  Node: PVirtualNode; Column: TColumnIndex; TextType: TVSTTextType;
  var CellText: String);
begin
  try
    CellText := FDeviceCategories.Strings[Node^.Index];
  except
    CellText := 'bug';
  end;
end;


procedure TfrmLibSelCatSel.vstDeviceCategoriesKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if Key = VK_DELETE then
    DeleteSelectedCategory;
end;


procedure TfrmLibSelCatSel.vstDeviceCategoriesMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbRight then
    CreateMenuFromDirectories;
end;

end.

