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
    (2975, "Cuarentena"), (3090, "Actividad\ncae 14%"), (3230, "Fin de la\ncuarentena"), (3480, "Plebiscito"),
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

## ---- py-zoom ----
cerca = pd.DataFrame([  # día del hecho, y dónde va su texto
    (2830, 2705, 1.35, "Protestas"), (2925, 2790, 1.85, "Primeros casos\nen el exterior"), (2975, 2880, 2.35, "Cuarentena"), (3045, 3045, 2.45, "Primer retiro\nde ahorros"),
    (3090, 3175, 2.10, "Actividad\ncae 14%"), (3150, 3270, 1.65, "Segundo\nretiro"), (3230, 3130, 0.32, "Fin de la cuarentena\n(255 días)"), (3265, 3385, 1.42, "Informe de\nestabilidad"),
    (3380, 3325, -0.2, "Plan de\nvacunas"), (3480, 3560, 1.22, "Plebiscito\n(62%)")], columns=["dia", "x", "y", "texto"])
cerca["valor"] = [serie.loc[serie["dia"].between(d, d + 25), "media"].max() for d in cerca["dia"]]

def chocan(t):  # parejas de textos que se tapan
    w = [4.7 * max(len(l) for l in e.split("\n")) for e in t["texto"]]
    x, y = t["x"].to_numpy(), t["y"].to_numpy()
    return [(i, j) for i in range(len(t)) for j in range(i) if abs(x[i] - x[j]) < w[i] + w[j] and abs(y[i] - y[j]) < 0.3]

print(cerca["valor"].round(2).tolist(), chocan(cerca))

## ---- py-detalle ----
fig, (arriba, abajo) = plt.subplots(2, 1, figsize=(7, 5.6), height_ratios=[6, 1], facecolor="white")
for desde, hasta, color in [(2830, 2975, "#d9d9d9"), (2975, 3230, "#bdbdbd")]:
    arriba.axvspan(desde, hasta, color=color, linewidth=0)
arriba.axhline(0, color="black", linewidth=1)
arriba.plot(serie["dia"], serie["media"], color="#ffa500", linewidth=2.6)
for e in cerca.itertuples():
    arriba.annotate(e.texto, xy=(e.dia + 10, e.valor), xytext=(e.x, e.y), ha="center", va="center", fontsize=7.6,
                    linespacing=1.05, color="#333333", arrowprops=dict(arrowstyle="-|>", color="#333333", linewidth=0.9, shrinkA=1, shrinkB=3))
arriba.set(xlim=(2640, 3650), ylim=(-0.45, 2.7), yticks=[0, 1, 2])
arriba.set_xticks(anios[8:10], ["comienza el año 9", "comienza el año 10"])
abajo.plot(serie["dia"], serie["media"], color="#ffa500", linewidth=1.1)
abajo.axvspan(0, 2640, color="#8c8c8c", alpha=0.35, linewidth=0)  # un velo sobre lo que no se está mirando
abajo.axvspan(3650, 4015, color="#8c8c8c", alpha=0.35, linewidth=0)
abajo.set(xlim=(0, 4015), yticks=[])
abajo.set_xticks(anios + 182, range(1, 12))
for ax in (arriba, abajo):
    ax.spines[:].set_visible(False)
    ax.tick_params(length=0, labelsize=8, colors="#444444")
fig.subplots_adjust(left=0.045, right=0.985, top=0.885, bottom=0.095, hspace=0.18)
fig.text(0.02, 0.955, "Diez hechos en menos de dos años, y el máximo llega tras la cuarentena", fontsize=12, fontweight="bold")
fig.text(0.02, 0.918, "Acercamiento a la crisis. En gris claro, las protestas; en gris oscuro, la cuarentena", color="#666666", fontsize=8.6)
fig.text(0.02, 0.015, "Abajo, los once años completos; sin velo, el tramo ampliado. Datos y episodios simulados.", color="#666666", fontsize=7.6)

## ---- py-guardar3 ----
fig.savefig("img/cap13-detalle-py.png", dpi=200, facecolor="white")

## ---- py-otras ----
otras = pd.read_csv("datos/incertidumbre_paises.csv")
actividad = pd.read_csv("datos/actividad.csv")
actividad["dia"] = ((actividad["mes"] - 0.5) * 365 / 12).round()  # un mes se dibuja en su día del medio
serie["estrecha"] = otras["economia"].rolling(30).mean()
print(actividad["variacion"].agg(["min", "max"]).tolist(), actividad.loc[actividad["variacion"].idxmin(), "mes"])
print(serie[["media", "estrecha"]].max().round(2).tolist())

## ---- py-doble ----
fig, ax = plt.subplots(figsize=(7, 3.7))
derecho = ax.twinx()
l1, = ax.plot(serie["dia"], serie["estrecha"], color="#1f3fd6", linewidth=1.5)
l2, = ax.plot(serie["dia"], serie["media"], color="#ffa500", linewidth=1.8)
l3, = derecho.plot(actividad["dia"], actividad["variacion"], "o-", color="#1c7c2c", linewidth=1.5, markersize=2.2)
ax.axhline(0, color="black", linewidth=1)
ax.set(xlim=(0, 4015), ylim=(-3, 3))
derecho.set(ylim=(-24, 24), yticks=range(-24, 25, 6))  # 24 es 8 veces 3: así los dos ceros coinciden
derecho.tick_params(axis="y", colors="#1c7c2c", length=0, labelsize=8)
ax.tick_params(length=0, labelsize=8)
ax.set_xticks(anios + 182, [f"Año {i + 1}" for i in range(11)])
for a in (ax, derecho):
    a.spines[:].set_visible(False)
