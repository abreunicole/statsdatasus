# Resumo Estatistico Descritivo Local (Offline)

Calcula percentuais e gera um texto descritivo automatico a partir de
uma tabela de frequencias epidemiologicas, detectando automaticamente as
colunas de categoria e de contagem numerica.

## Usage

``` r
ag_stats_interpret(dados_resumo, col_cat = NULL, col_val = NULL)
```

## Arguments

- dados_resumo:

  Dataframe contendo pelo menos uma coluna de texto/categoria e uma
  coluna numerica de contagem

- col_cat:

  Nome ou indice opcional da coluna de categoria (se NULL, usa a
  primeira coluna nao numerica)

- col_val:

  Nome ou indice opcional da coluna de valores (se NULL, usa a primeira
  coluna numerica)

## Value

String com o resumo descritivo dos achados
