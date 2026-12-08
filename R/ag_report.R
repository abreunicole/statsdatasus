#' Gerador de Relatorio Epidemiologico Automatizado (Otimizado para PDF)
#'
#' @param uf Texto identificando a regiao, UF ou recorte do estudo
#' @param tabela_resumo Dataframe unico ou lista nomeada de dataframes
#' @param parecer_llm Texto interpretativo gerado por ag_stats_interpret()
#' @param output_dir Diretorio de saida para salvar o arquivo HTML
#' @param nome_arquivo Nome opcional do arquivo de saida (sem extensao)
#' @return Caminho invisivel do arquivo HTML gerado
#' #' @examples
#' resumo_exemplo <- data.frame(
#'   Categoria = c("Grupo A", "Grupo B"),
#'   Obitos = c(12, 5)
#' )
#' texto <- ag_stats_interpret(resumo_exemplo)
#' arquivo_html <- ag_report_generate(
#'   uf = "Exemplo",
#'   tabela_resumo = resumo_exemplo,
#'   parecer_llm = texto,
#'   output_dir = tempdir()
#' )
#' file.exists(arquivo_html)
#' @export
ag_report_generate <- function(uf,
                               tabela_resumo,
                               parecer_llm = "",
                               output_dir = "resultados",
                               nome_arquivo = NULL) {
  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  }

  limpar_titulo_pt <- function(txt) {
    txt <- gsub("_", " ", as.character(txt))
    txt <- gsub("\\bCentro Oeste\\b", "Centro-Oeste", txt, ignore.case = TRUE)
    txt <- gsub("\\bSobrevoo SIM\\b", "Sobrevoo Epidemiol\u00f3gico (SIM-DO)", txt, ignore.case = TRUE)
    txt <- gsub("\\bSobrevoo SIH\\b", "Sobrevoo Hospitalar (SIH-RD)", txt, ignore.case = TRUE)
    gsub("\\s+", " ", trimws(txt))
  }

  limpar_colunas_pt <- function(df) {
    mapa_nomes <- c(
      "Fungo_Nome" = "Etiologia F\u00fangica (CID-10)",
      "fungo_nome" = "Etiologia F\u00fangica (CID-10)",
      "cid_3d" = "CID-10 (3 d\u00edgitos)",
      "cid_4d" = "CID-10 (4 d\u00edgitos)",
      "Status_Imunologico" = "Perfil Imunol\u00f3gico",
      "status_imunologico" = "Perfil Imunol\u00f3gico",
      "Abrangencia" = "Abrang\u00eancia Cl\u00ednica",
      "abrangencia" = "Abrang\u00eancia Cl\u00ednica",
      "obitos" = "\u00d3bitos (n)",
      "internacoes" = "Interna\u00e7\u00f5es (n)",
      "casos" = "Casos (n)",
      "pct" = "Propor\u00e7\u00e3o (%)",
      "pct_basica" = "Causa B\u00e1sica (%)",
      "Causa_associada" = "Causa Associada (n)",
      "Causa_basica" = "Causa B\u00e1sica (n)",
      "uf_regi" = "UF / Regi\u00e3o",
      "uf" = "UF",
      "ano_obito" = "Ano do \u00d3bito",
      "ano" = "Ano",
      "sexo_cat" = "Sexo",
      "faixa_etaria_cat" = "Faixa Et\u00e1ria",
      "raca_cat" = "Ra\u00e7a / Cor",
      "trabalho_agro_cat" = "Ocupa\u00e7\u00e3o Agropec\u00e1ria",
      "local_ocorrencia_cat" = "Local de Ocorr\u00eancia",
      "tipo_registro" = "Tipo de Men\u00e7\u00e3o"
    )

    nomes_atuais <- names(df)
    names(df) <- vapply(nomes_atuais, function(col) {
      if (col %in% names(mapa_nomes)) {
        mapa_nomes[[col]]
      } else {
        limpo <- gsub("_", " ", col)
        paste0(toupper(substr(limpo, 1, 1)), substr(limpo, 2, nchar(limpo)))
      }
    }, character(1))
    df
  }

  titulo_limpo <- limpar_titulo_pt(uf)

  if (is.data.frame(tabela_resumo)) {
    lista_tabelas <- list("Resumo dos Dados Epidemiol\u00f3gicos" = tabela_resumo)
  } else if (is.list(tabela_resumo)) {
    lista_tabelas <- tabela_resumo
    if (is.null(names(lista_tabelas))) {
      names(lista_tabelas) <- paste("Tabela", seq_along(lista_tabelas))
    } else {
      names(lista_tabelas) <- vapply(names(lista_tabelas), limpar_titulo_pt, character(1))
    }
  } else {
    stop("O argumento 'tabela_resumo' deve ser um data.frame ou uma lista de data.frames.")
  }

  blocos_tabelas_html <- vapply(seq_along(lista_tabelas), function(i) {
    nome_sec <- names(lista_tabelas)[i]
    df_limpo <- limpar_colunas_pt(lista_tabelas[[i]])

    df_fmt <- as.data.frame(lapply(df_limpo, function(col) {
      if (is.numeric(col) && !is.integer(col) && any(col %% 1 != 0, na.rm = TRUE)) {
        format(round(col, 2), nsmall = 2, big.mark = ".", decimal.mark = ",")
      } else if (is.numeric(col)) {
        format(col, big.mark = ".", decimal.mark = ",")
      } else {
        as.character(col)
      }
    }), stringsAsFactors = FALSE, check.names = FALSE)

    ths <- paste0("<th>", names(df_fmt), "</th>", collapse = "")
    trs <- apply(df_fmt, 1, function(linha) {
      tds <- paste0("<td>", ifelse(is.na(linha) | linha == "NA", "\u2014", linha), "</td>", collapse = "")
      paste0("<tr>", tds, "</tr>")
    })

    paste0(
      '<section class="bloco-tabela">',
      '<h3>', nome_sec, '</h3>',
      '<div class="table-wrapper">',
      '<table><thead><tr>', ths, '</tr></thead><tbody>',
      paste(trs, collapse = "\n"),
      '</tbody></table></div></section>'
    )
  }, character(1))

  html_completo <- paste0(
    '<!DOCTYPE html>
<html lang="pt-BR">
<head>
<meta charset="UTF-8">
<title>Relat\u00f3rio Epidemiol\u00f3gico - ', titulo_limpo, '</title>
<style>
  @page { size: A4 portrait; margin: 18mm 15mm 18mm 15mm; }
  body {
    font-family: "Segoe UI", Arial, Helvetica, sans-serif;
    color: #1f2937;
    line-height: 1.5;
    max-width: 960px;
    margin: 0 auto;
    padding: 24px;
    background-color: #ffffff;
  }
  header { border-bottom: 3px solid #001437; padding-bottom: 12px; margin-bottom: 24px; }
  h1 { color: #001437; font-size: 22px; margin: 0 0 6px 0; }
  .subtitulo { color: #4b5563; font-size: 15px; font-weight: 600; margin: 0; }
  h2 {
    color: #001437;
    font-size: 17px;
    border-left: 4px solid #001437;
    padding-left: 10px;
    margin-top: 28px;
    margin-bottom: 12px;
  }
  h3 { color: #111827; font-size: 14px; margin: 18px 0 8px 0; }
  .bloco-tabela {
    display: block;
    width: 100%;
    clear: both;
    margin-bottom: 22px;
    page-break-inside: avoid;
    break-inside: avoid;
  }
  .table-wrapper { width: 100%; overflow-x: auto; }
  table { width: 100%; border-collapse: collapse; font-size: 11.5px; }
  th {
    background-color: #001437;
    color: #ffffff;
    font-weight: 600;
    text-align: left;
    padding: 8px 10px;
    border: 1px solid #001437;
  }
  td { padding: 7px 10px; border-bottom: 1px solid #d1d5db; word-wrap: break-word; }
  tr:nth-child(even) td { background-color: #f8fafc; }
  .parecer-box {
    background-color: #f1f5f9;
    border-left: 4px solid #001437;
    padding: 14px 16px;
    border-radius: 4px;
    font-size: 13px;
    page-break-inside: avoid;
    break-inside: avoid;
  }
  footer {
    margin-top: 32px;
    padding-top: 10px;
    border-top: 1px solid #d1d5db;
    font-size: 11px;
    color: #6b7280;
    text-align: right;
  }
  @media print {
    body { max-width: 100%; padding: 0; margin: 0; }
    .table-wrapper { overflow: visible; }
    table { font-size: 10px; }
    th, td { padding: 5px 7px; }
  }
</style>
</head>
<body>
  <header>
    <h1>Relat\u00f3rio Epidemiol\u00f3gico Automatizado</h1>
    <p class="subtitulo">', titulo_limpo, '</p>
  </header>

  <h2>1. S\u00edntese Estat\u00edstica Automatizada</h2>
  <div class="parecer-box">',
    ifelse(is.null(parecer_llm) || trimws(parecer_llm) == "",
           "S\u00edntese estat\u00edstica gerada localmente a partir dos microdados do DATASUS.",
           parecer_llm),
  '</div>

  <h2>2. Tabelas Descritivas dos Achados</h2>',
  paste(blocos_tabelas_html, collapse = "\n"),
  '<footer>
    Relat\u00f3rio gerado automaticamente pelo pacote <strong>statsdatasus</strong>.
  </footer>
</body>
</html>'
  )

  slug_arquivo <- if (is.null(nome_arquivo)) {
    gsub("[^A-Za-z0-9_-]", "_", uf)
  } else {
    nome_arquivo
  }
  caminho_saida <- file.path(output_dir, paste0("relatorio_epidemiologico_", slug_arquivo, ".html"))
  writeLines(html_completo, con = caminho_saida, useBytes = TRUE)

  message("[ag-report]: Relat\u00f3rio HTML otimizado para PDF gerado em: ", caminho_saida)
  invisible(caminho_saida)
}