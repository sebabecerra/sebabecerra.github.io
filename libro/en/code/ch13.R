## ---- r-datos ----
library(ggplot2)

series <- read.csv("data/uncertainty.csv")
summary(series$index)

## ---- r-crudo ----
years <- 0:10 * 365
ggplot(series, aes(day, index)) +
  geom_line(colour = "#257de0", linewidth = 0.2) +
  scale_x_continuous(breaks = years + 182, labels = paste("Year", 1:11)) +
  labs(title = "The daily figure is noise with something inside", subtitle = "Uncertainty index of an invented country, eleven years", caption = "Simulated data.", x = NULL, y = NULL) +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
        axis.text.x = element_text(size = 8), plot.title.position = "plot", plot.caption.position = "plot",
        plot.title = element_text(face = "bold"), plot.subtitle = element_text(colour = "#666666", size = 9),
        plot.caption = element_text(colour = "#666666", hjust = 0))

## ---- r-guardar0 ----
ggsave("img/ch13-crudo-r.png", width = 7, height = 3.2, dpi = 200, bg = "white")

## ---- r-media ----
series$smooth <- as.numeric(stats::filter(series$index, rep(1 / 30, 30), sides = 1))
series$centred <- as.numeric(stats::filter(series$index, rep(1 / 30, 30), sides = 2))
before <- max(series$smooth[series$day < 2830], na.rm = TRUE)
back <- min(subset(series, day > 2850 & smooth < before)$day)
round(c(before, back, (back - 2830) / 365), 2)

## ---- r-ventana ----
z <- subset(series, day >= 2790 & day <= 2870)
ggplot(z, aes(day - 2830)) +
  geom_vline(xintercept = 0, linetype = "dotted") +
  geom_line(aes(y = centred), colour = "#f47230", linewidth = 0.9) +
  geom_line(aes(y = smooth), colour = "#257de0", linewidth = 0.9) +
  annotate("text", x = 1, y = -0.3, label = "protests\nbegin", hjust = 0, size = 3, lineheight = 0.95) +
  annotate("text", x = -2, y = 0.6, label = "centred: uses 15 days\nthat have not happened yet", hjust = 1, size = 3.2, colour = "#b84a10", lineheight = 0.95) +
  annotate("text", x = 26, y = 0.4, label = "trailing: only what\nhas already happened", hjust = 0, size = 3.2, colour = "#12519b", lineheight = 0.95) +
  coord_cartesian(xlim = c(-42, 48), ylim = c(-0.4, 1.12)) +
  labs(title = "The centred average runs ahead of the news", subtitle = "30-day average around the day the protests begin", caption = "Simulated data.", x = "days since the protests began", y = NULL) +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), plot.title.position = "plot", plot.caption.position = "plot",
        plot.title = element_text(face = "bold"), plot.subtitle = element_text(colour = "#666666", size = 9),
        plot.caption = element_text(colour = "#666666", hjust = 0))

## ---- r-guardar1 ----
ggsave("img/ch13-ventana-r.png", width = 7, height = 3.6, dpi = 200, bg = "white")

## ---- r-eventos ----
events <- data.frame(
  day = c(95, 840, 960, 1290, 1610, 1900, 2330, 2745, 2830, 2975, 3090, 3230, 3480, 3710),
  label = c("Foreign\ncrisis", "Tax\nreform", "Elections", "New\ncabinet", "Labour\nreform",
            "Elections", "Trade\nwar", "Dollar at\nrecord high", "Protests", "Lockdown",
            "Activity\nfalls 14%", "Lockdown\nends", "Referendum", "War\nabroad"))
events$value <- sapply(events$day, function(d)
  max(series$smooth[series$day >= d & series$day <= d + 45], na.rm = TRUE))
round(setNames(events$value, events$day), 2)

## ---- r-pisos ----
assign_levels <- function(day, width) {
  level <- numeric(length(day))
  for (i in seq_along(day)[-1]) {
    clash <- which(day[seq_len(i - 1)] > day[i] - width[i])
    if (length(clash) > 0) level[i] <- 1 + max(level[clash])
  }
  level
}
width <- 36 * sapply(strsplit(events$label, "\n"), function(x) max(nchar(x)))
left <- events$day < 3000
events$level <- c(
  assign_levels(events$day[left], width[left]),
  rev(assign_levels(-rev(events$day[!left]), rev(width[!left]))))
