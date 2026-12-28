// MDviu (Delphi) — logica de renderizacao dentro do WebView2.
// O Delphi chama renderMD() e setStyle() via ExecuteScript a cada carga e a cada F5
// (ele le o .md e o style.css direto do disco e injeta aqui, sem passar por rede/cache).

const contentEl = document.getElementById("content");

// Flag unica pra desligar o highlight de bloco de codigo se precisar (sem
// interface pra isso por enquanto — so trocar aqui e recompilar).
const ENABLE_SYNTAX_HIGHLIGHT = true;

// Liga/desliga o fluxograma Mermaid (```mermaid) — controlada pelo MDviu.ini
// [Geral] Mermaid (ver BuildShellAndNavigate em uMain.pas, que troca "true"
// por "false" aqui se desligado). Desligado ou com erro no fluxograma, o
// bloco continua mostrado como codigo (ver highlight() e renderMermaidBlocks
// mais abaixo) — nunca quebra a pagina.
const ENABLE_MERMAID = true;

// Botao "Copiar" de cada bloco de codigo (ver addCopyButtons abaixo) — estilo
// proprio, injetado aqui mesmo (nao depende de mexer nos 3 CSS do projeto).
// Fundo escuro semi-transparente funciona em cima de qualquer <pre>, claro
// ou escuro; so aparece no hover do bloco.
(function injectCopyButtonStyle() {
    const style = document.createElement("style");
    style.textContent =
        "pre{position:relative}" +
        ".mdviu-copy-btn{position:absolute;top:.5em;right:.5em;padding:.2em .6em;" +
        "font-size:.75em;font-family:\"Segoe UI\",Calibri,Arial,sans-serif;color:#fff;" +
        "background:rgba(0,0,0,.55);border:1px solid rgba(255,255,255,.3);border-radius:3px;" +
        "cursor:pointer;opacity:0;transition:opacity .15s ease}" +
        // :focus-visible (nao :focus): visivel com foco de TECLADO (Tab); o
        // foco que sobra do clique nao prende o botao na tela sem o mouse.
        "pre:hover .mdviu-copy-btn,.mdviu-copy-btn:focus-visible{opacity:1}" +
        ".mdviu-copy-btn:hover{background:rgba(0,0,0,.75)}" +
        // Fluxograma Mermaid renderizado (ver renderMermaidBlocks abaixo):
        // centralizado, com rolagem horizontal propria se for mais largo que
        // a tela (em vez de estourar o layout da pagina).
        ".mdviu-mermaid-rendered{text-align:center;overflow-x:auto;margin:1em 0}" +
        ".mdviu-mermaid-rendered svg{max-width:100%}" +
        // Dica do "click <id> \"destino\" \"dica\"" (ver MDviu.md): o proprio
        // Mermaid cria essa <div> (classe "mermaidTooltip") e a mostra/esconde
        // no mouseover/mouseout, mas gera a regra de estilo dela PRESA ao id
        // unico do diagrama (#mdviu-mermaid-N div.mermaidTooltip{...}) — so que
        // a <div> fica solta no <body>, fora desse escopo, entao aquela regra
        // nunca bate e a dica sai sem caixa nenhuma (testado). Regra fixa aqui
        // (sem escopo de id, vale pra qualquer diagrama) com as MESMAS cores
        // que o Mermaid usaria — so repete o que ja seria o visual dele.
        ".mermaidTooltip{position:absolute;text-align:center;max-width:200px;" +
        "padding:4px 8px;font-family:\"Segoe UI\",Calibri,Arial,sans-serif;" +
        "font-size:12px;color:#333;background:#f9ffec;border:1px solid #aaaa33;" +
        "border-radius:3px;pointer-events:none;z-index:100}" +
        // Equacao em bloco (texmath, ver registerTexmath): <section> so
        // existe no documento por causa disso (markdown-it/renderSource nao
        // geram essa tag pra mais nada) — centraliza e da respiro vertical
        // igual o fluxograma Mermaid, em vez de ficar colada no paragrafo.
        "#content section{text-align:center;margin:1em 0;overflow-x:auto}" +
        "#content section.eqno{text-align:left}";
    document.head.appendChild(style);
})();

function escapeHtml(s) {
    return s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
}

// Bloco de codigo fallback pro ```mermaid — igual a um bloco comum (mesmo
// highlight de "nao reconhecido"), so com o texto original guardado em
// data-mermaid-src (encodeURIComponent: sem aspas/</>/& que precisariam de
// escape no atributo) pra renderMermaidBlocks() achar depois.
function mermaidFallbackHtml(code) {
    return '<pre class="mdviu-mermaid" data-mermaid-src="' + encodeURIComponent(code) + '">' +
        "<code>" + escapeHtml(code) + "</code></pre>";
}

const md = window.markdownit({
    html: false,
    linkify: true,
    // quebra de linha simples (sem linha em branco) vira <br> — nao e o padrao
    // CommonMark (que ignora e junta num so fluxo), mas e como o usuario escreve.
    breaks: true,
    // Bloco de codigo (```lang) colorido via highlight.js (lib/highlight.min.js,
    // todas as linguagens). Retornar "" cai no escape padrao do markdown-it
    // (linguagem nao reconhecida, ou highlight desligado pela flag acima).
    highlight: function (code, lang) {
        // ```mermaid vira um bloco de codigo normal (fallback), com o texto
        // original guardado em data-mermaid-src — renderMermaidBlocks() troca
        // pelo desenho depois, so se a biblioteca estiver carregada (ver
        // RenderCurrentFile em uMain.pas). Desligado pelo INI ou erro no
        // fluxograma: fica nesse fallback mesmo, igual a um bloco comum.
        if (ENABLE_MERMAID && lang === "mermaid") {
            return mermaidFallbackHtml(code);
        }
        if (!ENABLE_SYNTAX_HIGHLIGHT || !lang || !window.hljs || !window.hljs.getLanguage(lang)) {
            return "";
        }
        try {
            // Classe "hljs" no <code> (nao no <pre>) — e o que os temas da
            // propria lib esperam (ex.: "pre code.hljs{...}" no CSS do tema).
            return '<pre><code class="hljs">' +
                window.hljs.highlight(code, { language: lang, ignoreIllegals: true }).value +
                "</code></pre>";
        } catch (e) {
            return "";
        }
    },
});