ax.legend([l1, l2, l3], ["solo noticias económicas", "índice completo", "actividad, % anual (eje derecho)"], loc="lower left", frameon=False, fontsize=8)
fig.tight_layout()
fig.suptitle("Cuando sube la incertidumbre, la actividad cae. ¿O es el eje?", x=0.02, y=1.07, ha="left", fontweight="bold", fontsize=12)
fig.text(0.02, 0.98, "Dos medidas de incertidumbre (eje izquierdo) y la variación anual de la actividad (eje derecho)", color="#666666", fontsize=8.8)
fig.text(0.02, -0.03, "Datos simulados.", color="#666666", fontsize=8)

## ---- py-guardar4 ----
fig.savefig("img/cap13-doble-py.png", dpi=200, bbox_inches="tight", facecolor="white")

## ---- py-apilado ----
fig, (arriba, abajo) = plt.subplots(2, 1, figsize=(7, 4), sharex=True)
arriba.plot(serie["dia"], serie["media"], color="#ffa500", linewidth=1.8)
abajo.bar(actividad["dia"], actividad["variacion"], width=24, color=np.where(actividad["variacion"] < 0, "#b3261e", "#1c7c2c"))
for ax, t in ((arriba, "índice completo"), (abajo, "actividad, variación anual en %")):
    ax.axhline(0, color="black", linewidth=0.8)
    ax.axvspan(2975, 3230, color="#dcdcdc", linewidth=0, zorder=0)
    ax.set_title(t, loc="left", fontsize=9)
    ax.spines[:].set_visible(False)
    ax.tick_params(length=0, labelsize=8)
abajo.set(xlim=(0, 4015))
abajo.set_xticks(anios + 182, [f"Año {i + 1}" for i in range(11)])
fig.tight_layout()
fig.suptitle("La actividad cayó durante la cuarentena y rebotó un año después", x=0.02, y=1.06, ha="left", fontweight="bold", fontsize=12)
fig.text(0.02, 0.975, "Los mismos datos, cada uno con su eje. En gris, la cuarentena", color="#666666", fontsize=8.8)
fig.text(0.02, -0.03, "Datos simulados.", color="#666666", fontsize=8)

## ---- py-guardar5 ----
fig.savefig("img/cap13-apilado-py.png", dpi=200, bbox_inches="tight", facecolor="white")

## ---- py-paises ----
paises = ["pais_1", "pais_2", "pais_3"]
print(otras[paises].mean().round(1).tolist())
base = otras.loc[otras["dia"] <= 7 * 365, paises].mean()  # los siete años tranquilos valen 100
cien = (100 * otras[paises] / base).rolling(30).mean()
print(cien.max().round(0).tolist(), (cien.idxmax() + 1).tolist())
print([int((cien.loc[2974:, p] > 200).sum()) for p in paises])

fig, ax = plt.subplots(figsize=(7, 3.9))
for p, c, t, (x, y) in zip(paises, ("#ffa500", "#1f3fd6", "#1c7c2c"), ("País 1", "País 2", "País 3"), ((3190, 335), (2600, 330), (1730, 262))):
    ax.plot(otras["dia"], cien[p], color=c, linewidth=1.7)
    ax.text(x, y, t, color="#b36b00" if c == "#ffa500" else c, fontsize=9, fontweight="bold", va="center")
ax.axhline(100, color="#666666", linestyle=":", linewidth=1)
ax.set(xlim=(0, 4015), ylim=(0, 400))
ax.set_xticks(anios + 182, [f"Año {i + 1}" for i in range(11)])
ax.tick_params(length=0, labelsize=8)
ax.grid(axis="y", color="#ececec")
ax.set_axisbelow(True)
ax.spines[:].set_visible(False)
fig.tight_layout()
fig.suptitle("La misma crisis en tres países, y en uno duró más del doble", x=0.02, y=1.07, ha="left", fontweight="bold", fontsize=12)
fig.text(0.02, 0.98, "Índice de incertidumbre de tres países inventados. El promedio de los años 1 a 7 de cada uno vale 100", color="#666666", fontsize=8.8)
fig.text(0.02, -0.03, "Media de los últimos 30 días. Datos simulados.", color="#666666", fontsize=8)

## ---- py-guardar6 ----
fig.savefig("img/cap13-paises-py.png", dpi=200, bbox_inches="tight", facecolor="white")
import json
with open("img/cap13-serie.js", "w", encoding="utf8") as o:
    o.write("window.SERIE=" + json.dumps(dict(y=[None if np.isnan(v) else round(v, 2) for v in serie["media"]],
        e=[[int(a), b.replace("\n", " ")] for a, b in sorted((eventos.set_index("dia")["texto"].to_dict() | cerca.set_index("dia")["texto"].to_dict()).items())]),
        ensure_ascii=False, separators=(",", ":")) + ";\n")
