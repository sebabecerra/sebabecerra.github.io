## ---- r-datos ----
library(ggplot2)

precios <- read.csv("datos/precios_diarios.csv")
precios$fecha <- as.Date(precios$fecha)
print(tail(precios, 3), row.names = FALSE)

## ---- r-preparar ----
preparar <- function(precios, serie) {
  d <- data.frame(fecha = precios$fecha, p = precios[[serie]])
  d <- d[!is.na(d$p), ]
  d$anio <- as.integer(format(d$fecha, "%Y"))
  cierre <- tapply(d$p, d$anio, function(x) x[length(x)])
  d$variacion <- 100 * (d$p / cierre[as.character(d$anio - 1)] - 1)
  d <- d[!is.na(d$variacion), ]
  d$dia <- ave(d$anio, d$anio, FUN = seq_along)
  d
}
brent <- preparar(precios, "brent")
actual <- subset(brent, anio == 2026)
print(actual[c(1, which.max(actual$variacion), nrow(actual)), ], digits = 4, row.names = FALSE)

## ---- r-espagueti ----
ggplot(brent, aes(dia, variacion, colour = factor(anio))) +
  geom_line(linewidth = 0.4) +
  labs(title = "Treinta y nueve años, treinta y nueve colores", x = NULL, y = NULL, colour = NULL) +
  theme_minimal(base_size = 11) +
  theme(legend.text = element_text(size = 6), legend.key.height = unit(3, "mm"), plot.title = element_text(face = "bold"))

## ---- r-guardar0 ----
ggsave("img/cap15-espagueti-r.png", width = 7, height = 3.6, dpi = 200, bg = "white")

## ---- r-lugar ----
for (k in c(20, 66, 150, 248)) {
  d <- brent[brent$dia == k, ]
  d <- d[order(-d$variacion), ]
  lugar <- which(d$anio == 2026)
  o <- d[d$anio < 2026, ][1, ]
  cat(k, lugar, round(d$variacion[lugar], 1), "|", o$anio, round(o$variacion, 1), "\n")
}

## ---- r-dibujar ----
nombres <- strsplit("ene,feb,mar,abr,may,jun,jul,ago,sep,oct,nov,dic", ",")[[1]]
inicio_mes <- as.vector(tapply(actual$dia, format(actual$fecha, "%m"), min))
por_ciento <- function(x) paste0(x, "%")

dibujar <- function(d, color = "#ffb000", salto = 1) {
  actual <- d[d$anio == 2026, ]
  k <- seq(1, 12, by = salto)
  ggplot(d, aes(dia, variacion)) +
    geom_line(aes(group = anio), d[d$anio < 2026, ], colour = "white", alpha = 0.22, linewidth = 0.3) +
    geom_hline(yintercept = 0, colour = "white", alpha = 0.6, linewidth = 0.3) +
    geom_line(data = actual, colour = color, linewidth = 1.05) +
    geom_point(data = actual[nrow(actual), ], colour = color, size = 1.8) +
    scale_x_continuous(breaks = inicio_mes[k], labels = nombres[k]) +
    scale_y_continuous(labels = por_ciento) +
    labs(x = NULL, y = NULL) +
    theme_minimal(base_size = 10) +
    theme(plot.background = element_rect(fill = "black", colour = NA), panel.grid.minor = element_blank(),
          panel.grid.major.x = element_blank(), panel.grid.major.y = element_line(colour = "#1c1c1c"),
          axis.text = element_text(colour = "#c8c8c8", size = 8), plot.margin = margin(10, 8, 8, 8),
          plot.title.position = "plot", plot.caption.position = "plot",
          plot.title = element_text(colour = color, face = "bold", size = 13),
          plot.subtitle = element_text(colour = "#b8b8b8", size = 8.6),
          plot.caption = element_text(colour = "#b8b8b8", size = 7.8, hjust = 0))
}

## ---- r-final ----
ultimo <- do.call(rbind, lapply(c(1999, 2009, 2008), function(a) tail(brent[brent$anio == a, ], 1)))
maximo <- actual[which.max(actual$variacion), ]
dibujar(brent) +
  geom_text(aes(dia + 3, label = anio), ultimo, colour = "#c8c8c8", hjust = 0, size = 3) +
  annotate("text", x = maximo$dia - 4, y = maximo$variacion + 5, label = "7 de abril: +125%",
           colour = "#ffb000", fontface = "bold", hjust = 1, size = 3.5) +
  annotate("label", x = 250, y = tail(actual$variacion, 1) - 9, label = "2026: +52%", fill = "black", label.size = 0,
           colour = "#ffb000", fontface = "bold", hjust = 0, size = 3.5) +
  coord_cartesian(xlim = c(0, 292), ylim = c(-92, 158), expand = FALSE, clip = "off") +
  labs(title = "Nunca, a esa altura del año, el petróleo había subido tanto", subtitle = "Precio del Brent, variación desde el cierre del año anterior. 2026 en ámbar, cada año desde 1988 en gris", caption = "Datos al 22 de diciembre de 2026. Alineados por día de operación. Fuente: EIA.")

## ---- r-guardar1 ----
ggsave("img/cap15-final-r.png", width = 7, height = 5, dpi = 200, bg = "black")

## ---- r-paneles ----
library(patchwork)

