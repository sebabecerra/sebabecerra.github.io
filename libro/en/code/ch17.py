## ---- py-datos ----
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from matplotlib.patches import Rectangle

market = pd.read_csv("data/market.csv")
print(market.iloc[[0, 1, 239]].T.to_string(header=False))

## ---- py-retornos ----
dates = ["yesterday", "year_end", "ago_1", "ago_5", "ago_10"]
horizons = ["1 day", "This year", "1 year", "5 years", "10 years"]
for horizon, date in zip(horizons, dates):
    market[horizon] = 100 * (market["today"] / market[date] - 1)
market["weight"] = 100 * market["value"] / market["value"].sum()
print(market.loc[[0, 1, 239], ["code", "weight"] + horizons].round(2).to_string(index=False))
print(market[horizons].isna().sum().tolist())

## ---- py-cuenta ----
day = market["1 day"]
before = market["value"] / (1 + day / 100)
index = 100 * (market["value"].sum() / before.sum() - 1)
contribution = 100 * (market["value"] - before) / before.sum()
top_ten = market["weight"].nlargest(10).index
print(len(market), (day > 0).sum(), day.mean().round(2), index.round(2))
print(market["weight"][top_ten].sum().round(1), contribution[top_ten].sum().round(2), contribution.drop(top_ten).sum().round(2))

## ---- py-cuadrar ----
def squarify(area, x, y, width, height):
    # first, from weight to square pixels
    area = np.asarray(area) / np.sum(area) * width * height
    boxes, i = [], 0
    while i < len(area):
        side = min(width, height)
        def worst(row):  # the most stretched box in the row; 1 is a square
            s = row.sum()
            return max(side**2 * row[0] / s**2, s**2 / (side**2 * row[-1]))
        j = i + 1
        while j < len(area) and worst(area[i:j + 1]) <= worst(area[i:j]):
            j += 1  # one more fits if the row gets no worse
        thickness = area[i:j].sum() / side
        pos = 0
        for a in area[i:j]:
            length = a / thickness
            boxes.append((x, y + pos, thickness, length) if width >= height else (x + pos, y, length, thickness))
            pos += length
        if width >= height:  # carry on in the space that is left
            x, width = x + thickness, width - thickness
        else:
            y, height = y + thickness, height - thickness
        i = j
    return np.array(boxes)

print(squarify([6, 6, 4, 3, 2, 2, 1], 0, 0, 6, 4).round(2))

## ---- py-tiras ----
tech = market[market["sector"] == "Technology"].sort_values("weight", ascending=False)
cut = np.append(0, tech["weight"].cumsum() / tech["weight"].sum() * 600)
strips = np.column_stack([cut[:-1], 0 * cut[1:], np.diff(cut), 0 * cut[1:] + 400])
fig, axes = plt.subplots(1, 2, figsize=(7, 2.9))
for ax, boxes, t in zip(axes, (strips, squarify(tech["weight"], 0, 0, 600, 400)), ("In strips", "Nearly square")):
    for x, y, w, h in boxes:
        ax.add_patch(Rectangle((x, y), w, h, facecolor="#78b9ff", edgecolor="white", linewidth=0.8))
    ax.set(xlim=(0, 600), ylim=(400, 0), aspect="equal")
    ax.set_title(t, loc="left", fontsize=9.5)
    ax.axis("off")
fig.tight_layout()
fig.suptitle("The same area is easier to compare when it is nearly square", x=0.02, y=1.05, ha="left", fontweight="bold", fontsize=11.5)
fig.text(0.02, -0.03, "The 32 technology companies. Each box has the same area in both drawings. Simulated data.", color="#666666", fontsize=8)

## ---- py-guardar0 ----
fig.savefig("img/ch17-tiras-py.png", dpi=200, bbox_inches="tight", facecolor="white")

## ---- py-anidar ----
WIDTH, HEIGHT = 1416, 876

def nest(d, levels, box, strip):
    # share out the first level and, inside each box, the next one
    x, y, w, h = box
    group = d.groupby(levels[0], sort=False)["weight"].sum().sort_values(ascending=False, kind="stable")
    rows = []
    for name, p, (gx, gy, gw, gh) in zip(group.index, group, squarify(group, x, y, w, h)):
        rows.append((levels[0], name, p, gx, gy, gw, gh))
        if len(levels) > 1:
            f = min(strip[0], gh / 3)  # strip for the name
            rows += nest(d[d[levels[0]] == name], levels[1:], (gx, gy + f, gw, gh - f), strip[1:])
    return rows

