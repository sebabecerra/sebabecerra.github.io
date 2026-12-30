## ---- py-datos ----
import pandas as pd
import matplotlib.pyplot as plt

ipc = pd.read_csv("datos/ipc_chile.csv", parse_dates=["fecha"])
precios = pd.read_csv("datos/precios_diarios.csv", parse_dates=["fecha"])
precios = precios[precios["fecha"] >= "2026-01-01"].dropna(subset=["brent"])

## ---- py-estilo ----
azul = "#257de0"

def estilo(ax, titulo, bajada, nota, base=9):
    ax.spines[["top", "left", "right"]].set_visible(False)
    ax.spines["bottom"].set_color("#cccccc")
    ax.grid(axis="y", color="#e6e6e6", linewidth=0.6)
    ax.set_axisbelow(True)
    ax.tick_params(length=0, colors="#666666", labelsize=base)
    ax.annotate(titulo, (0, 1), xytext=(0, 2.1 * base), xycoords="axes fraction", textcoords="offset points",
                fontsize=1.25 * base, fontweight="bold", color="#191919")
    ax.annotate(bajada, (0, 1), xytext=(0, 0.7 * base), xycoords="axes fraction", textcoords="offset points",
                fontsize=base, color="#666666")
    ax.annotate(nota, (0, 0), xytext=(0, -2.9 * base), xycoords="axes fraction", textcoords="offset points",
                fontsize=0.8 * base, color="#666666")

## ---- py-comparar ----
fig, axs = plt.subplots(2, 2, figsize=(7, 5.6))
for ax, d, columna in ((axs[0, 0], ipc, "var_12m"), (axs[0, 1], precios, "brent")):
    ax.plot(d["fecha"], d[columna])
    ax.tick_params(axis="x", rotation=45)
for ax, d, columna, t, s, n in (
        (axs[1, 0], ipc, "var_12m", "La inflación volvió a pasar de 4%", "Variación en doce meses, %", "Fuente: INE."),
        (axs[1, 1], precios, "brent", "El petróleo cierra el año sobre 90 dólares", "Brent, dólares por barril, 2026", "Fuente: EIA.")):
    ax.plot(d["fecha"], d[columna], color=azul, linewidth=1.8)
    estilo(ax, t, s, n, base=7.5)
    ax.set_ylim(0)
axs[1, 0].xaxis.set_major_formatter(plt.matplotlib.dates.DateFormatter("%Y"))
axs[1, 1].xaxis.set_major_formatter(plt.matplotlib.dates.DateFormatter("%m"))
fig.tight_layout(h_pad=2)

## ---- py-guardar1 ----
fig.savefig("img/cap17-estilo-py.png", dpi=200, facecolor="white")

## ---- py-medidas ----
medidas = {"informe": (6.5, 3.8, 9), "lamina": (13.3, 7.5, 24)}  # ancho, alto, base

def guardar(grafico, uso, nota):
    ancho, alto, base = medidas[uso]
    fig, ax = plt.subplots(figsize=(ancho, alto))
    grafico(ax, base)
    fig.savefig(nota + "-" + uso + ".png", dpi=200, bbox_inches="tight")
    plt.close(fig)

def linea(ax, base):
    ax.plot(ipc["fecha"], ipc["var_12m"], color=azul, linewidth=base / 5)
    ax.xaxis.set_major_formatter(plt.matplotlib.dates.DateFormatter("%Y"))
    ax.set_ylim(0, 15)
    estilo(ax, "La inflación volvió a pasar de 4%", "Variación en doce meses, %", "Fuente: INE.", base)

guardar(linea, "informe", "img/cap17-inflacion")
guardar(linea, "lamina", "img/cap17-inflacion")

## ---- py-guardar2 ----
import os
fig, axs = plt.subplots(1, 2, figsize=(7, 2.7))
for ax, b in zip(axs, (3.2, 7.6)):
    linea(ax, b)
axs[0].text(0, 1.32, "Con letra de informe", transform=axs[0].transAxes, fontsize=8, color="#c2410c", fontweight="bold")
axs[1].text(0, 1.32, "Con letra de lámina", transform=axs[1].transAxes, fontsize=8, color="#c2410c", fontweight="bold")
fig.subplots_adjust(left=0.05, right=0.985, top=0.75, bottom=0.16, wspace=0.16)
fig.savefig("img/cap17-lamina-py.png", dpi=200, facecolor="white")
for u in ("informe", "lamina"):
    os.remove(f"img/cap17-inflacion-{u}.png")

## ---- py-parrafo ----
import textwrap

meses = "enero,febrero,marzo,abril,mayo,junio,julio,agosto,septiembre,octubre,noviembre,diciembre".split(",")