// Quebras de linha em branco seguidas: o Markdown padrao ignora — 1 linha em
// branco ou 10 dao o mesmo paragrafo. Aqui, cada linha em branco ALEM da
// primeira vira um paragrafo vazio forcado (so um espaco invisivel "&nbsp;",
// pra nao depender de HTML cru/da caixa "HTML"). Nao mexe dentro de blocos de
// codigo (```/~~~) — la, linha em branco e conteudo literal.
// Quebras CRLF (Windows) viram LF antes, senao a regra nao acha a sequencia;
// linha so com espacos/tabs conta como em branco (o Markdown ja trata assim).
function expandBlankLines(text) {
    const FENCE_RE = /(^ {0,3}(?:`{3,}|~{3,}).*$[\s\S]*?^ {0,3}(?:`{3,}|~{3,})[ \t]*$)/gm;
    return text
        .replace(/\r\n?/g, "\n")
        .split(FENCE_RE)
        .map((part, i) => {
            if (i % 2 === 1) return part; // bloco de codigo capturado — nao mexe
            return part
                .replace(/^[ \t]+$/gm, "")
                .replace(/\n{3,}/g, (match) => "\n\n" + "&nbsp;\n\n".repeat(match.length - 2));
        })
        .join("");
}

// Destaque de texto (<mark>), duas sintaxes aceitas: "==texto==" (nao existe
// no markdown-it nativo) e a tag HTML literal "<mark>texto</mark>" (precisa
// de regra propria porque "html: false" acima desliga HTML cru em geral —
// aqui so reconhecemos essas duas tags especificas, o resto continua escapado).
function markDelimTokenize(state, silent) {
    if (silent) return false;
    const start = state.pos;
    if (state.src.charCodeAt(start) !== 0x3d /* = */) return false;
    if (state.src.charCodeAt(start + 1) !== 0x3d) return false;

    const scanned = state.scanDelims(start, true);
    let len = scanned.length;
    if (len < 2) return false;

    let token;
    if (len % 2) {
        token = state.push("text", "", 0);
        token.content = "=";
        len -= 1;
    }
    // Cada marcador "==" vira seu PROPRIO token de texto (nao acumula em
    // state.pending): e assim que o markdown-it localiza, no postprocess,
    // o token exato que vira mark_open/mark_close sem apagar o texto entre eles.
    for (let i = 0; i < len; i += 2) {
        token = state.push("text", "", 0);
        token.content = "==";
        state.delimiters.push({
            marker: 0x3d,
            length: 0,
            jump: i,
            token: state.tokens.length - 1,
            end: -1,
            open: scanned.can_open,
            close: scanned.can_close,
        });
    }
    state.pos += scanned.length;
    return true;
}

function markDelimPostprocess(state) {
    const delimiters = state.delimiters;
    for (let i = 0; i < delimiters.length; i++) {
        const startDelim = delimiters[i];
        if (startDelim.marker !== 0x3d || startDelim.end === -1) continue;

        const endDelim = delimiters[startDelim.end];
        const openToken = state.tokens[startDelim.token];
        openToken.type = "mark_open";
        openToken.tag = "mark";
        openToken.nesting = 1;
        openToken.markup = "==";
        openToken.content = "";

        const closeToken = state.tokens[endDelim.token];
        closeToken.type = "mark_close";
        closeToken.tag = "mark";
        closeToken.nesting = -1;
        closeToken.markup = "==";
        closeToken.content = "";
    }
}

function markTagTokenize(state, silent) {
    const src = state.src;
    const pos = state.pos;

    if (src.slice(pos, pos + 6) === "<mark>") {
        if (!silent) state.push("mark_open", "mark", 1).markup = "<mark>";
        state.pos += 6;
        return true;
    }
    if (src.slice(pos, pos + 7) === "</mark>") {
        if (!silent) state.push("mark_close", "mark", -1).markup = "</mark>";
        state.pos += 7;
        return true;
    }
    return false;
}

md.inline.ruler.before("emphasis", "mark_delim", markDelimTokenize);
md.inline.ruler.before("emphasis", "mark_tag", markTagTokenize);
md.inline.ruler2.before("emphasis", "mark_delim", markDelimPostprocess);

// Link com protocolo (http(s):, mailto: etc.) = externo; sem protocolo
// (relativo, ex.: "outro.md") = interno, resolvido pelo Delphi. Usado tanto
// pro link do proprio Markdown quanto pro clique dentro de um fluxograma
// Mermaid (ver listener de "click" mais abaixo) — mesma regra pros dois.
function isExternalHref(href) {
    return /^([a-z]+:)?\/\//i.test(href) || /^mailto:/i.test(href);
}

// Classifica cada link como interno ou externo (ver secao 4 do style.css)
const defaultLinkOpen =
    md.renderer.rules.link_open ||
    function (tokens, idx, options, _env, self) {
        return self.renderToken(tokens, idx, options);
    };

