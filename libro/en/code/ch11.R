## ---- r-datos ----
library(ggplot2)

flows <- read.csv("data/strait_flows.csv")
Hormuz <- subset(flows, strait == "Hormuz")
Hormuz$share <- 100 * Hormuz$mbd / ave(Hormuz$mbd, Hormuz$side, FUN = sum)
print(Hormuz[c("side", "place", "mbd", "share")], digits = 2, row.names = FALSE)
tapply(Hormuz$mbd, Hormuz$side, sum)

## ---- r-repartir ----
split_width <- function(values, width, gap) {
  usable <- width - gap * (length(values) - 1)
  w <- usable * values / sum(values)
  start <- c(0, cumsum(w + gap)[-length(w)]) - width / 2
  data.frame(start, end = start + w)
}
origin <- subset(Hormuz, side == "origin")
round(t(split_width(origin$mbd, 720, 18)))
round(t(split_width(origin$mbd, 302, 0)))

## ---- r-bezier ----
bezier <- function(p0, p1, p2, p3, n = 60) {
  t <- seq(0, 1, length.out = n)
  (1 - t)^3 * p0 + 3 * (1 - t)^2 * t * p1 + 3 * (1 - t) * t^2 * p2 + t^3 * p3
}
# a, b: (left x, right x) at the top and at the bottom.
ribbon <- function(a, b, y0, y1) {
  y <- bezier(y0, y0 + 0.42 * (y1 - y0), y0 + 0.74 * (y1 - y0), y1)
  data.frame(x = c(bezier(a[1], a[1], b[1], b[1]), rev(bezier(a[2], a[2], b[2], b[2]))),
             y = c(y, rev(y)))
}

## ---- r-curva ----
a <- c(-360, -110); b <- c(-150, -40)
panels <- c("Straight lines: they break at the edges", "Curves: they flow")
shapes <- rbind(
  data.frame(x = c(a, rev(b)), y = c(310, 310, 0, 0), panel = panels[1]),
  cbind(ribbon(a, b, 310, 0), panel = panels[2]))
labels <- data.frame(x = c(a[1], a[1], b[1], b[1]), y = 310 * c(1, 0.58, 0.26, 0), g = c(1, 1, 2, 2),
                     txt = c("1  start", "2  pull", "3  pull", "4  end"), panel = panels[2])

ggplot(shapes, aes(x, y)) +
  geom_polygon(fill = "#16a34a") +
  geom_line(aes(group = g), labels, colour = "#ffd166", linetype = "dotted") +
  geom_point(data = labels, colour = "#ffd166", size = 2) +
  geom_text(aes(label = txt), labels, colour = "#ffd166", hjust = 1, nudge_x = -14, size = 3.1) +
  facet_wrap(vars(factor(panel, panels))) +
  coord_cartesian(xlim = c(-580, -30)) +
  theme_void() +
  theme(plot.background = element_rect(fill = "#050505"), plot.margin = margin(10, 10, 10, 10),
        strip.text = element_text(colour = "white", face = "bold", hjust = 0, size = 9.5))

## ---- r-guardar0 ----
ggsave("img/ch11-curva-r.png", width = 7, height = 3.9, dpi = 200, bg = "#050505")

## ---- r-separar ----
spread <- function(x, minimum) {
  for (k in 1:200) for (i in seq_len(length(x) - 1)) {
    half <- (minimum - (x[i + 1] - x[i])) / 2
    if (half > 0) x[c(i, i + 1)] <- x[c(i, i + 1)] + c(-half, half)
  }
  x
}

