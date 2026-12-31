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

## ---- r-svensson ----
loadings4 <- function(maturity, lambda2 = 0.2) {  # the three from before plus a hump closer to the start
  z <- lambda2 * maturity
  cbind(loadings(maturity), hump = (1 - exp(-z)) / z - exp(-z))
}
X4 <- loadings4(maturities)
betas4 <- t(solve(t(X4) %*% X4, t(X4) %*% t(Y)))
round(betas4[c(170, 209, 240), ], 2)
round(mean(abs(Y - betas4 %*% t(X4))), 3)

## ---- r-prueba ----
hidden_error <- function(D) mean(sapply(2:8, function(j) {  # hides one maturity, fits the other eight and measures the miss
  b <- solve(t(D[-j, ]) %*% D[-j, ], t(D[-j, ]) %*% t(Y[, -j]))
  mean(abs(Y[, j] - D[j, ] %*% b))
}))
e_spline <- mean(sapply(2:8, function(j) mean(abs(Y[, j] - apply(Y[, -j], 1, function(y)
  splinefun(maturities[-j], y, method = "natural")(maturities[j]))))))
test <- data.frame(model = c("Spline", "Svensson", "Nelson-Siegel"),
                     seen = c(0, mean(abs(Y - betas4 %*% t(X4))), mean(abs(error))),
                     hidden = c(e_spline, hidden_error(X4), hidden_error(X)))
data.frame(model = test$model, round(test[, -1], 3))

long <- data.frame(model = test$model, x = rep(0:1, each = 3), e = c(test$seen, test$hidden))
end <- transform(subset(long, x == 1), y = e + c(0, 0.004, -0.004), label = sprintf("%s %.3f", model, e))
ggplot(long, aes(x, e, colour = model)) +
  geom_line(linewidth = 0.9) + geom_point(size = 2.8) +
  geom_text(aes(y = y, label = label), end, hjust = 0, nudge_x = 0.04, size = 3.5) +
  scale_colour_manual(values = c("Spline" = "#f47230", "Svensson" = "#7a4fc4", "Nelson-Siegel" = "#257de0"), guide = "none") +
  scale_x_continuous(breaks = 0:1, labels = c("on the points it saw", "on the point we hid"), limits = c(-0.25, 1.6)) +
  scale_y_continuous(breaks = c(0, 0.05, 0.1), labels = c("0", "0.05", "0.10"), limits = c(-0.004, 0.12)) +
  labs(title = "The one that never misses is the worst at guessing", subtitle = "Typical error of each method over 240 months, percentage points", caption = "Simulated data.", x = NULL, y = NULL) +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(), plot.title.position = "plot", plot.caption.position = "plot",
        plot.title = element_text(face = "bold"), plot.subtitle = element_text(colour = "#666666", size = 9),
        plot.caption = element_text(colour = "#666666", hjust = 0))

## ---- r-guardar5 ----
ggsave("img/ch16-prueba-r.png", width = 7, height = 3.7, dpi = 200, bg = "white")

## ---- r-memoria ----
before <- betas[-240, ]
after <- betas[-1, ]
phi <- sapply(1:3, function(j) cov(before[, j], after[, j]) / var(before[, j]))
const <- colMeans(after) - phi * colMeans(before)
Q <- diag(colMeans((after - rep(const, each = 239) - before * rep(phi, each = 239))^2))  # how much each weight moves from one month to the next
R <- diag(apply(error, 2, var))  # how much noise each maturity carries
round(phi, 3); round(sqrt(diag(Q)), 2); round(sqrt(diag(R)), 2)

## ---- r-kalman ----
kalman <- function(Y, H, const, phi, Q, R) {
  F <- diag(phi)
  n <- nrow(Y)
  b <- betas[1, ]
  P <- diag(apply(betas, 2, var))
  bp <- bf <- matrix(0, n, 3)
  Pp <- Pf <- array(0, c(3, 3, n))
  for (t in 1:n) {
    bp[t, ] <- const + F %*% b                                     # 1. what it expected
    Pp[, , t] <- F %*% P %*% F + Q
    surprise <- Y[t, ] - H %*% bp[t, ]                               # 2. how far off it was
    K <- Pp[, , t] %*% t(H) %*% solve(H %*% Pp[, , t] %*% t(H) + R)  # 3. how much to believe the new data
    b <- bf[t, ] <- bp[t, ] + K %*% surprise                          # 4. correct
    P <- Pf[, , t] <- (diag(3) - K %*% H) %*% Pp[, , t]
  }
  smooth <- bf
  for (t in (n - 1):1)                                               # 5. go back over the past
    smooth[t, ] <- bf[t, ] + Pf[, , t] %*% F %*% solve(Pp[, , t + 1]) %*% (smooth[t + 1, ] - bp[t + 1, ])
  list(state = smooth, doubt = P)
}
k <- kalman(Y, X, const, phi, Q, R)
state <- k$state
round(state[c(170, 209, 240), ], 2)
round(rbind(colMeans(abs(diff(betas))), colMeans(abs(diff(state)))), 2)

