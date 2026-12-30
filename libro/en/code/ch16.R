## ---- r-datos ----
library(ggplot2)
library(patchwork)

yields <- read.csv("data/yields.csv")
maturities <- c(1, 3, 6, 12, 24, 36, 48, 60, 120)
Y <- as.matrix(yields[, -1])
yields[c(170, 209, 240), ]

## ---- r-crudo ----
long <- data.frame(month = rep(1:240, 9), maturity = rep(maturities, each = 240), rate = c(Y))
ggplot(long, aes(month, rate, colour = factor(maturity))) +
  geom_line() +
  labs(title = "Nine lines for something that is not nine things", subtitle = "Interest rates of an invented country by maturity, %", caption = "Simulated data.", x = "month", y = NULL, colour = "Maturity\n(months)") +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), plot.title.position = "plot", plot.caption.position = "plot",
        plot.title = element_text(face = "bold"), plot.subtitle = element_text(colour = "#666666", size = 9),
        plot.caption = element_text(colour = "#666666", hjust = 0))

## ---- r-guardar0 ----
ggsave("img/ch16-crudo-r.png", width = 7, height = 3.8, dpi = 200, bg = "white")

## ---- r-eje ----
one_month <- data.frame(maturity = maturities, rate = Y[170, ])
clean <- theme_minimal(base_size = 10) +
  theme(panel.grid.minor = element_blank(), plot.title.position = "plot", plot.title = element_text(size = 10))
panel <- function(x, title) {
  ggplot(one_month, aes(x, rate, group = 1)) +
    geom_line(colour = "#257de0") + geom_point(colour = "#257de0", size = 2) +
    ylim(0, 4) + labs(title = title, x = "maturity in months", y = NULL) + clean
}
(panel(factor(maturities), "Maturity as a label") + panel(maturities, "Maturity as a number")) +
  plot_annotation(
    title = "The axis on the left squeezes together distant maturities", subtitle = "Rates in month 170, %", caption = "Simulated data.",
    theme = theme(plot.title = element_text(face = "bold"), plot.subtitle = element_text(colour = "#666666", size = 9),
                  plot.caption = element_text(colour = "#666666", hjust = 0)))

## ---- r-guardar1 ----
ggsave("img/ch16-eje-r.png", width = 7, height = 3.6, dpi = 200, bg = "white")

## ---- r-cargas ----
lambda <- 0.0609
loadings <- function(maturity) {
  x <- lambda * maturity
  s <- (1 - exp(-x)) / x
  cbind(level = 1, slope = s, curvature = s - exp(-x))
}
round(loadings(c(1, 30, 120)), 2)

## ---- r-piezas ----
m <- 1:120
pieces <- data.frame(maturity = rep(m, 3), weight = c(loadings(m)),
                     piece = rep(c("level", "slope", "curvature"), each = 120))
end <- subset(pieces, maturity == 120)
ggplot(pieces, aes(maturity, weight, colour = piece)) +
  geom_line(linewidth = 1) +
  geom_text(aes(label = piece), end, hjust = 0, nudge_x = 2, nudge_y = c(0, 0.05, -0.05), size = 3.5) +
  scale_colour_manual(values = c("level" = "#191919", "slope" = "#257de0", "curvature" = "#b84a10"), guide = "none") +
  scale_x_continuous(breaks = c(1, 12, 30, 60, 120)) +
  coord_cartesian(xlim = c(0, 140), ylim = c(0, 1.05)) +
  labs(title = "Three simple shapes that add up to almost any curve", subtitle = "Weight of each piece by maturity, Nelson and Siegel model", x = "maturity in months", y = NULL) +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), plot.title.position = "plot",
        plot.title = element_text(face = "bold"), plot.subtitle = element_text(colour = "#666666", size = 9))

## ---- r-guardar2 ----
ggsave("img/ch16-piezas-r.png", width = 7, height = 3.4, dpi = 200, bg = "white")

## ---- r-ajuste ----
X <- loadings(maturities)
betas <- t(solve(t(X) %*% X, t(X) %*% t(Y)))  # one regression per month, all at once
round(betas[c(170, 209, 240), ], 2)

error <- Y - betas %*% t(X)
round(c(mean = mean(abs(error)), max = max(abs(error))), 3)

## ---- r-forward ----
forward <- function(beta, m) {  # instantaneous forward rate
  x <- lambda * m
  beta[1] + beta[2] * exp(-x) + beta[3] * x * exp(-x)
}
spline <- splinefun(maturities, Y[240, ], method = "natural")

today <- rbind(
  data.frame(maturity = m, rate = spline(m), panel = "Yield curve", model = "Spline: goes through every point"),
  data.frame(maturity = m, rate = loadings(m) %*% betas[240, ], panel = "Yield curve", model = "Nelson-Siegel: three numbers"),
  data.frame(maturity = m, rate = spline(m) + m * spline(m, deriv = 1), panel = "Implied forward rates", model = "Spline: goes through every point"),
  data.frame(maturity = m, rate = forward(betas[240, ], m), panel = "Implied forward rates", model = "Nelson-Siegel: three numbers"))
today$panel <- factor(today$panel, unique(today$panel))
points <- data.frame(maturity = maturities, rate = Y[240, ], panel = today$panel[1])
aggregate(rate ~ model + panel, today, function(v) round(range(v), 2))

