## ---- py-datos ----
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt

serie = pd.read_csv("datos/incertidumbre.csv")
print(serie.describe().loc[["count", "mean", "min", "max"]].round(2))

## ---- py-crudo ----
anios = np.arange(11) * 365
fig, ax = plt.subplots(figsize=(7, 2.9))
ax.plot(serie["dia"], serie["indice"], color="#257de0", linewidth=0.4)
ax.set_xticks(anios + 182, [f"Año {i + 1}" for i in range(11)], fontsize=8)
ax.tick_params(axis="x", length=0)
ax.spines[["top", "right"]].set_visible(False)
fig.tight_layout()
fig.suptitle("El dato diario es un ruido con algo adentro", x=0.02, y=1.07, ha="left", fontweight="bold")
fig.text(0.02, 0.965, "Índice de incertidumbre de un país inventado, once años", color="#666666", fontsize=9)
fig.text(0.02, -0.04, "Datos simulados.", color="#666666", fontsize=8)

## ---- py-guardar0 ----
fig.savefig("img/cap13-crudo-py.png", dpi=200, bbox_inches="tight")

## ---- py-media ----
serie["media"] = serie["indice"].rolling(30).mean()
serie["centrada"] = serie["indice"].rolling(30, center=True).mean()
antes = serie.loc[serie["dia"] < 2830, "media"].max()
vuelta = serie[(serie["dia"] > 2850) & (serie["media"] < antes)]["dia"].min()
print(round(antes, 2), vuelta, round((vuelta - 2830) / 365, 1))

## ---- py-ventana ----
z = serie[serie["dia"].between(2790, 2870)]
fig, ax = plt.subplots(figsize=(7, 3.2))
ax.plot(z["dia"] - 2830, z["centrada"], color="#f47230", linewidth=2)
ax.plot(z["dia"] - 2830, z["media"], color="#257de0", linewidth=2)
ax.axvline(0, color="#191919", linestyle=":")
ax.text(1, -0.3, "empiezan las\nprotestas", fontsize=8.5, va="center")
ax.text(-2, 0.6, "centrada: usa 15 días\nque aún no ocurren", color="#b84a10", fontsize=9, ha="right", va="center")
ax.text(26, 0.4, "hacia atrás: solo\nlo que ya pasó", color="#12519b", fontsize=9, va="center")
ax.set(xlim=(-42, 48), ylim=(-0.4, 1.12), xlabel="días desde el comienzo de las protestas")
ax.spines[["top", "right"]].set_visible(False)
fig.tight_layout()
fig.suptitle("La media centrada se adelanta a la noticia", x=0.02, y=1.07, ha="left", fontweight="bold")
fig.text(0.02, 0.97, "Media de 30 días alrededor del día en que empiezan las protestas", color="#666666", fontsize=9)
fig.text(0.02, -0.03, "Datos simulados.", color="#666666", fontsize=8)

## ---- py-guardar1 ----
fig.savefig("img/cap13-ventana-py.png", dpi=200, bbox_inches="tight")

## ---- py-eventos ----
eventos = pd.DataFrame([
    (95, "Crisis\nexterna"), (840, "Reforma\ntributaria"), (960, "Elecciones"), (1290, "Nuevo\ngabinete"), (1610, "Reforma\nlaboral"),
    (1900, "Elecciones"), (2330, "Guerra\ncomercial"), (2745, "Dólar en\nmáximo"), (2830, "Protestas"),
    (2975, "Cuarentena"), (3090, "Actividad\ncae 15%"), (3230, "Fin de la\ncuarentena"), (3480, "Plebiscito"),
    (3710, "Guerra en\nel exterior")], columns=["dia", "texto"])
eventos["valor"] = [serie.loc[serie["dia"].between(d, d + 45), "media"].max() for d in eventos["dia"]]
print(eventos[["dia", "valor"]].round(2).T.to_string(header=False))

## ---- py-pisos ----
def asignar_pisos(dia, ancho):
    piso = []
    for i, (d, w) in enumerate(zip(dia, ancho)):
        choca = [piso[j] for j in range(i) if dia[j] > d - w]
        piso.append(1 + max(choca) if choca else 0)
    return piso

ancho = np.array([36 * max(len(x) for x in t.split("\n")) for t in eventos["texto"]])
izq = (eventos["dia"] < 3000).to_numpy()
d = eventos["dia"].to_numpy()
eventos["piso"] = 0
eventos.loc[izq, "piso"] = asignar_pisos(d[izq], ancho[izq])
eventos.loc[~izq, "piso"] = asignar_pisos(-d[~izq][::-1], ancho[~izq][::-1])[::-1]
print(eventos["piso"].tolist())

## ---- py-final ----
fig, ax = plt.subplots(figsize=(7, 5.4), facecolor="#0b0d11")
ax.set_facecolor("#0b0d11")
altura = 2.5 + 0.42 * eventos["piso"]
for desde, hasta, color, t in [(2830, 2975, "#5a5f69", "protestas"), (2975, 3230, "#3a3e46", "cuarentena")]:
    ax.axvspan(desde, hasta, ymax=2.8 / (altura.max() + 0.85), color=color, alpha=0.75, linewidth=0)
for y in (0, 1, 2):
    ax.axhline(y, color="#ffffff", alpha=0.35 if y == 0 else 0.1, linewidth=0.7)
ax.vlines(eventos["dia"], -0.6, altura + 0.15, color="#9aa0aa", linestyle=":", linewidth=0.8)
ax.plot(serie["dia"], serie["media"], color="#ffb000", linewidth=1.5)
for e, h, i in zip(eventos.itertuples(), altura, izq):
    ax.text(e.dia + (-12 if i else 12), h, e.texto, color="#f2f2f2", fontsize=7.6, linespacing=1.05,
            ha="right" if i else "left", va="center")
    ax.annotate("", xy=(e.dia + 18, e.valor + 0.05), xytext=(e.dia, h + 0.15),
                arrowprops=dict(arrowstyle="-|>", color="#d8d8d8", linewidth=0.7, shrinkA=0, shrinkB=0))
ax.set(xlim=(-260, 4120), ylim=(-0.6, altura.max() + 0.25))
ax.set_yticks([0, 1, 2])
ax.set_xticks(anios + 182, [f"Año {i + 1}" for i in range(11)])
ax.tick_params(colors="#b8b8b8", length=0, labelsize=8)
ax.spines[:].set_visible(False)
fig.subplots_adjust(left=0.045, right=0.99, top=0.88, bottom=0.1)
fig.text(0.025, 0.95, "Desde las protestas, la incertidumbre tardó más de dos años en calmarse", color="#ffb000", fontsize=11.6, fontweight="bold")
fig.text(0.025, 0.91, "Índice diario de un país inventado, media de los últimos 30 días. En los años tranquilos ronda el cero", color="#b8b8b8", fontsize=8.3)
fig.text(0.025, 0.022, "Datos y episodios simulados, con la forma del índice de Becerra y Sagner (2023) para Chile.", color="#b8b8b8", fontsize=7.6)

## ---- py-guardar2 ----
fig.savefig("img/cap13-final-py.png", dpi=200, facecolor=fig.get_facecolor())
