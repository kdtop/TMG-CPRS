object frmEmbeddedTemplateSearch: TfrmEmbeddedTemplateSearch
  Left = 0
  Top = 0
  BorderStyle = bsNone
  Caption = 'Template Search'
  ClientHeight = 103
  ClientWidth = 320
  Color = clWindow
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -13
  Font.Name = 'Segoe UI'
  Font.Style = []
  KeyPreview = True
  Position = poDesigned
  OnKeyDown = FormKeyDown
  OnKeyPress = FormKeyPress
  OnShow = FormShow
  PixelsPerInch = 96
  object edtSearch: TEdit
    Left = 0
    Top = 0
    Width = 320
    Height = 19
    Align = alTop
    AutoSelect = False
    AutoSize = False
    BorderStyle = bsNone
    TabOrder = 0
    OnChange = edtSearchChange
  end
  object lbMatches: TListBox
    Left = 0
    Top = 19
    Width = 320
    Height = 84
    Align = alClient
    Ctl3D = False
    IntegralHeight = False
    ParentCtl3D = False
    TabOrder = 1
    TabStop = False
    OnMouseUp = lbMatchesMouseUp
  end
  object SearchTimer: TTimer
    Enabled = False
    Interval = 200
    OnTimer = SearchTimerTimer
    Left = 280
    Top = 48
  end
end
