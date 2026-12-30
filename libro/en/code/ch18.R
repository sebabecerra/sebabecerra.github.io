## ---- r-datos ----
library(ggplot2)
library(patchwork)

prices <- read.csv("data/daily_prices.csv")[, c("date", "brent")]
prices <- prices[!is.na(prices$brent), ]
prices$date <- as.Date(prices$date)
cpi <- read.csv("data/cpi_chile.csv")
cpi$date <- as.Date(cpi$date)
passages <- read.csv("data/chokepoints.csv")

prices$year <- as.integer(format(prices$date, "%Y"))
close <- tapply(prices$brent, prices$year, function(x) x[length(x)])
prices$change <- as.vector(100 * (prices$brent / close[as.character(prices$year - 1)] - 1))
prices$day <- ave(prices$year, prices$year, FUN = seq_along)

## ---- r-cifras ----
current <- subset(prices, year == 2026)
Hormuz <- passages$q2025h1[passages$strait == "Hormuz"]
average <- tapply(prices$brent, prices$year, mean)
figures <- list(
  brent = tail(current$change, 1), brent_max = max(current$change),
  cpi = tail(cpi$annual, 1), cpi_min = min(tail(cpi$annual, 11)),
  Hormuz = Hormuz, share = 100 * Hormuz / 79.8,  # world oil shipped by sea, EIA
  average_2025 = average[["2025"]], average_2026 = average[["2026"]])
for (k in names(figures)) cat(sprintf("%-15s %6.1f\n", k, figures[[k]]))

## ---- r-comprobar ----
peak <- current[which.max(current$change), ]
before <- subset(prices, year < 2026 & day <= peak$day)
cat(format(peak$date), round(max(before$change, na.rm = TRUE), 1), "\n")
n <- nrow(cpi)
high <- max(which(cpi$annual[-n] >= cpi$annual[n]))
cat(format(cpi$date[high]), cpi$annual[high], "\n")

## ---- r-piezas ----
blue <- "#257de0"; orange <- "#f47230"; grey <- "#666666"; ink <- "#191919"

number <- function(x, d = 0) sub(".", ".", sprintf(paste0("%.", d, "f"), x), fixed = TRUE)
fill_in <- function(s, x) sub("{x}", x, s, fixed = TRUE)

clean <- theme_minimal(base_size = 8) +
  theme(panel.grid = element_blank(), axis.title = element_blank(), axis.line.x = element_line(colour = "#cccccc"),
        axis.text = element_text(colour = grey, size = 8), plot.title.position = "plot",
        plot.title = element_text(face = "bold", size = 10, colour = ink),
        plot.subtitle = element_text(size = 8, colour = grey), plot.margin = margin(6, 8, 4, 8))

tile <- function(figure, text, colour) {
  ggplot() +
    annotate("text", x = 0, y = 1, label = figure, hjust = 0, vjust = 1, size = 8.8, fontface = "bold", colour = colour) +
    annotate("text", x = 0, y = 0.5, label = paste(strwrap(text, 33), collapse = "\n"),
             hjust = 0, vjust = 1, size = 2.8, lineheight = 1.05, colour = ink) +
    coord_cartesian(xlim = c(0, 1), ylim = c(-0.15, 1), clip = "off") +
    theme_void() + theme(plot.margin = margin(4, 4, 4, 8))
}

## ---- r-pagina ----
tiles <- tile(paste0("+", number(figures$brent), "%"), fill_in("rise in Brent over the year. On 7 April it reached {x}%, more than any other year by then", number(figures$brent_max)), orange) +
  tile(paste0(number(figures$cpi, 1), "%"), fill_in("annual inflation in Chile in November, the highest since March 2025. In February it was {x}%", number(figures$cpi_min, 1)), blue) +
  tile(paste0(number(figures$share), "%"), fill_in("of the oil shipped by sea passed through Hormuz before the crisis: {x} million barrels a day", number(figures$Hormuz, 1)), ink)

starts <- as.vector(tapply(current$day, format(current$date, "%m"), min))[c(1, 3, 5, 7, 9, 11)]
a <- ggplot(subset(prices, year >= 1988 & year < 2026), aes(day, change)) +
  geom_line(aes(group = year), colour = "#8a8a8a", alpha = 0.3, linewidth = 0.25) +
  geom_hline(yintercept = 0, colour = ink, linewidth = 0.3) +
  geom_line(data = current, colour = orange, linewidth = 1) +
  annotate("text", x = peak$day + 4, y = peak$change, label = "2026", colour = orange, fontface = "bold", hjust = 0, size = 3.6) +
  scale_x_continuous(breaks = starts, labels = strsplit("Jan,Mar,May,Jul,Sep,Nov", ",")[[1]], expand = c(0.005, 0)) +
  scale_y_continuous(labels = function(x) paste0(x, "%")) +
  labs(title = "1. No year had started like this since 1988", subtitle = "Brent, % since the previous close. 2026 and the 38 years before it") + clean

b <- ggplot(cpi, aes(date, annual)) +
  annotate("rect", xmin = min(cpi$date), xmax = max(cpi$date), ymin = 2, ymax = 4, fill = "#eeeeee") +
  geom_line(colour = blue, linewidth = 0.8) +
  geom_point(data = tail(cpi, 1), colour = blue, size = 1.6) +
  annotate("text", x = min(cpi$date) + 15, y = 2.6, label = "range of 2 to 4%", hjust = 0, size = 2.6, colour = grey) +
  scale_y_continuous(limits = c(0, 15), expand = c(0, 0)) +
  labs(title = "2. Inflation left the range", subtitle = "Chile, twelve-month change, %") + clean

c <- ggplot(passages, aes(q2025h1, reorder(strait, q2025h1), fill = strait == "Hormuz")) +
  geom_col(width = 0.7) +
  geom_text(aes(label = number(q2025h1, 1)), hjust = -0.2, size = 2.6, colour = ink) +
  scale_fill_manual(values = c("#c9cdd2", ink), guide = "none") +
  scale_x_continuous(limits = c(0, 27), breaks = NULL, expand = c(0, 0)) +
  labs(title = "3. The exposed passage was one of the largest", subtitle = "Million barrels a day, 1st half 2025") + clean + theme(axis.line.x = element_blank())

page <- wrap_elements(full = tiles) / a / (b + c) + plot_layout(heights = c(1.05, 2.5, 1.9)) +
  plot_annotation(title = "A year of expensive oil that ended with inflation rising", subtitle = "One-page report. Data to 22 December 2026", caption = "Sources: EIA, INE. Target range: Central Bank of Chile. Oil and inflation are shown together, not as cause and effect.",
                  theme = theme(plot.title = element_text(face = "bold", size = 14.5, colour = ink),
                                plot.subtitle = element_text(size = 9, colour = grey),
                                plot.caption = element_text(size = 6.4, colour = grey, hjust = 0)))
page

## ---- r-guardar1 ----
ggsave("img/ch18-pagina-r.png", page, width = 7, height = 8.8, dpi = 200, bg = "white")
