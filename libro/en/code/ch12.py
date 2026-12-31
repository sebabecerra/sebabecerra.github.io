## ---- py-datos ----
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt

monthly = pd.read_csv("data/monthly_index.csv")
print(monthly.head(3).to_string(index=False))
print(len(monthly))

## ---- py-retornos ----
december = monthly[monthly["month"].str[5:7] == "12"]
returns = pd.DataFrame({
    "year": december["month"].str[:4].astype(int),
    "return_pct": (100 * (december["level"] / december["level"].shift() - 1)).round(1),
}).dropna().reset_index(drop=True)
print(returns.tail(3).to_string(index=False))

## ---- py-resumen ----
return_pct = returns["return_pct"]
average = return_pct.mean()
near = ((return_pct - average).abs() <= 2).sum()
print(len(return_pct), round(average, 1), near, round(100 * (return_pct > 0).mean()))
print(return_pct.min(), return_pct.max())

## ---- py-primero ----
fig, ax = plt.subplots(figsize=(7, 3))
ax.hist(return_pct, bins=30)
ax.set_title("What the software gives you", loc="left")
ax.set_ylabel("years")

## ---- py-guardar0 ----
fig.savefig("img/ch12-primero-py.png", dpi=200, bbox_inches="tight")

## ---- py-columnas ----
def to_bin(r, width=10):
    return np.floor(np.asarray(r) / width).astype(int) * width

print(to_bin([14.7, 3, -3, -44]))

returns["bin"] = to_bin(return_pct).clip(-50, 50)
print(returns["bin"].value_counts().sort_index().to_frame().T.to_string(index=False))

## ---- py-anchos ----
fig, panels = plt.subplots(1, 3, figsize=(7, 2.9))
for ax, a, t in zip(panels, [5, 10, 20], ["5 points: many peaks", "10 points: the shape shows", "20 points: the shape is lost"]):
    x, n = np.unique(to_bin(return_pct, a), return_counts=True)
    ax.bar(x, n, a * 0.9, align="edge", color="#257de0")
    ax.set_title(t, loc="left", fontsize=8.5)
    ax.set_yticks([])
    ax.set_xticks([-40, 0, 40], ["-40%", "0%", "40%"])
    ax.spines[["top", "right", "left"]].set_visible(False)
fig.tight_layout()
fig.suptitle("The same index with three column widths", x=0.02, y=1.05, ha="left", fontweight="bold")
fig.text(0.02, -0.03, "Simulated data: an invented index.", color="#666666", fontsize=8)

## ---- py-guardar1 ----
fig.savefig("img/ch12-anchos-py.png", dpi=200, bbox_inches="tight")

## ---- py-filas ----
tiles = returns.sort_values(["bin", "return_pct", "year"])  # worst to best within each column
tiles["row"] = tiles.groupby("bin").cumcount()  # the first tile goes in row 0
print(tiles[tiles["bin"] == 40].to_string(index=False))

## ---- py-coordenadas ----
tile_w, tile_h, gap = 84, 38, 4  # size of one tile, as in the original
tiles["x"] = (tiles["bin"] + 50) // 10 * (tile_w + gap)
tiles["y"] = tiles["row"] * (tile_h + gap)
print(tiles[tiles["year"] == 2025].to_string(index=False))

## ---- py-esquinas ----
def corners(x, y, r=7):
    """x, y: bottom left corner of the tile; r: radius."""
    t = np.linspace(0, np.pi / 2, 8)
    cx = [x + tile_w - r, x + r, x + r, x + tile_w - r]
    cy = [y + tile_h - r, y + tile_h - r, y + r, y + r]
    px = [cx[k] + r * np.cos(t + k * np.pi / 2) for k in range(4)]
    py = [cy[k] + r * np.sin(t + k * np.pi / 2) for k in range(4)]
    return np.concatenate(px), np.concatenate(py)

px, py = corners(0, 0)
fig, ax = plt.subplots(figsize=(7, 3.6))
ax.fill(px, py, color="#8fd07a")
ax.plot(px, py, "o", color="black", markersize=4)
ax.set_aspect("equal")
ax.set_title("A tile is 32 points, eight per corner", loc="left", fontweight="bold")
ax.spines[["top", "right"]].set_visible(False)

