## ---- r-datos ----
download <- function(url, folder, today = Sys.Date()) {
  target <- file.path(folder, paste0("fsi_", today, ".csv"))
  if (!file.exists(target)) download.file(url, target, quiet = TRUE, mode = "wb")
  target
}

url <- "https://www.financialresearch.gov/financial-stress-index/data/fsi.csv"
file <- download(url, "data", as.Date("2026-12-29"))  # without a date, it uses today's
fsi <- read.csv(file, check.names = FALSE)
fsi$Date <- as.Date(fsi$Date)
tail(fsi[, 1:7], 3)

## ---- r-primero ----
plot(fsi$Date, fsi[["OFR FSI"]], type = "l")

## ---- r-guardar1 ----
png("img/ch05-primero-r.png", width = 1200, height = 680, res = 200)
par(mar = c(3, 4, 1, 1))
plot(fsi$Date, fsi[["OFR FSI"]], type = "l")
invisible(dev.off())

## ---- r-revisar ----
check_data <- function(d, downloaded) {
  parts <- rowSums(d[c("Credit", "Equity valuation", "Safe assets", "Funding", "Volatility")])
  tests <- c(
    "no missing data" = !anyNA(d),
    "dates in order, none repeated" = !is.unsorted(d$Date, strictly = TRUE),
    "latest figure is under ten days old" = as.numeric(downloaded - max(d$Date)) <= 10,
    "the parts add up to the total" = max(abs(parts - d[["OFR FSI"]])) < 0.01)
  if (!all(tests)) stop("Failed: ", names(tests)[!tests][1])
  tests
}
check_data(fsi, as.Date("2026-12-29"))

## ---- r-comparar ----
library(ggplot2)
clean <- theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
        axis.title = element_blank(), plot.title.position = "plot",
        plot.title = element_text(face = "bold"), plot.caption.position = "plot",
        plot.subtitle = element_text(colour = "#666666"),
        plot.caption = element_text(colour = "#666666", hjust = 0))

sales <- read.csv("data/sales_two_vintages.csv")
sales$date <- as.Date(sales$date)
change <- function(x) 100 * (x / c(NA, head(x, -1)) - 1)
rev <- data.frame(date = sales$date, before = change(sales$v2023),
                  now = change(sales$v2026))
rev <- tail(rev, 14)
print(tail(rev, 3), digits = 2, row.names = FALSE)

p2 <- ggplot(rev, aes(date)) +
  geom_hline(yintercept = 0, colour = "#666666") +
  geom_segment(aes(xend = date, y = before, yend = now), colour = "#d5d9de", linewidth = 2) +
  geom_point(aes(y = before), colour = "#a3a9b0", size = 3) +
  geom_point(aes(y = now), colour = "#f47230", size = 3) +
  annotate("text", x = as.Date("2023-08-22"), y = 0.7, label = "2023 version: 0.7%", hjust = 1, colour = "#555b62", size = 3.4) +
  annotate("text", x = as.Date("2023-09-01"), y = 3.3, label = "2026 version: 2.7%", size = 3.4) +
  scale_y_continuous(limits = c(-5, 3.5), breaks = seq(-4, 2, 2)) +
  scale_x_date(breaks = rev$date[c(1, 5, 9, 14)], labels = c("Sept 2022", "Jan 2023", "May 2023", "Oct 2023"), expand = expansion(add = 35)) +
  labs(title = "The past changes too", subtitle = "Supermarket sales in Chile, seasonally adjusted monthly change, %", caption = "Source: INE, Supermarket Sales Index, series with base years 2014 and 2018.") + clean
p2

## ---- r-guardar2 ----
ggsave("img/ch05-comparar-r.png", p2, width = 7, height = 4, dpi = 200, bg = "white")

## ---- r-paginas ----
world_bank <- function(indicator, country, base = "https://api.worldbank.org/v2") {
  page <- 1
  rows <- list()
  repeat {
    r <- jsonlite::fromJSON(sprintf("%s/country/%s/indicator/%s?format=json&per_page=100&page=%d",
                                    base, country, indicator, page))
    rows[[page]] <- r[[2]][c("date", "value")]
    if (page >= r[[1]]$pages) break  # the first part of the reply says how many there are
    page <- page + 1
  }
  d <- do.call(rbind, rows)
  data.frame(year = as.integer(d$date), value = d$value)
}

## ---- r-final ----
update_chart <- function(d, downloaded) {
  latest <- tail(d, 1)
  v <- latest[["OFR FSI"]]
  title <- if (v < 0) "Markets are calmer than their average" else "Financial stress is above its average"
  peaks <- d[d$Date %in% as.Date(c("2008-10-10", "2020-03-19")), ]
  peaks$label <- c("10 October 2008: 29.3", "19 March 2020: 10.3")
  ggplot(d, aes(Date, `OFR FSI`)) +
    geom_hline(yintercept = 0, colour = "#666666") +
    geom_line(colour = "#257de0", linewidth = 0.5) +
    geom_point(data = latest, colour = "#f47230", size = 2.5) +
    geom_text(data = peaks, aes(label = label), hjust = -0.06, vjust = 0.6, size = 3.5) +
    annotate("text", x = latest$Date, y = v, vjust = 2.4, hjust = 0.8, fontface = "bold",
             size = 3.6, label = scales::label_number(accuracy = 0.1)(v)) +
    scale_y_continuous(limits = c(-8, 31), breaks = seq(0, 30, 10)) +
    labs(title = title, subtitle = "OFR Financial Stress Index, daily. Zero is the normal level",
         caption = paste0("Source: Office of Financial Research, US. Data to ", (function(x) format(x, "%Y-%m-%d"))(max(d$Date)), ", downloaded on ", (function(x) format(x, "%Y-%m-%d"))(downloaded), ".")) +
    clean
}
p3 <- update_chart(fsi, as.Date("2026-12-29"))
p3

## ---- r-guardar3 ----
ggsave("img/ch05-final-r.png", p3, width = 7, height = 4.2, dpi = 200, bg = "white")
