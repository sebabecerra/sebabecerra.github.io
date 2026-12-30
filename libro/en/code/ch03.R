## ---- r-datos ----
library(ggplot2)
library(dplyr, warn.conflicts = FALSE)

survey <- read.csv("data/income_2025.csv")
str(survey)

averages <- survey |>
  group_by(sex) |>
  summarise(people = sum(weight),  # each row stands for several people
            average = weighted.mean(income, weight))
as.data.frame(averages)

## ---- r-primero ----
p1 <- ggplot(averages, aes(sex, average)) +
  geom_col(fill = "#257de0")
p1

## ---- r-guardar1 ----
ggsave("img/ch03-primero-r.png", p1, width = 6, height = 3.4, dpi = 200, bg = "white")

## ---- r-serie ----
clean <- theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
        axis.title = element_blank(), plot.title.position = "plot",
        plot.title = element_text(face = "bold"), plot.caption.position = "plot",
        plot.subtitle = element_text(colour = "#666666"),
        plot.caption = element_text(colour = "#666666", hjust = 0))

series <- data.frame(  # official averages from INE
  year = 2018:2025,
  women = c(499376, 506651, 551327, 586178, 633334, 704953, 756715, 832566),
  men = c(685008, 704274, 692289, 749046, 850412, 919574, 1001510, 1062864))
series$gap <- 100 * (series$women / series$men - 1)

p2 <- ggplot(series, aes(year, gap)) +
  geom_line(colour = "#f47230", linewidth = 1) +
  geom_point(colour = "#f47230", size = 2) +
  geom_text(aes(label = scales::label_number(accuracy = 0.1)(gap)), size = 3.3,
            vjust = ifelse(series$year <= 2019, 2, -1)) +
  scale_x_continuous(breaks = 2018:2025) +
  scale_y_continuous(limits = c(-32, 0)) +
  labs(title = "The gap has narrowed since 2018, though not every year", subtitle = "Women's average income relative to men's, difference in %", caption = "Source: INE, Supplementary Income Survey, 2018 to 2025.") + clean
p2

## ---- r-guardar2 ----
ggsave("img/ch03-serie-r.png", p2, width = 7, height = 3.6, dpi = 200, bg = "white")

## ---- r-orden ----
hourly <- survey |>
  filter(employee == 1, education != "Not classified") |>
  group_by(education, sex) |>
  summarise(value = sum(income * weight) / sum(hours_month * weight),
            .groups = "drop") |>
  tidyr::pivot_wider(names_from = sex, values_from = value) |>
  mutate(gap = 100 * (Woman / Man - 1),
         education = reorder(education, -gap))

p3 <- ggplot(hourly, aes(y = education)) +
  geom_segment(aes(x = Woman, xend = Man, yend = education),
               colour = "#d5d9de", linewidth = 2) +
  geom_point(aes(x = Woman), colour = "#f47230", size = 3.5) +
  geom_point(aes(x = Man), colour = "#257de0", size = 3.5) +
  geom_text(aes(x = Man, label = scales::label_number(accuracy = 0.1)(gap)), hjust = -0.35, size = 3.4) +
  annotate("text", x = 14200, y = 6.45, label = "Women", size = 3.4) +
  annotate("text", x = 18550, y = 6.45, label = "Men", size = 3.4) +
  scale_x_continuous(limits = c(0, 21000), labels = scales::label_number(prefix = "$", big.mark = ",")) +
  coord_cartesian(clip = "off") +
  labs(title = "The more education, the wider the hourly gap", subtitle = "Hourly income of employees, in Chilean pesos, and gap in %, 2025", caption = "Source: own calculations from the 2025 Supplementary Income Survey database (INE).") + clean
p3

## ---- r-guardar3 ----
ggsave("img/ch03-orden-r.png", p3, width = 7, height = 3.9, dpi = 200, bg = "white")

## ---- r-distribucion ----
quantile_w <- function(x, w, p) {  # percentile with survey weights
  ord <- order(x)
  x <- x[ord]
  cum <- cumsum(w[ord]) - w[ord] / 2
  approx(cum / sum(w), x, p, rule = 2)$y
}

brackets <- survey |>
  mutate(bracket = pmin(income %/% 200000, 15) * 0.2 + 0.1) |>
  count(sex, bracket, wt = weight) |>
  group_by(sex) |>
  mutate(share = 100 * n / sum(n))

marks <- survey |>
  group_by(sex) |>
  summarise(average = weighted.mean(income, weight) / 1e6,
            median_w = quantile_w(income, weight, 0.5) / 1e6)
as.data.frame(marks)