boxes_map = pd.DataFrame(nest(market, ["sector", "industry", "code"], (0, 0, WIDTH, HEIGHT), (22, 14)),
                    columns=["level", "name", "weight", "x", "y", "width", "height"])
print(boxes_map["level"].value_counts().to_dict())
print(boxes_map.head(4).round(1).to_string(index=False))

## ---- py-color ----
cap = dict(zip(horizons, [3, 40, 60, 150, 300]))

def paint(r, cap):
    if np.isnan(r):
        return "#565d68"  # no data
    strength = 0.30 + 0.70 * min(abs(r) / cap, 1)
    pure = np.array([0, 255, 102] if r > 0 else [255, 38, 38])
    return "#%02x%02x%02x" % tuple(np.floor((strength * pure + (1 - strength) * 11) + 0.5).astype(int))

print([paint(r, 3) for r in (-3, -0.5, 0.5, 3, np.nan)])

## ---- py-letra ----
def letter(label, w, h):
    # letter height: whatever the tighter side of the box allows
    t = min((w - 8) / (0.74 * len(label)), 0.40 * h, 40)
    return t if t >= 12 else 0

print([round(letter(*a), 1) for a in (("TEC1", 300, 250), ("MAT12", 30, 20), ("ENE4", 60, 40))])

## ---- py-dibujar ----
sectors = dict(zip(boxes_map.loc[boxes_map["level"] == "sector", "name"],
    ["#78b9ff", "#b793ff", "#22c55e", "#8395ff", "#ff9cbc", "#e7e3ff", "#ff985f", "#f4c84d", "#d8df53", "#b7ece0", "#ff6767"]))
data = market.set_index("code")

def ink(c):
    rgb = np.array([int(c[i:i + 2], 16) for i in (1, 3, 5)]) @ [0.299, 0.587, 0.114]
    return "#0b0b0b" if rgb > 105 else "#f2f2f2"

def draw_map(ax, horizon, boxes_map=boxes_map, k=1.0):  # k shrinks letters and borders in the small maps
    for m in boxes_map.itertuples():
        if m.level == "code":
            e = data.loc[m.name]
            c = sectors[e["sector"]] if horizon == "weight" else paint(e[horizon], cap[horizon])
            v = f"{e['weight']:.1f}%" if horizon == "weight" else ("" if np.isnan(e[horizon]) else f"{e[horizon]:+.1f}%")
            ax.add_patch(Rectangle((m.x, m.y), m.width, m.height, facecolor=c, edgecolor="#0b0b0b", linewidth=0.7 * k))
            t = letter(m.name, m.width, m.height)
            if t:
                ax.text(m.x + 5, m.y + 4, m.name, fontsize=0.35 * k * t, fontweight="bold", color=ink(c), va="top")
            if t and m.height > 2.3 * t + 8 and 0.42 * len(v) * t < m.width - 8:
                ax.text(m.x + 5, m.y + 6 + 1.25 * t, v, fontsize=0.35 * k * max(0.62 * t, 11), color=ink(c), va="top")
        elif k == 1 and m.width > 40:
            is_sector = m.level == "sector"
            label = f"{m.name} {m.weight:.0f}%" if is_sector else m.name
            t = 14.5 if is_sector else 10
            fits = int(m.width / (0.56 * t))
            if len(label) <= fits:
                ax.text(m.x + 4, m.y + (11 if is_sector else 7), label, fontsize=0.35 * t, va="center",
                        color="#ffffff" if is_sector else "#aab2bc", fontweight="bold" if is_sector else "normal")
    ax.set(xlim=(0, WIDTH), ylim=(HEIGHT, 0))
    ax.set_aspect("equal")
    ax.axis("off")