md.renderer.rules.link_open = function (tokens, idx, options, env, self) {
    const token = tokens[idx];
    const hrefIndex = token.attrIndex("href");
    const href = hrefIndex >= 0 ? token.attrs[hrefIndex][1] : "";
    const isExternal = isExternalHref(href);

    token.attrJoin("class", isExternal ? "external-link" : "internal-link");
    if (isExternal) {
        // target=_blank sinaliza "nova janela" pro WebView2 (NewWindowRequested),
        // que o Delphi intercepta e sempre abre no navegador padrao do Windows.
        token.attrSet("target", "_blank");
        token.attrSet("rel", "noopener noreferrer");
    }
    return defaultLinkOpen(tokens, idx, options, env, self);
};

// Da um "id" a cada titulo (h1-h6), baseado no proprio texto, para os links
// internos (#ancora) rolarem ate o lugar certo na mesma janela.
const COMBINING_MARKS_RE = new RegExp(
    "[" + String.fromCharCode(0x0300) + "-" + String.fromCharCode(0x036f) + "]", "g"
);

function slugify(text) {
    const noAccents = text.normalize("NFD").replace(COMBINING_MARKS_RE, "");
    return noAccents
        .toLowerCase()
        .trim()
        .replace(/[^a-z0-9\s-]/g, "")
        .replace(/\s+/g, "-");
}

const defaultHeadingOpen =
    md.renderer.rules.heading_open ||
    function (tokens, idx, options, _env, self) {
        return self.renderToken(tokens, idx, options);
    };

md.renderer.rules.heading_open = function (tokens, idx, options, env, self) {
    const inlineToken = tokens[idx + 1];
    const text = inlineToken && inlineToken.type === "inline" ? inlineToken.content : "";
    tokens[idx].attrSet("id", slugify(text));
    return defaultHeadingOpen(tokens, idx, options, env, self);
};

// Posicao de rolagem de cada arquivo ja visitado nesta janela (guardada pelo
// proprio scroll do usuario, continuamente). Arquivo NOVO abre no topo; so o
// "Voltar" restaura onde a rolagem estava — F5/troca de estilo (mesmo arquivo)
// nao mexe em nada, fica onde esta.
const scrollPositions = {};
let currentPath = "";

window.addEventListener("scroll", () => {
    if (currentPath) scrollPositions[currentPath] = window.scrollY;
});

// Trocar de estilo (ou ligar/desligar a caixa "HTML") re-renderiza o MESMO
// arquivo, mas tamanhos/espacamentos mudam (ex.: Compacto) — a posicao em
// pixels de antes nao aponta mais pro mesmo trecho do texto. Em vez de guardar
// um pixel, guarda-se QUAL bloco (paragrafo, titulo, tabela, etc. — filho
// direto de #content) esta encostado no topo da tela, e o quanto ja se rolou
// pra dentro dele; depois do re-render, rola ate esse MESMO bloco (mesmo
// indice — o texto nao muda, so o CSS, entao a ordem dos blocos e identica).
//
// IMPORTANTE: a captura tem que acontecer ANTES do Delphi trocar o CSS
// (setStyle). O Delphi chama prepareScrollAnchor() antes de setStyle(); se a
// captura so acontecesse dentro de renderMD() (chamado depois de setStyle),
// mediria o conteudo ANTIGO ja com o CSS NOVO aplicado — todo encolhido —
// e acharia o bloco errado (foi o bug real: "pulava" pro fim do arquivo).
let pendingScrollAnchor = null;

function captureScrollAnchor() {
    const children = contentEl.children;
    let anchor = null;
    for (let i = 0; i < children.length; i++) {
        const top = children[i].getBoundingClientRect().top;
        if (top <= 1) {
            anchor = { index: i, offset: -top };
        } else {
            break;
        }
    }
    return anchor;
}

function restoreScrollAnchor(anchor) {
    if (!anchor) {
        window.scrollTo(0, 0);
        return;
    }
    const el = contentEl.children[anchor.index];
    if (!el) return;
    const absoluteTop = window.scrollY + el.getBoundingClientRect().top;
    window.scrollTo(0, absoluteTop + anchor.offset);
}

// Chamado pelo Delphi (ExecuteScript) ANTES de setStyle(), so quando vai
// re-renderizar o mesmo arquivo (troca de estilo ou caixa "HTML").
function prepareScrollAnchor(fullPath) {
    pendingScrollAnchor = fullPath === currentPath ? captureScrollAnchor() : null;
}

// Cauda comum a renderMD/renderSource: titulo da janela e rolagem (mesmo
// arquivo re-renderizado -> volta pro bloco de antes; "Voltar" -> posicao
// salva; arquivo novo -> topo). Ver comentario de scrollPositions acima.
function finishRender(fullPath, filename, isBack, anchor) {
    const isSameFile = fullPath === currentPath;
    document.title = "MDviu - " + (filename || "sem nome");
    addCopyButtons();

    if (isSameFile) {
        restoreScrollAnchor(anchor);
    } else if (isBack && scrollPositions[fullPath] !== undefined) {
        window.scrollTo(0, scrollPositions[fullPath]);
    } else {
        window.scrollTo(0, 0);
    }
    currentPath = fullPath || "";
}