ggplot(today, aes(maturity, rate)) +
  geom_line(aes(colour = model), linewidth = 0.9) +
  geom_point(data = points, size = 1.8) +
  facet_wrap(~panel) +
  scale_colour_manual(values = c("Spline: goes through every point" = "#f47230", "Nelson-Siegel: three numbers" = "#257de0"), name = NULL) +
  scale_x_continuous(breaks = c(1, 24, 60, 120)) +
  labs(title = "Two almost identical curves that expect different futures", subtitle = "Rates in month 240, %", caption = "Simulated data.", x = "maturity in months", y = NULL) +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), legend.position = "top", legend.justification = "left",
        plot.title.position = "plot", plot.caption.position = "plot", strip.text = element_text(hjust = 0),
        plot.title = element_text(face = "bold"), plot.subtitle = element_text(colour = "#666666", size = 9),
        plot.caption = element_text(colour = "#666666", hjust = 0))

## ---- r-guardar3 ----
ggsave("img/ch16-forward-r.png", width = 7, height = 4, dpi = 200, bg = "white")

## ---- r-titulo ----
spread <- Y[, 9] - Y[, 1]  # 10-year rate minus 1-month rate
runs <- rle(spread < 0)
end <- cumsum(runs$lengths)
data.frame(start = end - runs$lengths + 1, end = end, months = runs$lengths)[runs$values, ]
c(which.min(spread), round(min(spread), 2), spread[240])

## ---- r-final ----
dark <- theme_minimal(base_size = 9.5) +
  theme(plot.background = element_rect(fill = "#0b0d11", colour = NA), panel.grid.minor = element_blank(),
        panel.grid.major = element_line(colour = "#22262e", linewidth = 0.3), axis.text = element_text(colour = "#b8b8b8"),
        axis.title = element_text(colour = "#b8b8b8", size = 8), plot.title = element_text(colour = "#f2f2f2", size = 9.5),
        plot.title.position = "plot")
three <- c(170, 209, 240)
colours <- c("#4fa8ff", "#f2f2f2", "#ffb000")
curves <- do.call(rbind, lapply(1:3, function(i) data.frame(
  maturity = m, rate = loadings(m) %*% betas[three[i], ], fwd = forward(betas[three[i], ], m), colour_id = colours[i])))
points <- data.frame(maturity = rep(maturities, each = 3), rate = c(Y[three, ]), colour_id = colours)
notes <- data.frame(maturity = c(47, 14, 121), rate = c(1.9, 8.6, 6.1), h = c(0, 0, 1),
                    label = c("month 170: steep", "month 209: inverted", "month 240: today"), colour_id = colours)
x_axis <- scale_x_continuous(breaks = c(1, 24, 60, 120))

top1 <- ggplot(curves, aes(maturity, rate, colour = colour_id)) +
  geom_line(linewidth = 0.9) + geom_point(data = points, size = 1.5) +
  geom_text(aes(label = label, hjust = h), notes, size = 2.9) +
  scale_colour_identity() + x_axis + ylim(0, 9.6) +
  labs(title = "Rate by maturity, %", x = "maturity in months", y = NULL) + dark
top2 <- ggplot(curves, aes(maturity, fwd, colour = colour_id)) +
  geom_line(linewidth = 0.9) + scale_colour_identity() + x_axis + ylim(0, 9.6) +
  labs(title = "Forward rate implied by each curve, %", x = "months ahead", y = NULL) + dark

heat <- data.frame(month = rep(1:240, 120), maturity = rep(m, each = 240), rate = c(betas %*% t(loadings(m))))
inverted <- data.frame(month = which(spread < 0))
bottom <- ggplot(heat, aes(month, maturity)) +
  geom_raster(aes(fill = rate)) +
  geom_tile(aes(y = -7), inverted, height = 8, width = 1.1, fill = "#f2f2f2") +
  annotate("segment", x = three, xend = three, y = -11, yend = 120, colour = colours, linetype = "dotted", linewidth = 0.5) +
  annotate("text", x = 23, y = -7, label = "inverted", hjust = 1, size = 2.6, colour = "#f2f2f2") +
  annotate("text", x = three, y = 126, label = three, size = 2.6, colour = colours) +
  scale_fill_gradientn(colours = c("#15171c", "#5c3700", "#a86500", "#ffb000", "#fff3cf"), name = "%") +
  scale_x_continuous(breaks = seq(0, 240, 60), expand = c(0.02, 0)) + scale_y_continuous(breaks = c(1, 24, 60, 120)) +
  labs(title = "All 240 months: rate by maturity (vertical, in months)", x = "month", y = NULL) + dark +
  theme(panel.grid.major = element_blank(), legend.key.width = unit(2.5, "mm"), legend.key.height = unit(6, "mm"),
        legend.text = element_text(colour = "#b8b8b8"), legend.title = element_text(colour = "#b8b8b8"))

((top1 + top2) / bottom) +
  plot_annotation(
    title = "The curve spent 37 months inverted, and now slopes up again", subtitle = "Interest rates of an invented country. Dots are observed; lines are the Nelson and Siegel model", caption = "Simulated data. Inverted: the 10-year rate is below the 1-month rate.",
    theme = theme(plot.background = element_rect(fill = "#0b0d11", colour = NA),
                  plot.title = element_text(colour = "#ffb000", face = "bold", size = 12.5),
                  plot.subtitle = element_text(colour = "#b8b8b8", size = 8.6),
                  plot.caption = element_text(colour = "#b8b8b8", size = 7.6, hjust = 0)))

## ---- r-guardar4 ----
ggsave("img/ch16-final-r.png", width = 7, height = 6.4, dpi = 200, bg = "#0b0d11")
