## ---- r-datos ----
library(ggplot2)
library(patchwork)

all_years <- read.csv("data/co2_gdp.csv")
countries <- subset(all_years, year == 2022)
nrow(countries)
subset(countries, iso %in% c("CHL", "IND", "USA"))

## ---- r-primero ----
p1 <- ggplot(countries, aes(gdp_pc, co2_pc)) + geom_point() + geom_smooth(method = "lm")
p1

## ---- r-guardar1 ----
ggsave("img/ch08-primero-r.png", p1, width = 6, height = 3.6, dpi = 200, bg = "white")

## ---- r-modelo ----
model <- lm(log(co2_pc) ~ log(gdp_pc), countries)
round(c(coef(model)[2], confint(model)[2, ], R2 = summary(model)$r.squared), 2)

## ---- r-circulos ----
clean <- theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), plot.title.position = "plot",
        plot.title = element_text(face = "bold"), plot.caption.position = "plot",
        axis.title = element_text(colour = "#666666", size = 9.5),
        plot.subtitle = element_text(colour = "#666666"),
        plot.caption = element_text(colour = "#666666", hjust = 0))

circles <- subset(countries, iso %in% c("CHL", "BRA", "IND"))
circles <- circles[order(circles$population), ]
k <- circles$population / max(circles$population)
round(max(circles$population) / circles$population, 1)

d <- data.frame(name = c("Chile", "Brazil", "India"), x = c(0.15, 0.75, 2.1),
                radius = c(k, sqrt(k)), rule = rep(c("Radius follows the data (wrong)", "Area follows the data (right)"), each = 3))
t <- seq(0, 2 * pi, length.out = 100)
curve <- do.call(rbind, lapply(1:6, function(i) with(d[i, ], data.frame(
  name, rule, cx = x + radius * cos(t), cy = radius * (1 + sin(t))))))
p2 <- ggplot(curve, aes(cx, cy)) +
  geom_polygon(aes(group = name), fill = "#7bb0ed", colour = "#12519b", linewidth = 0.3) +
  geom_text(data = d, aes(x, -0.15, label = name), size = 3.4) +
  facet_wrap(~ factor(rule, unique(d$rule))) + coord_equal() +
  labs(title = "Radius or area: same population, two impressions", subtitle = "Population of Chile, Brazil and India in 2022", caption = "Sources: Global Carbon Project and Maddison Project, via Our World in Data.") + clean +
  theme(axis.text = element_blank(), axis.title = element_blank(), panel.grid = element_blank())
p2

## ---- r-guardar2 ----
ggsave("img/ch08-circulos-r.png", p2, width = 7, height = 3.8, dpi = 200, bg = "white")

## ---- r-bandas ----
curve <- data.frame(gdp_pc = exp(seq(log(650), log(135000), length.out = 100)))
m <- exp(predict(model, curve, interval = "confidence"))
n <- exp(predict(model, curve, interval = "prediction"))
curve[c("mean_", "lower", "upper", "country_lower", "country_upper")] <- cbind(m, n[, -1])
round(exp(predict(model, data.frame(gdp_pc = 22929), interval = "prediction")), 1)

tidy_up <- list(
  scale_x_log10(breaks = c(1000, 3000, 10000, 30000, 100000),
                labels = function(x) format(x, big.mark = ",", decimal.mark = ".", scientific = FALSE, trim = TRUE)),
  scale_y_log10(breaks = c(0.1, 0.3, 1, 3, 10, 30),
                labels = function(x) sub("[.]", ".", format(x, drop0trailing = TRUE, trim = TRUE))),
  labs(x = "GDP per capita, 2011 international dollars", y = "CO₂ per person, tonnes"), clean)
