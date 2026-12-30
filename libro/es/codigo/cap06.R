## ---- r-datos ----
library(ggplot2)
library(patchwork)

ventas <- read.csv("datos/ventas_supermercados.csv")
ventas$fecha <- as.Date(ventas$fecha)
tail(ventas, 3)

## ---- r-primero ----
reciente <- subset(ventas, fecha >= as.Date("2021-01-01"))
p1 <- ggplot(reciente, aes(fecha, original)) + geom_line()
p1

## ---- r-guardar1 ----
ggsave("img/cap06-primero-r.png", p1, width = 6, height = 3.2, dpi = 200, bg = "white")

## ---- r-variaciones ----
cambio <- function(x, k) 100 * (x / c(rep(NA, k), head(x, -k)) - 1)

ventas <- transform(ventas,
  mensual = cambio(original, 1),
  anual = cambio(original, 12),
  mensual_desest = cambio(desestacionalizada, 1))
print(tail(ventas[c("fecha", "mensual", "anual", "mensual_desest")], 4),
      digits = 2, row.names = FALSE)

## ---- r-estacional ----
limpio <- theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
        axis.title = element_blank(), plot.title.position = "plot",
        plot.title = element_text(face = "bold"), plot.caption.position = "plot",
        plot.subtitle = element_text(colour = "#666666"),
        plot.caption = element_text(colour = "#666666", hjust = 0))

perfil <- transform(subset(ventas, fecha >= as.Date("2015-01-01")),
                    anio = format(fecha, "%Y"),
                    mes = as.integer(format(fecha, "%m")),
                    indice = 100 * original / tendencia)
round(tapply(perfil$indice, perfil$mes, mean))

p2 <- ggplot(perfil, aes(mes, indice, group = anio)) +
  geom_hline(yintercept = 100, colour = "#666666") +
  geom_line(colour = "#c3c8ce") +
  geom_line(data = subset(perfil, anio == "2026"), colour = "#f47230", linewidth = 1.3) +
  annotate("text", x = 10.1, y = 105, label = "2026", colour = "#191919", fontface = "bold", size = 3.6) +
  annotate("text", x = 11.75, y = 126, label = "Diciembre, 22% sobre la tendencia", hjust = 1, size = 3.6) +
  scale_x_continuous(breaks = 1:12, labels = c("ene", "feb", "mar", "abr", "may", "jun", "jul", "ago", "sept", "oct", "nov", "dic")) +
  labs(title = "Diciembre siempre gana", subtitle = "Ventas de supermercados en Chile, tendencia = 100, cada línea es un año, 2015 a 2026", caption = "Fuente: elaboración propia con datos del INE, Índice de Ventas de Supermercados.") + limpio
p2

## ---- r-guardar2 ----
ggsave("img/cap06-estacional-r.png", p2, width = 7, height = 4, dpi = 200, bg = "white")

## ---- r-base ----
rebasar <- function(x, anio) 100 * x / mean(x[format(ventas$fecha, "%Y") == anio])
bases <- data.frame(fecha = ventas$fecha,
                    base_2018 = ventas$original,
                    base_2009 = rebasar(ventas$original, "2009"))
bases$anual_2018 <- cambio(bases$base_2018, 12)
bases$anual_2009 <- cambio(bases$base_2009, 12)
print(tail(bases, 2), digits = 4, row.names = FALSE)

## ---- r-trimestre ----
trimestre <- paste0(format(ventas$fecha, "%Y"), "-", quarters(ventas$fecha))
por_trimestre <- aggregate(original ~ trimestre, ventas,
                           function(x) c(media = mean(x), meses = length(x)))
tail(do.call(data.frame, por_trimestre), 3)

## ---- r-final ----
d <- subset(ventas, fecha >= as.Date("2023-01-01"))
panel <- function(columna, titulo, barras) {
  d$valor <- d[[columna]]
  p <- ggplot(d, aes(fecha, valor)) + labs(title = titulo) + limpio +
    scale_x_date(breaks = as.Date(paste0(2023:2026, "-01-01")), date_labels = "%Y") +
    theme(plot.title = element_text(face = "plain", size = 10.5))
  if (barras) {
    p + geom_col(aes(fill = fecha == max(fecha)), width = 24) +
      scale_fill_manual(values = c("#a8cbf4", "#f47230"), guide = "none") +
      geom_hline(yintercept = 0, colour = "#666666")
  } else {
    p + geom_line(colour = "#257de0", linewidth = 0.8) +
      geom_point(data = tail(d, 1), colour = "#f47230", size = 2.2) +
      scale_y_continuous(limits = c(90, 128))
  }
}
p3 <- panel("original", "Nivel, 2018 = 100", FALSE) + panel("desestacionalizada", "Nivel desestacionalizado, 2018 = 100", FALSE) +
  panel("anual", "Variación en doce meses, %", TRUE) + panel("mensual_desest", "Variación mensual desestacionalizada, %", TRUE) +
  plot_annotation(title = "Un mismo octubre: +0,1% en un año, -2,2% en un mes", subtitle = "Ventas de supermercados en Chile, enero de 2023 a octubre de 2026", caption = "Precios constantes. Fuente: INE, Índice de Ventas de Supermercados, serie empalmada.", theme = limpio)
p3

## ---- r-guardar3 ----
ggsave("img/cap06-final-r.png", p3, width = 7, height = 5.2, dpi = 200, bg = "white")
