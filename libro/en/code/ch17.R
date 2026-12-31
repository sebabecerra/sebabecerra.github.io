## ---- r-datos ----
library(ggplot2)
library(patchwork)

market <- read.csv("data/market.csv")
t(market[c(1, 2, 240), ])

## ---- r-retornos ----
dates <- c("yesterday", "year_end", "ago_1", "ago_5", "ago_10")
horizons <- c("1 day", "This year", "1 year", "5 years", "10 years")
market[horizons] <- 100 * (market$today / market[dates] - 1)
market$weight <- 100 * market$value / sum(market$value)
sample_rows <- market[c(1, 2, 240), c("code", "weight", horizons)]
sample_rows[-1] <- round(sample_rows[-1], 2)
print(sample_rows, row.names = FALSE)
colSums(is.na(market[horizons]))

## ---- r-cuenta ----
day <- market[["1 day"]]
before <- market$value / (1 + day / 100)
index <- 100 * (sum(market$value) / sum(before) - 1)
contribution <- 100 * (market$value - before) / sum(before)
top_ten <- order(-market$weight)[1:10]
c(nrow(market), sum(day > 0), round(mean(day), 2), round(index, 2))
c(round(sum(market$weight[top_ten]), 1), round(sum(contribution[top_ten]), 2), round(sum(contribution[-top_ten]), 2))

## ---- r-cuadrar ----
squarify <- function(area, x, y, width, height) {
  # first, from weight to square pixels
  area <- area / sum(area) * width * height
  boxes <- NULL
  i <- 1
  while (i <= length(area)) {
    side <- min(width, height)
    worst <- function(row) {  # the most stretched box in the row; 1 is a square
      s <- sum(row)
      max(side^2 * row[1] / s^2, s^2 / (side^2 * row[length(row)]))
    }
    j <- i
    while (j < length(area) && worst(area[i:(j + 1)]) <= worst(area[i:j])) j <- j + 1  # one more fits if the row gets no worse
    row <- area[i:j]
    thickness <- sum(row) / side
    length <- row / thickness
    pos <- cumsum(length) - length
    if (width >= height) {  # carry on in the space that is left
      boxes <- rbind(boxes, cbind(x, y + pos, thickness, length))
      x <- x + thickness
      width <- width - thickness
    } else {
      boxes <- rbind(boxes, cbind(x + pos, y, length, thickness))
      y <- y + thickness
      height <- height - thickness
    }
    i <- j + 1
  }
  unname(boxes)
}
round(squarify(c(6, 6, 4, 3, 2, 2, 1), 0, 0, 6, 4), 2)

## ---- r-tiras ----
tech <- sort(market$weight[market$sector == "Technology"], decreasing = TRUE)
length <- tech / sum(tech) * 600
strips <- cbind(cumsum(length) - length, 0, length, 400)
d <- data.frame(unname(rbind(strips, squarify(tech, 0, 0, 600, 400))),
                m = rep(factor(c("In strips", "Nearly square"), c("In strips", "Nearly square")), each = length(tech)))
ggplot(d) +
  geom_rect(aes(xmin = X1, xmax = X1 + X3, ymin = X2, ymax = X2 + X4), fill = "#78b9ff", colour = "white", linewidth = 0.3) +
  facet_wrap(vars(m)) +
  scale_y_reverse() + coord_equal(expand = FALSE) +
  labs(title = "The same area is easier to compare when it is nearly square", caption = "The 32 technology companies. Each box has the same area in both drawings. Simulated data.") +
  theme_void(base_size = 11) +
  theme(plot.title = element_text(face = "bold", size = 11.5), strip.text = element_text(hjust = 0, margin = margin(6, 0, 4, 0)),
        plot.caption = element_text(colour = "#666666", size = 8, hjust = 0), panel.spacing = unit(5, "mm"), plot.margin = margin(6, 6, 6, 6))

## ---- r-guardar0 ----
ggsave("img/ch17-tiras-r.png", width = 7, height = 3, dpi = 200, bg = "white")

## ---- r-anidar ----
WIDTH <- 1416
HEIGHT <- 876

