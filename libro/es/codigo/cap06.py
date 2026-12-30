## ---- py-datos ----
import pandas as pd
import matplotlib.pyplot as plt

ventas = pd.read_csv("datos/ventas_supermercados.csv", parse_dates=["fecha"], index_col="fecha")
print(ventas.tail(3))

## ---- py-primero ----
reciente = ventas.loc["2021":]
fig, ax = plt.subplots(figsize=(6, 3.2))
ax.plot(reciente["original"])

## ---- py-guardar1 ----
fig.savefig("img/cap06-primero-py.png", dpi=200, bbox_inches="tight")

## ---- py-variaciones ----
ventas["mensual"] = 100 * ventas["original"].pct_change(1)
ventas["anual"] = 100 * ventas["original"].pct_change(12)
ventas["mensual_desest"] = 100 * ventas["desestacionalizada"].pct_change(1)
print(ventas[["mensual", "anual", "mensual_desest"]].tail(4).round(1))

## ---- py-estacional ----
def limpiar(ax, titulo, sub, nota, y0=-0.13):
    ax.spines[["top", "right", "left"]].set_visible(False)
    ax.tick_params(length=0)
    ax.grid(axis="y", color="#e6e6e6")
    ax.set_axisbelow(True)
    ax.set_title(titulo + "\n", loc="left", fontweight="bold", fontsize=12)
    ax.text(0, 1.03, sub, transform=ax.transAxes, color="#666666", fontsize=9.5)
    ax.text(0, y0, nota, transform=ax.transAxes, color="#666666", fontsize=8, va="top")

indice = (100 * ventas["original"] / ventas["tendencia"]).loc["2015":]
perfil = indice.groupby([indice.index.month, indice.index.year]).first().unstack()
print(perfil.mean(axis=1).round().astype(int).to_list())

fig, ax = plt.subplots(figsize=(7, 3.8))
ax.axhline(100, color="#666666", linewidth=1)
ax.plot(perfil.drop(columns=2026), color="#c3c8ce", linewidth=1.2)
ax.plot(perfil[2026], color="#f47230", linewidth=2.8)
ax.text(10.1, 104.5, "2026", fontweight="bold", ha="center")
ax.text(11.75, 125.5, "Diciembre, 22% sobre la tendencia", ha="right")
ax.set_xticks(range(1, 13), ["ene", "feb", "mar", "abr", "may", "jun", "jul", "ago", "sept", "oct", "nov", "dic"])
limpiar(ax, "Diciembre siempre gana", "Ventas de supermercados en Chile, tendencia = 100, cada línea es un año, 2015 a 2026", "Fuente: elaboración propia con datos del INE, Índice de Ventas de Supermercados.")

## ---- py-guardar2 ----
fig.savefig("img/cap06-estacional-py.png", dpi=200, bbox_inches="tight")

## ---- py-base ----
bases = pd.DataFrame({
    "base_2018": ventas["original"],
    "base_2009": 100 * ventas["original"] / ventas.loc["2009", "original"].mean()})
bases[["anual_2018", "anual_2009"]] = 100 * bases.pct_change(12)
print(bases.tail(2).round(2).to_string())

## ---- py-trimestre ----
por_trimestre = ventas["original"].groupby(ventas.index.to_period("Q")).agg(["mean", "count"])
print(por_trimestre.tail(3).round(2))

## ---- py-final ----
d = ventas.loc["2023":]
fig, axs = plt.subplots(2, 2, figsize=(7, 4.6))
paneles = [("original", "Nivel, 2018 = 100"), ("desestacionalizada", "Nivel desestacionalizado, 2018 = 100"),
           ("anual", "Variación en doce meses, %"), ("mensual_desest", "Variación mensual desestacionalizada, %")]
for i, (ax, (columna, titulo)) in enumerate(zip(axs.flat, paneles)):
    if i < 2:
        ax.plot(d[columna], color="#257de0", linewidth=1.6)
        ax.scatter(d.index[-1], d[columna].iloc[-1], color="#f47230", s=25, zorder=3)
        ax.set_ylim(90, 128)
    else:
        ax.bar(d.index, d[columna], width=24, color=["#a8cbf4"] * (len(d) - 1) + ["#f47230"])
        ax.axhline(0, color="#666666", linewidth=1)
    ax.set_title(titulo, loc="left", fontsize=10)
    ax.set_xticks([pd.Timestamp(a, 1, 1) for a in range(2023, 2027)], range(2023, 2027))
    ax.grid(axis="y", color="#e6e6e6")
    ax.set_axisbelow(True)
    ax.spines[["top", "right", "left"]].set_visible(False)
    ax.tick_params(length=0, labelsize=9)
fig.tight_layout(h_pad=1.5)
fig.suptitle("Un mismo octubre: +0,1% en un año, -2,2% en un mes", x=0.02, y=1.1, ha="left", fontweight="bold")
fig.text(0.02, 1.015, "Ventas de supermercados en Chile, enero de 2023 a octubre de 2026", color="#666666", fontsize=9.5)
fig.text(0.02, -0.01, "Precios constantes. Fuente: INE, Índice de Ventas de Supermercados, serie empalmada.", color="#666666", fontsize=8, va="top")

## ---- py-guardar3 ----
fig.savefig("img/cap06-final-py.png", dpi=200, bbox_inches="tight")
