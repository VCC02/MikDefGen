object frmLibSelCatSel: TfrmLibSelCatSel
  Left = 387
  Height = 382
  Top = 43
  Width = 234
  BorderIcons = []
  BorderStyle = bsDialog
  Caption = 'LibSel Category Selector'
  ClientHeight = 382
  ClientWidth = 234
  Constraints.MinHeight = 240
  Constraints.MinWidth = 173
  OnClose = FormClose
  OnCreate = FormCreate
  Position = poScreenCenter
  LCLVersion = '7.5'
  object lblInfo: TLabel
    Left = 8
    Height = 15
    Top = 0
    Width = 145
    Caption = 'Please select a category for:'
    ParentShowHint = False
    ShowHint = True
  end
  object btnOK: TButton
    Left = 24
    Height = 25
    Top = 350
    Width = 75
    Anchors = [akBottom]
    Caption = 'OK'
    OnClick = btnOKClick
    TabOrder = 1
  end
  object btnCancel: TButton
    Left = 133
    Height = 25
    Top = 350
    Width = 75
    Anchors = [akBottom]
    Caption = 'Cancel'
    OnClick = btnCancelClick
    TabOrder = 2
  end
  object lbeSearchForCategory: TLabeledEdit
    Left = 8
    Height = 23
    Top = 320
    Width = 216
    EditLabel.Height = 15
    EditLabel.Width = 216
    EditLabel.Caption = 'Search for category'
    TabOrder = 0
    OnChange = lbeSearchForCategoryChange
  end
  object vstDeviceCategories: TVirtualStringTree
    Left = 8
    Height = 256
    Hint = 'Right-click to add categories.'
    Top = 40
    Width = 216
    Anchors = [akTop, akLeft, akRight, akBottom]
    Colors.UnfocusedColor = clMedGray
    DefaultText = 'Node'
    Header.AutoSizeIndex = 0
    Header.Columns = <>
    Header.DefaultHeight = 17
    Header.MainColumn = -1
    Indent = 4
    ParentShowHint = False
    PopupMenu = pmCategories
    ShowHint = True
    TabOrder = 3
    TreeOptions.PaintOptions = [toShowButtons, toShowDropmark, toShowRoot, toThemeAware, toUseBlendedImages]
    TreeOptions.SelectionOptions = [toFullRowSelect]
    OnDblClick = vstDeviceCategoriesDblClick
    OnGetText = vstDeviceCategoriesGetText
    OnKeyDown = vstDeviceCategoriesKeyDown
    OnMouseDown = vstDeviceCategoriesMouseDown
  end
  object lblCurrentPathInfo: TLabel
    Left = 8
    Height = 15
    Top = 16
    Width = 48
    Caption = 'Path Info'
  end
  object pmCategories: TPopupMenu
    Left = 80
    Top = 64
    object MenuItemAddCategory: TMenuItem
      Caption = 'Add Category'
      OnClick = MenuItemAddCategoryClick
      object MenuItemGenericCategory: TMenuItem
        Caption = 'MenuItemGenericCategory'
        OnClick = MenuItemGenericCategoryClick
      end
    end
    object MenuItemDeleteCategory: TMenuItem
      Caption = 'Delete Category...'
      OnClick = MenuItemDeleteCategoryClick
    end
  end
  object tmrDoubleClick: TTimer
    Enabled = False
    Interval = 1
    OnTimer = tmrDoubleClickTimer
    Left = 80
    Top = 128
  end
  object tmrStartup: TTimer
    Enabled = False
    Interval = 10
    OnTimer = tmrStartupTimer
    Left = 80
    Top = 192
  end
end
