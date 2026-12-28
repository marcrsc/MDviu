unit uMain;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.Edge, Winapi.WebView2, System.IOUtils, System.JSON, Vcl.ActnList,
  Vcl.Menus, System.Actions, Vcl.StdCtrls, Vcl.ExtCtrls, System.Generics.Collections,
  System.StrUtils, Winapi.ShellAPI, Vcl.Buttons,
  System.NetEncoding, System.RegularExpressions, Vcl.Clipbrd, Winapi.ActiveX,
  Winapi.DwmApi, System.IniFiles, BibBox;

const
  // Sufixo que marca qual arquivo de web\styles\*.css e o default (selecionado
  // ao abrir, antes de voce escolher outro na combo). So um arquivo deve ter
  // o sufixo por vez — para trocar o default, renomeie o arquivo.
  DEFAULT_STYLE_SUFFIX = '_DEF';

type
  TFormMain = class(TForm)
    PanelTop: TPanel;
    LblStyle: TLabel;
    ComboStyles: TComboBox;
    BtnOpen: TSpeedButton;
    BtnBack: TSpeedButton;
    BtnScrollTop: TSpeedButton;
    BtnIndex: TSpeedButton;
    BtnReload: TSpeedButton;
    BtnPrint: TSpeedButton;
    BtnExportPdf: TSpeedButton;
    BtnEdit: TSpeedButton;
    ChkNewWindow: TCheckBox;
    ChkHtml: TCheckBox;
    ChkWrap: TCheckBox;
    LblNewWindow: TLabel;
    LblHtml: TLabel;
    LblWrap: TLabel;
    EdgeBrowser1: TEdgeBrowser;
    ActionList1: TActionList;
    ActOpen: TAction;
    ActBack: TAction;
    ActScrollTop: TAction;
    ActIndex: TAction;
    ActReload: TAction;
    ActEdit: TAction;
    ActPrint: TAction;
    ActExportPdf: TAction;
    OpenDialog1: TOpenDialog;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure ComboStylesChange(Sender: TObject);
    procedure ChkHtmlClick(Sender: TObject);
    procedure ChkWrapClick(Sender: TObject);
    procedure ChkNewWindowClick(Sender: TObject);
    procedure LblCheckClick(Sender: TObject);
    procedure EdgeBrowser1CreateWebViewCompleted(Sender: TCustomEdgeBrowser; AResult: HResult);
    procedure EdgeBrowser1NavigationCompleted(Sender: TCustomEdgeBrowser; IsSuccess: Boolean;
      WebErrorStatus: COREWEBVIEW2_WEB_ERROR_STATUS);
    procedure EdgeBrowser1PrintToPDFCompleted(Sender: TCustomEdgeBrowser; ErrorCode: HResult;
      IsSuccessful: Boolean);
    procedure EdgeBrowser1NewWindowRequested(Sender: TCustomEdgeBrowser;
      Args: TNewWindowRequestedEventArgs);
    procedure EdgeBrowser1WebMessageReceived(Sender: TCustomEdgeBrowser;
      Args: TWebMessageReceivedEventArgs);
    procedure ActOpenExecute(Sender: TObject);
    procedure ActBackExecute(Sender: TObject);
    procedure ActScrollTopExecute(Sender: TObject);
    procedure ActIndexExecute(Sender: TObject);
    procedure ActReloadExecute(Sender: TObject);
    procedure ActEditExecute(Sender: TObject);
    procedure ActPrintExecute(Sender: TObject);
    procedure ActExportPdfExecute(Sender: TObject);
    procedure PanelTopClick(Sender: TObject);
  private
    FCurrentMDPath: string;    // caminho do .md atualmente aberto
    FPendingAnchor: string;    // id de titulo pra rolar ate depois do proximo render (link "arquivo.md#secao")
    FHistory: TStringList;     // pilha de arquivos visitados, pro botao "Voltar"
    FWebFolder: string;        // pasta do .exe (lib\, styles\ moram direto nela)
    FStylesFolder: string;     // styles\ — cada arquivo .css de dentro vira uma opcao
    FCurrentStyleName: string; // nome do ARQUIVO do estilo selecionado (sem ".css", com "_DEF" se tiver)
    FPdfPath: string;          // PDF sendo gerado pelo "Salvar PDF" (pra mensagem de conclusao)
    FWindowRevealed: Boolean;  // janela ja revelada (ver CreateWnd) — se o VCL recriar a janela depois, nao encobre de novo
    FEditorPreferido: string; // MDviu.ini [Geral] EditorPreferido — caminho completo, vazio = usa o padrao do Windows
    FDestaqueSintaxe: Boolean; // MDviu.ini [Geral] DestaqueSintaxe — default True, ver BuildShellAndNavigate
    FEstiloPadrao: string;    // MDviu.ini [Geral] EstiloPadrao — nome como aparece na combo, ver PopulateStyles
    FMermaidAtivo: Boolean;   // MDviu.ini [Mermaid] Ativo — default True, ver BuildShellAndNavigate/RenderCurrentFile
    FMermaidCoresAtivo: Boolean; // MDviu.ini [Mermaid] CoresPersonalizadas — default True, ver lib\mermaid.css
    FMermaidRespeitaEstilo: Boolean; // MDviu.ini [Mermaid] RespeitarEstiloDoDiagrama — ver comentario abaixo
    FMermaidLoaded: Boolean;  // lib\mermaid.min.js ja injetado nesta janela (uma vez so, sob demanda)
    FExtensoesAbrirExterno: string; // MDviu.ini [Geral] AbrirExterno — lista separada por virgula, ver TryOpenExternally
    FMathAtivo: Boolean;      // MDviu.ini [Matematica] Ativo — default True, ver RenderCurrentFile
    FMathLoaded: Boolean;     // lib\katex.min.js/texmath.js ja injetados nesta janela (uma vez so, sob demanda)
    FStyleFileNames: TStringList; // nome de arquivo de cada item da combo, na mesma ordem/indice —
                                   // a combo mostra o nome sem "_DEF" (so estetica), o arquivo no disco mantem o sufixo

    procedure PopulateStyles;
    procedure BuildShellAndNavigate;
    procedure RenderCurrentFile(AIsBack: Boolean = False);
    function InlineLocalImages(const AMdText: string): string;
    function ImageToDataUri(const AImgPath: string): string;
    function ImageMatchEvaluator(const AMatch: TMatch): string;
    function ReadWebFile(const AFileName: string): string;
    procedure LaunchNewMDviuWindow(const AFilePath: string);
    procedure OpenInExternalEditor(const AFilePath: string);
    procedure OpenRelatedMdFile(const AHref: string);
    procedure OpenFile(const APath: string);
    function TryOpenExternally(const APath: string): Boolean;
    procedure ApplyPageColors;
    function DroppedFilePath(Args: TWebMessageReceivedEventArgs): string;
    procedure WMRevealWindow(var Msg: TMessage); message WM_APP + 1;
  protected
    procedure CreateWnd; override;
    procedure DoShow; override;
  public
  end;

var
  FormMain: TFormMain;

implementation

{$R *.dfm}

