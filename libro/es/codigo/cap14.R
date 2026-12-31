## ---- r-datos ----
library(ggplot2)

fondos <- read.csv("datos/red_fondos.csv")
inversiones <- read.csv("datos/red_inversiones.csv")
print(head(fondos, 3), row.names = FALSE)
print(head(inversiones, 3), row.names = FALSE)
c(fondos = nrow(fondos), inversiones = nrow(inversiones), table(fondos$tipo))

## ---- r-numeros ----
arcos <- cbind(match(inversiones$desde, fondos$fondo), match(inversiones$hacia, fondos$fondo))
grado <- tabulate(arcos, nrow(fondos)) + 1
fondos$recibe <- tabulate(arcos[, 2], nrow(fondos))
misma <- fondos$administradora[arcos[, 1]] == fondos$administradora[arcos[, 2]]
round(100 * mean(misma))
print(head(fondos[order(-fondos$recibe), ], 3), row.names = FALSE)

## ---- r-fuerzas ----
fuerzas <- function(p, pasos) {
  for (s in seq_len(pasos) - 1) {
    # todos se empujan, y más fuerte los que tienen más conexiones
    dx <- outer(p[, 1], p[, 1], "-")
    dy <- outer(p[, 2], p[, 2], "-")
    empuja <- 0.02 * outer(grado, grado) / (dx^2 + dy^2 + 0.001)
    f <- cbind(rowSums(dx * empuja), rowSums(dy * empuja))
    # los conectados se atraen
    v <- p[arcos[, 2], ] - p[arcos[, 1], ]
    largo <- sqrt(rowSums(v^2)) + 1e-6
    tira <- 1.5 * log1p(largo) * v / largo
    f <- f + rowsum(rbind(tira, -tira), c(arcos))
    # una gravedad suave impide que se vayan lejos
    f <- f - 0.05 * grado * p
    # cada uno avanza un poco, y cada vez menos
    t <- sqrt(rowSums(f^2))
    p <- p + f / t * pmin(0.1 * t, 1.01 - s / pasos)
  }
  p
}

## ---- r-inicio ----
n <- nrow(fondos)
orden <- order(order(fondos$administradora, fondos$fondo, method = "radix")) - 1
angulo <- 2 * pi * orden / n
inicio <- 5 * cbind(cos(angulo), sin(angulo))
posicion <- fuerzas(inicio, 300)

## ---- r-colores ----
mayores <- sprintf("G%02d", 1:40)
mayores <- head(mayores[order(-table(factor(fondos$administradora, mayores)))], 8)
colores <- setNames(c("#257de0", "#f47230", "#2e9e5b", "#8e5bd0", "#d43d51", "#17a2b8", "#9c6b30", "#e377c2"), mayores)
fondos$color <- unname(colores[fondos$administradora])
fondos$color[is.na(fondos$color)] <- "#aab2bc"
fondos$color[fondos$tipo == "privado"] <- "#191919"
mayores

## ---- r-pasos ----
paneles <- c("al empezar", "30 pasos", "300 pasos")
mapas <- list(inicio, fuerzas(inicio, 30), posicion)
d <- do.call(rbind, lapply(1:3, function(i) data.frame(x = mapas[[i]][, 1], y = mapas[[i]][, 2],
                                                       color = fondos$color, m = factor(paneles[i], paneles))))
s <- do.call(rbind, lapply(1:3, function(i) data.frame(mapas[[i]][arcos[, 1], ], mapas[[i]][arcos[, 2], ],
                                                       m = factor(paneles[i], paneles))))
ggplot(d) +
  geom_segment(aes(X1, X2, xend = X1.1, yend = X2.1), s, colour = "#9aa3ad", linewidth = 0.06) +
  geom_point(aes(x, y, colour = color), size = 0.35) +
  scale_colour_identity() +
  facet_wrap(vars(m), scales = "free") +
  labs(title = "Las fuerzas ordenan la red sin que nadie les diga cómo", caption = "Red simulada: 659 fondos y 1.500 inversiones inventadas.") +
  theme_void(base_size = 11) +
  theme(aspect.ratio = 1, strip.text = element_text(hjust = 0, margin = margin(4, 0, 2, 0)),
        plot.title = element_text(face = "bold"), plot.caption = element_text(colour = "#666666", size = 8, hjust = 0),
        plot.margin = margin(6, 6, 6, 6))

## ---- r-guardar0 ----
ggsave("img/cap14-pasos-r.png", width = 7, height = 3.2, dpi = 200, bg = "white")

## ---- r-cuarenta ----
ancla <- rgb(rbind(c(228, 26, 28), c(55, 126, 184), c(77, 175, 74), c(152, 78, 163), c(255, 127, 0), c(255, 255, 51),
                   c(166, 86, 40), c(247, 129, 191), c(153, 153, 153)), maxColorValue = 255)  # nueve colores conocidos; los demás son mezclas
