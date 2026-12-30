## ---- r-datos ----
library(ggplot2)
library(patchwork)

ipc <- read.csv("datos/ipc_chile.csv")
ipc$fecha <- as.Date(ipc$fecha)
precios <- read.csv("datos/precios_diarios.csv")
precios$fecha <- as.Date(precios$fecha)
precios <- subset(precios, fecha >= as.Date("2026-01-01") & !is.na(brent))

## ---- r-estilo ----
azul <- "#257de0"

estilo <- function(base = 9) {
  theme_minimal(base_size = base) +
    theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
          panel.grid.major.y = element_line(colour = "#e6e6e6"),
          axis.line.x = element_line(colour = "#cccccc"), axis.title = element_blank(),
          axis.text = element_text(colour = "#666666", size = rel(1)),
          plot.title.position = "plot", plot.caption.position = "plot",
          plot.title = element_text(face = "bold", colour = "#191919", size = rel(1.25)),
          plot.subtitle = element_text(colour = "#666666", size = rel(1)),
          plot.caption = element_text(colour = "#666666", hjust = 0, size = rel(0.8)))
}

## ---- r-comparar ----
a <- ggplot(ipc, aes(fecha, var_12m)) + geom_line()
b <- ggplot(precios, aes(fecha, brent)) + geom_line()

c <- ggplot(ipc, aes(fecha, var_12m)) +
  geom_line(colour = azul, linewidth = 0.8) +
  scale_x_date(date_labels = "%Y") + coord_cartesian(ylim = c(0, NA)) +
  labs(title = "La inflación volvió a pasar de 4%", subtitle = "Variación en doce meses, %", caption = "Fuente: INE.") + estilo(7.5)
d <- ggplot(precios, aes(fecha, brent)) +
  geom_line(colour = azul, linewidth = 0.8) +
  scale_x_date(date_labels = "%m", date_breaks = "2 months") + coord_cartesian(ylim = c(0, NA)) +
  labs(title = "El petróleo cierra el año sobre 90 dólares", subtitle = "Brent, dólares por barril, 2026", caption = "Fuente: EIA.") + estilo(7.5)
(a + b) / (c + d)

## ---- r-guardar1 ----
ggsave("img/cap17-estilo-r.png", width = 7, height = 5.6, dpi = 200, bg = "white")

## ---- r-medidas ----
medidas <- list(informe = c(6.5, 3.8, 9), lamina = c(13.3, 7.5, 24))  # ancho, alto, base

guardar <- function(grafico, uso, nota) {
  m <- medidas[[uso]]
  ggsave(paste0(nota, "-", uso, ".png"), grafico(m[3]), width = m[1], height = m[2], dpi = 200, bg = "white")
}

linea <- function(base) {
  ggplot(ipc, aes(fecha, var_12m)) +
    geom_line(colour = azul, linewidth = base / 11) +
    scale_x_date(date_labels = "%Y") + coord_cartesian(ylim = c(0, 15)) +
    labs(title = "La inflación volvió a pasar de 4%", subtitle = "Variación en doce meses, %", caption = "Fuente: INE.") + estilo(base)
}
guardar(linea, "informe", "img/cap17-inflacion")
guardar(linea, "lamina", "img/cap17-inflacion")

## ---- r-guardar2 ----
r <- function(t) plot_annotation(title = t, theme = theme(plot.title = element_text(size = 8, face = "bold", colour = "#c2410c")))
wrap_elements(linea(3.2) + r("Con letra de informe")) + wrap_elements(linea(7.6) + r("Con letra de lámina"))
ggsave("img/cap17-lamina-r.png", width = 7, height = 2.7, dpi = 200, bg = "white")
unlink(paste0("img/cap17-inflacion-", c("informe", "lamina"), ".png"))

## ---- r-parrafo ----
meses <- strsplit("enero,febrero,marzo,abril,mayo,junio,julio,agosto,septiembre,octubre,noviembre,diciembre", ",")[[1]]
numero <- function(x) sub(".", ",", sprintf("%.1f", x), fixed = TRUE)
mes_anio <- function(f) paste0(meses[as.integer(format(f, "%m"))], " de ", format(f, "%Y"))
poner <- function(s, ...) {
  v <- list(...)
  for (k in names(v)) s <- gsub(paste0("{", k, "}"), v[[k]], s, fixed = TRUE)
  s
}

