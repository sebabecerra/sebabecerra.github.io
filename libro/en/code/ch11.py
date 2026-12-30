## ---- py-datos ----
import textwrap
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt

flows = pd.read_csv("data/strait_flows.csv")
Hormuz = flows[flows["strait"] == "Hormuz"].copy()
Hormuz["share"] = 100 * Hormuz["mbd"] / Hormuz.groupby("side")["mbd"].transform("sum")
print(Hormuz[["side", "place", "mbd", "share"]].round({"share": 1}).to_string(index=False))
print(Hormuz.groupby("side")["mbd"].sum())

## ---- py-repartir ----
def split_width(values, width, gap):
    values = np.asarray(values, float)
    usable = width - gap * (len(values) - 1)
    w = usable * values / values.sum()
    start = np.concatenate([[0], np.cumsum(w + gap)[:-1]]) - width / 2
    return start, start + w

origin = Hormuz[Hormuz["side"] == "origin"]
print(np.round(split_width(origin["mbd"], 720, 18), 0))
print(np.round(split_width(origin["mbd"], 302, 0), 0))

## ---- py-bezier ----
def bezier(p0, p1, p2, p3, n=60):
    t = np.linspace(0, 1, n)
    return (1 - t)**3 * p0 + 3 * (1 - t)**2 * t * p1 + 3 * (1 - t) * t**2 * p2 + t**3 * p3

def ribbon(a, b, y0, y1):
    """a, b: (left x, right x) at the top and at the bottom."""
    y = bezier(y0, y0 + 0.42 * (y1 - y0), y0 + 0.74 * (y1 - y0), y1)
    left = bezier(a[0], a[0], b[0], b[0])
    right = bezier(a[1], a[1], b[1], b[1])
    return np.concatenate([left, right[::-1]]), np.concatenate([y, y[::-1]])

## ---- py-curva ----
fig, axes = plt.subplots(1, 2, figsize=(7, 3.9), facecolor="#050505")
a, b, y0, y1 = (-360, -110), (-150, -40), 310, 0
axes[0].fill([a[0], a[1], b[1], b[0]], [y0, y0, y1, y1], color="#16a34a")
axes[1].fill(*ribbon(a, b, y0, y1), color="#16a34a")
for i, (x, y, txt) in enumerate([(a[0], y0, "1  start"), (a[0], y0 - 0.42 * 310, "2  pull"),
                                 (b[0], y0 - 0.74 * 310, "3  pull"), (b[0], y1, "4  end")]):
    axes[1].plot(x, y, "o", color="#ffd166", zorder=3)
    axes[1].text(x - 14, y, txt, color="#ffd166", ha="right", va="center", fontsize=9)
axes[1].plot([a[0], a[0]], [y0, y0 - 0.42 * 310], ":", color="#ffd166")
axes[1].plot([b[0], b[0]], [y1, y0 - 0.74 * 310], ":", color="#ffd166")
for ax, t in zip(axes, ["Straight lines: they break at the edges", "Curves: they flow"]):
    ax.set(xlim=(-580, -30), ylim=(-15, 325))
    ax.axis("off")
    ax.set_title(t, color="white", fontsize=10, fontweight="bold", loc="left")
fig.tight_layout()

## ---- py-guardar0 ----
fig.savefig("img/ch11-curva-py.png", dpi=200, bbox_inches="tight", facecolor=fig.get_facecolor())

## ---- py-separar ----
def spread(centres, minimum):
    x = np.array(centres, float)
    for _ in range(200):
        for i in range(len(x) - 1):
            half = (minimum - (x[i + 1] - x[i])) / 2
            if half > 0:
                x[i] -= half
                x[i + 1] += half
    return x

## ---- py-embudo ----
def funnel(ax, d, strait, minimum=74, label_from=0, letter=8.5, offset=32):
    for side, color, edge, y0, y1 in [("origin", "#16a34a", "#4ade80", 330, 20),
                                      ("destination", "#dc2626", "#fca5a5", -330, -20)]:
        z = d[d["side"] == side]
        w0, w1 = split_width(z["mbd"], 720, 18), split_width(z["mbd"], 302, 0)
        share = 100 * z["mbd"].to_numpy() / z["mbd"].sum()
        for a0, a1, b0, b1 in zip(*w0, *w1):
            ax.fill(*ribbon((a0, a1), (b0, b1), y0, y1), facecolor=color, edgecolor=edge, linewidth=0.5)
        shown = share >= label_from
        x = spread(((w0[0] + w0[1]) / 2)[shown], minimum)
        s = np.sign(y0)
        for xi, name, p in zip(x, z["place"][shown], share[shown]):
            ax.text(xi, y0 + s * 12, f"{p:.0f}%", color="white", fontsize=letter + 1.5,
                    fontweight="bold", ha="center", va="bottom" if s > 0 else "top")
            ax.text(xi, y0 + s * (12 + offset), textwrap.fill(name, 10), color="#f2f2f2", fontsize=letter,
                    ha="center", va="bottom" if s > 0 else "top", linespacing=1.05)
    ax.text(0, 0, strait, color="white", fontsize=letter + 2, fontweight="bold", ha="center", va="center")
    ax.set(xlim=(-420, 420), ylim=(-480, 480))
    ax.axis("off")

## ---- py-final ----
fig, ax = plt.subplots(figsize=(7, 7.6), facecolor="#050505")
funnel(ax, Hormuz, "Strait of Hormuz")
ax.text(0, 455, "ORIGIN", color="#ffd166", fontsize=9, fontweight="bold", ha="center")
ax.text(0, -465, "DESTINATION", color="#ffd166", fontsize=9, fontweight="bold", ha="center")
fig.subplots_adjust(left=0.02, right=0.98, top=0.9, bottom=0.05)
fig.text(0.03, 0.955, "Nine in ten barrels of crude leaving through Hormuz go to Asia", color="#ffd166", fontsize=12.3, fontweight="bold")
fig.text(0.03, 0.927, "Crude oil and condensate, first half of 2025: 14.7 million barrels a day", color="#b8b8b8", fontsize=9)
fig.text(0.03, 0.02, "Each ribbon's width is its share of the total. Source: EIA with data from Vortexa, March 2026.", color="#b8b8b8", fontsize=8)

## ---- py-guardar1 ----
fig.savefig("img/ch11-final-py.png", dpi=200, facecolor=fig.get_facecolor())

## ---- py-todos ----
fig, axes = plt.subplots(3, 2, figsize=(7, 9.6), facecolor="#050505")
for ax, strait in zip(axes.flat, flows["strait"].unique()):
    d = flows[flows["strait"] == strait]
    funnel(ax, d, strait, minimum=125, label_from=8, letter=6.5, offset=60)
    total = d.loc[d["side"] == "origin", "mbd"].sum()
    ax.text(0, -55, format(total, ".1f") + " m b/d", color="white", fontsize=7, ha="center", va="center")
fig.subplots_adjust(left=0.01, right=0.99, top=0.93, bottom=0.03, wspace=0.03, hspace=0.05)
fig.text(0.02, 0.972, "Six chokepoints, six different markets", color="#ffd166", fontsize=12.3, fontweight="bold")
fig.text(0.02, 0.95, "Crude oil and condensate, first half of 2025. Ribbons of 8% or more are labelled", color="#b8b8b8", fontsize=9)
fig.text(0.02, 0.012, "Percentages add up to 100 within each panel, but the panels cannot be added together. Source: EIA with data from Vortexa.", color="#b8b8b8", fontsize=7.5)

## ---- py-guardar2 ----
fig.savefig("img/ch11-todos-py.png", dpi=200, facecolor=fig.get_facecolor())
