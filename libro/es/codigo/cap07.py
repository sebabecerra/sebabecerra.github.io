## ---- py-datos ----
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import matplotlib.dates as mdates

crudo = pd.read_csv("datos/monedas_petroleo.csv", parse_dates=["fecha"], index_col="fecha")
nombres = {
    "BRENT": "Petróleo Brent", "BRL": "Real brasileño", "MXN": "Peso mexicano",
    "EUR": "Euro", "JPY": "Yen japonés", "CNY": "Yuan chino",
    "ZAR": "Rand sudafricano", "CAD": "Dólar canadiense", "NOK": "Corona noruega"}
print(crudo.tail(2))

## ---- py-primero ----
fig, ax = plt.subplots(figsize=(6, 3.4))
ax.plot(crudo, label=crudo.columns)
ax.legend()

## ---- py-guardar1 ----
fig.savefig("img/cap07-primero-py.png", dpi=200, bbox_inches="tight")

## ---- py-invertir ----
monedas = [c for c in crudo.columns if c != "BRENT"]
en_dolares = crudo.copy()
en_dolares[monedas] = 1 / crudo[monedas]

def base100(d, base):
    return 100 * d / d.loc[pd.Timestamp(base)]

print(base100(en_dolares, "2025-12-31").tail(1).round(1))

## ---- py-partidas ----
partidas = ["2024-12-31", "2025-12-22", "2025-12-31", "2026-04-07"]
gana = pd.DataFrame({b: base100(en_dolares, b).iloc[-1] - 100 for b in partidas})
print(gana.round(1))

## ---- py-doble ----
def limpiar(ax):
    ax.spines[["top", "right", "left"]].set_visible(False)
    ax.tick_params(length=0, labelsize=9)
    ax.grid(axis="y", color="#e6e6e6")
    ax.set_axisbelow(True)

def titulo(fig, titulo, sub, nota):
    h = fig.get_figheight()
    fig.suptitle(titulo, x=0.02, y=1 + 0.45 / h, ha="left", fontweight="bold")
    fig.text(0.02, 1 + 0.1 / h, sub, color="#666666", fontsize=9.5)
    fig.text(0.02, -0.01, nota, color="#666666", fontsize=8, va="top")

d = en_dolares.loc["2025-12-31":]
fig, axs = plt.subplots(1, 2, figsize=(7, 3))
for ax, piso, techo, sub in [(axs[0], 9.6, 11.1, '"Van de la mano"'), (axs[1], 0, 12, '"No tienen nada que ver"')]:
    ax.plot(d["BRENT"], color="#257de0")
    ax.set_ylim(50, 150)
    limpiar(ax)
    ax.set_title(sub, loc="left", fontsize=11, fontweight="bold")
    ax2 = ax.twinx()
    ax2.plot(100 * d["NOK"], color="#f47230")
    ax2.set_ylim(piso, techo)
    ax2.spines[:].set_visible(False)
    ax2.tick_params(length=0, labelsize=9)
    ax.xaxis.set_major_locator(mdates.MonthLocator([1, 5, 9]))
    ax.xaxis.set_major_formatter(mdates.DateFormatter("%m/%y"))
fig.tight_layout(w_pad=2)
titulo(fig, "Los mismos datos, dos ejes derechos distintos", "Brent (azul, izquierda) y centavos de dólar por corona noruega (naranjo, derecha)", "Datos diarios al 22 de diciembre de 2026. Fuentes: Reserva Federal (H.10) y EIA.")

print("niveles", round(d["BRENT"].corr(d["NOK"]), 2))
print("cambios", round(np.log(d["BRENT"]).diff().corr(np.log(d["NOK"]).diff()), 2))

## ---- py-guardar2 ----
fig.savefig("img/cap07-doble-py.png", dpi=200, bbox_inches="tight")

