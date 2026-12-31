## ---- r-datos ----
library(ggplot2)
library(patchwork)

monthly <- read.csv("data/monthly_index.csv")
head(monthly, 3)
nrow(monthly)

## ---- r-retornos ----
december <- subset(monthly, substr(month, 6, 7) == "12")
n <- nrow(december)
returns <- data.frame(
  year = as.integer(substr(december$month[-1], 1, 4)),
  return_pct = round(100 * (december$level[-1] / december$level[-n] - 1), 1))
tail(returns, 3)

## ---- r-resumen ----
average <- mean(returns$return_pct)
near <- sum(abs(returns$return_pct - average) <= 2)
c(nrow(returns), round(average, 1), near, round(100 * mean(returns$return_pct > 0)))
range(returns$return_pct)

## ---- r-primero ----
ggplot(returns, aes(return_pct)) +
  geom_histogram(bins = 30) +
  labs(title = "What the software gives you", y = "years")

## ---- r-guardar0 ----
ggsave("img/ch12-primero-r.png", width = 7, height = 3, dpi = 200)

## ---- r-columnas ----
to_bin <- function(r, width = 10) floor(r / width) * width
to_bin(c(14.7, 3, -3, -44))

returns$bin <- pmin(pmax(to_bin(returns$return_pct), -50), 50)
table(returns$bin)

## ---- r-anchos ----
panels <- c("5 points: many peaks", "10 points: the shape shows", "20 points: the shape is lost")
width_data <- do.call(rbind, lapply(1:3, function(i) {
  a <- c(5, 10, 20)[i]
  as.data.frame(table(x = to_bin(returns$return_pct, a)), stringsAsFactors = FALSE) |>
    transform(x = as.numeric(x) + a / 2, a = a, group = panels[i])
}))
ggplot(width_data, aes(x, Freq, width = 0.9 * a)) +
  geom_col(fill = "#257de0") +
  facet_wrap(vars(factor(group, panels)), scales = "free_y") +
  scale_x_continuous(breaks = c(-40, 0, 40), labels = c("-40%", "0%", "40%")) +
  labs(title = "The same index with three column widths", caption = "Simulated data: an invented index.") +
  theme_minimal(base_size = 11) +
  theme(panel.grid = element_blank(), axis.text.y = element_blank(), axis.title = element_blank(),
        strip.text = element_text(hjust = 0), plot.title = element_text(face = "bold"),
        plot.caption = element_text(colour = "#666666", hjust = 0))

## ---- r-guardar1 ----
ggsave("img/ch12-anchos-r.png", width = 7, height = 3.2, dpi = 200, bg = "white")

## ---- r-filas ----
tiles <- returns[order(returns$bin, returns$return_pct, returns$year), ]  # worst to best within each column
tiles$row <- ave(tiles$return_pct, tiles$bin, FUN = seq_along) - 1  # the first tile goes in row 0
print(subset(tiles, bin == 40), row.names = FALSE)

## ---- r-coordenadas ----
tile_w <- 84; tile_h <- 38; gap <- 4  # size of one tile, as in the original
tiles$x <- (tiles$bin + 50) / 10 * (tile_w + gap)
tiles$y <- tiles$row * (tile_h + gap)
print(subset(tiles, year == 2025), row.names = FALSE)

## ---- r-esquinas ----
# x, y: bottom left corner of the tile; r: radius
corners <- function(x, y, r = 7) {
  t <- seq(0, pi / 2, length.out = 8)
  k <- rep(0:3, each = 8)
  cx <- c(x + tile_w - r, x + r, x + r, x + tile_w - r)
  cy <- c(y + tile_h - r, y + tile_h - r, y + r, y + r)
  data.frame(px = cx[k + 1] + r * cos(t + k * pi / 2),
             py = cy[k + 1] + r * sin(t + k * pi / 2))
}

one <- corners(0, 0)
ggplot(one, aes(px, py)) +
  geom_polygon(fill = "#8fd07a") +
  geom_point(size = 1.6) +
  coord_equal() +
  labs(title = "A tile is 32 points, eight per corner", x = NULL, y = NULL) +
  theme_minimal(base_size = 11) +
  theme(plot.title = element_text(face = "bold"), panel.grid.minor = element_blank())

## ---- r-guardar2 ----
ggsave("img/ch12-ficha-r.png", width = 7, height = 3.6, dpi = 200, bg = "white")

## ---- r-cuerpo ----
shapes <- do.call(rbind, lapply(seq_len(nrow(tiles)), function(i) {
  cbind(corners(tiles$x[i], tiles$y[i]), year = tiles$year[i], bin = tiles$bin[i])
}))  # the 32 points of each of the 151 tiles
dim(shapes)

