
# ============================================================
# PROJETO: ECONOMIA APLICADA E DADOS ECONOMICOS - RS
# ETAPA 18 - DIVERSIFICACAO PRODUTIVA MUNICIPAL
# Ano de referencia: 2021
# ============================================================

library(tidyverse)
library(here)
library(ggplot2)

# ------------------------------------------------------------
# 1. DIRETORIOS
# ------------------------------------------------------------

pasta_processados <- here("01_dados", "processed")
pasta_referencias <- here("06_referencias")
pasta_figuras <- here("05_produtos", "figuras")

dir.create(pasta_processados, recursive = TRUE, showWarnings = FALSE)
dir.create(pasta_referencias, recursive = TRUE, showWarnings = FALSE)
dir.create(pasta_figuras, recursive = TRUE, showWarnings = FALSE)

# ------------------------------------------------------------
# 2. RECUPERAR BASE
# ------------------------------------------------------------

vab <- readRDS(
  here("01_dados", "processed", "vab_municipal_2021.rds")
)

# ------------------------------------------------------------
# 3. CALCULAR PARTICIPACOES SETORIAIS
# ------------------------------------------------------------

# Utilizamos a soma dos tres setores como denominador.
# Isso garante que as participacoes somem 1, mesmo diante
# de pequenas diferencas de arredondamento no VAB total.

base_diversificacao <- vab |>
  mutate(
    soma_setores = vab_agropecuaria +
      vab_industria +
      vab_servicos,
    
    p_agro = vab_agropecuaria / soma_setores,
    p_industria = vab_industria / soma_setores,
    p_servicos = vab_servicos / soma_setores
  )

# Validacoes iniciais

stopifnot(
  nrow(base_diversificacao) == 497,
  n_distinct(base_diversificacao$geo_id) == 497,
  all(base_diversificacao$soma_setores > 0),
  all(base_diversificacao$p_agro >= 0),
  all(base_diversificacao$p_industria >= 0),
  all(base_diversificacao$p_servicos >= 0)
)

soma_participacoes <- with(
  base_diversificacao,
  p_agro + p_industria + p_servicos
)

stopifnot(all(abs(soma_participacoes - 1) < 1e-10))

# ------------------------------------------------------------
# 4. FORMATO LONGO
# ------------------------------------------------------------

participacoes_long <- base_diversificacao |>
  select(
    geo_id,
    geo_name,
    p_agro,
    p_industria,
    p_servicos
  ) |>
  pivot_longer(
    cols = starts_with("p_"),
    names_to = "setor",
    values_to = "participacao"
  ) |>
  mutate(
    setor = recode(
      setor,
      p_agro = "Agropecuária",
      p_industria = "Indústria",
      p_servicos = "Serviços"
    )
  )

# ------------------------------------------------------------
# 5. INDICADORES DE DIVERSIFICACAO
# ------------------------------------------------------------

indicadores_diversificacao <- participacoes_long |>
  group_by(geo_id, geo_name) |>
  summarise(
    HHI = sum(participacao^2),
    
    entropia = -sum(
      if_else(
        participacao > 0,
        participacao * log(participacao),
        0
      )
    ),
    
    .groups = "drop"
  ) |>
  mutate(
    # HHI varia de 1/3 a 1 neste exercicio.
    # Entropia normalizada varia de 0 a 1.
    
    HHI_normalizado = (HHI - 1/3) / (1 - 1/3),
    
    entropia_normalizada = entropia / log(3),
    
    # Numero efetivo de setores equivalentes.
    setores_efetivos = exp(entropia),
    
    setores_efetivos_HHI = 1 / HHI
  ) |>
  arrange(desc(entropia_normalizada))

# ------------------------------------------------------------
# 6. VALIDACOES
# ------------------------------------------------------------

stopifnot(
  nrow(indicadores_diversificacao) == 497,
  all(indicadores_diversificacao$HHI >= 1/3 - 1e-10),
  all(indicadores_diversificacao$HHI <= 1 + 1e-10),
  all(indicadores_diversificacao$entropia_normalizada >= -1e-10),
  all(indicadores_diversificacao$entropia_normalizada <= 1 + 1e-10)
)

cat("\n========== RESUMO DOS INDICADORES ==========\n")

