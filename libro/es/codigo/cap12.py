## ---- py-datos ----
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt

mensual = pd.read_csv("datos/indice_mensual.csv")
print(mensual.head(3).to_string(index=False))
print(len(mensual))

## ---- py-retornos ----
diciembre = mensual[mensual["mes"].str[5:7] == "12"]
retornos = pd.DataFrame({
    "anio": diciembre["mes"].str[:4].astype(int),
    "retorno": (100 * (diciembre["nivel"] / diciembre["nivel"].shift() - 1)).round(1),
}).dropna().reset_index(drop=True)
print(retornos.tail(3).to_string(index=False))

## ---- py-resumen ----
retorno = retornos["retorno"]
promedio = retorno.mean()
cerca = ((retorno - promedio).abs() <= 2).sum()
print(len(retorno), round(promedio, 1), cerca, round(100 * (retorno > 0).mean()))
print(retorno.min(), retorno.max())

## ---- py-primero ----
fig, ax = plt.subplots(figsize=(7, 3))
ax.hist(retorno, bins=30)
ax.set_title("Lo que entrega el programa", loc="left")
ax.set_ylabel("años")

## ---- py-guardar0 ----
fig.savefig("img/cap12-primero-py.png", dpi=200, bbox_inches="tight")

## ---- py-columnas ----
def en_columna(r, ancho=10):
    return np.floor(np.asarray(r) / ancho).astype(int) * ancho

print(en_columna([14.7, 3, -3, -44]))

retornos["columna"] = en_columna(retorno).clip(-50, 50)
print(retornos["columna"].value_counts().sort_index().to_frame().T.to_string(index=False))

## ---- py-anchos ----
fig, paneles = plt.subplots(1, 3, figsize=(7, 2.9))
for ax, a, t in zip(paneles, [5, 10, 20], ["5 puntos: muchos picos", "10 puntos: se ve la forma", "20 puntos: se pierde la forma"]):
    x, n = np.unique(en_columna(retorno, a), return_counts=True)
    ax.bar(x, n, a * 0.9, align="edge", color="#257de0")
    ax.set_title(t, loc="left", fontsize=8.5)
    ax.set_yticks([])
    ax.set_xticks([-40, 0, 40], ["-40%", "0%", "40%"])
    ax.spines[["top", "right", "left"]].set_visible(False)
fig.tight_layout()
fig.suptitle("El mismo índice con tres anchos de columna", x=0.02, y=1.05, ha="left", fontweight="bold")
fig.text(0.02, -0.03, "Datos simulados: índice inventado.", color="#666666", fontsize=8)

## ---- py-guardar1 ----
fig.savefig("img/cap12-anchos-py.png", dpi=200, bbox_inches="tight")

## ---- py-filas ----
fichas = retornos.sort_values(["columna", "retorno", "anio"])  # de peor a mejor dentro de cada columna
fichas["fila"] = fichas.groupby("columna").cumcount()  # la primera ficha va en la fila 0
print(fichas[fichas["columna"] == 40].to_string(index=False))

## ---- py-coordenadas ----
an, al, hueco = 84, 38, 4  # medidas de una ficha, las del original
fichas["x"] = (fichas["columna"] + 50) // 10 * (an + hueco)
fichas["y"] = fichas["fila"] * (al + hueco)
print(fichas[fichas["anio"] == 2025].to_string(index=False))

## ---- py-esquinas ----
def esquinas(x, y, r=7):
    """x, y: esquina inferior izquierda de la ficha; r: radio."""
    t = np.linspace(0, np.pi / 2, 8)
    cx = [x + an - r, x + r, x + r, x + an - r]
    cy = [y + al - r, y + al - r, y + r, y + r]
    px = [cx[k] + r * np.cos(t + k * np.pi / 2) for k in range(4)]
    py = [cy[k] + r * np.sin(t + k * np.pi / 2) for k in range(4)]
    return np.concatenate(px), np.concatenate(py)

px, py = esquinas(0, 0)
fig, ax = plt.subplots(figsize=(7, 3.6))
ax.fill(px, py, color="#8fd07a")
ax.plot(px, py, "o", color="black", markersize=4)
ax.set_aspect("equal")
ax.set_title("Una ficha son 32 puntos, ocho por esquina", loc="left", fontweight="bold")
ax.spines[["top", "right"]].set_visible(False)

## ---- py-guardar2 ----
fig.savefig("img/cap12-ficha-py.png", dpi=200, bbox_inches="tight")