// Botao "Copiar" em todo <pre> (bloco de codigo com ou sem highlight — tanto
// faz vir do markdown-it/fence quanto de renderSource()). Copia o TEXTO puro
// (codeEl.textContent ignora as <span> de cor do highlight.js).
// Posicao: dentro da caixa do codigo, afastado da moldura (o padding do
// <pre>, definido em cada CSS de styles\) por metade da espessura dela —
// ou seja, a 1,5x o padding a partir da borda do <pre>. Lido do CSS em
// tempo de execucao, entao acompanha cada estilo sem numero fixo aqui.
function addCopyButtons() {
    contentEl.querySelectorAll("pre").forEach((pre) => {
        const btn = document.createElement("button");
        btn.type = "button";
        btn.className = "mdviu-copy-btn";
        btn.textContent = "Copiar";
        const preStyle = getComputedStyle(pre);
        // +2px em cima: ajuste visual fino, conferido na tela.
        btn.style.top = (parseFloat(preStyle.paddingTop) || 0) * 1.5 + 2 + "px";
        btn.style.right = (parseFloat(preStyle.paddingRight) || 0) * 1.5 + "px";
        btn.addEventListener("click", () => copyCodeBlock(pre, btn));
        pre.appendChild(btn);
        // Mesma largura pra "Copiar" e "Copiado!" (sem a borda esquerda pular
        // no clique): mede o botao com o texto maior, fixa essa largura e
        // volta pro texto normal (centralizado, padrao do <button>).
        btn.textContent = "Copiado!";
        btn.style.width = Math.ceil(btn.getBoundingClientRect().width) + "px";
        btn.textContent = "Copiar";
    });
}

function copyCodeBlock(pre, btn) {
    const codeEl = pre.querySelector("code");
    const text = codeEl ? codeEl.textContent : pre.textContent;

    const onCopied = () => {
        const original = btn.textContent;
        btn.textContent = "Copiado!";
        setTimeout(() => { btn.textContent = original; }, 1500);
    };

    // navigator.clipboard pode falhar na origem "opaca" do NavigateToString
    // (mesmo motivo do fetch() falhando pra imagem via host virtual, ver
    // InlineLocalImages em uMain.pas) — nesse caso cai pro Delphi, que
    // escreve na area de transferencia do Windows direto (Clipboard.AsText).
    if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(text).then(onCopied).catch(() => copyCodeBlockViaDelphi(text, onCopied));
    } else {
        copyCodeBlockViaDelphi(text, onCopied);
    }
}

function copyCodeBlockViaDelphi(text, onCopied) {
    if (window.chrome && window.chrome.webview) {
        window.chrome.webview.postMessage(JSON.stringify({ copyText: text }));
        onCopied();
    }
}

// Indice automatico (botao "Indice"/Ctrl+I, ver ActIndexExecute em uMain.pas):
// varre os titulos (h1-h3) ja renderizados em #content e monta uma lista
// clicavel, em tela cheia, por cima do documento. Visual fixo (tamanho,
// espacamento, sem borda/sublinhado) em lib\index.css, embutido no Shell
// igual aos outros CSS fixos (ver BuildShellAndNavigate em uMain.pas) — so
// DUAS cores vem do CSS do documento: o fundo e a fonte do <body>, aplicadas
// aqui via JS (ver populateIndexList). A barra "INDICE" no topo usa as
// MESMAS duas cores, invertidas (fundo = cor da fonte do documento, texto =
// cor de fundo do documento), pra sempre destacar contra o resto sem precisar
// de uma terceira cor fixa. Fecha ao clicar num item, na barra, com Esc, ou
// automaticamente em qualquer outra acao da barra de ferramentas (ver
// closeIndex() chamado em setStyle() e nos handlers de uMain.pas).

let indexOverlayEl = null;

function buildIndexOverlay() {
    if (indexOverlayEl) return indexOverlayEl;

    indexOverlayEl = document.createElement("div");
    indexOverlayEl.id = "mdviu-index-overlay";

    const bar = document.createElement("div");
    bar.id = "mdviu-index-bar";
    bar.textContent = "ÍNDICE";
    bar.addEventListener("click", closeIndex);

    const list = document.createElement("div");
    list.id = "mdviu-index-list";

    indexOverlayEl.appendChild(bar);
    indexOverlayEl.appendChild(list);
    document.body.appendChild(indexOverlayEl);
    return indexOverlayEl;
}

// Reconstroi a lista a cada abertura, direto do DOM ja renderizado — nao
// guarda nada entre uma renderizacao e outra (F5/trocar de arquivo refazem
// os titulos; o indice sempre reflete o que esta na tela no momento em que
// e aberto, dispensando qualquer cache ou invalidacao).
function populateIndexList() {
    const list = document.getElementById("mdviu-index-list");
    const bar = document.getElementById("mdviu-index-bar");
    list.innerHTML = "";

    // So estas duas cores vem do estilo ativo — o resto do visual do indice
    // e fixo (CSS injetado acima). Barra: mesmas cores, invertidas.
    const bodyStyle = getComputedStyle(document.body);
    const bg = bodyStyle.backgroundColor;
    const fg = bodyStyle.color;
    indexOverlayEl.style.backgroundColor = bg;
    list.style.color = fg;
    bar.style.backgroundColor = fg;
    bar.style.color = bg;

    const headings = contentEl.querySelectorAll("h1, h2, h3");
    if (headings.length === 0) {
        const msg = document.createElement("div");
        msg.textContent = "Nenhum titulo encontrado neste arquivo.";
        list.appendChild(msg);
        return;
    }

    headings.forEach((h) => {
        // Nivel fixo (h1=1, h2=2, h3=3) — indentacao/destaque de cada um
        // ficam no lib\index.css (.mdviu-index-level-1/2/3), nao aqui.
        const level = Number(h.tagName[1]);
        const id = h.id;
        const item = document.createElement("div");
        item.className = "mdviu-index-item mdviu-index-level-" + level;
        item.textContent = h.textContent;
        if (id) {
            item.addEventListener("click", () => {
                closeIndex();
                const target = document.getElementById(id);
                if (target) target.scrollIntoView();
            });
        }
        list.appendChild(item);
    });
}

