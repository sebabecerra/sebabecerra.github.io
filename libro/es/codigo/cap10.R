## ---- r-datos ----
library(ggplot2)

ipc <- read.csv("datos/ipc_chile.csv")
ipc$fecha <- as.Date(ipc$fecha)
tail(ipc, 3)

## ---- r-primero ----
con_indice <- subset(ipc, !is.na(indice))

p1 <- ggplot(con_indice, aes(fecha, indice)) +
  geom_line()
p1

## ---- r-guardar1 ----
ggsave("img/cap10-primero-r.png", p1, width = 7, height = 3.8, dpi = 200, bg = "white")

## ---- r-doce ----
valor <- function(mes) ipc$indice[ipc$fecha == as.Date(mes)]

# Octubre: el mismo cálculo que publica el INE
round(100 * (valor("2026-10-01") / valor("2025-10-01") - 1), 1)

# Enero de 2024: cambia la base, el resultado no sirve
round(100 * (valor("2024-01-01") / valor("2023-01-01") - 1), 1)

## ---- r-tema ----
azul <- "#257de0"; tinta <- "#191919"; gris <- "#666666"

tema_libro <- function() {
  theme_minimal(base_size = 12) +
    theme(
      panel.grid.minor = element_blank(),
      panel.grid.major.x = element_blank(),
      panel.grid.major.y = element_line(colour = "#e6e6e6", linewidth = 0.3),
      axis.title = element_blank(),
      axis.text = element_text(colour = gris),
      plot.title = element_text(face = "bold", colour = tinta),
      plot.subtitle = element_text(colour = gris),
      plot.caption = element_text(colour = gris, hjust = 0, size = 8.5),
      plot.title.position = "plot",
      plot.caption.position = "plot"
    )
}

## ---- r-meta ----
ultimo <- tail(ipc, 1)

p2 <- ggplot(ipc, aes(fecha, var_12m)) +
  annotate("rect", xmin = min(ipc$fecha), xmax = max(ipc$fecha),
           ymin = 2, ymax = 4, fill = "#f0f0f0") +
  geom_hline(yintercept = 3, colour = gris, linetype = "dashed", linewidth = 0.4) +
  geom_line(colour = azul, linewidth = 0.9) +
  geom_point(data = ultimo, colour = azul, size = 2.4) +
  geom_text(data = ultimo, aes(label = sub(".", ",", paste0(var_12m, "%"), fixed = TRUE)), colour = tinta,
            hjust = -0.25, size = 3.6, fontface = "bold") +
  annotate("text", x = as.Date("2021-06-15"), y = 2.45, hjust = 0, size = 3.3,
           colour = gris, label = "Meta de 3% y rango de 2 a 4%") +
  scale_x_date(date_breaks = "1 year", date_labels = "%Y",
               expand = expansion(mult = c(0.01, 0.08))) +
  scale_y_continuous(breaks = seq(0, 14, 2), limits = c(0, 15)) +
  labs(title = "La inflación volvió a alejarse de la meta en 2026", subtitle = "IPC de Chile, variación en doce meses (%)", caption = "Fuente: INE, boletines y notas de prensa del IPC. Último dato: noviembre de 2026.") +
  tema_libro()
p2

## ---- r-guardar2 ----
ggsave("img/cap10-meta-r.png", p2, width = 7, height = 4.2, dpi = 200, bg = "white")

## ---- r-errores ----
errores <- data.frame(
  anio = c(2023, 2024, 2025),
  proyectado = c(3.6, 2.9, 3.6),  # IPoM de diciembre del año anterior
  efectivo = c(3.9, 4.5, 3.5)     # INE, inflación a diciembre
)
errores$error <- errores$efectivo - errores$proyectado
rmse <- sqrt(mean(errores$error^2))
errores
round(rmse, 2)

## ---- r-central ----
# Cierres de año del IPoM; los otros puntos son supuestos nuestros
anclas <- data.frame(
  fecha = as.Date(c("2026-11-01", "2026-12-01", "2027-01-01",
                    "2027-12-01", "2028-08-01", "2028-12-01")),
  var_12m = c(4.8, 5.0, 5.0, 3.6, 3.0, 3.0)
)
meses <- seq(as.Date("2026-11-01"), as.Date("2028-12-01"), by = "month")
central <- approx(
  match(anclas$fecha, meses), anclas$var_12m, xout = seq_along(meses)
)$y

# Control: el IPoM publica promedios de 4,3 y 3,2
anio <- format(meses, "%Y")
round(tapply(central, anio, mean)[c("2027", "2028")], 2)

## ---- r-abanico ----
h <- seq_along(meses) - 1                    # meses desde el último dato
sigma <- rmse * pmin(1, sqrt(h / 12))       # crece hasta los 12 meses

banda <- function(nivel) {
  z <- qnorm(0.5 + nivel / 2)
  data.frame(fecha = meses, nivel = nivel,
             bajo = central - z * sigma, alto = central + z * sigma)
}
bandas <- rbind(banda(0.90), banda(0.66), banda(0.33))
subset(bandas, fecha == as.Date("2027-12-01"))

## ---- r-final ----
proy <- data.frame(fecha = meses, var_12m = central)
reciente <- subset(ipc, fecha >= as.Date("2024-01-01"))
cierres <- data.frame(
  fecha = as.Date(c("2026-12-01", "2027-12-01", "2028-12-01")), var_12m = c(5.0, 3.6, 3.0)
)
cierres$texto <- sub(".", ",", sprintf("%.1f", cierres$var_12m), fixed = TRUE)

p3 <- ggplot(reciente, aes(fecha, var_12m)) +
  geom_ribbon(data = subset(bandas, nivel == 0.90), inherit.aes = FALSE,
              aes(fecha, ymin = bajo, ymax = alto), fill = "#d3e5fa") +
  geom_ribbon(data = subset(bandas, nivel == 0.66), inherit.aes = FALSE,
              aes(fecha, ymin = bajo, ymax = alto), fill = "#a8cbf4") +
  geom_ribbon(data = subset(bandas, nivel == 0.33), inherit.aes = FALSE,
              aes(fecha, ymin = bajo, ymax = alto), fill = "#7bb0ed") +
  geom_hline(yintercept = 3, colour = gris, linetype = "dashed", linewidth = 0.4) +
  geom_line(colour = tinta, linewidth = 0.9) +
  geom_line(data = proy, colour = "#12519b", linewidth = 0.8) +
  geom_point(data = cierres, colour = "#12519b", size = 2.2) +
  geom_text(data = cierres, aes(label = texto), colour = tinta,
            vjust = -1, size = 3.5, fontface = "bold") +
  annotate("text", x = as.Date("2024-01-10"), y = 2.72, hjust = 0, size = 3.3,
           colour = gris, label = "Meta: 3%") +
  scale_x_date(date_breaks = "1 year", date_labels = "%Y",
               expand = expansion(mult = c(0.01, 0.04))) +
  scale_y_continuous(breaks = 0:7, limits = c(0, 7)) +
  labs(title = "La inflación volvería a 3% recién en 2028", subtitle = "IPC de Chile, variación en doce meses (%). Intervalos de 33, 66 y 90%", caption = "Puntos: proyecciones a diciembre del IPoM de diciembre de 2026, Banco Central de Chile.\nTrayectoria mensual e intervalos: cálculos de este libro, no del Banco Central. Datos: INE.") +
  tema_libro()
p3

## ---- r-guardar3 ----
ggsave("img/cap10-final-r.png", p3, width = 7, height = 4.6, dpi = 200, bg = "white")
