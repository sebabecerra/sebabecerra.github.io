## ---- py-datos ----
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt

esi = pd.read_csv("datos/ingresos_2025.csv")
print(esi.dtypes, len(esi))

def media(g):  # cada fila representa a varias personas
    return np.average(g["ingreso"], weights=g["factor"])

grupos = esi.groupby("sexo")
promedios = pd.DataFrame({"personas": grupos["factor"].sum(),
                          "promedio": grupos[["ingreso", "factor"]].apply(media)})
print(promedios.round())

## ---- py-primero ----
fig, ax = plt.subplots(figsize=(6, 3.4))
ax.bar(promedios.index, promedios["promedio"])

## ---- py-guardar1 ----
fig.savefig("img/cap03-primero-py.png", dpi=200, bbox_inches="tight")

## ---- py-serie ----
def limpiar(ax, titulo, sub, nota, y0=-0.13):
    ax.spines[["top", "right", "left"]].set_visible(False)
    ax.tick_params(length=0)
    ax.set_title(titulo + "\n", loc="left", fontweight="bold", fontsize=12)
    ax.text(0, 1.03, sub, transform=ax.transAxes, color="#666666", fontsize=9.5)
    ax.text(0, y0, nota, transform=ax.transAxes, color="#666666", fontsize=8, va="top")

serie = pd.DataFrame({  # promedios oficiales del INE
    "mujeres": [499376, 506651, 551327, 586178, 633334, 704953, 756715, 832566],
    "hombres": [685008, 704274, 692289, 749046, 850412, 919574, 1001510, 1062864],
}, index=range(2018, 2026))
brecha = 100 * (serie["mujeres"] / serie["hombres"] - 1)

fig, ax = plt.subplots(figsize=(7, 3.3))
ax.plot(brecha, color="#f47230", linewidth=2, marker="o")
for x, y in brecha.items():
    ax.text(x, y + (1.4 if x > 2019 else -3), f"{y:.1f}".replace(".", ","), ha="center", fontsize=9)
ax.set_ylim(-32, 0)
ax.grid(axis="y", color="#e6e6e6")
limpiar(ax, "La brecha bajó desde 2018, aunque no todos los años", "Ingreso promedio de las mujeres respecto del de los hombres, diferencia en %", "Fuente: INE, Encuesta Suplementaria de Ingresos 2018 a 2025.")

## ---- py-guardar2 ----
fig.savefig("img/cap03-serie-py.png", dpi=200, bbox_inches="tight")

## ---- py-orden ----
hora = esi[(esi["asalariado"] == 1) & (esi["educacion"] != "No clasificada")].assign(
    pesos=lambda d: d["ingreso"] * d["factor"],
    horas=lambda d: d["horas_mes"] * d["factor"])
hora = hora.groupby(["educacion", "sexo"])[["pesos", "horas"]].sum()
hora = (hora["pesos"] / hora["horas"]).unstack()
hora["brecha"] = 100 * (hora["Mujer"] / hora["Hombre"] - 1)
hora = hora.sort_values("brecha", ascending=False)

fig, ax = plt.subplots(figsize=(7, 3.6))
ax.hlines(hora.index, hora["Mujer"], hora["Hombre"], color="#d5d9de", linewidth=5, zorder=1)
ax.scatter(hora["Mujer"], hora.index, color="#f47230", s=60, zorder=2)
ax.scatter(hora["Hombre"], hora.index, color="#257de0", s=60, zorder=2)
for x, k, y in zip(hora["Hombre"], hora.index, hora["brecha"]):
    ax.text(x + 400, k, f"{y:.1f}".replace(".", ","), va="center", fontsize=9.5)
ax.text(14200, 5.35, "Mujeres", ha="center")
ax.text(18550, 5.35, "Hombres", ha="center")
ax.set_xlim(0, 21000)
ax.set_ylim(-0.5, 5.8)
ax.xaxis.set_major_formatter(lambda x, _: f"${x:,.0f}".replace(",", "."))
limpiar(ax, "A más educación, mayor brecha por hora", "Ingreso por hora de personas asalariadas, en pesos, y brecha en %, 2025", "Fuente: elaboración propia a partir de la base de datos de la Encuesta Suplementaria de Ingresos 2025 (INE).")

## ---- py-guardar3 ----
fig.savefig("img/cap03-orden-py.png", dpi=200, bbox_inches="tight")

## ---- py-distribucion ----
def cuantil(x, peso, p):  # percentil con factor de expansión
    orden = np.argsort(x.to_numpy(), kind="stable")
    x, peso = x.to_numpy()[orden], peso.to_numpy()[orden]
    acum = peso.cumsum() - peso / 2
    return np.interp(p, acum / peso.sum(), x)