function indexKeydownHandler(e) {
    if (e.key === "Escape") closeIndex();
}

function openIndex() {
    buildIndexOverlay();
    populateIndexList();
    indexOverlayEl.classList.add("mdviu-index-open");
    document.body.style.overflow = "hidden";
    document.addEventListener("keydown", indexKeydownHandler);
}

// Chamada tambem pelo Delphi (ExecuteScript), direto ou via setStyle(), pra
// fechar o indice a partir de qualquer outra acao da barra de ferramentas.
// Sem indice construido ainda ou ja fechado, nao faz nada.
function closeIndex() {
    if (!indexOverlayEl) return;
    indexOverlayEl.classList.remove("mdviu-index-open");
    document.body.style.overflow = "";
    document.removeEventListener("keydown", indexKeydownHandler);
}

// Chamado pelo Delphi (ExecuteScript) pelo botao "Indice"/Ctrl+I.
function toggleIndex() {
    if (indexOverlayEl && indexOverlayEl.classList.contains("mdviu-index-open")) {
        closeIndex();
    } else {
        openIndex();
    }
}

// Chamado pelo Delphi (ExecuteScript) uma vez so, logo depois de carregar
// lib\katex.min.js/texmath.js, com o texto bruto de lib\katex.css (fontes ja
// embutidas em base64 — ver comentario de MDviu.md sobre isso, NavigateToString
// nao tem "pasta atual" pra resolver url(fonts/...) relativo).
function injectKatexCss(cssText) {
    let katexCssEl = document.getElementById("mdviu-katex-css");
    if (!katexCssEl) {
        katexCssEl = document.createElement("style");
        katexCssEl.id = "mdviu-katex-css";
        document.head.appendChild(katexCssEl);
    }
    katexCssEl.textContent = cssText || "";
}

// Chamado pelo Delphi (ExecuteScript) uma vez so, depois de injetar
// katex.min.js/texmath.js (ver RenderCurrentFile em uMain.pas) e ANTES do
// renderMD que motivou a carga — diferente do Mermaid (pos-processado depois
// do render), o markdown-it reconhece a equacao DURANTE o proprio render,
// entao o plugin tem que estar registrado nele antes dessa chamada.
// "dollars" ($...$/$$...$$) e "brackets" (\(...\)/\[...\]) juntos: cobre as
// duas convencoes mais comuns de IA de chat (ver "Equacoes" em MDviu.md).
// throwOnError:false: formula invalida mostra a mensagem de erro do KaTeX
// em vermelho no lugar, em vez de travar o render (mesmo espirito do
// mermaid.parse() antes do mermaid.render()).
let texmathRegistered = false;

function registerTexmath() {
    if (texmathRegistered) return;
    md.use(texmath, {
        engine: katex,
        delimiters: ["dollars", "brackets"],
        katexOptions: { throwOnError: false },
    });
    texmathRegistered = true;
}

// Chamado pelo Delphi (ExecuteScript) com o texto do .md, o nome do arquivo,
// se a caixinha "HTML" esta marcada (libera HTML cru so pra esta renderizacao —
// o <mark>/==texto== continua funcionando igual, nao depende disso), o caminho
// completo do arquivo (chave da rolagem) e se esta navegacao e um "Voltar".
function renderMD(text, filename, allowHtml, fullPath, isBack) {
    const anchor = pendingScrollAnchor;
    pendingScrollAnchor = null;

    md.set({ html: !!allowHtml });
    contentEl.innerHTML = md.render(expandBlankLines(text));
    finishRender(fullPath, filename, isBack, anchor);
}

// Chamado pelo Delphi (ExecuteScript) uma vez so, logo depois de carregar
// lib\mermaid.min.js, com o texto bruto de lib\mermaid.css (duas secoes,
// [data-mdviu-theme="light"]/[data-mdviu-theme="dark"], com as variaveis CSS
// customizadas tipo --primaryColor, --lineColor etc. — ver esse arquivo) e
// com MDviu.ini [Mermaid] RespeitarEstiloDoDiagrama (ver uMain.pas). So
// injeta um <style> com esse texto e guarda a flag; quem LE as variaveis pra
// montar o CSS de verdade (contra os seletores do SVG do Mermaid) e
// buildMermaidColorCss, chamada a cada desenho por renderMermaidBlocks().
let mermaidRespeitaEstilo = true;

function injectMermaidColorsCss(cssText, respeitaEstiloDoDiagrama) {
    let varsEl = document.getElementById("mdviu-mermaid-vars");
    if (!varsEl) {
        varsEl = document.createElement("style");
        varsEl.id = "mdviu-mermaid-vars";
        document.head.appendChild(varsEl);
    }
    varsEl.textContent = cssText || "";
    mermaidRespeitaEstilo = !!respeitaEstiloDoDiagrama;
}

