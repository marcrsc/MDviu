# MDviu

#### Visualizador de Markdown leve e customizável via CSS externo.

> **Projeto pessoal, sem suporte.** Feito pra uso próoprio, customizado conforme as 
> preferências do autor — não é um produto. Mesmo compartilhado com a comunidade,
> nao ha nenhum tipo de suporte (ver isenção de responsabilidade na [licenca](LICENSE)).

```
Quem sou...

Programo há mais de 45 anos, do jeito raiz. Comecei com o Basic do NE-Z8000 (ZX-81 Sinclair), 
passei por Assembly Z80 e 6809, Forth, C, C++, Pascal, Visual Basic, ASP, PHP, C#, e outras.
Profissionalmente uso o Delphi (desde a versão 1), Python e JavaScript (não dá para evitar).  
Claro que fui atingido pela IA, inicialmente para gerar pequenos códigos, substituindo o 
suporte do Stack Overflow... Depois o tal "vibe coding". Não considero pejorativo, se usar
direito. Perfeito para pequenos projetos como esse, prototipagem e aprendizado. Mas também, 
se usado com  controle e fundamento, como auxiliar para acelerar projetos maiores. Escrever 
linha por linha de código parece um passado distante (uns 2 anos atrás?), mas saber como seu 
código funciona é essencial. Spec Driven Development e engenharia de software ainda no 
comando.

```

## Indice

- [Visao geral](#visao-geral)
- [Os dois apps deste repositorio](#os-dois-apps-deste-repositorio)
- [Uso](#uso)
- [Estrutura do repositorio](#estrutura-do-repositorio)
- [Licenca](#licenca)
- [Para continuar o projeto](#para-continuar-o-projeto)

## Visao geral

MDviu nasceu de um estudo sobre como fazer um leitor de Markdown rapido de abrir,
com controle total do visual via CSS (como se cada elemento — titulos, tabela,
links, blocos de codigo, destaques, regua horizontal — fosse estilizavel
igual a uma pagina HTML comum). Tambem abre imagem (`.jpg`/`.png`/`.gif`/
`.svg`/`.webp`/`.bmp`) direto, como um navegador, renderiza fluxograma
Mermaid (bloco ` ```mermaid `) com cor personalizavel, e formula matematica
em LaTeX (`$...$`, `\(...\)` etc.). O programa foi desenvolvido com uso de
IA.

O repositorio guarda dois apps:

1. **MDviu_Delphi** — o app de verdade: programa Windows nativo (Delphi +
   WebView2), com duplo clique, associação de arquivo, barra de ferramentas,
   multiplos estilos CSS trocaveis e exportação em PDF.
2. **MDviu_HTML** — protótipo em HTML/CSS/JS puro, sem instalação, usado pra
   desenhar o CSS sem precisar compilar nada.

## Os dois apps deste repositorio

| App | Pasta | Detalhes |
|---|---|---|
| MDviu (Delphi) | [MDviu_Delphi/](MDviu_Delphi/) | [MDviu.md](MDviu_Delphi/MDviu.md) |
| MDviu_HTML (protótipo) | [MDviu_HTML/](MDviu_HTML/) | [MDviu_HTML.md](MDviu_HTML/MDviu_HTML.md) |

## Uso

So pra **rodar** o MDviu (Delphi) ja compilado:

- Windows com o **WebView2 Runtime** instalado (vem por padrao no
  Windows 11; se faltar, o Windows instala sozinho quando necessario).
  Deve funcionar em Windows a partir do 7, nao testado.
- **Compilado só pra Windows 64 bits** — não roda em Windows de 32 bits.
- Estes arquivos juntos, na mesma pasta — todos ja prontos em
  `MDviu_Delphi/` no repositorio, inclusive o `.exe` ja compilado (unica
  excecao versionada ao `*.exe` do `.gitignore`), pronto pra baixar e usar
  sem precisar instalar o Delphi:

  | Arquivo | Para que serve |
  |---|---|
  | `MDviu.exe` | O programa (icone e estilo visual ja vem dentro dele) |
  | `WebView2Loader.dll` | Loader do WebView2 — sem ele o app nao abre |
  | `lib\` | Scripts e estilos (markdown-it, highlight.js, Mermaid, KaTeX, script.js) |
  | `styles\*.css` | Estilos disponiveis na combo "Estilo" |

  Detalhe de cada um em
  [MDviu_Delphi/MDviu.md#arquivos-que-acompanham-o-exe](MDviu_Delphi/MDviu.md#arquivos-que-acompanham-o-exe).
- Abrir um `.md`: duplo clique (apos associar a extensao ao `MDviu.exe` nas
  propriedades do Windows), pelo botao "Abrir..." dentro do programa,
  arrastando o arquivo pra janela, ou `MDviu.exe caminho\do\arquivo.md`
  pela linha de comando.

Para compilar, veja instrucoes em
[MDviu_Delphi/MDviu.md#como-compilar](MDviu_Delphi/MDviu.md#como-compilar).

## Estrutura do repositorio

```
MDviu/
├── MDviu_Delphi/       App de verdade (Delphi + WebView2)
│   ├── MDviu.md        Detalhes deste app
│   ├── lib/            script.js e markdown-it usados pelo app
│   └── styles/         CSS editaveis (combo "Estilo")
├── MDviu_HTML/         Protótipo HTML/CSS/JS puro
│   └── MDviu_HTML.md   Detalhes deste protótipo
├── AGENTS.md           Regras e contexto pra quem (ou IA) continuar o projeto
├── LICENSE             Licenca MIT
└── README.md           Este arquivo
```

## Licenca

MIT — ver [LICENSE](LICENSE). Livre pra usar, copiar, modificar e
redistribuir, por sua conta e risco (sem garantia nem responsabilidade do
autor por danos).

Parte do desenvolvimento (codigo, documentacao e testes) teve assistencia de
IA (Claude, Anthropic) — ver os commits com `Co-Authored-By: Claude` no
historico do Git.

O app MDviu (Delphi) embute seis bibliotecas de terceiros, cada uma com sua
propria licenca permissiva — detalhes (versao, fonte, licenca) em
[MDviu_Delphi/MDviu.md#bibliotecas-de-terceiros](MDviu_Delphi/MDviu.md#bibliotecas-de-terceiros):

- [markdown-it](https://github.com/markdown-it/markdown-it) — MIT
- [highlight.js](https://github.com/highlightjs/highlight.js) — BSD-3-Clause
- [Mermaid](https://github.com/mermaid-js/mermaid) — MIT
- [KaTeX](https://github.com/KaTeX/KaTeX) (com a extensao mhchem) — MIT
- [markdown-it-texmath](https://github.com/goessner/markdown-it-texmath) — MIT

## Para continuar o projeto

Leia o [AGENTS.md](AGENTS.md) antes de mexer em qualquer coisa — tem as regras
e as decisões importantes que já foram tomadas.
