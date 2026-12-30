## ---- r-datos ----
bajar <- function(url, carpeta, hoy = Sys.Date()) {
  destino <- file.path(carpeta, paste0("fsi_", hoy, ".csv"))
  if (!file.exists(destino)) download.file(url, destino, quiet = TRUE, mode = "wb")
  destino
}

url <- "https://www.financialresearch.gov/financial-stress-index/data/fsi.csv"
archivo <- bajar(url, "datos", as.Date("2026-12-29"))  # sin fecha, usa la de hoy
fsi <- read.csv(archivo, check.names = FALSE)
fsi$Date <- as.Date(fsi$Date)
tail(fsi[, 1:7], 3)

## ---- r-primero ----
plot(fsi$Date, fsi[["OFR FSI"]], type = "l")

## ---- r-guardar1 ----
png("img/cap05-primero-r.png", width = 1200, height = 680, res = 200)
par(mar = c(3, 4, 1, 1))
plot(fsi$Date, fsi[["OFR FSI"]], type = "l")
invisible(dev.off())

## ---- r-revisar ----
revisar <- function(d, bajado) {
  partes <- rowSums(d[c("Credit", "Equity valuation", "Safe assets", "Funding", "Volatility")])
  pruebas <- c(
    "no faltan datos" = !anyNA(d),
    "fechas en orden y sin repetir" = !is.unsorted(d$Date, strictly = TRUE),
    "el dato tiene menos de diez días" = as.numeric(bajado - max(d$Date)) <= 10,
    "las partes suman el total" = max(abs(partes - d[["OFR FSI"]])) < 0.01)
  if (!all(pruebas)) stop("No cumple: ", names(pruebas)[!pruebas][1])
  pruebas
}
revisar(fsi, as.Date("2026-12-29"))

## ---- r-comparar ----
library(ggplot2)
limpio <- theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
        axis.title = element_blank(), plot.title.position = "plot",
        plot.title = element_text(face = "bold"), plot.caption.position = "plot",
        plot.subtitle = element_text(colour = "#666666"),
        plot.caption = element_text(colour = "#666666", hjust = 0))

ventas <- read.csv("datos/ventas_dos_versiones.csv")
ventas$fecha <- as.Date(ventas$fecha)
cambio <- function(x) 100 * (x / c(NA, head(x, -1)) - 1)
rev <- data.frame(fecha = ventas$fecha, antes = cambio(ventas$v2023),
                  ahora = cambio(ventas$v2026))
rev <- tail(rev, 14)
print(tail(rev, 3), digits = 2, row.names = FALSE)

p2 <- ggplot(rev, aes(fecha)) +
  geom_hline(yintercept = 0, colour = "#666666") +
  geom_segment(aes(xend = fecha, y = antes, yend = ahora), colour = "#d5d9de", linewidth = 2) +
  geom_point(aes(y = antes), colour = "#a3a9b0", size = 3) +
  geom_point(aes(y = ahora), colour = "#f47230", size = 3) +
  annotate("text", x = as.Date("2023-08-22"), y = 0.7, label = "Versión de 2023: 0,7%", hjust = 1, colour = "#555b62", size = 3.4) +
  annotate("text", x = as.Date("2023-09-01"), y = 3.3, label = "Versión de 2026: 2,7%", size = 3.4) +
  scale_y_continuous(limits = c(-5, 3.5), breaks = seq(-4, 2, 2)) +
  scale_x_date(breaks = rev$fecha[c(1, 5, 9, 14)], labels = c("sept. 2022", "enero 2023", "mayo 2023", "oct. 2023"), expand = expansion(add = 35)) +
  labs(title = "El pasado también cambia", subtitle = "Ventas de supermercados en Chile, variación mensual desestacionalizada, %", caption = "Fuente: INE, Índice de Ventas de Supermercados, series con base 2014 y base 2018.") + limpio
p2

## ---- r-guardar2 ----
ggsave("img/cap05-comparar-r.png", p2, width = 7, height = 4, dpi = 200, bg = "white")

## ---- r-paginas ----
banco_mundial <- function(indicador, pais, base = "https://api.worldbank.org/v2") {
  pagina <- 1
  todo <- list()
  repeat {
    r <- jsonlite::fromJSON(sprintf("%s/country/%s/indicator/%s?format=json&per_page=100&page=%d",
                                    base, pais, indicador, pagina))
    todo[[pagina]] <- r[[2]][c("date", "value")]
    if (pagina >= r[[1]]$pages) break  # la primera parte de la respuesta dice cuántas hay
    pagina <- pagina + 1
  }
  d <- do.call(rbind, todo)
  data.frame(anio = as.integer(d$date), valor = d$value)
}

## ---- r-final ----
actualizar <- function(d, bajado) {
  ultimo <- tail(d, 1)
  v <- ultimo[["OFR FSI"]]
  titulo <- if (v < 0) "Los mercados están más tranquilos que su promedio" else "El estrés financiero está sobre su promedio"
  hitos <- d[d$Date %in% as.Date(c("2008-10-10", "2020-03-19")), ]
  hitos$texto <- c("10 de octubre de 2008: 29,3", "19 de marzo de 2020: 10,3")
  ggplot(d, aes(Date, `OFR FSI`)) +
    geom_hline(yintercept = 0, colour = "#666666") +
    geom_line(colour = "#257de0", linewidth = 0.5) +
    geom_point(data = ultimo, colour = "#f47230", size = 2.5) +
    geom_text(data = hitos, aes(label = texto), hjust = -0.06, vjust = 0.6, size = 3.5) +
    annotate("text", x = ultimo$Date, y = v, vjust = 2.4, hjust = 0.8, fontface = "bold",
             size = 3.6, label = scales::label_number(accuracy = 0.1, decimal.mark = ",")(v)) +
    scale_y_continuous(limits = c(-8, 31), breaks = seq(0, 30, 10)) +
    labs(title = titulo, subtitle = "Índice de estrés financiero de la OFR, diario. Cero es el nivel normal",
         caption = paste0("Fuente: Office of Financial Research, EE. UU. Datos hasta el ", (function(x) format(x, "%d-%m-%Y"))(max(d$Date)), ", bajados el ", (function(x) format(x, "%d-%m-%Y"))(bajado), ".")) +
    limpio
}
p3 <- actualizar(fsi, as.Date("2026-12-29"))
p3

## ---- r-guardar3 ----
ggsave("img/cap05-final-r.png", p3, width = 7, height = 4.2, dpi = 200, bg = "white")