## ---- r-factores ----
factors <- data.frame(month = rep(1:240, 3), weight = c(betas), smooth = c(state),
                       piece = factor(rep(c("level", "slope", "curvature"), each = 240), c("level", "slope", "curvature")))
ggplot(factors, aes(month)) +
  geom_point(aes(y = weight), colour = "#9aa7b5", size = 0.9) +
  geom_line(aes(y = smooth), colour = "#d9730d", linewidth = 0.8) +
  facet_wrap(~piece, ncol = 1, scales = "free_y") +
  labs(title = "Kalman separates movement from noise, above all in the curvature", subtitle = "Weight of each piece by month. Dots: one regression per month. Line: Kalman filter", caption = "Simulated data.", x = "month", y = NULL) +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), strip.text = element_text(hjust = 0), plot.title.position = "plot", plot.caption.position = "plot",
        plot.title = element_text(face = "bold"), plot.subtitle = element_text(colour = "#666666", size = 9),
        plot.caption = element_text(colour = "#666666", hjust = 0))

## ---- r-guardar6 ----
ggsave("img/ch16-factores-r.png", width = 7, height = 6, dpi = 200, bg = "white")

## ---- r-proyeccion ----
H <- loadings(m)
b <- state[240, ]
P <- k$doubt
future <- matrix(b, 13, 3, byrow = TRUE)
width <- matrix(0, 13, 120)
for (h in 1:12) {
  b <- future[h + 1, ] <- const + phi * b
  P <- diag(phi) %*% P %*% diag(phi) + Q
  width[h + 1, ] <- 1.645 * sqrt(rowSums((H %*% P) * H))  # nine times out of ten
}
centre <- future %*% t(H)
round(cbind(today = centre[1, ], centre = centre[13, ], floor = (centre - width)[13, ], ceiling = (centre + width)[13, ])[c(1, 120), ], 2)

## ---- r-abanico ----
which_ones <- c("1-month rate, %", "10-year rate, %")
past <- data.frame(month = 169:240, rate = c(Y[169:240, c(1, 9)]), maturity = factor(rep(which_ones, each = 72), which_ones))
fan <- data.frame(month = 240:252, rate = c(centre[, c(1, 120)]), width = c(width[, c(1, 120)]),
                      maturity = factor(rep(which_ones, each = 13), which_ones))
ggplot(fan, aes(month, rate)) +
  geom_line(data = past, colour = "#191919", linewidth = 0.6) +
  geom_ribbon(aes(ymin = rate - width, ymax = rate + width), fill = "#f47230", alpha = 0.25) +
  geom_line(colour = "#c4500f", linetype = "22", linewidth = 0.8) +
  facet_wrap(~maturity) +
  scale_x_continuous(breaks = c(180, 204, 228, 252)) +
  coord_cartesian(ylim = c(0, 10)) +
  labs(title = "In a year the one-month rate could be anywhere from 2.6 to 5.9%", subtitle = "Dashed line: projection. Band: nine times out of ten", caption = "Simulated data.", x = "month", y = NULL) +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), strip.text = element_text(hjust = 0), plot.title.position = "plot", plot.caption.position = "plot",
        plot.title = element_text(face = "bold"), plot.subtitle = element_text(colour = "#666666", size = 9),
        plot.caption = element_text(colour = "#666666", hjust = 0))

## ---- r-guardar8 ----
ggsave("img/ch16-abanico-r.png", width = 7, height = 3.7, dpi = 200, bg = "white")

