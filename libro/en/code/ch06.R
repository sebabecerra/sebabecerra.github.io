## ---- r-datos ----
library(ggplot2)
library(patchwork)

sales <- read.csv("data/supermarket_sales.csv")
sales$date <- as.Date(sales$date)
tail(sales, 3)

## ---- r-primero ----
recent <- subset(sales, date >= as.Date("2021-01-01"))
p1 <- ggplot(recent, aes(date, original)) + geom_line()
p1

## ---- r-guardar1 ----
ggsave("img/ch06-primero-r.png", p1, width = 6, height = 3.2, dpi = 200, bg = "white")

## ---- r-variaciones ----
change <- function(x, k) 100 * (x / c(rep(NA, k), head(x, -k)) - 1)

sales <- transform(sales,
  monthly = change(original, 1),
  annual = change(original, 12),
  monthly_adjusted = change(adjusted, 1))
print(tail(sales[c("date", "monthly", "annual", "monthly_adjusted")], 4),
      digits = 2, row.names = FALSE)

## ---- r-estacional ----
clean <- theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
        axis.title = element_blank(), plot.title.position = "plot",
        plot.title = element_text(face = "bold"), plot.caption.position = "plot",
        plot.subtitle = element_text(colour = "#666666"),
        plot.caption = element_text(colour = "#666666", hjust = 0))

profile <- transform(subset(sales, date >= as.Date("2015-01-01")),
                    year = format(date, "%Y"),
                    month = as.integer(format(date, "%m")),
                    index = 100 * original / trend)
round(tapply(profile$index, profile$month, mean))

p2 <- ggplot(profile, aes(month, index, group = year)) +
  geom_hline(yintercept = 100, colour = "#666666") +
  geom_line(colour = "#c3c8ce") +
  geom_line(data = subset(profile, year == "2026"), colour = "#f47230", linewidth = 1.3) +
  annotate("text", x = 10.1, y = 105, label = "2026", colour = "#191919", fontface = "bold", size = 3.6) +
  annotate("text", x = 11.75, y = 126, label = "December, 22% above trend", hjust = 1, size = 3.6) +
  scale_x_continuous(breaks = 1:12, labels = c("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sept", "Oct", "Nov", "Dec")) +
  labs(title = "December always wins", subtitle = "Supermarket sales in Chile, trend = 100, each line is a year, 2015 to 2026", caption = "Source: own calculations with INE data, Supermarket Sales Index.") + clean
p2

## ---- r-guardar2 ----
ggsave("img/ch06-estacional-r.png", p2, width = 7, height = 4, dpi = 200, bg = "white")

## ---- r-base ----
rebase <- function(x, year) 100 * x / mean(x[format(sales$date, "%Y") == year])
bases <- data.frame(date = sales$date,
                    base_2018 = sales$original,
                    base_2009 = rebase(sales$original, "2009"))
bases$annual_2018 <- change(bases$base_2018, 12)
bases$annual_2009 <- change(bases$base_2009, 12)
print(tail(bases, 2), digits = 4, row.names = FALSE)

## ---- r-trimestre ----
quarter <- paste0(format(sales$date, "%Y"), "-", quarters(sales$date))
by_quarter <- aggregate(original ~ quarter, sales,
                           function(x) c(mean = mean(x), months = length(x)))
tail(do.call(data.frame, by_quarter), 3)

## ---- r-final ----
d <- subset(sales, date >= as.Date("2023-01-01"))
panel <- function(column, title, bars) {
  d$value <- d[[column]]
  p <- ggplot(d, aes(date, value)) + labs(title = title) + clean +
    scale_x_date(breaks = as.Date(paste0(2023:2026, "-01-01")), date_labels = "%Y") +
    theme(plot.title = element_text(face = "plain", size = 10.5))
  if (bars) {
    p + geom_col(aes(fill = date == max(date)), width = 24) +
      scale_fill_manual(values = c("#a8cbf4", "#f47230"), guide = "none") +
      geom_hline(yintercept = 0, colour = "#666666")
  } else {
    p + geom_line(colour = "#257de0", linewidth = 0.8) +
      geom_point(data = tail(d, 1), colour = "#f47230", size = 2.2) +
      scale_y_continuous(limits = c(90, 128))
  }
}
p3 <- panel("original", "Level, 2018 = 100", FALSE) + panel("adjusted", "Seasonally adjusted level, 2018 = 100", FALSE) +
  panel("annual", "Twelve-month change, %", TRUE) + panel("monthly_adjusted", "Seasonally adjusted monthly change, %", TRUE) +
  plot_annotation(title = "One October: +0.1% on the year, -2.2% on the month", subtitle = "Supermarket sales in Chile, January 2023 to October 2026", caption = "Constant prices. Source: INE, Supermarket Sales Index, spliced series.", theme = clean)
p3

## ---- r-guardar3 ----
ggsave("img/ch06-final-r.png", p3, width = 7, height = 5.2, dpi = 200, bg = "white")
