## ---- r-datos ----
library(ggplot2)
library(patchwork)

tasas <- read.csv("datos/tasas.csv")
plazos <- c(1, 3, 6, 12, 24, 36, 48, 60, 120)
Y <- as.matrix(tasas[, -1])
tasas[c(170, 209, 240), ]

## ---- r-crudo ----
largo <- data.frame(mes = rep(1:240, 9), plazo = rep(plazos, each = 240), tasa = c(Y))
ggplot(largo, aes(mes, tasa, colour = factor(plazo))) +
  geom_line() +
  labs(title = "Nueve líneas para algo que no son nueve cosas", subtitle = "Tasas de interés de un país inventado según el plazo, %", caption = "Datos simulados.", x = "mes", y = NULL, colour = "Plazo\n(meses)") +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), plot.title.position = "plot", plot.caption.position = "plot",
        plot.title = element_text(face = "bold"), plot.subtitle = element_text(colour = "#666666", size = 9),
        plot.caption = element_text(colour = "#666666", hjust = 0))

## ---- r-guardar0 ----
ggsave("img/cap16-crudo-r.png", width = 7, height = 3.8, dpi = 200, bg = "white")

## ---- r-eje ----
un_mes <- data.frame(plazo = plazos, tasa = Y[170, ])
limpio <- theme_minimal(base_size = 10) +
  theme(panel.grid.minor = element_blank(), plot.title.position = "plot", plot.title = element_text(size = 10))
panel <- function(x, titulo) {
  ggplot(un_mes, aes(x, tasa, group = 1)) +
    geom_line(colour = "#257de0") + geom_point(colour = "#257de0", size = 2) +
    ylim(0, 4) + labs(title = titulo, x = "plazo en meses", y = NULL) + limpio
}
(panel(factor(plazos), "El plazo como etiqueta") + panel(plazos, "El plazo como número")) +
  plot_annotation(
    title = "El eje de la izquierda junta plazos que están muy lejos", subtitle = "Tasas del mes 170, %", caption = "Datos simulados.",
    theme = theme(plot.title = element_text(face = "bold"), plot.subtitle = element_text(colour = "#666666", size = 9),
                  plot.caption = element_text(colour = "#666666", hjust = 0)))

## ---- r-guardar1 ----
ggsave("img/cap16-eje-r.png", width = 7, height = 3.6, dpi = 200, bg = "white")

## ---- r-cargas ----
lambda <- 0.0609
cargas <- function(plazo) {
  x <- lambda * plazo
  s <- (1 - exp(-x)) / x
  cbind(nivel = 1, pendiente = s, curvatura = s - exp(-x))
}
round(cargas(c(1, 30, 120)), 2)

## ---- r-piezas ----
m <- 1:120
piezas <- data.frame(plazo = rep(m, 3), peso = c(cargas(m)),
                     pieza = rep(c("nivel", "pendiente", "curvatura"), each = 120))
fin <- subset(piezas, plazo == 120)
ggplot(piezas, aes(plazo, peso, colour = pieza)) +
  geom_line(linewidth = 1) +
  geom_text(aes(label = pieza), fin, hjust = 0, nudge_x = 2, nudge_y = c(0, 0.05, -0.05), size = 3.5) +
  scale_colour_manual(values = c("nivel" = "#191919", "pendiente" = "#257de0", "curvatura" = "#b84a10"), guide = "none") +
  scale_x_continuous(breaks = c(1, 12, 30, 60, 120)) +
  coord_cartesian(xlim = c(0, 140), ylim = c(0, 1.05)) +
  labs(title = "Tres formas simples que, sumadas, hacen casi cualquier curva", subtitle = "Peso de cada pieza según el plazo, modelo de Nelson y Siegel", x = "plazo en meses", y = NULL) +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), plot.title.position = "plot",
        plot.title = element_text(face = "bold"), plot.subtitle = element_text(colour = "#666666", size = 9))

## ---- r-guardar2 ----
ggsave("img/cap16-piezas-r.png", width = 7, height = 3.4, dpi = 200, bg = "white")

