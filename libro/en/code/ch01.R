## ---- r-datos ----
library(ggplot2)

league <- read.csv("data/league_2026.csv", encoding = "UTF-8")
head(league, 4)

## ---- r-primero ----
p1 <- ggplot(league, aes(team, points)) +
  geom_col()
p1

## ---- r-guardar1 ----
ggsave("img/ch01-primero-r.png", p1, width = 7, height = 3.8, dpi = 200, bg = "white")

## ---- r-neutro ----
# Keep the order of the table, first place on top
league$team <- factor(league$team, levels = rev(league$team))

p2 <- ggplot(league, aes(points, team)) +
  geom_col(fill = "#8fa3b8", width = 0.72) +
  geom_text(aes(label = points), hjust = -0.35, size = 3.3, colour = "#191919") +
  scale_x_continuous(limits = c(0, 70), expand = c(0, 0)) +
  labs(title = "Points by team, Liga de Primera 2026", x = NULL, y = NULL, caption = "Source: Chile's Liga de Primera 2026, final table. Points in 30 matches.") +
  theme_minimal(base_size = 12) +
  theme(panel.grid = element_blank(), axis.text.x = element_blank(),
        plot.title.position = "plot", plot.caption.position = "plot",
        plot.caption = element_text(hjust = 0, colour = "#666666", size = 8.5))
p2

## ---- r-guardar2 ----
ggsave("img/ch01-neutro-r.png", p2, width = 7, height = 4.8, dpi = 200, bg = "white")

## ---- r-funcion ----
highlight <- function(teams, colours, title, subtitle) {
  league$color <- "#d5d9de"
  league$color[match(teams, league$team)] <- colours
  p2 +
    geom_col(aes(fill = color), data = league, width = 0.72) +
    scale_fill_identity() +
    labs(title = title, subtitle = subtitle) +
    theme(plot.title = element_text(face = "bold"),
          plot.subtitle = element_text(colour = "#666666"))
}

## ---- r-lideres ----
p3 <- highlight(
  c("Colo Colo", "Universidad de Chile", "Universidad Católica"),
  "#257de0",
  "Three teams played a different championship",
  "Third place finished 11 points above fourth, the same gap as between 4th and 15th"
)
p3

## ---- r-guardar3 ----
ggsave("img/ch01-lideres-r.png", p3, width = 7, height = 5, dpi = 200, bg = "white")

## ---- r-final ----
p4 <- highlight(
  c("Cobresal", "Unión La Calera"),
  c("#257de0", "#f47230"),
  "Unión La Calera went down on the same points as Cobresal",
  "Both finished on 33. Goal difference separated them"
) +
  annotate("text", x = 38, y = "Cobresal", hjust = 0, size = 3.4,
           label = "safe, goal difference −11") +
  annotate("text", x = 38, y = "Unión La Calera", hjust = 0, size = 3.4,
           fontface = "bold", label = "relegated, goal difference −16")
p4

## ---- r-guardar4 ----
ggsave("img/ch01-final-r.png", p4, width = 7, height = 5, dpi = 200, bg = "white")

## ---- r-eje ----
library(patchwork)
extremes <- subset(league, team %in% c("Colo Colo", "Universidad de Concepción"))
bars <- function(start, title) {
  ggplot(extremes, aes(y = team)) +
    geom_segment(aes(x = start, xend = points, yend = team), colour = "#257de0", linewidth = 14) +
    geom_text(aes(x = points, label = points), hjust = -0.4, size = 3.6) +
    scale_x_continuous(limits = c(start, start + (65 - start) * 1.2),
                       breaks = c(start, 65), expand = c(0, 0)) +
    labs(title = title, x = NULL, y = NULL) +
    theme_minimal(base_size = 12) +
    theme(panel.grid = element_blank(), plot.title = element_text(size = 11, face = "bold"),
          axis.line.x = element_line(colour = "#666666"))
}
p5 <- bars(0, "The axis starts at 0") + bars(25, "The axis starts at 25")
p5

## ---- r-guardar5 ----
ggsave("img/ch01-eje-r.png", p5, width = 7.6, height = 2.2, dpi = 200, bg = "white")
