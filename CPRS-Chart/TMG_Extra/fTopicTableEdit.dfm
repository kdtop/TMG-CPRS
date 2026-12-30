object frmTopicTableEdit: TfrmTopicTableEdit
  Left = 0
  Top = 0
  ActiveControl = memoTableData
  Caption = 'Edit Related Data Table'
  ClientHeight = 410
  ClientWidth = 620
  Color = clBtnFace
  Constraints.MinHeight = 240
  Constraints.MinWidth = 360
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poOwnerFormCenter
  TextHeight = 15
  object memoTableData: TMemo
    Left = 0
    Top = 0
    Width = 620
    Height = 366
    Align = alClient
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Consolas'
    Font.Style = []
    ParentFont = False
    ScrollBars = ssBoth
    TabOrder = 0
    WantTabs = True
    WordWrap = False
  end
  object pnlButtons: TPanel
    Left = 0
    Top = 366
    Width = 620
    Height = 44
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 1
    DesignSize = (
      620
      44)
    object btnOK: TBitBtn
      Left = 442
      Top = 9
      Width = 80
      Height = 27
      Anchors = [akTop, akRight]
      Kind = bkOK
      NumGlyphs = 2
      TabOrder = 0
    end
    object btnCancel: TBitBtn
      Left = 531
      Top = 9
      Width = 80
      Height = 27
      Anchors = [akTop, akRight]
      Kind = bkCancel
      NumGlyphs = 2
      TabOrder = 1
    end
  end
end