## ---- py-cuerpo ----
cuerpo = [esquinas(x, y) for x, y in zip(fichas["x"], fichas["y"])]  # los 32 puntos de cada una de las 151 fichas
print(len(cuerpo), len(cuerpo[0][0]))

## ---- py-colores ----
colores = {-50: "#a51d2d", -40: "#a51d2d", -30: "#cf3a2f", -20: "#ff5a36", -10: "#f39c4a", 0: "#cfcb5d",
           10: "#8fd07a", 20: "#54d49a", 30: "#40c8c8", 40: "#2b8fd8", 50: "#2563b8"}

def tinta(color):
    """negro o blanco, según la luminosidad del fondo."""
    rgb = [int(color[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    lin = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055)**2.4 for c in rgb]
    luz = 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]
    return "#ffffff" if luz < 0.18 else "#111111"

print({k: tinta(c) for k, c in colores.items()})

## ---- py-pintar ----
ultimo = fichas["anio"] == fichas["anio"].max()  # la ficha del último año es oscura, con borde claro
fichas["color"] = fichas["columna"].map(colores).mask(ultimo, "#111111")
fichas["borde"] = fichas["color"].mask(ultimo, "#f5f0d6")
fichas["letra"] = fichas["color"].map(tinta).mask(ultimo, "#f5f0d6")
print(fichas[["anio", "retorno", "color", "letra"]].tail(3).to_string(index=False))

## ---- py-pasos ----
fig, paneles = plt.subplots(1, 4, figsize=(9, 3.55), facecolor="black")
for paso, (ax, t) in enumerate(zip(paneles, ["1. Un punto por año", "2. Del punto a la ficha", "3. El color de la columna", "4. El año, y el último destacado"]), 1):
    for (px, py), f in zip(cuerpo, fichas.itertuples()):
        cx, cy = f.x + an / 2, f.y + al / 2
        if paso == 1:
            ax.plot(cx, cy, ".", color="#efe5bf", markersize=2)
        elif paso < 4:
            ax.fill(px, py, color="#777777" if paso == 2 else colores[f.columna], linewidth=0)
        else:
            ax.fill(px, py, facecolor=f.color, edgecolor=f.borde, linewidth=0.5)
            ax.text(cx, cy, f.anio, color=f.letra, fontsize=2.8, ha="center", va="center")
    ax.set(aspect="equal", xlim=(-10, 974), ylim=(-10, 1440))
    ax.axis("off")
    ax.set_title(t, loc="left", color="#efe5bf", fontsize=7.5)
fig.subplots_adjust(left=0.01, right=0.99, top=0.91, bottom=0.02, wspace=0.04)

## ---- py-guardar3 ----
fig.savefig("img/cap12-pasos-py.png", dpi=250, facecolor="black")

## ---- py-final ----
fig, ax = plt.subplots(figsize=(7, 11.1), facecolor="black")
for (px, py), f in zip(cuerpo, fichas.itertuples()):
    ax.fill(px, py, facecolor=f.color, edgecolor=f.borde, linewidth=1)
    ax.text(f.x + an / 2, f.y + al / 2, f.anio, color=f.letra, fontsize=7.4, fontweight="bold",
            ha="center", va="center_baseline")
for k in colores:
    ax.text((k + 50) / 10 * (an + hueco) + an / 2, -18, f"{k}%", color="#efe5bf", fontsize=9, ha="center", va="top")
ax.set(aspect="equal", xlim=(-6, 970), ylim=(-50, 1432))
ax.axis("off")
fig.subplots_adjust(left=0.02, right=0.98, top=0.9, bottom=0.045)
fig.text(0.03, 0.963, "El año promedio casi nunca ocurre", color="#ff5b32", fontsize=19, fontweight="bold")
fig.text(0.03, 0.922, "Retorno anual de un índice inventado, 1875 a 2025. El promedio es 11,1%,\ny solo 13 de 151 años quedaron a menos de 2 puntos de él", color="#efe5bf", fontsize=9.5, linespacing=1.4)
fig.text(0.03, 0.012, "Cada columna parte en el número de abajo y abarca 10 puntos; las de los extremos juntan el resto.\nDatos simulados: no corresponden a lo que pasó en esos años.", color="#b8b8b8", fontsize=7.5, linespacing=1.4)

## ---- py-guardar4 ----
fig.savefig("img/cap12-final-py.png", dpi=200, facecolor="black")