events$level

## ---- r-final ----
events$height <- 2.5 + 0.42 * events$level
bands <- data.frame(from_day = c(2830, 2975), to_day = c(2975, 3230), colour = c("#5a5f69", "#3a3e46"))

ggplot() +
  geom_rect(aes(xmin = from_day, xmax = to_day, ymin = -0.6, ymax = 2.2, fill = colour), bands, alpha = 0.75) +
  geom_hline(yintercept = 0:2, colour = "white", alpha = c(0.35, 0.1, 0.1), linewidth = 0.3) +
  geom_segment(aes(day, -0.6, xend = day, yend = height + 0.15), events,
               colour = "#9aa0aa", linetype = "dotted", linewidth = 0.35) +
  geom_line(aes(day, smooth), series, colour = "#ffb000", linewidth = 0.65, na.rm = TRUE) +
  geom_segment(aes(day, height + 0.15, xend = day + 18, yend = value + 0.05), events,
               colour = "#d8d8d8", linewidth = 0.3, arrow = arrow(length = unit(1.4, "mm"), type = "closed")) +
  geom_text(aes(day + ifelse(left, -12, 12), height, label = label, hjust = as.numeric(left)), events,
            colour = "#f2f2f2", size = 2.65, lineheight = 0.9) +
  scale_fill_identity() +
  scale_x_continuous(breaks = years + 182, labels = paste("Year", 1:11)) +
  scale_y_continuous(breaks = 0:2) +
  coord_cartesian(xlim = c(-260, 4120), ylim = c(-0.6, max(events$height) + 0.25), expand = FALSE) +
  labs(title = "After the protests, uncertainty took more than two years to calm down", subtitle = "Daily index of an invented country, average of the last 30 days. In quiet years it stays near zero", caption = "Simulated data and episodes, with the shape of the Becerra and Sagner (2023) index for Chile.") +
  theme_void() +
  theme(plot.background = element_rect(fill = "#0b0d11", colour = NA), plot.margin = margin(12, 10, 10, 10),
        plot.title.position = "plot", plot.caption.position = "plot",
        axis.text = element_text(colour = "#b8b8b8", size = 8, margin = margin(4, 4, 4, 4)),
        plot.title = element_text(colour = "#ffb000", face = "bold", size = 11.6),
        plot.subtitle = element_text(colour = "#b8b8b8", size = 8.3, margin = margin(4, 0, 6, 0)),
        plot.caption = element_text(colour = "#b8b8b8", size = 7.6, hjust = 0))

## ---- r-guardar2 ----
ggsave("img/ch13-final-r.png", width = 7, height = 5.4, dpi = 200, bg = "#0b0d11")

## ---- r-zoom ----
close_up <- data.frame(  # day of the event, and where its text goes
  day = c(2830, 2925, 2975, 3045, 3090, 3150, 3230, 3265, 3380, 3480),
  x = c(2705, 2790, 2880, 3045, 3175, 3270, 3130, 3385, 3325, 3560),
  y = c(1.35, 1.85, 2.35, 2.45, 2.10, 1.65, 0.32, 1.42, -0.2, 1.22),
  label = c("Protests", "First cases\nabroad", "Lockdown", "First savings\nwithdrawal", "Activity\nfalls 14%", "Second\nwithdrawal", "End of lockdown\n(255 days)", "Stability\nreport", "Vaccine\nplan", "Referendum\n(62%)"))
close_up$value <- sapply(close_up$day, function(d) max(series$smooth[series$day >= d & series$day <= d + 25]))

overlaps <- function(t) {  # pairs of labels that overlap
  w <- 4.7 * sapply(strsplit(t$label, "\n"), function(l) max(nchar(l)))
  p <- expand.grid(i = seq_along(w), j = seq_along(w))
  p <- p[p$j < p$i, ]
  p[abs(t$x[p$i] - t$x[p$j]) < w[p$i] + w[p$j] & abs(t$y[p$i] - t$y[p$j]) < 0.3, ]
}
round(close_up$value, 2)
nrow(overlaps(close_up))

## ---- r-detalle ----
library(patchwork)

