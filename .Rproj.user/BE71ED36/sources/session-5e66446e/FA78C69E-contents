
# ============================================================
# 20_mapa_interativo_lisa.R
# Mapa interativo de clusters espaciais LISA
# Economia Aplicada e Dados Econômicos — RS
# ============================================================

library(tidyverse)
library(sf)
library(leaflet)
library(spdep)
library(htmlwidgets)
library(htmltools)
library(here)

# ------------------------------------------------------------
# 1. Carregar as bases
# ------------------------------------------------------------

diversificacao <- readRDS(
  here::here("01_dados", "processed",
             "diversificacao_municipal_2021.rds")
)

pib_pc <- readRDS(
  here::here("01_dados", "raw",
             "pib_per_capita_municipal_2021.rds")
)

malha_rs <- readRDS(
  here::here("01_dados", "raw",
             "malha_municipal_rs_2020.rds")
)

# ------------------------------------------------------------
# 2. Preparar PIB per capita
# ------------------------------------------------------------

pib_pc <- pib_pc %>%
  mutate(
    geo_id = as.integer(geo_id),
    pib_per_capita = as.numeric(value)
  ) %>%
  select(
    geo_id,
    pib_per_capita
  )

# ------------------------------------------------------------
# 3. Reconstruir a base do Modelo 2
# ------------------------------------------------------------

base_analise <- diversificacao %>%
  mutate(geo_id = as.integer(geo_id)) %>%
  left_join(
    pib_pc,
    by = "geo_id"
  ) %>%
  filter(
    !is.na(pib_per_capita),
    pib_per_capita > 0,
    !is.na(entropia_normalizada),
    !is.na(setor_predominante)
  ) %>%
  mutate(
    setor_predominante = factor(
      setor_predominante,
      levels = c(
        "Agropecuaria",
        "Industria",
        "Servicos"
      ),
      labels = c(
        "Agropecuária",
        "Indústria",
        "Serviços"
      )
    ),
    log_pib_pc = log(pib_per_capita)
  )

cat("\nMunicípios na base:", nrow(base_analise), "\n")
print(table(base_analise$setor_predominante))

if (nrow(base_analise) != 497) {
  stop("A base não contém os 497 municípios esperados.")
}

# ------------------------------------------------------------
# 4. Estimar novamente o Modelo 2
# ------------------------------------------------------------

modelo_2 <- lm(
  log_pib_pc ~ entropia_normalizada + setor_predominante,
  data = base_analise
)

cat("\nResumo do Modelo 2:\n")
print(summary(modelo_2))

# ------------------------------------------------------------
# 5. Preparar correspondência espacial
# ------------------------------------------------------------

malha_rs$geo_id <- as.integer(malha_rs$code_muni)

ordem <- match(
  malha_rs$geo_id,
  base_analise$geo_id
)

if (anyNA(ordem)) {
  stop("Há municípios da malha sem correspondência na base.")
}

if (anyDuplicated(base_analise$geo_id)) {
  stop("Existem códigos municipais duplicados na base.")
}

residuos <- as.numeric(
  residuals(modelo_2)
)[ordem]

# ------------------------------------------------------------
# 6. Matriz de vizinhança e pesos espaciais
# ------------------------------------------------------------

vizinhos <- spdep::poly2nb(
  malha_rs,
  queen = TRUE
)

pesos <- spdep::nb2listw(
  vizinhos,
  style = "W",
  zero.policy = TRUE
)

# ------------------------------------------------------------
# 7. Padronização dos resíduos e defasagem espacial
# ------------------------------------------------------------

z_res <- as.numeric(scale(residuos))

lag_z <- as.numeric(
  spdep::lag.listw(
    pesos,
    z_res,
    zero.policy = TRUE
  )
)

# ------------------------------------------------------------
# 8. Estatísticas locais de Moran
# ------------------------------------------------------------

lisa <- spdep::localmoran(
  z_res,
  pesos,
  zero.policy = TRUE,
  alternative = "two.sided"
)

lisa <- as.data.frame(lisa)

# Identificar coluna de valor-p
coluna_p <- grep(
  "^Pr\\(",
  names(lisa),
  value = TRUE
)

if (length(coluna_p) == 0) {
  stop(
    paste(
      "Coluna de valor-p não encontrada.",
      "Colunas disponíveis:",
      paste(names(lisa), collapse = ", ")
    )
  )
}

p_valor <- lisa[[coluna_p[1]]]

# Correção para testes múltiplos
p_ajustado <- p.adjust(
  p_valor,
  method = "BH"
)

# ------------------------------------------------------------
# 9. Classificação dos clusters LISA
# ------------------------------------------------------------

significativo <- !is.na(p_ajustado) &
  p_ajustado < 0.05

cluster <- case_when(
  significativo & z_res > 0 & lag_z > 0 ~ "Alto-Alto",
  significativo & z_res < 0 & lag_z < 0 ~ "Baixo-Baixo",
  significativo & z_res > 0 & lag_z < 0 ~ "Alto-Baixo",
  significativo & z_res < 0 & lag_z > 0 ~ "Baixo-Alto",
  TRUE ~ "Não significativo"
)