// Le as variaveis customizadas (--primaryColor, --lineColor etc., injetadas
// por injectMermaidColorsCss a partir de lib\mermaid.css) na secao do tema
// ATUAL (renderMermaidBlocks ja setou o atributo data-mdviu-theme no
// <html>), e devolve o texto do <style> com as regras CSS reais contra o SVG
// do Mermaid. Variavel vazia ou ausente = sem regra pra ela (cor padrao do
// Mermaid, sem forcar nada).
//
// Por que CSS com !important em vez de themeVariables do mermaid.initialize:
// testado na pratica — nos temas prontos ("default"/"dark") o Mermaid SO
// respeita alguns overrides de themeVariables (ex.: lineColor), outros
// (ex.: primaryColor) sao recalculados por dentro e o override e ignorado;
// so o tema "base" respeita todos, mas aí perde todo o visual ja pronto do
// "default"/"dark" nos elementos que o usuario NAO personalizou. CSS com
// !important por cima do SVG ja desenhado funciona igual nos dois temas,
// sem esse efeito colateral.
function buildMermaidColorCss() {
    const root = getComputedStyle(document.documentElement);
    const v = (name) => root.getPropertyValue("--" + name).trim();

    const rules = [];
    const push = (selector, prop, value) => {
        if (value) rules.push(selector + "{" + prop + ":" + value + " !important}");
    };

    // RespeitarEstiloDoDiagrama (MDviu.ini [Mermaid], ver uMain.pas): o
    // Mermaid sempre poe um atributo style="" no rect/circle/polygon/path de
    // cada no e no rect de cada cluster, vazio quando NAO ha "style X ..."
    // explicito no bloco ```mermaid, preenchido quando ha. Juntando esse
    // seletor ao nosso, nossa regra (ainda !important) so pega quem ta vazio
    // — quem o diagrama (seu ou de terceiros) coloriu a mao fica de fora,
    // com a cor que ele mesmo escreveu. "classDef"/":::" nao usa esse
    // atributo, mas ja fica de fora sozinho: o Mermaid gera aquela regra
    // tambem com !important e seletor por id unico do diagrama, que sempre
    // vence o nosso seletor generico em especificidade.
    // RISCO (ver comentario da chave em uMain.pas): isso depende do Mermaid
    // continuar preenchendo esse atributo do jeito de hoje — se parar, o
    // sintoma e cor errada sem aviso nenhum, nao um erro. So cobre fill/
    // stroke de no e de cluster (o que foi testado) — "linkStyle" (linha) e
    // cor de texto de label NAO entram aqui, continuam sempre !important.
    const NS = mermaidRespeitaEstilo ? ':is([style=""],:not([style]))' : "";

    const background = v("background");
    if (background) rules.push(".mdviu-mermaid-rendered{background:" + background + "}");

    // Nos comuns (qualquer forma) — base pras 3 cores principais; os 4
    // overrides por forma (shapeSelectors abaixo) entram DEPOIS no mesmo
    // array, pra ganhar de empate de especificidade CSS (mesmo seletor:
    // classe + tag) quando o usuario configurar as duas coisas.
    const anyShape = [".node rect", ".node circle", ".node ellipse", ".node polygon", ".node path"]
        .map((s) => ".mdviu-mermaid-rendered " + s + NS)
        .join(",");
    push(anyShape, "fill", v("primaryColor"));
    push(anyShape, "stroke", v("primaryBorderColor"));
    push(".mdviu-mermaid-rendered .node .nodeLabel", "color", v("primaryTextColor"));

    push(".mdviu-mermaid-rendered .flowchart-link,.mdviu-mermaid-rendered .edgePath .path",
        "stroke", v("lineColor"));

    const edgeLabelBackground = v("edgeLabelBackground");
    if (edgeLabelBackground) {
        const edgeLabelSel = ".mdviu-mermaid-rendered .edgeLabel," +
            ".mdviu-mermaid-rendered .edgeLabel rect,.mdviu-mermaid-rendered .labelBkg";
        rules.push(edgeLabelSel + "{background-color:" + edgeLabelBackground +
            " !important;fill:" + edgeLabelBackground + " !important}");
    }
    push(".mdviu-mermaid-rendered .edgeLabel", "color", v("edgeLabelTextColor"));

    push(".mdviu-mermaid-rendered .cluster rect" + NS, "fill", v("clusterBkg"));
    push(".mdviu-mermaid-rendered .cluster rect" + NS, "stroke", v("clusterBorder"));
    // Titulo do subgraph: o Mermaid poe a cor explicita de "style X color:..."
    // no proprio <span>/<p> do rotulo (confirmado na pratica), por isso o
    // mesmo NS serve aqui tambem — sem "style" nenhum (ausente ou vazio) por
    // padrao, diferente do rect acima (que sai sempre com style="" mesmo sem
    // customizacao).
    push(".mdviu-mermaid-rendered .cluster-label span" + NS +
        ",.mdviu-mermaid-rendered .cluster-label p" + NS, "color", v("clusterTextColor"));

    // Por forma: so cilindro (path) e circulo (circle) saem isolados de
    // verdade — retangulo/estadio dividem a tag "rect" entre si, e
    // losango/hexagono/sub-rotina dividem "polygon" (ver MDviu.md).
    const shapeSelectors = {
        rect: ".mdviu-mermaid-rendered .node rect" + NS,
        circle: ".mdviu-mermaid-rendered .node circle" + NS,
        polygon: ".mdviu-mermaid-rendered .node polygon" + NS,
        path: ".mdviu-mermaid-rendered .node path" + NS,
    };
    for (const shape in shapeSelectors) {
        push(shapeSelectors[shape], "fill", v(shape + "Fill"));
        push(shapeSelectors[shape], "stroke", v(shape + "Stroke"));
    }

    return rules.join("");
}

// Chamado pelo Delphi (ExecuteScript) depois de todo renderMD(), so se o
// MDviu.ini tiver Mermaid ligado (ver RenderCurrentFile em uMain.pas). Troca
// cada bloco ```mermaid (fallback montado em mermaidFallbackHtml, acima) pelo
// SVG desenhado — se a biblioteca ainda nao foi carregada (nenhum arquivo
// nesta janela teve bloco Mermaid ate agora) ou nao achar nenhum bloco, nao
// faz nada. Erro no fluxograma (texto invalido): o catch deixa o fallback
// como esta, sem quebrar o resto da pagina.
let mermaidDiagramCounter = 0;