## ---- r-ajuste ----
X <- cargas(plazos)
betas <- t(solve(t(X) %*% X, t(X) %*% t(Y)))  # una regresión por mes, todas de una vez
round(betas[c(170, 209, 240), ], 2)

error <- Y - betas %*% t(X)
round(c(medio = mean(abs(error)), maximo = max(abs(error))), 3)

## ---- r-forward ----
adelante <- function(beta, m) {  # tasa forward instantánea
  x <- lambda * m
  beta[1] + beta[2] * exp(-x) + beta[3] * x * exp(-x)
}
spline <- splinefun(plazos, Y[240, ], method = "natural")

hoy <- rbind(
  data.frame(plazo = m, tasa = spline(m), panel = "Curva de tasas", modelo = "Spline: pasa por todos los puntos"),
  data.frame(plazo = m, tasa = cargas(m) %*% betas[240, ], panel = "Curva de tasas", modelo = "Nelson-Siegel: tres números"),
  data.frame(plazo = m, tasa = spline(m) + m * spline(m, deriv = 1), panel = "Tasas forward que implica", modelo = "Spline: pasa por todos los puntos"),
  data.frame(plazo = m, tasa = adelante(betas[240, ], m), panel = "Tasas forward que implica", modelo = "Nelson-Siegel: tres números"))
hoy$panel <- factor(hoy$panel, unique(hoy$panel))
puntos <- data.frame(plazo = plazos, tasa = Y[240, ], panel = hoy$panel[1])
aggregate(tasa ~ modelo + panel, hoy, function(v) round(range(v), 2))

ggplot(hoy, aes(plazo, tasa)) +
  geom_line(aes(colour = modelo), linewidth = 0.9) +
  geom_point(data = puntos, size = 1.8) +
  facet_wrap(~panel) +
  scale_colour_manual(values = c("Spline: pasa por todos los puntos" = "#f47230", "Nelson-Siegel: tres números" = "#257de0"), name = NULL) +
  scale_x_continuous(breaks = c(1, 24, 60, 120)) +
  labs(title = "Dos curvas casi iguales que esperan futuros distintos", subtitle = "Tasas del mes 240, %", caption = "Datos simulados.", x = "plazo en meses", y = NULL) +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), legend.position = "top", legend.justification = "left",
        plot.title.position = "plot", plot.caption.position = "plot", strip.text = element_text(hjust = 0),
        plot.title = element_text(face = "bold"), plot.subtitle = element_text(colour = "#666666", size = 9),
        plot.caption = element_text(colour = "#666666", hjust = 0))

## ---- r-guardar3 ----
ggsave("img/cap16-forward-r.png", width = 7, height = 4, dpi = 200, bg = "white")

## ---- r-svensson ----
cargas4 <- function(plazo, lambda2 = 0.2) {  # las tres de antes y una joroba más cerca del comienzo
  z <- lambda2 * plazo
  cbind(cargas(plazo), joroba = (1 - exp(-z)) / z - exp(-z))
}
X4 <- cargas4(plazos)
betas4 <- t(solve(t(X4) %*% X4, t(X4) %*% t(Y)))
round(betas4[c(170, 209, 240), ], 2)
round(mean(abs(Y - betas4 %*% t(X4))), 3)

## ---- r-prueba ----
escondido <- function(D) mean(sapply(2:8, function(j) {  # esconde un plazo, ajusta con los otros ocho y mide cuánto se equivoca
  b <- solve(t(D[-j, ]) %*% D[-j, ], t(D[-j, ]) %*% t(Y[, -j]))
  mean(abs(Y[, j] - D[j, ] %*% b))
}))
e_spline <- mean(sapply(2:8, function(j) mean(abs(Y[, j] - apply(Y[, -j], 1, function(y)
  splinefun(plazos[-j], y, method = "natural")(plazos[j]))))))
prueba <- data.frame(modelo = c("Spline", "Svensson", "Nelson-Siegel"),
                     visto = c(0, mean(abs(Y - betas4 %*% t(X4))), mean(abs(error))),
                     oculto = c(e_spline, escondido(X4), escondido(X)))
data.frame(modelo = prueba$modelo, round(prueba[, -1], 3))