## ---- py-fechas ----
ranking = 100 * en_dolares[monedas].iloc[-1] / en_dolares[monedas] - 100
print(ranking.iloc[:-1].idxmax(axis=1).value_counts())

colores = {"CNY": "#257de0", "BRL": "#f47230"}
fig, ax = plt.subplots(figsize=(7, 3.4))
ax.plot(ranking.drop(columns=list(colores)), color="#d5d9de", linewidth=1)
for c, k in colores.items():
    ax.plot(ranking[c], color=k, linewidth=1.6, label=nombres[c])
ax.axhline(0, color="#666666", linewidth=1)
ax.legend(loc="lower left", bbox_to_anchor=(-0.02, 0.98), ncols=4, frameon=False, fontsize=9)
ax.xaxis.set_major_locator(mdates.MonthLocator([1, 7]))
ax.xaxis.set_major_formatter(mdates.DateFormatter("%m/%Y"))
limpiar(ax)
fig.tight_layout()
titulo(fig, "El real sube 9% o baja 9%, según desde cuándo lo mires", "Ganancia frente al dólar hasta el 22 de diciembre de 2026, según la fecha de partida, %", "Datos diarios al 22 de diciembre de 2026. Fuente: Reserva Federal, publicación H.10.")

## ---- py-guardar3 ----
fig.savefig("img/cap07-fechas-py.png", dpi=200, bbox_inches="tight")

## ---- py-escala ----
indice = base100(en_dolares, "2025-12-31").loc["2025-12-31":]
fig, axs = plt.subplots(1, 3, figsize=(7, 2.5), sharey=True)
for ax, c in zip(axs, ["EUR", "BRENT", "BRL"]):
    ax.axhline(100, color="#666666", linewidth=1)
    ax.plot(indice[c], color="#257de0")
    ax.set_title(nombres[c], fontsize=10)
    ax.xaxis.set_major_locator(mdates.MonthLocator([1, 7]))
    ax.xaxis.set_major_formatter(mdates.DateFormatter("%m/%y"))
    limpiar(ax)
fig.tight_layout()
titulo(fig, "El petróleo se movió en otra liga", "31 de diciembre de 2025 = 100, misma escala en los tres paneles", "Datos diarios al 22 de diciembre de 2026. Fuentes: Reserva Federal (H.10) y EIA.")

## ---- py-guardar4 ----
fig.savefig("img/cap07-escala-py.png", dpi=200, bbox_inches="tight")

## ---- py-final ----
orden = indice[monedas].iloc[-1].sort_values(ascending=False).index
fig, axs = plt.subplots(2, 4, figsize=(7.4, 3.9), sharex=True, sharey=True)
for ax, c in zip(axs.flat, orden):
    ax.plot(indice[monedas], color="#d5d9de", linewidth=0.5)
    ax.axhline(100, color="#666666", linewidth=0.8)
    ax.plot(indice[c], color="#257de0", linewidth=1.6)
    ultimo = indice[c].iloc[-1]
    ax.scatter(indice.index[-1], ultimo, color="#f47230", s=16, zorder=3)
    ax.text(indice.index[-1], 87, f"{ultimo - 100:+.1f}%".replace(".", ","), ha="right", fontweight="bold", fontsize=9.5)
    ax.set_ylim(86, 113)
    ax.set_title(nombres[c], loc="left", fontsize=9.5)
    ax.xaxis.set_major_locator(mdates.MonthLocator([1, 7]))
    ax.xaxis.set_major_formatter(mdates.DateFormatter("%m/%y"))
    limpiar(ax)
fig.tight_layout()
titulo(fig, "En 2026 casi todas estas monedas perdieron frente al dólar", "Valor de cada moneda en dólares, 31 de diciembre de 2025 = 100. En gris, las otras siete", "Datos diarios al 22 de diciembre de 2026. Fuente: Reserva Federal, publicación H.10.")

## ---- py-guardar5 ----
fig.savefig("img/cap07-final-py.png", dpi=200, bbox_inches="tight")
