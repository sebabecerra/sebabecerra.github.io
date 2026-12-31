## ---- r-datos ----
library(ggplot2)
library(patchwork)

mensual <- read.csv("datos/indice_mensual.csv")
head(mensual, 3)
nrow(mensual)

## ---- r-retornos ----
diciembre <- subset(mensual, substr(mes, 6, 7) == "12")
n <- nrow(diciembre)
retornos <- data.frame(
  anio = as.integer(substr(diciembre$mes[-1], 1, 4)),
  retorno = round(100 * (diciembre$nivel[-1] / diciembre$nivel[-n] - 1), 1))
tail(retornos, 3)

## ---- r-resumen ----
promedio <- mean(retornos$retorno)
cerca <- sum(abs(retornos$retorno - promedio) <= 2)
c(nrow(retornos), round(promedio, 1), cerca, round(100 * mean(retornos$retorno > 0)))
range(retornos$retorno)

## ---- r-primero ----
ggplot(retornos, aes(retorno)) +
  geom_histogram(bins = 30) +
  labs(title = "Lo que entrega el programa", y = "años")

## ---- r-guardar0 ----
ggsave("img/cap12-primero-r.png", width = 7, height = 3, dpi = 200)

## ---- r-columnas ----
en_columna <- function(r, ancho = 10) floor(r / ancho) * ancho
en_columna(c(14.7, 3, -3, -44))

retornos$columna <- pmin(pmax(en_columna(retornos$retorno), -50), 50)
table(retornos$columna)

## ---- r-anchos ----
paneles <- c("5 puntos: muchos picos", "10 puntos: se ve la forma", "20 puntos: se pierde la forma")
datos_anchos <- do.call(rbind, lapply(1:3, function(i) {
  a <- c(5, 10, 20)[i]
  as.data.frame(table(x = en_columna(retornos$retorno, a)), stringsAsFactors = FALSE) |>
    transform(x = as.numeric(x) + a / 2, a = a, grupo = paneles[i])
}))
ggplot(datos_anchos, aes(x, Freq, width = 0.9 * a)) +
  geom_col(fill = "#257de0") +
  facet_wrap(vars(factor(grupo, paneles)), scales = "free_y") +
  scale_x_continuous(breaks = c(-40, 0, 40), labels = c("-40%", "0%", "40%")) +
  labs(title = "El mismo índice con tres anchos de columna", caption = "Datos simulados: índice inventado.") +
  theme_minimal(base_size = 11) +
  theme(panel.grid = element_blank(), axis.text.y = element_blank(), axis.title = element_blank(),
        strip.text = element_text(hjust = 0), plot.title = element_text(face = "bold"),
        plot.caption = element_text(colour = "#666666", hjust = 0))

## ---- r-guardar1 ----
ggsave("img/cap12-anchos-r.png", width = 7, height = 3.2, dpi = 200, bg = "white")

## ---- r-filas ----
fichas <- retornos[order(retornos$columna, retornos$retorno, retornos$anio), ]  # de peor a mejor dentro de cada columna
fichas$fila <- ave(fichas$retorno, fichas$columna, FUN = seq_along) - 1  # la primera ficha va en la fila 0
print(subset(fichas, columna == 40), row.names = FALSE)

## ---- r-coordenadas ----
an <- 84; al <- 38; hueco <- 4  # medidas de una ficha, las del original
fichas$x <- (fichas$columna + 50) / 10 * (an + hueco)
fichas$y <- fichas$fila * (al + hueco)
print(subset(fichas, anio == 2025), row.names = FALSE)

## ---- r-esquinas ----
# x, y: esquina inferior izquierda de la ficha; r: radio
esquinas <- function(x, y, r = 7) {
  t <- seq(0, pi / 2, length.out = 8)
  k <- rep(0:3, each = 8)
  cx <- c(x + an - r, x + r, x + r, x + an - r)
  cy <- c(y + al - r, y + al - r, y + r, y + r)
  data.frame(px = cx[k + 1] + r * cos(t + k * pi / 2),
             py = cy[k + 1] + r * sin(t + k * pi / 2))
}

una <- esquinas(0, 0)
ggplot(una, aes(px, py)) +
  geom_polygon(fill = "#8fd07a") +
  geom_point(size = 1.6) +
  coord_equal() +
  labs(title = "Una ficha son 32 puntos, ocho por esquina", x = NULL, y = NULL) +
  theme_minimal(base_size = 11) +
  theme(plot.title = element_text(face = "bold"), panel.grid.minor = element_blank())

## ---- r-guardar2 ----
ggsave("img/cap12-ficha-r.png", width = 7, height = 3.6, dpi = 200, bg = "white")

## ---- r-cuerpo ----
cuerpo <- do.call(rbind, lapply(seq_len(nrow(fichas)), function(i) {
  cbind(esquinas(fichas$x[i], fichas$y[i]), anio = fichas$anio[i], columna = fichas$columna[i])
}))  # los 32 puntos de cada una de las 151 fichas
dim(cuerpo)