p3 <- ggplot(curve, aes(gdp_pc)) +
  geom_ribbon(aes(ymin = country_lower, ymax = country_upper), fill = "#e9f2fd") +
  geom_ribbon(aes(ymin = lower, ymax = upper), fill = "#7bb0ed") +
  geom_point(data = countries, aes(y = co2_pc), colour = "#666666", size = 0.9) +
  geom_line(aes(y = mean_), colour = "#12519b") +
  annotate("text", x = 800, y = c(3.6, 0.028), hjust = 0, size = 3.4, colour = c("#666666", "#12519b"),
           label = c("where one country falls", "where the line is")) +
  annotate("segment", x = 1000, xend = 1000, y = 0.035, yend = 0.15, colour = "#12519b", linewidth = 0.3) +
  labs(title = "Two bands for two questions", subtitle = "CO₂ per person and GDP per capita, 164 countries, 2022. 95% bands", caption = "Sources: Global Carbon Project and Maddison Project, via Our World in Data.") + tidy_up
p3

## ---- r-guardar3 ----
ggsave("img/ch08-bandas-r.png", p3, width = 7, height = 4.6, dpi = 200, bg = "white")

## ---- r-influye ----
influence <- cooks.distance(model)
countries$iso[order(-influence)][1:5]

## ---- r-sendas ----
paths <- data.frame(iso = c("USA", "GBR", "SWE", "CHL", "CHN", "IND"),
  name = c("United States", "United Kingdom", "Sweden", "Chile", "China", "India"),
  x = c(35000, 26200, 50000, 24500, 13500, 8000), y = c(20.3, 12.3, 3.0, 3.6, 9.8, 1.9),
  h = c(1, 0.5, 0, 0, 1, 0))
d <- merge(all_years, paths, by = "iso")
d <- d[order(d$year), ]
p4 <- ggplot(d, aes(gdp_pc, co2_pc, group = iso)) +
  geom_path(colour = "#257de0") + geom_point(size = 0.5, colour = "#257de0") +
  geom_point(data = subset(d, year == 2022), colour = "#f47230", size = 2.6) +
  geom_text(data = paths, aes(x, y, label = name, hjust = h), size = 3.5, fontface = "bold") +
  labs(title = "Growth has not always meant more emissions", subtitle = "From 1990 to 2022, each point is a year. The circle marks 2022", caption = "Sources: Global Carbon Project and Maddison Project, via Our World in Data.") + tidy_up
p4

## ---- r-guardar4 ----
ggsave("img/ch08-sendas-r.png", p4, width = 7, height = 4.4, dpi = 200, bg = "white")

## ---- r-final ----
labels_df <- data.frame(
  iso = c("CHL", "CHN", "IND", "USA", "FRA", "QAT", "ZAF", "CHE", "PRK", "NGA"),
  name = c("Chile", "China", "India", "United States", "France", "Qatar", "South Africa", "Switzerland",
             "North Korea", "Nigeria"),
  x = c(23500, 18900, 7350, 60000, 43000, 122000, 10800, 70000, 1540, 5100),
  y = c(3.2, 19, 4.3, 24, 3.5, 47, 9.4, 3.1, 3, 0.37),
  h = c(0.5, 0.5, 0.5, 0.5, 0.5, 0.8, 0.6, 0.5, 0.5, 0.5))
p5 <- ggplot(countries[order(-countries$population), ], aes(gdp_pc, co2_pc)) +
  geom_ribbon(data = curve, aes(gdp_pc, ymin = lower, ymax = upper), fill = "#e3e6ea", inherit.aes = FALSE) +
  geom_line(data = curve, aes(y = mean_), colour = "#666666", linewidth = 0.5) +
  geom_point(aes(size = population, fill = iso == "CHL"), shape = 21, colour = "white", alpha = 0.8) +
  geom_text(data = labels_df, aes(x, y, label = name, hjust = h), size = 3.3,
            fontface = ifelse(labels_df$iso == "CHL", "bold", "plain")) +
  scale_size_area(max_size = 19, guide = "none") +
  scale_fill_manual(values = c("#257de0", "#f47230"), guide = "none") +
  labs(title = "Richer countries emit more, with huge differences", subtitle = "CO₂ per person and GDP per capita in 2022. Circle area shows population", caption = "Log scales. Emissions within each territory, excluding land-use change.\nSources: Global Carbon Project and Maddison Project, via Our World in Data.") + tidy_up
p5

## ---- r-guardar5 ----
ggsave("img/ch08-final-r.png", p5, width = 7.2, height = 5.4, dpi = 200, bg = "white")