## ---- py-guardar2 ----
fig.savefig("img/ch12-ficha-py.png", dpi=200, bbox_inches="tight")

## ---- py-cuerpo ----
shapes = [corners(x, y) for x, y in zip(tiles["x"], tiles["y"])]  # the 32 points of each of the 151 tiles
print(len(shapes), len(shapes[0][0]))

## ---- py-colores ----
colours = {-50: "#a51d2d", -40: "#a51d2d", -30: "#cf3a2f", -20: "#ff5a36", -10: "#f39c4a", 0: "#cfcb5d",
           10: "#8fd07a", 20: "#54d49a", 30: "#40c8c8", 40: "#2b8fd8", 50: "#2563b8"}

def ink(colour):
    """black or white, depending on how light the background is."""
    rgb = [int(colour[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    lin = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055)**2.4 for c in rgb]
    light = 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]
    return "#ffffff" if light < 0.18 else "#111111"

print({k: ink(c) for k, c in colours.items()})

## ---- py-pintar ----
latest = tiles["year"] == tiles["year"].max()  # the tile for the latest year is dark with a light edge
tiles["colour"] = tiles["bin"].map(colours).mask(latest, "#111111")
tiles["edge"] = tiles["colour"].mask(latest, "#f5f0d6")
tiles["letter"] = tiles["colour"].map(ink).mask(latest, "#f5f0d6")
print(tiles[["year", "return_pct", "colour", "letter"]].tail(3).to_string(index=False))

## ---- py-pasos ----
fig, panels = plt.subplots(1, 4, figsize=(9, 3.55), facecolor="black")
for step, (ax, t) in enumerate(zip(panels, ["1. One point per year", "2. From point to tile", "3. The colour of the column", "4. The year, with the latest highlighted"]), 1):
    for (px, py), f in zip(shapes, tiles.itertuples()):
        cx, cy = f.x + tile_w / 2, f.y + tile_h / 2
        if step == 1:
            ax.plot(cx, cy, ".", color="#efe5bf", markersize=2)
        elif step < 4:
            ax.fill(px, py, color="#777777" if step == 2 else colours[f.bin], linewidth=0)
        else:
            ax.fill(px, py, facecolor=f.colour, edgecolor=f.edge, linewidth=0.5)
            ax.text(cx, cy, f.year, color=f.letter, fontsize=2.8, ha="center", va="center")
    ax.set(aspect="equal", xlim=(-10, 974), ylim=(-10, 1440))
    ax.axis("off")
    ax.set_title(t, loc="left", color="#efe5bf", fontsize=7.5)
fig.subplots_adjust(left=0.01, right=0.99, top=0.91, bottom=0.02, wspace=0.04)

## ---- py-guardar3 ----
fig.savefig("img/ch12-pasos-py.png", dpi=250, facecolor="black")

## ---- py-final ----
fig, ax = plt.subplots(figsize=(7, 11.1), facecolor="black")
for (px, py), f in zip(shapes, tiles.itertuples()):
    ax.fill(px, py, facecolor=f.colour, edgecolor=f.edge, linewidth=1)
    ax.text(f.x + tile_w / 2, f.y + tile_h / 2, f.year, color=f.letter, fontsize=7.4, fontweight="bold",
            ha="center", va="center_baseline")
for k in colours:
    ax.text((k + 50) / 10 * (tile_w + gap) + tile_w / 2, -18, f"{k}%", color="#efe5bf", fontsize=9, ha="center", va="top")
ax.set(aspect="equal", xlim=(-6, 970), ylim=(-50, 1432))
ax.axis("off")
fig.subplots_adjust(left=0.02, right=0.98, top=0.9, bottom=0.045)
fig.text(0.03, 0.963, "The average year almost never happens", color="#ff5b32", fontsize=19, fontweight="bold")
fig.text(0.03, 0.922, "Annual return of an invented index, 1875 to 2025. The average is 11.1%,\nand only 13 of 151 years came within 2 points of it", color="#efe5bf", fontsize=9.5, linespacing=1.4)
fig.text(0.03, 0.012, "Each column starts at the number below it and spans 10 points; the end columns gather the rest.\nSimulated data: they are not what happened in those years.", color="#b8b8b8", fontsize=7.5, linespacing=1.4)

## ---- py-guardar4 ----
fig.savefig("img/ch12-final-py.png", dpi=200, facecolor="black")