function renderMermaidBlocks() {
    if (typeof mermaid === "undefined") return;
    const blocks = contentEl.querySelectorAll("pre.mdviu-mermaid");
    if (blocks.length === 0) return;

    const isDark = getComputedStyle(document.documentElement)
        .getPropertyValue("--mdviu-theme").trim() === "dark";
    // Reinicializa a cada chamada: o tema pode ter mudado desde a ultima vez
    // (troca de estilo, ou outro arquivo aberto depois).
    mermaid.initialize({ startOnLoad: false, theme: isDark ? "dark" : "default" });

    // Espelha o tema atual num atributo (CSS nao consegue usar uma variavel
    // como condicao de seletor) — e o que faz lib\mermaid.css escolher a
    // secao [data-mdviu-theme="light"] ou ="dark" sozinho.
    document.documentElement.setAttribute("data-mdviu-theme", isDark ? "dark" : "light");

    // CSS de cor personalizada: reconstruido toda vez (barato, so texto) pra
    // acompanhar troca de estilo sem precisar o Delphi reenviar nada — ve as
    // variaveis da secao certa de lib\mermaid.css (ja injetadas por
    // injectMermaidColorsCss) atraves do atributo logo acima.
    let styleEl = document.getElementById("mdviu-mermaid-custom-colors");
    if (!styleEl) {
        styleEl = document.createElement("style");
        styleEl.id = "mdviu-mermaid-custom-colors";
        document.head.appendChild(styleEl);
    }
    styleEl.textContent = buildMermaidColorCss();

    blocks.forEach((pre) => {
        const source = decodeURIComponent(pre.dataset.mermaidSrc || "");
        if (!source) return;
        const id = "mdviu-mermaid-" + (mermaidDiagramCounter++);
        // mermaid.render() num texto invalido, alem de rejeitar a Promise,
        // injeta sozinho um SVG de erro ("bomba") solto em document.body —
        // mermaid.parse() rejeita do mesmo jeito mas SEM esse efeito colateral,
        // por isso valida com ele antes. So assim o fallback (bloco de codigo)
        // fica mesmo intacto, sem nada estranho sobrando na pagina.
        mermaid.parse(source).then(() => mermaid.render(id, source)).then((result) => {
            const wrapper = document.createElement("div");
            wrapper.className = "mdviu-mermaid-rendered";
            wrapper.innerHTML = result.svg;
            pre.replaceWith(wrapper);
            if (result.bindFunctions) result.bindFunctions(wrapper);
        }).catch(() => {
            // Fluxograma com erro de sintaxe — mantem o bloco de codigo (fallback).
        });
    });
}

// Chamado pelo Delphi (ExecuteScript) quando o arquivo aberto NAO e .md, mas
// tem extensao reconhecida (uMain.pas/LanguageForExtension) — ex.: abrir um
// .pas direto, ou clicar num link local dentro de um .md que aponta pra um
// .pas. Mostra o arquivo inteiro como UM bloco de codigo (sem passar pelo
// markdown-it — nao faz sentido interpretar "==", "_", tabela etc. dentro de
// codigo-fonte).

// JSON sem quebra de linha (comum em export de API/sistema) vira ilegivel
// numa linha so. JSON.parse/stringify sao nativos do proprio motor JS —
// zero biblioteca nova. JSON invalido: devolve o texto original sem mexer
// (nunca trava a pagina por causa disso).
function prettyPrintJson(text) {
    try {
        return JSON.stringify(JSON.parse(text), null, 2);
    } catch (e) {
        return text;
    }
}

// XML sem quebra de linha (comum em nota fiscal eletronica e troca de dados
// entre sistemas) vira ilegivel igual o JSON acima. DOMParser/XMLSerializer
// sao nativos do proprio navegador (Chromium/WebView2) — zero biblioteca
// nova. XML invalido (erro de parsing): devolve o texto original sem mexer.
//
// Estrategia: 1) faz o navegador analisar e reserializar o XML inteiro
// numa linha so (XMLSerializer) — garante que toda a escapagem de texto/
// atributo (&, <, >, aspas) sai correta, sem eu ter que reimplementar isso
// na mao; 2) so DEPOIS quebra linha/indenta esse resultado (ja valido) por
// cima, com uma regra simples: toda fronteira "tag fechando, tag abrindo"
// (">" seguido de "<") vira quebra de linha, e a profundidade sobe/desce
// conforme abre/fecha tag. "<a>valor</a>" sem tag aninhada dentro fica numa
// linha so (nao quebra entre a tag e o texto) — assim evita indentar demais
// um elemento simples de valor unico.
// LIMITACAO CONHECIDA: um comentario ou CDATA que tenha "><" dentro do
// proprio conteudo pode ganhar uma quebra de linha indevida ali — cosmetico
// (isto e so visualizacao, nunca e gravado de volta no arquivo), aceito
// pela simplicidade do metodo.
function prettyPrintXml(text) {
    let flat;
    try {
        const doc = new DOMParser().parseFromString(text, "application/xml");
        if (doc.querySelector("parsererror")) return text;
        flat = new XMLSerializer().serializeToString(doc);
    } catch (e) {
        return text;
    }

    const lines = flat.replace(/>\s*</g, ">\n<").split("\n");
    const INDENT = "  ";
    let depth = 0;
    const out = [];
    for (const rawLine of lines) {
        const line = rawLine.trim();
        if (line === "") continue;

        const isClosingTag = /^<\//.test(line);
        const isSelfClosing = /\/>$/.test(line) || /^<\?.*\?>$/.test(line) ||
            /^<!--[\s\S]*-->$/.test(line) || /^<!\[CDATA\[[\s\S]*\]\]>$/.test(line);
        // "<tag>valor</tag>" inteiro (sem outra tag dentro) — fica numa linha so.
        const isOpenValueCloseInOne = /^<([a-zA-Z_][\w.-]*)(\s[^>]*)?>[^<]*<\/\1>$/.test(line);

        if (isClosingTag) depth = Math.max(0, depth - 1);
        out.push(INDENT.repeat(depth) + line);
        if (!isClosingTag && !isSelfClosing && !isOpenValueCloseInOne) depth++;
    }
    return out.join("\n");
}

