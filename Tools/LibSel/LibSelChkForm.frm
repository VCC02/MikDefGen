object frmLibSelChk: TfrmLibSelChk
  Left = 387
  Height = 449
  Top = 43
  Width = 229
  BorderStyle = bsDialog
  Caption = 'LibSel - Checked Libraries'
  ClientHeight = 449
  ClientWidth = 229
  Position = poScreenCenter
  LCLVersion = '7.5'
  object vstLibraries: TVirtualStringTree
    Left = 8
    Height = 336
    Top = 24
    Width = 210
    Anchors = [akTop, akLeft, akRight, akBottom]
    Colors.UnfocusedColor = clMedGray
    DefaultText = 'Node'
    Header.AutoSizeIndex = 0
    Header.Columns = <>
    Header.DefaultHeight = 17
    Header.MainColumn = -1
    Indent = 4
    PopupMenu = pmLibraries
    TabOrder = 0
    TreeOptions.AutoOptions = [toAutoDropExpand, toAutoScrollOnExpand, toAutoTristateTracking, toAutoDeleteMovedNodes, toDisableAutoscrollOnFocus]
    TreeOptions.MiscOptions = [toAcceptOLEDrop, toCheckSupport, toFullRepaintOnResize, toInitOnSave, toToggleOnDblClick, toWheelPanning, toEditOnClick]
    TreeOptions.PaintOptions = [toShowButtons, toShowDropmark, toShowRoot, toThemeAware, toUseBlendedImages]
    TreeOptions.SelectionOptions = [toFullRowSelect, toMultiSelect]
    OnChecked = vstLibrariesChecked
    OnChecking = vstLibrariesChecking
    OnGetText = vstLibrariesGetText
    OnInitNode = vstLibrariesInitNode
  end
  object btnOK: TButton
    Left = 24
    Height = 25
    Top = 417
    Width = 75
    Anchors = [akBottom]
    Caption = 'OK'
    OnClick = btnOKClick
    TabOrder = 1
  end
  object btnCancel: TButton
    Left = 133
    Height = 25
    Top = 417
    Width = 75
    Anchors = [akBottom]
    Caption = 'Cancel'
    OnClick = btnCancelClick
    TabOrder = 2
  end
  object lblInfo: TLabel
    Left = 8
    Height = 15
    Hint = 'Mixed selections will be ignored.'
    Top = 5
    Width = 142
    Caption = 'Check or uncheck libraries.'
    ParentShowHint = False
    ShowHint = True
  end
  object lbeSearch: TLabeledEdit
    Left = 8
    Height = 23
    Top = 384
    Width = 208
    Anchors = [akLeft, akRight, akBottom]
    EditLabel.Height = 15
    EditLabel.Width = 208
    EditLabel.Caption = 'Search'
    TabOrder = 3
    OnChange = lbeSearchChange
  end
  object pmLibraries: TPopupMenu
    Left = 101
    Top = 213
    object MenuItemCheckSelected: TMenuItem
      Caption = 'Check selected'
      OnClick = MenuItemCheckSelectedClick
    end
    object MenuItemUncheckSelected: TMenuItem
      Caption = 'Uncheck selected'
      OnClick = MenuItemUncheckSelectedClick
    end
    object N1: TMenuItem
      Caption = '-'
    end
    object MenuItemSelectAll: TMenuItem
      Caption = 'Select all'
      OnClick = MenuItemSelectAllClick
    end
    object MenuItemUnselectAll: TMenuItem
      Caption = 'Unselect all'
      OnClick = MenuItemUnselectAllClick
    end
    object N2: TMenuItem
      Caption = '-'
    end
    object MenuItemInvertSelection: TMenuItem
      Caption = 'Invert selection'
      OnClick = MenuItemInvertSelectionClick
    end
  end
end
