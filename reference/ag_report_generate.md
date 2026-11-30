# Gerador de Relatório Epidemiológico Automatizado (Otimizado para PDF)

Gerador de Relatório Epidemiológico Automatizado (Otimizado para PDF)

## Usage

``` r
ag_report_generate(
  uf,
  tabela_resumo,
  parecer_llm = "",
  output_dir = "resultados",
  nome_arquivo = NULL
)
```

## Arguments

- uf:

  Texto identificando a região, UF ou recorte do estudo

- tabela_resumo:

  Dataframe único ou lista nomeada de dataframes

- parecer_llm:

  Texto interpretativo gerado por ag_stats_interpret()

- output_dir:

  Diretório de saída para salvar o arquivo HTML

- nome_arquivo:

  Nome opcional do arquivo de saída (sem extensão)

## Value

Caminho invisível do arquivo HTML gerado