def numero(x):
    return f"{x:.1f}".replace(".", ",")

def mes_anio(f):
    return meses[f.month - 1] + " de " + str(f.year)

def parrafo(ipc):
    f, v = ipc["fecha"].iloc[-1], ipc["var_12m"].iloc[-1]
    d = round(v - 3, 1)
    compara = "justo en la meta de 3%" if d == 0 else ("{d} puntos por encima de la meta de 3%" if d > 0 else "{d} puntos por debajo de la meta de 3%").format(d=numero(abs(d)))
    antes = ipc.iloc[:-1]
    altos = antes[antes["var_12m"] >= v]
    c = round(v - antes["var_12m"].iloc[-1], 1)
    if c > 0 and len(altos) and altos.index[-1] < ipc.index[-1] - 6:
        lugar = "Es la cifra más alta desde {m}.".format(m=mes_anio(altos["fecha"].iloc[-1]))
    elif c == 0:
        lugar = "Es la misma cifra que el mes anterior."
    else:
        lugar = ("Son {d} puntos más que el mes anterior." if c > 0 else "Son {d} puntos menos que el mes anterior.").format(d=numero(abs(c)))
    return "En {mes} los precios subieron {v}% en doce meses, {compara}. {lugar}".format(mes=mes_anio(f), v=numero(v), compara=compara, lugar=lugar)

print(textwrap.fill(parrafo(ipc), 76))

## ---- py-cambio ----
ensayo = ipc.copy()
ensayo.loc[ensayo.index[-1], "var_12m"] = 2.7
print(textwrap.fill(parrafo(ensayo), 76))
print(textwrap.fill(parrafo(ipc.iloc[:-4]), 76))

## ---- py-revisar ----
def revisar(ipc, cierre):
    problemas = []
    todos = pd.date_range(ipc["fecha"].min(), ipc["fecha"].max(), freq="MS")
    if len(todos) != len(ipc):
        problemas.append("faltan meses")
    if ipc["var_12m"].isna().any():
        problemas.append("hay valores vacíos")
    if not ipc["var_12m"].dropna().between(-5, 30).all():
        problemas.append("valores fuera de rango")
    if ipc["fecha"].max() != pd.Timestamp(cierre):
        problemas.append("el último dato no es el de la fecha de cierre")
    return "Datos al día" if not problemas else "; ".join(problemas)

print(revisar(ipc, "2026-11-01"))
ensayo.loc[3, "var_12m"] = 48
print(revisar(ensayo.drop(index=10), "2026-12-01"))

## ---- py-secreto ----
empresas = pd.read_csv("datos/empresas.csv")

def peligro(empresas):
    g = empresas.groupby("sector")["ventas"]
    r = pd.DataFrame({"n": g.size(), "total": g.sum(), "mayor": g.max(),
                      "segunda": g.apply(lambda v: v.nlargest(2).iloc[-1])})
    r["error_pct"] = (100 * (r["total"] - r["segunda"] - r["mayor"]) / r["mayor"]).round(1)
    r["sale"] = (r["n"] >= 4) & (r["error_pct"] >= 20)
    return r

print(peligro(empresas))

## ---- py-agrupar ----
grupos = empresas.copy()
grupos["sector"] = grupos["sector"].replace({"Energía": "Energía y puertos", "Puertos": "Energía y puertos"})
print(peligro(grupos))

## ---- py-barras ----
fig, axs = plt.subplots(2, 1, figsize=(7, 4.6), height_ratios=[6, 5])
for ax, r, t in ((axs[0], peligro(empresas), "Lo que se iba a publicar"), (axs[1], peligro(grupos), "Lo que se puede publicar")):
    r = r.sort_values("total")
    ax.barh(r.index, r["total"], color=[azul if s else "#f47230" for s in r["sale"]], height=0.72)
    for i, (v, s) in enumerate(zip(r["total"], r["sale"])):
        ax.text(v + 18, i, f"{v:,}".replace(",", "."), va="center", fontsize=8.5, color="#191919")
    ax.set_title(t, loc="left", fontsize=9.5, fontweight="bold", color="#191919")
    ax.set(xlim=(0, 2100), xticks=[])
    ax.spines[:].set_visible(False)
    ax.tick_params(length=0, labelsize=8.5)
fig.text(0.02, 0.955, "Dos barras entregaban las ventas de una empresa", fontsize=12, fontweight="bold", color="#191919")
fig.text(0.02, 0.912, "Ventas por sector, millones. Datos simulados", fontsize=9, color="#666666")
fig.subplots_adjust(left=0.18, right=0.98, top=0.83, bottom=0.03, hspace=0.24)

## ---- py-guardar3 ----
fig.savefig("img/cap17-secreto-py.png", dpi=200, facecolor="white")
