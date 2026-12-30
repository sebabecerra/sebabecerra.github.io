## ---- r-datos ----
library(ggplot2)

prices <- read.csv("data/daily_prices.csv")
prices$date <- as.Date(prices$date)
print(tail(prices, 3), row.names = FALSE)

## ---- r-preparar ----
prepare <- function(prices, series) {
  d <- data.frame(date = prices$date, p = prices[[series]])
  d <- d[!is.na(d$p), ]
  d$year <- as.integer(format(d$date, "%Y"))
  close <- tapply(d$p, d$year, function(x) x[length(x)])
  d$change <- 100 * (d$p / close[as.character(d$year - 1)] - 1)
  d <- d[!is.na(d$change), ]
  d$day <- ave(d$year, d$year, FUN = seq_along)
  d
}
brent <- prepare(prices, "brent")
current <- subset(brent, year == 2026)
print(current[c(1, which.max(current$change), nrow(current)), ], digits = 4, row.names = FALSE)

## ---- r-espagueti ----
ggplot(brent, aes(day, change, colour = factor(year))) +
  geom_line(linewidth = 0.4) +
  labs(title = "Thirty-nine years, thirty-nine colours", x = NULL, y = NULL, colour = NULL) +
  theme_minimal(base_size = 11) +
  theme(legend.text = element_text(size = 6), legend.key.height = unit(3, "mm"), plot.title = element_text(face = "bold"))

## ---- r-guardar0 ----
ggsave("img/ch15-espagueti-r.png", width = 7, height = 3.6, dpi = 200, bg = "white")

## ---- r-lugar ----
for (k in c(20, 66, 150, 248)) {
  d <- brent[brent$day == k, ]
  d <- d[order(-d$change), ]
  rank <- which(d$year == 2026)
  o <- d[d$year < 2026, ][1, ]
  cat(k, rank, round(d$change[rank], 1), "|", o$year, round(o$change, 1), "\n")
}

## ---- r-dibujar ----
names_m <- strsplit("Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec", ",")[[1]]
month_start <- as.vector(tapply(current$day, format(current$date, "%m"), min))
percent <- function(x) paste0(x, "%")

draw_year <- function(d, colour = "#ffb000", step = 1) {
  current <- d[d$year == 2026, ]
  k <- seq(1, 12, by = step)
  ggplot(d, aes(day, change)) +
    geom_line(aes(group = year), d[d$year < 2026, ], colour = "white", alpha = 0.22, linewidth = 0.3) +
    geom_hline(yintercept = 0, colour = "white", alpha = 0.6, linewidth = 0.3) +
    geom_line(data = current, colour = colour, linewidth = 1.05) +
    geom_point(data = current[nrow(current), ], colour = colour, size = 1.8) +
    scale_x_continuous(breaks = month_start[k], labels = names_m[k]) +
    scale_y_continuous(labels = percent) +
    labs(x = NULL, y = NULL) +
    theme_minimal(base_size = 10) +
    theme(plot.background = element_rect(fill = "black", colour = NA), panel.grid.minor = element_blank(),
          panel.grid.major.x = element_blank(), panel.grid.major.y = element_line(colour = "#1c1c1c"),
          axis.text = element_text(colour = "#c8c8c8", size = 8), plot.margin = margin(10, 8, 8, 8),
          plot.title.position = "plot", plot.caption.position = "plot",
          plot.title = element_text(colour = colour, face = "bold", size = 13),
          plot.subtitle = element_text(colour = "#b8b8b8", size = 8.6),
          plot.caption = element_text(colour = "#b8b8b8", size = 7.8, hjust = 0))
}

## ---- r-final ----
last <- do.call(rbind, lapply(c(1999, 2009, 2008), function(a) tail(brent[brent$year == a, ], 1)))
peak <- current[which.max(current$change), ]
draw_year(brent) +
  geom_text(aes(day + 3, label = year), last, colour = "#c8c8c8", hjust = 0, size = 3) +
  annotate("text", x = peak$day - 4, y = peak$change + 5, label = "7 April: +125%",
           colour = "#ffb000", fontface = "bold", hjust = 1, size = 3.5) +
  annotate("label", x = 250, y = tail(current$change, 1) - 9, label = "2026: +52%", fill = "black", label.size = 0,
           colour = "#ffb000", fontface = "bold", hjust = 0, size = 3.5) +
  coord_cartesian(xlim = c(0, 292), ylim = c(-92, 158), expand = FALSE, clip = "off") +
  labs(title = "Oil had never risen this much by that point in the year", subtitle = "Brent price, change since the previous year's close. 2026 in amber, every year since 1988 in grey", caption = "Data to 22 December 2026. Aligned by trading day. Source: EIA.")

## ---- r-guardar1 ----
ggsave("img/ch15-final-r.png", width = 7, height = 5, dpi = 200, bg = "black")

## ---- r-paneles ----
library(patchwork)

panel <- function(s, t, colour, limits) {
  d <- prepare(prices, s)
  v <- tail(d$change, 1)
  draw_year(d, colour, 3) +
    coord_cartesian(ylim = limits) +
    labs(title = sprintf("%s: %+.0f%%", t, v)) +
    theme(plot.title = element_text(size = 10), plot.margin = margin(4, 6, 4, 4))
}
(panel("brent", "Brent crude oil", "#ffb000", c(-100, 155)) + panel("wti", "WTI crude oil", "#ff7a3d", c(-100, 155))) /
  (panel("real", "US dollar in reais", "#3ddc84", c(-40, 85)) + panel("yen", "US dollar in yen", "#4cc3ff", c(-40, 85))) +
  plot_annotation(title = "Oil's strange year was not a strange year for currencies", subtitle = "Change since the previous year's close. Each row has its own scale", caption = "WTI closed below zero on 20 April 2020; that line continues outside the panel. Sources: EIA and Federal Reserve (H.10).",
                  theme = theme(plot.background = element_rect(fill = "black", colour = NA),
                                plot.title = element_text(colour = "white", face = "bold", size = 12),
                                plot.subtitle = element_text(colour = "#b8b8b8", size = 8.6),
                                plot.caption = element_text(colour = "#b8b8b8", size = 7, hjust = 0)))

## ---- r-guardar2 ----
ggsave("img/ch15-paneles-r.png", width = 7, height = 5.8, dpi = 200, bg = "black")