## ---- r-colores ----
colours <- c("-50" = "#a51d2d", "-40" = "#a51d2d", "-30" = "#cf3a2f", "-20" = "#ff5a36",
             "-10" = "#f39c4a", "0" = "#cfcb5d", "10" = "#8fd07a", "20" = "#54d49a",
             "30" = "#40c8c8", "40" = "#2b8fd8", "50" = "#2563b8")

# black or white, depending on how light the background is
ink <- function(colour) {
  rgb <- col2rgb(colour) / 255
  lin <- ifelse(rgb <= 0.04045, rgb / 12.92, ((rgb + 0.055) / 1.055)^2.4)
  light <- colSums(lin * c(0.2126, 0.7152, 0.0722))
  ifelse(light < 0.18, "#ffffff", "#111111")
}
setNames(ink(colours), names(colours))

## ---- r-pintar ----
latest <- tiles$year == max(tiles$year)  # the tile for the latest year is dark with a light edge
tiles$colour <- ifelse(latest, "#111111", colours[as.character(tiles$bin)])
tiles$edge <- ifelse(latest, "#f5f0d6", tiles$colour)
tiles$letter <- ifelse(latest, "#f5f0d6", ink(tiles$colour))
shapes <- merge(shapes, tiles[c("year", "colour", "edge")], sort = FALSE)
print(tail(tiles[c("year", "return_pct", "colour", "letter")], 3), row.names = FALSE)

## ---- r-pasos ----
canvas <- function(p, t) p + scale_fill_identity() + scale_colour_identity() +
  coord_equal(xlim = c(-10, 974), ylim = c(-10, 1440), expand = FALSE) + labs(title = t) + theme_void() +
  theme(plot.background = element_rect(fill = "black", colour = NA), plot.margin = margin(6, 4, 4, 4),
        plot.title = element_text(colour = "#efe5bf", size = 8))
p1 <- ggplot(tiles) + geom_point(aes(x + tile_w / 2, y + tile_h / 2), colour = "#efe5bf", size = 0.5)
p2 <- ggplot(shapes, aes(px, py, group = year)) + geom_polygon(fill = "#777777")
p3 <- ggplot(shapes, aes(px, py, group = year)) +
  geom_polygon(aes(fill = colours[as.character(bin)]))
p4 <- ggplot(shapes) +
  geom_polygon(aes(px, py, group = year, fill = colour, colour = edge), linewidth = 0.3) +
  geom_text(aes(x + tile_w / 2, y + tile_h / 2, label = year, colour = letter), tiles, size = 1.05)
canvas(p1, "1. One point per year") + canvas(p2, "2. From point to tile") + canvas(p3, "3. The colour of the column") + canvas(p4, "4. The year, with the latest highlighted") +
  plot_layout(nrow = 1) + plot_annotation(theme = theme(plot.background = element_rect(fill = "black", colour = NA)))

## ---- r-guardar3 ----
ggsave("img/ch12-pasos-r.png", width = 9, height = 3.55, dpi = 250, bg = "black")

## ---- r-final ----
ticks <- data.frame(k = seq(-50, 50, 10))
ggplot(shapes) +
  geom_polygon(aes(px, py, group = year, fill = colour, colour = edge), linewidth = 0.5) +
  geom_text(aes(x + tile_w / 2, y + tile_h / 2, label = year, colour = letter), tiles,
            size = 2.6, fontface = "bold") +
  geom_text(aes((k + 50) / 10 * (tile_w + gap) + tile_w / 2, -30, label = paste0(k, "%")), ticks,
            colour = "#efe5bf", size = 3.2) +
  scale_fill_identity() + scale_colour_identity() +
  coord_equal(xlim = c(-6, 970), ylim = c(-50, 1432), expand = FALSE) +
  labs(title = "The average year almost never happens", subtitle = "Annual return of an invented index, 1875 to 2025. The average is 11.1%,\nand only 13 of 151 years came within 2 points of it", caption = "Each column starts at the number below it and spans 10 points; the end columns gather the rest.\nSimulated data: they are not what happened in those years.") +
  theme_void() +
  theme(plot.background = element_rect(fill = "black", colour = NA), plot.margin = margin(14, 12, 10, 12),
        plot.title = element_text(colour = "#ff5b32", face = "bold", size = 19),
        plot.subtitle = element_text(colour = "#efe5bf", size = 9.5, lineheight = 1.2, margin = margin(6, 0, 8, 0)),
        plot.caption = element_text(colour = "#b8b8b8", size = 7.5, hjust = 0, lineheight = 1.2))

## ---- r-guardar4 ----
ggsave("img/ch12-final-r.png", width = 7, height = 11.1, dpi = 200, bg = "black")