fig, axs = plt.subplots(2, 1, figsize=(7, 4.6), sharex=True, sharey=True)
for ax, quien, color in zip(axs, ["Hombre", "Mujer"], ["#257de0", "#f47230"]):
    d = esi[esi["sexo"] == quien]
    tramo = np.minimum(d["ingreso"] // 200_000, 15)
    parte = 100 * d["factor"].groupby(tramo).sum() / d["factor"].sum()
    mediana = cuantil(d["ingreso"], d["factor"], 0.5) / 1e6
    promedio = media(d) / 1e6
    print(quien, round(promedio, 3), round(mediana, 3))
    ax.bar(parte.index * 0.2 + 0.1, parte, width=0.18, color=color)
    ax.axvline(mediana, color="#191919")
    ax.axvline(promedio, color="#191919", linestyle="--")
    ax.text(mediana - 0.03, 26, "Mediana", ha="right", fontsize=9)
    ax.text(promedio + 0.03, 26, "Promedio", fontsize=9)
    ax.text(3.2, 26, quien, ha="right", fontweight="bold")
    ax.spines[["top", "right", "left"]].set_visible(False)
    ax.tick_params(length=0)
axs[1].set_xticks([0, 0.5, 1, 1.5, 2, 2.5, 3.1], ["0", "0,5", "1", "1,5", "2", "2,5", "3 o más"])
fig.suptitle("El promedio queda lejos de la persona del medio", x=0.08, y=1.04, ha="left", fontweight="bold")
fig.text(0.08, 0.96, "% de personas ocupadas por tramo de ingreso mensual neto, en millones de pesos, 2025", color="#666666", fontsize=9.5)
fig.text(0.08, 0.02, "Fuente: elaboración propia a partir de la base de datos de la Encuesta Suplementaria de Ingresos 2025 (INE).", color="#666666", fontsize=8, va="top")

## ---- py-guardar4 ----
fig.savefig("img/cap03-distribucion-py.png", dpi=200, bbox_inches="tight")

## ---- py-partes ----
jornadas = ["Hasta 30 horas", "31 a 40", "41 a 45", "Más de 45"]
jornada = pd.cut(esi["horas_semana"], [0, 30, 40, 45, 168], labels=jornadas)
partes = esi.groupby(["sexo", jornada], observed=True)["factor"].sum().unstack()
partes = 100 * partes.div(partes.sum(axis=1), axis=0)

fig, ax = plt.subplots(figsize=(7, 2.2))
izq = np.zeros(2)
for nombre, color in zip(jornadas, ["#f47230", "#d3e5fa", "#a8cbf4", "#7bb0ed"]):
    b = ax.barh(partes.index, partes[nombre], left=izq, color=color,
                edgecolor="white", linewidth=1.5, height=0.6, label=nombre)
    ax.bar_label(b, fmt="%.0f", label_type="center", color="#191919")
    izq += partes[nombre].to_numpy()
ax.legend(loc="lower left", bbox_to_anchor=(-0.02, 0.95), ncols=4, frameon=False, fontsize=9)
ax.set_xticks([])
limpiar(ax, "Una de cada cuatro mujeres trabaja 30 horas o menos\n\n", "", "Fuente: elaboración propia a partir de la base de datos de la Encuesta Suplementaria de Ingresos 2025 (INE).", y0=-0.02)
ax.spines["bottom"].set_visible(False)
ax.text(0, 1.19, "% de personas ocupadas según sus horas semanales habituales, 2025", transform=ax.transAxes, color="#666666", fontsize=9.5)

## ---- py-guardar5 ----
fig.savefig("img/cap03-partes-py.png", dpi=200, bbox_inches="tight")

## ---- py-final ----
p = np.arange(5, 96, 5)

def brecha_en(base):
    m = base[base["sexo"] == "Mujer"]
    h = base[base["sexo"] == "Hombre"]
    return 100 * (cuantil(m["ingreso"], m["factor"], p / 100)
                  / cuantil(h["ingreso"], h["factor"], p / 100) - 1)

curva = pd.DataFrame({"todas": brecha_en(esi),
                      "mas_de_30": brecha_en(esi[esi["horas_semana"] > 30])}, index=p)
print(curva.loc[[10, 25, 50, 75, 95]].round(1))

fig, ax = plt.subplots(figsize=(7, 4.3))
ax.axhline(0, color="#666666", linewidth=1)
ax.axhline(-21.7, color="#666666", linewidth=1, linestyle="--")
ax.plot(curva["todas"], color="#7f8790", linewidth=2)
ax.plot(curva["mas_de_30"], color="#f47230", linewidth=2.8)
ax.text(24, -44, "Todas las personas ocupadas", color="#555b62")
ax.text(18, 2, "Quienes trabajan más de 30 horas", fontweight="bold")
ax.text(58, -25.2, "Brecha del promedio: -21,7%", color="#666666", fontsize=9)
ax.set_xticks([10, 25, 50, 75, 90], ["10\n(ingresos bajos)", "25", "50\n(mediana)", "75", "90\n(ingresos altos)"])
ax.set_ylim(-55, 5)
ax.grid(axis="y", color="#e6e6e6")
limpiar(ax, "El promedio de -21,7% esconde dos brechas", "Ingreso mensual de las mujeres respecto del de los hombres en el mismo percentil, %, 2025", "Cada percentil se calcula por separado para mujeres y para hombres. No compara puestos iguales.\nFuente: elaboración propia a partir de la base de datos de la Encuesta Suplementaria de Ingresos 2025 (INE).", y0=-0.16)

## ---- py-guardar6 ----
fig.savefig("img/cap03-final-py.png", dpi=200, bbox_inches="tight")