## ---- py-pasos ----
fig, axes = plt.subplots(2, 2, figsize=(7, 4.9), facecolor="#0b0b0b")
for ax, level, t in zip(axes.flat, ("sector", "industry", "code"), ("1. Eleven sectors", "2. Inside, 43 industries", "3. Inside, 240 companies")):
    m = boxes_map[boxes_map["level"] == level]
    for x, y, w, h in m[["x", "y", "width", "height"]].to_numpy():
        ax.add_patch(Rectangle((x, y), w, h, facecolor="#3a4150", edgecolor="#0b0b0b", linewidth=0.7))
    ax.set(xlim=(0, WIDTH), ylim=(HEIGHT, 0), aspect="equal")
    ax.axis("off")
    ax.set_title(t, loc="left", color="#f2f2f2", fontsize=9)
draw_map(axes[1, 1], "1 day", boxes_map[boxes_map["level"] == "code"], 0.45)
axes[1, 1].set_title("4. The return, as colour", loc="left", color="#f2f2f2", fontsize=9)
fig.subplots_adjust(left=0.015, right=0.985, top=0.95, bottom=0.01, wspace=0.03, hspace=0.1)

## ---- py-guardar1 ----
fig.savefig("img/ch17-pasos-py.png", dpi=200, facecolor=fig.get_facecolor())

## ---- py-peso ----
def sheet(horizon, title, subtitle, note):
    fig = plt.figure(figsize=(7, 5.05), facecolor="#0b0b0b")
    draw_map(fig.add_axes([0.0085, 0.045, 0.983, 0.858]), horizon)
    fig.text(0.0085, 0.957, title, color="#ffb000", fontsize=12.5, fontweight="bold")
    fig.text(0.0085, 0.92, subtitle, color="#b8b8b8", fontsize=8.4)
    fig.text(0.0085, 0.016, note, color="#b8b8b8", fontsize=7.4)
    return fig

fig = sheet("weight", "Ten companies make up a third of this market", "240 companies of an invented market. Area: weight in the index. Colour: sector", "Simulated data. The percentage in each box and sector is a share of the whole index.")

## ---- py-guardar2 ----
fig.savefig("img/ch17-peso-py.png", dpi=200, facecolor=fig.get_facecolor())

## ---- py-final ----
fig = sheet("1 day", "Most companies rose and the index fell", "One-day return of 240 invented companies. Area: weight in the index. Green up, red down, dark barely moved", "Simulated data. Colour reaches full strength at 3%.")

## ---- py-guardar3 ----
fig.savefig("img/ch17-final-py.png", dpi=200, facecolor=fig.get_facecolor())

## ---- py-horizontes ----
fig, axes = plt.subplots(2, 2, figsize=(7, 5.1), facecolor="#0b0b0b")
for ax, horizon in zip(axes.flat, horizons[1:]):
    draw_map(ax, horizon, boxes_map[boxes_map["level"] == "code"], 0.45)
    r = market[horizon].dropna()
    ax.set_title(f"{horizon}: up {100 * (r > 0).mean():.0f}%", loc="left", color="#f2f2f2", fontsize=9)
    print(horizon, len(r), round(100 * (r > 0).mean()), r.median().round(1))
fig.subplots_adjust(left=0.015, right=0.985, top=0.865, bottom=0.05, wspace=0.03, hspace=0.11)
fig.text(0.015, 0.95, "Over ten years almost everything is green, and that is not good news", color="#ffb000", fontsize=12, fontweight="bold")
fig.text(0.015, 0.915, "The same map over four horizons. Grey marks companies that did not exist yet", color="#b8b8b8", fontsize=8.4)
fig.text(0.015, 0.015, "Simulated data. Colour reaches full strength at 40, 60, 150 and 300%, depending on the horizon.", color="#b8b8b8", fontsize=7.4)

## ---- py-guardar4 ----
fig.savefig("img/ch17-horizontes-py.png", dpi=200, facecolor=fig.get_facecolor())

## ---- py-guardar5 ----
import json
rows = [[e["code"], e["company"], e["sector"], e["industry"], round(e["weight"], 3)]
         + [None if np.isnan(e[p]) else round(e[p], 3) for p in horizons] for _, e in market.iterrows()]
with open("img/ch17-mapa.js", "w", encoding="utf8") as o:
    o.write("window.BOLSA=" + json.dumps(dict(e=rows, c=sectors), ensure_ascii=False, separators=(",", ":")) + ";\n")
