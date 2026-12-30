## ---- py-datos ----
import pandas as pd
import matplotlib.pyplot as plt

precios = pd.read_csv("datos/precios_diarios.csv", parse_dates=["fecha"])[["fecha", "brent"]].dropna()
ipc = pd.read_csv("datos/ipc_chile.csv", parse_dates=["fecha"])
pasos = pd.read_csv("datos/estrechos.csv")

precios["anio"] = precios["fecha"].dt.year
cierre = precios.groupby("anio")["brent"].last().shift(1)
precios["variacion"] = 100 * (precios["brent"] / precios["anio"].map(cierre) - 1)
precios["dia"] = precios.groupby("anio").cumcount() + 1

## ---- py-cifras ----
actual = precios[precios["anio"] == 2026]
Ormuz = pasos.loc[pasos["estrecho"] == "Ormuz", "q2025s1"].iloc[0]
promedio = precios.groupby("anio")["brent"].mean()
cifras = {
    "brent": actual["variacion"].iloc[-1], "brent_max": actual["variacion"].max(),
    "ipc": ipc["var_12m"].iloc[-1], "ipc_min": ipc["var_12m"].tail(11).min(),
    "Ormuz": Ormuz, "parte": 100 * Ormuz / 79.8,  # petróleo por mar en el mundo, EIA
    "promedio_2025": promedio[2025], "promedio_2026": promedio[2026]}
for k, v in cifras.items():
    print(f"{k:15} {v:6.1f}")

## ---- py-comprobar ----
pico = actual.loc[actual["variacion"].idxmax()]
antes = precios[(precios["anio"] < 2026) & (precios["dia"] <= pico["dia"])]
print(pico["fecha"].date(), round(antes["variacion"].max(), 1))
alta = ipc[(ipc["var_12m"] >= ipc["var_12m"].iloc[-1]) & (ipc["fecha"] < ipc["fecha"].max())]
print(alta["fecha"].iloc[-1].date(), alta["var_12m"].iloc[-1])

## ---- py-piezas ----
azul, naranjo, gris, tinta = "#257de0", "#f47230", "#666666", "#191919"

def numero(x, d=0):
    return f"{x:.{d}f}".replace(".", ",")

def limpio(ax, titulo, bajada):
    ax.spines[["top", "left", "right"]].set_visible(False)
    ax.spines["bottom"].set_color("#cccccc")
    ax.tick_params(length=0, colors=gris, labelsize=8)
    ax.set_axisbelow(True)
    ax.annotate(titulo, (0, 1), xytext=(0, 18), xycoords="axes fraction", textcoords="offset points",
                fontsize=10, fontweight="bold", color=tinta)
    ax.annotate(bajada, (0, 1), xytext=(0, 6), xycoords="axes fraction", textcoords="offset points",
                fontsize=8, color=gris)

def tarjeta(fig, x, cifra, texto, color):
    fig.text(x, 0.868, cifra, fontsize=25, fontweight="bold", color=color, va="center")
    fig.text(x, 0.838, texto, fontsize=8, color=tinta, va="top", linespacing=1.35)

## ---- py-pagina ----
import textwrap

fig = plt.figure(figsize=(7, 8.8), facecolor="white")
fig.text(0.05, 0.965, "Un año de petróleo caro que terminó con inflación en alza", fontsize=14.5, fontweight="bold", color=tinta)
fig.text(0.05, 0.94, "Informe de una página. Datos al 22 de diciembre de 2026", fontsize=9, color=gris)
fig.add_artist(plt.Line2D([0.05, 0.965], [0.925, 0.925], color=tinta, linewidth=1))

for x, c, t, color in (
        (0.05, "+" + numero(cifras["brent"]) + "%", "subió el Brent en el año. El 7 de abril llegó a {x}%, más que cualquier otro año a esa altura".format(x=numero(cifras["brent_max"])), naranjo),
        (0.37, numero(cifras["ipc"], 1) + "%", "inflación anual de Chile en noviembre, la más alta desde marzo de 2025. En febrero era {x}%".format(x=numero(cifras["ipc_min"], 1)), azul),
        (0.69, numero(cifras["parte"]) + "%", "del petróleo que viaja por mar pasaba por Ormuz antes de la crisis: {x} millones de barriles al día".format(x=numero(cifras["Ormuz"], 1)), tinta)):
    tarjeta(fig, x, c, textwrap.fill(t, 34), color)

a = fig.add_axes([0.09, 0.4, 0.875, 0.295])
for anio, d in precios[precios["anio"].between(1988, 2025)].groupby("anio"):
    a.plot(d["dia"], d["variacion"], color="#8a8a8a", alpha=0.3, linewidth=0.6)
a.plot(actual["dia"], actual["variacion"], color=naranjo, linewidth=2.2)
a.axhline(0, color=tinta, linewidth=0.7)
limpio(a, "1. Ningún año había partido así desde 1988", "Brent, % desde el cierre del año anterior. 2026 y los 38 años anteriores")
inicio = actual.groupby(actual["fecha"].dt.month)["dia"].min()
a.set_xticks(inicio[::2], "ene,mar,may,jul,sep,nov".split(","))
a.set_xlim(0, 262)
a.yaxis.set_major_formatter("{x:.0f}%")
a.text(pico["dia"] + 4, pico["variacion"] - 2, "2026", color=naranjo, fontweight="bold", fontsize=10)

b = fig.add_axes([0.07, 0.08, 0.4, 0.22])
b.axhspan(2, 4, color="#eeeeee")
b.plot(ipc["fecha"], ipc["var_12m"], color=azul, linewidth=1.8)
b.scatter(ipc["fecha"].iloc[-1], ipc["var_12m"].iloc[-1], color=azul, s=18, zorder=3)
b.text(pd.Timestamp("2021-06-15"), 2.3, "rango de 2 a 4%", color=gris, fontsize=7.5)
b.set_ylim(0, 15)
b.xaxis.set_major_formatter(plt.matplotlib.dates.DateFormatter("%Y"))
limpio(b, "2. La inflación salió del rango", "Chile, variación en doce meses, %")

c = fig.add_axes([0.69, 0.08, 0.275, 0.22])
o = pasos.sort_values("q2025s1")
c.barh(o["estrecho"], o["q2025s1"], color=[tinta if e == "Ormuz" else "#c9cdd2" for e in o["estrecho"]], height=0.7)
for i, v in enumerate(o["q2025s1"]):
    c.text(v + 0.5, i, numero(v, 1), va="center", fontsize=7.5, color=tinta)
limpio(c, "", "")
c.spines["bottom"].set_visible(False)
c.set(xticks=[], xlim=(0, 27))
fig.text(0.53, 0.3 + 18 / 633, "3. El paso expuesto era de los más grandes", fontsize=10, fontweight="bold", color=tinta)
fig.text(0.53, 0.3 + 6 / 633, "Millones de barriles al día, 1er sem. 2025", fontsize=8, color=gris)
fig.text(0.05, 0.022, "Fuentes: EIA, INE. Rango de la meta: Banco Central de Chile. El petróleo y la inflación se muestran juntos, no como causa y efecto.", fontsize=6.6, color=gris)

## ---- py-guardar1 ----
fig.savefig("img/cap17-pagina-py.png", dpi=200, facecolor="white")
