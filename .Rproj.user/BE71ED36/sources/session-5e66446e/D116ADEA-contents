
# ============================================================
# MÓDULO 01 - AUDITORIA DA API DATARS
# Projeto: Economia Aplicada e Dados Econômicos - RS
# ============================================================

library(tidyverse)
library(here)
library(dataRS)

# 1. Verificar autenticação
stopifnot(nzchar(Sys.getenv("MY_API_KEY")))

cat("Chave de API identificada.\n")

# 2. Consultar estrutura temática
arvore <- dataRS::tree()

# 3. Consultar variáveis
variaveis <- dataRS::vars()

# 4. Consultar fontes
fontes_datars <- dataRS::source()

# 5. Consultar unidades de medida
unidades <- dataRS::um()

# 6. Examinar estruturas
cat("\n--- ÁRVORE DE VARIÁVEIS ---\n")
str(arvore)

cat("\n--- VARIÁVEIS ---\n")
str(variaveis)

cat("\n--- FONTES ---\n")
str(fontes_datars)

cat("\n--- UNIDADES ---\n")
str(unidades)

# 7. Salvar objetos brutos para inspeção
saveRDS(
  list(
    arvore = arvore,
    variaveis = variaveis,
    fontes = fontes_datars,
    unidades = unidades
  ),
  here("01_dados", "raw", "auditoria_inicial_datars.rds")
)

cat("\nAuditoria inicial concluída.\n")
