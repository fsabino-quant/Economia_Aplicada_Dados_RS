# Gráfico da relação entre diversificação e PIB per capita

library(ggplot2)
library(dplyr)

grafico_regressao <- ggplot(
  base_analise,
  aes(x = entropia_normalizada, y = log_pib_pc)
) +
  geom_point(alpha = 0.55, size = 1.8) +
  geom_smooth(
    method = "lm",
    formula = y ~ x,
    se = TRUE,
    color = "#2166AC",
    fill = "#A6CEE3"
  ) +
  labs(
    title = "Diversificação produtiva e PIB per capita",
    subtitle = "497 municípios do Rio Grande do Sul - 2021",
    x = "Entropia normalizada",
    y = "Logaritmo do PIB per capita",
    caption = "Fonte: elaboração própria com dados da DataRS."
  ) +
  theme_minimal(base_size = 12)

print(grafico_regressao)

ggsave(
  here::here(
    "04_resultados",
    "figuras",
    "grafico_regressao_entropia_pibpc_2021.png"
  ),
  grafico_regressao,
  width = 9,
  height = 6,
  dpi = 300
)