// SObre
procedure TFormMain.PanelTopClick(Sender: TObject);
begin
  Box('MDviu'#13#13'Visualizador de Markdown'#13#13'Versão 1.3'#13'28/12/2026'#13#13'Programa de '#13'Marcelo Carvalho'#13'(com IA)'#13#13'https://github.com/marcrsc/MDviu'#13'MIT License','Sobre','i');
end;

// Converte uma string Pascal num literal de string JS/JSON corretamente escapado
// (aspas, barras invertidas, quebras de linha, etc.) para uso dentro de ExecuteScript.
function JsStringLiteral(const S: string): string;
var
  J: TJSONString;
begin
  J := TJSONString.Create(S);
  try
    Result := J.ToJSON;
  finally
    J.Free;
  end;
end;

// Separa "arquivo.md#ancora" em "arquivo.md" (fica em APath) e "ancora" (retorno,
// sem o "#"). Sem "#" no caminho, retorna '' e deixa APath intacto. Precisa disso
// pra link tipo "[texto](outro.md#secao)" nao tentar abrir um arquivo chamado
// literalmente "outro.md#secao" (que nao existe).
function ExtractAnchor(var APath: string): string;
var
  HashPos: Integer;
begin
  HashPos := Pos('#', APath);
  if HashPos = 0 then
    Exit('');
  Result := Copy(APath, HashPos + 1, MaxInt);
  APath := Copy(APath, 1, HashPos - 1);
end;

// Extensao (com ponto, ex. ".pas") -> nome de linguagem que o highlight.js
// reconhece (ver lib\highlight.min.js e MDviu.md). Vazio = nao e arquivo de
// codigo-fonte reconhecido, continua tratado como Markdown (comportamento
// de sempre). Usado tanto no botao "Abrir..." quanto em link local clicado
// dentro de um .md (ambos passam por RenderCurrentFile).
// Ao incluir extensao aqui, incluir tambem no filtro "Codigo-fonte e texto"
// do OpenDialog1 (uMain.dfm) e na tabela de MDviu.md.
function LanguageForExtension(const AExt: string): string;
const
  // Pares (extensao, linguagem do highlight.js).
  ExtLang: array[0..41, 0..1] of string = (
    // Delphi
    ('.pas', 'delphi'), ('.dpr', 'delphi'), ('.dfm', 'delphi'), ('.dpk', 'delphi'),
    ('.inc', 'delphi'),
    // Web
    ('.html', 'html'), ('.htm', 'html'), ('.js', 'javascript'), ('.ts', 'typescript'),
    ('.css', 'css'), ('.php', 'php'), ('.asp', 'vbscript-html'),
    // Dados e configuracao
    // .svg NAO entra aqui: e extensao de imagem (ver ImageMimeType), e o
    // check de imagem em RenderCurrentFile roda ANTES desta funcao — um
    // .svg nunca chegaria a usar este mapeamento mesmo se estivesse aqui.
    ('.json', 'json'), ('.xml', 'xml'), ('.dproj', 'xml'), ('.groupproj', 'xml'),
    ('.config', 'xml'), ('.manifest', 'xml'), ('.xsd', 'xml'),
    ('.xsl', 'xml'), ('.yml', 'yaml'), ('.yaml', 'yaml'), ('.ini', 'ini'),
    ('.toml', 'ini'), ('.sql', 'sql'),
    // Scripts
    ('.bat', 'dos'), ('.cmd', 'dos'), ('.ps1', 'powershell'), ('.sh', 'bash'),
    ('.py', 'python'), ('.pyw', 'python'), ('.vbs', 'vbscript'),
    // Outras linguagens
    ('.vb', 'vbnet'), ('.cs', 'csharp'), ('.java', 'java'), ('.cpp', 'cpp'),
    ('.h', 'cpp'),
    // Texto sem cor (abre como bloco de codigo, nao como Markdown)
    ('.txt', 'plaintext'), ('.log', 'plaintext'), ('.csv', 'plaintext'),
    ('.diff', 'diff'), ('.patch', 'diff'));
var
  I: Integer;
begin
  Result := '';
  for I := Low(ExtLang) to High(ExtLang) do
    if ExtLang[I, 0] = AExt then
      Exit(ExtLang[I, 1]);
end;

// Extensao (com ponto, minuscula) -> MIME type, so pras imagens que o <img>
// do HTML sabe mostrar. Vazio = extensao nao reconhecida como imagem. Usada
// tanto por ImageToDataUri (![](foo.png) dentro de um .md) quanto por
// RenderCurrentFile (link direto pra uma imagem, ou "Abrir..."/arrastar um
// arquivo de imagem) — um unico lugar pra essa lista, ver MDviu.md.
function ImageMimeType(const AExt: string): string;
const
  MimeExts: array[0..6] of string = ('.jpg', '.jpeg', '.png', '.gif', '.svg', '.webp', '.bmp');
  MimeTypes: array[0..6] of string = ('image/jpeg', 'image/jpeg', 'image/png', 'image/gif',
    'image/svg+xml', 'image/webp', 'image/bmp');
var
  I: Integer;
begin
  Result := '';
  for I := Low(MimeExts) to High(MimeExts) do
    if MimeExts[I] = AExt then
      Exit(MimeTypes[I]);
end;

// Tem bloco ```mermaid (ou ~~~mermaid) no texto do .md? So uma deteccao
// rapida pra decidir se vale a pena carregar lib\mermaid.min.js (~3 MB) —
// nao precisa ser perfeita, o pior caso (falso positivo raro) so carrega a
// biblioteca a toa uma vez; markdown-it continua sendo quem decide de
// verdade quais blocos sao fence (ver highlight() em script.js).
function ContainsMermaidFence(const AText: string): Boolean;
begin
  Result := TRegEx.IsMatch(AText, '^[ \t]{0,3}(`{3,}|~{3,})[ \t]*mermaid\b',
    [roMultiLine, roIgnoreCase]);
end;

// Tem alguma formula matematica em LaTeX (ver "Equacoes" em MDviu.md)? So
// deteccao rapida pra decidir se vale carregar lib\katex.min.js/texmath.js
// (~650 KB) — nao precisa ser perfeita. So olha "$$...$$" (bloco),
// "\[...\]" (bloco) e "\(...\)" (linha) — de proposito NAO conta "$...$"
// sozinho aqui (texto comum com preco, tipo "R$ 50", teria toda hora um
// falso positivo); se o arquivo tiver qualquer um dos tres acima, o plugin
// e registrado com os dois conjuntos de delimitador (ver registerTexmath em
// lib\script.js), entao "$...$" sozinho tambem passa a funcionar no mesmo
// arquivo — so nao dispara a carga da biblioteca sozinho.
function ContainsMathFence(const AText: string): Boolean;
begin
  Result := (Pos('$$', AText) > 0) or (Pos('\[', AText) > 0) or (Pos('\(', AText) > 0);
end;

// Le do CSS do estilo se ele e escuro (--mdviu-theme: dark) e a cor de fundo
// do body (background/background-color em #rgb ou #rrggbb). Sem cor
// declarada, usa branco ou #1e1e1e conforme o tema. Serve pra pintar o fundo
// da janela e do WebView2 com a cor do documento enquanto ele carrega (sem a
// "piscada" cinza/branca/preta na abertura).
procedure StylePageColors(const ACss: string; out AIsDark: Boolean; out AColor: TColor);
var
  M: TMatch;
  Hex: string;
begin
  AIsDark := TRegEx.IsMatch(ACss, '--mdviu-theme\s*:\s*dark', [roIgnoreCase]);
  if AIsDark then
    AColor := RGB($1E, $1E, $1E)
  else
    AColor := clWhite;

  M := TRegEx.Match(ACss,
    'body\s*\{[^}]*?background(?:-color)?\s*:\s*#([0-9a-f]{6}|[0-9a-f]{3})\b', [roIgnoreCase]);
  if not M.Success then
    Exit;
  Hex := M.Groups[1].Value;
  if Length(Hex) = 3 then
    Hex := Hex[1] + Hex[1] + Hex[2] + Hex[2] + Hex[3] + Hex[3];
  AColor := RGB(StrToInt('$' + Copy(Hex, 1, 2)), StrToInt('$' + Copy(Hex, 3, 2)),
    StrToInt('$' + Copy(Hex, 5, 2)));
end;

// Primeiro quadro sem "piscada" branca: no Windows 11 o compositor (DWM)
// mostra a janela nova em BRANCO ate o programa desenhar o primeiro quadro
// (a cor de fundo da classe da janela nao e usada nesse instante). Tecnica
// documentada pra isso: criar a janela "encoberta" (DWMWA_CLOAK) e so
// revelar depois de desenhada. CreateWnd encobre; DoShow agenda a revelacao
// (mensagem postada, processada depois do Show); WMRevealWindow forca o
// desenho da janela inteira e revela.
procedure TFormMain.CreateWnd;
var
  Cloak: BOOL;
begin
  inherited;
  if FWindowRevealed then
    Exit;
  Cloak := True;
  DwmSetWindowAttribute(Handle, DWMWA_CLOAK, @Cloak, SizeOf(Cloak));
end;

procedure TFormMain.DoShow;
begin
  inherited;
  if not FWindowRevealed then
    PostMessage(Handle, WM_APP + 1, 0, 0);
end;

procedure TFormMain.WMRevealWindow(var Msg: TMessage);
var
  Cloak: BOOL;
begin
  RedrawWindow(Handle, nil, 0, RDW_INVALIDATE or RDW_ERASE or RDW_FRAME or
    RDW_ALLCHILDREN or RDW_UPDATENOW);
  Cloak := False;
  DwmSetWindowAttribute(Handle, DWMWA_CLOAK, @Cloak, SizeOf(Cloak));
  FWindowRevealed := True;
end;

// Os componentes visuais estao todos no uMain.dfm. Estilo VCL e icone vem do
// projeto (MDviu.dproj, aplicados no MDviu.dpr/recurso), nao de arquivo solto.
procedure TFormMain.FormCreate(Sender: TObject);
var
  IsDark: Boolean;
  PageColor: TColor;
  Largura, Altura: Integer;
begin
  FHistory := TStringList.Create;
  FStyleFileNames := TStringList.Create;

  FWebFolder := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
  FStylesFolder := FWebFolder + 'styles\';

  // MDviu.ini e opcional (TIniFile.Create nao falha se o arquivo nao existir;
  // ReadString/ReadBool/ReadInteger so devolvem o default nesse caso) —
  // todas as chaves abaixo sao opcionais, com o mesmo default que o programa
  // ja usava sem o INI.
  with TIniFile.Create(FWebFolder + 'MDviu.ini') do
  try
    // Editor preferido pro botao "Editar"/Ctrl+E, ver OpenInExternalEditor.
    FEditorPreferido := ReadString('Geral', 'EditorPreferido', '');

    // Destaque de sintaxe em blocos de codigo — default True, igual a
    // constante ENABLE_SYNTAX_HIGHLIGHT em lib\script.js (ver BuildShellAndNavigate,
    // que so mexe no JS embutido se isto vier False).
    FDestaqueSintaxe := ReadBool('Geral', 'DestaqueSintaxe', True);

    // Estilo padrao ao abrir (nome como aparece na combo "Estilo") — ver
    // PopulateStyles pra ordem de prioridade (INI, depois sufixo "_DEF",
    // depois o primeiro em ordem alfabetica).
    FEstiloPadrao := ReadString('Geral', 'EstiloPadrao', '');

    // Renderiza fluxograma Mermaid (```mermaid) em vez de so mostrar o
    // codigo — default True. Desligar se achar pesado (lib\mermaid.min.js,
    // ~3 MB, so carrega quando o arquivo tem um bloco desses — ver
    // RenderCurrentFile e BuildShellAndNavigate).
    FMermaidAtivo := ReadBool('Mermaid', 'Ativo', True);

    // Cores personalizadas do fluxograma (lib\mermaid.css) — default True,
    // mas so faz efeito nas variaveis que estiverem preenchidas (ver aquele
    // arquivo). Com False, ignora o arquivo inteiro e usa sempre a cor
    // padrao do Mermaid, sem precisar apagar nada nele.
    FMermaidCoresAtivo := ReadBool('Mermaid', 'CoresPersonalizadas', True);

    // Com a cor personalizada acima ligada, decide quem vence quando o
    // PROPRIO fluxograma (seu ou de terceiros) ja trouxer uma cor explicita
    // num bloco — "style X fill:...", "classDef"/":::" ou "linkStyle".
    // True (default): a cor explicita do diagrama vence a nossa (ex.: um
    // subgraph marcado com "style" pra se destacar dos demais). False: nossa
    // cor sempre vence, igual ao comportamento antigo.
    // RISCO: isso depende de como o Mermaid aplica essas cores no SVG hoje
    // (ver buildMermaidColorCss em lib\script.js) — um detalhe interno, nao
    // documentado, que pode mudar numa atualizacao futura do mermaid.min.js.
    // Se um dia o destaque do diagrama parar de ser respeitado (ou, pior,
    // passar a sumir sem motivo), e so desligar esta chave: volta pro
    // comportamento antigo (nossa cor sempre `!important`), ate eu investigar.
    FMermaidRespeitaEstilo := ReadBool('Mermaid', 'RespeitarEstiloDoDiagrama', True);

    // Extensoes (com ponto, separadas por virgula) que abrem no programa
    // padrao do Windows em vez de tentar mostrar dentro do MDviu — ver
    // TryOpenExternally. Lista pensada pra documento que o WebView2 aqui
    // nunca vai conseguir renderizar (PDF, Office, ODF); adicionar uma nova
    // aqui, se precisar, sem recompilar. NUNCA inclua extensao executavel/
    // script (.exe/.bat/.ps1 etc.) — ver o aviso de seguranca em
    // TryOpenExternally; mesmo que inclua, a funcao ignora essas por conta
    // propria.
    FExtensoesAbrirExterno := ReadString('Geral', 'AbrirExterno',
      '.pdf,.docx,.xlsx,.pptx,.odt,.ods,.odp');

    // Renderiza formula matematica em LaTeX (KaTeX) — default True. So
    // carrega lib\katex.min.js/texmath.js (~650 KB) quando o arquivo aberto
    // realmente tem alguma sintaxe de equacao (ver ContainsMathFence) —
    // mesma ideia do Mermaid, pra nao pesar os arquivos que nao usam isso.
    FMathAtivo := ReadBool('Matematica', 'Ativo', True);

    // Tamanho da janela — ausente do INI (0) mantem o tamanho do .dfm.
    // Posicao sempre centralizada (Position = poScreenCenter no .dfm), nunca
    // lembrada entre sessoes.
    Largura := ReadInteger('Geral', 'Largura', 0);
    Altura := ReadInteger('Geral', 'Altura', 0);
    if Largura > 0 then
      ClientWidth := Largura;
    if Altura > 0 then
      ClientHeight := Altura;

    // As 3 caixinhas da barra — so o valor inicial, por isso tira o OnClick
    // antes (eles chamam ExecuteScript/RenderCurrentFile, e o WebView2 ainda
    // nem foi criado aqui — CreateWebView e so no fim deste FormCreate).
    ChkNewWindow.OnClick := nil;
    ChkHtml.OnClick := nil;
    ChkWrap.OnClick := nil;
    try
      ChkNewWindow.Checked := ReadBool('Caixas', 'Janela', False);
      ChkHtml.Checked := ReadBool('Caixas', 'Html', False);
      ChkWrap.Checked := ReadBool('Caixas', 'Quebra', False);
    finally
      ChkNewWindow.OnClick := ChkNewWindowClick;
      ChkHtml.OnClick := ChkHtmlClick;
      ChkWrap.OnClick := ChkWrapClick;
    end;
  finally
    Free;
  end;

  // Documento de MDviu.ini [Geral] AbrirExterno (PDF, Office...) associado ao
  // MDviu por engano, ou passado na linha de comando/por LaunchNewMDviuWindow
  // ("Nova janela" num link pra um desses): abre externo (ver
  // TryOpenExternally) e a janela fica sem arquivo, em vez de tentar mostrar.
  if (ParamCount >= 1) and not TryOpenExternally(ParamStr(1)) then
    FCurrentMDPath := ParamStr(1)
  else
    FCurrentMDPath := '';
  FPendingAnchor := ExtractAnchor(FCurrentMDPath);

  // Atalhos (F5, Ctrl+P, Ctrl+Shift+P, Ctrl+O, Alt+Backspace) ficam nas
  // TAction do ActionList1, no .dfm: reconhecidos pelo formulario
  // (Form.IsShortCut), o Vcl.Edge avisa o WebView2 que a tecla foi tratada.
  PopulateStyles;

  // Abertura sem "piscada": ate o documento aparecer, tudo fica na cor de
  // fundo do estilo escolhido. (1) O TEdgeBrowser pinta o fundo com a Color
  // herdada do form (ParentColor) enquanto o WebView2 inicia; (2) a variavel
  // WEBVIEW2_DEFAULT_BACKGROUND_COLOR (AARRGGBB, lida pelo WebView2 ao ser
  // criado) evita o quadro branco inicial. O resto (cor depois de criado e
  // esquema claro/escuro) fica em ApplyPageColors.
  StylePageColors(ReadWebFile('styles\' + FCurrentStyleName + '.css'), IsDark, PageColor);
  Color := PageColor;
  SetEnvironmentVariable('WEBVIEW2_DEFAULT_BACKGROUND_COLOR',
    PChar(Format('FF%.2x%.2x%.2x', [GetRValue(PageColor), GetGValue(PageColor), GetBValue(PageColor)])));

  EdgeBrowser1.CreateWebView;
end;

// Cor de fundo do WebView2 (mostrada antes de a pagina pintar), conforme o
// estilo atual, e esquema de cor fixo em claro. Sem isso, com o Windows em
// tema escuro o Chromium mostra um fundo preto (#121212) antes do documento.
procedure TFormMain.ApplyPageColors;
var
  IsDark: Boolean;
  PageColor: TColor;
  Controller2: ICoreWebView2Controller2;
  WebView13: ICoreWebView2_13;
  Profile: ICoreWebView2Profile;
  BgColor: COREWEBVIEW2_COLOR;
begin
  StylePageColors(ReadWebFile('styles\' + FCurrentStyleName + '.css'), IsDark, PageColor);
  Color := PageColor;

  if Supports(EdgeBrowser1.ControllerInterface, ICoreWebView2Controller2, Controller2) then
  begin
    BgColor.A := 255;
    BgColor.R := GetRValue(PageColor);
    BgColor.G := GetGValue(PageColor);
    BgColor.B := GetBValue(PageColor);
    Controller2.Set_DefaultBackgroundColor(BgColor);
  end;

  // Esquema sempre CLARO, mesmo em estilo escuro: no esquema escuro o
  // Chromium pinta a pagina em branco inicial (about:blank) com o #121212
  // dele, ignorando o DefaultBackgroundColor; no claro ela fica sem fundo
  // e aparece a cor acima. As cores do documento vem do CSS do estilo
  // (nenhum usa prefers-color-scheme), entao o estilo escuro continua escuro.
  if Supports(EdgeBrowser1.DefaultInterface, ICoreWebView2_13, WebView13) and
    (WebView13.Get_Profile(Profile) = S_OK) and (Profile <> nil) then
    Profile.Set_PreferredColorScheme(COREWEBVIEW2_PREFERRED_COLOR_SCHEME_LIGHT);
end;

procedure TFormMain.FormDestroy(Sender: TObject);
begin
  FStyleFileNames.Free;
  FHistory.Free;
end;

// Le web\styles\*.css e preenche a combo. Cada arquivo novo colocado nessa
// pasta vira uma opcao automaticamente, sem precisar recompilar.
procedure TFormMain.PopulateStyles;
var
  Files: TArray<string>;
  FileName, ActualName, DisplayName: string;
  DefaultIndex: Integer;
begin
  ComboStyles.Items.BeginUpdate;
  try
    ComboStyles.Items.Clear;
    FStyleFileNames.Clear;
    if TDirectory.Exists(FStylesFolder) then
    begin
      Files := TDirectory.GetFiles(FStylesFolder, '*.css');
      TArray.Sort<string>(Files);
      for FileName in Files do
      begin
        ActualName := TPath.GetFileNameWithoutExtension(FileName);
        DisplayName := ActualName;
        if EndsText(DEFAULT_STYLE_SUFFIX, ActualName) then
          DisplayName := Copy(ActualName, 1, Length(ActualName) - Length(DEFAULT_STYLE_SUFFIX));

        ComboStyles.Items.Add(DisplayName);
        FStyleFileNames.Add(ActualName);
      end;
    end;
  finally
    ComboStyles.Items.EndUpdate;
  end;

  // Estilo padrao ao abrir, em ordem de prioridade:
  // 1. MDviu.ini [Geral] EstiloPadrao (nome como aparece na combo) — sobrepoe
  //    o sufixo "_DEF" do nome do arquivo, se os dois existirem.
  // 2. Arquivo cujo nome TEM o sufixo "_DEF" (ex.: "Claro_DEF.css") — so uma
  //    referencia, nao e mais obrigatorio ter um.
  // 3. Sem nenhum dos dois, o primeiro em ordem alfabetica.
  DefaultIndex := -1;

  if FEstiloPadrao <> '' then
    for var I := 0 to ComboStyles.Items.Count - 1 do
      if SameText(ComboStyles.Items[I], FEstiloPadrao) then
      begin
        DefaultIndex := I;
        Break;
      end;

  if DefaultIndex < 0 then
    for var I := 0 to FStyleFileNames.Count - 1 do
      if EndsText(DEFAULT_STYLE_SUFFIX, FStyleFileNames[I]) then
      begin
        DefaultIndex := I;
        Break;
      end;

  if (DefaultIndex < 0) and (FStyleFileNames.Count > 0) then
    DefaultIndex := 0;

  if DefaultIndex >= 0 then
  begin
    ComboStyles.ItemIndex := DefaultIndex;
    FCurrentStyleName := FStyleFileNames[DefaultIndex];
  end;
end;

procedure TFormMain.ComboStylesChange(Sender: TObject);
begin
  if ComboStyles.ItemIndex < 0 then
    Exit;
  FCurrentStyleName := FStyleFileNames[ComboStyles.ItemIndex];
  ApplyPageColors;
  RenderCurrentFile;
end;

procedure TFormMain.ChkHtmlClick(Sender: TObject);
begin
  RenderCurrentFile; // so re-renderiza o arquivo atual com o novo estado do HTML cru
end;

// Checkbox "Quebra" (desligada por padrao): so troca uma classe no <body> via
// JS (ver script.js/setCodeWrap) — nao precisa re-renderizar o arquivo, a
// classe sobrevive sozinha a troca de estilo e a abertura de outro arquivo.
procedure TFormMain.ChkWrapClick(Sender: TObject);
begin
  EdgeBrowser1.ExecuteScript('setCodeWrap(' + IfThen(ChkWrap.Checked, 'true', 'false') +
    '); closeIndex();');
end;

// Checkbox "Janela" — so guarda a preferencia (lida direto em
// OpenRelatedMdFile), nao muda nada na tela por si so; fecha o indice de
// qualquer forma, igual as outras caixinhas da barra.
procedure TFormMain.ChkNewWindowClick(Sender: TObject);
begin
  EdgeBrowser1.ExecuteScript('closeIndex();');
end;

// Os checkboxes da barra sao so a caixinha; o texto e um TLabel ao lado (com
// fonte menor, o texto do proprio TCheckBox desalinhava da caixa). Clicar no
// texto marca/desmarca a caixa, como no checkbox comum (o OnClick dela roda).
procedure TFormMain.LblCheckClick(Sender: TObject);
begin
  if Sender = LblNewWindow then
    ChkNewWindow.Checked := not ChkNewWindow.Checked
  else if Sender = LblHtml then
    ChkHtml.Checked := not ChkHtml.Checked
  else if Sender = LblWrap then
    ChkWrap.Checked := not ChkWrap.Checked;
end;

function TFormMain.ReadWebFile(const AFileName: string): string;
var
  FullPath: string;
begin
  FullPath := FWebFolder + AFileName;
  if TFile.Exists(FullPath) then
    Result := TFile.ReadAllText(FullPath)
  else
    Result := '';
end;

procedure TFormMain.BuildShellAndNavigate;
var
  MarkdownItJs, HljsJs, ScriptJs, Shell: string;
  HljsLightCss, HljsDarkCss, UserCss, IndexCss: string;
begin
  // Protecao: um "</script" literal dentro do JS embutido fecharia a tag mais cedo.
  MarkdownItJs := StringReplace(ReadWebFile('lib\markdown-it.min.js'), '</script',
    '<\/script', [rfReplaceAll, rfIgnoreCase]);
  HljsJs := StringReplace(ReadWebFile('lib\highlight.min.js'), '</script',
    '<\/script', [rfReplaceAll, rfIgnoreCase]);
  ScriptJs := StringReplace(ReadWebFile('lib\script.js'), '</script', '<\/script',
    [rfReplaceAll, rfIgnoreCase]);
  // MDviu.ini [Geral] DestaqueSintaxe=0 desliga o destaque sem recompilar —
  // so mexe no JS embutido se vier False; default (True) deixa a constante
  // ENABLE_SYNTAX_HIGHLIGHT do script.js como esta.
  if not FDestaqueSintaxe then
    ScriptJs := StringReplace(ScriptJs, 'const ENABLE_SYNTAX_HIGHLIGHT = true;',
      'const ENABLE_SYNTAX_HIGHLIGHT = false;', []);
  // Mesma ideia, pra MDviu.ini [Mermaid] Ativo=0 — bloco ```mermaid continua
  // mostrado como codigo (lib\mermaid.min.js nem chega a ser lido do disco,
  // ver RenderCurrentFile).
  if not FMermaidAtivo then
    ScriptJs := StringReplace(ScriptJs, 'const ENABLE_MERMAID = true;',
      'const ENABLE_MERMAID = false;', []);
  // Mesma protecao, so que pra "</style" (tema de highlight.js, ver script.js/setStyle).
  HljsLightCss := StringReplace(ReadWebFile('lib\highlight-light.min.css'), '</style',
    '<\/style', [rfReplaceAll, rfIgnoreCase]);
  HljsDarkCss := StringReplace(ReadWebFile('lib\highlight-dark.min.css'), '</style',
    '<\/style', [rfReplaceAll, rfIgnoreCase]);
  // Visual fixo do indice (botao "Indice"/Ctrl+I) — nao depende do estilo
  // escolhido na combo, por isso fica em lib\, nao em styles\ (ver MDviu.md).
  IndexCss := StringReplace(ReadWebFile('lib\index.css'), '</style',
    '<\/style', [rfReplaceAll, rfIgnoreCase]);
  // CSS do estilo atual ja na pagina inicial: a primeira pintura sai com o
  // fundo certo (setStyle() depois so substitui pelo mesmo conteudo).
  UserCss := StringReplace(ReadWebFile('styles\' + FCurrentStyleName + '.css'), '</style',
    '<\/style', [rfReplaceAll, rfIgnoreCase]);

  Shell :=
    '<!DOCTYPE html>' +
    '<html lang="pt-BR"><head><meta charset="UTF-8"><title>MDviu</title>' +
    '<style id="user-style">' + UserCss + '</style>' +
    '<style id="hljs-light-theme">' + HljsLightCss + '</style>' +
    '<style id="hljs-dark-theme">' + HljsDarkCss + '</style>' +
    '<style id="index-style">' + IndexCss + '</style>' +
    '</head><body>' +
    '<div id="content"></div>' +
    '<script>' + MarkdownItJs + '</script>' +
    '<script>' + HljsJs + '</script>' +
    '<script>' + ScriptJs + '</script>' +
    '</body></html>';

  EdgeBrowser1.NavigateToString(Shell);
end;

// Imagem com caminho relativo (![alt](foo.jpg)) nao carrega sozinha depois de
// NavigateToString — o WebView2 nao tem "pasta atual" de disco pra resolver
// contra (tentativa anterior com host virtual esbarrou na origem opaca que
// NavigateToString da a pagina, que bloqueia os pedidos de rede do host
// mapeado). Solucao mais simples e robusta: o proprio Delphi le a imagem do
// disco e embute como data: URI (base64) direto no texto do .md antes de
// mandar pro JS — nao depende de rede, CORS ou origem nenhuma.
function TFormMain.ImageToDataUri(const AImgPath: string): string;
var
  Decoded, FullPath, Mime: string;
  Bytes: TBytes;
  Encoder: TBase64Encoding;
begin
  Result := '';
  Decoded := TNetEncoding.URL.Decode(AImgPath);

  if TPath.IsPathRooted(Decoded) then
    FullPath := Decoded
  else
    FullPath := TPath.GetFullPath(TPath.Combine(ExtractFilePath(FCurrentMDPath), Decoded));

  if not TFile.Exists(FullPath) then
    Exit;

  Mime := ImageMimeType(LowerCase(ExtractFileExt(FullPath)));
  if Mime = '' then
    Exit; // extensao desconhecida — deixa o <img> como estava (vai so nao carregar)

  Bytes := TFile.ReadAllBytes(FullPath);

  // TNetEncoding.Base64 default quebra linha a cada 76 chars (estilo MIME) —
  // isso dentro de "data:...;base64,XXX" quebraria a sintaxe do markdown-it
  // (destino de link/imagem nao pode ter quebra de linha). CharsPerLine=0 = sem quebra.
  Encoder := TBase64Encoding.Create(0);
  try
    Result := 'data:' + Mime + ';base64,' + Encoder.EncodeBytesToString(Bytes);
  finally
    Encoder.Free;
  end;
end;

function TFormMain.ImageMatchEvaluator(const AMatch: TMatch): string;
var
  UrlPart, DataUri: string;
begin
  UrlPart := AMatch.Groups[2].Value;
  // ja e absoluto (http(s)://, data:, etc.) — nao mexe
  if TRegEx.IsMatch(UrlPart, '^[a-zA-Z][a-zA-Z0-9+.-]*:') or UrlPart.StartsWith('//') then
    Exit(AMatch.Value);

  DataUri := ImageToDataUri(UrlPart);
  if DataUri = '' then
    Exit(AMatch.Value); // arquivo nao encontrado ou extensao desconhecida

  Result := AMatch.Groups[1].Value + DataUri + AMatch.Groups[3].Value;
end;

function TFormMain.InlineLocalImages(const AMdText: string): string;
begin
  Result := TRegEx.Replace(AMdText, '(!\[[^\]]*\]\()([^)\s]+)(\))', ImageMatchEvaluator);
end;

procedure TFormMain.RenderCurrentFile(AIsBack: Boolean);
var
  MdText, FileName, Css, Lang, MermaidCss, KatexCss: string;
begin
  try
    // Tem que capturar a posicao de rolagem ANTES de trocar o CSS — setStyle
    // muda tamanhos/espacamentos na hora, no conteudo ainda antigo; capturar
    // depois mediria o conteudo errado (CSS novo com texto velho).
    EdgeBrowser1.ExecuteScript('prepareScrollAnchor(' + JsStringLiteral(FCurrentMDPath) + ');');

    if FCurrentStyleName <> '' then
      Css := ReadWebFile('styles\' + FCurrentStyleName + '.css')
    else
      Css := '';
    EdgeBrowser1.ExecuteScript('setStyle(' + JsStringLiteral(Css) + ');');

    if FCurrentMDPath = '' then
      Exit;

    if not TFile.Exists(FCurrentMDPath) then
    begin
      ShowMessage('Arquivo nao encontrado: ' + FCurrentMDPath);
      Exit;
    end;

    FileName := ExtractFileName(FCurrentMDPath);

    if ImageMimeType(LowerCase(ExtractFileExt(FCurrentMDPath))) <> '' then
    begin
      // Link direto pra uma imagem (ou "Abrir.../arrastar" nela): em vez de ler
      // os bytes como texto (viraria lixo binario na tela), monta um .md
      // sintetico de uma linha so com a imagem, e reusa o mesmo mecanismo de
      // ![](foo.png) dentro de um .md normal (InlineLocalImages/ImageToDataUri
      // acima) — mesma janela, mesmo "Voltar", como um navegador mostrando uma
      // imagem direto (ver MDviu.md).
      MdText := InlineLocalImages('![' + FileName + '](' + FileName + ')');
      EdgeBrowser1.ExecuteScript('renderMD(' + JsStringLiteral(MdText) + ', ' +
        JsStringLiteral(FileName) + ', false, ' +
        JsStringLiteral(FCurrentMDPath) + ', ' + IfThen(AIsBack, 'true', 'false') + ');');
    end
    else
    begin
      MdText := TFile.ReadAllText(FCurrentMDPath);

      // ".mmd" (fonte de fluxograma Mermaid "pura", sem cercamento nenhum —
      // convencao usada por outras ferramentas Mermaid) — embrulha num
      // cercamento ```mermaid sintetico, pra cair no mesmo mecanismo que ja
      // desenha blocos ```mermaid dentro de um .md comum
      // (ContainsMermaidFence/renderMermaidBlocks mais abaixo). Sem isso,
      // aparecia so como texto corrido (nao bate em nenhuma linguagem de
      // LanguageForExtension), sem desenho nenhum.
      if SameText(ExtractFileExt(FCurrentMDPath), '.mmd') then
        MdText := '```mermaid' + sLineBreak + MdText + sLineBreak + '```';

      // Extensao reconhecida (ver LanguageForExtension) e diferente de .md —
      // trata o arquivo inteiro como codigo-fonte (highlight.js), nao Markdown.
      // Cobre tanto o botao "Abrir..." quanto clicar num link local pra esse
      // arquivo dentro de um .md ja aberto (os dois caem aqui).
      Lang := LanguageForExtension(LowerCase(ExtractFileExt(FCurrentMDPath)));

      // "Dockerfile" nao tem extensao (ExtractFileExt devolve ''), entao
      // LanguageForExtension nunca acha nada pra ele por ali — sem este
      // check, caia no fallback de Markdown (mais abaixo), e uma linha
      // "# comentario" (comum em Dockerfile) virava titulo <h1> por acidente
      // (# tambem e cabecalho no Markdown). A gramatica "dockerfile" ja
      // existe no highlight.js embutido (lib\highlight.min.js).
      if (Lang = '') and SameText(FileName, 'Dockerfile') then
        Lang := 'dockerfile';

      if Lang <> '' then
        EdgeBrowser1.ExecuteScript('renderSource(' + JsStringLiteral(MdText) + ', ' +
          JsStringLiteral(FileName) + ', ' + JsStringLiteral(FCurrentMDPath) + ', ' +
          IfThen(AIsBack, 'true', 'false') + ', ' + JsStringLiteral(Lang) + ');')
      else
      begin
        // Mermaid (```mermaid): lib\mermaid.min.js (~3 MB) NAO fica na Shell
        // (BuildShellAndNavigate) porque estouraria os 2 MB do NavigateToString
        // (ver MDviu.md) — so e lida do disco e injetada por ExecuteScript (sem
        // esse teto) na primeira vez que um arquivo com esse bloco e aberto
        // nesta janela; os demais arquivos continuam abrindo sem esse custo.
        if FMermaidAtivo and ContainsMermaidFence(MdText) and not FMermaidLoaded then
        begin
          EdgeBrowser1.ExecuteScript(ReadWebFile('lib\mermaid.min.js'));
          // Cores personalizadas (lib\mermaid.css, duas secoes por atributo
          // data-mdviu-theme — ver injectMermaidColorsCss em lib\script.js) —
          // so uma vez, junto com a biblioteca; o arquivo nao muda em tempo
          // de execucao, entao nao precisa reler a cada arquivo aberto depois.
          // O 2o argumento (RespeitarEstiloDoDiagrama) decide se um "style"/
          // "classDef"/"linkStyle" explicito do proprio diagrama vence a
          // nossa cor — ver comentario da chave, acima.
          if FMermaidCoresAtivo then
          begin
            MermaidCss := ReadWebFile('lib\mermaid.css');
            if MermaidCss <> '' then
              EdgeBrowser1.ExecuteScript('injectMermaidColorsCss(' +
                JsStringLiteral(MermaidCss) + ', ' +
                IfThen(FMermaidRespeitaEstilo, 'true', 'false') + ');');
          end;
          FMermaidLoaded := True;
        end;

        // Equacao matematica (KaTeX): diferente do Mermaid (pos-processado
        // depois do render, ver renderMermaidBlocks abaixo), o markdown-it
        // reconhece a equacao DURANTE o proprio renderMD — por isso o plugin
        // (registerTexmath, em lib\script.js) precisa estar registrado ANTES
        // da chamada de renderMD logo abaixo, nao depois.
        if FMathAtivo and ContainsMathFence(MdText) and not FMathLoaded then
        begin
          EdgeBrowser1.ExecuteScript(ReadWebFile('lib\katex.min.js'));
          // mhchem (notacao quimica, \ce{...} — ver "Equacoes" em MDviu.md):
          // extensao oficial do KaTeX, registra os macros dela DIRETO no
          // objeto global katex (ver lib\mhchem.min.js) — por isso entra
          // depois do katex.min.js e antes do texmath.js, mas nao precisa de
          // nenhuma chamada extra (texmath so manda o LaTeX cru pro KaTeX).
          EdgeBrowser1.ExecuteScript(ReadWebFile('lib\mhchem.min.js'));
          EdgeBrowser1.ExecuteScript(ReadWebFile('lib\texmath.js'));
          KatexCss := ReadWebFile('lib\katex.css');
          if KatexCss <> '' then
            EdgeBrowser1.ExecuteScript('injectKatexCss(' + JsStringLiteral(KatexCss) + ');');
          EdgeBrowser1.ExecuteScript('registerTexmath();');
          FMathLoaded := True;
        end;

        MdText := InlineLocalImages(MdText);
        EdgeBrowser1.ExecuteScript('renderMD(' + JsStringLiteral(MdText) + ', ' +
          JsStringLiteral(FileName) + ', ' + IfThen(ChkHtml.Checked, 'true', 'false') + ', ' +
          JsStringLiteral(FCurrentMDPath) + ', ' + IfThen(AIsBack, 'true', 'false') + ');');

        // Chamada sempre que o Mermaid estiver ligado (so faz algo se achar bloco
        // pra desenhar E a biblioteca ja estiver carregada — ver renderMermaidBlocks
        // em lib\script.js); sem isso, mesmo com a biblioteca pronta, o fluxograma
        // ficaria so no bloco de codigo de fallback que o highlight() desenhou.
        if FMermaidAtivo then
          EdgeBrowser1.ExecuteScript('renderMermaidBlocks();');
      end;
    end;

    // Link tipo "outro.md#secao": depois de renderizar o arquivo novo (que ja
    // rolou pro topo), rola ate o titulo com esse id — igual a ancora #secao
    // faz na mesma pagina, so que cruzando arquivo.
    if FPendingAnchor <> '' then
    begin
      EdgeBrowser1.ExecuteScript('var __el = document.getElementById(' +
        JsStringLiteral(FPendingAnchor) + '); if (__el) __el.scrollIntoView();');
      FPendingAnchor := '';
    end;

    // Nome do programa e caminho completo do arquivo aberto.
    Caption := 'MDviu - ' + FCurrentMDPath;

    // Sem isso o foco fica no ultimo controle da toolbar (ex.: combo de
    // estilo, primeiro TabStop criado) em vez do conteudo exibido.
    EdgeBrowser1.SetFocus;
  except
    on E: Exception do
      ShowMessage('Erro ao exibir o arquivo: ' + E.Message);
  end;
end;

procedure TFormMain.EdgeBrowser1CreateWebViewCompleted(Sender: TCustomEdgeBrowser;
  AResult: HResult);
begin
  if Succeeded(AResult) then
  begin
    ApplyPageColors;
    BuildShellAndNavigate;
  end
  else
    ShowMessage('Nao foi possivel iniciar o WebView2 (erro ' + IntToHex(AResult, 8) + ').');
end;

procedure TFormMain.EdgeBrowser1NavigationCompleted(Sender: TCustomEdgeBrowser;
  IsSuccess: Boolean; WebErrorStatus: COREWEBVIEW2_WEB_ERROR_STATUS);
begin
  if IsSuccess then
    RenderCurrentFile;
end;

// Link externo (http/https) — sempre abre no navegador padrao do Windows,
// nunca dentro do MDviu. Disparado tanto por um <a target=_blank> (link do
// Markdown, marcado assim pelo script.js) quanto por window.open() chamado
// na mao (clique num link "externo" de dentro de um fluxograma Mermaid, ver
// listener de "click" em lib\script.js) — os dois caem aqui igual.
procedure TFormMain.EdgeBrowser1NewWindowRequested(Sender: TCustomEdgeBrowser;
  Args: TNewWindowRequestedEventArgs);
var
  UriPtr: PWideChar;
  Uri: string;
begin
  Args.ArgsInterface.Get_uri(UriPtr);
  Uri := UriPtr;
  Args.ArgsInterface.Set_Handled(1);
  ShellExecute(0, 'open', PChar(Uri), nil, nil, SW_SHOWNORMAL);
end;

// Mensagens vindas do script.js (window.chrome.webview.postMessage): clique
// num link interno pra outro arquivo ("href"), pedido de copiar um bloco
// de codigo pra area de transferencia ("copyText" — fallback de
// copyCodeBlock() quando navigator.clipboard falha nessa origem "opaca" do
// NavigateToString, ver comentario em lib\script.js) ou arquivo arrastado
// pra janela ("dropFile" — o arquivo vem junto como objeto adicional, ver
// DroppedFilePath).
procedure TFormMain.EdgeBrowser1WebMessageReceived(Sender: TCustomEdgeBrowser;
  Args: TWebMessageReceivedEventArgs);
var
  MsgPtr: PWideChar;
  JsonVal: TJSONValue;
  Href, CopyText, DroppedPath: string;
  IsDrop: Boolean;
begin
  if Args.ArgsInterface.TryGetWebMessageAsString(MsgPtr) <> S_OK then
    Exit;

  JsonVal := TJSONObject.ParseJSONValue(string(MsgPtr));
  if JsonVal = nil then
    Exit;
  try
    if not (JsonVal is TJSONObject) then
      Exit;
    if TJSONObject(JsonVal).TryGetValue<string>('href', Href) then
      OpenRelatedMdFile(Href)
    else if TJSONObject(JsonVal).TryGetValue<string>('copyText', CopyText) then
      Clipboard.AsText := CopyText
    else if TJSONObject(JsonVal).TryGetValue<Boolean>('dropFile', IsDrop) and IsDrop then
    begin
      DroppedPath := DroppedFilePath(Args);
      if DroppedPath <> '' then
        OpenFile(DroppedPath);
    end;
  finally
    JsonVal.Free;
  end;
end;

// Caminho completo do arquivo arrastado pra janela. O JS nao enxerga o
// caminho (so nome/conteudo), mas o WebView2 entrega o File mandado por
// postMessageWithAdditionalObjects como ICoreWebView2File, que tem o Path.
// Vazio se o runtime do WebView2 for antigo demais pra isso ou nao vier arquivo.
function TFormMain.DroppedFilePath(Args: TWebMessageReceivedEventArgs): string;
var
  Args2: ICoreWebView2WebMessageReceivedEventArgs2;
  Objects: ICoreWebView2ObjectCollectionView;
  Count: SYSUINT;
  Obj: IUnknown;
  WebFile: ICoreWebView2File;
  PathPtr: PWideChar;
begin
  Result := '';
  if not Supports(Args.ArgsInterface, ICoreWebView2WebMessageReceivedEventArgs2, Args2) then
    Exit;
  if (Args2.Get_additionalObjects(Objects) <> S_OK) or (Objects = nil) then
    Exit;
  if (Objects.Get_Count(Count) <> S_OK) or (Count = 0) then
    Exit;
  if Objects.GetValueAtIndex(0, Obj) <> S_OK then
    Exit;
  if not Supports(Obj, ICoreWebView2File, WebFile) then
    Exit;
  if WebFile.Get_Path(PathPtr) = S_OK then
  begin
    Result := PathPtr;
    CoTaskMemFree(PathPtr);
  end;
end;

// Documento (link direto num .md, "Abrir...", arrastar-e-soltar, ou
// associacao de arquivo/linha de comando) de um tipo que o WebView2 aqui
// NUNCA vai conseguir mostrar (so usa NavigateToString com o HTML proprio,
// nunca navega pro arquivo de verdade) — PDF, Office, ODF etc., configuravel
// em MDviu.ini [Geral] AbrirExterno (lista de extensoes separada por
// virgula, com o ponto, ex.: ".pdf,.docx,.xlsx"). Sem este tratamento,
// cairia no fallback de extensao desconhecida (ler como texto e renderizar
// como Markdown), virando tela de lixo (bytes binarios "decodificados").
// Em vez disso, abre no programa padrao do Windows pra aquela extensao,
// seja ele qual for, e NAO mexe no documento atual do MDviu — chamar sempre
// ANTES de tocar em FCurrentMDPath/FHistory, pra essa janela continuar
// mostrando o que ja estava aberto. Devolve True se tratou (lista bateu);
// False pra qualquer extensao fora dela, pra quem chamou seguir o fluxo
// normal.
//
// RISCO DE SEGURANCA — NUNCA colocar extensao executavel/script nessa lista
// (.exe/.com/.bat/.cmd/.ps1/.vbs/.vbe/.js/.wsf/.scr/.msi/.lnk/.hta/.reg
// etc.): ShellExecute com o verbo "open" RODA esses arquivos, nao so abre
// pra visualizar — um link assim num .md de terceiros viraria execucao de
// codigo so de clicar. Por isso, mesmo que o usuario coloque uma dessas no
// INI (por engano ou maldade de quem mexeu no arquivo), a lista fixa
// BlocklistPerigosa abaixo ignora essas extensoes de qualquer jeito.
function TFormMain.TryOpenExternally(const APath: string): Boolean;
const
  BlocklistPerigosa: array[0..15] of string = (
    '.exe', '.com', '.bat', '.cmd', '.ps1', '.vbs', '.vbe', '.js', '.jse',
    '.wsf', '.wsh', '.scr', '.msi', '.lnk', '.hta', '.reg');
var
  Ext, Item: string;
  Lista: TArray<string>;
  I: Integer;
begin
  Result := False;
  Ext := LowerCase(ExtractFileExt(APath));
  if (Ext = '') or (FExtensoesAbrirExterno = '') then
    Exit;

  for I := Low(BlocklistPerigosa) to High(BlocklistPerigosa) do
    if BlocklistPerigosa[I] = Ext then
      Exit;

  Lista := FExtensoesAbrirExterno.Split([',']);
  for Item in Lista do
    if SameText(Trim(Item), Ext) then
    begin
      ShellExecute(0, 'open', PChar(APath), nil, nil, SW_SHOWNORMAL);
      Exit(True);
    end;
end;

// Abre um arquivo na janela atual, empilhando o anterior pro "Voltar" — usado
// pelo botao "Abrir..." e pelo arrastar-e-soltar.
procedure TFormMain.OpenFile(const APath: string);
begin
  if TryOpenExternally(APath) then
    Exit;
  if FCurrentMDPath <> '' then
    FHistory.Add(FCurrentMDPath);
  FCurrentMDPath := APath;
  FPendingAnchor := '';
  ChkHtml.Checked := False; // HTML cru reseta a cada arquivo novo (seguranca)
  RenderCurrentFile;
end;

// Resolve um link relativo pra outro .md (relativo a pasta do arquivo atual) e
// abre — na mesma janela (empilhando o atual pro "Voltar") ou numa nova janela,
// conforme a caixinha "Nova janela".
procedure TFormMain.OpenRelatedMdFile(const AHref: string);
var
  DecodedHref, TargetPath, Anchor: string;
begin
  // O markdown-it codifica a URL do link (ex.: "\" vira "%5C") — decodifica
  // antes de resolver o caminho, senao "..\arquivo.md" nao seria encontrado.
  DecodedHref := TNetEncoding.URL.Decode(AHref);

  // "outro.md#secao": a ancora tem que sair ANTES de resolver/checar o
  // arquivo, senao tenta abrir um arquivo chamado literalmente "outro.md#secao".
  Anchor := ExtractAnchor(DecodedHref);

  if FCurrentMDPath <> '' then
    TargetPath := TPath.GetFullPath(TPath.Combine(ExtractFilePath(FCurrentMDPath), DecodedHref))
  else
    TargetPath := DecodedHref;

  if not TFile.Exists(TargetPath) then
  begin
    ShowMessage('Arquivo nao encontrado: ' + TargetPath);
    Exit;
  end;

  // Documento de MDviu.ini [Geral] AbrirExterno (PDF, Office...) sempre abre
  // externo, mesmo com "Nova janela" marcada — nao faz sentido abrir outro
  // processo do MDviu so pra ele tambem nao conseguir mostrar (ver
  // TryOpenExternally).
  if TryOpenExternally(TargetPath) then
    Exit;

  if ChkNewWindow.Checked then
  begin
    if Anchor <> '' then
      LaunchNewMDviuWindow(TargetPath + '#' + Anchor)
    else
      LaunchNewMDviuWindow(TargetPath);
    Exit;
  end;

  FPendingAnchor := Anchor;

  if FCurrentMDPath <> '' then
    FHistory.Add(FCurrentMDPath);
  FCurrentMDPath := TargetPath;
  ChkHtml.Checked := False; // HTML cru reseta a cada arquivo novo (seguranca)
  RenderCurrentFile;
end;

// Abre outra janela do MDviu (outro processo do mesmo .exe) com o arquivo indicado.
procedure TFormMain.LaunchNewMDviuWindow(const AFilePath: string);
begin
  ShellExecute(0, 'open', PChar(ParamStr(0)), PChar('"' + AFilePath + '"'), nil, SW_SHOWNORMAL);
end;

// Botao "Editar"/Ctrl+E — abre o arquivo atual num editor de texto externo
// (o MDviu so visualiza, nao edita). Usa o EditorPreferido do MDviu.ini se
// configurado (e o arquivo apontado ainda existir); senao usa o editor
// associado a extensao ".txt" do Windows (normalmente o Bloco de Notas) —
// fixo em ".txt", NAO a extensao do arquivo atual, porque um .md pode estar
// associado ao proprio MDviu (ver "Abrir com" no MDviu.md), o que reabriria
// aqui em vez de editar.
procedure TFormMain.OpenInExternalEditor(const AFilePath: string);
var
  EditorPath: string;
  Buf: array[0..MAX_PATH] of Char;
begin
  EditorPath := FEditorPreferido;
  if (EditorPath <> '') and not TFile.Exists(EditorPath) then
    EditorPath := ''; // caminho configurado nao existe mais — cai pro padrao

  if EditorPath = '' then
  begin
    // FindExecutable usa so a extensao do nome pra achar o programa
    // associado no registro — "x.txt" nao precisa existir de verdade.
    FillChar(Buf, SizeOf(Buf), 0);
    if FindExecutable('x.txt', '', Buf) > 32 then
      EditorPath := Buf;
  end;

  if EditorPath = '' then
    EditorPath := 'notepad.exe'; // sempre existe no Windows, resolve pelo PATH

  ShellExecute(0, 'open', PChar(EditorPath), PChar('"' + AFilePath + '"'), nil, SW_SHOWNORMAL);
end;

procedure TFormMain.EdgeBrowser1PrintToPDFCompleted(Sender: TCustomEdgeBrowser;
  ErrorCode: HResult; IsSuccessful: Boolean);
begin
  if IsSuccessful then
    ShowMessage('PDF salvo em: ' + FPdfPath)
  else
    ShowMessage('Falha ao gerar o PDF.');
end;

// F5 / botao "Atualizar" — rele o .md e o style.css direto do disco e manda
// tudo de novo pro WebView2 (sem recarregar a pagina: so reinjeta o conteudo).
procedure TFormMain.ActReloadExecute(Sender: TObject);
begin
  RenderCurrentFile;
end;

// Ctrl+E / botao "Editar" — abre o arquivo atual num editor de texto
// externo (ver OpenInExternalEditor), pra mudancas que o MDviu nao faz.
procedure TFormMain.ActEditExecute(Sender: TObject);
begin
  EdgeBrowser1.ExecuteScript('closeIndex();');

  if FCurrentMDPath = '' then
  begin
    ShowMessage('Nenhum arquivo aberto.');
    Exit;
  end;

  OpenInExternalEditor(FCurrentMDPath);
end;

// Ctrl+P — abre a tela de impressao nativa do navegador (com preview), onde
// "Microsoft Print to PDF" ja aparece como impressora padrao do Windows.
procedure TFormMain.ActPrintExecute(Sender: TObject);
begin
  EdgeBrowser1.ExecuteScript('closeIndex();');
  EdgeBrowser1.ShowPrintUI(TEdgeBrowser.TPrintUIDialogKind.Browser);
end;

// Ctrl+Shift+P — exporta direto pra PDF, sem dialogo, salvando ao lado do .md
// com o mesmo nome (so troca a extensao), mantendo cores de fundo do CSS.
procedure TFormMain.ActExportPdfExecute(Sender: TObject);
var
  Settings: ICoreWebView2PrintSettings;
  PdfPath: string;
begin
  EdgeBrowser1.ExecuteScript('closeIndex();');

  if FCurrentMDPath = '' then
  begin
    ShowMessage('Nenhum arquivo .md aberto.');
    Exit;
  end;

  Settings := EdgeBrowser1.CreatePrintSettings;
  if Settings = nil then
  begin
    ShowMessage('Nao foi possivel criar as configuracoes de impressao.');
    Exit;
  end;

  Settings.Set_ShouldPrintBackgrounds(1);

  // Sem dialogo de "Salvar como" (de proposito, um clique so); so pergunta
  // se o PDF ja existe: Sim substitui, Nao cancela sem gerar nada. Caixa
  // nativa do Windows (botoes no idioma do sistema — o MessageDlg do VCL
  // sai em ingles), com "Nao" como padrao.
  PdfPath := ChangeFileExt(FCurrentMDPath, '.pdf');
  if TFile.Exists(PdfPath) and
    (Application.MessageBox(PChar(ExtractFileName(PdfPath) + ' ja existe. Substituir?'),
      'Salvar PDF', MB_YESNO or MB_ICONQUESTION or MB_DEFBUTTON2) <> IDYES) then
    Exit;

  FPdfPath := PdfPath; // a mensagem de conclusao usa este, nao o arquivo aberto na hora
  EdgeBrowser1.PrintToPDF(PdfPath, Settings);
end;

// Home / botao "Topo" — rola o conteudo de volta pro inicio (util em
// arquivos com indice/sumario no comeco e muitas secoes).
procedure TFormMain.ActScrollTopExecute(Sender: TObject);
begin
  // behavior "smooth" depende da config de animacao do Windows (Chromium
  // respeita "reduzir movimento"/"mostrar animacoes") — sem "behavior" fica
  // sempre instantaneo, igual em qualquer maquina.
  EdgeBrowser1.ExecuteScript('window.scrollTo(0, 0); closeIndex();');
end;

// Ctrl+I / botao "Indice" — mostra um indice dos titulos (h1-h3) do arquivo
// atual, em tela cheia, com navegacao por clique (toggleIndex em
// lib\script.js monta a lista e cuida de abrir/fechar).
procedure TFormMain.ActIndexExecute(Sender: TObject);
begin
  EdgeBrowser1.ExecuteScript('toggleIndex();');
end;

// Botao "Voltar" / Alt+Backspace — reabre o arquivo imediatamente anterior
// (como o "voltar" de um navegador), util navegando entre varios .md ligados
// por link na mesma janela.
procedure TFormMain.ActBackExecute(Sender: TObject);
begin
  EdgeBrowser1.ExecuteScript('closeIndex();');

  if FHistory.Count = 0 then
    Exit;
  FCurrentMDPath := FHistory[FHistory.Count - 1];
  FHistory.Delete(FHistory.Count - 1);
  ChkHtml.Checked := False; // HTML cru reseta a cada arquivo novo (seguranca)
  RenderCurrentFile(True); // "Voltar" restaura a posicao de rolagem de onde estava
end;

// Botao/Ctrl+O — abre o seletor de arquivo nativo do Windows, alternativa ao
// duplo clique (ex.: quando o MDviu ja esta aberto e voce quer trocar de arquivo).
procedure TFormMain.ActOpenExecute(Sender: TObject);
begin
  EdgeBrowser1.ExecuteScript('closeIndex();');

  if not OpenDialog1.Execute(Handle) then
    Exit;

  OpenFile(OpenDialog1.FileName);
end;

end.