function renderSource(text, filename, fullPath, isBack, lang) {
    const anchor = pendingScrollAnchor;
    pendingScrollAnchor = null;

    if (lang === "json") text = prettyPrintJson(text);
    else if (lang === "xml") text = prettyPrintXml(text);

    if (ENABLE_SYNTAX_HIGHLIGHT && window.hljs && window.hljs.getLanguage(lang)) {
        contentEl.innerHTML = '<pre><code class="hljs">' +
            window.hljs.highlight(text, { language: lang, ignoreIllegals: true }).value +
            "</code></pre>";
    } else {
        contentEl.innerHTML = "<pre><code>" + escapeHtml(text) + "</code></pre>";
    }
    finishRender(fullPath, filename, isBack, anchor);
}

// Chamado pelo Delphi (ExecuteScript) com o conteudo atual do style.css.
// Junto, liga o tema de highlight.js (claro/escuro, lib/highlight-*.min.css,
// embutidos no Shell como <style> separados) que combina com --mdviu-theme
// declarado no proprio style.css — sem precisar editar o style.css em si.
function setStyle(css) {
    document.getElementById("user-style").textContent = css;
    // Troca de estilo muda as duas cores que o indice usa (ver
    // populateIndexList) — em vez de atualizar um indice aberto, so fecha
    // (RenderCurrentFile chama isto pra Abrir, Voltar, Atualizar, trocar
    // estilo e a caixinha "HTML" — cobre todos de um lugar so).
    closeIndex();

    const theme = getComputedStyle(document.documentElement)
        .getPropertyValue("--mdviu-theme")
        .trim();
    const isDark = theme === "dark";
    document.getElementById("hljs-light-theme").disabled = isDark;
    document.getElementById("hljs-dark-theme").disabled = !isDark;
}

// Checkbox "Quebra" (desligada por padrao): liga/desliga quebra de linha
// dentro dos blocos de codigo (ver regra "body.wrap-code pre" em cada CSS de
// estilo). So troca uma classe no <body> — sobrevive a troca de estilo
// (setStyle so troca o <style>) e a abertura de outro arquivo (nenhum dos
// dois recarrega a pagina; so BuildShellAndNavigate faz isso, uma vez so).
function setCodeWrap(enabled) {
    document.body.classList.toggle("wrap-code", enabled);
}

// Arrastar um arquivo pra janela: o preventDefault evita que o navegador
// navegue pro arquivo solto (sairia do MDviu). O caminho real nao e visivel
// pro JS (objeto File so tem nome/conteudo), entao o arquivo vai pro Delphi
// via postMessageWithAdditionalObjects — la ele chega como ICoreWebView2File,
// que tem o caminho completo, e abre igual ao botao "Abrir...". So o primeiro
// arquivo, se vierem varios.
window.addEventListener("dragover", (e) => e.preventDefault());
window.addEventListener("drop", (e) => {
    e.preventDefault();
    const files = e.dataTransfer && e.dataTransfer.files;
    if (!files || files.length === 0) return;
    if (window.chrome && window.chrome.webview && window.chrome.webview.postMessageWithAdditionalObjects) {
        window.chrome.webview.postMessageWithAdditionalObjects(
            JSON.stringify({ dropFile: true }), [files[0]]);
    }
});

// Link interno pra OUTRO arquivo .md (ex.: "[veja](outro.md)"): intercepta o
// clique e avisa o Delphi, que resolve o caminho e decide mesma janela ou nova
// (caixinha "Nova janela"). Ancora pra mesma pagina (#...) o proprio navegador
// ja resolve sozinho, nao precisa de nada daqui.
//
// Tambem cobre o link de um fluxograma Mermaid ("click <id> \"destino\" ..." —
// sintaxe padrao do proprio Mermaid, nao so dos diagramas que o usuario
// escrever): o <a> que ele desenha no SVG usa xlink:href (SVG antigo), nao
// href, e nao ganha a classe "external-link" (essa so o link_open acima
// aplica, pro link do Markdown) — sem ler as duas coisas aqui, o clique nem
// seria interceptado, e o WebView2 navegaria a JANELA INTEIRA pra aquela URL
// (testado: sem isso, "defaultPrevented" fica false e nada do bloco abaixo
// roda). isExternalHref decide interno (abre como .md relativo, igual
// sempre) ou externo (nova janela — mesmo mecanismo do link_open: o Delphi
// intercepta via NewWindowRequested e abre no navegador padrao do Windows).
document.addEventListener("click", (e) => {
    const link = e.target.closest("a");
    if (!link) return;

    const href = link.getAttribute("href") || link.getAttribute("xlink:href") || "";
    if (href === "" || href.charAt(0) === "#") return;
    if (link.classList.contains("external-link")) return;

    e.preventDefault();
    if (isExternalHref(href)) {
        window.open(href, "_blank");
        return;
    }
    if (window.chrome && window.chrome.webview) {
        window.chrome.webview.postMessage(JSON.stringify({ href: href }));
    }
});
