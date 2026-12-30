## ---- r-datos ----
library(ggplot2)
library(patchwork)  # to combine several charts

banks <- data.frame(bank = paste("Bank", 1:5),
                     share = c(20, 23, 17, 21, 19))
banks

## ---- r-primero ----
p1 <- ggplot(banks, aes("", share, fill = bank)) +
  geom_col() +
  coord_polar(theta = "y")
p1

## ---- r-guardar1 ----
ggsave("img/ch02-primero-r.png", p1, width = 6, height = 3.6, dpi = 200, bg = "white")

## ---- r-cortado ----
banks$bank <- reorder(banks$bank, -banks$share)  # largest to smallest

clean <- theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
        axis.title = element_blank(), plot.title = element_text(size = 11))

bars <- ggplot(banks, aes(bank, share)) +
  geom_col(fill = "#257de0", width = 0.7) +
  scale_y_continuous(expand = c(0, 0)) + clean

p2 <- (bars + coord_cartesian(ylim = c(16, 24)) + labs(title = "The axis starts at 16")) +
  (bars + labs(title = "The axis starts at 0"))
p2

## ---- r-guardar2 ----
ggsave("img/ch02-cortado-r.png", p2, width = 7, height = 3.4, dpi = 200, bg = "white")

## ---- r-colores ----
to_linear <- function(x) ifelse(x <= 0.04045, x / 12.92, ((x + 0.055) / 1.055)^2.4)
to_screen <- function(x) {
  x <- pmin(pmax(x, 0), 1)
  ifelse(x <= 0.0031308, 12.92 * x, 1.055 * x^(1 / 2.4) - 0.055)
}
apply_to <- function(colours, matrix_3x3) {
  rgb(t(to_screen(matrix_3x3 %*% to_linear(col2rgb(colours) / 255))))
}

to_grey <- matrix(c(0.2126, 0.7152, 0.0722), 3, 3, byrow = TRUE)
deutan <- matrix(c( 0.367322, 0.860646, -0.227968,
                     0.280085, 0.672501,  0.047413,
                    -0.011820, 0.042940,  0.968881), 3, 3, byrow = TRUE)

apply_to(c("#d62728", "#2ca02c"), deutan)  # red and green, seen with deuteranopia

## ---- r-mapa ----
surface <- expand.grid(x = 1:24, y = 1:12)
surface$z <- exp(-((surface$x - 12.5)^2 / 90 + (surface$y - 6.5)^2 / 25))

paint <- function(palette) {
  colorRampPalette(palette)(101)[round(100 * surface$z) + 1]
}
rainbow_map <- paint(c("#00007f", "#0000ff", "#00ffff", "#ffff00", "#ff0000", "#7f0000"))
single_hue <- paint(c("#eef5fd", "#7bb0ed", "#12519b"))

panel <- function(color, title) {
  ggplot(surface, aes(x, y)) +
    geom_raster(fill = color) +
    coord_equal(expand = FALSE) +
    labs(title = title) +
    theme_void(base_size = 11) +
    theme(plot.margin = margin(4, 8, 4, 8), plot.title = element_text(margin = margin(b = 4)))
}
p3 <- panel(rainbow_map, "Rainbow") + panel(single_hue, "Single hue") +
  panel(apply_to(rainbow_map, to_grey), "Rainbow, in grey") +
  panel(apply_to(single_hue, to_grey), "Single hue, in grey")
p3

## ---- r-guardar3 ----
ggsave("img/ch02-mapa-r.png", p3, width = 7, height = 4.3, dpi = 200, bg = "white")

## ---- r-daltonismo ----
months <- 1:12
series <- data.frame(month = rep(months, 2),
                     value = c(3 + 0.25 * months, 6 - 0.2 * months),
                     line_id = rep(1:2, each = 12))

two_lines <- function(colours, title) {
  ggplot(series, aes(month, value, colour = factor(line_id))) +
    geom_line(linewidth = 1.6) +
    scale_colour_manual(values = colours, guide = "none") +
    labs(title = title) + clean +
    theme(axis.text = element_blank())
}
red_green <- c("#d62728", "#2ca02c")
blue_orange <- c("#257de0", "#f47230")
p4 <- two_lines(red_green, "Red and green") + two_lines(blue_orange, "Blue and orange") +
  two_lines(apply_to(red_green, deutan), "Red and green, with deuteranopia") +
  two_lines(apply_to(blue_orange, deutan), "Blue and orange, with deuteranopia")
p4

## ---- r-guardar4 ----
ggsave("img/ch02-daltonismo-r.png", p4, width = 7, height = 4.3, dpi = 200, bg = "white")

## ---- r-final ----
# in the order of their numbers, to give no hints
banks$bank <- factor(banks$bank, levels = paste("Bank", 1:5), labels = 1:5)

base <- ggplot(banks, aes(bank, 1)) + theme_void(base_size = 11) +
  theme(plot.title = element_text(hjust = 0.5, margin = margin(b = 6)))

angle <- ggplot(banks, aes("", share, group = bank)) +
  geom_col(fill = "#257de0", colour = "white", linewidth = 1) +
  geom_text(aes(x = 1.15, label = bank), position = position_stack(vjust = 0.5),
            colour = "white") +
  coord_polar(theta = "y") + labs(title = "Angle") +
  theme_void(base_size = 11) + theme(plot.title = element_text(hjust = 0.5))

area <- base +
  geom_point(aes(size = share), colour = "#257de0") +
  geom_text(aes(label = bank), colour = "white") +
  scale_size_area(max_size = 15, guide = "none") +
  scale_x_discrete(expand = expansion(add = 0.7)) + labs(title = "Area")

color <- base +
  geom_tile(aes(fill = share), width = 0.92, height = 0.5) +
  geom_text(aes(label = bank), y = 0.65) +
  scale_fill_gradient(low = "#a8cbf4", high = "#12519b", limits = c(15, 25), guide = "none") +
  scale_y_continuous(limits = c(0.5, 1.5)) + labs(title = "Colour")

length_plot <- ggplot(banks, aes(bank, share)) +
  geom_col(fill = "#257de0", width = 0.7) +
  labs(title = "Length") + clean +
  theme(panel.grid = element_blank(), axis.text.y = element_blank(),
        plot.title = element_text(hjust = 0.5))

p5 <- (wrap_elements(angle) + area + color + length_plot) +
  plot_annotation(
    title = "The same five figures: bars show the order, the others make you hunt for it",
    subtitle = "Market share of banks 1 to 5 (%), drawn in four ways",
    caption = "Simulated data. From largest to smallest: Bank 2 23, Bank 4 21, Bank 1 20, Bank 5 19, Bank 3 17.",
    theme = theme(plot.title = element_text(face = "bold"),
                  plot.subtitle = element_text(colour = "#666666"),
                  plot.caption = element_text(colour = "#666666", hjust = 0))
  )
p5

## ---- r-guardar5 ----
ggsave("img/ch02-final-r.png", p5, width = 7, height = 5.4, dpi = 200, bg = "white")
