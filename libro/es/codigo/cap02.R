## ---- r-datos ----
library(ggplot2)
library(patchwork)  # para juntar varios gráficos

bancos <- data.frame(banco = paste("Banco", 1:5),
                     cuota = c(20, 23, 17, 21, 19))
bancos

## ---- r-primero ----
p1 <- ggplot(bancos, aes("", cuota, fill = banco)) +
  geom_col() +
  coord_polar(theta = "y")
p1

## ---- r-guardar1 ----
ggsave("img/cap02-primero-r.png", p1, width = 6, height = 3.6, dpi = 200, bg = "white")

## ---- r-cortado ----
bancos$banco <- reorder(bancos$banco, -bancos$cuota)  # de mayor a menor

limpio <- theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
        axis.title = element_blank(), plot.title = element_text(size = 11))

barras <- ggplot(bancos, aes(banco, cuota)) +
  geom_col(fill = "#257de0", width = 0.7) +
  scale_y_continuous(expand = c(0, 0)) + limpio

p2 <- (barras + coord_cartesian(ylim = c(16, 24)) + labs(title = "El eje parte en 16")) +
  (barras + labs(title = "El eje parte en 0"))
p2

## ---- r-guardar2 ----
ggsave("img/cap02-cortado-r.png", p2, width = 7, height = 3.4, dpi = 200, bg = "white")

## ---- r-colores ----
a_lineal <- function(x) ifelse(x <= 0.04045, x / 12.92, ((x + 0.055) / 1.055)^2.4)
a_pantalla <- function(x) {
  x <- pmin(pmax(x, 0), 1)
  ifelse(x <= 0.0031308, 12.92 * x, 1.055 * x^(1 / 2.4) - 0.055)
}
aplicar <- function(colores, matriz) {
  rgb(t(a_pantalla(matriz %*% a_lineal(col2rgb(colores) / 255))))
}

a_gris <- matrix(c(0.2126, 0.7152, 0.0722), 3, 3, byrow = TRUE)
deutan <- matrix(c( 0.367322, 0.860646, -0.227968,
                     0.280085, 0.672501,  0.047413,
                    -0.011820, 0.042940,  0.968881), 3, 3, byrow = TRUE)

aplicar(c("#d62728", "#2ca02c"), deutan)  # rojo y verde, vistos con deuteranopía

## ---- r-mapa ----
mapa <- expand.grid(x = 1:24, y = 1:12)
mapa$z <- exp(-((mapa$x - 12.5)^2 / 90 + (mapa$y - 6.5)^2 / 25))

pintar <- function(paleta) {
  colorRampPalette(paleta)(101)[round(100 * mapa$z) + 1]
}
arcoiris <- pintar(c("#00007f", "#0000ff", "#00ffff", "#ffff00", "#ff0000", "#7f0000"))
un_tono <- pintar(c("#eef5fd", "#7bb0ed", "#12519b"))

panel <- function(color, titulo) {
  ggplot(mapa, aes(x, y)) +
    geom_raster(fill = color) +
    coord_equal(expand = FALSE) +
    labs(title = titulo) +
    theme_void(base_size = 11) +
    theme(plot.margin = margin(4, 8, 4, 8), plot.title = element_text(margin = margin(b = 4)))
}
p3 <- panel(arcoiris, "Arcoíris") + panel(un_tono, "Un solo tono") +
  panel(aplicar(arcoiris, a_gris), "Arcoíris, en gris") +
  panel(aplicar(un_tono, a_gris), "Un solo tono, en gris")
p3

## ---- r-guardar3 ----
ggsave("img/cap02-mapa-r.png", p3, width = 7, height = 4.3, dpi = 200, bg = "white")

## ---- r-daltonismo ----
meses <- 1:12
series <- data.frame(mes = rep(meses, 2),
                     valor = c(3 + 0.25 * meses, 6 - 0.2 * meses),
                     serie = rep(1:2, each = 12))

lineas <- function(colores, titulo) {
  ggplot(series, aes(mes, valor, colour = factor(serie))) +
    geom_line(linewidth = 1.6) +
    scale_colour_manual(values = colores, guide = "none") +
    labs(title = titulo) + limpio +
    theme(axis.text = element_blank())
}
rojo_verde <- c("#d62728", "#2ca02c")
azul_naranja <- c("#257de0", "#f47230")
p4 <- lineas(rojo_verde, "Rojo y verde") + lineas(azul_naranja, "Azul y naranja") +
  lineas(aplicar(rojo_verde, deutan), "Rojo y verde, con deuteranopía") +
  lineas(aplicar(azul_naranja, deutan), "Azul y naranja, con deuteranopía")
p4

## ---- r-guardar4 ----
ggsave("img/cap02-daltonismo-r.png", p4, width = 7, height = 4.3, dpi = 200, bg = "white")

## ---- r-final ----
# en el orden de su número, para no dar pistas
bancos$banco <- factor(bancos$banco, levels = paste("Banco", 1:5), labels = 1:5)

base <- ggplot(bancos, aes(banco, 1)) + theme_void(base_size = 11) +
  theme(plot.title = element_text(hjust = 0.5, margin = margin(b = 6)))

angulo <- ggplot(bancos, aes("", cuota, group = banco)) +
  geom_col(fill = "#257de0", colour = "white", linewidth = 1) +
  geom_text(aes(x = 1.15, label = banco), position = position_stack(vjust = 0.5),
            colour = "white") +
  coord_polar(theta = "y") + labs(title = "Ángulo") +
  theme_void(base_size = 11) + theme(plot.title = element_text(hjust = 0.5))

area <- base +
  geom_point(aes(size = cuota), colour = "#257de0") +
  geom_text(aes(label = banco), colour = "white") +
  scale_size_area(max_size = 15, guide = "none") +
  scale_x_discrete(expand = expansion(add = 0.7)) + labs(title = "Área")

color <- base +
  geom_tile(aes(fill = cuota), width = 0.92, height = 0.5) +
  geom_text(aes(label = banco), y = 0.65) +
  scale_fill_gradient(low = "#a8cbf4", high = "#12519b", limits = c(15, 25), guide = "none") +
  scale_y_continuous(limits = c(0.5, 1.5)) + labs(title = "Color")

largo <- ggplot(bancos, aes(banco, cuota)) +
  geom_col(fill = "#257de0", width = 0.7) +
  labs(title = "Largo") + limpio +
  theme(panel.grid = element_blank(), axis.text.y = element_blank(),
        plot.title = element_text(hjust = 0.5))

p5 <- (wrap_elements(angulo) + area + color + largo) +
  plot_annotation(
    title = "Las mismas cinco cifras: en las barras el orden se ve, en las otras se busca",
    subtitle = "Cuota de mercado de los bancos 1 a 5 (%), dibujada de cuatro maneras",
    caption = "Datos simulados. De mayor a menor: Banco 2 23, Banco 4 21, Banco 1 20, Banco 5 19, Banco 3 17.",
    theme = theme(plot.title = element_text(face = "bold"),
                  plot.subtitle = element_text(colour = "#666666"),
                  plot.caption = element_text(colour = "#666666", hjust = 0))
  )
p5

## ---- r-guardar5 ----
ggsave("img/cap02-final-r.png", p5, width = 7, height = 5.4, dpi = 200, bg = "white")