cuarenta <- colorRampPalette(ancla)(40)
casa <- setNames(cuarenta, sprintf("G%02d", 1:40))
color_casa <- unname(casa[fondos$administradora])
color_casa[is.na(color_casa)] <- "#000000"
grosor <- 0.2 + 8 * inversiones$porcentaje / 100
cuarenta[1:3]
round(grosor[1:3], 2)

## ---- r-total ----
d <- data.frame(x = posicion[, 1], y = posicion[, 2], fondo = fondos$fondo, tipo = fondos$tipo, color = color_casa)
s <- data.frame(posicion[arcos[, 1], ], posicion[arcos[, 2], ], color = color_casa[arcos[, 1]], w = grosor)
ggplot(d, aes(x, y)) +
  geom_curve(aes(X1, X2, xend = X1.1, yend = X2.1, colour = color, linewidth = w * 0.35), s, curvature = 0.2, ncp = 5, alpha = 0.85,
             arrow = arrow(length = unit(0.9, "mm"), type = "closed")) +
  geom_point(aes(fill = color, shape = tipo, size = ifelse(tipo == "privado", 2, 2.6)), colour = "#333333", stroke = 0.15) +
  geom_text(aes(y = y - 0.24, label = fondo), size = 0.85, vjust = 1) +
  scale_colour_identity() + scale_fill_identity() + scale_size_identity() + scale_linewidth_identity() +
  scale_shape_manual(values = c(mutuo = 21, inversion = 22, privado = 23), guide = "none") +
  coord_equal() +
  labs(title = "Interconexión de fondos: TOTAL", subtitle = "659 fondos y 1.500 inversiones, un color por administradora, grosor según el porcentaje. Red simulada") +
  theme_void(base_size = 10) +
  theme(plot.background = element_rect(fill = "#eeeeff", colour = NA), plot.margin = margin(8, 4, 2, 4),
        plot.title = element_text(face = "bold", hjust = 0.5, size = 12), plot.subtitle = element_text(hjust = 0.5, size = 8))

## ---- r-guardar4 ----
ggsave("img/cap14-total-r.png", width = 7, height = 7.4, dpi = 300, bg = "#eeeeff")

## ---- r-final ----
fondos$x <- posicion[, 1]
fondos$y <- posicion[, 2]
s <- data.frame(posicion[arcos[, 1], ], posicion[arcos[, 2], ], color = fondos$color[arcos[, 1]])
centros <- aggregate(cbind(x, y) ~ administradora, subset(fondos, administradora %in% mayores), median)
fondos$tipo <- factor(fondos$tipo, c("mutuo", "inversion", "privado"),
                      c("fondo mutuo", "fondo de inversión", "fondo privado"))

ggplot(fondos, aes(x, y)) +
  geom_curve(aes(X1, X2, xend = X1.1, yend = X2.1, colour = color), s, curvature = 0.12, ncp = 4, alpha = 0.45,
             linewidth = 0.15, arrow = arrow(length = unit(0.9, "mm"), type = "closed")) +
  geom_point(aes(fill = color, shape = tipo, size = recibe), colour = "white", stroke = 0.2) +
  geom_label(aes(label = administradora, colour = colores[administradora]), centros, fontface = "bold", size = 3.5,
             alpha = 0.9, label.size = 0.3) +
  scale_colour_identity() + scale_fill_identity() +
  scale_shape_manual(values = c(21, 22, 23), name = NULL) +
  scale_size_area(max_size = 5, limits = c(0, NA), guide = "none", trans = scales::transform_modulus(1, offset = 1)) +
  guides(shape = guide_legend(override.aes = list(size = 3, fill = c("#7b8794", "#7b8794", "#191919")))) +
  coord_equal() +
  labs(title = "Tres de cada cuatro inversiones entre fondos quedan en casa", subtitle = "Cada figura es un fondo y cada flecha va del que invierte al que recibe. Color: las ocho administradoras mayores", caption = "Un fondo más grande recibe inversión de más fondos. La posición no tiene unidades. Red simulada, con 659 fondos inventados.") +
  theme_void(base_size = 10) +
  theme(legend.position = c(0.12, 0.05), plot.margin = margin(10, 10, 8, 10),
        plot.title.position = "plot", plot.caption.position = "plot",
        plot.title = element_text(face = "bold", size = 12.6),
        plot.subtitle = element_text(colour = "#666666", size = 8.1, margin = margin(4, 0, 0, 0)),
        plot.caption = element_text(colour = "#666666", size = 7.4, hjust = 0))

## ---- r-guardar1 ----
ggsave("img/cap14-final-r.png", width = 7, height = 8, dpi = 200, bg = "white")

## ---- r-vecinos ----
foco <- match("G01-04", fondos$fondo)
lado <- function(cuales, otro, x) {  # una columna de fondos, de mayor a menor porcentaje
  t <- inversiones[cuales, ]
  t <- t[order(-t$porcentaje), ]
  i <- match(t[[otro]], fondos$fondo)
  data.frame(x = x, y = seq(1, -1, length.out = nrow(t)), fondo = t[[otro]], porcentaje = t$porcentaje, tipo = as.integer(fondos$tipo[i]),
             color = color_casa[i])
}
entra <- lado(arcos[, 2] == foco, "desde", -1)
sale <- lado(arcos[, 1] == foco, "hacia", 1)
c(nrow(entra), nrow(sale), sum(sale$porcentaje), max(sale$porcentaje))

