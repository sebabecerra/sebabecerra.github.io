## ---- r-datos ----
library(ggplot2)
library(patchwork)

raw <- read.csv("data/currencies_oil.csv")
raw$date <- as.Date(raw$date)
names_of <- c(BRENT = "Brent oil", BRL = "Brazilian real", MXN = "Mexican peso", EUR = "Euro", JPY = "Japanese yen", CNY = "Chinese yuan", ZAR = "South African rand", CAD = "Canadian dollar", NOK = "Norwegian krone")
tail(raw, 2)

## ---- r-primero ----
long <- function(d) data.frame(date = d$date, stack(d[-1]))
p1 <- ggplot(long(raw), aes(date, values, colour = ind)) + geom_line()
p1

## ---- r-guardar1 ----
ggsave("img/ch07-primero-r.png", p1, width = 6, height = 3.4, dpi = 200, bg = "white")

## ---- r-invertir ----
currencies <- setdiff(names(raw), c("date", "BRENT"))
in_dollars <- raw
in_dollars[currencies] <- 1 / raw[currencies]

base100 <- function(d, base) {
  base <- d[d$date == as.Date(base), -1]
  stopifnot(nrow(base) == 1)
  d[-1] <- 100 * sweep(as.matrix(d[-1]), 2, unlist(base), "/")
  d
}
print(tail(base100(in_dollars, "2025-12-31"), 1), digits = 4, row.names = FALSE)

## ---- r-partidas ----
starts <- c("2024-12-31", "2025-12-22", "2025-12-31", "2026-04-07")
gains <- sapply(starts, function(b) unlist(tail(base100(in_dollars, b), 1)[-1]) - 100)
round(gains, 1)

## ---- r-doble ----
clean <- theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
        axis.title = element_blank(), plot.title.position = "plot",
        plot.title = element_text(face = "bold"), plot.caption.position = "plot",
        plot.subtitle = element_text(colour = "#666666"),
        plot.caption = element_text(colour = "#666666", hjust = 0))

d <- subset(in_dollars, date >= as.Date("2025-12-31"))
dual <- function(low, high, title) {
  k <- (high - low) / 100
  ggplot(d, aes(date)) +
    geom_line(aes(y = BRENT), colour = "#257de0") +
    geom_line(aes(y = 50 + (100 * NOK - low) / k), colour = "#f47230") +
    scale_y_continuous(limits = c(50, 150), oob = scales::oob_keep,
                       sec.axis = sec_axis(~ low + (. - 50) * k)) +
    scale_x_date(date_labels = "%m/%y") +
    labs(title = title) + clean
}
p2 <- dual(9.6, 11.1, '"They move together"') + dual(0, 12, '"They have nothing in common"') +
  plot_annotation(title = "The same data, two different right-hand axes", subtitle = "Brent (blue, left) and US cents per Norwegian krone (orange, right)", caption = "Daily data to 22 December 2026. Sources: Federal Reserve (H.10) and EIA.", theme = clean)
p2

round(c(levels = cor(d$BRENT, d$NOK),
        changes = cor(diff(log(d$BRENT)), diff(log(d$NOK)))), 2)

## ---- r-guardar2 ----
ggsave("img/ch07-doble-r.png", p2, width = 7, height = 3.8, dpi = 200, bg = "white")

## ---- r-fechas ----
latest <- unlist(tail(in_dollars, 1)[currencies])
ranking <- in_dollars[c("date", currencies)]
ranking[currencies] <- 100 * sweep(1 / as.matrix(ranking[currencies]), 2, latest, "*") - 100
table(currencies[max.col(head(ranking[currencies], -1))])

d <- transform(long(ranking), asset = as.character(ind))
colours <- c(CNY = "#257de0", BRL = "#f47230")
p3 <- ggplot(d, aes(date, values, group = asset)) +
  geom_line(data = subset(d, !asset %in% names(colours)), colour = "#d5d9de") +
  geom_line(data = subset(d, asset %in% names(colours)), aes(colour = asset), linewidth = 0.8) +
  geom_hline(yintercept = 0, colour = "#666666") +
  scale_colour_manual(values = colours, labels = names_of[names(colours)], name = NULL, breaks = names(colours)) +
  scale_x_date(date_labels = "%m/%Y") +
  labs(title = "The real gains 9% or loses 9%, depending on where you start", subtitle = "Gain against the dollar up to 22 December 2026, by starting date, %", caption = "Daily data to 22 December 2026. Source: Federal Reserve, H.10 release.") +
  clean + theme(legend.position = "top", legend.justification = "left")
p3

## ---- r-guardar3 ----
ggsave("img/ch07-fechas-r.png", p3, width = 7, height = 4.2, dpi = 200, bg = "white")

## ---- r-escala ----
index <- subset(base100(in_dollars, "2025-12-31"), date >= as.Date("2025-12-31"))
d <- transform(long(index), asset = names_of[as.character(ind)])
p4 <- ggplot(subset(d, ind %in% c("BRENT", "BRL", "EUR")), aes(date, values)) +
  geom_hline(yintercept = 100, colour = "#666666") +
  geom_line(colour = "#257de0") +
  facet_wrap(~ asset) +
  scale_x_date(breaks = as.Date(c("2026-01-01", "2026-07-01")), date_labels = "%m/%y") +
  labs(title = "Oil moved in a league of its own", subtitle = "31 December 2025 = 100, same scale in all three panels", caption = "Daily data to 22 December 2026. Sources: Federal Reserve (H.10) and EIA.") + clean
p4

## ---- r-guardar4 ----
ggsave("img/ch07-escala-r.png", p4, width = 7, height = 3.2, dpi = 200, bg = "white")

## ---- r-final ----
d <- subset(d, ind != "BRENT")
close <- subset(d, date == max(date))
order <- close$asset[order(-close$values)]
d$asset <- factor(d$asset, order)
close$asset <- factor(close$asset, order)
close$label_ <- sub("[.]", ".", sprintf("%+.1f%%", close$values - 100))
background <- d[c("date", "values", "ind")]

p5 <- ggplot(d, aes(date, values)) +
  geom_line(data = background, aes(group = ind), colour = "#d5d9de", linewidth = 0.3) +
  geom_hline(yintercept = 100, colour = "#666666", linewidth = 0.4) +
  geom_line(colour = "#257de0", linewidth = 0.8) +
  geom_point(data = close, colour = "#f47230", size = 1.8) +
  geom_text(data = close, aes(label = label_), y = 87.5, hjust = 1, size = 3.4, fontface = "bold") +
  facet_wrap(~ asset, nrow = 2) +
  scale_y_continuous(limits = c(86, 113), breaks = c(90, 100, 110)) +
  scale_x_date(breaks = as.Date(c("2026-01-01", "2026-07-01")), date_labels = "%m/%y") +
  labs(title = "In 2026 almost all these currencies lost ground to the dollar", subtitle = "Value of each currency in dollars, 31 December 2025 = 100. In grey, the other seven", caption = "Daily data to 22 December 2026. Source: Federal Reserve, H.10 release.") +
  clean + theme(strip.text = element_text(hjust = 0))
p5

## ---- r-guardar5 ----
ggsave("img/ch07-final-r.png", p5, width = 7.4, height = 4.6, dpi = 200, bg = "white")