panel <- function(s, t, color, limites) {
  d <- preparar(precios, s)
  v <- tail(d$variacion, 1)
  dibujar(d, color, 3) +
    coord_cartesian(ylim = limites) +
    labs(title = sprintf("%s: %+.0f%%", t, v)) +
    theme(plot.title = element_text(size = 10), plot.margin = margin(4, 6, 4, 4))
}
(panel("brent", "Petróleo Brent", "#ffb000", c(-100, 155)) + panel("wti", "Petróleo WTI", "#ff7a3d", c(-100, 155))) /
  (panel("real", "Dólar en reales", "#3ddc84", c(-40, 85)) + panel("yen", "Dólar en yenes", "#4cc3ff", c(-40, 85))) +
  plot_annotation(title = "El año raro del petróleo no fue un año raro para las monedas", subtitle = "Variación desde el cierre del año anterior. Cada fila tiene su propia escala", caption = "El WTI cerró bajo cero el 20 de abril de 2020; esa línea sigue fuera del panel. Fuentes: EIA y Reserva Federal (H.10).",
                  theme = theme(plot.background = element_rect(fill = "black", colour = NA),
                                plot.title = element_text(colour = "white", face = "bold", size = 12),
                                plot.subtitle = element_text(colour = "#b8b8b8", size = 8.6),
                                plot.caption = element_text(colour = "#b8b8b8", size = 7, hjust = 0)))

## ---- r-guardar2 ----
ggsave("img/cap15-paneles-r.png", width = 7, height = 5.8, dpi = 200, bg = "black")

## ---- r-activos ----
activos <- read.csv("datos/activos_simulados.csv")
todos <- cbind(precios[c("fecha", "wti")], activos[-1])
nombres_series <- names(todos)[-1]
series <- setNames(lapply(nombres_series, function(s) preparar(todos, s)), nombres_series)
for (s in nombres_series) {
  d <- series[[s]]
  fin <- tapply(d$variacion, d$anio, function(x) x[length(x)])
  cat(s, length(fin), round(range(d$variacion), 1), "|", round(fin["2026"], 1), sum(fin > fin["2026"]) + 1, "\n")
}

## ---- r-ficha ----
ficha <- function(d, nombre, unidad, fuente, limites) {
  v <- tail(d$variacion, 1)
  rango <- range(d$variacion)
  d$variacion[d$variacion < limites[1]] <- NA  # lo que cae bajo el marco no se dibuja, pero sí se informa
  alto <- diff(limites)
  pon <- function(x, y, t, ...) annotate("text", x = x * 262, y = limites[1] + y * alto, label = chartr("-.", "−,", t), vjust = 1, ...)
  dibujar(d, "#ffd166", 2) +
    pon(-0.1, 1.33, nombre, colour = "white", size = 3.5, fontface = "bold", hjust = 0) +
    pon(-0.1, 1.215, unidad, colour = "#9aa0aa", size = 2.5, hjust = 0) +
    pon(0.36, 1.32, "2026:", colour = "#c8c8c8", size = 2.8, hjust = 0) +
    pon(0.485, 1.32, sprintf("%+.1f%%", v), colour = if (v > 0) "#7dff9b" else "#ff7070", size = 2.8, fontface = "bold", hjust = 0) +
    pon(0.69, 1.32, "al 22 dic", colour = "#c8c8c8", size = 2.8, hjust = 0) +
    pon(0.36, 1.21, sprintf("mínimo %+.1f%%", rango[1]), colour = "#c8c8c8", size = 2.8, hjust = 0) +
    pon(0.69, 1.21, sprintf("máximo %+.1f%%", rango[2]), colour = "#c8c8c8", size = 2.8, hjust = 0) +
    pon(-0.1, -0.13, paste0("Fuente: ", fuente), colour = "#9aa0aa", size = 2.3, hjust = 0) +
    pon(1, -0.13, paste0(min(d$anio), "–2026"), colour = "#9aa0aa", size = 2.3, hjust = 1) +
    coord_cartesian(xlim = c(0, 262), ylim = limites, expand = FALSE, clip = "off") +
    theme(plot.margin = margin(46, 8, 18, 8))
}

## ---- r-tablero ----
fichas <- list(
  list("wti", "Petróleo WTI", "dólares por barril", "EIA", c(-100, 155)), list("metal", "Un metal precioso", "dólares por onza", "simulado", c(-45, 75)),
  list("bolsa_1", "Bolsa grande", "nivel del índice", "simulado", c(-60, 60)), list("bolsa_2", "Bolsa pequeña", "nivel del índice", "simulado", c(-45, 190)))
wrap_plots(lapply(fichas, function(k) ficha(series[[k[[1]]]], k[[2]], k[[3]], k[[4]], k[[5]])), ncol = 2) +
  plot_annotation(title = "De cuatro precios, solo el petróleo tuvo un 2026 fuera de lo común", subtitle = "Variación desde el cierre del año anterior. 2026 en amarillo y los años anteriores en gris", caption = "El petróleo es un dato real. El metal y las dos bolsas son simulados. Mínimo y máximo de toda la historia de cada serie.",
                  theme = theme(plot.background = element_rect(fill = "black", colour = NA),
                                plot.title = element_text(colour = "#ffd166", face = "bold", size = 12.5),
                                plot.subtitle = element_text(colour = "#b8b8b8", size = 8.4, margin = margin(3, 0, 6, 0)),
                                plot.caption = element_text(colour = "#b8b8b8", size = 7, hjust = 0)))

## ---- r-guardar4 ----
ggsave("img/cap15-tablero-r.png", width = 7, height = 6.4, dpi = 200, bg = "black")
