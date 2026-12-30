## ---- r-datos ----
library(ggplot2)
library(dplyr, warn.conflicts = FALSE)

esi <- read.csv("datos/ingresos_2025.csv")
str(esi)

promedios <- esi |>
  group_by(sexo) |>
  summarise(personas = sum(factor),  # cada fila representa a varias personas
            promedio = weighted.mean(ingreso, factor))
as.data.frame(promedios)

## ---- r-primero ----
p1 <- ggplot(promedios, aes(sexo, promedio)) +
  geom_col(fill = "#257de0")
p1

## ---- r-guardar1 ----
ggsave("img/cap03-primero-r.png", p1, width = 6, height = 3.4, dpi = 200, bg = "white")

## ---- r-serie ----
limpio <- theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
        axis.title = element_blank(), plot.title.position = "plot",
        plot.title = element_text(face = "bold"), plot.caption.position = "plot",
        plot.subtitle = element_text(colour = "#666666"),
        plot.caption = element_text(colour = "#666666", hjust = 0))

serie <- data.frame(  # promedios oficiales del INE
  anio = 2018:2025,
  mujeres = c(499376, 506651, 551327, 586178, 633334, 704953, 756715, 832566),
  hombres = c(685008, 704274, 692289, 749046, 850412, 919574, 1001510, 1062864))
serie$brecha <- 100 * (serie$mujeres / serie$hombres - 1)

p2 <- ggplot(serie, aes(anio, brecha)) +
  geom_line(colour = "#f47230", linewidth = 1) +
  geom_point(colour = "#f47230", size = 2) +
  geom_text(aes(label = scales::label_number(accuracy = 0.1, decimal.mark = ",")(brecha)), size = 3.3,
            vjust = ifelse(serie$anio <= 2019, 2, -1)) +
  scale_x_continuous(breaks = 2018:2025) +
  scale_y_continuous(limits = c(-32, 0)) +
  labs(title = "La brecha bajó desde 2018, aunque no todos los años", subtitle = "Ingreso promedio de las mujeres respecto del de los hombres, diferencia en %", caption = "Fuente: INE, Encuesta Suplementaria de Ingresos 2018 a 2025.") + limpio
p2

## ---- r-guardar2 ----
ggsave("img/cap03-serie-r.png", p2, width = 7, height = 3.6, dpi = 200, bg = "white")

## ---- r-orden ----
hora <- esi |>
  filter(asalariado == 1, educacion != "No clasificada") |>
  group_by(educacion, sexo) |>
  summarise(valor = sum(ingreso * factor) / sum(horas_mes * factor),
            .groups = "drop") |>
  tidyr::pivot_wider(names_from = sexo, values_from = valor) |>
  mutate(brecha = 100 * (Mujer / Hombre - 1),
         educacion = reorder(educacion, -brecha))

p3 <- ggplot(hora, aes(y = educacion)) +
  geom_segment(aes(x = Mujer, xend = Hombre, yend = educacion),
               colour = "#d5d9de", linewidth = 2) +
  geom_point(aes(x = Mujer), colour = "#f47230", size = 3.5) +
  geom_point(aes(x = Hombre), colour = "#257de0", size = 3.5) +
  geom_text(aes(x = Hombre, label = scales::label_number(accuracy = 0.1, decimal.mark = ",")(brecha)), hjust = -0.35, size = 3.4) +
  annotate("text", x = 14200, y = 6.45, label = "Mujeres", size = 3.4) +
  annotate("text", x = 18550, y = 6.45, label = "Hombres", size = 3.4) +
  scale_x_continuous(limits = c(0, 21000), labels = scales::label_number(prefix = "$", big.mark = ".", decimal.mark = ",")) +
  coord_cartesian(clip = "off") +
  labs(title = "A más educación, mayor brecha por hora", subtitle = "Ingreso por hora de personas asalariadas, en pesos, y brecha en %, 2025", caption = "Fuente: elaboración propia a partir de la base de datos de la Encuesta Suplementaria de Ingresos 2025 (INE).") + limpio
p3

## ---- r-guardar3 ----
ggsave("img/cap03-orden-r.png", p3, width = 7, height = 3.9, dpi = 200, bg = "white")

## ---- r-distribucion ----
cuantil <- function(x, peso, p) {  # percentil con factor de expansión
  orden <- order(x)
  x <- x[orden]
  acum <- cumsum(peso[orden]) - peso[orden] / 2
  approx(acum / sum(peso), x, p, rule = 2)$y
}

tramos <- esi |>
  mutate(tramo = pmin(ingreso %/% 200000, 15) * 0.2 + 0.1) |>
  count(sexo, tramo, wt = factor) |>
  group_by(sexo) |>
  mutate(parte = 100 * n / sum(n))

marcas <- esi |>
  group_by(sexo) |>
  summarise(promedio = weighted.mean(ingreso, factor) / 1e6,
            mediana = cuantil(ingreso, factor, 0.5) / 1e6)
as.data.frame(marcas)

