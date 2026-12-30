## ---- r-datos ----
library(ggplot2)

funds <- read.csv("data/fund_nodes.csv")
holdings <- read.csv("data/fund_edges.csv")
print(head(funds, 3), row.names = FALSE)
print(head(holdings, 3), row.names = FALSE)
c(funds = nrow(funds), holdings = nrow(holdings), table(funds$type))

## ---- r-numeros ----
links <- cbind(match(holdings$from, funds$fund), match(holdings$to, funds$fund))
degree <- tabulate(links, nrow(funds)) + 1
funds$received <- tabulate(links[, 2], nrow(funds))
same <- funds$manager[links[, 1]] == funds$manager[links[, 2]]
round(100 * mean(same))
print(head(funds[order(-funds$received), ], 3), row.names = FALSE)

## ---- r-fuerzas ----
forces <- function(p, steps) {
  for (s in seq_len(steps) - 1) {
    # everyone pushes everyone, harder if they have more links
    dx <- outer(p[, 1], p[, 1], "-")
    dy <- outer(p[, 2], p[, 2], "-")
    push <- 0.02 * outer(degree, degree) / (dx^2 + dy^2 + 0.001)
    f <- cbind(rowSums(dx * push), rowSums(dy * push))
    # linked funds pull each other
    v <- p[links[, 2], ] - p[links[, 1], ]
    length <- sqrt(rowSums(v^2)) + 1e-6
    pull <- 1.5 * log1p(length) * v / length
    f <- f + rowsum(rbind(pull, -pull), c(links))
    # a gentle gravity keeps them from drifting away
    f <- f - 0.05 * degree * p
    # each one moves a little, and less every time
    t <- sqrt(rowSums(f^2))
    p <- p + f / t * pmin(0.1 * t, 1.01 - s / steps)
  }
  p
}

## ---- r-inicio ----
n <- nrow(funds)
order <- order(order(funds$manager, funds$fund, method = "radix")) - 1
angle <- 2 * pi * order / n
start <- 5 * cbind(cos(angle), sin(angle))
position <- forces(start, 300)

## ---- r-colores ----
largest <- sprintf("G%02d", 1:40)
largest <- head(largest[order(-table(factor(funds$manager, largest)))], 8)
colours <- setNames(c("#257de0", "#f47230", "#2e9e5b", "#8e5bd0", "#d43d51", "#17a2b8", "#9c6b30", "#e377c2"), largest)
funds$colour <- unname(colours[funds$manager])
funds$colour[is.na(funds$colour)] <- "#aab2bc"
funds$colour[funds$type == "private"] <- "#191919"
largest

## ---- r-pasos ----
panels <- c("at the start", "30 steps", "300 steps")
mapas <- list(start, forces(start, 30), position)
d <- do.call(rbind, lapply(1:3, function(i) data.frame(x = mapas[[i]][, 1], y = mapas[[i]][, 2],
                                                       colour = funds$colour, m = factor(panels[i], panels))))
s <- do.call(rbind, lapply(1:3, function(i) data.frame(mapas[[i]][links[, 1], ], mapas[[i]][links[, 2], ],
                                                       m = factor(panels[i], panels))))
ggplot(d) +
  geom_segment(aes(X1, X2, xend = X1.1, yend = X2.1), s, colour = "#9aa3ad", linewidth = 0.06) +
  geom_point(aes(x, y, colour = colour), size = 0.35) +
  scale_colour_identity() +
  facet_wrap(vars(m), scales = "free") +
  labs(title = "Forces arrange the network without being told how", caption = "Simulated network: 659 funds and 1,500 invented holdings.") +
  theme_void(base_size = 11) +
  theme(aspect.ratio = 1, strip.text = element_text(hjust = 0, margin = margin(4, 0, 2, 0)),
        plot.title = element_text(face = "bold"), plot.caption = element_text(colour = "#666666", size = 8, hjust = 0),
        plot.margin = margin(6, 6, 6, 6))

## ---- r-guardar0 ----
ggsave("img/ch14-pasos-r.png", width = 7, height = 3.2, dpi = 200, bg = "white")

