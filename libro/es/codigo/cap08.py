## ---- py-datos ----
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from scipy import stats

todos = pd.read_csv("datos/co2_pib.csv")
paises = todos[todos["anio"] == 2022].set_index("iso")
print(len(paises))
print(paises.loc[["CHL", "IND", "USA"]].to_string())

## ---- py-primero ----
fig, ax = plt.subplots(figsize=(6, 3.6))
ax.scatter(paises["pib_pc"], paises["co2_pc"])
b, a = np.polyfit(paises["pib_pc"], paises["co2_pc"], 1)
ax.axline((0, a), slope=b)

## ---- py-guardar1 ----
fig.savefig("img/cap08-primero-py.png", dpi=200, bbox_inches="tight")

## ---- py-modelo ----
x, y = np.log(paises["pib_pc"]), np.log(paises["co2_pc"])
modelo = stats.linregress(x, y)
t = stats.t.ppf(0.975, len(x) - 2)
print(round(modelo.slope, 2), "[", round(modelo.slope - t * modelo.stderr, 2), ",",
      round(modelo.slope + t * modelo.stderr, 2), "]  R2 =", round(modelo.rvalue**2, 2))

## ---- py-circulos ----
circulos = paises.loc[["CHL", "BRA", "IND"], "poblacion"]
k = circulos / circulos.max()
print((1 / k).round(1).to_dict())

fig, axs = plt.subplots(1, 2, figsize=(7, 2.7))
for ax, radio, sub in [(axs[0], k, "El radio según el dato (mal)"), (axs[1], np.sqrt(k), "El área según el dato (bien)")]:
    for r, cx, nombre in zip(radio, [0.15, 0.75, 2.1], ["Chile", "Brasil", "India"]):
        ax.add_patch(plt.Circle((cx, r), r, facecolor="#7bb0ed", edgecolor="#12519b", linewidth=0.6))
        ax.text(cx, -0.22, nombre, ha="center", fontsize=9.5)
    ax.set(xlim=(-0.2, 3.15), ylim=(-0.3, 2.05), aspect="equal")
    ax.set_title(sub, fontsize=10)
    ax.axis("off")
fig.tight_layout()

def titulo(fig, titulo, sub, nota):
    h = fig.get_figheight()
    fig.suptitle(titulo, x=0.02, y=1 + 0.45 / h, ha="left", fontweight="bold")
    fig.text(0.02, 1 + 0.1 / h, sub, color="#666666", fontsize=9.5)
    fig.text(0.02, -0.02, nota, color="#666666", fontsize=8, va="top")

titulo(fig, "Radio o área: la misma población, dos impresiones", "Población de Chile, Brasil e India en 2022", "Fuentes: Global Carbon Project y Maddison Project, vía Our World in Data.")

## ---- py-guardar2 ----
fig.savefig("img/cap08-circulos-py.png", dpi=200, bbox_inches="tight")

## ---- py-bandas ----
nuevos = np.log(np.geomspace(650, 135000, 100))

def curva(x0):
    n, s = len(x), np.std(y - modelo.intercept - modelo.slope * x) * np.sqrt(len(x) / (len(x) - 2))
    h = 1 / n + (x0 - x.mean())**2 / ((x - x.mean())**2).sum()
    media = modelo.intercept + modelo.slope * x0
    return media, t * s * np.sqrt(h), t * s * np.sqrt(1 + h)

m, e, ep = curva(np.log(22929))
print(np.exp([m, m - ep, m + ep]).round(1))

def limpiar(ax):
    ax.set_xscale("log")
    ax.set_yscale("log")
    ax.set_xticks([1000, 3000, 10000, 30000, 100000], [f"{v:,}".replace(",", ".") for v in [1000, 3000, 10000, 30000, 100000]])
    ax.set_yticks([0.1, 0.3, 1, 3, 10, 30], ["0,1", "0,3", "1", "3", "10", "30"])
    ax.minorticks_off()
    ax.grid(color="#ebebeb")
    ax.set_axisbelow(True)
    ax.spines[:].set_visible(False)
    ax.tick_params(length=0, labelsize=9)
    ax.set_xlabel("PIB per cápita, dólares internacionales de 2011", color="#666666", fontsize=9)
    ax.set_ylabel("CO₂ por persona, toneladas", color="#666666", fontsize=9)

