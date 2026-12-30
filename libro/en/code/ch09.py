## ---- py-datos ----
import pandas as pd
import plotly.express as px
import plotly.graph_objects as go

straits = pd.read_csv("data/chokepoints.csv")
straits["change"] = 100 * (straits["q2025h1"] / straits["q2023"] - 1)
straits["share"] = 100 * straits["q2025h1"] / 79.8
print(straits[["strait", "q2023", "q2025h1", "change", "share"]].round(1).to_string(index=False))

## ---- py-primero ----
first = px.scatter_geo(straits, lat="lat", lon="lon", size="q2025h1")

## ---- py-mapa ----
def number(x, fmt):
    return format(x, fmt)

straits["label"] = [
    f"<b>{r.strait}</b><br>{number(r.q2025h1, '.1f')} million barrels a day<br>"
    f"{number(r.share, '.0f')}% of the oil that travels by sea<br>{number(r.change, '+.0f')}% since 2023"
    for r in straits.itertuples()]
colour = ["#f47230" if c < 0 else "#257de0" for c in straits["change"]]
position = ["bottom center", "middle right", "top center", "middle left",
            "top center", "bottom left", "top right", "bottom center"]

map_fig = go.Figure(go.Scattergeo(
    lon=straits["lon"], lat=straits["lat"], mode="markers+text",
    text=straits["strait"], textposition=position,
    hovertext=straits["label"], hoverinfo="text",
    marker=dict(size=straits["q2025h1"], sizemode="area", sizeref=0.022, opacity=0.8,
                color=colour, line=dict(color="white", width=1))))
map_fig.update_layout(
    title=dict(text="<b>Oil left the Red Sea<br>and went around Africa</b>", x=0.02, xanchor="left"),
    geo=dict(projection_type="natural earth", lonaxis_range=[-95, 125], lataxis_range=[-48, 68],
             showland=True, landcolor="#e9ecef", showcountries=False,
             showcoastlines=False, showframe=False),
    dragmode=False, margin=dict(l=0, r=0, b=0, t=70), template="none")

## ---- py-precio ----
brent = pd.read_csv("data/brent_price.csv")
price = go.Figure(go.Scatter(
    x=brent["date"], y=brent["price"], mode="lines", line=dict(color="#257de0", width=2),
    hovertemplate="%{x|%d %b %Y}<br><b>%{y:.1f}</b> dollars per barrel<extra></extra>"))
price.update_layout(
    title=dict(text="<b>Brent oil, dollars per barrel</b>", x=0.02, xanchor="left"), separators=".,",
    hovermode="x", yaxis=dict(rangemode="tozero", fixedrange=True, gridcolor="#e6e6e6"),
    xaxis=dict(fixedrange=True, showgrid=False, tickformat="%d %b %y", nticks=5, rangeselector=dict(buttons=[
        dict(count=3, step="month", stepmode="backward", label="3 months"),
        dict(count=1, step="year", stepmode="backward", label="1 year"),
        dict(step="all", label="All")])),
    margin=dict(l=35, r=10, b=35, t=80), template="none")

## ---- py-publicar ----
import os
map_fig.write_html("map.html", include_plotlyjs=True)
print(round(os.path.getsize("map.html") / 1e6, 1), "MB")
map_fig.write_html("map.html", include_plotlyjs="cdn")
print(round(os.path.getsize("map.html") / 1e3), "KB")

## ---- py-guardar0 ----
first.update_layout(template="none", margin=dict(l=0, r=0, b=0, t=0))
for n, g in [("primero", first), ("mapa", map_fig), ("precio", price)]:
    with open(f"img/ch09-{n}.js", "w", encoding="utf8") as o:
        o.write(f"(window.FIGURAS=window.FIGURAS||{{}})['ch09-{n}']={g.to_json()};\n")

## ---- py-fija ----
import matplotlib.pyplot as plt

d = straits.assign(colour=colour).sort_values("q2025h1")
fig, ax = plt.subplots(figsize=(7, 3.4))
ax.hlines(d["strait"], d["q2023"], d["q2025h1"], color=d["colour"], linewidth=3)
ax.scatter(d["q2023"], d["strait"], color="#9aa3ad", s=45, zorder=3)
ax.scatter(d["q2025h1"], d["strait"], color=d["colour"], s=60, zorder=3)
for i, r in enumerate(d.itertuples()):
    ax.text(max(r.q2023, r.q2025h1) + 0.6, i, number(r.change, "+.0f") + "%", va="center", fontsize=9.5)
ax.set_xlim(0, 27)
ax.spines[:].set_visible(False)
ax.tick_params(length=0)
ax.grid(axis="x", color="#ebebeb")
ax.set_axisbelow(True)
fig.tight_layout()
fig.suptitle("Oil left the Red Sea and went around Africa", x=0.02, y=1.12, ha="left", fontweight="bold")
fig.text(0.02, 1.02, "Million barrels a day through each strait, 2023 (grey) and first half of 2025", color="#666666", fontsize=8.8)
fig.text(0.02, -0.02, "The same barrel can cross several straits. Source: EIA, March 2026.", color="#666666", fontsize=8, va="top")

## ---- py-guardar1 ----
fig.savefig("img/ch09-fija-py.png", dpi=200, bbox_inches="tight")