largo <- data.frame(modelo = prueba$modelo, x = rep(0:1, each = 3), e = c(prueba$visto, prueba$oculto))
fin <- transform(subset(largo, x == 1), y = e + c(0, 0.004, -0.004), texto = sub(".", ",", sprintf("%s %.3f", modelo, e), fixed = TRUE))
ggplot(largo, aes(x, e, colour = modelo)) +
  geom_line(linewidth = 0.9) + geom_point(size = 2.8) +
  geom_text(aes(y = y, label = texto), fin, hjust = 0, nudge_x = 0.04, size = 3.5) +
  scale_colour_manual(values = c("Spline" = "#f47230", "Svensson" = "#7a4fc4", "Nelson-Siegel" = "#257de0"), guide = "none") +
  scale_x_continuous(breaks = 0:1, labels = c("en los puntos que vio", "en el punto que le escondimos"), limits = c(-0.25, 1.6)) +
  scale_y_continuous(breaks = c(0, 0.05, 0.1), labels = c("0", "0,05", "0,10"), limits = c(-0.004, 0.12)) +
  labs(title = "El que nunca falla es el que peor adivina", subtitle = "Error típico de cada método en 240 meses, puntos porcentuales", caption = "Datos simulados.", x = NULL, y = NULL) +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(), plot.title.position = "plot", plot.caption.position = "plot",
        plot.title = element_text(face = "bold"), plot.subtitle = element_text(colour = "#666666", size = 9),
        plot.caption = element_text(colour = "#666666", hjust = 0))

## ---- r-guardar5 ----
ggsave("img/cap16-prueba-r.png", width = 7, height = 3.7, dpi = 200, bg = "white")

## ---- r-memoria ----
antes <- betas[-240, ]
despues <- betas[-1, ]
phi <- sapply(1:3, function(j) cov(antes[, j], despues[, j]) / var(antes[, j]))
const <- colMeans(despues) - phi * colMeans(antes)
Q <- diag(colMeans((despues - rep(const, each = 239) - antes * rep(phi, each = 239))^2))  # cuánto se mueve cada peso de un mes a otro
R <- diag(apply(error, 2, var))  # cuánto ruido trae cada plazo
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
    bp[t, ] <- const + F %*% b                                     # 1. qué esperaba
    Pp[, , t] <- F %*% P %*% F + Q
    sorpresa <- Y[t, ] - H %*% bp[t, ]                               # 2. cuánto se equivocó
    K <- Pp[, , t] %*% t(H) %*% solve(H %*% Pp[, , t] %*% t(H) + R)  # 3. cuánto creerle al dato nuevo
    b <- bf[t, ] <- bp[t, ] + K %*% sorpresa                          # 4. corrige
    P <- Pf[, , t] <- (diag(3) - K %*% H) %*% Pp[, , t]
  }
  suave <- bf
  for (t in (n - 1):1)                                               # 5. repasa hacia atrás
    suave[t, ] <- bf[t, ] + Pf[, , t] %*% F %*% solve(Pp[, , t + 1]) %*% (suave[t + 1, ] - bp[t + 1, ])
  list(estado = suave, duda = P)
}
k <- kalman(Y, X, const, phi, Q, R)
estado <- k$estado
round(estado[c(170, 209, 240), ], 2)
round(rbind(colMeans(abs(diff(betas))), colMeans(abs(diff(estado)))), 2)

## ---- r-factores ----
factores <- data.frame(mes = rep(1:240, 3), peso = c(betas), suave = c(estado),
                       pieza = factor(rep(c("nivel", "pendiente", "curvatura"), each = 240), c("nivel", "pendiente", "curvatura")))
ggplot(factores, aes(mes)) +
  geom_point(aes(y = peso), colour = "#9aa7b5", size = 0.9) +
  geom_line(aes(y = suave), colour = "#d9730d", linewidth = 0.8) +
  facet_wrap(~pieza, ncol = 1, scales = "free_y") +
  labs(title = "Kalman separa el movimiento del ruido, sobre todo en la curvatura", subtitle = "Peso de cada pieza por mes. Puntos: una regresión por mes. Línea: filtro de Kalman", caption = "Datos simulados.", x = "mes", y = NULL) +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), strip.text = element_text(hjust = 0), plot.title.position = "plot", plot.caption.position = "plot",
        plot.title = element_text(face = "bold"), plot.subtitle = element_text(colour = "#666666", size = 9),
        plot.caption = element_text(colour = "#666666", hjust = 0))

