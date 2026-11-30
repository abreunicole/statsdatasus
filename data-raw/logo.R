# data-raw/logo.R
# Gera o logo hexagonal do statsdatasus: homenagem aos experimentos de
# Emílio Ribas e Adolpho Lutz no Hospital de Isolamento de São Paulo (1902–1903).

W <- 518
H <- 600
PAPEL    <- "#ffffff"
AZUL     <- "#001437"
DOURADO  <- "#e0a800"
VERMELHO <- "#d00000"
TELA     <- "#8fa3bf"

# Hexágono recuado para a moldura não cortar nas pontas
f <- 0.965
pts_base <- list(c(259, 0), c(518, 150), c(518, 450), c(259, 600), c(0, 450), c(0, 150))
hexstr <- paste(
  vapply(pts_base, function(p) {
    sprintf("%.1f,%.1f", 259 + (p[1] - 259) * f, 300 + (p[2] - 300) * f)
  }, character(1)),
  collapse = " "
)

# Coordenadas da Câmara Dividida por Tela Milimétrica (1903)
x0 <- 114; y0 <- 152
larg_cam <- 145; alt_cam <- 200
x_meio <- x0 + larg_cam
x1 <- x_meio + larg_cam
y1 <- y0 + alt_cam

# Malha da tela milimétrica na câmara direita
grade_v <- sprintf(
  '    <line x1="%d" y1="%d" x2="%d" y2="%d" stroke="%s" stroke-width="1" opacity="0.55"/>',
  seq(x_meio + 14, x1 - 1, by = 14), y0, seq(x_meio + 14, x1 - 1, by = 14), y1, TELA
)
grade_h <- sprintf(
  '    <line x1="%d" y1="%d" x2="%d" y2="%d" stroke="%s" stroke-width="1" opacity="0.55"/>',
  x_meio, seq(y0 + 14, y1 - 1, by = 14), x1, seq(y0 + 14, y1 - 1, by = 14), TELA
)

# Pontos dos casos na câmara esquerda (vetor Aedes)
casos <- list(
  c(134, 326), c(154, 304), c(168, 294), c(182, 266),
  c(204, 246), c(218, 214), c(238, 184), c(148, 268), c(195, 292)
)
circulos_casos <- vapply(casos, function(c) {
  sprintf('    <circle cx="%d" cy="%d" r="5.5" fill="%s" stroke="%s" stroke-width="1.4"/>',
          c[1], c[2], VERMELHO, PAPEL)
}, character(1))

svg_linhas <- c(
  sprintf('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d">', W, H, W, H),
  sprintf('  <defs><clipPath id="hex"><polygon points="%s"/></clipPath></defs>', hexstr),
  '  <g clip-path="url(#hex)">',
  sprintf('    <rect width="%d" height="%d" fill="%s"/>', W, H, PAPEL),
  grade_v,
  grade_h,
  sprintf('    <rect x="%d" y="%d" width="%d" height="%d" fill="none" stroke="%s" stroke-width="4.5"/>',
          x0, y0, larg_cam * 2, alt_cam, AZUL),
  sprintf('    <rect x="%d" y="%d" width="%d" height="%d" fill="none" stroke="%s" stroke-width="1.2" opacity="0.45"/>',
          x0 + 5, y0 + 5, larg_cam * 2 - 10, alt_cam - 10, AZUL),
  sprintf('    <line x1="%d" y1="%d" x2="%d" y2="%d" stroke="%s" stroke-width="4" stroke-dasharray="9,6"/>',
          x_meio, y0 - 16, x_meio, y1 + 16, DOURADO),
  sprintf('    <path d="M 134 326 L 168 294 L 204 246 L 238 184" fill="none" stroke="%s" stroke-width="4" stroke-linecap="round"/>',
          DOURADO),
  circulos_casos,
  sprintf('    <circle cx="%.1f" cy="%.1f" r="11" fill="%s" stroke="%s" stroke-width="3"/>',
          x_meio + larg_cam / 2, y0 + alt_cam / 2, PAPEL, AZUL),
  '  </g>',
  '  <g clip-path="url(#hex)">',
  sprintf('    <rect x="0" y="392" width="%d" height="220" fill="%s"/>', W, AZUL),
  '    <text x="259" y="468" text-anchor="middle" font-family="Lato, DejaVu Sans, Arial, sans-serif" font-weight="bold" font-size="60" fill="white">statsdatasus</text>',
  '  </g>',
  sprintf('  <polygon points="%s" fill="none" stroke="%s" stroke-width="18" stroke-linejoin="round"/>', hexstr, AZUL),
  '</svg>'
)

dir.create("man/figures", recursive = TRUE, showWarnings = FALSE)
writeLines(svg_linhas, "man/figures/logo.svg")

# Converte automaticamente para PNG
if (requireNamespace("rsvg", quietly = TRUE)) {
  rsvg::rsvg_png("man/figures/logo.svg", "man/figures/logo.png", width = W, height = H)
}
