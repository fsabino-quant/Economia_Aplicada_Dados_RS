# Salvar diagnóstico dos vizinhos de Camaquã e Panambi

resultados_vizinhos <- do.call(rbind, lapply(
  c("Camaquã", "Panambi"),
  function(municipio) {
    i <- which(malha_rs$name_muni == municipio)
    j <- vizinhos[[i]]
    
    data.frame(
      municipio_referencia = municipio,
      municipio_vizinho = malha_rs$name_muni[j],
      residuo_padronizado = residuos_padronizados[j],
      residuo_proprio = residuos_padronizados[i],
      defasagem_espacial = defasagem_residuos[i]
    )
  }
))

write.csv(
  resultados_vizinhos,
  here::here(
    "04_resultados",
    "diagnostico_vizinhos_camaqua_panambi_2021.csv"
  ),
  row.names = FALSE,
  fileEncoding = "UTF-8"
)