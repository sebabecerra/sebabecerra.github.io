## ---- py-datos ----
import pandas as pd
import matplotlib.pyplot as plt

liga = pd.read_csv("datos/liga_2026.csv")
print(liga.head(4))

## ---- py-primero ----
alfabetico = liga.sort_values("equipo")

fig, ax = plt.subplots(figsize=(7, 3.8))
ax.bar(alfabetico["equipo"], alfabetico["puntos"])

## ---- py-guardar1 ----
fig.savefig("img/cap01-primero-py.png", dpi=200, bbox_inches="tight")

## ---- py-neutro ----
def ranking(colores, titulo, bajada="", negrita="normal"):
    fig, ax = plt.subplots(figsize=(7, 5))
    fig.subplots_adjust(left=0.29, right=0.98, top=0.88, bottom=0.07)
    barras = ax.barh(liga["equipo"], liga["puntos"], color=colores, height=0.72)
    ax.bar_label(barras, padding=4, fontsize=9)
    ax.invert_yaxis()  # el primero arriba
    ax.set_xlim(0, 70)
    ax.set_xticks([])
    ax.tick_params(length=0)
    ax.spines[:].set_visible(False)
    fig.suptitle(titulo, x=0.02, ha="left", fontweight=negrita)
    fig.text(0.02, 0.905, bajada, color="#666666", fontsize=9.5)
    fig.text(0.02, 0.02, "Fuente: Liga de Primera de Chile 2026, tabla final. Puntos en 30 partidos.", color="#666666", fontsize=7.5)
    return fig, ax

fig, ax = ranking("#8fa3b8", "Puntos por equipo, Liga de Primera 2026")

## ---- py-guardar2 ----
fig.savefig("img/cap01-neutro-py.png", dpi=200, bbox_inches="tight")

## ---- py-funcion ----
def resaltar(destacados, titulo, bajada):
    colores = [destacados.get(e, "#d5d9de") for e in liga["equipo"]]
    return ranking(colores, titulo, bajada, negrita="bold")

## ---- py-lideres ----
lideres = ["Colo Colo", "Universidad de Chile", "Universidad Católica"]

fig, ax = resaltar(
    dict.fromkeys(lideres, "#257de0"),
    "Tres equipos jugaron otro campeonato",
    "El tercero sacó 11 puntos al cuarto, lo mismo que separa al cuarto del 15.º",
)

## ---- py-guardar3 ----
fig.savefig("img/cap01-lideres-py.png", dpi=200, bbox_inches="tight")

## ---- py-final ----
fig, ax = resaltar(
    {"Cobresal": "#257de0", "Unión La Calera": "#f47230"},
    "Unión La Calera descendió con los mismos puntos que Cobresal",
    "Ambos terminaron con 33. Los separó la diferencia de goles",
)
ax.text(38, "Cobresal", "se salva, diferencia de −11", va="center", fontsize=9.5)
ax.text(38, "Unión La Calera", "desciende, diferencia de −16", va="center", fontsize=9.5, fontweight="bold")

## ---- py-guardar4 ----
fig.savefig("img/cap01-final-py.png", dpi=200, bbox_inches="tight")

## ---- py-eje ----
extremos = liga.iloc[[0, -1]]
fig, axs = plt.subplots(1, 2, figsize=(7.6, 1.9), sharey=True)
for ax, desde in zip(axs, [0, 25]):
    barras = ax.barh(extremos["equipo"], extremos["puntos"], color="#257de0", height=0.55)
    ax.bar_label(barras, padding=4)
    ax.set_xlim(desde, desde + (65 - desde) * 1.2)
    ax.set_xticks([desde, 65])
    ax.set_title(f"El eje parte en {desde}", loc="left", fontsize=11, fontweight="bold")
    ax.spines[["top", "right", "left"]].set_visible(False)
    ax.tick_params(length=0)
axs[0].invert_yaxis()

## ---- py-guardar5 ----
fig.savefig("img/cap01-eje-py.png", dpi=200, bbox_inches="tight")
