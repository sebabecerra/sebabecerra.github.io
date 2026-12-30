## ---- r-datos ----
library(plotly)

straits <- read.csv("data/chokepoints.csv")
straits$change <- 100 * (straits$q2025h1 / straits$q2023 - 1)
straits$share <- 100 * straits$q2025h1 / 79.8
print(straits[c("strait", "q2023", "q2025h1", "change", "share")], digits = 2, row.names = FALSE)

## ---- r-primero ----
first <- plot_ly(straits, type = "scattergeo", mode = "markers",
                   lon = ~lon, lat = ~lat, size = ~q2025h1)

## ---- r-mapa ----
number <- function(x, fmt) sub("[.]", ".", sprintf(fmt, x))
straits$label <- with(straits, paste0(
  "<b>", strait, "</b><br>", number(q2025h1, "%.1f"), " million barrels a day<br>",
  number(share, "%.0f"), "% of the oil that travels by sea<br>", number(change, "%+.0f"), "% since 2023"))
straits$colour <- ifelse(straits$change < 0, "#f47230", "#257de0")
position <- c("bottom center", "middle right", "top center", "middle left",
              "top center", "bottom left", "top right", "bottom center")

map_fig <- plot_ly(straits, type = "scattergeo", mode = "markers+text",
                lon = ~lon, lat = ~lat, text = ~strait, textposition = position,
                hovertext = ~label, hoverinfo = "text",
                marker = list(size = ~q2025h1, sizemode = "area", sizeref = 0.022, opacity = 0.8,
                              color = ~colour, line = list(color = "white", width = 1))) |>
  layout(title = list(text = "<b>Oil left the Red Sea<br>and went around Africa</b>", x = 0.02, xanchor = "left"),
         geo = list(projection = list(type = "natural earth"),
                    lonaxis = list(range = c(-95, 125)), lataxis = list(range = c(-48, 68)),
                    showland = TRUE, landcolor = "#e9ecef", showcountries = FALSE,
                    showcoastlines = FALSE, showframe = FALSE),
         dragmode = FALSE, margin = list(l = 0, r = 0, b = 0, t = 70))

## ---- r-precio ----
brent <- read.csv("data/brent_price.csv")
brent$date <- as.Date(brent$date)
price <- plot_ly(brent, x = ~date, y = ~price, type = "scatter", mode = "lines",
                  line = list(color = "#257de0", width = 2),
                  hovertemplate = "%{x|%d %b %Y}<br><b>%{y:.1f}</b> dollars per barrel<extra></extra>") |>
  layout(title = list(text = "<b>Brent oil, dollars per barrel</b>", x = 0.02, xanchor = "left"), separators = ".,",
         hovermode = "x", yaxis = list(title = "", rangemode = "tozero", fixedrange = TRUE),
         xaxis = list(title = "", fixedrange = TRUE, tickformat = "%d %b %y", nticks = 5, rangeselector = list(buttons = list(
           list(count = 3, step = "month", stepmode = "backward", label = "3 months"),
           list(count = 1, step = "year", stepmode = "backward", label = "1 year"),
           list(step = "all", label = "All")))))

## ---- r-publicar ----
htmlwidgets::saveWidget(map_fig, "map.html", selfcontained = TRUE)
paste(round(file.size("map.html") / 1e6, 1), "MB")

## ---- r-fija ----
library(ggplot2)
straits$strait <- reorder(straits$strait, straits$q2025h1)
p <- ggplot(straits, aes(y = strait)) +
  geom_segment(aes(x = q2023, xend = q2025h1, yend = strait, colour = colour), linewidth = 1.6) +
  geom_point(aes(x = q2023), colour = "#9aa3ad", size = 3) +
  geom_point(aes(x = q2025h1, colour = colour), size = 3.6) +
  geom_text(aes(x = pmax(q2023, q2025h1) + 0.6, label = paste0(number(change, "%+.0f"), "%")),
            hjust = 0, size = 3.5) +
  scale_colour_identity() +
  scale_x_continuous(limits = c(0, 27)) +
  labs(title = "Oil left the Red Sea and went around Africa", subtitle = "Million barrels a day through each strait, 2023 (grey) and first half of 2025", caption = "The same barrel can cross several straits. Source: EIA, March 2026.") +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.y = element_blank(),
        axis.title = element_blank(), plot.title.position = "plot", plot.caption.position = "plot",
        plot.title = element_text(face = "bold"), axis.text.y = element_text(colour = "#191919"),
        plot.subtitle = element_text(colour = "#666666", size = 9.5),
        plot.caption = element_text(colour = "#666666", hjust = 0))
p

## ---- r-guardar1 ----
ggsave("img/ch09-fija-r.png", p, width = 7, height = 4, dpi = 200, bg = "white")
