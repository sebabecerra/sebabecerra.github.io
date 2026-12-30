## ---- r-datos ----
library(ggplot2)

liga <- read.csv("datos/liga_2026.csv", encoding = "UTF-8")
head(liga, 4)

## ---- r-primero ----
p1 <- ggplot(liga, aes(equipo, puntos)) +
  geom_col()
p1

## ---- r-guardar1 ----
ggsave("img/cap01-primero-r.png", p1, width = 7, height = 3.8, dpi = 200, bg = "white")

## ---- r-neutro ----
# El orden de la tabla, con el primero arriba
liga$equipo <- factor(liga$equipo, levels = rev(liga$equipo))

p2 <- ggplot(liga, aes(puntos, equipo)) +
  geom_col(fill = "#8fa3b8", width = 0.72) +
  geom_text(aes(label = puntos), hjust = -0.35, size = 3.3, colour = "#191919") +
  scale_x_continuous(limits = c(0, 70), expand = c(0, 0)) +
  labs(title = "Puntos por equipo, Liga de Primera 2026", x = NULL, y = NULL, caption = "Fuente: Liga de Primera de Chile 2026, tabla final. Puntos en 30 partidos.") +
  theme_minimal(base_size = 12) +
  theme(panel.grid = element_blank(), axis.text.x = element_blank(),
        plot.title.position = "plot", plot.caption.position = "plot",
        plot.caption = element_text(hjust = 0, colour = "#666666", size = 8.5))
p2

## ---- r-guardar2 ----
ggsave("img/cap01-neutro-r.png", p2, width = 7, height = 4.8, dpi = 200, bg = "white")

## ---- r-funcion ----
resaltar <- function(equipos, colores, titulo, bajada) {
  liga$color <- "#d5d9de"
  liga$color[match(equipos, liga$equipo)] <- colores
  p2 +
    geom_col(aes(fill = color), data = liga, width = 0.72) +
    scale_fill_identity() +
    labs(title = titulo, subtitle = bajada) +
    theme(plot.title = element_text(face = "bold"),
          plot.subtitle = element_text(colour = "#666666"))
}

## ---- r-lideres ----
p3 <- resaltar(
  c("Colo Colo", "Universidad de Chile", "Universidad Católica"),
  "#257de0",
  "Tres equipos jugaron otro campeonato",
  "El tercero sacó 11 puntos al cuarto, lo mismo que separa al cuarto del 15.º"
)
p3

## ---- r-guardar3 ----
ggsave("img/cap01-lideres-r.png", p3, width = 7, height = 5, dpi = 200, bg = "white")

## ---- r-final ----
p4 <- resaltar(
  c("Cobresal", "Unión La Calera"),
  c("#257de0", "#f47230"),
  "Unión La Calera descendió con los mismos puntos que Cobresal",
  "Ambos terminaron con 33. Los separó la diferencia de goles"
) +
  annotate("text", x = 38, y = "Cobresal", hjust = 0, size = 3.4,
           label = "se salva, diferencia de −11") +
  annotate("text", x = 38, y = "Unión La Calera", hjust = 0, size = 3.4,
           fontface = "bold", label = "desciende, diferencia de −16")
p4

## ---- r-guardar4 ----
ggsave("img/cap01-final-r.png", p4, width = 7, height = 5, dpi = 200, bg = "white")

## ---- r-eje ----
library(patchwork)
extremos <- subset(liga, equipo %in% c("Colo Colo", "Universidad de Concepción"))
barras <- function(desde, titulo) {
  ggplot(extremos, aes(y = equipo)) +
    geom_segment(aes(x = desde, xend = puntos, yend = equipo), colour = "#257de0", linewidth = 14) +
    geom_text(aes(x = puntos, label = puntos), hjust = -0.4, size = 3.6) +
    scale_x_continuous(limits = c(desde, desde + (65 - desde) * 1.2),
                       breaks = c(desde, 65), expand = c(0, 0)) +
    labs(title = titulo, x = NULL, y = NULL) +
    theme_minimal(base_size = 12) +
    theme(panel.grid = element_blank(), plot.title = element_text(size = 11, face = "bold"),
          axis.line.x = element_line(colour = "#666666"))
}
p5 <- barras(0, "El eje parte en 0") + barras(25, "El eje parte en 25")
p5

## ---- r-guardar5 ----
ggsave("img/cap01-eje-r.png", p5, width = 7.6, height = 2.2, dpi = 200, bg = "white")
