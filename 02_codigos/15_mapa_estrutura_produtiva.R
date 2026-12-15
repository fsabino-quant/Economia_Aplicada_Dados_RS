
# ============================================================
# PROJETO: ECONOMIA APLICADA E DADOS ECONOMICOS - RS
# ETAPA 15 - MAPA DA ESTRUTURA PRODUTIVA MUNICIPAL
# Ano de referencia: 2021
#
# Objetivos:
# 1. Recuperar as bases economica e geografica
# 2. Combinar os dados pelo codigo IBGE
# 3. Classificar os municipios pelo setor predominante
# 4. Construir um mapa estatico
# 5. Construir um mapa interativo com consulta municipal
# 6. Salvar bases e produtos
# ============================================================


# ============================================================
# 0. PACOTES E CONFIGURACAO
# ============================================================

pacotes <- c(
  "tidyverse",
  "here",
  "sf",
  "ggplot2",
  "leaflet",
  "htmlwidgets",
  "scales"
)

faltantes <- pacotes[
  !vapply(pacotes, requireNamespace, logical(1), quietly = TRUE)
]

if (length(faltantes) > 0) {
  install.packages(faltantes)
}

library(tidyverse)
library(here)
library(sf)
library(ggplot2)
library(leaflet)
library(htmlwidgets)
library(scales)


# ============================================================
# 1. DIRETORIOS
# ============================================================

pasta_figuras <- here("05_produtos", "figuras")
pasta_processados <- here("01_dados", "processed")

dir.create(
  pasta_figuras,
  recursive = TRUE,
  showWarnings = FALSE
)

dir.create(
  pasta_processados,
  recursive = TRUE,
  showWarnings = FALSE
)


# ============================================================
# 2. RECUPERAR BASES
# ============================================================

arquivo_vab <- here(
  "01_dados", "processed", "vab_municipal_2021.rds"
)

arquivo_malha <- here(
  "01_dados", "raw", "malha_municipal_rs_2020.rds"
)

if (!file.exists(arquivo_vab)) {
  stop("Base de VAB nao encontrada: ", arquivo_vab)
}

if (!file.exists(arquivo_malha)) {
  stop("Malha municipal nao encontrada: ", arquivo_malha)
}

vab_municipal <- readRDS(arquivo_vab)
malha_rs <- readRDS(arquivo_malha)

cat("\n========== BASES RECUPERADAS ==========\n")
cat("Municipios na base economica:",
    n_distinct(vab_municipal$geo_id), "\n")
cat("Municipios na malha:",
    n_distinct(malha_rs$geo_id), "\n")


# ============================================================
# 3. JUNCAO ECONOMICA E GEOGRAFICA
# ============================================================

mapa_economico <- malha_rs |>
  left_join(
    vab_municipal |>
      select(
        geo_id,
        vab_total,
        vab_agropecuaria,
        vab_industria,
        vab_servicos,
        participacao_agro,
        participacao_industria,
        participacao_servicos,
        setor_predominante
      ),
    by = "geo_id"
  )


# ============================================================
# 4. CLASSIFICACAO DOS MUNICIPIOS
# ============================================================

mapa_economico <- mapa_economico |>
  mutate(
    setor_mapa = recode(
      setor_predominante,
      "Agropecuaria" = "Agropecuária",
      "Industria" = "Indústria",
      "Servicos" = "Serviços"
    ),
    setor_mapa = factor(
      setor_mapa,
      levels = c(
        "Agropecuária",
        "Indústria",
        "Serviços"
      )
    )
  )


# ============================================================
# 5. DIAGNOSTICOS DA JUNCAO
# ============================================================

cat("\n========== DIAGNOSTICOS ==========\n")

cat("Linhas:", nrow(mapa_economico), "\n")
cat("Municipios:", n_distinct(mapa_economico$geo_id), "\n")
cat("Setor predominante ausente:",
    sum(is.na(mapa_economico$setor_mapa)), "\n")

stopifnot(
  nrow(mapa_economico) == 497,
  n_distinct(mapa_economico$geo_id) == 497,
  sum(is.na(mapa_economico$setor_mapa)) == 0
)

cat("\nDistribuicao por setor:\n")

print(
  mapa_economico |>
    st_drop_geometry() |>
    count(setor_mapa) |>
    mutate(percentual = 100 * n / sum(n))
)


# ============================================================
# 6. MAPA ESTATICO
# ============================================================

