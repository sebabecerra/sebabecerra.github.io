## ---- r-datos ----
cruda <- read.csv("datos/tpm_banco_central.csv", sep = ";", colClasses = "character")
print(cruda, row.names = FALSE)

## ---- r-limpiar ----
meses <- c(Ene = 1, Feb = 2, Mar = 3, Abr = 4, May = 5, Jun = 6,
           Jul = 7, Ago = 8, Sep = 9, Oct = 10, Nov = 11, Dic = 12)

trozos <- do.call(rbind, strsplit(cruda$fecha, " "))
tpm <- data.frame(
  fecha = as.Date(sprintf("%s-%02d-%02d", trozos[, 3], meses[trozos[, 2]],
                          as.integer(trozos[, 1]))),
  tasa = as.numeric(sub(",", ".", cruda$tpm)))

stopifnot(  # si algo no cuadra, se detiene aquí
  !anyNA(tpm),
  !is.unsorted(tpm$fecha, strictly = TRUE),
  tpm$tasa > 0, tpm$tasa < 15,
  (4 * tpm$tasa) %% 1 == 0)  # la tasa se mueve de a cuartos de punto
tail(tpm, 3)

## ---- r-primero ----
library(ggplot2)
p1 <- ggplot(tpm, aes(fecha, tasa)) + geom_line()
p1

## ---- r-guardar1 ----
ggsave("img/cap04-primero-r.png", p1, width = 6, height = 3.2, dpi = 200, bg = "white")

## ---- r-clave ----
bajar <- function(serie, desde, hasta) {
  clave <- Sys.getenv("BDE_TOKEN")
  if (clave == "") stop("Falta BDE_TOKEN. Mira .env.ejemplo")
  base <- Sys.getenv("BDE_URL", "https://si3.bcentral.cl/SieteRestWS/SieteRestWS.ashx")
  r <- jsonlite::fromJSON(paste0(base, "?token=", URLencode(clave, reserved = TRUE),
                                 "&function=GetSeries&timeseries=", serie,
                                 "&firstdate=", desde, "&lastdate=", hasta))
  if (r$Codigo != 0) stop(r$Descripcion)
  obs <- r$Series$Obs
  obs <- obs[obs$statusCode == "OK", ]  # los días sin dato vienen como ND
  data.frame(fecha = as.Date(obs$indexDateString, "%d-%m-%Y"),
             tasa = as.numeric(obs$value))
}

## ---- r-final ----
hoy <- as.Date("2026-12-29")
linea <- rbind(tpm, data.frame(fecha = hoy, tasa = tail(tpm$tasa, 1)))
rotulos <- data.frame(
  fecha = as.Date(c("2023-07-31", "2026-06-15", "2026-12-29")),
  tasa = c(10.25, 4.5, 4.75),
  texto = c("10,25%, tras la primera baja", "4,5% todo un año", "4,75%"),
  h = c(-0.15, 0.5, 1), v = c(-0.1, 2.6, -0.8))

p2 <- ggplot(linea, aes(fecha, tasa)) +
  geom_step(colour = "#257de0", linewidth = 1.2) +
  geom_point(data = tail(tpm, 1), colour = "#f47230", size = 3) +
  geom_text(data = rotulos, aes(label = texto, hjust = h, vjust = v), size = 3.7) +
  scale_x_date(breaks = as.Date(paste0(2024:2027, "-01-01")), date_labels = "%Y") +
  scale_y_continuous(limits = c(0, 11), breaks = seq(0, 10, 2)) +
  labs(title = "Tras un año sin cambios, la tasa volvió a subir", subtitle = "Tasa de política monetaria de Chile, %, julio de 2023 a diciembre de 2026", caption = "Cada escalón empieza el día en que rige la nueva tasa. Fuente: Banco Central de Chile.") +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
        axis.title = element_blank(), plot.title.position = "plot",
        plot.title = element_text(face = "bold"), plot.caption.position = "plot",
        plot.subtitle = element_text(colour = "#666666"),
        plot.caption = element_text(colour = "#666666", hjust = 0))
p2

## ---- r-guardar2 ----
ggsave("img/cap04-final-r.png", p2, width = 7, height = 4.2, dpi = 200, bg = "white")
