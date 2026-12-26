# Captura Meta: como funciona

Rascunho de modelo, 25/12/2026, completado no mesmo dia com o levantamento da AP72 (`..\AP72\AP72.md`) e conferido em 26/12. Legenda: ✅ visto no código ou no servidor · 📄 só na documentação · ❓ a confirmar.

## Indice

- [Em uma frase](#em-uma-frase)
- [Mapa entre computadores](#mapa-entre-computadores)
- [Caminho de um anuncio](#caminho-de-um-anuncio)

## Em uma frase

Coleta anúncios da Biblioteca de Anúncios da Meta, monta uma imagem padronizada de cada um, a equipe revisa em uma tela web, e o aprovado vira peça no CadPeca.

## Mapa entre computadores

Em imagem, alta resolução: [Teste_Fluxograma.png](Teste_Fluxograma.png), de 26/12/2026. Ao mudar o desenho abaixo, refazer a imagem.

```mermaid
flowchart TB
  EQ["Equipe de produção<br/>navegador"]
  META["Meta e proxies WebShare<br/>internet"]

  subgraph S07["serv07 · Linux"]
    subgraph APP["Docker do app"]
      WEB["ads_app<br/>site e API, porta 8100"]
      AG["ads_scheduler<br/>agendador"]
    end
    subgraph BASE["Docker coletivo, usado por vários apps"]
      PG[("Postgres<br/>banco ads_meta")]
      MQ["RabbitMQ<br/>filas ads.*"]
    end
    HD[("/dados/ads_meta<br/>vídeos e imagens")]
  end

  subgraph A72["AP72 · Windows, sessão aberta do usuário ap72"]
    WK["14 workers Python, um por janela<br/>captura, mídia, imagem,<br/>avatar, exportação, controle"]
    PF["Perfis do Facebook<br/>logados no disco local"]
  end

  subgraph S01["serv01 · Windows"]
    OLD[("Biblioteca_Meta<br/>mídia antiga")]
    PECA[("AutoArqCad<br/>peças aprovadas")]
    API["Login e CadPeca"]
  end

  EQ -->|"6 revisa"| WEB
  AG -->|"1 cria tarefas"| MQ
  MQ <-->|"2 entrega e recebe tarefas"| WK
  PF --- WK
  WK <-->|"3 busca anúncios"| META
  WK -->|"4 grava dados"| PG
  WK -->|"5 grava arquivos pela rede"| HD
  WEB <--> PG
  WEB -->|"lê"| HD
  WEB -->|"lê"| OLD
  WEB -->|"7 cadastra peça"| API
  WEB -->|"8 grava arquivos"| PECA
```

## Caminho de um anúncio

1. O **agendador** abre uma rodada (várias por dia, mais uma de conteúdo adulto) e põe um item por anunciante na fila.
2. Um **worker de captura** na AP72 consulta a Meta, grava os anúncios no Postgres e cria novas tarefas: baixar mídia, montar imagem, baixar logo.
3. Outros **workers** da AP72 executam essas tarefas e gravam os arquivos no serv07, pela rede.
4. A **equipe** abre o site, que lê o banco e os arquivos, e aprova ou rejeita.
5. No **aprovado**, o site cadastra a peça no CadPeca e grava imagem e vídeo em `AutoArqCad`.
6. O **agendador** apaga a mídia dos recusados 60 dias após a revisão (prazo padrão do código).

(...)