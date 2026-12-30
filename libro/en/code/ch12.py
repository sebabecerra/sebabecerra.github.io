## ---- py-datos ----
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt

returns = pd.read_csv("data/returns.csv")
return_pct = returns["return_pct"]
average = return_pct.mean()
near = ((return_pct - average).abs() <= 2).sum()
print(returns.tail(3).to_string(index=False))
print(round(average, 1), near, round(100 * (return_pct > 0).mean()))

## ---- py-primero ----
fig, ax = plt.subplots(figsize=(7, 3))
ax.hist(return_pct, bins=30)
ax.set_title("What the software gives you", loc="left")
ax.set_ylabel("years")

## ---- py-guardar0 ----
fig.savefig("img/ch12-primero-py.png", dpi=200, bbox_inches="tight")

## ---- py-fichas ----
def stack_years(d, width=10):
    d = d.sort_values("year").copy()
    d["bin"] = np.floor(d["return_pct"] / width) * width
    d["row"] = d.groupby("bin").cumcount()
    return d

tiles = stack_years(returns)
print(tiles.tail(3).to_string(index=False))
print(tiles["bin"].value_counts().sort_index().to_string())

## ---- py-anchos ----
fig, panels = plt.subplots(1, 3, figsize=(7, 3.4))
for ax, a, t in zip(panels, [5, 10, 20], ["5 points: many peaks", "10 points: the shape shows", "20 points: the shape is lost"]):
    d = stack_years(returns, a)
    ax.bar(d["bin"], 0.8, a * 0.9, bottom=d["row"], align="edge", color="#257de0")
    ax.set_title(t, loc="left", fontsize=9)
    ax.set_yticks([])
    ax.set_xticks([-40, 0, 40], ["-40%", "0%", "40%"])
    ax.spines[["top", "right", "left"]].set_visible(False)
fig.tight_layout()
fig.suptitle("The same index with three bin widths", x=0.02, y=1.05, ha="left", fontweight="bold")
fig.text(0.02, -0.03, "Simulated data: an invented index over 150 years.", color="#666666", fontsize=8)

## ---- py-guardar1 ----
fig.savefig("img/ch12-anchos-py.png", dpi=200, bbox_inches="tight")

## ---- py-esquinas ----
def corners(x, y, w=84, h=38, r=7):
    """x, y: bottom left corner; r: radius of the corners."""
    t = np.linspace(0, np.pi / 2, 8)
    cx = [x + w - r, x + r, x + r, x + w - r]
    cy = [y + h - r, y + h - r, y + r, y + r]
    px = [cx[k] + r * np.cos(t + k * np.pi / 2) for k in range(4)]
    py = [cy[k] + r * np.sin(t + k * np.pi / 2) for k in range(4)]
    return np.concatenate(px), np.concatenate(py)

print(len(corners(0, 0)[0]))

## ---- py-colores ----
colours = {-40: "#cf3a2f", -30: "#ff5a36", -20: "#f39c4a", -10: "#cfcb5d", 0: "#8fd07a",
           10: "#54d49a", 20: "#40c8c8", 30: "#2b8fd8", 40: "#2563b8"}

def ink(colour):
    """black or white, depending on how light the background is."""
    rgb = [int(colour[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    lin = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055)**2.4 for c in rgb]
    light = 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]
    return "#ffffff" if light < 0.18 else "#111111"

print({k: ink(c) for k, c in colours.items()})

## ---- py-final ----
fig, ax = plt.subplots(figsize=(7, 10.4), facecolor="#000000")
latest = tiles["year"].max()
for f in tiles.itertuples():
    x, y = (f.bin + 40) / 10 * 88, f.row * 42
    c = "#111111" if f.year == latest else colours[f.bin]
    edge = "#f5f0d6" if f.year == latest else c
    ax.fill(*corners(x, y), facecolor=c, edgecolor=edge, linewidth=1.4 if f.year == latest else 0)
    ax.text(x + 42, y + 18, f.year, ha="center", va="center", fontsize=8.5, fontweight="bold",
            color="#f5f0d6" if f.year == latest else ink(c))
for k in range(-40, 51, 10):
    ax.text((k + 40) / 10 * 88 - 2, -14, f"{k}%", color="#efe5bf", fontsize=9, ha="center", va="top")
ax.set_aspect("equal")
ax.set(xlim=(-30, 9 * 88 + 26), ylim=(-50, 36 * 42))
ax.axis("off")
fig.subplots_adjust(left=0.01, right=0.99, top=0.9, bottom=0.03)
fig.text(0.04, 0.955, "The average year almost never happens", color="#ff5b32", fontsize=17, fontweight="bold")
fig.text(0.04, 0.91, "Annual return of an invented index, years 1 to 150. The average is 8.4%,\nand only 16 years came within 2 points of it", color="#efe5bf", fontsize=9.5, linespacing=1.4)
fig.text(0.04, 0.012, "Each tile is one year. The dark one is the latest, year 150. Simulated data.", color="#b8b8b8", fontsize=8)

## ---- py-guardar2 ----
fig.savefig("img/ch12-final-py.png", dpi=200, facecolor=fig.get_facecolor())
