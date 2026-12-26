## Mermaid - Testes

```mermaid
flowchart TB
  A[Retângulo] --> B(Arredondado)
  B --> C{Decisão}
  C -->|sim| D[[Subrotina]]
  C -->|não| E[(Cilindro)]
  D --- F((Círculo))
  E -.-> G{{Hexágono}}
  F ==>|Caminho 1| H([Estádio])
  F <-->|Caminho 2| I{Losango}
```

---

```mermaid
flowchart TB
  subgraph OUT[Fora]
    A[Função] -->|rótulo| B[(Banco)]
    B --> C((Círculo))
    C --> D{Decisão}
  end
```

---

```mermaid
flowchart TB
  Ent1(Entrada) --> Bloco1
  subgraph Bloco1[BLOCO 1]
    direction TB
    A1[Função] -->|rótulo| B1[(Banco)]
    B1 --> C1((Círculo))
    C1 --> D1{Decisão}
	subgraph Bloco5[BLOCO 5]
	  A5[Início] --> B5[Fim]
	end
	subgraph Bloco6[BLOCO 6]
	  A6[Início] --> B6[Fim]
	end
  end 
  subgraph Bloco2[BLOCO 2]
    direction LR
    A2[Função] -->|rótulo| C2((Círculo))
    Bloco3 --> B2([Fim])
    C2 --> Bloco3
    subgraph Bloco3[BLOCO 3]
	  direction LR
	  A3[Função] -->|rótulo| B3[(Banco)]
	  B3 --> C3((Círculo))
	  C3 --> D3{Decisão}
	  subgraph Bloco4[BLOCO 4]
	    direction LR
	    A4[Função] -->|rótulo| B4[(Banco)]
	    B4 --> C4((Círculo))
  	    C4 --> D4{Decisão}
  	  end
    end
  end
  Bloco1 ==> Bloco2
  Ent2[Entrada 2] --> C2
  style Bloco3 fill:#f9f,stroke:#333,stroke-width:2px
  style Bloco5 fill:#ff9,stroke:#333,stroke-width:2px
```

---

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
