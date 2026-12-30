## ---- r-datos ----
raw <- read.csv("data/policy_rate_raw.csv", sep = ";", colClasses = "character")
print(raw, row.names = FALSE)

## ---- r-limpiar ----
months <- c(Ene = 1, Feb = 2, Mar = 3, Abr = 4, May = 5, Jun = 6,
           Jul = 7, Ago = 8, Sep = 9, Oct = 10, Nov = 11, Dic = 12)

pieces <- do.call(rbind, strsplit(raw$fecha, " "))
tpm <- data.frame(
  date = as.Date(sprintf("%s-%02d-%02d", pieces[, 3], months[pieces[, 2]],
                          as.integer(pieces[, 1]))),
  rate = as.numeric(sub(",", ".", raw$tpm)))

stopifnot(  # if something is off, it stops here
  !anyNA(tpm),
  !is.unsorted(tpm$date, strictly = TRUE),
  tpm$rate > 0, tpm$rate < 15,
  (4 * tpm$rate) %% 1 == 0)  # the rate moves in quarter points
tail(tpm, 3)

## ---- r-primero ----
library(ggplot2)
p1 <- ggplot(tpm, aes(date, rate)) + geom_line()
p1

## ---- r-guardar1 ----
ggsave("img/ch04-primero-r.png", p1, width = 6, height = 3.2, dpi = 200, bg = "white")

## ---- r-clave ----
download <- function(serie, start, end) {
  key <- Sys.getenv("BDE_TOKEN")
  if (key == "") stop("BDE_TOKEN is missing. See .env.example")
  base <- Sys.getenv("BDE_URL", "https://si3.bcentral.cl/SieteRestWS/SieteRestWS.ashx")
  r <- jsonlite::fromJSON(paste0(base, "?token=", URLencode(key, reserved = TRUE),
                                 "&function=GetSeries&timeseries=", serie,
                                 "&firstdate=", start, "&lastdate=", end))
  if (r$Codigo != 0) stop(r$Descripcion)
  obs <- r$Series$Obs
  obs <- obs[obs$statusCode == "OK", ]  # days without data come as ND
  data.frame(date = as.Date(obs$indexDateString, "%d-%m-%Y"),
             rate = as.numeric(obs$value))
}

## ---- r-final ----
today <- as.Date("2026-12-29")
path <- rbind(tpm, data.frame(date = today, rate = tail(tpm$rate, 1)))
labels <- data.frame(
  date = as.Date(c("2023-07-31", "2026-06-15", "2026-12-29")),
  rate = c(10.25, 4.5, 4.75),
  label = c("10.25%, after the first cut", "4.5% for a full year", "4.75%"),
  h = c(-0.15, 0.5, 1), v = c(-0.1, 2.6, -0.8))

p2 <- ggplot(path, aes(date, rate)) +
  geom_step(colour = "#257de0", linewidth = 1.2) +
  geom_point(data = tail(tpm, 1), colour = "#f47230", size = 3) +
  geom_text(data = labels, aes(label = label, hjust = h, vjust = v), size = 3.7) +
  scale_x_date(breaks = as.Date(paste0(2024:2027, "-01-01")), date_labels = "%Y") +
  scale_y_continuous(limits = c(0, 11), breaks = seq(0, 10, 2)) +
  labs(title = "After a year on hold, the rate went up again", subtitle = "Chile's monetary policy rate, %, July 2023 to December 2026", caption = "Each step starts on the day the new rate takes effect. Source: Central Bank of Chile.") +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
        axis.title = element_blank(), plot.title.position = "plot",
        plot.title = element_text(face = "bold"), plot.caption.position = "plot",
        plot.subtitle = element_text(colour = "#666666"),
        plot.caption = element_text(colour = "#666666", hjust = 0))
p2

## ---- r-guardar2 ----
ggsave("img/ch04-final-r.png", p2, width = 7, height = 4.2, dpi = 200, bg = "white")