## ---- r-colores ----
colores <- c("-50" = "#a51d2d", "-40" = "#a51d2d", "-30" = "#cf3a2f", "-20" = "#ff5a36",
             "-10" = "#f39c4a", "0" = "#cfcb5d", "10" = "#8fd07a", "20" = "#54d49a",
             "30" = "#40c8c8", "40" = "#2b8fd8", "50" = "#2563b8")

# negro o blanco, según la luminosidad del fondo
tinta <- function(color) {
  rgb <- col2rgb(color) / 255
  lin <- ifelse(rgb <= 0.04045, rgb / 12.92, ((rgb + 0.055) / 1.055)^2.4)
  luz <- colSums(lin * c(0.2126, 0.7152, 0.0722))
  ifelse(luz < 0.18, "#ffffff", "#111111")
}
setNames(tinta(colores), names(colores))

## ---- r-pintar ----
ultimo <- fichas$anio == max(fichas$anio)  # la ficha del último año es oscura, con borde claro
fichas$color <- ifelse(ultimo, "#111111", colores[as.character(fichas$columna)])
fichas$borde <- ifelse(ultimo, "#f5f0d6", fichas$color)
fichas$letra <- ifelse(ultimo, "#f5f0d6", tinta(fichas$color))
cuerpo <- merge(cuerpo, fichas[c("anio", "color", "borde")], sort = FALSE)
print(tail(fichas[c("anio", "retorno", "color", "letra")], 3), row.names = FALSE)

## ---- r-pasos ----
lienzo <- function(p, t) p + scale_fill_identity() + scale_colour_identity() +
  coord_equal(xlim = c(-10, 974), ylim = c(-10, 1440), expand = FALSE) + labs(title = t) + theme_void() +
  theme(plot.background = element_rect(fill = "black", colour = NA), plot.margin = margin(6, 4, 4, 4),
        plot.title = element_text(colour = "#efe5bf", size = 8))
p1 <- ggplot(fichas) + geom_point(aes(x + an / 2, y + al / 2), colour = "#efe5bf", size = 0.5)
p2 <- ggplot(cuerpo, aes(px, py, group = anio)) + geom_polygon(fill = "#777777")
p3 <- ggplot(cuerpo, aes(px, py, group = anio)) +
  geom_polygon(aes(fill = colores[as.character(columna)]))
p4 <- ggplot(cuerpo) +
  geom_polygon(aes(px, py, group = anio, fill = color, colour = borde), linewidth = 0.3) +
  geom_text(aes(x + an / 2, y + al / 2, label = anio, colour = letra), fichas, size = 1.05)
lienzo(p1, "1. Un punto por año") + lienzo(p2, "2. Del punto a la ficha") + lienzo(p3, "3. El color de la columna") + lienzo(p4, "4. El año, y el último destacado") +
  plot_layout(nrow = 1) + plot_annotation(theme = theme(plot.background = element_rect(fill = "black", colour = NA)))

## ---- r-guardar3 ----
ggsave("img/cap12-pasos-r.png", width = 9, height = 3.55, dpi = 250, bg = "black")

## ---- r-final ----
marcas <- data.frame(k = seq(-50, 50, 10))
ggplot(cuerpo) +
  geom_polygon(aes(px, py, group = anio, fill = color, colour = borde), linewidth = 0.5) +
  geom_text(aes(x + an / 2, y + al / 2, label = anio, colour = letra), fichas,
            size = 2.6, fontface = "bold") +
  geom_text(aes((k + 50) / 10 * (an + hueco) + an / 2, -30, label = paste0(k, "%")), marcas,
            colour = "#efe5bf", size = 3.2) +
  scale_fill_identity() + scale_colour_identity() +
  coord_equal(xlim = c(-6, 970), ylim = c(-50, 1432), expand = FALSE) +
  labs(title = "El año promedio casi nunca ocurre", subtitle = "Retorno anual de un índice inventado, 1875 a 2025. El promedio es 11,1%,\ny solo 13 de 151 años quedaron a menos de 2 puntos de él", caption = "Cada columna parte en el número de abajo y abarca 10 puntos; las de los extremos juntan el resto.\nDatos simulados: no corresponden a lo que pasó en esos años.") +
  theme_void() +
  theme(plot.background = element_rect(fill = "black", colour = NA), plot.margin = margin(14, 12, 10, 12),
        plot.title = element_text(colour = "#ff5b32", face = "bold", size = 19),
        plot.subtitle = element_text(colour = "#efe5bf", size = 9.5, lineheight = 1.2, margin = margin(6, 0, 8, 0)),
        plot.caption = element_text(colour = "#b8b8b8", size = 7.5, hjust = 0, lineheight = 1.2))

## ---- r-guardar4 ----
ggsave("img/cap12-final-r.png", width = 7, height = 11.1, dpi = 200, bg = "black")
