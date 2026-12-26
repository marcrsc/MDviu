# Teste de Mermaid

## Fluxograma com cores personalizadas

```mermaid
flowchart TB
  subgraph OUT[Bloco OUT]
    A[Funcao] -->|rotulo| B[(Banco)]
    B --> C((Circulo))
    C --> D{Decisao}
  end
```

## Fluxograma Mermaid com erro de sintaxe

```mermaid
isso nao e um fluxograma valido ->> quebrado [[[
```

## Bloco de codigo normal (nao deve virar fluxograma)

```javascript
function soma(a, b) {
  return a + b;
}
```
