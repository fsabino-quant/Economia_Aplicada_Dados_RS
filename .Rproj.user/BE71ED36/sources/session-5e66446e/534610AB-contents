# ============================================================
# 05. DIVERSIFICAÇÃO PRODUTIVA E PIB PER CAPITA
# GRÁFICO DE DISPERSÃO
# ============================================================

library(ggplot2)
library(ggrepel)

# Identificar os cinco maiores PIBs per capita
destaques <- base_analise %>%
  slice_max(pib_per_capita, n = 5)

grafico <- ggplot(
  base_analise,
  aes(
    x = entropia_normalizada,
    y = pib_per_capita
  )
) +
  geom_point(
    aes(color = setor_predominante),
    alpha = 0.65,
    size = 2
  ) +
  geom_smooth(
    method = "lm",
    formula = y ~ x,
    color = "black",
    se = TRUE
  ) +
  geom_text_repel(
    data = destaques,
    aes(label = geo_name),
    size = 3.5,
    max.overlaps = Inf
  ) +
  scale_y_log10(
    labels = scales::label_number(
      big.mark = ".",
      decimal.mark = ","
    )
  ) +
  labs(
    title = "Diversificação produtiva e PIB per capita",
    subtitle = "Municípios do Rio Grande do Sul - 2021",
    x = "Entropia normalizada",
    y = "PIB per capita (R$, escala logarítmica)",
    color = "Setor predominante",
    caption = "Fonte: DataRS/DEE-SPGG. Elaboração própria."
  ) +
  theme_minimal()

print(grafico)


# ============================================================
# 06. REGRESSÕES E ANÁLISE DE SENSIBILIDADE
# ============================================================

library(dplyr)

# Preparar variáveis
base_analise <- base_analise %>%
  mutate(
    log_pib_pc = log(pib_per_capita),
    setor_predominante = factor(setor_predominante)
  )

# MODELO 1: associação básica
modelo_1 <- lm(
  log_pib_pc ~ entropia_normalizada,
  data = base_analise
)

# MODELO 2: controlando o setor predominante
modelo_2 <- lm(
  log_pib_pc ~ entropia_normalizada + setor_predominante,
  data = base_analise
)

# MODELO 3: retirando Triunfo e Candiota
base_sem_extremos <- base_analise %>%
  filter(!geo_name %in% c("Triunfo", "Candiota"))

modelo_3 <- lm(
  log_pib_pc ~ entropia_normalizada,
  data = base_sem_extremos
)

# MODELO 4: sem extremos e com controle setorial
modelo_4 <- lm(
  log_pib_pc ~ entropia_normalizada + setor_predominante,
  data = base_sem_extremos
)

# Resultados
cat("\nMODELO 1 - ASSOCIAÇÃO BÁSICA:\n")
print(summary(modelo_1))

cat("\nMODELO 2 - COM CONTROLE SETORIAL:\n")
print(summary(modelo_2))

cat("\nMODELO 3 - SEM TRIUNFO E CANDIOTA:\n")
print(summary(modelo_3))

cat("\nMODELO 4 - SEM EXTREMOS E COM CONTROLE SETORIAL:\n")
print(summary(modelo_4))

# Comparação dos coeficientes
comparacao <- data.frame(
  modelo = c(
    "Básico",
    "Com controle setorial",
    "Sem extremos",
    "Sem extremos e com controle"
  ),
  observacoes = c(
    nobs(modelo_1),
    nobs(modelo_2),
    nobs(modelo_3),
    nobs(modelo_4)
  ),
  beta_entropia = c(
    coef(modelo_1)["entropia_normalizada"],
    coef(modelo_2)["entropia_normalizada"],
    coef(modelo_3)["entropia_normalizada"],
    coef(modelo_4)["entropia_normalizada"]
  ),
  valor_p = c(
    coef(summary(modelo_1))["entropia_normalizada", "Pr(>|t|)"],
    coef(summary(modelo_2))["entropia_normalizada", "Pr(>|t|)"],
    coef(summary(modelo_3))["entropia_normalizada", "Pr(>|t|)"],
    coef(summary(modelo_4))["entropia_normalizada", "Pr(>|t|)"]
  ),
  R2 = c(
    summary(modelo_1)$r.squared,
    summary(modelo_2)$r.squared,
    summary(modelo_3)$r.squared,
    summary(modelo_4)$r.squared
  )
)