## ---- r-guardar6 ----
ggsave("img/cap16-factores-r.png", width = 7, height = 6, dpi = 200, bg = "white")

## ---- r-proyeccion ----
H <- cargas(m)
b <- estado[240, ]
P <- k$duda
futuro <- matrix(b, 13, 3, byrow = TRUE)
ancho <- matrix(0, 13, 120)
for (h in 1:12) {
  b <- futuro[h + 1, ] <- const + phi * b
  P <- diag(phi) %*% P %*% diag(phi) + Q
  ancho[h + 1, ] <- 1.645 * sqrt(rowSums((H %*% P) * H))  # nueve de cada diez veces
}
centro <- futuro %*% t(H)
round(cbind(hoy = centro[1, ], centro = centro[13, ], piso = (centro - ancho)[13, ], techo = (centro + ancho)[13, ])[c(1, 120), ], 2)

## ---- r-abanico ----
cuales <- c("Tasa a 1 mes, %", "Tasa a 10 años, %")
pasado <- data.frame(mes = 169:240, tasa = c(Y[169:240, c(1, 9)]), plazo = factor(rep(cuales, each = 72), cuales))
abanico <- data.frame(mes = 240:252, tasa = c(centro[, c(1, 120)]), ancho = c(ancho[, c(1, 120)]),
                      plazo = factor(rep(cuales, each = 13), cuales))
ggplot(abanico, aes(mes, tasa)) +
  geom_line(data = pasado, colour = "#191919", linewidth = 0.6) +
  geom_ribbon(aes(ymin = tasa - ancho, ymax = tasa + ancho), fill = "#f47230", alpha = 0.25) +
  geom_line(colour = "#c4500f", linetype = "22", linewidth = 0.8) +
  facet_wrap(~plazo) +
  scale_x_continuous(breaks = c(180, 204, 228, 252)) +
  coord_cartesian(ylim = c(0, 10)) +
  labs(title = "En un año la tasa a un mes podría estar entre 2,6 y 5,9%", subtitle = "Línea cortada: proyección. Franja: nueve de cada diez veces", caption = "Datos simulados.", x = "mes", y = NULL) +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), strip.text = element_text(hjust = 0), plot.title.position = "plot", plot.caption.position = "plot",
        plot.title = element_text(face = "bold"), plot.subtitle = element_text(colour = "#666666", size = 9),
        plot.caption = element_text(colour = "#666666", hjust = 0))

## ---- r-guardar8 ----
ggsave("img/cap16-abanico-r.png", width = 7, height = 3.7, dpi = 200, bg = "white")

## ---- r-terminal ----
negro <- theme_minimal(base_size = 9.5) +
  theme(plot.background = element_rect(fill = "#07090d", colour = NA), panel.background = element_rect(fill = "#0d1520", colour = NA),
        panel.grid.minor = element_blank(), panel.grid.major = element_line(colour = "#1d3340", linewidth = 0.35),
        axis.text = element_text(colour = "#c8d0d8"), axis.title = element_text(colour = "#c8d0d8", size = 8),
        plot.title = element_text(colour = "#f2f2f2", size = 9.5, face = "bold"), legend.text = element_text(colour = "#f2f2f2", size = 7),
        legend.title = element_blank(), legend.key.size = unit(3.6, "mm"), legend.background = element_blank())
