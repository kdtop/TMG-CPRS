object frmSignon: TfrmSignon
  Left = 115
  Top = 114
  HelpContext = 1
  ActiveControl = accessCode
  Anchors = [akTop]
  Caption = 'VISTA Sign-on'
  ClientHeight = 541
  ClientWidth = 763
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  Position = poScreenCenter
  Scaled = False
  OnClose = FormClose
  OnCreate = FormCreate
  OnShow = FormShow
  DesignSize = (
    763
    541)
  TextHeight = 13
  object Panel1: TPanel
    Left = 5
    Top = 0
    Width = 761
    Height = 409
    Alignment = taLeftJustify
    Anchors = [akLeft, akTop, akRight, akBottom]
    BevelInner = bvLowered
    BorderWidth = 4
    TabOrder = 0
    object introText: TXWBRichEdit
      Left = 6
      Top = 6
      Width = 749
      Height = 397
      Align = alClient
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -15
      Font.Name = 'Courier New'
      Font.Style = [fsBold]
      URLDetect = True
      Lines.Strings = (
        
          '1234567890123456789012345678901234567890123456789012345678901234' +
          '5678901234567890                                                ' +
          '                                      '#13
        
          '         1         2         3         4         5         6    ' +
          '     7         8'#13
        
          '                                                                ' +
          '                      '#13
        '   http://vaww.domain.domain.ext'#13
        'a                    '#13
        'b'#13
        'c                    '#13
        'd'#13
        'e                    '#13
        'f'#13
        'g                    '#13
        'h'#13
        'i                    '#13
        'j'#13
        'k                    '#13
        'l'#13
        'm                    '#13
        'n'#13
        'o                    '#13
        
          'p                                                               ' +
          '   '#13
        'q                    '#13
        'r'#13
        's                    '#13
        't'#13
        'u                    '#13
        'v'#13
        'w                    '#13
        'x'#13
        'y                    '#13)
      ParentFont = False
      ReadOnly = True
      ScrollBars = ssVertical
      TabOrder = 0
    end
  end
  object Panel7: TPanel
    Left = 0
    Top = 397
    Width = 763
    Height = 144
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 1
    DesignSize = (
      763
      144)
    object Bevel1: TBevel
      Left = 0
      Top = 118
      Width = 763
      Height = 26
      Align = alBottom
      Style = bsRaised
      ExplicitWidth = 771
    end
    object Bevel2: TBevel
      Left = 4
      Top = 120
      Width = 165
      Height = 20
      Anchors = [akLeft, akBottom]
    end
    object Bevel3: TBevel
      Left = 172
      Top = 120
      Width = 109
      Height = 20
      Anchors = [akLeft, akBottom]
    end
    object Bevel4: TBevel
      Left = 284
      Top = 120
      Width = 85
      Height = 20
      Anchors = [akLeft, akBottom]
    end
    object Bevel5: TBevel
      Left = 372
      Top = 120
      Width = 117
      Height = 20
      Anchors = [akLeft, akBottom]
    end
    object Label3: TLabel
      Left = 8
      Top = 122
      Width = 43
      Height = 16
      Anchors = [akLeft, akBottom]
      Caption = 'Server:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -15
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
    end
    object Label4: TLabel
      Left = 176
      Top = 122
      Width = 49
      Height = 16
      Anchors = [akLeft, akBottom]
      Caption = 'Volume:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -15
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
    end
    object Label5: TLabel
      Left = 288
      Top = 122
      Width = 25
      Height = 16
      Anchors = [akLeft, akBottom]
      Caption = 'UCI:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -15
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
    end
    object Label6: TLabel
      Left = 376
      Top = 122
      Width = 27
      Height = 16
      Anchors = [akLeft, akBottom]
      Caption = 'Port:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -15
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
    end
    object lblServer: TLabel
      Left = 64
      Top = 122
      Width = 5
      Height = 16
      Anchors = [akLeft, akBottom]
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -15
      Font.Name = 'MS Sans Serif'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblVolume: TLabel
      Left = 240
      Top = 122
      Width = 5
      Height = 16
      Anchors = [akLeft, akBottom]
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -15
      Font.Name = 'MS Sans Serif'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblUCI: TLabel
      Left = 328
      Top = 122
      Width = 5
      Height = 16
      Anchors = [akLeft, akBottom]
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -15
      Font.Name = 'MS Sans Serif'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblPort: TLabel
      Left = 416
      Top = 122
      Width = 5
      Height = 16
      Anchors = [akLeft, akBottom]
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -15
      Font.Name = 'MS Sans Serif'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblTMGCustVer: TLabel
      Left = 172
      Top = 80
      Width = 201
      Height = 13
      Caption = 'Runtime changed to <Info:FileDescription>'
    end
    object Panel8: TPanel
      Left = 414
      Top = 0
      Width = 349
      Height = 118
      Align = alRight
      BevelOuter = bvNone
      TabOrder = 0
      DesignSize = (
        349
        118)
      object Label1: TLabel
        Left = 24
        Top = 16
        Width = 97
        Height = 16
        Alignment = taRightJustify
        Caption = 'Access Code:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'MS Sans Serif'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object Label2: TLabel
        Left = 35
        Top = 56
        Width = 86
        Height = 16
        Alignment = taRightJustify
        Caption = 'Verify Code:'
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'MS Sans Serif'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object verifyCode: TEdit
        Left = 128
        Top = 56
        Width = 97
        Height = 25
        AutoSize = False
        CharCase = ecUpperCase
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'MS Sans Serif'
        Font.Style = [fsBold]
        ParentFont = False
        PasswordChar = '*'
        TabOrder = 1
      end
      object accessCode: TEdit
        Left = 128
        Top = 16
        Width = 97
        Height = 25
        AutoSize = False
        CharCase = ecUpperCase
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'MS Sans Serif'
        Font.Style = [fsBold]
        ParentFont = False
        PasswordChar = '*'
        TabOrder = 0
      end
      object btnOk: TBitBtn
        Left = 252
        Top = 16
        Width = 85
        Height = 26
        Caption = '&OK'
        Default = True
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'MS Sans Serif'
        Font.Style = [fsBold]
        Glyph.Data = {
          BE060000424DBE06000000000000360400002800000024000000120000000100
          0800000000008802000000000000000000000001000000010000000000000000
          80000080000000808000800000008000800080800000C0C0C000C0DCC000F0C8
          A400000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          000000000000000000000000000000000000F0FBFF00A4A0A000808080000000
          FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00030303030303
          0303030303030303030303030303030303030303030303030303030303030303
          03030303030303030303030303030303030303030303FF030303030303030303
          03030303030303040403030303030303030303030303030303F8F8FF03030303
          03030303030303030303040202040303030303030303030303030303F80303F8
          FF030303030303030303030303040202020204030303030303030303030303F8
          03030303F8FF0303030303030303030304020202020202040303030303030303
          0303F8030303030303F8FF030303030303030304020202FA0202020204030303
          0303030303F8FF0303F8FF030303F8FF03030303030303020202FA03FA020202
          040303030303030303F8FF03F803F8FF0303F8FF03030303030303FA02FA0303
          03FA0202020403030303030303F8FFF8030303F8FF0303F8FF03030303030303
          FA0303030303FA0202020403030303030303F80303030303F8FF0303F8FF0303
          0303030303030303030303FA0202020403030303030303030303030303F8FF03
          03F8FF03030303030303030303030303FA020202040303030303030303030303
          0303F8FF0303F8FF03030303030303030303030303FA02020204030303030303
          03030303030303F8FF0303F8FF03030303030303030303030303FA0202020403
          030303030303030303030303F8FF0303F8FF03030303030303030303030303FA
          0202040303030303030303030303030303F8FF03F8FF03030303030303030303
          03030303FA0202030303030303030303030303030303F8FFF803030303030303
          030303030303030303FA0303030303030303030303030303030303F803030303
          0303030303030303030303030303030303030303030303030303030303030303
          0303}
        Margin = 2
        NumGlyphs = 2
        ParentFont = False
        Spacing = -1
        TabOrder = 2
        OnClick = btnOkClick
        IsControl = True
      end
      object btnCancel: TBitBtn
        Left = 252
        Top = 56
        Width = 85
        Height = 26
        Cancel = True
        Caption = '&Cancel'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'MS Sans Serif'
        Font.Style = [fsBold]
        Glyph.Data = {
          DE010000424DDE01000000000000760000002800000024000000120000000100
          0400000000006801000000000000000000001000000000000000000000000000
          80000080000000808000800000008000800080800000C0C0C000808080000000
          FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00333333333333
          333333333333333333333333000033338833333333333333333F333333333333
          0000333911833333983333333388F333333F3333000033391118333911833333
          38F38F333F88F33300003339111183911118333338F338F3F8338F3300003333
          911118111118333338F3338F833338F3000033333911111111833333338F3338
          3333F8330000333333911111183333333338F333333F83330000333333311111
          8333333333338F3333383333000033333339111183333333333338F333833333
          00003333339111118333333333333833338F3333000033333911181118333333
          33338333338F333300003333911183911183333333383338F338F33300003333
          9118333911183333338F33838F338F33000033333913333391113333338FF833
          38F338F300003333333333333919333333388333338FFF830000333333333333
          3333333333333333333888330000333333333333333333333333333333333333
          0000}
        Margin = 2
        ModalResult = 2
        NumGlyphs = 2
        ParentFont = False
        Spacing = -1
        TabOrder = 3
        OnClick = btnCancelClick
        IsControl = True
      end
      object cbxChangeVerifyCode: TCheckBox
        Left = 128
        Top = 90
        Width = 161
        Height = 17
        Anchors = [akLeft, akBottom]
        Caption = 'Change Verify Code'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Microsoft Sans Serif'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 4
      end
    end
    object lblSplash: TStaticText
      Left = 16
      Top = 16
      Width = 317
      Height = 49
      Alignment = taCenter
      AutoSize = False
      Caption = 'Computerized Patient Record System (CPRS)'
      Color = clBtnFace
      Font.Charset = ANSI_CHARSET
      Font.Color = 3947580
      Font.Height = -19
      Font.Name = 'Arial'
      Font.Style = [fsBold]
      ParentColor = False
      ParentFont = False
      TabOrder = 1
      TabStop = True
    end
    object lblVersion: TStaticText
      Left = 8
      Top = 80
      Width = 145
      Height = 13
      Alignment = taCenter
      AutoSize = False
      Caption = 'version main'
      Font.Charset = ANSI_CHARSET
      Font.Color = clGrayText
      Font.Height = -12
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
      TabOrder = 2
    end
  end
  object RpcbiBroker: TRPCBroker
    ClearParameters = True
    ClearResults = True
    Connected = False
    ListenerPort = 9500
    RpcVersion = '0'
    Server = 'NXT-Server'
    KernelLogIn = True
    LogIn.Mode = lmAVCodes
    LogIn.PromptDivision = False
    UseSecureConnection = secureNone
    SSHHide = False
    Left = 16
    Top = 24
  end
end
