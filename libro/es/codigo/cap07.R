## ---- r-datos ----
library(ggplot2)
library(patchwork)

crudo <- read.csv("datos/monedas_petroleo.csv")
crudo$fecha <- as.Date(crudo$fecha)
nombres <- c(BRENT = "Petróleo Brent", BRL = "Real brasileño", MXN = "Peso mexicano", EUR = "Euro", JPY = "Yen japonés", CNY = "Yuan chino", ZAR = "Rand sudafricano", CAD = "Dólar canadiense", NOK = "Corona noruega")
tail(crudo, 2)

## ---- r-primero ----
largo <- function(d) data.frame(fecha = d$fecha, stack(d[-1]))
p1 <- ggplot(largo(crudo), aes(fecha, values, colour = ind)) + geom_line()
p1

## ---- r-guardar1 ----
ggsave("img/cap07-primero-r.png", p1, width = 6, height = 3.4, dpi = 200, bg = "white")

## ---- r-invertir ----
monedas <- setdiff(names(crudo), c("fecha", "BRENT"))
en_dolares <- crudo
en_dolares[monedas] <- 1 / crudo[monedas]

base100 <- function(d, base) {
  base <- d[d$fecha == as.Date(base), -1]
  stopifnot(nrow(base) == 1)
  d[-1] <- 100 * sweep(as.matrix(d[-1]), 2, unlist(base), "/")
  d
}
print(tail(base100(en_dolares, "2025-12-31"), 1), digits = 4, row.names = FALSE)

## ---- r-partidas ----
partidas <- c("2024-12-31", "2025-12-22", "2025-12-31", "2026-04-07")
gana <- sapply(partidas, function(b) unlist(tail(base100(en_dolares, b), 1)[-1]) - 100)
round(gana, 1)

## ---- r-doble ----
limpio <- theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
        axis.title = element_blank(), plot.title.position = "plot",
        plot.title = element_text(face = "bold"), plot.caption.position = "plot",
        plot.subtitle = element_text(colour = "#666666"),
        plot.caption = element_text(colour = "#666666", hjust = 0))

d <- subset(en_dolares, fecha >= as.Date("2025-12-31"))
doble <- function(piso, techo, titulo) {
  k <- (techo - piso) / 100
  ggplot(d, aes(fecha)) +
    geom_line(aes(y = BRENT), colour = "#257de0") +
    geom_line(aes(y = 50 + (100 * NOK - piso) / k), colour = "#f47230") +
    scale_y_continuous(limits = c(50, 150), oob = scales::oob_keep,
                       sec.axis = sec_axis(~ piso + (. - 50) * k)) +
    scale_x_date(date_labels = "%m/%y") +
    labs(title = titulo) + limpio
}
p2 <- doble(9.6, 11.1, '"Van de la mano"') + doble(0, 12, '"No tienen nada que ver"') +
  plot_annotation(title = "Los mismos datos, dos ejes derechos distintos", subtitle = "Brent (azul, izquierda) y centavos de dólar por corona noruega (naranjo, derecha)", caption = "Datos diarios al 22 de diciembre de 2026. Fuentes: Reserva Federal (H.10) y EIA.", theme = limpio)
p2

round(c(niveles = cor(d$BRENT, d$NOK),
        cambios = cor(diff(log(d$BRENT)), diff(log(d$NOK)))), 2)

## ---- r-guardar2 ----
ggsave("img/cap07-doble-r.png", p2, width = 7, height = 3.8, dpi = 200, bg = "white")

## ---- r-fechas ----
ultimo <- unlist(tail(en_dolares, 1)[monedas])
ranking <- en_dolares[c("fecha", monedas)]
ranking[monedas] <- 100 * sweep(1 / as.matrix(ranking[monedas]), 2, ultimo, "*") - 100
table(monedas[max.col(head(ranking[monedas], -1))])