mapa_setores <- ggplot(mapa_economico) +
  geom_sf(
    aes(fill = setor_mapa),
    color = "white",
    linewidth = 0.08
  ) +
  scale_fill_manual(
    values = c(
      "Agropecuária" = "#D6A84B",
      "Indústria" = "#3976A8",
      "Serviços" = "#4C9872"
    ),
    name = "Setor predominante"
  ) +
  labs(
    title = "A estrutura produtiva dos municípios gaúchos",
    subtitle = "Setor com maior participação no VAB municipal - 2021",
    caption = paste(
      "Fonte: DataRS. Elaboracao propria.",
      "Classificacao baseada na participacao setorial no VAB."
    )
  ) +
  coord_sf(datum = NA) +
  theme_void() +
  theme(
    plot.title = element_text(face = "bold", size = 16),
    plot.subtitle = element_text(size = 11),
    plot.caption = element_text(size = 8, color = "gray40"),
    legend.position = "bottom",
    legend.title = element_text(face = "bold"),
    plot.margin = margin(15, 15, 15, 15)
  )

print(mapa_setores)

ggsave(
  filename = file.path(
    pasta_figuras,
    "mapa_setor_predominante_rs_2021.png"
  ),
  plot = mapa_setores,
  width = 10,
  height = 10,
  dpi = 300,
  bg = "white"
)


# ============================================================
# 7. PREPARAR DADOS DO MAPA INTERATIVO
# ============================================================

# Leaflet trabalha com coordenadas geograficas WGS84.
# A malha original esta em SIRGAS 2000 (EPSG:4674).
# A transformacao evita o aviso de datum do Leaflet.

mapa_interativo <- mapa_economico |>
  st_transform(crs = 4326) |>
  mutate(
    popup_html = paste0(
      "<div style='font-family:Arial; min-width:230px;'>",
      "<h3>", name_muni, "</h3>",
      "<b>Setor predominante:</b> ", setor_mapa, "<br><br>",
      
      "<b>VAB total:</b> R$ ",
      format(round(vab_total, 1),
             big.mark = ".", decimal.mark = ","), " mil<br>",
      
      "<hr>",
      
      "<b>Agropecuaria:</b> R$ ",
      format(round(vab_agropecuaria, 1),
             big.mark = ".", decimal.mark = ","), " mil<br>",
      
      "<b>Participacao:</b> ",
      scales::percent(participacao_agro, accuracy = 0.1),
      "<br><br>",
      
      "<b>Industria:</b> R$ ",
      format(round(vab_industria, 1),
             big.mark = ".", decimal.mark = ","), " mil<br>",
      
      "<b>Participacao:</b> ",
      scales::percent(participacao_industria, accuracy = 0.1),
      "<br><br>",
      
      "<b>Servicos:</b> R$ ",
      format(round(vab_servicos, 1),
             big.mark = ".", decimal.mark = ","), " mil<br>",
      
      "<b>Participacao:</b> ",
      scales::percent(participacao_servicos, accuracy = 0.1),
      
      "<hr>",
      "<small>Fonte: DataRS | Ano: 2021</small>",
      "</div>"
    )
  )


# ============================================================
# 8. DEFINIR PALETA
# ============================================================

paleta <- colorFactor(
  palette = c(
    "Agropecuária" = "#D6A84B",
    "Indústria" = "#3976A8",
    "Serviços" = "#4C9872"
  ),
  domain = mapa_interativo$setor_mapa
)


# ============================================================
# 9. CONSTRUIR MAPA INTERATIVO
# ============================================================

mapa_leaflet <- leaflet(mapa_interativo) |>
  addProviderTiles("CartoDB.Positron") |>
  addPolygons(
    fillColor = ~paleta(setor_mapa),
    fillOpacity = 0.85,
    color = "white",
    weight = 0.7,
    opacity = 1,
    popup = ~popup_html,
    label = ~name_muni,
    layerId = ~geo_id,
    highlightOptions = highlightOptions(
      weight = 2,
      color = "#222222",
      fillOpacity = 1,
      bringToFront = TRUE
    )
  ) |>
  addLegend(
    position = "bottomright",
    pal = paleta,
    values = ~setor_mapa,
    title = "Setor predominante",
    opacity = 0.9
  )

# Exibir mapa no painel Viewer do RStudio
print(mapa_leaflet)


# ============================================================
# 10. SALVAR MAPA INTERATIVO
# ============================================================

arquivo_html <- file.path(
  pasta_figuras,
  "mapa_interativo_estrutura_produtiva_2021.html"
)

htmlwidgets::saveWidget(
  mapa_leaflet,
  file = arquivo_html,
  selfcontained = FALSE
)

cat("\nMapa interativo salvo em:\n")
cat(arquivo_html, "\n")

# Abrir no navegador
utils::browseURL(normalizePath(arquivo_html))


# ============================================================
# 11. SALVAR BASE GEOGRAFICA ENRIQUECIDA
# ============================================================

saveRDS(
  mapa_economico,
  here(
    "01_dados", "processed",
    "mapa_economico_rs_2021.rds"
  )
)

cat("\n========== ETAPA 15 CONCLUIDA ==========\n")
cat("Mapa estatico e interativo produzidos.\n")
cat("Bases e produtos salvos no projeto.\n")