nest <- function(d, levels, box, strip) {
  # share out the first level and, inside each box, the next one
  group <- tapply(d$weight, factor(d[[levels[1]]], unique(d[[levels[1]]])), sum)
  group <- group[order(-group)]
  g <- squarify(as.vector(group), box[1], box[2], box[3], box[4])
  rows <- lapply(seq_along(group), function(i) {
    name <- names(group)[i]
    row <- data.frame(level = levels[1], name = name, weight = group[[i]],
                       x = g[i, 1], y = g[i, 2], width = g[i, 3], height = g[i, 4])
    if (length(levels) == 1) return(row)
    f <- min(strip[1], g[i, 4] / 3)  # strip for the name
    rbind(row, nest(d[d[[levels[1]]] == name, ], levels[-1], g[i, ] + c(0, f, 0, -f), strip[-1]))
  })
  do.call(rbind, rows)
}
boxes_map <- nest(market, c("sector", "industry", "code"), c(0, 0, WIDTH, HEIGHT), c(22, 14))
table(boxes_map$level)
print(head(boxes_map, 4), digits = 4, row.names = FALSE)

## ---- r-color ----
cap <- setNames(c(3, 40, 60, 150, 300), horizons)

paint <- function(r, cap) {
  strength <- 0.30 + 0.70 * pmin(abs(r) / cap, 1)
  pure <- ifelse(r > 0, "#00ff66", "#ff2626")
  pure[is.na(r)] <- "#000000"
  strength[is.na(r)] <- 0
  v <- floor(t(col2rgb(pure)) * strength + 11 * (1 - strength) + 0.5)
  ifelse(is.na(r), "#565d68", tolower(rgb(v, maxColorValue = 255)))  # no data
}
paint(c(-3, -0.5, 0.5, 3, NA), 3)

## ---- r-letra ----
letter <- function(label, w, h) {
  # letter height: whatever the tighter side of the box allows
  t <- pmin((w - 8) / (0.74 * nchar(label)), 0.40 * h, 40)
  ifelse(t >= 12, t, 0)
}
round(letter(c("TEC1", "MAT12", "ENE4"), c(300, 30, 60), c(250, 20, 40)), 1)

## ---- r-dibujar ----
sectors <- setNames(c("#78b9ff", "#b793ff", "#22c55e", "#8395ff", "#ff9cbc", "#e7e3ff", "#ff985f", "#f4c84d", "#d8df53", "#b7ece0", "#ff6767"),
                     boxes_map$name[boxes_map$level == "sector"])
ink <- function(c) ifelse(colSums(col2rgb(c) * c(0.299, 0.587, 0.114)) > 105, "#0b0b0b", "#f2f2f2")
decimals <- function(fmt, v) sprintf(fmt, v)

draw_map <- function(horizon, k = 1) {  # k shrinks letters and borders in the small maps
  m <- boxes_map[boxes_map$level == "code", ]
  e <- market[match(m$name, market$code), ]
  if (horizon == "weight") {
    m$c <- sectors[e$sector]
    m$v <- decimals("%.1f%%", e$weight)
  } else {
    m$c <- paint(e[[horizon]], cap[[horizon]])
    m$v <- ifelse(is.na(e[[horizon]]), "", decimals("%+.1f%%", e[[horizon]]))
  }
  m$t <- letter(m$name, m$width, m$height)
  m1 <- m[m$t > 0, ]
  m2 <- m1[m1$height > 2.3 * m1$t + 8 & 0.42 * nchar(m1$v) * m1$t < m1$width - 8, ]
  p <- ggplot(m) +
    geom_rect(aes(xmin = x, xmax = x + width, ymin = y, ymax = y + height, fill = c), colour = "#0b0b0b", linewidth = 0.25 * k) +
    geom_text(aes(x + 5, y + 5, label = name, size = 0.123 * k * t, colour = ink(c)), m1, hjust = 0, vjust = 1, fontface = "bold") +
    geom_text(aes(x + 5, y + 9 + 1.05 * t, label = v, size = 0.123 * k * pmax(0.62 * t, 11), colour = ink(c)), m2, hjust = 0, vjust = 1) +
    scale_fill_identity() + scale_colour_identity() + scale_size_identity() +
    scale_y_reverse() + coord_equal(xlim = c(0, WIDTH), ylim = c(HEIGHT, 0), expand = FALSE) +
    theme_void() +
    theme(plot.background = element_rect(fill = "#0b0b0b", colour = NA), plot.title = element_text(colour = "#f2f2f2", size = 9),
          plot.margin = margin(3, 3, 3, 3))
  if (k < 1) return(p)
  n <- boxes_map[boxes_map$level != "code" & boxes_map$width > 40, ]
  n$s <- n$level == "sector"
  n$label <- ifelse(n$s, sprintf("%s %.0f%%", n$name, n$weight), n$name)
  n$t <- ifelse(n$s, 14.5, 10)
  n <- n[nchar(n$label) <= floor(n$width / (0.56 * n$t)), ]
  p + geom_text(aes(x + 4, y + ifelse(s, 11, 7), label = label, size = 0.123 * t, fontface = ifelse(s, "bold", "plain"),
                    colour = ifelse(s, "#ffffff", "#aab2bc")), n, hjust = 0)
}

