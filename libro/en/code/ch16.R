## ---- r-datos ----
library(ggplot2)
library(patchwork)

cpi <- read.csv("data/cpi_chile.csv")
cpi$date <- as.Date(cpi$date)
prices <- read.csv("data/daily_prices.csv")
prices$date <- as.Date(prices$date)
prices <- subset(prices, date >= as.Date("2026-01-01") & !is.na(brent))

## ---- r-estilo ----
blue <- "#257de0"

house_style <- function(base = 9) {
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
a <- ggplot(cpi, aes(date, annual)) + geom_line()
b <- ggplot(prices, aes(date, brent)) + geom_line()

c <- ggplot(cpi, aes(date, annual)) +
  geom_line(colour = blue, linewidth = 0.8) +
  scale_x_date(date_labels = "%Y") + coord_cartesian(ylim = c(0, NA)) +
  labs(title = "Inflation is back above 4%", subtitle = "Twelve-month change, %", caption = "Source: INE.") + house_style(7.5)
d <- ggplot(prices, aes(date, brent)) +
  geom_line(colour = blue, linewidth = 0.8) +
  scale_x_date(date_labels = "%m", date_breaks = "2 months") + coord_cartesian(ylim = c(0, NA)) +
  labs(title = "Oil ends the year above 90 dollars", subtitle = "Brent, dollars per barrel, 2026", caption = "Source: EIA.") + house_style(7.5)
(a + b) / (c + d)

## ---- r-guardar1 ----
ggsave("img/ch16-estilo-r.png", width = 7, height = 5.6, dpi = 200, bg = "white")

## ---- r-medidas ----
sizes <- list(report = c(6.5, 3.8, 9), slide = c(13.3, 7.5, 24))  # width, height, base

save_chart <- function(chart, use, note) {
  m <- sizes[[use]]
  ggsave(paste0(note, "-", use, ".png"), chart(m[3]), width = m[1], height = m[2], dpi = 200, bg = "white")
}

line_chart <- function(base) {
  ggplot(cpi, aes(date, annual)) +
    geom_line(colour = blue, linewidth = base / 11) +
    scale_x_date(date_labels = "%Y") + coord_cartesian(ylim = c(0, 15)) +
    labs(title = "Inflation is back above 4%", subtitle = "Twelve-month change, %", caption = "Source: INE.") + house_style(base)
}
save_chart(line_chart, "report", "img/ch16-inflation")
save_chart(line_chart, "slide", "img/ch16-inflation")

## ---- r-guardar2 ----
r <- function(t) plot_annotation(title = t, theme = theme(plot.title = element_text(size = 8, face = "bold", colour = "#c2410c")))
wrap_elements(line_chart(3.2) + r("With report-sized type")) + wrap_elements(line_chart(7.6) + r("With slide-sized type"))
ggsave("img/ch16-lamina-r.png", width = 7, height = 2.7, dpi = 200, bg = "white")
unlink(paste0("img/ch16-inflation-", c("report", "slide"), ".png"))

## ---- r-parrafo ----
months <- strsplit("January,February,March,April,May,June,July,August,September,October,November,December", ",")[[1]]
number <- function(x) sub(".", ".", sprintf("%.1f", x), fixed = TRUE)
month_year <- function(f) paste0(months[as.integer(format(f, "%m"))], " ", format(f, "%Y"))
fill_in <- function(s, ...) {
  v <- list(...)
  for (k in names(v)) s <- gsub(paste0("{", k, "}"), v[[k]], s, fixed = TRUE)
  s
}

paragraph <- function(cpi) {
  n <- nrow(cpi)
  v <- cpi$annual[n]
  d <- round(v - 3, 1)
  compare <- if (d == 0) "exactly on the 3% target" else fill_in(if (d > 0) "{d} points above the 3% target" else "{d} points below the 3% target", d = number(abs(d)))
  higher <- which(cpi$annual[-n] >= v)
  c <- round(v - cpi$annual[n - 1], 1)
  place <- if (c > 0 && length(higher) && max(higher) < n - 6) {
    fill_in("That is the highest figure since {m}.", m = month_year(cpi$date[max(higher)]))
  } else if (c == 0) {
    "That is the same figure as the month before."
  } else fill_in(if (c > 0) "That is {d} points more than the month before." else "That is {d} points less than the month before.", d = number(abs(c)))
  fill_in("In {month} prices were {v}% higher than a year earlier, {compare}. {place}", month = month_year(cpi$date[n]), v = number(v), compare = compare, place = place)
}
writeLines(strwrap(paragraph(cpi), 76))

## ---- r-cambio ----
trial <- cpi
trial$annual[nrow(trial)] <- 2.7
writeLines(strwrap(paragraph(trial), 76))
writeLines(strwrap(paragraph(head(cpi, -4)), 76))

## ---- r-revisar ----
check <- function(cpi, cutoff) {
  all_months <- seq(min(cpi$date), max(cpi$date), by = "month")
  x <- cpi$annual
  problems <- c("months are missing", "there are empty values", "values out of range", "the last figure is not from the cut-off date")[c(
    length(all_months) != nrow(cpi),
    anyNA(x),
    any(x < -5 | x > 30, na.rm = TRUE),
    max(cpi$date) != as.Date(cutoff))]
  if (length(problems)) paste(problems, collapse = "; ") else "Data are up to date"
}
cat(check(cpi, "2026-11-01"), "\n")
trial$annual[4] <- 48
cat(check(trial[-11, ], "2026-12-01"), "\n")

## ---- r-secreto ----
firms <- read.csv("data/firms.csv")

risk <- function(firms) {
  r <- do.call(rbind, lapply(split(firms, firms$sector), function(g) {
    v <- sort(g$sales, decreasing = TRUE)
    data.frame(sector = g$sector[1], n = length(v), total = sum(v), largest = v[1], second = v[2])
  }))
  r$error_pct <- round(100 * (r$total - r$second - r$largest) / r$largest, 1)
  r$goes_out <- r$n >= 4 & r$error_pct >= 20
  r
}
print(risk(firms), row.names = FALSE)

## ---- r-agrupar ----
groups <- firms
groups$sector[groups$sector %in% c("Energy", "Ports")] <- "Energy and ports"
print(risk(groups), row.names = FALSE)

## ---- r-barras ----
bars <- function(r, t) {
  ggplot(r, aes(total, reorder(sector, total), fill = goes_out)) +
    geom_col(width = 0.72) +
    geom_text(aes(label = format(total, big.mark = ",", decimal.mark = ".", trim = TRUE)), hjust = -0.15, size = 3, colour = "#191919") +
    scale_fill_manual(values = c(`TRUE` = blue, `FALSE` = "#f47230"), guide = "none") +
    scale_x_continuous(limits = c(0, 2100), breaks = NULL) +
    labs(title = t) + house_style(9) +
    theme(panel.grid.major.y = element_blank(), axis.line.x = element_blank(), plot.title = element_text(size = 9.5),
          plot.title.position = "panel", axis.text.y = element_text(colour = "#191919"))
}
bars(risk(firms), "What was about to be released") / bars(risk(groups), "What can be released") +
  plot_layout(heights = c(6, 5)) +
  plot_annotation(title = "Two bars gave away one firm's sales", subtitle = "Sales by sector, millions. Simulated data",
                  theme = theme(plot.title = element_text(face = "bold", size = 12, colour = "#191919"),
                                plot.subtitle = element_text(size = 9, colour = "#666666")))

## ---- r-guardar3 ----
ggsave("img/ch16-secreto-r.png", width = 7, height = 4.6, dpi = 200, bg = "white")