p4 <- ggplot(tramos, aes(tramo, parte)) +
  geom_col(aes(fill = sexo), width = 0.18) +
  geom_vline(data = marcas, aes(xintercept = mediana)) +
  geom_vline(data = marcas, aes(xintercept = promedio), linetype = "dashed") +
  geom_text(data = marcas, aes(mediana, 27, label = "Mediana"),
            hjust = 1.1, size = 3.2) +
  geom_text(data = marcas, aes(promedio, 27, label = "Promedio"),
            hjust = -0.1, size = 3.2) +
  facet_wrap(~sexo, ncol = 1) +
  scale_fill_manual(values = c(Mujer = "#f47230", Hombre = "#257de0"), guide = "none") +
  scale_x_continuous(breaks = c(0, 0.5, 1, 1.5, 2, 2.5, 3.1),
                     labels = c("0", "0,5", "1", "1,5", "2", "2,5", "3 o más")) +
  labs(title = "El promedio queda lejos de la persona del medio", subtitle = "% de personas ocupadas por tramo de ingreso mensual neto, en millones de pesos, 2025", caption = "Fuente: elaboración propia a partir de la base de datos de la Encuesta Suplementaria de Ingresos 2025 (INE).") + limpio +
  theme(strip.text = element_text(hjust = 0, face = "bold", size = 11))
p4

## ---- r-guardar4 ----
ggsave("img/cap03-distribucion-r.png", p4, width = 7, height = 4.8, dpi = 200, bg = "white")

## ---- r-partes ----
jornadas <- c("Hasta 30 horas", "31 a 40", "41 a 45", "Más de 45")
partes <- esi |>
  filter(!is.na(horas_semana)) |>
  mutate(jornada = cut(horas_semana, c(0, 30, 40, 45, 168), labels = jornadas)) |>
  count(sexo, jornada, wt = factor) |>
  group_by(sexo) |>
  mutate(parte = 100 * n / sum(n))

p5 <- ggplot(partes, aes(parte, sexo, fill = jornada)) +
  geom_col(width = 0.6, colour = "white", linewidth = 0.8,
           position = position_stack(reverse = TRUE)) +
  geom_text(aes(label = round(parte), colour = jornada),
            position = position_stack(vjust = 0.5, reverse = TRUE)) +
  scale_fill_manual(values = c("#f47230", "#d3e5fa", "#a8cbf4", "#7bb0ed"), name = NULL) +
  scale_colour_manual(values = rep("#191919", 4), guide = "none") +
  labs(title = "Una de cada cuatro mujeres trabaja 30 horas o menos", subtitle = "% de personas ocupadas según sus horas semanales habituales, 2025", caption = "Fuente: elaboración propia a partir de la base de datos de la Encuesta Suplementaria de Ingresos 2025 (INE).") + limpio +
  theme(panel.grid = element_blank(), axis.text.x = element_blank(),
        legend.position = "top", legend.justification = "left",
        axis.text.y = element_text(size = 11, colour = "#191919"))
p5

## ---- r-guardar5 ----
ggsave("img/cap03-partes-r.png", p5, width = 7, height = 3, dpi = 200, bg = "white")

## ---- r-final ----
p <- seq(0.05, 0.95, 0.05)
brecha_en <- function(base) {
  m <- base[base$sexo == "Mujer", ]
  h <- base[base$sexo == "Hombre", ]
  100 * (cuantil(m$ingreso, m$factor, p) / cuantil(h$ingreso, h$factor, p) - 1)
}
curva <- data.frame(percentil = 100 * p, todas = brecha_en(esi),
                    mas_de_30 = brecha_en(subset(esi, horas_semana > 30)))
round(curva[c(2, 5, 10, 15, 19), ], 1)

p6 <- ggplot(curva, aes(percentil)) +
  geom_hline(yintercept = 0, colour = "#666666") +
  geom_hline(yintercept = -21.7, linetype = "dashed", colour = "#666666") +
  geom_line(aes(y = todas), colour = "#7f8790", linewidth = 1) +
  geom_line(aes(y = mas_de_30), colour = "#f47230", linewidth = 1.4) +
  annotate("text", x = 24, y = -43, label = "Todas las personas ocupadas", hjust = 0, colour = "#555b62", size = 3.6) +
  annotate("text", x = 18, y = 3, label = "Quienes trabajan más de 30 horas", hjust = 0,
           fontface = "bold", size = 3.6) +
  annotate("text", x = 58, y = -24.5, label = "Brecha del promedio: -21,7%", hjust = 0, colour = "#666666", size = 3.3) +
  scale_x_continuous(breaks = c(10, 25, 50, 75, 90), labels = c("10\n(ingresos bajos)", "25", "50\n(mediana)", "75", "90\n(ingresos altos)")) +
  scale_y_continuous(limits = c(-55, 5), breaks = seq(-50, 0, 10)) +
  labs(title = "El promedio de -21,7% esconde dos brechas", subtitle = "Ingreso mensual de las mujeres respecto del de los hombres en el mismo percentil, %, 2025", caption = "Cada percentil se calcula por separado para mujeres y para hombres. No compara puestos iguales.\nFuente: elaboración propia a partir de la base de datos de la Encuesta Suplementaria de Ingresos 2025 (INE).") + limpio
p6

## ---- r-guardar6 ----
ggsave("img/cap03-final-r.png", p6, width = 7, height = 4.7, dpi = 200, bg = "white")
