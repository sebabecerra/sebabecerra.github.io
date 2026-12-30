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
            "Activity\nfalls 15%", "Lockdown\nends", "Referendum", "War\nabroad"))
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
