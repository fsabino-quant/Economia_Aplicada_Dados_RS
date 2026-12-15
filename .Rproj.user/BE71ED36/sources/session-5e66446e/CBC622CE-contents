
# ------------------------------------------------------------
# 6. CONSTRUIR MAPA INTERATIVO
# ------------------------------------------------------------

# Limites geograficos do Rio Grande do Sul
limites <- st_bbox(mapa_div)

mapa_interativo <- leaflet(
  data = mapa_div,
  options = leafletOptions(
    preferCanvas = TRUE
  )
) |>
  addProviderTiles(
    providers$Esri.WorldStreetMap
  ) |>
  addPolygons(
    fillColor = ~paleta(entropia_normalizada),
    fillOpacity = 0.78,
    color = "white",
    weight = 0.7,
    opacity = 1,
    label = ~geo_name,
    popup = ~popup,
    highlightOptions = highlightOptions(
      weight = 2.5,
      color = "#333333",
      fillOpacity = 0.95,
      bringToFront = TRUE
    )
  ) |>
  addLegend(
    position = "bottomright",
    pal = paleta,
    values = ~entropia_normalizada,
    title = "Diversidade produtiva",
    labFormat = labelFormat(digits = 2),
    opacity = 0.9
  ) |>
  addScaleBar(
    position = "bottomleft"
  ) |>
  fitBounds(
    lng1 = unname(as.numeric(limites["xmin"])),
    lat1 = unname(as.numeric(limites["ymin"])),
    lng2 = unname(as.numeric(limites["xmax"])),
    lat2 = unname(as.numeric(limites["ymax"]))
  )

# ------------------------------------------------------------
# 7. SALVAR MAPA
# ------------------------------------------------------------

arquivo_mapa <- file.path(
  pasta_figuras,
  "mapa_interativo_diversificacao_2021.html"
)

saveWidget(
  mapa_interativo,
  file = arquivo_mapa,
  selfcontained = FALSE
)

cat("Mapa atualizado:", arquivo_mapa, "\n")

mapa_interativo