## ---- r-terminal ----
black <- theme_minimal(base_size = 9.5) +
  theme(plot.background = element_rect(fill = "#07090d", colour = NA), panel.background = element_rect(fill = "#0d1520", colour = NA),
        panel.grid.minor = element_blank(), panel.grid.major = element_line(colour = "#1d3340", linewidth = 0.35),
        axis.text = element_text(colour = "#c8d0d8"), axis.title = element_text(colour = "#c8d0d8", size = 8),
        plot.title = element_text(colour = "#f2f2f2", size = 9.5, face = "bold"), legend.text = element_text(colour = "#f2f2f2", size = 7),
        legend.title = element_blank(), legend.key.size = unit(3.6, "mm"), legend.background = element_blank())
line_of <- function(b, label) data.frame(maturity = m, rate = c(H %*% b), fwd = forward(b, m), label = label)
dates <- rbind(line_of(state[240, ], "month 240 (today)"), line_of(state[228, ], "month 228 (a year ago)"))
obs <- data.frame(maturity = maturities, rate = c(Y[240, ], Y[228, ]), label = rep(c("month 240 (today)", "month 228 (a year ago)"), each = 9))
plans <- do.call(rbind, lapply(c(1, 3, 6, 12), function(h) line_of(future[h + 1, ], paste0("+", h, "M"))))
plans <- rbind(line_of(state[240, ], "today"), plans)
order_of <- c("today", "+1M", "+3M", "+6M", "+12M")
plans$label <- factor(plans$label, order_of)
col4 <- setNames(c("#35c2ff", "#ffb000", "#ff6b6b", "#c792ea", "#7ae582"), order_of)
type4 <- setNames(c("solid", rep("22", 4)), order_of)
col2 <- setNames(c("#ffb000", "#ff6b6b"), c("month 240 (today)", "month 228 (a year ago)"))

panel <- function(d, v, title, x_title, colour_id, y_range) {
  ggplot(d, aes(maturity, .data[[v]], colour = label)) +
    scale_colour_manual(values = colour_id, breaks = names(colour_id)) + scale_x_continuous(breaks = c(1, 24, 60, 120)) +
    coord_cartesian(ylim = y_range) + labs(title = title, x = x_title, y = NULL) + black
}
a <- panel(dates, "rate", "Filtered curves: today and a year ago, %", "maturity in months", col2, c(4, 6.4)) + geom_line(linewidth = 0.9) +
  geom_line(data = obs, linetype = "dotted") + geom_point(data = obs, size = 1.3) + theme(legend.position = c(0.28, 0.92))
b <- panel(dates, "fwd", "Forward curves, %", "months ahead", col2, c(4, 6.4)) + geom_line(linewidth = 0.9) +
  theme(legend.position = c(0.28, 0.92))
c <- panel(plans, "rate", "Projected curves, %", "maturity in months", col4, c(4, 6.4)) +
  geom_line(aes(linetype = label), linewidth = 0.75) +
  annotate("point", x = maturities, y = Y[240, ], colour = "#ffd166", size = 1.5) +
  scale_linetype_manual(values = type4, breaks = order_of) + guides(colour = guide_legend(ncol = 3)) + theme(legend.position = c(0.66, 0.1))
d <- panel(plans, "fwd", "Projected forward curves, %", "months ahead", col4, c(4, 6.4)) + geom_line(aes(linetype = label), linewidth = 0.75) +
  scale_linetype_manual(values = type4, breaks = order_of) + guides(colour = guide_legend(ncol = 3)) + theme(legend.position = c(0.66, 0.1))
((a + b) / (c + d)) +
  plot_annotation(
    title = "In a year, short rates fell and long rates rose", subtitle = "Lines: model. Dots: observed rates. Dashed lines: projection at 1, 3, 6 and 12 months", caption = "Simulated data. Nelson and Siegel model with a Kalman filter; AR(1) projection of each piece.",
    theme = theme(plot.background = element_rect(fill = "#07090d", colour = NA),
                  plot.title = element_text(colour = "#ffb000", face = "bold", size = 12.5),
                  plot.subtitle = element_text(colour = "#b8b8b8", size = 8.6),
                  plot.caption = element_text(colour = "#b8b8b8", size = 7.6, hjust = 0)))

## ---- r-guardar7 ----
ggsave("img/ch16-terminal-r.png", width = 7.6, height = 6.6, dpi = 200, bg = "#07090d")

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
