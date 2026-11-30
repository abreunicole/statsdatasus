# Agente de Limpeza e Higienização Universal (DataCleaner)

Limpa e padroniza CIDs, CBOs, datas e idades provenientes do DATASUS
(SIM/SIH), permitindo opcionalmente marcar um grupo de CIDs ou grande
grupo da CBO de interesse.

## Usage

``` r
ag_clean_datasus(dados, cid_pattern = NULL, cbo_prefix = NULL)
```

## Arguments

- dados:

  Dataframe contendo os dados brutos ou processados do DATASUS

- cid_pattern:

  Expressão regular (RegEx) opcional para marcar o desfecho (ex:
  `"^B3[5-9]|^B4[0-9]|^B59"`). Padrão NULL.

- cbo_prefix:

  Prefixo numérico opcional da CBO para marcar exposição ocupacional
  (ex: "^6" para agropecuária). Padrão NULL.

## Value

Dataframe higienizado e pronto para modelagem estatística
