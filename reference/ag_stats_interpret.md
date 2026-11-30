# Resumo Estatístico Descritivo Local (Offline)

Calcula percentuais e gera um texto descritivo automático a partir de
uma tabela de frequências epidemiológicas, detectando automaticamente as
colunas de categoria e de contagem numérica.

## Usage

``` r
ag_stats_interpret(dados_resumo, col_cat = NULL, col_val = NULL)
```

## Arguments

- dados_resumo:

  Dataframe contendo pelo menos uma coluna de texto/categoria e uma
  coluna numérica de contagem

- col_cat:

  Nome ou índice opcional da coluna de categoria (se NULL, usa a
  primeira coluna não numérica)

- col_val:

  Nome ou índice opcional da coluna de valores (se NULL, usa a primeira
  coluna numérica)

## Value

String com o resumo descritivo dos achados
