## ---- r-datos ----
library(ggplot2)

flujos <- read.csv("datos/flujos_estrechos.csv")
Ormuz <- subset(flujos, estrecho == "Ormuz")
Ormuz$parte <- 100 * Ormuz$mbd / ave(Ormuz$mbd, Ormuz$lado, FUN = sum)
print(Ormuz[c("lado", "lugar", "mbd", "parte")], digits = 2, row.names = FALSE)
tapply(Ormuz$mbd, Ormuz$lado, sum)

## ---- r-repartir ----
repartir <- function(valores, ancho, separacion) {
  usable <- ancho - separacion * (length(valores) - 1)
  w <- usable * valores / sum(valores)
  inicio <- c(0, cumsum(w + separacion)[-length(w)]) - ancho / 2
  data.frame(inicio, fin = inicio + w)
}
origen <- subset(Ormuz, lado == "origen")
round(t(repartir(origen$mbd, 720, 18)))
round(t(repartir(origen$mbd, 302, 0)))

## ---- r-bezier ----
bezier <- function(p0, p1, p2, p3, n = 60) {
  t <- seq(0, 1, length.out = n)
  (1 - t)^3 * p0 + 3 * (1 - t)^2 * t * p1 + 3 * (1 - t) * t^2 * p2 + t^3 * p3
}
# a, b: (x izquierda, x derecha) arriba y abajo.
cinta <- function(a, b, y0, y1) {
  y <- bezier(y0, y0 + 0.42 * (y1 - y0), y0 + 0.74 * (y1 - y0), y1)
  data.frame(x = c(bezier(a[1], a[1], b[1], b[1]), rev(bezier(a[2], a[2], b[2], b[2]))),
             y = c(y, rev(y)))
}

## ---- r-curva ----
a <- c(-360, -110); b <- c(-150, -40)
paneles <- c("Con rectas: se quiebra en los bordes", "Con curvas: fluye")
cuerpo <- rbind(
  data.frame(x = c(a, rev(b)), y = c(310, 310, 0, 0), panel = paneles[1]),
  cbind(cinta(a, b, 310, 0), panel = paneles[2]))
letras <- data.frame(x = c(a[1], a[1], b[1], b[1]), y = 310 * c(1, 0.58, 0.26, 0), g = c(1, 1, 2, 2),
                     txt = c("1  parte", "2  tira", "3  tira", "4  llega"), panel = paneles[2])

ggplot(cuerpo, aes(x, y)) +
  geom_polygon(fill = "#16a34a") +
  geom_line(aes(group = g), letras, colour = "#ffd166", linetype = "dotted") +
  geom_point(data = letras, colour = "#ffd166", size = 2) +
  geom_text(aes(label = txt), letras, colour = "#ffd166", hjust = 1, nudge_x = -14, size = 3.1) +
  facet_wrap(vars(factor(panel, paneles))) +
  coord_cartesian(xlim = c(-580, -30)) +
  theme_void() +
  theme(plot.background = element_rect(fill = "#050505"), plot.margin = margin(10, 10, 10, 10),
        strip.text = element_text(colour = "white", face = "bold", hjust = 0, size = 9.5))

## ---- r-guardar0 ----
ggsave("img/cap11-curva-r.png", width = 7, height = 3.9, dpi = 200, bg = "#050505")

## ---- r-separar ----
separar <- function(x, minimo) {
  for (k in 1:200) for (i in seq_len(length(x) - 1)) {
    media <- (minimo - (x[i + 1] - x[i])) / 2
    if (media > 0) x[c(i, i + 1)] <- x[c(i, i + 1)] + c(-media, media)
  }
  x
}