p4 <- ggplot(brackets, aes(bracket, share)) +
  geom_col(aes(fill = sex), width = 0.18) +
  geom_vline(data = marks, aes(xintercept = median_w)) +
  geom_vline(data = marks, aes(xintercept = average), linetype = "dashed") +
  geom_text(data = marks, aes(median_w, 27, label = "Median"),
            hjust = 1.1, size = 3.2) +
  geom_text(data = marks, aes(average, 27, label = "Mean"),
            hjust = -0.1, size = 3.2) +
  facet_wrap(~sex, ncol = 1) +
  scale_fill_manual(values = c(Woman = "#f47230", Man = "#257de0"), guide = "none") +
  scale_x_continuous(breaks = c(0, 0.5, 1, 1.5, 2, 2.5, 3.1),
                     labels = c("0", "0.5", "1", "1.5", "2", "2.5", "3 or more")) +
  labs(title = "The mean sits far from the person in the middle", subtitle = "% of employed people by bracket of net monthly income, in millions of pesos, 2025", caption = "Source: own calculations from the 2025 Supplementary Income Survey database (INE).") + clean +
  theme(strip.text = element_text(hjust = 0, face = "bold", size = 11))
p4

## ---- r-guardar4 ----
ggsave("img/ch03-distribucion-r.png", p4, width = 7, height = 4.8, dpi = 200, bg = "white")

## ---- r-partes ----
bands <- c("Up to 30 hours", "31 to 40", "41 to 45", "Over 45")
parts <- survey |>
  filter(!is.na(hours_week)) |>
  mutate(band = cut(hours_week, c(0, 30, 40, 45, 168), labels = bands)) |>
  count(sex, band, wt = weight) |>
  group_by(sex) |>
  mutate(share = 100 * n / sum(n))

p5 <- ggplot(parts, aes(share, sex, fill = band)) +
  geom_col(width = 0.6, colour = "white", linewidth = 0.8,
           position = position_stack(reverse = TRUE)) +
  geom_text(aes(label = round(share), colour = band),
            position = position_stack(vjust = 0.5, reverse = TRUE)) +
  scale_fill_manual(values = c("#f47230", "#d3e5fa", "#a8cbf4", "#7bb0ed"), name = NULL) +
  scale_colour_manual(values = rep("#191919", 4), guide = "none") +
  labs(title = "One in four women works 30 hours or less", subtitle = "% of employed people by usual weekly hours, 2025", caption = "Source: own calculations from the 2025 Supplementary Income Survey database (INE).") + clean +
  theme(panel.grid = element_blank(), axis.text.x = element_blank(),
        legend.position = "top", legend.justification = "left",
        axis.text.y = element_text(size = 11, colour = "#191919"))
p5

## ---- r-guardar5 ----
ggsave("img/ch03-partes-r.png", p5, width = 7, height = 3, dpi = 200, bg = "white")

## ---- r-final ----
p <- seq(0.05, 0.95, 0.05)
gap_at <- function(base) {
  m <- base[base$sex == "Woman", ]
  h <- base[base$sex == "Man", ]
  100 * (quantile_w(m$income, m$weight, p) / quantile_w(h$income, h$weight, p) - 1)
}
curve <- data.frame(percentile = 100 * p, everyone = gap_at(survey),
                    over_30 = gap_at(subset(survey, hours_week > 30)))
round(curve[c(2, 5, 10, 15, 19), ], 1)

p6 <- ggplot(curve, aes(percentile)) +
  geom_hline(yintercept = 0, colour = "#666666") +
  geom_hline(yintercept = -21.7, linetype = "dashed", colour = "#666666") +
  geom_line(aes(y = everyone), colour = "#7f8790", linewidth = 1) +
  geom_line(aes(y = over_30), colour = "#f47230", linewidth = 1.4) +
  annotate("text", x = 24, y = -43, label = "All employed people", hjust = 0, colour = "#555b62", size = 3.6) +
  annotate("text", x = 18, y = 3, label = "Those working more than 30 hours", hjust = 0,
           fontface = "bold", size = 3.6) +
  annotate("text", x = 58, y = -24.5, label = "Gap in the average: -21.7%", hjust = 0, colour = "#666666", size = 3.3) +
  scale_x_continuous(breaks = c(10, 25, 50, 75, 90), labels = c("10\n(low incomes)", "25", "50\n(median)", "75", "90\n(high incomes)")) +
  scale_y_continuous(limits = c(-55, 5), breaks = seq(-50, 0, 10)) +
  labs(title = "The average of -21.7% hides two gaps", subtitle = "Women's monthly income relative to men's at the same percentile, %, 2025", caption = "Each percentile is computed separately for women and men. It does not compare equal jobs.\nSource: own calculations from the 2025 Supplementary Income Survey database (INE).") + clean
p6

## ---- r-guardar6 ----
ggsave("img/ch03-final-r.png", p6, width = 7, height = 4.7, dpi = 200, bg = "white")
