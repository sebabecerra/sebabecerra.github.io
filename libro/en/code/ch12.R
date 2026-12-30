## ---- r-datos ----
library(ggplot2)

returns <- read.csv("data/returns.csv")
average <- mean(returns$return_pct)
near <- sum(abs(returns$return_pct - average) <= 2)
print(tail(returns, 3), row.names = FALSE)
c(round(average, 1), near, round(100 * mean(returns$return_pct > 0)))

## ---- r-primero ----
ggplot(returns, aes(return_pct)) +
  geom_histogram(bins = 30) +
  labs(title = "What the software gives you", y = "years")

## ---- r-guardar0 ----
ggsave("img/ch12-primero-r.png", width = 7, height = 3, dpi = 200)

## ---- r-fichas ----
stack_years <- function(d, width = 10) {
  d <- d[order(d$year), ]
  d$bin <- floor(d$return_pct / width) * width
  d$row <- ave(d$year, d$bin, FUN = seq_along) - 1
  d
}
tiles <- stack_years(returns)
print(tail(tiles, 3), row.names = FALSE)
table(tiles$bin)

## ---- r-anchos ----
panels <- c("5 points: many peaks", "10 points: the shape shows", "20 points: the shape is lost")
d <- do.call(rbind, lapply(1:3, function(i) {
  a <- c(5, 10, 20)[i]
  cbind(stack_years(returns, a), a = a, group = panels[i])
}))
ggplot(d) +
  geom_rect(aes(xmin = bin, xmax = bin + 0.9 * a, ymin = row, ymax = row + 0.8), fill = "#257de0") +
  facet_wrap(vars(factor(group, panels)), scales = "free_y") +
  scale_x_continuous(breaks = c(-40, 0, 40), labels = c("-40%", "0%", "40%")) +
  labs(title = "The same index with three bin widths", caption = "Simulated data: an invented index over 150 years.") +
  theme_minimal(base_size = 11) +
  theme(panel.grid = element_blank(), axis.text.y = element_blank(), axis.title = element_blank(),
        axis.line.x = element_line(colour = "#666666"), strip.text = element_text(hjust = 0),
        plot.title = element_text(face = "bold"), plot.caption = element_text(colour = "#666666", hjust = 0))

## ---- r-guardar1 ----
ggsave("img/ch12-anchos-r.png", width = 7, height = 3.6, dpi = 200, bg = "white")

## ---- r-esquinas ----
# x, y: bottom left corner; r: radius of the corners
corners <- function(x, y, w = 84, h = 38, r = 7) {
  t <- seq(0, pi / 2, length.out = 8)
  k <- rep(0:3, each = 8)
  cx <- c(x + w - r, x + r, x + r, x + w - r)
  cy <- c(y + h - r, y + h - r, y + r, y + r)
  data.frame(px = cx[k + 1] + r * cos(t + k * pi / 2),
             py = cy[k + 1] + r * sin(t + k * pi / 2))
}
nrow(corners(0, 0))

## ---- r-colores ----
colours <- c("-40" = "#cf3a2f", "-30" = "#ff5a36", "-20" = "#f39c4a", "-10" = "#cfcb5d", "0" = "#8fd07a",
             "10" = "#54d49a", "20" = "#40c8c8", "30" = "#2b8fd8", "40" = "#2563b8")

# black or white, depending on how light the background is
ink <- function(colour) {
  rgb <- col2rgb(colour) / 255
  lin <- ifelse(rgb <= 0.04045, rgb / 12.92, ((rgb + 0.055) / 1.055)^2.4)
  light <- colSums(lin * c(0.2126, 0.7152, 0.0722))
  ifelse(light < 0.18, "#ffffff", "#111111")
}
sapply(colours, ink, USE.NAMES = FALSE) |> setNames(names(colours))

## ---- r-final ----
tiles <- transform(tiles, x = (bin + 40) / 10 * 88, y = row * 42,
                    latest = year == max(year))
tiles$colour <- ifelse(tiles$latest, "#111111", colours[as.character(tiles$bin)])
tiles$edge <- ifelse(tiles$latest, "#f5f0d6", tiles$colour)
tiles$letter <- ifelse(tiles$latest, "#f5f0d6", ink(tiles$colour))
shapes <- do.call(rbind, Map(function(i) cbind(corners(tiles$x[i], tiles$y[i]), tiles[i, ],
                                          row.names = NULL), seq_len(nrow(tiles))))
edges <- data.frame(k = seq(-40, 50, 10))

ggplot(shapes) +
  geom_polygon(aes(px, py, group = year, fill = colour, colour = edge), linewidth = 0.5) +
  geom_text(aes(x + 42, y + 18, label = year, colour = letter), tiles, size = 3, fontface = "bold") +
  geom_text(aes((k + 40) / 10 * 88 - 2, -26, label = paste0(k, "%")), edges, colour = "#efe5bf", size = 3.2) +
  scale_fill_identity() + scale_colour_identity() +
  coord_equal(xlim = c(-30, 9 * 88 + 26), ylim = c(-45, 36 * 42), expand = FALSE) +
  labs(title = "The average year almost never happens", subtitle = "Annual return of an invented index, years 1 to 150. The average is 8.4%,\nand only 16 years came within 2 points of it", caption = "Each tile is one year. The dark one is the latest, year 150. Simulated data.") +
  theme_void() +
  theme(plot.background = element_rect(fill = "black", colour = NA), plot.margin = margin(12, 10, 10, 10),
        plot.title = element_text(colour = "#ff5b32", face = "bold", size = 17),
        plot.subtitle = element_text(colour = "#efe5bf", size = 9.5, lineheight = 1.2, margin = margin(5, 0, 6, 0)),
        plot.caption = element_text(colour = "#b8b8b8", size = 8, hjust = 0))

## ---- r-guardar2 ----
ggsave("img/ch12-final-r.png", width = 7, height = 10.4, dpi = 200, bg = "black")