## ---- r-embudo ----
media_embudo <- function(z, y0, y1, minimo, desde) {
  arriba <- repartir(z$mbd, 720, 18)
  abajo <- repartir(z$mbd, 302, 0)
  cuerpo <- do.call(rbind, lapply(seq_len(nrow(z)), function(i)
    cbind(cinta(unlist(arriba[i, ]), unlist(abajo[i, ]), y0, y1), z[i, ], row.names = NULL)))
  z$parte <- 100 * z$mbd / sum(z$mbd)
  z$x <- rowMeans(arriba)
  z$y <- y0
  z <- z[z$parte >= desde, ]
  z$x <- separar(z$x, minimo)
  list(cuerpo = cuerpo, letras = z)
}
embudo <- function(d, minimo = 74, desde = 0, letra = 3, salto = 32) {
  piezas <- lapply(split(d, list(d$estrecho, d$lado), drop = TRUE), function(z) {
    s <- if (z$lado[1] == "origen") 1 else -1
    media_embudo(z, 330 * s, 20 * s, minimo, desde)
  })
  cuerpo <- do.call(rbind, lapply(piezas, `[[`, "cuerpo"))
  letras <- do.call(rbind, lapply(piezas, `[[`, "letras"))
  letras$s <- sign(letras$y)
  letras$txt <- vapply(letras$lugar, function(n) paste(strwrap(n, 11 + 1), collapse = "\n"), "")
  ggplot(cuerpo, aes(x, y)) +
    geom_polygon(aes(group = interaction(lado, lugar), fill = lado, colour = lado), linewidth = 0.25) +
    geom_text(aes(y = y + s * 12, label = sprintf("%.0f%%", parte), vjust = (1 - s) / 2), letras,
              colour = "white", fontface = "bold", size = letra * 1.15) +
    geom_text(aes(y = y + s * (12 + salto), label = txt, vjust = (1 - s) / 2), letras,
              colour = "#f2f2f2", size = letra, lineheight = 0.9) +
    scale_fill_manual(values = c(origen = "#16a34a", destino = "#dc2626")) +
    scale_colour_manual(values = c(origen = "#4ade80", destino = "#fca5a5")) +
    coord_cartesian(xlim = c(-420, 420), ylim = c(-480, 480)) +
    theme_void(base_size = 10) +
    theme(legend.position = "none", plot.background = element_rect(fill = "#050505", colour = NA),
          plot.margin = margin(12, 12, 10, 12),
          plot.title = element_text(colour = "#ffd166", face = "bold", size = 12.3),
          plot.subtitle = element_text(colour = "#b8b8b8", size = 9, margin = margin(4, 0, 6, 0)),
          plot.caption = element_text(colour = "#b8b8b8", size = 8, hjust = 0))
}

## ---- r-final ----
embudo(Ormuz) +
  annotate("text", x = 0, y = 0, label = "Estrecho de Ormuz", colour = "white", fontface = "bold", size = 3.7) +
  annotate("text", x = 0, y = c(465, -465), label = c("ORIGEN", "DESTINO"),
           colour = "#ffd166", fontface = "bold", size = 3.1) +
  labs(title = "Nueve de cada diez barriles de crudo que salen por Ormuz van a Asia", subtitle = "Crudo y condensado, primer semestre de 2025: 14,7 millones de barriles diarios", caption = "El ancho de cada cinta es su parte del total. Fuente: EIA con datos de Vortexa, marzo de 2026.")

## ---- r-guardar1 ----
ggsave("img/cap11-final-r.png", width = 7, height = 7.6, dpi = 200, bg = "#050505")

## ---- r-todos ----
pasos <- unique(flujos$estrecho)
flujos$estrecho <- factor(flujos$estrecho, pasos)
total <- aggregate(mbd ~ estrecho, subset(flujos, lado == "origen"), sum)
total$txt <- paste(sub("[.]", ",", sprintf("%.1f", total$mbd)), "mill. b/d")

embudo(flujos, minimo = 125, desde = 8, letra = 2.3, salto = 60) +
  geom_text(aes(x = 0, y = 0, label = estrecho), total, colour = "white", fontface = "bold", size = 3) +
  geom_text(aes(x = 0, y = -55, label = txt), total, colour = "white", size = 2.5) +
  facet_wrap(vars(estrecho), ncol = 2) +
  labs(title = "Seis pasos, seis mercados distintos", subtitle = "Crudo y condensado, primer semestre de 2025. Se rotulan las cintas de 8% o más", caption = "Los porcentajes de cada panel suman 100, pero los paneles no se suman entre sí. Fuente: EIA con datos de Vortexa.") +
  theme(strip.text = element_blank())

## ---- r-guardar2 ----
ggsave("img/cap11-todos-r.png", width = 7, height = 9.6, dpi = 200, bg = "#050505")
