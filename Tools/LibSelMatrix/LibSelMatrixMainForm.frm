object frmLibSelMatrixMain: TfrmLibSelMatrixMain
  Left = 387
  Height = 303
  Hint = 'The lib matrix should contain all combinations of language and bitsize, used by MikDefGen.'#13#10'For 8-bit, there are usually multiple .mdglib files for the same language.'
  Top = 43
  Width = 616
  Caption = 'LibSel Matrix'
  ClientHeight = 303
  ClientWidth = 616
  Constraints.MinHeight = 303
  Constraints.MinWidth = 616
  ShowHint = True
  LCLVersion = '8.4'
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  object vstLibMatrix: TVirtualStringTree
    Left = 8
    Height = 208
    Top = 8
    Width = 480
    Anchors = [akTop, akLeft, akRight, akBottom]
    Colors.UnfocusedColor = clMedGray
    DefaultText = 'Node'
    Header.AutoSizeIndex = 0
    Header.Columns = <    
      item
        MinWidth = 250
        Position = 0
        Text = '.mdglib file'
        Width = 250
      end    
      item
        MinWidth = 100
        Position = 1
        Text = 'Language'
        Width = 100
      end    
      item
        MinWidth = 120
        Position = 2
        Text = 'Architecture bitsize'
        Width = 120
      end>
    Header.DefaultHeight = 21
    Header.Height = 21
    Header.Options = [hoColumnResize, hoDrag, hoShowSortGlyphs, hoVisible]
    Header.Style = hsFlatButtons
    Indent = 4
    TabOrder = 0
    TreeOptions.PaintOptions = [toShowButtons, toShowDropmark, toShowRoot, toThemeAware, toUseBlendedImages]
    TreeOptions.SelectionOptions = [toFullRowSelect]
    OnGetText = vstLibMatrixGetText
    OnKeyUp = vstLibMatrixKeyUp
    OnMouseUp = vstLibMatrixMouseUp
  end
  object btnOpenLibMatrix: TButton
    Left = 496
    Height = 25
    Top = 160
    Width = 112
    Anchors = [akRight, akBottom]
    Caption = 'Open LibMatrix...'
    TabOrder = 1
    OnClick = btnOpenLibMatrixClick
  end
  object btnSaveLibMatrix: TButton
    Left = 496
    Height = 25
    Top = 191
    Width = 115
    Anchors = [akRight, akBottom]
    Caption = 'Save LibMatrix...'
    TabOrder = 2
    OnClick = btnSaveLibMatrixClick
  end
  object btnAddTable: TButton
    Left = 496
    Height = 25
    Top = 8
    Width = 112
    Anchors = [akTop, akRight]
    Caption = 'Add table'
    TabOrder = 3
    OnClick = btnAddTableClick
  end
  object btnUpdateTable: TButton
    Left = 496
    Height = 25
    Top = 40
    Width = 112
    Anchors = [akTop, akRight]
    Caption = 'Update table'
    TabOrder = 4
    OnClick = btnUpdateTableClick
  end
  object btnRemoveTable: TButton
    Left = 496
    Height = 25
    Top = 72
    Width = 112
    Anchors = [akTop, akRight]
    Caption = 'Remove table'
    TabOrder = 5
    OnClick = btnRemoveTableClick
  end
  object grpTable: TGroupBox
    Left = 8
    Height = 72
    Top = 224
    Width = 480
    Anchors = [akLeft, akRight, akBottom]
    Caption = 'Table - .mdglib file, language and architecture'
    ClientHeight = 52
    ClientWidth = 476
    TabOrder = 6
    object lbeMdglibFile: TLabeledEdit
      Left = 8
      Height = 23
      Hint = 'Filename only, no path.'
      Top = 24
      Width = 168
      Anchors = [akTop, akLeft, akRight]
      EditLabel.Height = 15
      EditLabel.Width = 168
      EditLabel.Caption = '.mdglib file'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 0
    end
    object cmbLanguage: TComboBox
      Left = 248
      Height = 21
      Top = 24
      Width = 84
      Anchors = [akTop, akRight]
      ItemHeight = 15
      ItemIndex = 0
      Items.Strings = (
        'Pascal'
        'Basic'
        'C'
      )
      Style = csOwnerDrawFixed
      TabOrder = 1
      Text = 'Pascal'
    end
    object cmbArchitectureBitSize: TComboBox
      Left = 352
      Height = 21
      Top = 24
      Width = 116
      Anchors = [akTop, akRight]
      ItemHeight = 15
      ItemIndex = 0
      Items.Strings = (
        '8-bit'
        '16-bit'
        '32-bit'
      )
      Style = csOwnerDrawFixed
      TabOrder = 2
      Text = '8-bit'
    end
    object lblLanguage: TLabel
      Left = 248
      Height = 15
      Top = 6
      Width = 52
      Anchors = [akTop, akRight]
      Caption = 'Language'
    end
    object lblArchitectureBitSize: TLabel
      Left = 352
      Height = 15
      Top = 6
      Width = 101
      Anchors = [akTop, akRight]
      Caption = 'Architecture bitsize'
    end
    object btnBrowseMdgLib: TButton
      Left = 184
      Height = 23
      Top = 24
      Width = 27
      Anchors = [akTop, akRight]
      Caption = '...'
      TabOrder = 3
      OnClick = btnBrowseMdgLibClick
    end
  end
end
