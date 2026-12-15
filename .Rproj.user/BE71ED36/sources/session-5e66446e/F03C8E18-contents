
# ============================================================
# MÓDULO 01 - INVENTÁRIO DE FONTES
# Projeto: Economia Aplicada e Dados Econômicos
# ============================================================

library(tidyverse)
library(here)

# 1. Verificar diretório do projeto
cat("Projeto:", here::here(), "\n")

# 2. Garantir que a pasta de referências exista
dir.create(
  here("06_referencias"),
  recursive = TRUE,
  showWarnings = FALSE
)

# 3. Inventário inicial
fontes <- tibble::tribble(
  ~fonte, ~url, ~papel, ~observacoes,
  
  "DataRS",
  "https://data.rs.gov.br/index.php",
  "Indicadores socioeconômicos do RS",
  "Auditar frequência, geografia e cobertura",
  
  "API DataRS",
  "https://integra.ped.rs.gov.br/api-details#api=dee-dados-hml&operation=agregacao-geogrfica",
  "Acesso automatizado",
  "Confirmar endpoints e versões disponíveis",
  
  "Pacote dataRS",
  "https://github.com/fernandoilcruz/dataRS",
  "Cliente R para API",
  "Auditar funções, autenticação e testes",
  
  "Invest RS / RS em Dados",
  "https://investrs.org.br/rs-em-dados/",
  "Mapas e indicadores territoriais",
  "Verificar dados exportáveis e metadados",
  
  "RS em Dados",
  "https://rsemdados.com.br/",
  "Exploração territorial",
  "Verificar opções de download"
)

# 4. Visualizar
print(fontes, n = Inf)

# 5. Salvar
arquivo <- here(
  "06_referencias",
  "inventario_fontes_inicial.csv"
)

readr::write_csv(fontes, arquivo)

cat("\nArquivo salvo em:\n", arquivo, "\n")
