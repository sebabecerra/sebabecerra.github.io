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
