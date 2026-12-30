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