clean <- theme_void(base_size = 10) +
  theme(axis.text.x = element_text(colour = "#444444", size = 8, margin = margin(3, 0, 0, 0)),
        plot.title.position = "plot", plot.caption.position = "plot", plot.margin = margin(4, 6, 4, 6),
        plot.title = element_text(face = "bold", size = 12), plot.subtitle = element_text(colour = "#666666", size = 8.6, margin = margin(4, 0, 6, 0)),
        plot.caption = element_text(colour = "#666666", size = 7.6, hjust = 0, margin = margin(6, 0, 0, 0)))
top <- ggplot(series, aes(day, smooth)) +
  annotate("rect", xmin = c(2830, 2975), xmax = c(2975, 3230), ymin = -0.45, ymax = 2.7, fill = c("#d9d9d9", "#bdbdbd")) +
  geom_hline(yintercept = 0, linewidth = 0.4) +
  geom_line(colour = "#ffa500", linewidth = 1.2, na.rm = TRUE) +
  # the arrow leaves the edge of the label and reaches the series
  geom_segment(aes(x + 0.12 * (day - x), y + ifelse(value > y, 0.14, -0.14), xend = day + 10, yend = value + 0.02 * sign(y - value)), close_up,
               colour = "#333333", linewidth = 0.4, arrow = arrow(length = unit(1.6, "mm"), type = "closed")) +
  geom_text(aes(x, y, label = label), close_up, colour = "#333333", size = 2.7, lineheight = 0.9) +
  annotate("text", x = 2650, y = 0:2, label = 0:2, size = 2.8, colour = "#444444", vjust = -0.4) +
  scale_x_continuous(breaks = years[9:10], labels = paste("start of year", 9:10)) +
  coord_cartesian(xlim = c(2640, 3650), ylim = c(-0.45, 2.7), expand = FALSE) +
  clean
bottom <- ggplot(series, aes(day, smooth)) +
  geom_line(colour = "#ffa500", linewidth = 0.5, na.rm = TRUE) +
  annotate("rect", xmin = c(0, 3650), xmax = c(2640, 4015), ymin = -Inf, ymax = Inf, fill = "#8c8c8c", alpha = 0.35) +  # a veil over what is not being looked at
  scale_x_continuous(breaks = years + 182, labels = 1:11, expand = c(0, 0)) +
  clean
top / bottom + plot_layout(heights = c(6, 1)) +
  plot_annotation(title = "Ten events in under two years, and the peak comes after the lockdown", subtitle = "A close-up of the crisis. Light grey marks the protests; dark grey, the lockdown", caption = "Below, all eleven years; the part without a veil is the one enlarged. Simulated data and episodes.", theme = clean)

## ---- r-guardar3 ----
ggsave("img/ch13-detalle-r.png", width = 7, height = 5.6, dpi = 200, bg = "white")

## ---- r-otras ----
others <- read.csv("data/uncertainty_countries.csv")
activity <- read.csv("data/activity.csv")
activity$day <- round((activity$month - 0.5) * 365 / 12)  # a month is drawn on its middle day
trailing <- function(x) as.numeric(stats::filter(x, rep(1 / 30, 30), sides = 1))
series$narrow <- trailing(others$economy)
c(range(activity$change), activity$month[which.min(activity$change)])
round(c(max(series$smooth, na.rm = TRUE), max(series$narrow, na.rm = TRUE)), 2)

## ---- r-doble ----
layer <- c("economic news only", "full index", "activity, % a year (right axis)")
ggplot(series, aes(day)) +
  geom_hline(yintercept = 0, linewidth = 0.4) +
  geom_line(aes(y = narrow, colour = layer[1]), linewidth = 0.7, na.rm = TRUE) +
  geom_line(aes(y = smooth, colour = layer[2]), linewidth = 0.8, na.rm = TRUE) +
  geom_line(aes(y = change / 8, colour = layer[3]), activity, linewidth = 0.7) +
  geom_point(aes(y = change / 8, colour = layer[3]), activity, size = 0.7) +
  scale_colour_manual(values = setNames(c("#1f3fd6", "#ffa500", "#1c7c2c"), layer), breaks = layer, name = NULL) +
  scale_y_continuous(limits = c(-3, 3), breaks = -3:3, sec.axis = sec_axis(~ . * 8, breaks = seq(-24, 24, 6))) +  # 24 is 8 times 3: this makes the two zeros coincide
  scale_x_continuous(breaks = years + 182, labels = paste("Year", 1:11), expand = c(0, 0)) +
  labs(title = "When uncertainty rises, activity falls. Or is it the axis?", subtitle = "Two measures of uncertainty (left axis) and the annual change in activity (right axis)", caption = "Simulated data.") +
  clean +
  theme(axis.text.y = element_text(size = 8, margin = margin(0, 4, 0, 0)), axis.text.y.right = element_text(size = 8, colour = "#1c7c2c", margin = margin(0, 0, 0, 4)),
        legend.position = c(0.17, 0.14), legend.text = element_text(size = 8))