cat("\nCOMPARAÇÃO DOS MODELOS:\n")
print(comparacao)


# ============================================================
# 07. DIAGNOSTICOS E ERROS-PADRAO ROBUSTOS
# ============================================================

# Verificar disponibilidade dos pacotes
if (!requireNamespace("sandwich", quietly = TRUE)) {
  install.packages("sandwich")
}

if (!requireNamespace("lmtest", quietly = TRUE)) {
  install.packages("lmtest")
}

# Erros-padrão robustos HC3
cat("\nMODELO 2 - ERROS-PADRAO ROBUSTOS HC3:\n")

lmtest::coeftest(
  modelo_2,
  vcov. = sandwich::vcovHC(modelo_2, type = "HC3")
)

cat("\nMODELO 4 - ERROS-PADRAO ROBUSTOS HC3:\n")

lmtest::coeftest(
  modelo_4,
  vcov. = sandwich::vcovHC(modelo_4, type = "HC3")
)

# Diagnósticos gráficos
par(mfrow = c(2, 2))
plot(modelo_2)
par(mfrow = c(1, 1))

# Observações potencialmente influentes
influencia <- data.frame(
  municipio = base_analise$geo_name,
  cook = cooks.distance(modelo_2),
  leverage = hatvalues(modelo_2),
  residuo = rstandard(modelo_2)
)

cat("\n10 OBSERVACOES COM MAIOR DISTANCIA DE COOK:\n")

print(
  influencia %>%
    arrange(desc(cook)) %>%
    head(10)
)


# ============================================================
# 08. ANALISE RESIDUAL - MODELO 2
# ============================================================

# Quatro gráficos clássicos de diagnóstico
par(mfrow = c(2, 2))
plot(modelo_2)
par(mfrow = c(1, 1))

# Resíduos e valores ajustados
residuos <- residuals(modelo_2)
ajustados <- fitted(modelo_2)

# Histograma dos resíduos
hist(
  residuos,
  breaks = 30,
  main = "Distribuição dos resíduos",
  xlab = "Resíduos",
  ylab = "Frequência"
)

# Gráfico Q-Q
qqnorm(
  residuos,
  main = "Gráfico Q-Q dos resíduos"
)
qqline(residuos, col = "red", lwd = 2)

# Resíduos versus valores ajustados
plot(
  ajustados,
  residuos,
  xlab = "Valores ajustados",
  ylab = "Resíduos",
  main = "Resíduos versus valores ajustados"
)
abline(h = 0, col = "red", lwd = 2)


# ============================================================
# 09. TESTES FORMAIS DE DIAGNOSTICO - MODELO 2
# ============================================================

# 1. Heterocedasticidade: Breusch-Pagan
cat("\nBREUSCH-PAGAN:\n")

teste_bp <- lmtest::bptest(modelo_2)
print(teste_bp)

# 2. Normalidade: Shapiro-Wilk
cat("\nSHAPIRO-WILK:\n")

teste_shapiro <- shapiro.test(residuals(modelo_2))
print(teste_shapiro)

# 3. Especificacao funcional: Ramsey RESET
cat("\nRAMSEY RESET:\n")

teste_reset <- lmtest::resettest(
  modelo_2,
  power = 2:3,
  type = "fitted"
)

print(teste_reset)

# 4. Resumo dos testes
cat("\nRESUMO DOS TESTES:\n")

data.frame(
  teste = c(
    "Breusch-Pagan",
    "Shapiro-Wilk",
    "Ramsey RESET"
  ),
  estatistica = c(
    unname(teste_bp$statistic),
    unname(teste_shapiro$statistic),
    unname(teste_reset$statistic)
  ),
  valor_p = c(
    teste_bp$p.value,
    teste_shapiro$p.value,
    teste_reset$p.value
  )
)