## ---- r-pasos ----
black <- theme(plot.background = element_rect(fill = "#0b0b0b", colour = NA))
layer <- function(which_level, title) {
  ggplot(boxes_map[boxes_map$level == which_level, ]) +
    geom_rect(aes(xmin = x, xmax = x + width, ymin = y, ymax = y + height), fill = "#3a4150", colour = "#0b0b0b", linewidth = 0.25) +
    scale_y_reverse() + coord_equal(expand = FALSE) + labs(title = title) + theme_void() + black +
    theme(plot.title = element_text(colour = "#f2f2f2", size = 9), plot.margin = margin(3, 3, 3, 3))
}
(layer("sector", "1. Eleven sectors") + layer("industry", "2. Inside, 43 industries")) /
  (layer("code", "3. Inside, 240 companies") + (draw_map("1 day", 0.45) + labs(title = "4. The return, as colour"))) +
  plot_annotation(theme = black)

## ---- r-guardar1 ----
ggsave("img/ch17-pasos-r.png", width = 7, height = 4.9, dpi = 200, bg = "#0b0b0b")

## ---- r-peso ----
labels <- theme(plot.title = element_text(colour = "#ffb000", face = "bold", size = 12.5, margin = margin(2, 0, 3, 0)),
                 plot.subtitle = element_text(colour = "#b8b8b8", size = 8.4, margin = margin(0, 0, 4, 0)),
                 plot.caption = element_text(colour = "#b8b8b8", size = 7.4, hjust = 0, margin = margin(4, 0, 0, 0)))
draw_map("weight") + labs(title = "Ten companies make up a third of this market", subtitle = "240 companies of an invented market. Area: weight in the index. Colour: sector", caption = "Simulated data. The percentage in each box and sector is a share of the whole index.") + labels

## ---- r-guardar2 ----
ggsave("img/ch17-peso-r.png", width = 7, height = 5.05, dpi = 200, bg = "#0b0b0b")

## ---- r-final ----
draw_map("1 day") + labs(title = "Most companies rose and the index fell", subtitle = "One-day return of 240 invented companies. Area: weight in the index. Green up, red down, dark barely moved", caption = "Simulated data. Colour reaches full strength at 3%.") + labels

## ---- r-guardar3 ----
ggsave("img/ch17-final-r.png", width = 7, height = 5.05, dpi = 200, bg = "#0b0b0b")

## ---- r-horizontes ----
up <- sapply(market[horizons[-1]], function(r) mean(r > 0, na.rm = TRUE))
panels <- lapply(horizons[-1], function(p) draw_map(p, 0.45) + labs(title = sprintf("%s: up %.0f%%", p, 100 * up[p])))
rbind(n = colSums(!is.na(market[horizons[-1]])), up = round(100 * up),
      median = round(sapply(market[horizons[-1]], median, na.rm = TRUE), 1))
wrap_plots(panels, ncol = 2) +
  plot_annotation(title = "Over ten years almost everything is green, and that is not good news", subtitle = "The same map over four horizons. Grey marks companies that did not exist yet", caption = "Simulated data. Colour reaches full strength at 40, 60, 150 and 300%, depending on the horizon.", theme = black + labels)

## ---- r-guardar4 ----
ggsave("img/ch17-horizontes-r.png", width = 7, height = 5.1, dpi = 200, bg = "#0b0b0b")