linea <- function(b, texto) data.frame(plazo = m, tasa = c(H %*% b), fwd = adelante(b, m), texto = texto)
fechas <- rbind(linea(estado[240, ], "mes 240 (hoy)"), linea(estado[228, ], "mes 228 (hace un año)"))
obs <- data.frame(plazo = plazos, tasa = c(Y[240, ], Y[228, ]), texto = rep(c("mes 240 (hoy)", "mes 228 (hace un año)"), each = 9))
planes <- do.call(rbind, lapply(c(1, 3, 6, 12), function(h) linea(futuro[h + 1, ], paste0("+", h, "M"))))
planes <- rbind(linea(estado[240, ], "hoy"), planes)
orden <- c("hoy", "+1M", "+3M", "+6M", "+12M")
planes$texto <- factor(planes$texto, orden)
col4 <- setNames(c("#35c2ff", "#ffb000", "#ff6b6b", "#c792ea", "#7ae582"), orden)
tipo4 <- setNames(c("solid", rep("22", 4)), orden)
col2 <- setNames(c("#ffb000", "#ff6b6b"), c("mes 240 (hoy)", "mes 228 (hace un año)"))

panel <- function(d, v, titulo, eje, color, rango) {
  ggplot(d, aes(plazo, .data[[v]], colour = texto)) +
    scale_colour_manual(values = color, breaks = names(color)) + scale_x_continuous(breaks = c(1, 24, 60, 120)) +
    coord_cartesian(ylim = rango) + labs(title = titulo, x = eje, y = NULL) + negro
}
a <- panel(fechas, "tasa", "Curvas filtradas: hoy y hace un año, %", "plazo en meses", col2, c(4, 6.4)) + geom_line(linewidth = 0.9) +
  geom_line(data = obs, linetype = "dotted") + geom_point(data = obs, size = 1.3) + theme(legend.position = c(0.28, 0.92))
b <- panel(fechas, "fwd", "Curvas forward, %", "meses hacia adelante", col2, c(4, 6.4)) + geom_line(linewidth = 0.9) +
  theme(legend.position = c(0.28, 0.92))
c <- panel(planes, "tasa", "Curvas proyectadas, %", "plazo en meses", col4, c(4, 6.4)) +
  geom_line(aes(linetype = texto), linewidth = 0.75) +
  annotate("point", x = plazos, y = Y[240, ], colour = "#ffd166", size = 1.5) +
  scale_linetype_manual(values = tipo4, breaks = orden) + guides(colour = guide_legend(ncol = 3)) + theme(legend.position = c(0.66, 0.1))
d <- panel(planes, "fwd", "Curvas forward proyectadas, %", "meses hacia adelante", col4, c(4, 6.4)) + geom_line(aes(linetype = texto), linewidth = 0.75) +
  scale_linetype_manual(values = tipo4, breaks = orden) + guides(colour = guide_legend(ncol = 3)) + theme(legend.position = c(0.66, 0.1))
((a + b) / (c + d)) +
  plot_annotation(
    title = "En un año bajaron las tasas cortas y subieron las largas", subtitle = "Líneas: modelo. Puntos: tasas observadas. Líneas cortadas: proyección a 1, 3, 6 y 12 meses", caption = "Datos simulados. Modelo de Nelson y Siegel con filtro de Kalman; proyección AR(1) de cada pieza.",
    theme = theme(plot.background = element_rect(fill = "#07090d", colour = NA),
                  plot.title = element_text(colour = "#ffb000", face = "bold", size = 12.5),
                  plot.subtitle = element_text(colour = "#b8b8b8", size = 8.6),
                  plot.caption = element_text(colour = "#b8b8b8", size = 7.6, hjust = 0)))

## ---- r-guardar7 ----
ggsave("img/cap16-terminal-r.png", width = 7.6, height = 6.6, dpi = 200, bg = "#07090d")

## ---- r-titulo ----
diferencia <- Y[, 9] - Y[, 1]  # tasa a 10 años menos tasa a 1 mes
tramos <- rle(diferencia < 0)
fin <- cumsum(tramos$lengths)
data.frame(inicio = fin - tramos$lengths + 1, fin = fin, meses = tramos$lengths)[tramos$values, ]
c(which.min(diferencia), round(min(diferencia), 2), diferencia[240])

## ---- r-final ----
oscuro <- theme_minimal(base_size = 9.5) +
  theme(plot.background = element_rect(fill = "#0b0d11", colour = NA), panel.grid.minor = element_blank(),
        panel.grid.major = element_line(colour = "#22262e", linewidth = 0.3), axis.text = element_text(colour = "#b8b8b8"),
        axis.title = element_text(colour = "#b8b8b8", size = 8), plot.title = element_text(colour = "#f2f2f2", size = 9.5),
        plot.title.position = "plot")
