# ============================================================
# ECONOMIA APLICADA E DADOS ECONÔMICOS
# Projeto: Rio Grande do Sul
# Arquivo: 00_setup.R
# ============================================================

# Execute este script a partir do projeto .Rproj.

# 1. Pacotes essenciais para a primeira etapa
pacotes <- c(
  "tidyverse",
  "here",
  "janitor",
  "lubridate",
  "skimr"
)

# 2. Instalação dos pacotes ausentes
instalar <- pacotes[
  !pacotes %in% rownames(installed.packages())
]

if (length(instalar) > 0) {
  install.packages(instalar)
}

# 3. Carregamento
invisible(
  lapply(pacotes, library, character.only = TRUE)
)

# 4. Estrutura de diretórios
diretorios <- c(
  "01_dados/raw",
  "01_dados/interim",
  "01_dados/processed",
  "04_resultados/tabelas",
  "04_resultados/figuras",
  "04_resultados/mapas"
)

invisible(
  lapply(
    diretorios,
    dir.create,
    recursive = TRUE,
    showWarnings = FALSE
  )
)

# 5. Verificação do projeto
cat("Diretório do projeto:", here::here(), "\n")
cat("Pacotes essenciais carregados.\n")

# 6. Informações do ambiente
sessionInfo()

# NOTA:
# O pacote dataRS é instalado separadamente via GitHub.
# Não use install.packages("dataRS") sem confirmar sua
# disponibilidade no CRAN.
#
# Após a auditoria do repositório, a instalação poderá ser:
# install.packages("remotes")
# remotes::install_github("fernandoilcruz/dataRS")
#
# Não inclua a chave da API neste script.
# Configure credenciais localmente no arquivo .Renviron.
