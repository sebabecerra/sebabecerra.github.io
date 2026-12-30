## ---- r-datos ----
library(ggplot2)

cpi <- read.csv("data/cpi_chile.csv")
cpi$date <- as.Date(cpi$date)
tail(cpi, 3)

## ---- r-primero ----
with_index <- subset(cpi, !is.na(index))

p1 <- ggplot(with_index, aes(date, index)) +
  geom_line()
p1

## ---- r-guardar1 ----
ggsave("img/ch10-primero-r.png", p1, width = 7, height = 3.8, dpi = 200, bg = "white")

## ---- r-doce ----
value_at <- function(month) cpi$index[cpi$date == as.Date(month)]

# October: the same calculation INE publishes
round(100 * (value_at("2026-10-01") / value_at("2025-10-01") - 1), 1)

# January 2024: the base changes, the result is useless
round(100 * (value_at("2024-01-01") / value_at("2023-01-01") - 1), 1)

## ---- r-tema ----
blue <- "#257de0"; ink <- "#191919"; grey <- "#666666"

book_theme <- function() {
  theme_minimal(base_size = 12) +
    theme(
      panel.grid.minor = element_blank(),
      panel.grid.major.x = element_blank(),
      panel.grid.major.y = element_line(colour = "#e6e6e6", linewidth = 0.3),
      axis.title = element_blank(),
      axis.text = element_text(colour = grey),
      plot.title = element_text(face = "bold", colour = ink),
      plot.subtitle = element_text(colour = grey),
      plot.caption = element_text(colour = grey, hjust = 0, size = 8.5),
      plot.title.position = "plot",
      plot.caption.position = "plot"
    )
}

## ---- r-meta ----
latest <- tail(cpi, 1)

p2 <- ggplot(cpi, aes(date, annual)) +
  annotate("rect", xmin = min(cpi$date), xmax = max(cpi$date),
           ymin = 2, ymax = 4, fill = "#f0f0f0") +
  geom_hline(yintercept = 3, colour = grey, linetype = "dashed", linewidth = 0.4) +
  geom_line(colour = blue, linewidth = 0.9) +
  geom_point(data = latest, colour = blue, size = 2.4) +
  geom_text(data = latest, aes(label = paste0(annual, "%")), colour = ink,
            hjust = -0.25, size = 3.6, fontface = "bold") +
  annotate("text", x = as.Date("2021-06-15"), y = 2.45, hjust = 0, size = 3.3,
           colour = grey, label = "3% target and 2–4% range") +
  scale_x_date(date_breaks = "1 year", date_labels = "%Y",
               expand = expansion(mult = c(0.01, 0.08))) +
  scale_y_continuous(breaks = seq(0, 14, 2), limits = c(0, 15)) +
  labs(title = "Inflation moved away from the target again in 2026", subtitle = "Chile CPI, twelve-month change (%)", caption = "Source: INE, CPI bulletins and press releases. Latest data: November 2026.") +
  book_theme()
p2

## ---- r-guardar2 ----
ggsave("img/ch10-meta-r.png", p2, width = 7, height = 4.2, dpi = 200, bg = "white")

## ---- r-errores ----
errors <- data.frame(
  year = c(2023, 2024, 2025),
  projected = c(3.6, 2.9, 3.6),  # December report of the previous year
  actual = c(3.9, 4.5, 3.5)     # INE, December inflation
)
errors$error <- errors$actual - errors$projected
rmse <- sqrt(mean(errors$error^2))
errors
round(rmse, 2)

## ---- r-central ----
# Year-ends from the report; the other points are our assumptions
anchors <- data.frame(
  date = as.Date(c("2026-11-01", "2026-12-01", "2027-01-01",
                    "2027-12-01", "2028-08-01", "2028-12-01")),
  annual = c(4.8, 5.0, 5.0, 3.6, 3.0, 3.0)
)
months <- seq(as.Date("2026-11-01"), as.Date("2028-12-01"), by = "month")
central <- approx(
  match(anchors$date, months), anchors$annual, xout = seq_along(months)
)$y

# Check: the report publishes averages of 4.3 and 3.2
year <- format(months, "%Y")
round(tapply(central, year, mean)[c("2027", "2028")], 2)

## ---- r-abanico ----
h <- seq_along(months) - 1                    # months since the last data point
sigma <- rmse * pmin(1, sqrt(h / 12))       # grows until month 12

band <- function(level) {
  z <- qnorm(0.5 + level / 2)
  data.frame(date = months, level = level,
             low = central - z * sigma, high = central + z * sigma)
}
bands <- rbind(band(0.90), band(0.66), band(0.33))
subset(bands, date == as.Date("2027-12-01"))

## ---- r-final ----
proj <- data.frame(date = months, annual = central)
recent <- subset(cpi, date >= as.Date("2024-01-01"))
year_ends <- data.frame(
  date = as.Date(c("2026-12-01", "2027-12-01", "2028-12-01")), annual = c(5.0, 3.6, 3.0)
)
year_ends$label <- sprintf("%.1f", year_ends$annual)

p3 <- ggplot(recent, aes(date, annual)) +
  geom_ribbon(data = subset(bands, level == 0.90), inherit.aes = FALSE,
              aes(date, ymin = low, ymax = high), fill = "#d3e5fa") +
  geom_ribbon(data = subset(bands, level == 0.66), inherit.aes = FALSE,
              aes(date, ymin = low, ymax = high), fill = "#a8cbf4") +
  geom_ribbon(data = subset(bands, level == 0.33), inherit.aes = FALSE,
              aes(date, ymin = low, ymax = high), fill = "#7bb0ed") +
  geom_hline(yintercept = 3, colour = grey, linetype = "dashed", linewidth = 0.4) +
  geom_line(colour = ink, linewidth = 0.9) +
  geom_line(data = proj, colour = "#12519b", linewidth = 0.8) +
  geom_point(data = year_ends, colour = "#12519b", size = 2.2) +
  geom_text(data = year_ends, aes(label = label), colour = ink,
            vjust = -1, size = 3.5, fontface = "bold") +
  annotate("text", x = as.Date("2024-01-10"), y = 2.72, hjust = 0, size = 3.3,
           colour = grey, label = "Target: 3%") +
  scale_x_date(date_breaks = "1 year", date_labels = "%Y",
               expand = expansion(mult = c(0.01, 0.04))) +
  scale_y_continuous(breaks = 0:7, limits = c(0, 7)) +
  labs(title = "Inflation would return to 3% only in 2028", subtitle = "Chile CPI, twelve-month change (%). 33, 66 and 90% intervals", caption = "Dots: December projections from the Dec. 2026 Monetary Policy Report, Central Bank of Chile.\nMonthly path and intervals: this book's calculations, not the Central Bank's. Data: INE.") +
  book_theme()
p3

## ---- r-guardar3 ----
ggsave("img/ch10-final-r.png", p3, width = 7, height = 4.6, dpi = 200, bg = "white")