## ---- r-final ----
funds$x <- position[, 1]
funds$y <- position[, 2]
s <- data.frame(position[links[, 1], ], position[links[, 2], ], colour = funds$colour[links[, 1]])
centres <- aggregate(cbind(x, y) ~ manager, subset(funds, manager %in% largest), median)
funds$type <- factor(funds$type, c("mutual", "investment", "private"),
                      c("mutual fund", "investment fund", "private fund"))

ggplot(funds, aes(x, y)) +
  geom_curve(aes(X1, X2, xend = X1.1, yend = X2.1, colour = colour), s, curvature = 0.12, ncp = 4, alpha = 0.45,
             linewidth = 0.15, arrow = arrow(length = unit(0.9, "mm"), type = "closed")) +
  geom_point(aes(fill = colour, shape = type, size = received), colour = "white", stroke = 0.2) +
  geom_label(aes(label = manager, colour = colours[manager]), centres, fontface = "bold", size = 3.5,
             alpha = 0.9, label.size = 0.3) +
  scale_colour_identity() + scale_fill_identity() +
  scale_shape_manual(values = c(21, 22, 23), name = NULL) +
  scale_size_area(max_size = 5, limits = c(0, NA), guide = "none", trans = scales::transform_modulus(1, offset = 1)) +
  guides(shape = guide_legend(override.aes = list(size = 3, fill = c("#7b8794", "#7b8794", "#191919")))) +
  coord_equal() +
  labs(title = "Three in four investments between funds stay in the family", subtitle = "Each mark is a fund and each arrow runs from the investor to the fund that receives. Colour: the eight largest managers", caption = "A larger mark receives money from more funds. Position has no units. Simulated network of 659 invented funds.") +
  theme_void(base_size = 10) +
  theme(legend.position = c(0.12, 0.05), plot.margin = margin(10, 10, 8, 10),
        plot.title.position = "plot", plot.caption.position = "plot",
        plot.title = element_text(face = "bold", size = 12.6),
        plot.subtitle = element_text(colour = "#666666", size = 8.1, margin = margin(4, 0, 0, 0)),
        plot.caption = element_text(colour = "#666666", size = 7.4, hjust = 0))

## ---- r-guardar1 ----
ggsave("img/ch14-final-r.png", width = 7, height = 8, dpi = 200, bg = "white")

## ---- r-ola ----
portfolio <- matrix(0, n, n)
portfolio[links] <- holdings$percent / 100
focus <- match("G01-17", funds$fund)
step <- portfolio[, focus]
exposure <- step
for (i in 1:60) {
  step <- drop(portfolio %*% step)
  exposure <- exposure + step
}
exposure[focus] <- 0
sapply(c(0, 0.001, 0.01), function(u) sum(exposure > u))

## ---- r-impacto ----
panels <- c("who is linked", "how much is at stake")
d <- rbind(cbind(funds, k = exposure > 0, m = panels[1]),
           cbind(funds, k = exposure > 0.001, m = panels[2]))
ggplot(d[order(d$k), ], aes(x, y)) +
  geom_segment(aes(X1, X2, xend = X1.1, yend = X2.1), s, colour = "#c9cfd6", linewidth = 0.06) +
  geom_point(aes(colour = ifelse(k, "#f47230", "#cfd5db"), size = ifelse(k, 1.2, 0.5))) +
  geom_point(data = funds[focus, ], shape = 8, size = 3, stroke = 1.1) +
  scale_colour_identity() + scale_size_identity() +
  facet_wrap(vars(factor(m, panels))) +
  coord_equal() +
  labs(title = "Of 314 funds linked to G01-17, few have anything at stake", caption = "Left: any link, direct or through others. Right: more than 0.1% of the portfolio. Simulated network.") +
  theme_void(base_size = 11) +
  theme(strip.text = element_text(hjust = 0, margin = margin(4, 0, 2, 0)), plot.margin = margin(6, 6, 6, 6),
        plot.title = element_text(face = "bold"), plot.caption = element_text(colour = "#666666", size = 8, hjust = 0))

## ---- r-guardar2 ----
ggsave("img/ch14-ola-r.png", width = 7, height = 4.2, dpi = 200, bg = "white")