d <- rbind(entra, sale)
d$texto <- sub(".", ",", sprintf("%s  %.1f%%", d$fondo, d$porcentaje), fixed = TRUE)
flecha <- arrow(length = unit(2.2, "mm"), type = "closed")
ggplot(d) +
  geom_segment(aes(x * 0.95, y * 0.95, xend = -0.085, yend = y * 0.085, linewidth = 0.2 + porcentaje / 13), d[d$x < 0, ],
               colour = "#257de0", alpha = 0.6, arrow = flecha) +
  geom_segment(aes(0.06, y * 0.06, xend = x * 0.94, yend = y * 0.94, linewidth = 0.2 + porcentaje / 13), d[d$x > 0, ],
               colour = "#c42b3a", alpha = 0.6, arrow = flecha) +
  geom_point(aes(x, y, fill = color, shape = tipo + 20), size = 3, colour = "#333333", stroke = 0.3) +
  geom_text(aes(x * 1.06, y, label = texto, hjust = ifelse(x < 0, 1, 0)), size = 3.05) +
  annotate("point", x = 0, y = 0, size = 6.5, shape = 21, fill = casa["G01"], colour = "#333333") +
  annotate("text", x = 0, y = -0.15, label = "G01-04", fontface = "bold", size = 3.5) +
  annotate("text", x = c(-1, 1), y = 1.16, label = c("Invierten en G01-04", "G01-04 invierte en"), colour = c("#12519b", "#a11d2b"), fontface = "bold", size = 3.35) +
  scale_fill_identity() + scale_shape_identity() + scale_linewidth_identity() +
  coord_cartesian(xlim = c(-1.5, 1.5), ylim = c(-1.05, 1.22)) +
  labs(title = "G01-04 tiene 71% de su cartera en otros once fondos", subtitle = "Porcentaje de la cartera de cada fondo que va al siguiente. El grosor de la flecha es ese porcentaje", caption = "Círculo: fondo mutuo. Cuadrado: fondo de inversión. Rombo: fondo privado. Un color por administradora. Red simulada.") +
  theme_void(base_size = 10) +
  theme(plot.background = element_rect(fill = "#eeeeff", colour = NA), plot.margin = margin(10, 8, 8, 10),
        plot.title = element_text(face = "bold", size = 12), plot.subtitle = element_text(colour = "#555555", size = 8.6, margin = margin(4, 0, 4, 0)),
        plot.caption = element_text(colour = "#555555", size = 7.6, hjust = 0))

## ---- r-guardar5 ----
ggsave("img/cap14-vecinos-r.png", width = 7, height = 4.9, dpi = 200, bg = "#eeeeff")

## ---- r-ola ----
cartera <- matrix(0, n, n)
cartera[arcos] <- inversiones$porcentaje / 100
foco <- match("G01-17", fondos$fondo)
paso <- cartera[, foco]
exposicion <- paso
for (i in 1:60) {
  paso <- drop(cartera %*% paso)
  exposicion <- exposicion + paso
}
exposicion[foco] <- 0
sapply(c(0, 0.001, 0.01), function(u) sum(exposicion > u))

## ---- r-impacto ----
paneles <- c("quiénes están conectados", "cuánto tienen en juego")
d <- rbind(cbind(fondos, k = exposicion > 0, m = paneles[1]),
           cbind(fondos, k = exposicion > 0.001, m = paneles[2]))
ggplot(d[order(d$k), ], aes(x, y)) +
  geom_segment(aes(X1, X2, xend = X1.1, yend = X2.1), s, colour = "#c9cfd6", linewidth = 0.06) +
  geom_point(aes(colour = ifelse(k, "#f47230", "#cfd5db"), size = ifelse(k, 1.2, 0.5))) +
  geom_point(data = fondos[foco, ], shape = 8, size = 3, stroke = 1.1) +
  scale_colour_identity() + scale_size_identity() +
  facet_wrap(vars(factor(m, paneles))) +
  coord_equal() +
  labs(title = "De 314 fondos conectados con G01-17, pocos arriesgan algo", caption = "Izquierda: cualquier conexión, directa o a través de otros. Derecha: más de 0,1% de la cartera. Red simulada.") +
  theme_void(base_size = 11) +
  theme(strip.text = element_text(hjust = 0, margin = margin(4, 0, 2, 0)), plot.margin = margin(6, 6, 6, 6),
        plot.title = element_text(face = "bold"), plot.caption = element_text(colour = "#666666", size = 8, hjust = 0))

## ---- r-guardar2 ----
ggsave("img/cap14-ola-r.png", width = 7, height = 4.2, dpi = 200, bg = "white")
