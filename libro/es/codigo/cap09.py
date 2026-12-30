## ---- py-datos ----
import pandas as pd
import plotly.express as px
import plotly.graph_objects as go

estrechos = pd.read_csv("datos/estrechos.csv")
estrechos["cambio"] = 100 * (estrechos["q2025s1"] / estrechos["q2023"] - 1)
estrechos["parte"] = 100 * estrechos["q2025s1"] / 79.8
print(estrechos[["estrecho", "q2023", "q2025s1", "cambio", "parte"]].round(1).to_string(index=False))

## ---- py-primero ----
primero = px.scatter_geo(estrechos, lat="lat", lon="lon", size="q2025s1")

## ---- py-mapa ----
def numero(x, formato):
    return format(x, formato).replace(".", ",")

estrechos["rotulo"] = [
    f"<b>{r.estrecho}</b><br>{numero(r.q2025s1, '.1f')} millones de barriles diarios<br>"
    f"{numero(r.parte, '.0f')}% del petróleo que viaja por mar<br>{numero(r.cambio, '+.0f')}% desde 2023"
    for r in estrechos.itertuples()]
color = ["#f47230" if c < 0 else "#257de0" for c in estrechos["cambio"]]
posicion = ["bottom center", "middle right", "top center", "middle left",
            "top center", "bottom left", "top right", "bottom center"]

mapa = go.Figure(go.Scattergeo(
    lon=estrechos["lon"], lat=estrechos["lat"], mode="markers+text",
    text=estrechos["estrecho"], textposition=posicion,
    hovertext=estrechos["rotulo"], hoverinfo="text",
    marker=dict(size=estrechos["q2025s1"], sizemode="area", sizeref=0.022, opacity=0.8,
                color=color, line=dict(color="white", width=1))))
mapa.update_layout(
    title=dict(text="<b>El petróleo dejó el mar Rojo<br>y dio la vuelta por África</b>", x=0.02, xanchor="left"),
    geo=dict(projection_type="natural earth", lonaxis_range=[-95, 125], lataxis_range=[-48, 68],
             showland=True, landcolor="#e9ecef", showcountries=False,
             showcoastlines=False, showframe=False),
    dragmode=False, margin=dict(l=0, r=0, b=0, t=70), template="none")

## ---- py-precio ----
brent = pd.read_csv("datos/brent.csv")
precio = go.Figure(go.Scatter(
    x=brent["fecha"], y=brent["precio"], mode="lines", line=dict(color="#257de0", width=2),
    hovertemplate="%{x|%d-%m-%Y}<br><b>%{y:.1f}</b> dólares por barril<extra></extra>"))
precio.update_layout(
    title=dict(text="<b>Petróleo Brent, dólares por barril</b>", x=0.02, xanchor="left"), separators=",.",
    hovermode="x", yaxis=dict(rangemode="tozero", fixedrange=True, gridcolor="#e6e6e6"),
    xaxis=dict(fixedrange=True, showgrid=False, tickformat="%d/%m/%y", nticks=5, rangeselector=dict(buttons=[
        dict(count=3, step="month", stepmode="backward", label="3 meses"),
        dict(count=1, step="year", stepmode="backward", label="1 año"),
        dict(step="all", label="Todo")])),
    margin=dict(l=35, r=10, b=35, t=80), template="none")

## ---- py-publicar ----
import os
mapa.write_html("mapa.html", include_plotlyjs=True)
print(round(os.path.getsize("mapa.html") / 1e6, 1), "MB")
mapa.write_html("mapa.html", include_plotlyjs="cdn")
print(round(os.path.getsize("mapa.html") / 1e3), "KB")

## ---- py-guardar0 ----
primero.update_layout(template="none", margin=dict(l=0, r=0, b=0, t=0))
for n, g in [("primero", primero), ("mapa", mapa), ("precio", precio)]:
    with open(f"img/cap09-{n}.js", "w", encoding="utf8") as o:
        o.write(f"(window.FIGURAS=window.FIGURAS||{{}})['cap09-{n}']={g.to_json()};\n")

## ---- py-fija ----
import matplotlib.pyplot as plt

d = estrechos.assign(color=color).sort_values("q2025s1")
fig, ax = plt.subplots(figsize=(7, 3.4))
ax.hlines(d["estrecho"], d["q2023"], d["q2025s1"], color=d["color"], linewidth=3)
ax.scatter(d["q2023"], d["estrecho"], color="#9aa3ad", s=45, zorder=3)
ax.scatter(d["q2025s1"], d["estrecho"], color=d["color"], s=60, zorder=3)
for i, r in enumerate(d.itertuples()):
    ax.text(max(r.q2023, r.q2025s1) + 0.6, i, numero(r.cambio, "+.0f") + "%", va="center", fontsize=9.5)
ax.set_xlim(0, 27)
ax.spines[:].set_visible(False)
ax.tick_params(length=0)
ax.grid(axis="x", color="#ebebeb")
ax.set_axisbelow(True)
fig.tight_layout()
fig.suptitle("El petróleo dejó el mar Rojo y dio la vuelta por África", x=0.02, y=1.12, ha="left", fontweight="bold")
fig.text(0.02, 1.02, "Millones de barriles diarios que pasan por cada estrecho, 2023 (gris) y primer semestre de 2025", color="#666666", fontsize=8.8)
fig.text(0.02, -0.02, "Un mismo barril puede pasar por varios estrechos. Fuente: EIA, marzo de 2026.", color="#666666", fontsize=8, va="top")

## ---- py-guardar1 ----
fig.savefig("img/cap09-fija-py.png", dpi=200, bbox_inches="tight")
