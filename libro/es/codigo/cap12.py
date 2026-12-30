## ---- py-datos ----
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt

retornos = pd.read_csv("datos/retornos.csv")
retorno = retornos["retorno"]
promedio = retorno.mean()
cerca = ((retorno - promedio).abs() <= 2).sum()
print(retornos.tail(3).to_string(index=False))
print(round(promedio, 1), cerca, round(100 * (retorno > 0).mean()))

## ---- py-primero ----
fig, ax = plt.subplots(figsize=(7, 3))
ax.hist(retorno, bins=30)
ax.set_title("Lo que entrega el programa", loc="left")
ax.set_ylabel("años")

## ---- py-guardar0 ----
fig.savefig("img/cap12-primero-py.png", dpi=200, bbox_inches="tight")

## ---- py-fichas ----
def apilar(d, ancho=10):
    d = d.sort_values("anio").copy()
    d["tramo"] = np.floor(d["retorno"] / ancho) * ancho
    d["fila"] = d.groupby("tramo").cumcount()
    return d

fichas = apilar(retornos)
print(fichas.tail(3).to_string(index=False))
print(fichas["tramo"].value_counts().sort_index().to_string())

## ---- py-anchos ----
fig, paneles = plt.subplots(1, 3, figsize=(7, 3.4))
for ax, a, t in zip(paneles, [5, 10, 20], ["5 puntos: muchos picos", "10 puntos: se ve la forma", "20 puntos: se pierde la forma"]):
    d = apilar(retornos, a)
    ax.bar(d["tramo"], 0.8, a * 0.9, bottom=d["fila"], align="edge", color="#257de0")
    ax.set_title(t, loc="left", fontsize=9)
    ax.set_yticks([])
    ax.set_xticks([-40, 0, 40], ["-40%", "0%", "40%"])
    ax.spines[["top", "right", "left"]].set_visible(False)
fig.tight_layout()
fig.suptitle("El mismo índice con tres anchos de tramo", x=0.02, y=1.05, ha="left", fontweight="bold")
fig.text(0.02, -0.03, "Datos simulados: índice inventado de 150 años.", color="#666666", fontsize=8)

## ---- py-guardar1 ----
fig.savefig("img/cap12-anchos-py.png", dpi=200, bbox_inches="tight")

## ---- py-esquinas ----
def esquinas(x, y, w=84, h=38, r=7):
    """x, y: esquina inferior izquierda; r: radio de las esquinas."""
    t = np.linspace(0, np.pi / 2, 8)
    cx = [x + w - r, x + r, x + r, x + w - r]
    cy = [y + h - r, y + h - r, y + r, y + r]
    px = [cx[k] + r * np.cos(t + k * np.pi / 2) for k in range(4)]
    py = [cy[k] + r * np.sin(t + k * np.pi / 2) for k in range(4)]
    return np.concatenate(px), np.concatenate(py)

print(len(esquinas(0, 0)[0]))

## ---- py-colores ----
colores = {-40: "#cf3a2f", -30: "#ff5a36", -20: "#f39c4a", -10: "#cfcb5d", 0: "#8fd07a",
           10: "#54d49a", 20: "#40c8c8", 30: "#2b8fd8", 40: "#2563b8"}

def tinta(color):
    """negro o blanco, según la luminosidad del fondo."""
    rgb = [int(color[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    lin = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055)**2.4 for c in rgb]
    luz = 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]
    return "#ffffff" if luz < 0.18 else "#111111"

print({k: tinta(c) for k, c in colores.items()})

## ---- py-final ----
fig, ax = plt.subplots(figsize=(7, 10.4), facecolor="#000000")
ultimo = fichas["anio"].max()
for f in fichas.itertuples():
    x, y = (f.tramo + 40) / 10 * 88, f.fila * 42
    c = "#111111" if f.anio == ultimo else colores[f.tramo]
    borde = "#f5f0d6" if f.anio == ultimo else c
    ax.fill(*esquinas(x, y), facecolor=c, edgecolor=borde, linewidth=1.4 if f.anio == ultimo else 0)
    ax.text(x + 42, y + 18, f.anio, ha="center", va="center", fontsize=8.5, fontweight="bold",
            color="#f5f0d6" if f.anio == ultimo else tinta(c))
for k in range(-40, 51, 10):
    ax.text((k + 40) / 10 * 88 - 2, -14, f"{k}%", color="#efe5bf", fontsize=9, ha="center", va="top")
ax.set_aspect("equal")
ax.set(xlim=(-30, 9 * 88 + 26), ylim=(-50, 36 * 42))
ax.axis("off")
fig.subplots_adjust(left=0.01, right=0.99, top=0.9, bottom=0.03)
fig.text(0.04, 0.955, "El año promedio casi nunca ocurre", color="#ff5b32", fontsize=17, fontweight="bold")
fig.text(0.04, 0.91, "Retorno anual de un índice inventado, años 1 a 150. El promedio es 8,4%,\ny solo 16 años quedaron a menos de 2 puntos de él", color="#efe5bf", fontsize=9.5, linespacing=1.4)
fig.text(0.04, 0.012, "Cada ficha es un año. La oscura es el último, el 150. Datos simulados.", color="#b8b8b8", fontsize=8)

## ---- py-guardar2 ----
fig.savefig("img/cap12-final-py.png", dpi=200, facecolor=fig.get_facecolor())