d <- transform(largo(ranking), activo = as.character(ind))
colores <- c(CNY = "#257de0", BRL = "#f47230")
p3 <- ggplot(d, aes(fecha, values, group = activo)) +
  geom_line(data = subset(d, !activo %in% names(colores)), colour = "#d5d9de") +
  geom_line(data = subset(d, activo %in% names(colores)), aes(colour = activo), linewidth = 0.8) +
  geom_hline(yintercept = 0, colour = "#666666") +
  scale_colour_manual(values = colores, labels = nombres[names(colores)], name = NULL, breaks = names(colores)) +
  scale_x_date(date_labels = "%m/%Y") +
  labs(title = "El real sube 9% o baja 9%, según desde cuándo lo mires", subtitle = "Ganancia frente al dólar hasta el 22 de diciembre de 2026, según la fecha de partida, %", caption = "Datos diarios al 22 de diciembre de 2026. Fuente: Reserva Federal, publicación H.10.") +
  limpio + theme(legend.position = "top", legend.justification = "left")
p3

## ---- r-guardar3 ----
ggsave("img/cap07-fechas-r.png", p3, width = 7, height = 4.2, dpi = 200, bg = "white")

## ---- r-escala ----
indice <- subset(base100(en_dolares, "2025-12-31"), fecha >= as.Date("2025-12-31"))
d <- transform(largo(indice), activo = nombres[as.character(ind)])
p4 <- ggplot(subset(d, ind %in% c("BRENT", "BRL", "EUR")), aes(fecha, values)) +
  geom_hline(yintercept = 100, colour = "#666666") +
  geom_line(colour = "#257de0") +
  facet_wrap(~ activo) +
  scale_x_date(breaks = as.Date(c("2026-01-01", "2026-07-01")), date_labels = "%m/%y") +
  labs(title = "El petróleo se movió en otra liga", subtitle = "31 de diciembre de 2025 = 100, misma escala en los tres paneles", caption = "Datos diarios al 22 de diciembre de 2026. Fuentes: Reserva Federal (H.10) y EIA.") + limpio
p4

## ---- r-guardar4 ----
ggsave("img/cap07-escala-r.png", p4, width = 7, height = 3.2, dpi = 200, bg = "white")

## ---- r-final ----
d <- subset(d, ind != "BRENT")
cierre <- subset(d, fecha == max(fecha))
orden <- cierre$activo[order(-cierre$values)]
d$activo <- factor(d$activo, orden)
cierre$activo <- factor(cierre$activo, orden)
cierre$etiqueta <- sub("[.]", ",", sprintf("%+.1f%%", cierre$values - 100))
fondo <- d[c("fecha", "values", "ind")]

p5 <- ggplot(d, aes(fecha, values)) +
  geom_line(data = fondo, aes(group = ind), colour = "#d5d9de", linewidth = 0.3) +
  geom_hline(yintercept = 100, colour = "#666666", linewidth = 0.4) +
  geom_line(colour = "#257de0", linewidth = 0.8) +
  geom_point(data = cierre, colour = "#f47230", size = 1.8) +
  geom_text(data = cierre, aes(label = etiqueta), y = 87.5, hjust = 1, size = 3.4, fontface = "bold") +
  facet_wrap(~ activo, nrow = 2) +
  scale_y_continuous(limits = c(86, 113), breaks = c(90, 100, 110)) +
  scale_x_date(breaks = as.Date(c("2026-01-01", "2026-07-01")), date_labels = "%m/%y") +
  labs(title = "En 2026 casi todas estas monedas perdieron frente al dólar", subtitle = "Valor de cada moneda en dólares, 31 de diciembre de 2025 = 100. En gris, las otras siete", caption = "Datos diarios al 22 de diciembre de 2026. Fuente: Reserva Federal, publicación H.10.") +
  limpio + theme(strip.text = element_text(hjust = 0))
p5

## ---- r-guardar5 ----
ggsave("img/cap07-final-r.png", p5, width = 7.4, height = 4.6, dpi = 200, bg = "white")
