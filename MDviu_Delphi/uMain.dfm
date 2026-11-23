object FormMain: TFormMain
  Left = 0
  Top = 0
  ActiveControl = EdgeBrowser1
  Caption = 'MDviu'
  ClientHeight = 700
  ClientWidth = 900
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 15
  object PanelTop: TPanel
    Left = 0
    Top = 0
    Width = 900
    Height = 32
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object LblStyle: TLabel
      Left = 8
      Top = 7
      Width = 28
      Height = 15
      Caption = 'Estilo'
    end
    object LblWrap: TLabel
      Left = 692
      Top = 9
      Width = 38
      Height = 13
      Cursor = crHandPoint
      Hint = 
        'Quebra as linhas longas dentro dos blocos de codigo, em vez de r' +
        'olar para o lado.'
      Caption = 'Quebra'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      OnClick = LblCheckClick
    end
    object LblNewWindow: TLabel
      Left = 768
      Top = 9
      Width = 32
      Height = 13
      Cursor = crHandPoint
      Hint = 
        'Abre os links deste arquivo numa janela nova do MDviu, em vez de' +
        ' navegar nesta.'
      Caption = 'Janela'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      OnClick = LblCheckClick
    end
    object LblHtml: TLabel
      Left = 838
      Top = 9
      Width = 28
      Height = 13
      Cursor = crHandPoint
      Hint = 
        'Permite HTML bruto neste arquivo; desliga sozinha ao abrir outro' +
        ', por seguranca.'
      Caption = 'HTML'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      OnClick = LblCheckClick
    end
    object BtnOpen: TSpeedButton
      Left = 154
      Top = 3
      Width = 66
      Height = 24
      Hint = 'Abre outro arquivo (Ctrl+O).'
      Caption = 'Abrir...'
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      StyleElements = [seClient, seBorder]
      OnClick = ActOpenExecute
    end
    object BtnBack: TSpeedButton
      Left = 226
      Top = 3
      Width = 66
      Height = 24
      Hint =
        'Volta ao arquivo anterior, na mesma posicao de rolagem (Alt+Back' +
        'space).'
      Caption = 'Voltar'
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      StyleElements = [seClient, seBorder]
      OnClick = ActBackExecute
    end
    object BtnScrollTop: TSpeedButton
      Left = 298
      Top = 3
      Width = 66
      Height = 24
      Hint = 'Rola ate o topo do arquivo atual.'
      Caption = 'Topo'
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      StyleElements = [seClient, seBorder]
      OnClick = ActScrollTopExecute
    end
    object BtnReload: TSpeedButton
      Left = 370
      Top = 3
      Width = 66
      Height = 24
      Hint = 'Recarrega o arquivo atual do disco (F5).'
      Caption = 'Atualizar'
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      StyleElements = [seClient, seBorder]
      OnClick = ActReloadExecute
    end
    object BtnEdit: TSpeedButton
      Left = 442
      Top = 3
      Width = 66
      Height = 24
      Hint =
        'Abre o arquivo atual no Notepad++ (se instalado) ou no editor de' +
        ' texto padrao do Windows.'
      Caption = 'Editar'
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      StyleElements = [seClient, seBorder]
      OnClick = ActEditExecute
    end
    object BtnPrint: TSpeedButton
      Left = 514
      Top = 3
      Width = 66
      Height = 24
      Hint = 'Abre a impressao nativa do WebView2 (Ctrl+P).'
      Caption = 'Imprimir'
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      StyleElements = [seClient, seBorder]
      OnClick = ActPrintExecute
    end
    object BtnExportPdf: TSpeedButton
      Left = 586
      Top = 3
      Width = 66
      Height = 24
      Hint = 
        'Salva o arquivo atual como PDF, avisando antes de substituir (Ct' +
        'rl+Shift+P).'
      Caption = 'PDF'
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      StyleElements = [seClient, seBorder]
      OnClick = ActExportPdfExecute
    end
    object ComboStyles: TComboBox
      Left = 41
      Top = 5
      Width = 100
      Height = 23
      Hint = 'Escolhe o estilo visual da pagina: cores, largura e espacamento.'
      Style = csDropDownList
      ParentShowHint = False
      ShowHint = True
      TabOrder = 0
      OnChange = ComboStylesChange
    end
    object ChkWrap: TCheckBox
      Left = 672
      Top = 9
      Width = 17
      Height = 17
      Hint = 
        'Quebra as linhas longas dentro dos blocos de codigo, em vez de r' +
        'olar para o lado.'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 1
      OnClick = ChkWrapClick
    end
    object ChkNewWindow: TCheckBox
      Left = 748
      Top = 9
      Width = 17
      Height = 17
      Hint = 
        'Abre os links deste arquivo numa janela nova do MDviu, em vez de' +
        ' navegar nesta.'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 2
    end
    object ChkHtml: TCheckBox
      Left = 818
      Top = 9
      Width = 17
      Height = 17
      Hint = 
        'Permite HTML bruto neste arquivo; desliga sozinha ao abrir outro' +
        ', por seguranca.'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 3
      OnClick = ChkHtmlClick
    end
  end
  object EdgeBrowser1: TEdgeBrowser
    Left = 0
    Top = 32
    Width = 900
    Height = 668
    Align = alClient
    TabOrder = 1
    AllowSingleSignOnUsingOSPrimaryAccount = False
    TargetCompatibleBrowserVersion = '137.0.3296.44'
    UserDataFolder = '%LOCALAPPDATA%\MDviu.exe.WebView2'
    OnCreateWebViewCompleted = EdgeBrowser1CreateWebViewCompleted
    OnNavigationCompleted = EdgeBrowser1NavigationCompleted
    OnNewWindowRequested = EdgeBrowser1NewWindowRequested
    OnPrintToPDFCompleted = EdgeBrowser1PrintToPDFCompleted
    OnWebMessageReceived = EdgeBrowser1WebMessageReceived
  end
  object ActionList1: TActionList
    Left = 40
    Top = 72
    object ActOpen: TAction
      Caption = 'Abrir...'
      ShortCut = 16463
      OnExecute = ActOpenExecute
    end
    object ActBack: TAction
      Caption = 'Voltar'
      ShortCut = 32776
      OnExecute = ActBackExecute
    end
    object ActScrollTop: TAction
      Caption = 'Topo'
      OnExecute = ActScrollTopExecute
    end
    object ActReload: TAction
      Caption = 'Atualizar'
      ShortCut = 116
      OnExecute = ActReloadExecute
    end
    object ActEdit: TAction
      Caption = 'Editar'
      ShortCut = 16453
      OnExecute = ActEditExecute
    end
    object ActPrint: TAction
      Caption = 'Imprimir'
      ShortCut = 16464
      OnExecute = ActPrintExecute
    end
    object ActExportPdf: TAction
      Caption = 'Salvar PDF'
      ShortCut = 24656
      OnExecute = ActExportPdfExecute
    end
  end
  object OpenDialog1: TOpenDialog
    Filter = 
      'Arquivos Markdown|*.md|Codigo-fonte e texto|*.pas;*.dpr;*.dfm;*.' +
      'dpk;*.inc;*.html;*.htm;*.js;*.ts;*.css;*.php;*.asp;*.json;*.xml;' +
      '*.dproj;*.groupproj;*.config;*.manifest;*.svg;*.xsd;*.xsl;*.yml;' +
      '*.yaml;*.ini;*.toml;*.sql;*.bat;*.cmd;*.ps1;*.sh;*.py;*.pyw;*.vb' +
      's;*.vb;*.cs;*.java;*.cpp;*.h;*.txt;*.log;*.csv;*.diff;*.patch|To' +
      'dos os arquivos|*.*'
    Title = 'Abrir arquivo Markdown'
    Left = 120
    Top = 72
  end
end