## ---- r-embudo ----
half_funnel <- function(z, y0, y1, minimum, label_from) {
  top <- split_width(z$mbd, 720, 18)
  bottom <- split_width(z$mbd, 302, 0)
  shapes <- do.call(rbind, lapply(seq_len(nrow(z)), function(i)
    cbind(ribbon(unlist(top[i, ]), unlist(bottom[i, ]), y0, y1), z[i, ], row.names = NULL)))
  z$share <- 100 * z$mbd / sum(z$mbd)
  z$x <- rowMeans(top)
  z$y <- y0
  z <- z[z$share >= label_from, ]
  z$x <- spread(z$x, minimum)
  list(shapes = shapes, labels = z)
}
funnel <- function(d, minimum = 74, label_from = 0, letter = 3, offset = 32) {
  pieces <- lapply(split(d, list(d$strait, d$side), drop = TRUE), function(z) {
    s <- if (z$side[1] == "origin") 1 else -1
    half_funnel(z, 330 * s, 20 * s, minimum, label_from)
  })
  shapes <- do.call(rbind, lapply(pieces, `[[`, "shapes"))
  labels <- do.call(rbind, lapply(pieces, `[[`, "labels"))
  labels$s <- sign(labels$y)
  labels$txt <- vapply(labels$place, function(n) paste(strwrap(n, 10 + 1), collapse = "\n"), "")
  ggplot(shapes, aes(x, y)) +
    geom_polygon(aes(group = interaction(side, place), fill = side, colour = side), linewidth = 0.25) +
    geom_text(aes(y = y + s * 12, label = sprintf("%.0f%%", share), vjust = (1 - s) / 2), labels,
              colour = "white", fontface = "bold", size = letter * 1.15) +
    geom_text(aes(y = y + s * (12 + offset), label = txt, vjust = (1 - s) / 2), labels,
              colour = "#f2f2f2", size = letter, lineheight = 0.9) +
    scale_fill_manual(values = c(origin = "#16a34a", destination = "#dc2626")) +
    scale_colour_manual(values = c(origin = "#4ade80", destination = "#fca5a5")) +
    coord_cartesian(xlim = c(-420, 420), ylim = c(-480, 480)) +
    theme_void(base_size = 10) +
    theme(legend.position = "none", plot.background = element_rect(fill = "#050505", colour = NA),
          plot.margin = margin(12, 12, 10, 12),
          plot.title = element_text(colour = "#ffd166", face = "bold", size = 12.3),
          plot.subtitle = element_text(colour = "#b8b8b8", size = 9, margin = margin(4, 0, 6, 0)),
          plot.caption = element_text(colour = "#b8b8b8", size = 8, hjust = 0))
}

## ---- r-final ----
funnel(Hormuz) +
  annotate("text", x = 0, y = 0, label = "Strait of Hormuz", colour = "white", fontface = "bold", size = 3.7) +
  annotate("text", x = 0, y = c(465, -465), label = c("ORIGIN", "DESTINATION"),
           colour = "#ffd166", fontface = "bold", size = 3.1) +
  labs(title = "Nine in ten barrels of crude leaving through Hormuz go to Asia", subtitle = "Crude oil and condensate, first half of 2025: 14.7 million barrels a day", caption = "Each ribbon's width is its share of the total. Source: EIA with data from Vortexa, March 2026.")

## ---- r-guardar1 ----
ggsave("img/ch11-final-r.png", width = 7, height = 7.6, dpi = 200, bg = "#050505")

## ---- r-todos ----
straits <- unique(flows$strait)
flows$strait <- factor(flows$strait, straits)
total <- aggregate(mbd ~ strait, subset(flows, side == "origin"), sum)
total$txt <- paste(sub("[.]", ".", sprintf("%.1f", total$mbd)), "m b/d")

funnel(flows, minimum = 125, label_from = 8, letter = 2.3, offset = 60) +
  geom_text(aes(x = 0, y = 0, label = strait), total, colour = "white", fontface = "bold", size = 3) +
  geom_text(aes(x = 0, y = -55, label = txt), total, colour = "white", size = 2.5) +
  facet_wrap(vars(strait), ncol = 2) +
  labs(title = "Six chokepoints, six different markets", subtitle = "Crude oil and condensate, first half of 2025. Ribbons of 8% or more are labelled", caption = "Percentages add up to 100 within each panel, but the panels cannot be added together. Source: EIA with data from Vortexa.") +
  theme(strip.text = element_blank())

## ---- r-guardar2 ----
ggsave("img/ch11-todos-r.png", width = 7, height = 9.6, dpi = 200, bg = "#050505")