parrafo <- function(ipc) {
  n <- nrow(ipc)
  v <- ipc$var_12m[n]
  d <- round(v - 3, 1)
  compara <- if (d == 0) "justo en la meta de 3%" else poner(if (d > 0) "{d} puntos por encima de la meta de 3%" else "{d} puntos por debajo de la meta de 3%", d = numero(abs(d)))
  altos <- which(ipc$var_12m[-n] >= v)
  c <- round(v - ipc$var_12m[n - 1], 1)
  lugar <- if (c > 0 && length(altos) && max(altos) < n - 6) {
    poner("Es la cifra más alta desde {m}.", m = mes_anio(ipc$fecha[max(altos)]))
  } else if (c == 0) {
    "Es la misma cifra que el mes anterior."
  } else poner(if (c > 0) "Son {d} puntos más que el mes anterior." else "Son {d} puntos menos que el mes anterior.", d = numero(abs(c)))
  poner("En {mes} los precios subieron {v}% en doce meses, {compara}. {lugar}", mes = mes_anio(ipc$fecha[n]), v = numero(v), compara = compara, lugar = lugar)
}
writeLines(strwrap(parrafo(ipc), 76))

## ---- r-cambio ----
ensayo <- ipc
ensayo$var_12m[nrow(ensayo)] <- 2.7
writeLines(strwrap(parrafo(ensayo), 76))
writeLines(strwrap(parrafo(head(ipc, -4)), 76))

## ---- r-revisar ----
revisar <- function(ipc, cierre) {
  todos <- seq(min(ipc$fecha), max(ipc$fecha), by = "month")
  x <- ipc$var_12m
  problemas <- c("faltan meses", "hay valores vacíos", "valores fuera de rango", "el último dato no es el de la fecha de cierre")[c(
    length(todos) != nrow(ipc),
    anyNA(x),
    any(x < -5 | x > 30, na.rm = TRUE),
    max(ipc$fecha) != as.Date(cierre))]
  if (length(problemas)) paste(problemas, collapse = "; ") else "Datos al día"
}
cat(revisar(ipc, "2026-11-01"), "\n")
ensayo$var_12m[4] <- 48
cat(revisar(ensayo[-11, ], "2026-12-01"), "\n")

## ---- r-secreto ----
empresas <- read.csv("datos/empresas.csv")

peligro <- function(empresas) {
  r <- do.call(rbind, lapply(split(empresas, empresas$sector), function(g) {
    v <- sort(g$ventas, decreasing = TRUE)
    data.frame(sector = g$sector[1], n = length(v), total = sum(v), mayor = v[1], segunda = v[2])
  }))
  r$error_pct <- round(100 * (r$total - r$segunda - r$mayor) / r$mayor, 1)
  r$sale <- r$n >= 4 & r$error_pct >= 20
  r
}
print(peligro(empresas), row.names = FALSE)

## ---- r-agrupar ----
grupos <- empresas
grupos$sector[grupos$sector %in% c("Energía", "Puertos")] <- "Energía y puertos"
print(peligro(grupos), row.names = FALSE)

## ---- r-barras ----
barras <- function(r, t) {
  ggplot(r, aes(total, reorder(sector, total), fill = sale)) +
    geom_col(width = 0.72) +
    geom_text(aes(label = format(total, big.mark = ".", decimal.mark = ",", trim = TRUE)), hjust = -0.15, size = 3, colour = "#191919") +
    scale_fill_manual(values = c(`TRUE` = azul, `FALSE` = "#f47230"), guide = "none") +
    scale_x_continuous(limits = c(0, 2100), breaks = NULL) +
    labs(title = t) + estilo(9) +
    theme(panel.grid.major.y = element_blank(), axis.line.x = element_blank(), plot.title = element_text(size = 9.5),
          plot.title.position = "panel", axis.text.y = element_text(colour = "#191919"))
}
barras(peligro(empresas), "Lo que se iba a publicar") / barras(peligro(grupos), "Lo que se puede publicar") +
  plot_layout(heights = c(6, 5)) +
  plot_annotation(title = "Dos barras entregaban las ventas de una empresa", subtitle = "Ventas por sector, millones. Datos simulados",
                  theme = theme(plot.title = element_text(face = "bold", size = 12, colour = "#191919"),
                                plot.subtitle = element_text(size = 9, colour = "#666666")))

## ---- r-guardar3 ----
ggsave("img/cap17-secreto-r.png", width = 7, height = 4.6, dpi = 200, bg = "white")