print(
  indicadores_diversificacao |>
    summarise(
      HHI_medio = mean(HHI),
      HHI_mediano = median(HHI),
      entropia_media = mean(entropia_normalizada),
      entropia_mediana = median(entropia_normalizada),
      setores_efetivos_medios = mean(setores_efetivos)
    )
)

# ------------------------------------------------------------
# 7. MUNICIPIOS MAIS DIVERSIFICADOS
# ------------------------------------------------------------

mais_diversificados <- indicadores_diversificacao |>
  slice_max(
    order_by = entropia_normalizada,
    n = 20,
    with_ties = FALSE
  )

cat("\n========== 20 MUNICIPIOS MAIS DIVERSIFICADOS ==========\n")
print(mais_diversificados, n = 20)

# ------------------------------------------------------------
# 8. MUNICIPIOS MAIS CONCENTRADOS
# ------------------------------------------------------------

mais_concentrados <- indicadores_diversificacao |>
  slice_max(
    order_by = HHI,
    n = 20,
    with_ties = FALSE
  )

cat("\n========== 20 MUNICIPIOS MAIS CONCENTRADOS ==========\n")
print(mais_concentrados, n = 20)

# ------------------------------------------------------------
# 9. INTEGRAR COM PARTICIPACOES SETORIAIS
# ------------------------------------------------------------

base_final <- base_diversificacao |>
  left_join(
    indicadores_diversificacao,
    by = c("geo_id", "geo_name")
  )

# ------------------------------------------------------------
# 10. GRAFICO: DISTRIBUICAO DA ENTROPIA
# ------------------------------------------------------------

grafico_entropia <- ggplot(
  indicadores_diversificacao,
  aes(x = entropia_normalizada)
) +
  geom_histogram(
    bins = 25,
    color = "white"
  ) +
  labs(
    title = "Diversificação produtiva dos municípios gaúchos",
    subtitle = "Distribuição da entropia de Shannon normalizada - 2021",
    x = "Entropia normalizada",
    y = "Número de municípios",
    caption = "Fonte: DataRS. Elaboração própria."
  ) +
  theme_minimal(base_size = 12)

print(grafico_entropia)

ggsave(
  file.path(pasta_figuras, "distribuicao_entropia_rs_2021.png"),
  grafico_entropia,
  width = 9,
  height = 6,
  dpi = 300
)

# ------------------------------------------------------------
# 11. GRAFICO: HHI E ENTROPIA
# ------------------------------------------------------------

grafico_hhi_entropia <- ggplot(
  indicadores_diversificacao,
  aes(
    x = HHI,
    y = entropia_normalizada
  )
) +
  geom_point(alpha = 0.65) +
  geom_smooth(
    method = "lm",
    se = FALSE
  ) +
  labs(
    title = "Concentração e diversificação produtiva",
    subtitle = "Municípios do Rio Grande do Sul - 2021",
    x = "HHI: concentração",
    y = "Entropia normalizada: diversidade",
    caption = "Fonte: DataRS. Elaboração própria."
  ) +
  theme_minimal(base_size = 12)

print(grafico_hhi_entropia)

ggsave(
  file.path(pasta_figuras, "hhi_entropia_rs_2021.png"),
  grafico_hhi_entropia,
  width = 9,
  height = 6,
  dpi = 300
)

# ------------------------------------------------------------
# 12. SALVAR RESULTADOS
# ------------------------------------------------------------

saveRDS(
  base_final,
  file.path(pasta_processados, "diversificacao_municipal_2021.rds")
)

write_csv(
  base_final,
  file.path(pasta_processados, "diversificacao_municipal_2021.csv")
)

write_csv(
  indicadores_diversificacao,
  file.path(pasta_referencias, "indicadores_diversificacao_2021.csv")
)

write_csv(
  mais_diversificados,
  file.path(pasta_referencias, "20_municipios_mais_diversificados_2021.csv")
)

write_csv(
  mais_concentrados,
  file.path(pasta_referencias, "20_municipios_mais_concentrados_2021.csv")
)

write_csv(
  participacoes_long,
  file.path(pasta_processados, "participacoes_setoriais_municipais_2021.csv")
)

# ------------------------------------------------------------
# 13. CONCLUSAO
# ------------------------------------------------------------

cat("\n============================================\n")
cat("ETAPA 18 CONCLUIDA\n")
cat("Municipios analisados:", nrow(indicadores_diversificacao), "\n")
cat("Bases, rankings e graficos salvos.\n")
cat("============================================\n")