tres <- c(170, 209, 240)
colores <- c("#4fa8ff", "#f2f2f2", "#ffb000")
curvas <- do.call(rbind, lapply(1:3, function(i) data.frame(
  plazo = m, tasa = cargas(m) %*% betas[tres[i], ], fwd = adelante(betas[tres[i], ], m), color = colores[i])))
puntos <- data.frame(plazo = rep(plazos, each = 3), tasa = c(Y[tres, ]), color = colores)
notas <- data.frame(plazo = c(47, 14, 121), tasa = c(1.9, 8.6, 6.1), h = c(0, 0, 1),
                    texto = c("mes 170: empinada", "mes 209: al revés", "mes 240: hoy"), color = colores)
eje_x <- scale_x_continuous(breaks = c(1, 24, 60, 120))

arriba1 <- ggplot(curvas, aes(plazo, tasa, colour = color)) +
  geom_line(linewidth = 0.9) + geom_point(data = puntos, size = 1.5) +
  geom_text(aes(label = texto, hjust = h), notas, size = 2.9) +
  scale_colour_identity() + eje_x + ylim(0, 9.6) +
  labs(title = "Tasa según el plazo, %", x = "plazo en meses", y = NULL) + oscuro
arriba2 <- ggplot(curvas, aes(plazo, fwd, colour = color)) +
  geom_line(linewidth = 0.9) + scale_colour_identity() + eje_x + ylim(0, 9.6) +
  labs(title = "Tasa forward que implica cada curva, %", x = "meses hacia adelante", y = NULL) + oscuro

mapa <- data.frame(mes = rep(1:240, 120), plazo = rep(m, each = 240), tasa = c(betas %*% t(cargas(m))))
reves <- data.frame(mes = which(diferencia < 0))
abajo <- ggplot(mapa, aes(mes, plazo)) +
  geom_raster(aes(fill = tasa)) +
  geom_tile(aes(y = -7), reves, height = 8, width = 1.1, fill = "#f2f2f2") +
  annotate("segment", x = tres, xend = tres, y = -11, yend = 120, colour = colores, linetype = "dotted", linewidth = 0.5) +
  annotate("text", x = 23, y = -7, label = "al revés", hjust = 1, size = 2.6, colour = "#f2f2f2") +
  annotate("text", x = tres, y = 126, label = tres, size = 2.6, colour = colores) +
  scale_fill_gradientn(colours = c("#15171c", "#5c3700", "#a86500", "#ffb000", "#fff3cf"), name = "%") +
  scale_x_continuous(breaks = seq(0, 240, 60), expand = c(0.02, 0)) + scale_y_continuous(breaks = c(1, 24, 60, 120)) +
  labs(title = "Los 240 meses: tasa por plazo (vertical, en meses)", x = "mes", y = NULL) + oscuro +
  theme(panel.grid.major = element_blank(), legend.key.width = unit(2.5, "mm"), legend.key.height = unit(6, "mm"),
        legend.text = element_text(colour = "#b8b8b8"), legend.title = element_text(colour = "#b8b8b8"))

((arriba1 + arriba2) / abajo) +
  plot_annotation(
    title = "La curva pasó 37 meses al revés, y ya volvió a subir con el plazo", subtitle = "Tasas de interés de un país inventado. Los puntos son lo observado y las líneas, el modelo de Nelson y Siegel", caption = "Datos simulados. Al revés: la tasa a 10 años es menor que la tasa a 1 mes.",
    theme = theme(plot.background = element_rect(fill = "#0b0d11", colour = NA),
                  plot.title = element_text(colour = "#ffb000", face = "bold", size = 12.5),
                  plot.subtitle = element_text(colour = "#b8b8b8", size = 8.6),
                  plot.caption = element_text(colour = "#b8b8b8", size = 7.6, hjust = 0)))

## ---- r-guardar4 ----
ggsave("img/cap16-final-r.png", width = 7, height = 6.4, dpi = 200, bg = "#0b0d11")
