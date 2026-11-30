#' Gerador de Relatório Epidemiológico Automatizado (Otimizado para PDF)
#'
#' @param uf Texto identificando a região, UF ou recorte do estudo
#' @param tabela_resumo Dataframe único ou lista nomeada de dataframes
#' @param parecer_llm Texto interpretativo gerado por ag_stats_interpret()
#' @param output_dir Diretório de saída para salvar o arquivo HTML
#' @param nome_arquivo Nome opcional do arquivo de saída (sem extensão)
#' @return Caminho invisível do arquivo HTML gerado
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
    txt <- gsub("\\bSobrevoo SIM\\b", "Sobrevoo Epidemiológico (SIM-DO)", txt, ignore.case = TRUE)
    txt <- gsub("\\bSobrevoo SIH\\b", "Sobrevoo Hospitalar (SIH-RD)", txt, ignore.case = TRUE)
    gsub("\\s+", " ", trimws(txt))
  }

  limpar_colunas_pt <- function(df) {
    mapa_nomes <- c(
      "Fungo_Nome" = "Etiologia Fúngica (CID-10)",
      "fungo_nome" = "Etiologia Fúngica (CID-10)",
      "cid_3d" = "CID-10 (3 dígitos)",
      "cid_4d" = "CID-10 (4 dígitos)",
      "Status_Imunologico" = "Perfil Imunológico",
      "status_imunologico" = "Perfil Imunológico",
      "Abrangencia" = "Abrangência Clínica",
      "abrangencia" = "Abrangência Clínica",
      "obitos" = "Óbitos (n)",
      "internacoes" = "Internações (n)",
      "casos" = "Casos (n)",
      "pct" = "Proporção (%)",
      "pct_basica" = "Causa Básica (%)",
      "Causa_associada" = "Causa Associada (n)",
      "Causa_basica" = "Causa Básica (n)",
      "uf_regi" = "UF / Região",
      "uf" = "UF",
      "ano_obito" = "Ano do Óbito",
      "ano" = "Ano",
      "sexo_cat" = "Sexo",
      "faixa_etaria_cat" = "Faixa Etária",
      "raca_cat" = "Raça / Cor",
      "trabalho_agro_cat" = "Ocupação Agropecuária",
      "local_ocorrencia_cat" = "Local de Ocorrência",
      "tipo_registro" = "Tipo de Menção"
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
    lista_tabelas <- list("Resumo dos Dados Epidemiológicos" = tabela_resumo)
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
      tds <- paste0("<td>", ifelse(is.na(linha) | linha == "NA", "—", linha), "</td>", collapse = "")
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
<title>Relatório Epidemiológico - ', titulo_limpo, '</title>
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
    <h1>Relatório Epidemiológico Automatizado</h1>
    <p class="subtitulo">', titulo_limpo, '</p>
  </header>

  <h2>1. Síntese Estatística Automatizada</h2>
  <div class="parecer-box">',
    ifelse(is.null(parecer_llm) || trimws(parecer_llm) == "",
           "Síntese estatística gerada localmente a partir dos microdados do DATASUS.",
           parecer_llm),
  '</div>

  <h2>2. Tabelas Descritivas dos Achados</h2>',
  paste(blocos_tabelas_html, collapse = "\n"),
  '<footer>
    Relatório gerado automaticamente pelo pacote <strong>statsdatasus</strong>.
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

  message("[ag-report]: Relatório HTML otimizado para PDF gerado em: ", caminho_saida)
  invisible(caminho_saida)
}