## ---- r-guardar4 ----
ggsave("img/ch13-doble-r.png", width = 7, height = 4.1, dpi = 200, bg = "white")

## ---- r-apilado ----
long <- rbind(data.frame(day = series$day, v = series$smooth, p = "full index"),
               data.frame(day = activity$day, v = activity$change, p = "activity, annual change in %"))
long$p <- factor(long$p, c("full index", "activity, annual change in %"))
ggplot(long, aes(day, v)) +
  annotate("rect", xmin = 2975, xmax = 3230, ymin = -Inf, ymax = Inf, fill = "#dcdcdc") +
  geom_col(aes(fill = v < 0), subset(long, p == "activity, annual change in %"), width = 24) +
  geom_line(data = subset(long, p == "full index"), colour = "#ffa500", linewidth = 0.8, na.rm = TRUE) +
  geom_hline(yintercept = 0, linewidth = 0.35) +
  facet_wrap(~p, ncol = 1, scales = "free_y") +
  scale_fill_manual(values = c("FALSE" = "#1c7c2c", "TRUE" = "#b3261e"), guide = "none") +
  scale_x_continuous(breaks = years + 182, labels = paste("Year", 1:11), expand = c(0, 0)) +
  labs(title = "Activity fell during the lockdown and rebounded a year later", subtitle = "The same data, each with its own axis. Grey marks the lockdown", caption = "Simulated data.") +
  clean +
  theme(strip.text = element_text(hjust = 0, size = 9, margin = margin(5, 0, 5, 0)), axis.text.y = element_text(size = 8, margin = margin(0, 4, 0, 0)))

## ---- r-guardar5 ----
ggsave("img/ch13-apilado-r.png", width = 7, height = 4.4, dpi = 200, bg = "white")

## ---- r-paises ----
countries <- c("country_1", "country_2", "country_3")
round(colMeans(others[countries]), 1)
base <- colMeans(others[others$day <= 7 * 365, countries])  # the seven quiet years equal 100
hundred <- sapply(countries, function(p) trailing(100 * others[[p]] / base[[p]]))
rbind(round(apply(hundred, 2, max, na.rm = TRUE)), apply(hundred, 2, which.max), colSums(hundred[2975:4015, ] > 200))

long <- data.frame(day = rep(others$day, 3), v = c(hundred), p = rep(c("Country 1", "Country 2", "Country 3"), each = nrow(others)))
name_tags <- data.frame(day = c(3190, 2550, 1730), v = c(335, 330, 262), p = c("Country 1", "Country 2", "Country 3"), c = c("#b36b00", "#1f3fd6", "#1c7c2c"))
ggplot(long, aes(day, v)) +
  geom_hline(yintercept = 100, colour = "#666666", linetype = "dotted", linewidth = 0.4) +
  geom_line(aes(colour = c("#ffa500", "#1f3fd6", "#1c7c2c")[factor(p)]), linewidth = 0.75, na.rm = TRUE) +
  geom_text(aes(label = p, colour = c), name_tags, fontface = "bold", hjust = 0, size = 3.2) +
  scale_colour_identity() +
  scale_x_continuous(breaks = years + 182, labels = paste("Year", 1:11), expand = c(0, 0)) +
  coord_cartesian(ylim = c(0, 400), expand = FALSE) +
  labs(title = "The same crisis in three countries, and in one it lasted more than twice as long", subtitle = "Uncertainty index of three invented countries. Each one's average over years 1 to 7 equals 100", caption = "Average of the last 30 days. Simulated data.") +
  clean +
  theme(panel.grid.major.y = element_line(colour = "#ececec", linewidth = 0.4), axis.text.y = element_text(size = 8, margin = margin(0, 4, 0, 0)))

## ---- r-guardar6 ----
ggsave("img/ch13-paises-r.png", width = 7, height = 4.2, dpi = 200, bg = "white")
