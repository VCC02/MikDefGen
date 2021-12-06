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

unit LibSelChkForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Menus, VirtualTrees;

type
  TLibrarySelection = record
    Name: string;
    CheckState: TCheckState;
  end;

  TLibrarySelectionArr = array of TLibrarySelection;
  PLibrarySelectionArr = ^TLibrarySelectionArr;

  { TfrmLibSelChk }

  TfrmLibSelChk = class(TForm)
    btnCancel: TButton;
    btnOK: TButton;
    lbeSearch: TLabeledEdit;
    lblInfo: TLabel;
    MenuItemInvertSelection: TMenuItem;
    N2: TMenuItem;
    MenuItemUnselectAll: TMenuItem;
    MenuItemSelectAll: TMenuItem;
    N1: TMenuItem;
    MenuItemUncheckSelected: TMenuItem;
    MenuItemCheckSelected: TMenuItem;
    pmLibraries: TPopupMenu;
    vstLibraries: TVirtualStringTree;
    procedure btnCancelClick(Sender: TObject);
    procedure btnOKClick(Sender: TObject);
    procedure lbeSearchChange(Sender: TObject);
    procedure MenuItemCheckSelectedClick(Sender: TObject);
    procedure MenuItemInvertSelectionClick(Sender: TObject);
    procedure MenuItemSelectAllClick(Sender: TObject);
    procedure MenuItemUncheckSelectedClick(Sender: TObject);
    procedure MenuItemUnselectAllClick(Sender: TObject);
    procedure vstLibrariesChecked(Sender: TBaseVirtualTree; Node: PVirtualNode);
    procedure vstLibrariesChecking(Sender: TBaseVirtualTree;
      Node: PVirtualNode; var NewState: TCheckState; var Allowed: Boolean);
    procedure vstLibrariesGetText(Sender: TBaseVirtualTree; Node: PVirtualNode;
      Column: TColumnIndex; TextType: TVSTTextType; var CellText: String);
    procedure vstLibrariesInitNode(Sender: TBaseVirtualTree; ParentNode,
      Node: PVirtualNode; var InitialStates: TVirtualNodeInitStates);
  private
    FSelection: PLibrarySelectionArr;
    procedure CheckNodes(ACheckState: TCheckState; ASelectedOnly: Boolean = True);
  public

  end;


function SelectLibraries(ASelection: TLibrarySelectionArr): Boolean;


implementation

{$R *.frm}


function SelectLibraries(ASelection: TLibrarySelectionArr): Boolean;
var
  frmLibSelChk: TfrmLibSelChk;
begin
  Application.CreateForm(TfrmLibSelChk, frmLibSelChk);
  frmLibSelChk.FSelection := @ASelection;
  frmLibSelChk.vstLibraries.RootNodeCount := Length(ASelection);
  frmLibSelChk.ShowModal;

  Result := frmLibSelChk.Tag = 1;
end;

{ TfrmLibSelChk }

procedure TfrmLibSelChk.btnOKClick(Sender: TObject);
begin
  Tag := 1;
  Close;
end;


procedure TfrmLibSelChk.btnCancelClick(Sender: TObject);
begin
  Tag := 0;
  Close;
end;


procedure TfrmLibSelChk.lbeSearchChange(Sender: TObject);
var
  Node: PVirtualNode;
  Visibility: Boolean;
  SearchText: string;
begin
  Node := vstLibraries.GetFirst;
  if Node = nil then
    Exit;

  SearchText := UpperCase(lbeSearch.Text);

  repeat
    Visibility := (SearchText = '') or (Pos(SearchText, UpperCase(FSelection^[Node^.Index].Name)) > 0);
    vstLibraries.IsVisible[Node] := Visibility;

    Node := Node^.NextSibling;
  until Node = nil;
end;


procedure TfrmLibSelChk.CheckNodes(ACheckState: TCheckState; ASelectedOnly: Boolean = True);
var
  Node: PVirtualNode;
begin
  Node := vstLibraries.GetFirst;
  if Node = nil then
    Exit;

  repeat
    if not ASelectedOnly or (vstLibraries.Selected[Node] and ASelectedOnly) then
      vstLibraries.CheckState[Node] := ACheckState;

    Node := Node^.NextSibling;
  until Node = nil;
end;


procedure TfrmLibSelChk.MenuItemCheckSelectedClick(Sender: TObject);
begin
  CheckNodes(csCheckedNormal);
end;


procedure TfrmLibSelChk.MenuItemInvertSelectionClick(Sender: TObject);
begin
  vstLibraries.InvertSelection(True);
end;


procedure TfrmLibSelChk.MenuItemSelectAllClick(Sender: TObject);
begin
  CheckNodes(csCheckedNormal, False);
end;


procedure TfrmLibSelChk.MenuItemUncheckSelectedClick(Sender: TObject);
begin
  CheckNodes(csUncheckedNormal);
end;


procedure TfrmLibSelChk.MenuItemUnselectAllClick(Sender: TObject);
begin
  CheckNodes(csUncheckedNormal, False);
end;


procedure TfrmLibSelChk.vstLibrariesChecked(Sender: TBaseVirtualTree;
  Node: PVirtualNode);
begin
  FSelection^[Node^.Index].CheckState := Node^.CheckState;
end;


procedure TfrmLibSelChk.vstLibrariesChecking(Sender: TBaseVirtualTree;
  Node: PVirtualNode; var NewState: TCheckState; var Allowed: Boolean);
begin
  Allowed := True;
end;


procedure TfrmLibSelChk.vstLibrariesGetText(Sender: TBaseVirtualTree;
  Node: PVirtualNode; Column: TColumnIndex; TextType: TVSTTextType;
  var CellText: String);
begin
  try
    CellText := FSelection^[Node^.Index].Name;
  except
    CellText := 'bug';
  end;
end;


procedure TfrmLibSelChk.vstLibrariesInitNode(Sender: TBaseVirtualTree;
  ParentNode, Node: PVirtualNode; var InitialStates: TVirtualNodeInitStates);
begin
  Node^.CheckType := ctCheckBox;
  Node^.CheckState := FSelection^[Node^.Index].CheckState;
end;



end.

