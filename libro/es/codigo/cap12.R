## ---- r-datos ----
library(ggplot2)

retornos <- read.csv("datos/retornos.csv")
promedio <- mean(retornos$retorno)
cerca <- sum(abs(retornos$retorno - promedio) <= 2)
print(tail(retornos, 3), row.names = FALSE)
c(round(promedio, 1), cerca, round(100 * mean(retornos$retorno > 0)))

## ---- r-primero ----
ggplot(retornos, aes(retorno)) +
  geom_histogram(bins = 30) +
  labs(title = "Lo que entrega el programa", y = "años")

## ---- r-guardar0 ----
ggsave("img/cap12-primero-r.png", width = 7, height = 3, dpi = 200)

## ---- r-fichas ----
apilar <- function(d, ancho = 10) {
  d <- d[order(d$anio), ]
  d$tramo <- floor(d$retorno / ancho) * ancho
  d$fila <- ave(d$anio, d$tramo, FUN = seq_along) - 1
  d
}
fichas <- apilar(retornos)
print(tail(fichas, 3), row.names = FALSE)
table(fichas$tramo)

## ---- r-anchos ----
paneles <- c("5 puntos: muchos picos", "10 puntos: se ve la forma", "20 puntos: se pierde la forma")
d <- do.call(rbind, lapply(1:3, function(i) {
  a <- c(5, 10, 20)[i]
  cbind(apilar(retornos, a), a = a, grupo = paneles[i])
}))
ggplot(d) +
  geom_rect(aes(xmin = tramo, xmax = tramo + 0.9 * a, ymin = fila, ymax = fila + 0.8), fill = "#257de0") +
  facet_wrap(vars(factor(grupo, paneles)), scales = "free_y") +
  scale_x_continuous(breaks = c(-40, 0, 40), labels = c("-40%", "0%", "40%")) +
  labs(title = "El mismo índice con tres anchos de tramo", caption = "Datos simulados: índice inventado de 150 años.") +
  theme_minimal(base_size = 11) +
  theme(panel.grid = element_blank(), axis.text.y = element_blank(), axis.title = element_blank(),
        axis.line.x = element_line(colour = "#666666"), strip.text = element_text(hjust = 0),
        plot.title = element_text(face = "bold"), plot.caption = element_text(colour = "#666666", hjust = 0))

## ---- r-guardar1 ----
ggsave("img/cap12-anchos-r.png", width = 7, height = 3.6, dpi = 200, bg = "white")

## ---- r-esquinas ----
# x, y: esquina inferior izquierda; r: radio de las esquinas
esquinas <- function(x, y, w = 84, h = 38, r = 7) {
  t <- seq(0, pi / 2, length.out = 8)
  k <- rep(0:3, each = 8)
  cx <- c(x + w - r, x + r, x + r, x + w - r)
  cy <- c(y + h - r, y + h - r, y + r, y + r)
  data.frame(px = cx[k + 1] + r * cos(t + k * pi / 2),
             py = cy[k + 1] + r * sin(t + k * pi / 2))
}
nrow(esquinas(0, 0))

## ---- r-colores ----
colores <- c("-40" = "#cf3a2f", "-30" = "#ff5a36", "-20" = "#f39c4a", "-10" = "#cfcb5d", "0" = "#8fd07a",
             "10" = "#54d49a", "20" = "#40c8c8", "30" = "#2b8fd8", "40" = "#2563b8")

# negro o blanco, según la luminosidad del fondo
tinta <- function(color) {
  rgb <- col2rgb(color) / 255
  lin <- ifelse(rgb <= 0.04045, rgb / 12.92, ((rgb + 0.055) / 1.055)^2.4)
  luz <- colSums(lin * c(0.2126, 0.7152, 0.0722))
  ifelse(luz < 0.18, "#ffffff", "#111111")
}
sapply(colores, tinta, USE.NAMES = FALSE) |> setNames(names(colores))

## ---- r-final ----
fichas <- transform(fichas, x = (tramo + 40) / 10 * 88, y = fila * 42,
                    ultimo = anio == max(anio))
fichas$color <- ifelse(fichas$ultimo, "#111111", colores[as.character(fichas$tramo)])
fichas$borde <- ifelse(fichas$ultimo, "#f5f0d6", fichas$color)
fichas$letra <- ifelse(fichas$ultimo, "#f5f0d6", tinta(fichas$color))
cuerpo <- do.call(rbind, Map(function(i) cbind(esquinas(fichas$x[i], fichas$y[i]), fichas[i, ],
                                          row.names = NULL), seq_len(nrow(fichas))))
bordes <- data.frame(k = seq(-40, 50, 10))

ggplot(cuerpo) +
  geom_polygon(aes(px, py, group = anio, fill = color, colour = borde), linewidth = 0.5) +
  geom_text(aes(x + 42, y + 18, label = anio, colour = letra), fichas, size = 3, fontface = "bold") +
  geom_text(aes((k + 40) / 10 * 88 - 2, -26, label = paste0(k, "%")), bordes, colour = "#efe5bf", size = 3.2) +
  scale_fill_identity() + scale_colour_identity() +
  coord_equal(xlim = c(-30, 9 * 88 + 26), ylim = c(-45, 36 * 42), expand = FALSE) +
  labs(title = "El año promedio casi nunca ocurre", subtitle = "Retorno anual de un índice inventado, años 1 a 150. El promedio es 8,4%,\ny solo 16 años quedaron a menos de 2 puntos de él", caption = "Cada ficha es un año. La oscura es el último, el 150. Datos simulados.") +
  theme_void() +
  theme(plot.background = element_rect(fill = "black", colour = NA), plot.margin = margin(12, 10, 10, 10),
        plot.title = element_text(colour = "#ff5b32", face = "bold", size = 17),
        plot.subtitle = element_text(colour = "#efe5bf", size = 9.5, lineheight = 1.2, margin = margin(5, 0, 6, 0)),
        plot.caption = element_text(colour = "#b8b8b8", size = 8, hjust = 0))

## ---- r-guardar2 ----
ggsave("img/cap12-final-r.png", width = 7, height = 10.4, dpi = 200, bg = "black")
