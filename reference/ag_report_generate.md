# Gerador de Relatorio Epidemiologico Automatizado (Otimizado para PDF)

Gerador de Relatorio Epidemiologico Automatizado (Otimizado para PDF)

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

  Texto identificando a regiao, UF ou recorte do estudo

- tabela_resumo:

  Dataframe unico ou lista nomeada de dataframes

- parecer_llm:

  Texto interpretativo gerado por ag_stats_interpret()

- output_dir:

  Diretorio de saida para salvar o arquivo HTML

- nome_arquivo:

  Nome opcional do arquivo de saida (sem extensao)

## Value

Caminho invisivel do arquivo HTML gerado
