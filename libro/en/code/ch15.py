## ---- py-datos ----
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt

prices = pd.read_csv("data/daily_prices.csv", parse_dates=["date"])
print(prices.tail(3).to_string(index=False))

## ---- py-preparar ----
def prepare(prices, series):
    d = prices[["date", series]].dropna().rename(columns={series: "p"})
    d["year"] = d["date"].dt.year
    close = d.groupby("year")["p"].last().shift(1)
    d["change"] = 100 * (d["p"] / d["year"].map(close) - 1)
    d = d.dropna().copy()
    d["day"] = d.groupby("year").cumcount() + 1
    return d

brent = prepare(prices, "brent")
current = brent[brent["year"] == 2026]
peak = current["change"].idxmax()
print(current.loc[[current.index[0], peak, current.index[-1]]].to_string(index=False, float_format="%.1f"))

## ---- py-espagueti ----
fig, ax = plt.subplots(figsize=(7, 3.8))
colour = plt.colormaps["hsv"](np.linspace(0, 1, 39))
for c, (a, d) in zip(colour, brent.groupby("year")):
    ax.plot(d["day"], d["change"], color=c, linewidth=1, label=a)
ax.legend(ncols=3, fontsize=6, loc="center left", bbox_to_anchor=(1, 0.5), frameon=False)
ax.set_title("Thirty-nine years, thirty-nine colours", loc="left", fontweight="bold")
ax.spines[["top", "right"]].set_visible(False)

## ---- py-guardar0 ----
fig.savefig("img/ch15-espagueti-py.png", dpi=200, bbox_inches="tight", facecolor="white")

## ---- py-lugar ----
for k in (20, 66, 150, 248):
    d = brent[brent["day"] == k].sort_values("change", ascending=False).reset_index(drop=True)
    rank = d.index[d["year"] == 2026][0]
    o = d[d["year"] < 2026].iloc[0]
    print(k, rank + 1, round(d.loc[rank, "change"], 1), "|", o["year"], round(o["change"], 1))

## ---- py-dibujar ----
names_m = "Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec".split(",")
month_start = current.groupby(current["date"].dt.month)["day"].min()

def draw_year(ax, d, colour="#ffb000", limits=None, step=1):
    current, others = d[d["year"] == 2026], d[d["year"] < 2026]
    for _, o in others.groupby("year"):
        ax.plot(o["day"], o["change"], color="white", alpha=0.22, linewidth=0.7)
    ax.axhline(0, color="white", alpha=0.6, linewidth=0.7)
    ax.plot(current["day"], current["change"], color=colour, linewidth=2.4, zorder=5)
    ax.scatter(current["day"].iloc[-1], current["change"].iloc[-1], color=colour, s=22, zorder=6)
    ax.set_xticks(month_start[::step], names_m[::step])
    ax.set(xlim=(0, 262), ylim=limits)
    ax.yaxis.set_major_formatter("{x:.0f}%")
    ax.set_facecolor("black")
    ax.grid(axis="y", color="white", alpha=0.09)
    ax.tick_params(colors="#c8c8c8", length=0, labelsize=8)
    ax.spines[:].set_visible(False)

## ---- py-final ----
fig, ax = plt.subplots(figsize=(7, 5), facecolor="black")
draw_year(ax, brent)
last = brent[brent["year"] < 2026].groupby("year").last()
for a in (1999, 2009, 2008):
    ax.text(last.loc[a, "day"] + 3, last.loc[a, "change"], a, color="#c8c8c8", fontsize=8.5, va="center")
peak = current.loc[current["change"].idxmax()]
ax.text(peak["day"] - 4, peak["change"] + 3, "7 April: +125%", color="#ffb000", fontsize=10, fontweight="bold", ha="right")
ax.text(252, current["change"].iloc[-1] - 9, "2026: +52%", color="#ffb000", fontsize=10, fontweight="bold",
        bbox=dict(facecolor="black", edgecolor="none", pad=1), zorder=7)
ax.set(xlim=(0, 292), ylim=(-92, 158))
fig.subplots_adjust(left=0.075, right=0.985, top=0.87, bottom=0.12)
fig.text(0.02, 0.945, "Oil had never risen this much by that point in the year", color="#ffb000", fontsize=13, fontweight="bold")
fig.text(0.02, 0.905, "Brent price, change since the previous year's close. 2026 in amber, every year since 1988 in grey", color="#b8b8b8", fontsize=8.6)
fig.text(0.02, 0.022, "Data to 22 December 2026. Aligned by trading day. Source: EIA.", color="#b8b8b8", fontsize=7.8)

## ---- py-guardar1 ----
fig.savefig("img/ch15-final-py.png", dpi=200, facecolor="black")

## ---- py-paneles ----
fig, panels = plt.subplots(2, 2, figsize=(7, 5.8), facecolor="black")
for ax, (s, t, c, l) in zip(panels.flat, [
        ("brent", "Brent crude oil", "#ffb000", (-100, 155)), ("wti", "WTI crude oil", "#ff7a3d", (-100, 155)),
        ("real", "US dollar in reais", "#3ddc84", (-40, 85)), ("yen", "US dollar in yen", "#4cc3ff", (-40, 85))]):
    d = prepare(prices, s)
    draw_year(ax, d, c, l, step=3)
    v = d[d["year"] == 2026]["change"].iloc[-1]
    ax.set_title(f"{t}: {v:+.0f}%", color=c, fontsize=10, fontweight="bold", loc="left")
fig.subplots_adjust(left=0.075, right=0.985, top=0.86, bottom=0.09, hspace=0.32, wspace=0.18)
fig.text(0.02, 0.95, "Oil's strange year was not a strange year for currencies", color="white", fontsize=12, fontweight="bold")
fig.text(0.02, 0.918, "Change since the previous year's close. Each row has its own scale", color="#b8b8b8", fontsize=8.6)
fig.text(0.02, 0.018, "WTI closed below zero on 20 April 2020; that line continues outside the panel. Sources: EIA and Federal Reserve (H.10).", color="#b8b8b8", fontsize=7)

## ---- py-guardar2 ----
fig.savefig("img/ch15-paneles-py.png", dpi=200, facecolor="black")

## ---- py-guardar3 ----
import json
with open("img/ch15-anios.js", "w", encoding="utf8") as o:
    o.write("window.ANIOS=" + json.dumps({int(a): d["change"].round(1).tolist() for a, d in brent.groupby("year")},
                                         separators=(",", ":")) + ";\n")
