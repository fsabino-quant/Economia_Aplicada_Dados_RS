
# ============================================================
# PROJETO: ECONOMIA APLICADA E DADOS ECONOMICOS - RS
# ETAPA 17 - MAPAS APRIMORADOS DO QUOCIENTE LOCACIONAL
# Ano: 2021
# ============================================================

library(tidyverse)
library(here)
library(sf)
library(ggplot2)
library(scales)

# ------------------------------------------------------------
# 1. DIRETORIOS
# ------------------------------------------------------------

pasta_figuras <- here("05_produtos", "figuras")
dir.create(pasta_figuras, recursive = TRUE, showWarnings = FALSE)

# ------------------------------------------------------------
# 2. RECUPERAR BASES
# ------------------------------------------------------------

ql_municipal <- readRDS(
  here("01_dados", "processed", "ql_municipal_2021.rds")
)

malha_rs <- readRDS(
  here("01_dados", "raw", "malha_municipal_rs_2020.rds")
)

# ------------------------------------------------------------
# 3. PREPARAR DADOS
# ------------------------------------------------------------

ql_municipal <- ql_municipal |>
  mutate(
    setor = factor(
      setor,
      levels = c("Agropecuaria", "Industria", "Servicos"),
      labels = c("Agropecuária", "Indústria", "Serviços")
    ),
    log2_QL = log2(QL)
  )

mapa_ql <- malha_rs |>
  left_join(
    ql_municipal |>
      select(geo_id, setor, QL, log2_QL),
    by = "geo_id"
  ) |>
  st_transform(4326)

stopifnot(
  nrow(mapa_ql) == 1491,
  n_distinct(mapa_ql$geo_id) == 497,
  sum(is.na(mapa_ql$QL)) == 0
)

# ------------------------------------------------------------
# 4. ESCALA DE CORES
# ------------------------------------------------------------

# Limites comuns aos tres setores.
# Valores fora dos limites recebem a cor do limite mais proximo.

limite_inferior <- log2(0.05)
limite_superior <- log2(6)

cores_ql <- scale_fill_gradient2(
  low = "#2C7BB6",
  mid = "#FFFFBF",
  high = "#D7191C",
  midpoint = 0,
  limits = c(limite_inferior, limite_superior),
  breaks = log2(c(0.05, 0.1, 0.5, 1, 2, 4)),
  labels = c("0,05", "0,1", "0,5", "1", "2", "4"),
  oob = scales::squish,
  name = "Quociente Locacional",
  na.value = "grey80"
)

# ------------------------------------------------------------
# 5. TEMA VISUAL
# ------------------------------------------------------------

tema_mapa <- theme_void() +
  theme(
    plot.title = element_text(
      face = "bold",
      size = 16
    ),
    plot.subtitle = element_text(size = 11),
    strip.text = element_text(
      face = "bold",
      size = 12
    ),
    legend.position = "bottom",
    legend.title = element_text(size = 10),
    legend.text = element_text(size = 9),
    plot.caption = element_text(
      size = 8,
      color = "grey40"
    ),
    plot.margin = margin(15, 15, 15, 15)
  )

# ------------------------------------------------------------
# 6. MAPA COMPARATIVO DOS TRES SETORES
# ------------------------------------------------------------

mapa_comparativo <- ggplot(mapa_ql) +
  geom_sf(
    aes(fill = log2_QL),
    color = "white",
    linewidth = 0.035
  ) +
  facet_wrap(~setor, ncol = 3) +
  cores_ql +
  labs(
    title = "Especialização produtiva dos municípios gaúchos",
    subtitle = "Quociente Locacional por setor econômico - 2021",
    caption = paste(
      "QL = 1 indica participação igual à estadual.",
      "QL > 1 indica especialização relativa.",
      "Escala de cores em log2; valores extremos limitados na legenda.",
      "Fonte: DataRS. Elaboração própria."
    )
  ) +
  coord_sf(datum = NA) +
  tema_mapa

print(mapa_comparativo)

ggsave(
  file.path(pasta_figuras, "mapas_ql_comparativo_2021.png"),
  mapa_comparativo,
  width = 15,
  height = 8,
  dpi = 300,
  bg = "white"
)

# ------------------------------------------------------------
# 7. MAPAS INDIVIDUAIS
# ------------------------------------------------------------

criar_mapa_setor <- function(nome_setor) {
  
  dados <- mapa_ql |>
    filter(setor == nome_setor)
  
  ggplot(dados) +
    geom_sf(
      aes(fill = log2_QL),
      color = "white",
      linewidth = 0.04
    ) +
    cores_ql +
    labs(
      title = paste("Especialização relativa -", nome_setor),
      subtitle = "Quociente Locacional municipal - 2021",
      caption = paste(
        "QL = 1: participação igual à estadual.",
        "QL > 1: especialização relativa.",
        "Fonte: DataRS. Elaboração própria."
      )
    ) +
    coord_sf(datum = NA) +
    tema_mapa
}

mapa_agro <- criar_mapa_setor("Agropecuária")
mapa_industria <- criar_mapa_setor("Indústria")
mapa_servicos <- criar_mapa_setor("Serviços")

print(mapa_agro)
print(mapa_industria)
print(mapa_servicos)

ggsave(
  file.path(pasta_figuras, "ql_agropecuaria_2021.png"),
  mapa_agro,
  width = 8,
  height = 8,
  dpi = 300,
  bg = "white"
)

ggsave(
  file.path(pasta_figuras, "ql_industria_2021.png"),
  mapa_industria,
  width = 8,
  height = 8,
  dpi = 300,
  bg = "white"
)

ggsave(
  file.path(pasta_figuras, "ql_servicos_2021.png"),
  mapa_servicos,
  width = 8,
  height = 8,
  dpi = 300,
  bg = "white"
)

# ------------------------------------------------------------
# 8. RESUMO ESTATISTICO
# ------------------------------------------------------------

resumo_ql <- mapa_ql |>
  st_drop_geometry() |>
  group_by(setor) |>
  summarise(
    municipios = n(),
    QL_maior_1 = sum(QL > 1),
    QL_maior_2 = sum(QL > 2),
    percentual_QL_maior_1 = 100 * mean(QL > 1),
    QL_mediano = median(QL),
    QL_maximo = max(QL),
    .groups = "drop"
  )

print(resumo_ql)

write_csv(
  resumo_ql,
  here("06_referencias", "resumo_ql_por_setor_2021.csv")
)

# ------------------------------------------------------------
# 9. CONCLUSAO
# ------------------------------------------------------------

cat("\nETAPA 17 APRIMORADA CONCLUIDA\n")
cat("1 mapa comparativo e 3 mapas individuais salvos.\n")
cat("Escala comum centrada em QL = 1.\n")
