
# ============================================================
# ECONOMIA APLICADA E DADOS ECONÔMICOS (RS)
# 20. CORREÇÃO DAS EXTENSÕES DAS FIGURAS
# ============================================================

pasta <- here::here("04_resultados", "figuras")

arquivos <- c(
  "distribuicao_entropia_normalizada_rs_2021",
  "relacao_hhi_entropia_municipios_rs_2021"
)

for (nome in arquivos) {
  
  origem <- file.path(pasta, nome)
  destino <- paste0(origem, ".png")
  
  if (file.exists(origem) && !file.exists(destino)) {
    file.rename(origem, destino)
    cat("Extensão corrigida:", basename(destino), "\n")
  } else {
    cat("Verificar arquivo:", nome, "\n")
  }
}

cat("\nARQUIVOS FINAIS:\n")

print(list.files(
  pasta,
  pattern = "\\.png$",
  full.names = FALSE
))
