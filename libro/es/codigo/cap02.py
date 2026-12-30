## ---- py-datos ----
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from matplotlib.colors import LinearSegmentedColormap, to_hex, to_rgb

bancos = pd.DataFrame({"banco": [f"Banco {i}" for i in range(1, 6)], "cuota": [20, 23, 17, 21, 19]})
print(bancos)

## ---- py-primero ----
fig, ax = plt.subplots(figsize=(6, 3.6))
ax.pie(bancos["cuota"])
ax.legend(bancos["banco"], loc="center left", bbox_to_anchor=(1, 0.5))

## ---- py-guardar1 ----
fig.savefig("img/cap02-primero-py.png", dpi=200, bbox_inches="tight")

## ---- py-cortado ----
bancos = bancos.sort_values("cuota", ascending=False)  # de mayor a menor

def barras(ax, titulo):
    ax.bar(bancos["banco"], bancos["cuota"], color="#257de0", width=0.7)
    ax.set_title(titulo, fontsize=11)
    ax.spines[["top", "right", "left"]].set_visible(False)
    ax.tick_params(length=0, labelsize=7.5)

fig, (izq, der) = plt.subplots(1, 2, figsize=(7, 3.4))
barras(izq, "El eje parte en 16")
izq.set_ylim(16, 24)
barras(der, "El eje parte en 0")

## ---- py-guardar2 ----
fig.savefig("img/cap02-cortado-py.png", dpi=200, bbox_inches="tight")

## ---- py-colores ----
def a_lineal(x):
    return np.where(x <= 0.04045, x / 12.92, ((x + 0.055) / 1.055) ** 2.4)

def a_pantalla(x):
    x = np.clip(x, 0, 1)
    return np.where(x <= 0.0031308, 12.92 * x, 1.055 * x ** (1 / 2.4) - 0.055)

def aplicar(colores, matriz):  # última dimensión: rojo, verde, azul
    return a_pantalla(a_lineal(np.asarray(colores)) @ matriz.T)

a_gris = np.tile([0.2126, 0.7152, 0.0722], (3, 1))
deutan = np.array([[0.367322, 0.860646, -0.227968],
                   [0.280085, 0.672501, 0.047413],
                   [-0.011820, 0.042940, 0.968881]])

rojo_verde = [to_rgb("#d62728"), to_rgb("#2ca02c")]
print([to_hex(c) for c in aplicar(rojo_verde, deutan)])  # rojo y verde, vistos con deuteranopía

## ---- py-mapa ----
x, y = np.meshgrid(np.arange(1, 25), np.arange(1, 13))
z = np.exp(-((x - 12.5) ** 2 / 90 + (y - 6.5) ** 2 / 25))

def pintar(paleta):
    return LinearSegmentedColormap.from_list("", paleta)(z)[..., :3]

arcoiris = pintar(["#00007f", "#0000ff", "#00ffff", "#ffff00", "#ff0000", "#7f0000"])
un_tono = pintar(["#eef5fd", "#7bb0ed", "#12519b"])

paneles = [(arcoiris, "Arcoíris"), (un_tono, "Un solo tono"),
           (aplicar(arcoiris, a_gris), "Arcoíris, en gris"),
           (aplicar(un_tono, a_gris), "Un solo tono, en gris")]
fig, axs = plt.subplots(2, 2, figsize=(7, 4.3))
for ax, (imagen, titulo) in zip(axs.flat, paneles):
    ax.imshow(imagen)
    ax.set_title(titulo, loc="left", fontsize=10)
    ax.axis("off")
fig.tight_layout()

## ---- py-guardar3 ----
fig.savefig("img/cap02-mapa-py.png", dpi=200, bbox_inches="tight")

## ---- py-daltonismo ----
meses = np.arange(1, 13)
azul_naranja = [to_rgb("#257de0"), to_rgb("#f47230")]

paneles = [(rojo_verde, "Rojo y verde"), (azul_naranja, "Azul y naranja"),
           (aplicar(rojo_verde, deutan), "Rojo y verde, con deuteranopía"),
           (aplicar(azul_naranja, deutan), "Azul y naranja, con deuteranopía")]
fig, axs = plt.subplots(2, 2, figsize=(7, 4.3))
for ax, (colores, titulo) in zip(axs.flat, paneles):
    ax.plot(meses, 3 + 0.25 * meses, color=colores[0], linewidth=3)
    ax.plot(meses, 6 - 0.2 * meses, color=colores[1], linewidth=3)
    ax.set_title(titulo, loc="left", fontsize=10)
    ax.set_xticks([])
    ax.set_yticks([])
    ax.spines[["top", "right"]].set_visible(False)
fig.tight_layout()

## ---- py-guardar4 ----
fig.savefig("img/cap02-daltonismo-py.png", dpi=200, bbox_inches="tight")

## ---- py-final ----
fig, ((angulo, area), (color, largo)) = plt.subplots(2, 2, figsize=(7, 5.4))
bancos = bancos.sort_values("banco")  # en el orden de su número, para no dar pistas
nombres, valores = list("12345"), bancos["cuota"].to_numpy()

angulo.pie(valores, labels=nombres, labeldistance=0.6, startangle=90,
           counterclock=False, colors=["#257de0"],
           wedgeprops={"edgecolor": "white", "linewidth": 2}, textprops={"color": "white"})
area.scatter(range(5), [0] * 5, s=38 * valores, color="#257de0")  # s es el área, no el radio
area.set_xlim(-0.7, 4.7)

azules = LinearSegmentedColormap.from_list("", ["#a8cbf4", "#12519b"])
color.bar(range(5), 1, color=azules((valores - 15) / 10), width=0.92)
color.set_ylim(-0.6, 1.6)

largo.bar(range(5), valores, color="#257de0", width=0.7)
for i, nombre in enumerate(nombres):
    area.text(i, 0, nombre, color="white", ha="center", va="center")
    color.text(i, -0.12, nombre, ha="center", va="top")
    largo.text(i, -1, nombre, ha="center", va="top")
largo.set_ylim(-3, 26)

for ax, titulo in zip((color, largo, area, angulo),
                      ("Color", "Largo", "Área", "Ángulo")):
    ax.set_title(titulo, fontsize=11)
    ax.axis("off")
fig.suptitle("Las mismas cinco cifras: en las barras el orden se ve, en las otras se busca", x=0.05, y=1.02, ha="left", fontweight="bold")
fig.text(0.05, 0.955, "Cuota de mercado de los bancos 1 a 5 (%), dibujada de cuatro maneras", color="#666666", fontsize=9.5)
fig.text(0.05, 0.03, "Datos simulados. De mayor a menor: Banco 2 23, Banco 4 21, Banco 1 20, Banco 5 19, Banco 3 17.", color="#666666", fontsize=8)

## ---- py-guardar5 ----
fig.savefig("img/cap02-final-py.png", dpi=200, bbox_inches="tight")
