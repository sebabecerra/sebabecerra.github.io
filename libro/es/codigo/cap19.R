## ---- r-datos ----
library(ggplot2)
library(patchwork)

precios <- read.csv("datos/precios_diarios.csv")[, c("fecha", "brent")]
precios <- precios[!is.na(precios$brent), ]
precios$fecha <- as.Date(precios$fecha)
ipc <- read.csv("datos/ipc_chile.csv")
ipc$fecha <- as.Date(ipc$fecha)
pasos <- read.csv("datos/estrechos.csv")

precios$anio <- as.integer(format(precios$fecha, "%Y"))
cierre <- tapply(precios$brent, precios$anio, function(x) x[length(x)])
precios$variacion <- as.vector(100 * (precios$brent / cierre[as.character(precios$anio - 1)] - 1))
precios$dia <- ave(precios$anio, precios$anio, FUN = seq_along)

## ---- r-cifras ----
actual <- subset(precios, anio == 2026)
Ormuz <- pasos$q2025s1[pasos$estrecho == "Ormuz"]
promedio <- tapply(precios$brent, precios$anio, mean)
cifras <- list(
  brent = tail(actual$variacion, 1), brent_max = max(actual$variacion),
  ipc = tail(ipc$var_12m, 1), ipc_min = min(tail(ipc$var_12m, 11)),
  Ormuz = Ormuz, parte = 100 * Ormuz / 79.8,  # petróleo por mar en el mundo, EIA
  promedio_2025 = promedio[["2025"]], promedio_2026 = promedio[["2026"]])
for (k in names(cifras)) cat(sprintf("%-15s %6.1f\n", k, cifras[[k]]))

## ---- r-comprobar ----
pico <- actual[which.max(actual$variacion), ]
antes <- subset(precios, anio < 2026 & dia <= pico$dia)
cat(format(pico$fecha), round(max(antes$variacion, na.rm = TRUE), 1), "\n")
n <- nrow(ipc)
alta <- max(which(ipc$var_12m[-n] >= ipc$var_12m[n]))
cat(format(ipc$fecha[alta]), ipc$var_12m[alta], "\n")

## ---- r-piezas ----
azul <- "#257de0"; naranjo <- "#f47230"; gris <- "#666666"; tinta <- "#191919"

numero <- function(x, d = 0) sub(".", ",", sprintf(paste0("%.", d, "f"), x), fixed = TRUE)
poner <- function(s, x) sub("{x}", x, s, fixed = TRUE)

limpio <- theme_minimal(base_size = 8) +
  theme(panel.grid = element_blank(), axis.title = element_blank(), axis.line.x = element_line(colour = "#cccccc"),
        axis.text = element_text(colour = gris, size = 8), plot.title.position = "plot",
        plot.title = element_text(face = "bold", size = 10, colour = tinta),
        plot.subtitle = element_text(size = 8, colour = gris), plot.margin = margin(6, 8, 4, 8))

tarjeta <- function(cifra, texto, color) {
  ggplot() +
    annotate("text", x = 0, y = 1, label = cifra, hjust = 0, vjust = 1, size = 8.8, fontface = "bold", colour = color) +
    annotate("text", x = 0, y = 0.5, label = paste(strwrap(texto, 33), collapse = "\n"),
             hjust = 0, vjust = 1, size = 2.8, lineheight = 1.05, colour = tinta) +
    coord_cartesian(xlim = c(0, 1), ylim = c(-0.15, 1), clip = "off") +
    theme_void() + theme(plot.margin = margin(4, 4, 4, 8))
}

## ---- r-pagina ----
tarjetas <- tarjeta(paste0("+", numero(cifras$brent), "%"), poner("subió el Brent en el año. El 7 de abril llegó a {x}%, más que cualquier otro año a esa altura", numero(cifras$brent_max)), naranjo) +
  tarjeta(paste0(numero(cifras$ipc, 1), "%"), poner("inflación anual de Chile en noviembre, la más alta desde marzo de 2025. En febrero era {x}%", numero(cifras$ipc_min, 1)), azul) +
  tarjeta(paste0(numero(cifras$parte), "%"), poner("del petróleo que viaja por mar pasaba por Ormuz antes de la crisis: {x} millones de barriles al día", numero(cifras$Ormuz, 1)), tinta)

inicio <- as.vector(tapply(actual$dia, format(actual$fecha, "%m"), min))[c(1, 3, 5, 7, 9, 11)]
a <- ggplot(subset(precios, anio >= 1988 & anio < 2026), aes(dia, variacion)) +
  geom_line(aes(group = anio), colour = "#8a8a8a", alpha = 0.3, linewidth = 0.25) +
  geom_hline(yintercept = 0, colour = tinta, linewidth = 0.3) +
  geom_line(data = actual, colour = naranjo, linewidth = 1) +
  annotate("text", x = pico$dia + 4, y = pico$variacion, label = "2026", colour = naranjo, fontface = "bold", hjust = 0, size = 3.6) +
  scale_x_continuous(breaks = inicio, labels = strsplit("ene,mar,may,jul,sep,nov", ",")[[1]], expand = c(0.005, 0)) +
  scale_y_continuous(labels = function(x) paste0(x, "%")) +
  labs(title = "1. Ningún año había partido así desde 1988", subtitle = "Brent, % desde el cierre del año anterior. 2026 y los 38 años anteriores") + limpio

b <- ggplot(ipc, aes(fecha, var_12m)) +
  annotate("rect", xmin = min(ipc$fecha), xmax = max(ipc$fecha), ymin = 2, ymax = 4, fill = "#eeeeee") +
  geom_line(colour = azul, linewidth = 0.8) +
  geom_point(data = tail(ipc, 1), colour = azul, size = 1.6) +
  annotate("text", x = min(ipc$fecha) + 15, y = 2.6, label = "rango de 2 a 4%", hjust = 0, size = 2.6, colour = gris) +
  scale_y_continuous(limits = c(0, 15), expand = c(0, 0)) +
  labs(title = "2. La inflación salió del rango", subtitle = "Chile, variación en doce meses, %") + limpio

c <- ggplot(pasos, aes(q2025s1, reorder(estrecho, q2025s1), fill = estrecho == "Ormuz")) +
  geom_col(width = 0.7) +
  geom_text(aes(label = numero(q2025s1, 1)), hjust = -0.2, size = 2.6, colour = tinta) +
  scale_fill_manual(values = c("#c9cdd2", tinta), guide = "none") +
  scale_x_continuous(limits = c(0, 27), breaks = NULL, expand = c(0, 0)) +
  labs(title = "3. El paso expuesto era de los más grandes", subtitle = "Millones de barriles al día, 1er sem. 2025") + limpio + theme(axis.line.x = element_blank())

pagina <- wrap_elements(full = tarjetas) / a / (b + c) + plot_layout(heights = c(1.05, 2.5, 1.9)) +
  plot_annotation(title = "Un año de petróleo caro que terminó con inflación en alza", subtitle = "Informe de una página. Datos al 22 de diciembre de 2026", caption = "Fuentes: EIA, INE. Rango de la meta: Banco Central de Chile. El petróleo y la inflación se muestran juntos, no como causa y efecto.",
                  theme = theme(plot.title = element_text(face = "bold", size = 14.5, colour = tinta),
                                plot.subtitle = element_text(size = 9, colour = gris),
                                plot.caption = element_text(size = 6.4, colour = gris, hjust = 0)))
pagina

## ---- r-guardar1 ----
ggsave("img/cap19-pagina-r.png", pagina, width = 7, height = 8.8, dpi = 200, bg = "white")
