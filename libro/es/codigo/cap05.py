## ---- py-datos ----
from datetime import date
from pathlib import Path
from urllib.request import urlretrieve
import pandas as pd

def bajar(url, carpeta, hoy=None):
    destino = Path(carpeta) / f"fsi_{hoy or date.today()}.csv"
    if not destino.exists():
        urlretrieve(url, destino)
    return destino

url = "https://www.financialresearch.gov/financial-stress-index/data/fsi.csv"
archivo = bajar(url, "datos", date(2026, 12, 29))  # sin fecha, usa la de hoy
fsi = pd.read_csv(archivo, parse_dates=["Date"])
print(fsi.iloc[-3:, :7].to_string())

## ---- py-primero ----
import matplotlib.pyplot as plt
fig, ax = plt.subplots(figsize=(6, 3.4))
ax.plot(fsi["Date"], fsi["OFR FSI"])

## ---- py-guardar1 ----
fig.savefig("img/cap05-primero-py.png", dpi=200, bbox_inches="tight")

## ---- py-revisar ----
def revisar(d, bajado):
    partes = d[["Credit", "Equity valuation", "Safe assets", "Funding", "Volatility"]].sum(axis=1)
    pruebas = {
        "no faltan datos": d.notna().all().all(),
        "fechas en orden y sin repetir": d["Date"].is_monotonic_increasing and d["Date"].is_unique,
        "el dato tiene menos de diez días": (bajado - d["Date"].max()).days <= 10,
        "las partes suman el total": (partes - d["OFR FSI"]).abs().max() < 0.01}
    for nombre, bien in pruebas.items():
        if not bien:
            raise ValueError("No cumple: " + nombre)
        print("ok  ", nombre)

revisar(fsi, pd.Timestamp("2026-12-29"))

## ---- py-comparar ----
def limpiar(ax, titulo, sub, nota, y0=-0.13):
    ax.spines[["top", "right", "left"]].set_visible(False)
    ax.tick_params(length=0)
    ax.grid(axis="y", color="#e6e6e6")
    ax.set_axisbelow(True)
    ax.set_title(titulo + "\n", loc="left", fontweight="bold", fontsize=12)
    ax.text(0, 1.03, sub, transform=ax.transAxes, color="#666666", fontsize=9.5)
    ax.text(0, y0, nota, transform=ax.transAxes, color="#666666", fontsize=8, va="top")

ventas = pd.read_csv("datos/ventas_dos_versiones.csv", parse_dates=["fecha"], index_col="fecha")
rev = (100 * ventas.pct_change()).tail(14).rename(columns={"v2023": "antes", "v2026": "ahora"})
print(rev.tail(3).round(1))

fig, ax = plt.subplots(figsize=(7, 3.7))
ax.axhline(0, color="#666666", linewidth=1)
ax.vlines(rev.index, rev.min(axis=1), rev.max(axis=1), color="#d5d9de", linewidth=5, zorder=2)
ax.scatter(rev.index, rev["antes"], color="#a3a9b0", s=45, zorder=3)
ax.scatter(rev.index, rev["ahora"], color="#f47230", s=45, zorder=3)
ax.text(pd.Timestamp("2023-08-20"), 0.55, "Versión de 2023: 0,7%", ha="right", color="#555b62", fontsize=9)
ax.text(pd.Timestamp("2023-09-01"), 3.0, "Versión de 2026: 2,7%", ha="center", fontsize=9)
ax.set_ylim(-5, 3.5)
ax.set_xticks(rev.index[[0, 4, 8, 13]], ["sept. 2022", "enero 2023", "mayo 2023", "oct. 2023"])
limpiar(ax, "El pasado también cambia", "Ventas de supermercados en Chile, variación mensual desestacionalizada, %", "Fuente: INE, Índice de Ventas de Supermercados, series con base 2014 y base 2018.")

## ---- py-guardar2 ----
fig.savefig("img/cap05-comparar-py.png", dpi=200, bbox_inches="tight")

## ---- py-paginas ----
import json
from urllib.request import urlopen

def banco_mundial(indicador, pais, base="https://api.worldbank.org/v2"):
    pagina, todo = 1, []
    while True:
        info, datos = json.load(urlopen(
            f"{base}/country/{pais}/indicator/{indicador}?format=json&per_page=100&page={pagina}"))
        todo += [(int(d["date"]), d["value"]) for d in datos]
        if pagina >= info["pages"]:  # la primera parte de la respuesta dice cuántas hay
            return pd.DataFrame(todo, columns=["anio", "valor"])
        pagina += 1

## ---- py-final ----
def actualizar(d, bajado):
    fecha, v = d["Date"].iloc[-1], d["OFR FSI"].iloc[-1]
    titulo = "Los mercados están más tranquilos que su promedio" if v < 0 else "El estrés financiero está sobre su promedio"
    fig, ax = plt.subplots(figsize=(7, 3.9))
    ax.axhline(0, color="#666666", linewidth=1)
    ax.plot(d["Date"], d["OFR FSI"], color="#257de0", linewidth=1)
    ax.scatter(fecha, v, color="#f47230", s=30, zorder=3)
    ax.text(fecha, v - 3.2, f"{v:.1f}".replace(".", ","), ha="center", fontweight="bold")
    ax.text(pd.Timestamp("2009-02-01"), 28.6, "10 de octubre de 2008: 29,3", fontsize=9.5)
    ax.text(pd.Timestamp("2020-07-01"), 9.6, "19 de marzo de 2020: 10,3", fontsize=9.5)
    ax.set_ylim(-8, 31)
    ax.set_yticks(range(0, 31, 10))
    limpiar(ax, titulo, "Índice de estrés financiero de la OFR, diario. Cero es el nivel normal",
            f"Fuente: Office of Financial Research, EE. UU. Datos hasta el {fecha:%d-%m-%Y}, bajados el {bajado:%d-%m-%Y}.")
    return fig

fig = actualizar(fsi, pd.Timestamp("2026-12-29"))

## ---- py-guardar3 ----
fig.savefig("img/cap05-final-py.png", dpi=200, bbox_inches="tight")
