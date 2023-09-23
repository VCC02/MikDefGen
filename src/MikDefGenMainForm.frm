object frmMikDefGen: TfrmMikDefGen
  Left = 244
  Height = 403
  Top = 185
  Width = 764
  Caption = 'MikDefGen'
  ClientHeight = 403
  ClientWidth = 764
  Constraints.MinHeight = 403
  Constraints.MinWidth = 764
  OnClose = FormClose
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  LCLVersion = '7.5'
  object PageControl1: TPageControl
    Left = 0
    Height = 400
    Top = 0
    Width = 760
    ActivePage = TabSheet1
    Anchors = [akTop, akLeft, akRight, akBottom]
    TabIndex = 0
    TabOrder = 0
    object TabSheet1: TTabSheet
      Caption = 'Data files'
      ClientHeight = 372
      ClientWidth = 752
      object btnGenerateFromPIC: TButton
        Left = 611
        Height = 25
        Top = 110
        Width = 131
        Caption = 'Generate From PIC'
        OnClick = btnGenerateFromPICClick
        TabOrder = 0
      end
      object memLog: TMemo
        Left = 8
        Height = 122
        Top = 248
        Width = 734
        Anchors = [akTop, akLeft, akRight, akBottom]
        ReadOnly = True
        ScrollBars = ssBoth
        TabOrder = 1
        WordWrap = False
      end
      object chkgrpOutputLanguages: TCheckGroup
        Left = 469
        Height = 128
        Top = 110
        Width = 131
        AutoFill = True
        Caption = 'Outputs'
        ChildSizing.LeftRightSpacing = 6
        ChildSizing.TopBottomSpacing = 6
        ChildSizing.EnlargeHorizontal = crsHomogenousChildResize
        ChildSizing.EnlargeVertical = crsHomogenousChildResize
        ChildSizing.ShrinkHorizontal = crsScaleChilds
        ChildSizing.ShrinkVertical = crsScaleChilds
        ChildSizing.Layout = cclLeftToRightThenTopToBottom
        ChildSizing.ControlsPerLine = 1
        ClientHeight = 108
        ClientWidth = 127
        Items.Strings = (
          'Pascal'
          'Basic'
          'C'
          'Mlk'
          'Json'
          'Stat'
        )
        TabOrder = 2
        Data = {
          06000000020202020202
        }
      end
      object lbeInputPICFile: TLabeledEdit
        Left = 8
        Height = 23
        Top = 24
        Width = 688
        EditLabel.Height = 15
        EditLabel.Width = 688
        EditLabel.Caption = 'Input *.PIC File'
        TabOrder = 3
      end
      object lbeOutputDir: TLabeledEdit
        Left = 8
        Height = 23
        Top = 80
        Width = 688
        EditLabel.Height = 15
        EditLabel.Width = 688
        EditLabel.Caption = 'Output Directory'
        TabOrder = 4
      end
      object btnBrowsePICFile: TButton
        Left = 710
        Height = 23
        Top = 24
        Width = 32
        Caption = '...'
        OnClick = btnBrowsePICFileClick
        TabOrder = 5
      end
      object btnBrowseOutputDir: TButton
        Left = 710
        Height = 23
        Top = 80
        Width = 32
        Caption = '...'
        OnClick = btnBrowseOutputDirClick
        TabOrder = 6
      end
      object grpManualEntries: TGroupBox
        Left = 8
        Height = 128
        Top = 110
        Width = 160
        Caption = 'Manual Entries'
        ClientHeight = 108
        ClientWidth = 156
        TabOrder = 7
        object lbe__CONST_FAR_PREFIX: TLabeledEdit
          Left = 24
          Height = 23
          Top = 24
          Width = 124
          EditLabel.Height = 15
          EditLabel.Width = 124
          EditLabel.Caption = '__CONST_FAR_PREFIX'
          TabOrder = 0
          Text = '0'
        end
        object lbl__CONST_FAR_PREFIX0x: TLabel
          Left = 9
          Height = 15
          Top = 27
          Width = 11
          Caption = '0x'
        end
      end
      object chkAskToOverwrite: TCheckBox
        Left = 632
        Height = 19
        Hint = 'Display a dialog to confirm overwriting generated files if exist.'
        Top = 144
        Width = 105
        Caption = 'Ask to overwrite'
        Checked = True
        ParentShowHint = False
        ShowHint = True
        State = cbChecked
        TabOrder = 8
      end
      object rdgrpArchBitSize: TRadioGroup
        Left = 176
        Height = 128
        Top = 110
        Width = 131
        AutoFill = True
        Caption = 'Architecture bitsize'
        ChildSizing.LeftRightSpacing = 6
        ChildSizing.EnlargeHorizontal = crsHomogenousChildResize
        ChildSizing.EnlargeVertical = crsHomogenousChildResize
        ChildSizing.ShrinkHorizontal = crsScaleChilds
        ChildSizing.ShrinkVertical = crsScaleChilds
        ChildSizing.Layout = cclLeftToRightThenTopToBottom
        ChildSizing.ControlsPerLine = 1
        ClientHeight = 108
        ClientWidth = 127
        ItemIndex = 0
        Items.Strings = (
          '8-bit'
          '16-bit'
          '32-bit'
        )
        OnClick = rdgrpArchBitSizeClick
        TabOrder = 9
        object btnDetectBitSize: TButton
          Left = 6
          Height = 26
          Hint = 'Detection is based on the provided list of architectures.'
          Top = 63
          Width = 115
          Caption = 'Detect now'
          OnClick = btnDetectBitSizeClick
          ParentShowHint = False
          ShowHint = True
          TabOrder = 3
        end
        object chkAutoDetectBitSize: TCheckBox
          Left = 6
          Height = 19
          Hint = 'The bitsize used by plugins is set by radio buttons.'#13#10'When "Auto detect" is checked, the bitsize will be read from input file, and the radio buttons will be updated.'#13#10'The "auto detection" is done before generating output files.'
          Top = 89
          Width = 115
          Caption = 'Auto detect'
          ParentShowHint = False
          ShowHint = True
          TabOrder = 4
        end
      end
      object lblInWork: TLabel
        Left = 616
        Height = 40
        Hint = 'The application is in work. The generated files are incomplete.'
        Top = 192
        Width = 104
        Caption = 'In work'
        Font.CharSet = ANSI_CHARSET
        Font.Color = clGray
        Font.Height = -29
        Font.Pitch = fpVariable
        Font.Quality = fqDraft
        Font.Style = [fsBold]
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
      end
      object chkDefFullContent: TCheckBox
        Left = 632
        Height = 19
        Hint = 'When checked, the application generates the full content of a definition file.'#13#10'Otherwise, only the memory info is generated.'
        Top = 167
        Width = 102
        Caption = 'Def full content'
        Checked = True
        ParentShowHint = False
        ShowHint = True
        State = cbChecked
        TabOrder = 10
      end
    end
    object TabSheet2: TTabSheet
      Caption = 'Plugins'
      ClientHeight = 372
      ClientWidth = 752
      object lbePICModuleInPlugin: TLabeledEdit
        Left = 8
        Height = 23
        Hint = 'Usually MikDefGenInPIC.dll (used for reading registers definitions)'
        Top = 40
        Width = 512
        EditLabel.Height = 15
        EditLabel.Width = 512
        EditLabel.Caption = 'PIC Module In Plugin'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 0
      end
      object lbePICDefInPlugin: TLabeledEdit
        Left = 8
        Height = 23
        Hint = 'Usually MikDefGenInDefPIC.dll (used for reading device definition data)'
        Top = 96
        Width = 512
        EditLabel.Height = 15
        EditLabel.Width = 512
        EditLabel.Caption = 'PIC In Def Plugin'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 1
      end
      object lbePICModuleOutPluginPas: TLabeledEdit
        Left = 8
        Height = 23
        Hint = 'Usually MikDefGenOutPICPas.dll (used for generating .mpas unit)'
        Top = 176
        Width = 512
        EditLabel.Height = 15
        EditLabel.Width = 512
        EditLabel.Caption = 'PIC Module Out Pas Plugin'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 2
      end
      object lbePICModuleOutPluginBas: TLabeledEdit
        Left = 8
        Height = 23
        Hint = 'Usually MikDefGenOutPICBas.dll (used for generating .mbas module)'
        Top = 232
        Width = 512
        EditLabel.Height = 15
        EditLabel.Width = 512
        EditLabel.Caption = 'PIC Module Out Bas Plugin'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 3
      end
      object lbePICModuleOutPluginC: TLabeledEdit
        Left = 8
        Height = 23
        Hint = 'Usually MikDefGenOutPICC.dll (used for generating .c library)'
        Top = 288
        Width = 512
        EditLabel.Height = 15
        EditLabel.Width = 512
        EditLabel.Caption = 'PIC Module Out C Plugin'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 4
      end
      object btnBrowsePICModuleInPlugin: TButton
        Left = 528
        Height = 23
        Top = 40
        Width = 32
        Caption = '...'
        OnClick = btnBrowsePICModuleInPluginClick
        TabOrder = 5
      end
      object btnBrowsePICDefInPlugin: TButton
        Left = 528
        Height = 23
        Top = 96
        Width = 32
        Caption = '...'
        OnClick = btnBrowsePICDefInPluginClick
        TabOrder = 6
      end
      object btnBrowsePICModuleOutPluginPas: TButton
        Left = 528
        Height = 23
        Top = 176
        Width = 32
        Caption = '...'
        OnClick = btnBrowsePICModuleOutPluginPasClick
        TabOrder = 7
      end
      object btnBrowsePICModuleOutPluginBas: TButton
        Left = 528
        Height = 23
        Top = 232
        Width = 32
        Caption = '...'
        OnClick = btnBrowsePICModuleOutPluginBasClick
        TabOrder = 8
      end
      object btnBrowsePICModuleOutPluginC: TButton
        Left = 528
        Height = 23
        Top = 288
        Width = 32
        Caption = '...'
        OnClick = btnBrowsePICModuleOutPluginCClick
        TabOrder = 9
      end
      object lblPluginInfo: TLabel
        Left = 568
        Height = 15
        Top = 24
        Width = 61
        Caption = 'Plugin Info:'
      end
      object btnReloadPluginInfo: TButton
        Left = 640
        Height = 26
        Hint = 'Click to refresh plugin information for all configured plugins.'
        Top = 16
        Width = 72
        Caption = 'Reload'
        OnClick = btnReloadPluginInfoClick
        ParentShowHint = False
        ShowHint = True
        TabOrder = 10
      end
      object lblPICModuleInPluginName: TLabel
        Left = 568
        Height = 15
        Top = 48
        Width = 35
        Caption = 'Name:'
        ParentShowHint = False
        ShowHint = True
      end
      object lblPICDefInPluginName: TLabel
        Left = 568
        Height = 15
        Top = 104
        Width = 35
        Caption = 'Name:'
        ParentShowHint = False
        ShowHint = True
      end
      object lblPICModuleOutPluginPasName: TLabel
        Left = 568
        Height = 15
        Top = 184
        Width = 35
        Caption = 'Name:'
        ParentShowHint = False
        ShowHint = True
      end
      object lblPICModuleOutPluginBasName: TLabel
        Left = 568
        Height = 15
        Top = 240
        Width = 35
        Caption = 'Name:'
        ParentShowHint = False
        ShowHint = True
      end
      object lblPICModuleOutPluginCName: TLabel
        Left = 568
        Height = 15
        Top = 296
        Width = 35
        Caption = 'Name:'
        ParentShowHint = False
        ShowHint = True
      end
      object lblPluginPathsInfo: TLabel
        Left = 8
        Height = 15
        Top = 0
        Width = 385
        Caption = 'The $AppDir$ string is automatically replaced with the exe directory path.'
      end
    end
    object TabSheet3: TTabSheet
      Caption = 'Device libraries'
      ClientHeight = 372
      ClientWidth = 752
      object lbePathToLibMatrix: TLabeledEdit
        Left = 0
        Height = 23
        Hint = 'Ini file with .mdglib filenames.'#13#10'The .mdglib files are expected to be in the same directory.'
        Top = 32
        Width = 704
        Anchors = [akTop, akLeft, akRight]
        EditLabel.Height = 15
        EditLabel.Width = 704
        EditLabel.Caption = 'Library matrix'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 0
      end
      object btnBrowseLibMatrix: TButton
        Left = 712
        Height = 23
        Top = 32
        Width = 32
        Anchors = [akTop, akRight]
        Caption = '...'
        OnClick = btnBrowseLibMatrixClick
        ParentShowHint = False
        TabOrder = 1
      end
    end
  end
  object OpenDialog1: TOpenDialog
    Filter = 'PIC Files (*.PIC)|*.PIC|All Files (*.*)|*.*'
    Left = 368
    Top = 32
  end
  object SelectDirectoryDialog1: TSelectDirectoryDialog
    Left = 472
    Top = 32
  end
  object OpenDialog2: TOpenDialog
    Filter = 'DLL Files (*.dll)|*.dll|SO Files (*.so)|*.so|All Files (*.*)|*.*'
    Left = 472
    Top = 104
  end
  object tmrStartup: TTimer
    Enabled = False
    Interval = 10
    OnTimer = tmrStartupTimer
    Left = 208
    Top = 344
  end
end
