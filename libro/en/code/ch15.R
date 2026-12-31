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

## ---- r-activos ----
assets <- read.csv("data/simulated_assets.csv")
all_prices <- cbind(prices[c("date", "wti")], assets[-1])
series_names <- names(all_prices)[-1]
all_series <- setNames(lapply(series_names, function(s) prepare(all_prices, s)), series_names)
for (s in series_names) {
  d <- all_series[[s]]
  end <- tapply(d$change, d$year, function(x) x[length(x)])
  cat(s, length(end), round(range(d$change), 1), "|", round(end["2026"], 1), sum(end > end["2026"]) + 1, "\n")
}

## ---- r-ficha ----
card <- function(d, name, unit, source, limits) {
  v <- tail(d$change, 1)
  full_range <- range(d$change)
  d$change[d$change < limits[1]] <- NA  # whatever falls below the frame is not drawn, but it is reported
  height <- diff(limits)
  put <- function(x, y, t, ...) annotate("text", x = x * 262, y = limits[1] + y * height, label = gsub("-", "−", t), vjust = 1, ...)
  draw_year(d, "#ffd166", 2) +
    put(-0.1, 1.33, name, colour = "white", size = 3.5, fontface = "bold", hjust = 0) +
    put(-0.1, 1.215, unit, colour = "#9aa0aa", size = 2.5, hjust = 0) +
    put(0.36, 1.32, "2026:", colour = "#c8c8c8", size = 2.8, hjust = 0) +
    put(0.485, 1.32, sprintf("%+.1f%%", v), colour = if (v > 0) "#7dff9b" else "#ff7070", size = 2.8, fontface = "bold", hjust = 0) +
    put(0.69, 1.32, "to 22 Dec", colour = "#c8c8c8", size = 2.8, hjust = 0) +
    put(0.36, 1.21, sprintf("low %+.1f%%", full_range[1]), colour = "#c8c8c8", size = 2.8, hjust = 0) +
    put(0.69, 1.21, sprintf("high %+.1f%%", full_range[2]), colour = "#c8c8c8", size = 2.8, hjust = 0) +
    put(-0.1, -0.13, paste0("Source: ", source), colour = "#9aa0aa", size = 2.3, hjust = 0) +
    put(1, -0.13, paste0(min(d$year), "–2026"), colour = "#9aa0aa", size = 2.3, hjust = 1) +
    coord_cartesian(xlim = c(0, 262), ylim = limits, expand = FALSE, clip = "off") +
    theme(plot.margin = margin(46, 8, 18, 8))
}

## ---- r-tablero ----
cards <- list(
  list("wti", "WTI crude oil", "dollars per barrel", "EIA", c(-100, 155)), list("metal", "A precious metal", "dollars per ounce", "simulated", c(-45, 75)),
  list("market_1", "Large market", "index level", "simulated", c(-60, 60)), list("market_2", "Small market", "index level", "simulated", c(-45, 190)))
wrap_plots(lapply(cards, function(k) card(all_series[[k[[1]]]], k[[2]], k[[3]], k[[4]], k[[5]])), ncol = 2) +
  plot_annotation(title = "Of four prices, only oil had an unusual 2026", subtitle = "Change since the previous year's close. 2026 in yellow and earlier years in grey", caption = "Oil is real data. The metal and the two stock markets are simulated. Low and high over each series' full history.",
                  theme = theme(plot.background = element_rect(fill = "black", colour = NA),
                                plot.title = element_text(colour = "#ffd166", face = "bold", size = 12.5),
                                plot.subtitle = element_text(colour = "#b8b8b8", size = 8.4, margin = margin(3, 0, 6, 0)),
                                plot.caption = element_text(colour = "#b8b8b8", size = 7, hjust = 0)))

## ---- r-guardar4 ----
ggsave("img/ch15-tablero-r.png", width = 7, height = 6.4, dpi = 200, bg = "black")