# ============================================================
# 10. DEPENDENCIA ESPACIAL DOS RESIDUOS - MORAN
# VERSAO CORRIGIDA PARA OBJETOS SF
# ============================================================

# 1. Carregar a malha municipal
malha_rs <- readRDS(
  here::here(
    "01_dados", "raw",
    "malha_municipal_rs_2020.rds"
  )
)

# 2. Garantir identificador municipal
malha_rs$geo_id <- as.integer(malha_rs$code_muni)

# 3. Preparar resíduos
residuos_espaciais <- data.frame(
  geo_id = as.integer(base_analise$geo_id),
  residuo = as.numeric(residuals(modelo_2))
)

# 4. Verificar identificadores
stopifnot(
  !anyDuplicated(malha_rs$geo_id),
  !anyDuplicated(residuos_espaciais$geo_id)
)

# Reordenar somente o vetor de resíduos
ordem <- match(
  malha_rs$geo_id,
  residuos_espaciais$geo_id
)

stopifnot(!anyNA(ordem))

residuos_ordenados <- residuos_espaciais$residuo[ordem]

cat("\nVALIDACAO DA CORRESPONDENCIA:\n")
cat("Municípios na malha:", nrow(malha_rs), "\n")
cat("Resíduos:", length(residuos_ordenados), "\n")
cat("Resíduos ausentes:", sum(is.na(residuos_ordenados)), "\n")

# 5. Construir vizinhança por contiguidade Queen
vizinhos <- spdep::poly2nb(
  malha_rs,
  queen = TRUE
)

cat("\nRESUMO DA VIZINHANCA:\n")
print(summary(vizinhos))

# 6. Construir matriz de pesos espaciais
pesos <- spdep::nb2listw(
  vizinhos,
  style = "W",
  zero.policy = TRUE
)

# 7. Teste global de Moran
cat("\nI DE MORAN - TESTE ANALITICO:\n")

teste_moran <- spdep::moran.test(
  residuos_ordenados,
  listw = pesos,
  zero.policy = TRUE
)

print(teste_moran)

# 8. Teste por permutações
cat("\nI DE MORAN - TESTE POR PERMUTACOES:\n")

set.seed(123)

teste_moran_mc <- spdep::moran.mc(
  residuos_ordenados,
  listw = pesos,
  nsim = 999,
  zero.policy = TRUE
)

print(teste_moran_mc)

# 9. Diagrama de Moran
spdep::moran.plot(
  residuos_ordenados,
  listw = pesos,
  zero.policy = TRUE,
  xlab = "Resíduos do modelo 2",
  ylab = "Defasagem espacial dos resíduos",
  main = "Diagrama de Moran - resíduos municipais"
)



# ============================================================
# 11. MAPA ESPACIAL DOS RESIDUOS DA REGRESSAO
# ============================================================

library(ggplot2)
library(sf)

# Associar resíduos à malha municipal
mapa_residuos <- malha_rs

mapa_residuos$residuo <- residuos_ordenados

# Padronizar resíduos
mapa_residuos$residuo_padronizado <- as.numeric(
  scale(mapa_residuos$residuo)
)

# Classificar os resíduos
mapa_residuos$classe_residuo <- cut(
  mapa_residuos$residuo_padronizado,
  breaks = c(-Inf, -2, -1, 1, 2, Inf),
  labels = c(
    "Muito abaixo",
    "Abaixo",
    "Próximo de zero",
    "Acima",
    "Muito acima"
  )
)

