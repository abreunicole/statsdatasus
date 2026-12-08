test_that("ag_clean_datasus e ag_stats_interpret funcionam com dados simulados", {
  dados_mock <- data.frame(
    CAUSABAS = c("B410", "I219"),
    OCUP = c("621005", "231105"),
    IDADE = c("445", "460"),
    SEXO = c("1", "2")
  )

  limpo <- ag_clean_datasus(dados_mock)
  expect_s3_class(limpo, "data.frame")
  expect_equal(nrow(limpo), 2)

  resumo <- data.frame(Grupo = c("A", "B"), Total = c(10, 5))
  expect_type(ag_stats_interpret(resumo), "character")
})