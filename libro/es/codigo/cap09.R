## ---- r-datos ----
library(plotly)

estrechos <- read.csv("datos/estrechos.csv")
estrechos$cambio <- 100 * (estrechos$q2025s1 / estrechos$q2023 - 1)
estrechos$parte <- 100 * estrechos$q2025s1 / 79.8
print(estrechos[c("estrecho", "q2023", "q2025s1", "cambio", "parte")], digits = 2, row.names = FALSE)

## ---- r-primero ----
primero <- plot_ly(estrechos, type = "scattergeo", mode = "markers",
                   lon = ~lon, lat = ~lat, size = ~q2025s1)

## ---- r-mapa ----
numero <- function(x, formato) sub("[.]", ",", sprintf(formato, x))
estrechos$rotulo <- with(estrechos, paste0(
  "<b>", estrecho, "</b><br>", numero(q2025s1, "%.1f"), " millones de barriles diarios<br>",
  numero(parte, "%.0f"), "% del petróleo que viaja por mar<br>", numero(cambio, "%+.0f"), "% desde 2023"))
estrechos$color <- ifelse(estrechos$cambio < 0, "#f47230", "#257de0")
posicion <- c("bottom center", "middle right", "top center", "middle left",
              "top center", "bottom left", "top right", "bottom center")

mapa <- plot_ly(estrechos, type = "scattergeo", mode = "markers+text",
                lon = ~lon, lat = ~lat, text = ~estrecho, textposition = posicion,
                hovertext = ~rotulo, hoverinfo = "text",
                marker = list(size = ~q2025s1, sizemode = "area", sizeref = 0.022, opacity = 0.8,
                              color = ~color, line = list(color = "white", width = 1))) |>
  layout(title = list(text = "<b>El petróleo dejó el mar Rojo<br>y dio la vuelta por África</b>", x = 0.02, xanchor = "left"),
         geo = list(projection = list(type = "natural earth"),
                    lonaxis = list(range = c(-95, 125)), lataxis = list(range = c(-48, 68)),
                    showland = TRUE, landcolor = "#e9ecef", showcountries = FALSE,
                    showcoastlines = FALSE, showframe = FALSE),
         dragmode = FALSE, margin = list(l = 0, r = 0, b = 0, t = 70))

## ---- r-precio ----
brent <- read.csv("datos/brent.csv")
brent$fecha <- as.Date(brent$fecha)
precio <- plot_ly(brent, x = ~fecha, y = ~precio, type = "scatter", mode = "lines",
                  line = list(color = "#257de0", width = 2),
                  hovertemplate = "%{x|%d-%m-%Y}<br><b>%{y:.1f}</b> dólares por barril<extra></extra>") |>
  layout(title = list(text = "<b>Petróleo Brent, dólares por barril</b>", x = 0.02, xanchor = "left"), separators = ",.",
         hovermode = "x", yaxis = list(title = "", rangemode = "tozero", fixedrange = TRUE),
         xaxis = list(title = "", fixedrange = TRUE, tickformat = "%d/%m/%y", nticks = 5, rangeselector = list(buttons = list(
           list(count = 3, step = "month", stepmode = "backward", label = "3 meses"),
           list(count = 1, step = "year", stepmode = "backward", label = "1 año"),
           list(step = "all", label = "Todo")))))

## ---- r-publicar ----
htmlwidgets::saveWidget(mapa, "mapa.html", selfcontained = TRUE)
paste(round(file.size("mapa.html") / 1e6, 1), "MB")

## ---- r-fija ----
library(ggplot2)
estrechos$estrecho <- reorder(estrechos$estrecho, estrechos$q2025s1)
p <- ggplot(estrechos, aes(y = estrecho)) +
  geom_segment(aes(x = q2023, xend = q2025s1, yend = estrecho, colour = color), linewidth = 1.6) +
  geom_point(aes(x = q2023), colour = "#9aa3ad", size = 3) +
  geom_point(aes(x = q2025s1, colour = color), size = 3.6) +
  geom_text(aes(x = pmax(q2023, q2025s1) + 0.6, label = paste0(numero(cambio, "%+.0f"), "%")),
            hjust = 0, size = 3.5) +
  scale_colour_identity() +
  scale_x_continuous(limits = c(0, 27)) +
  labs(title = "El petróleo dejó el mar Rojo y dio la vuelta por África", subtitle = "Millones de barriles diarios que pasan por cada estrecho, 2023 (gris) y primer semestre de 2025", caption = "Un mismo barril puede pasar por varios estrechos. Fuente: EIA, marzo de 2026.") +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.y = element_blank(),
        axis.title = element_blank(), plot.title.position = "plot", plot.caption.position = "plot",
        plot.title = element_text(face = "bold"), axis.text.y = element_text(colour = "#191919"),
        plot.subtitle = element_text(colour = "#666666", size = 9.5),
        plot.caption = element_text(colour = "#666666", hjust = 0))
p

## ---- r-guardar1 ----
ggsave("img/cap09-fija-r.png", p, width = 7, height = 4, dpi = 200, bg = "white")