# Construir mapa
mapa_residuos_plot <- ggplot(mapa_residuos) +
  geom_sf(
    aes(fill = residuo_padronizado),
    color = "white",
    linewidth = 0.08
  ) +
  scale_fill_gradient2(
    low = "#2166AC",
    mid = "#F7F7F7",
    high = "#B2182B",
    midpoint = 0,
    name = "Resíduo\npadronizado"
  ) +
  labs(
    title = "Distribuição espacial dos resíduos",
    subtitle = "Modelo de PIB per capita e diversificação produtiva - RS, 2021",
    caption = paste(
      "Resíduo positivo: PIB per capita observado acima do previsto.",
      "Resíduo negativo: PIB per capita observado abaixo do previsto.",
      "Fonte: DataRS/DEE-SPGG e IBGE. Elaboração própria."
    )
  ) +
  theme_minimal() +
  theme(
    axis.title = element_blank(),
    axis.text = element_blank(),
    panel.grid = element_blank(),
    legend.position = "right",
    plot.title = element_text(face = "bold")
  )

print(mapa_residuos_plot)

# Salvar figura
ggsave(
  filename = here::here(
    "04_resultados", "figuras",
    "mapa_residuos_regressao_2021.png"
  ),
  plot = mapa_residuos_plot,
  width = 10,
  height = 9,
  dpi = 300
)



# ============================================================
# 12. MORAN LOCAL - LISA
# ============================================================

# Padronizar resíduos
z_res <- as.numeric(scale(residuos_ordenados))

# Defasagem espacial dos resíduos
lag_z <- spdep::lag.listw(
  pesos,
  z_res,
  zero.policy = TRUE
)

# Moran local
lisa <- spdep::localmoran(
  z_res,
  pesos,
  zero.policy = TRUE
)

# Organizar resultados
resultado_lisa <- data.frame(
  geo_id = malha_rs$geo_id,
  residuo_z = z_res,
  lag_residuo = lag_z,
  moran_local = lisa[, 1],
  p_valor = lisa[, 5]
)

# Ajuste para múltiplos testes
resultado_lisa$p_ajustado <- p.adjust(
  resultado_lisa$p_valor,
  method = "BH"
)

# Classificação dos quadrantes
resultado_lisa$cluster <- "Não significativo"

significativo <- resultado_lisa$p_ajustado < 0.05

resultado_lisa$cluster[
  significativo &
    resultado_lisa$residuo_z > 0 &
    resultado_lisa$lag_residuo > 0
] <- "Alto-Alto"

resultado_lisa$cluster[
  significativo &
    resultado_lisa$residuo_z < 0 &
    resultado_lisa$lag_residuo < 0
] <- "Baixo-Baixo"

resultado_lisa$cluster[
  significativo &
    resultado_lisa$residuo_z > 0 &
    resultado_lisa$lag_residuo < 0
] <- "Alto-Baixo"

resultado_lisa$cluster[
  significativo &
    resultado_lisa$residuo_z < 0 &
    resultado_lisa$lag_residuo > 0
] <- "Baixo-Alto"

# Frequência dos clusters
cat("\nRESULTADOS DO MORAN LOCAL:\n")
print(table(resultado_lisa$cluster))

# Associar à malha
mapa_lisa <- malha_rs

mapa_lisa$cluster <- resultado_lisa$cluster[
  match(mapa_lisa$geo_id, resultado_lisa$geo_id)
]

# Mapa
mapa_lisa_plot <- ggplot(mapa_lisa) +
  geom_sf(
    aes(fill = cluster),
    color = "white",
    linewidth = 0.08
  ) +
  scale_fill_manual(
    values = c(
      "Alto-Alto" = "#B2182B",
      "Baixo-Baixo" = "#2166AC",
      "Alto-Baixo" = "#EF8A62",
      "Baixo-Alto" = "#67A9CF",
      "Não significativo" = "#E5E5E5"
    )
  ) +
  labs(
    title = "Clusters espaciais dos resíduos - LISA",
    subtitle = "Modelo de PIB per capita e diversificação, RS, 2021",
    fill = "Cluster",
    caption = "Significância local ajustada pelo método Benjamini-Hochberg."
  ) +
  theme_minimal() +
  theme(
    axis.title = element_blank(),
    axis.text = element_blank(),
    panel.grid = element_blank()
  )

print(mapa_lisa_plot)