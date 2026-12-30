## ---- r-datos ----
library(ggplot2)

serie <- read.csv("datos/incertidumbre.csv")
summary(serie$indice)

## ---- r-crudo ----
anios <- 0:10 * 365
ggplot(serie, aes(dia, indice)) +
  geom_line(colour = "#257de0", linewidth = 0.2) +
  scale_x_continuous(breaks = anios + 182, labels = paste("Año", 1:11)) +
  labs(title = "El dato diario es un ruido con algo adentro", subtitle = "Índice de incertidumbre de un país inventado, once años", caption = "Datos simulados.", x = NULL, y = NULL) +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
        axis.text.x = element_text(size = 8), plot.title.position = "plot", plot.caption.position = "plot",
        plot.title = element_text(face = "bold"), plot.subtitle = element_text(colour = "#666666", size = 9),
        plot.caption = element_text(colour = "#666666", hjust = 0))

## ---- r-guardar0 ----
ggsave("img/cap13-crudo-r.png", width = 7, height = 3.2, dpi = 200, bg = "white")

## ---- r-media ----
serie$media <- as.numeric(stats::filter(serie$indice, rep(1 / 30, 30), sides = 1))
serie$centrada <- as.numeric(stats::filter(serie$indice, rep(1 / 30, 30), sides = 2))
antes <- max(serie$media[serie$dia < 2830], na.rm = TRUE)
vuelta <- min(subset(serie, dia > 2850 & media < antes)$dia)
round(c(antes, vuelta, (vuelta - 2830) / 365), 2)

## ---- r-ventana ----
z <- subset(serie, dia >= 2790 & dia <= 2870)
ggplot(z, aes(dia - 2830)) +
  geom_vline(xintercept = 0, linetype = "dotted") +
  geom_line(aes(y = centrada), colour = "#f47230", linewidth = 0.9) +
  geom_line(aes(y = media), colour = "#257de0", linewidth = 0.9) +
  annotate("text", x = 1, y = -0.3, label = "empiezan las\nprotestas", hjust = 0, size = 3, lineheight = 0.95) +
  annotate("text", x = -2, y = 0.6, label = "centrada: usa 15 días\nque aún no ocurren", hjust = 1, size = 3.2, colour = "#b84a10", lineheight = 0.95) +
  annotate("text", x = 26, y = 0.4, label = "hacia atrás: solo\nlo que ya pasó", hjust = 0, size = 3.2, colour = "#12519b", lineheight = 0.95) +
  coord_cartesian(xlim = c(-42, 48), ylim = c(-0.4, 1.12)) +
  labs(title = "La media centrada se adelanta a la noticia", subtitle = "Media de 30 días alrededor del día en que empiezan las protestas", caption = "Datos simulados.", x = "días desde el comienzo de las protestas", y = NULL) +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), plot.title.position = "plot", plot.caption.position = "plot",
        plot.title = element_text(face = "bold"), plot.subtitle = element_text(colour = "#666666", size = 9),
        plot.caption = element_text(colour = "#666666", hjust = 0))

## ---- r-guardar1 ----
ggsave("img/cap13-ventana-r.png", width = 7, height = 3.6, dpi = 200, bg = "white")

## ---- r-eventos ----
eventos <- data.frame(
  dia = c(95, 840, 960, 1290, 1610, 1900, 2330, 2745, 2830, 2975, 3090, 3230, 3480, 3710),
  texto = c("Crisis\nexterna", "Reforma\ntributaria", "Elecciones", "Nuevo\ngabinete", "Reforma\nlaboral",
            "Elecciones", "Guerra\ncomercial", "Dólar en\nmáximo", "Protestas", "Cuarentena",
            "Actividad\ncae 15%", "Fin de la\ncuarentena", "Plebiscito", "Guerra en\nel exterior"))
eventos$valor <- sapply(eventos$dia, function(d)
  max(serie$media[serie$dia >= d & serie$dia <= d + 45], na.rm = TRUE))
round(setNames(eventos$valor, eventos$dia), 2)

## ---- r-pisos ----
asignar_pisos <- function(dia, ancho) {
  piso <- numeric(length(dia))
  for (i in seq_along(dia)[-1]) {
    choca <- which(dia[seq_len(i - 1)] > dia[i] - ancho[i])
    if (length(choca) > 0) piso[i] <- 1 + max(piso[choca])
  }
  piso
}
ancho <- 36 * sapply(strsplit(eventos$texto, "\n"), function(x) max(nchar(x)))
izq <- eventos$dia < 3000
eventos$piso <- c(
  asignar_pisos(eventos$dia[izq], ancho[izq]),
  rev(asignar_pisos(-rev(eventos$dia[!izq]), rev(ancho[!izq]))))
eventos$piso

## ---- r-final ----
eventos$altura <- 2.5 + 0.42 * eventos$piso
bandas <- data.frame(desde = c(2830, 2975), hasta = c(2975, 3230), color = c("#5a5f69", "#3a3e46"))

ggplot() +
  geom_rect(aes(xmin = desde, xmax = hasta, ymin = -0.6, ymax = 2.2, fill = color), bandas, alpha = 0.75) +
  geom_hline(yintercept = 0:2, colour = "white", alpha = c(0.35, 0.1, 0.1), linewidth = 0.3) +
  geom_segment(aes(dia, -0.6, xend = dia, yend = altura + 0.15), eventos,
               colour = "#9aa0aa", linetype = "dotted", linewidth = 0.35) +
  geom_line(aes(dia, media), serie, colour = "#ffb000", linewidth = 0.65, na.rm = TRUE) +
  geom_segment(aes(dia, altura + 0.15, xend = dia + 18, yend = valor + 0.05), eventos,
               colour = "#d8d8d8", linewidth = 0.3, arrow = arrow(length = unit(1.4, "mm"), type = "closed")) +
  geom_text(aes(dia + ifelse(izq, -12, 12), altura, label = texto, hjust = as.numeric(izq)), eventos,
            colour = "#f2f2f2", size = 2.65, lineheight = 0.9) +
  scale_fill_identity() +
  scale_x_continuous(breaks = anios + 182, labels = paste("Año", 1:11)) +
  scale_y_continuous(breaks = 0:2) +
  coord_cartesian(xlim = c(-260, 4120), ylim = c(-0.6, max(eventos$altura) + 0.25), expand = FALSE) +
  labs(title = "Desde las protestas, la incertidumbre tardó más de dos años en calmarse", subtitle = "Índice diario de un país inventado, media de los últimos 30 días. En los años tranquilos ronda el cero", caption = "Datos y episodios simulados, con la forma del índice de Becerra y Sagner (2023) para Chile.") +
  theme_void() +
  theme(plot.background = element_rect(fill = "#0b0d11", colour = NA), plot.margin = margin(12, 10, 10, 10),
        plot.title.position = "plot", plot.caption.position = "plot",
        axis.text = element_text(colour = "#b8b8b8", size = 8, margin = margin(4, 4, 4, 4)),
        plot.title = element_text(colour = "#ffb000", face = "bold", size = 11.6),
        plot.subtitle = element_text(colour = "#b8b8b8", size = 8.3, margin = margin(4, 0, 6, 0)),
        plot.caption = element_text(colour = "#b8b8b8", size = 7.6, hjust = 0))

## ---- r-guardar2 ----
ggsave("img/cap13-final-r.png", width = 7, height = 5.4, dpi = 200, bg = "#0b0d11")