# ------------------------------------------------------------
# 10. Montar base espacial
# ------------------------------------------------------------

mapa_lisa <- malha_rs %>%
  mutate(
    residuo = residuos,
    residuo_padronizado = z_res,
    defasagem_espacial = lag_z,
    moran_local = lisa[[1]],
    p_valor = p_valor,
    p_ajustado = p_ajustado,
    cluster = cluster
  ) %>%
  left_join(
    base_analise %>%
      select(
        geo_id,
        pib_per_capita,
        entropia_normalizada,
        HHI,
        setor_predominante
      ),
    by = "geo_id"
  ) %>%
  st_transform(4326)

# ------------------------------------------------------------
# 11. Cores dos clusters
# ------------------------------------------------------------

cores <- c(
  "Alto-Alto" = "#B2182B",
  "Baixo-Baixo" = "#2166AC",
  "Alto-Baixo" = "#EF8A62",
  "Baixo-Alto" = "#67A9CF",
  "Não significativo" = "#D9D9D9"
)

paleta <- leaflet::colorFactor(
  palette = cores,
  domain = names(cores)
)

# ------------------------------------------------------------
# 12. Formatação das informações
# ------------------------------------------------------------

formatar_numero <- function(x, casas = 3) {
  format(
    round(x, casas),
    big.mark = ".",
    decimal.mark = ",",
    nsmall = casas
  )
}

formatar_reais <- function(x) {
  format(
    round(x, 2),
    big.mark = ".",
    decimal.mark = ",",
    nsmall = 2
  )
}

mapa_lisa <- mapa_lisa %>%
  mutate(
    popup_html = paste0(
      "<div style='min-width:230px'>",
      "<h4>", name_muni, "</h4>",
      "<hr>",
      "<b>Cluster LISA:</b> ", cluster, "<br>",
      "<b>PIB per capita:</b> R$ ",
      formatar_reais(pib_per_capita), "<br>",
      "<b>Resíduo:</b> ",
      formatar_numero(residuo), "<br>",
      "<b>Resíduo padronizado:</b> ",
      formatar_numero(residuo_padronizado), "<br>",
      "<b>Moran local:</b> ",
      formatar_numero(moran_local), "<br>",
      "<b>Valor-p:</b> ",
      formatar_numero(p_valor, 4), "<br>",
      "<b>Valor-p ajustado (BH):</b> ",
      formatar_numero(p_ajustado, 4), "<br>",
      "<hr>",
      "<b>Entropia normalizada:</b> ",
      formatar_numero(entropia_normalizada), "<br>",
      "<b>HHI:</b> ",
      formatar_numero(HHI), "<br>",
      "<b>Setor predominante:</b> ",
      as.character(setor_predominante),
      "</div>"
    )
  )

# ------------------------------------------------------------
# 13. Criar mapa interativo
# ------------------------------------------------------------

mapa_interativo_lisa <- leaflet(mapa_lisa) %>%
  addProviderTiles(
    providers$Esri.WorldStreetMap
  ) %>%
  addPolygons(
    fillColor = ~paleta(cluster),
    fillOpacity = 0.85,
    color = "#FFFFFF",
    weight = 0.7,
    opacity = 1,
    popup = ~popup_html,
    label = ~name_muni,
    highlightOptions = highlightOptions(
      weight = 2,
      color = "#333333",
      fillOpacity = 1,
      bringToFront = TRUE
    )
  ) %>%
  addLegend(
    position = "bottomright",
    colors = unname(cores),
    labels = names(cores),
    title = "Clusters LISA",
    opacity = 0.9
  ) %>%
  addControl(
    html = HTML(
      paste0(
        "<div style='background:white;padding:10px;",
        "border-radius:5px;'>",
        "<strong>Clusters espaciais dos resíduos</strong><br>",
        "Modelo de PIB per capita e diversificação<br>",
        "Rio Grande do Sul — 2021",
        "</div>"
      )
    ),
    position = "topright"
  )

# ------------------------------------------------------------
# 14. Salvar mapa interativo
# ------------------------------------------------------------

htmlwidgets::saveWidget(
  mapa_interativo_lisa,
  file = here::here(
    "05_produtos",
    "figuras",
    "mapa_interativo_lisa_2021.html"
  ),
  selfcontained = FALSE
)

# ------------------------------------------------------------
# 15. Resumo dos clusters
# ------------------------------------------------------------

resumo_clusters <- mapa_lisa %>%
  st_drop_geometry() %>%
  count(cluster) %>%
  mutate(
    percentual = round(
      100 * n / sum(n),
      2
    )
  ) %>%
  arrange(desc(n))

cat("\nDistribuição dos clusters LISA:\n")
print(resumo_clusters)

cat("\nMunicípios na malha:", nrow(mapa_lisa), "\n")
cat(
  "Municípios com informações completas:",
  sum(complete.cases(
    mapa_lisa$pib_per_capita,
    mapa_lisa$residuo,
    mapa_lisa$p_ajustado
  )),
  "\n"
)

cat(
  "\nMapa interativo LISA salvo em:\n",
  here::here(
    "05_produtos",
    "figuras",
    "mapa_interativo_lisa_2021.html"
  ),
  "\n"
)