m, e, ep = curva(nuevos)
fig, ax = plt.subplots(figsize=(7, 4))
ax.fill_between(np.exp(nuevos), np.exp(m - ep), np.exp(m + ep), color="#e9f2fd")
ax.fill_between(np.exp(nuevos), np.exp(m - e), np.exp(m + e), color="#7bb0ed")
ax.scatter(paises["pib_pc"], paises["co2_pc"], color="#666666", s=6)
ax.plot(np.exp(nuevos), np.exp(m), color="#12519b")
ax.text(800, 3.6, "dónde cae un país", color="#666666")
ax.text(800, 0.026, "dónde está la línea", color="#12519b")
ax.plot([1000, 1000], [0.037, 0.15], color="#12519b", linewidth=0.8)
limpiar(ax)
fig.tight_layout()
titulo(fig, "Dos bandas para dos preguntas", "CO₂ por persona y PIB per cápita, 164 países, 2022. Bandas de 95%", "Fuentes: Global Carbon Project y Maddison Project, vía Our World in Data.")

## ---- py-guardar3 ----
fig.savefig("img/cap08-bandas-py.png", dpi=200, bbox_inches="tight")

## ---- py-influye ----
error = y - modelo.intercept - modelo.slope * x
h = 1 / len(x) + (x - x.mean())**2 / ((x - x.mean())**2).sum()
influye = error**2 * h / (1 - h)**2
print(influye.sort_values(ascending=False).index[:5].to_list())

## ---- py-sendas ----
sendas = {"USA": ("Estados Unidos", 35000, 20.3, "right"), "GBR": ("Reino Unido", 26200, 12.3, "center"),
          "SWE": ("Suecia", 50000, 3.0, "left"), "CHL": ("Chile", 24500, 3.6, "left"),
          "CHN": ("China", 13500, 9.8, "right"), "IND": ("India", 8000, 1.9, "left")}
fig, ax = plt.subplots(figsize=(7, 3.9))
for iso, (nombre, cx, cy, h) in sendas.items():
    d = todos[todos["iso"] == iso]
    ax.plot(d["pib_pc"], d["co2_pc"], marker="o", markersize=2, linewidth=1.2, color="#257de0")
    ax.scatter(d["pib_pc"].iloc[-1], d["co2_pc"].iloc[-1], color="#f47230", s=40, zorder=3)
    ax.text(cx, cy, nombre, ha=h, va="center", fontweight="bold", fontsize=9.5)
limpiar(ax)
ax.set_xlim(1700, 75000)
ax.set_ylim(0.6, 26)
fig.tight_layout()
titulo(fig, "Crecer no siempre fue emitir más", "De 1990 a 2022, cada punto es un año. El círculo marca 2022", "Fuentes: Global Carbon Project y Maddison Project, vía Our World in Data.")

## ---- py-guardar4 ----
fig.savefig("img/cap08-sendas-py.png", dpi=200, bbox_inches="tight")

## ---- py-final ----
rotulos = [("Chile", 23500, 3.2), ("China", 18900, 19), ("India", 7350, 4.3), ("Estados Unidos", 60000, 24),
           ("Francia", 43000, 3.5), ("Qatar", 118000, 47), ("Sudáfrica", 10500, 9.4), ("Suiza", 70000, 3.1),
           ("Corea del Norte", 1540, 3), ("Nigeria", 5100, 0.37)]
d = paises.sort_values("poblacion", ascending=False)
fig, ax = plt.subplots(figsize=(7.2, 4.8))
ax.fill_between(np.exp(nuevos), np.exp(m - e), np.exp(m + e), color="#e3e6ea")
ax.plot(np.exp(nuevos), np.exp(m), color="#666666", linewidth=1)
ax.scatter(d["pib_pc"], d["co2_pc"], s=2200 * d["poblacion"] / d["poblacion"].max(), alpha=0.8,
           color=np.where(d.index == "CHL", "#f47230", "#257de0"), edgecolor="white", linewidth=0.7)
for nombre, cx, cy in rotulos:
    ax.text(cx, cy, nombre, ha="center", va="center", fontsize=9.5,
            fontweight="bold" if nombre == "Chile" else "normal")
limpiar(ax)
fig.tight_layout()
titulo(fig, "Los países más ricos emiten más, con diferencias enormes", "CO₂ por persona y PIB per cápita en 2022. El área del círculo es la población", "Escalas logarítmicas. Emisiones dentro del territorio, sin cambio de uso de suelo.\nFuentes: Global Carbon Project y Maddison Project, vía Our World in Data.")

## ---- py-guardar5 ----
fig.savefig("img/cap08-final-py.png", dpi=200, bbox_inches="tight")
