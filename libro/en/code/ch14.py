## ---- py-datos ----
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt

funds = pd.read_csv("data/fund_nodes.csv").fillna("")
holdings = pd.read_csv("data/fund_edges.csv")
print(funds.head(3).to_string(index=False))
print(holdings.head(3).to_string(index=False))
print(len(funds), len(holdings), funds["type"].value_counts().to_dict())

## ---- py-numeros ----
number = funds.index.to_series().set_axis(funds["fund"])
links = np.column_stack([number[holdings["from"]], number[holdings["to"]]])
degree = np.bincount(links.ravel(), minlength=len(funds)) + 1
received = np.bincount(links[:, 1], minlength=len(funds))
manager = funds["manager"].to_numpy()
same = manager[links[:, 0]] == manager[links[:, 1]]
print(round(100 * same.mean()))
print(funds.assign(received=received).nlargest(3, "received").to_string(index=False))

## ---- py-fuerzas ----
def forces(p, steps):
    p = p.copy()
    for s in range(steps):
        # everyone pushes everyone, harder if they have more links
        d = p[:, None, :] - p[None, :, :]
        push = 0.02 * np.outer(degree, degree) / ((d**2).sum(axis=2) + 0.001)
        f = (d * push[:, :, None]).sum(axis=1)
        # linked funds pull each other
        v = p[links[:, 1]] - p[links[:, 0]]
        length = np.sqrt((v**2).sum(axis=1, keepdims=True)) + 1e-6
        pull = 1.5 * np.log1p(length) * v / length
        np.add.at(f, links[:, 0], pull)
        np.add.at(f, links[:, 1], -pull)
        # a gentle gravity keeps them from drifting away
        f -= 0.05 * degree[:, None] * p
        # each one moves a little, and less every time
        t = np.sqrt((f**2).sum(axis=1, keepdims=True))
        p += f / t * np.minimum(0.1 * t, 1.01 - s / steps)
    return p

## ---- py-inicio ----
n = len(funds)
order = np.empty(n, int)
order[np.lexsort((funds["fund"], manager))] = np.arange(n)
angle = 2 * np.pi * order / n
start = 5 * np.column_stack([np.cos(angle), np.sin(angle)])
position = forces(start, 300)

## ---- py-colores ----
largest = [f"G{i:02d}" for i in range(1, 41)]
largest = sorted(largest, key=lambda a: -(manager == a).sum())[:8]
colours = dict(zip(largest, ["#257de0", "#f47230", "#2e9e5b", "#8e5bd0", "#d43d51", "#17a2b8", "#9c6b30", "#e377c2"]))
colour = np.array([colours.get(a, "#aab2bc") for a in manager])
colour[funds["type"] == "private"] = "#191919"
print(largest)

## ---- py-pasos ----
fig, panels = plt.subplots(1, 3, figsize=(7, 2.9))
for ax, p, t in zip(panels, [start, forces(start, 30), position], ["at the start", "30 steps", "300 steps"]):
    ax.plot(*p[links].transpose(2, 1, 0), color="#9aa3ad", linewidth=0.15)
    ax.scatter(*p.T, s=2.5, color=colour, zorder=3)
    ax.set_title(t, fontsize=10, loc="left")
    ax.set_aspect("equal")
    ax.axis("off")
fig.tight_layout()
fig.suptitle("Forces arrange the network without being told how", x=0.02, y=1.06, ha="left", fontweight="bold")
fig.text(0.02, -0.04, "Simulated network: 659 funds and 1,500 invented holdings.", color="#666666", fontsize=8)

## ---- py-guardar0 ----
fig.savefig("img/ch14-pasos-py.png", dpi=200, bbox_inches="tight", facecolor="white")

## ---- py-cuarenta ----
anchors = np.array([[228, 26, 28], [55, 126, 184], [77, 175, 74], [152, 78, 163], [255, 127, 0], [255, 255, 51],
                  [166, 86, 40], [247, 129, 191], [153, 153, 153]])  # nine well-known colours; the rest are blends
k = np.linspace(0, 8, 40)
forty = ["#%02x%02x%02x" % tuple(np.floor([np.interp(x, range(9), anchors[:, j]) for j in range(3)]).astype(int)) for x in k]
house_colour = dict(zip([f"G{i:02d}" for i in range(1, 41)], forty))
fund_colour = np.array([house_colour.get(a, "#000000") for a in manager])
thickness = 0.2 + 8 * holdings["percent"].to_numpy() / 100
print(forty[:3], thickness.round(2)[:3])

## ---- py-total ----
fig, ax = plt.subplots(figsize=(7, 7.4), facecolor="#eeeeff")
for (a, b), c, w in zip(links, fund_colour[links[:, 0]], thickness):
    ax.annotate("", xy=position[b], xytext=position[a],
                arrowprops=dict(arrowstyle="-|>,head_width=0.08,head_length=0.16", color=c, linewidth=w, alpha=0.85,
                                shrinkA=0, shrinkB=2, connectionstyle="arc3,rad=0.2"))
for t, m in (("mutual", "o"), ("investment", "s"), ("private", "D")):
    k = (funds["type"] == t).to_numpy()
    ax.scatter(*position[k].T, s=46 if m != "D" else 30, marker=m, color=fund_colour[k], edgecolor="#333333", linewidth=0.25, zorder=3)
for (x, y), t in zip(position, funds["fund"]):
    ax.text(x, y - 0.24, t, fontsize=2.4, ha="center", va="top", zorder=4)
ax.set_aspect("equal")
ax.axis("off")
fig.subplots_adjust(left=0.005, right=0.995, top=0.93, bottom=0.005)
fig.text(0.5, 0.965, "Fund interconnection: TOTAL", fontsize=12, fontweight="bold", ha="center")
fig.text(0.5, 0.942, "659 funds and 1,500 holdings, one colour per manager, thickness by percentage. Simulated network", fontsize=8, ha="center")

## ---- py-guardar4 ----
fig.savefig("img/ch14-total-py.png", dpi=300, facecolor=fig.get_facecolor())

## ---- py-final ----
fig, ax = plt.subplots(figsize=(7, 8))
for (a, b), c in zip(links, colour[links[:, 0]]):
    ax.annotate("", xy=position[b], xytext=position[a],
                arrowprops=dict(arrowstyle="-|>,head_width=0.09,head_length=0.18", color=c, alpha=0.45, linewidth=0.35,
                                shrinkA=0, shrinkB=2, connectionstyle="arc3,rad=0.12"))
for t, m, name in [("mutual", "o", "mutual fund"), ("investment", "s", "investment fund"), ("private", "D", "private fund")]:
    k = (funds["type"] == t).to_numpy()
    ax.scatter(*position[k].T, s=9 + 9 * received[k], marker=m, color=colour[k], edgecolor="white", linewidth=0.4, zorder=3)
    ax.scatter([], [], s=30, marker=m, color="#191919" if m == "D" else "#7b8794", label=name)
for a in largest:
    x, y = np.median(position[manager == a], axis=0)
    ax.text(x, y, a, fontsize=10, fontweight="bold", ha="center", va="center", zorder=5,
            bbox=dict(facecolor="white", edgecolor=colours[a], boxstyle="round,pad=0.25", linewidth=1.2, alpha=0.9))
ax.legend(loc="lower left", frameon=False, fontsize=8.5, handletextpad=0.2)
ax.set_aspect("equal")
ax.axis("off")
fig.subplots_adjust(left=0.01, right=0.99, top=0.91, bottom=0.04)
fig.text(0.02, 0.965, "Three in four investments between funds stay in the family", fontsize=12.6, fontweight="bold")
fig.text(0.02, 0.94, "Each mark is a fund and each arrow runs from the investor to the fund that receives. Colour: the eight largest managers", color="#666666", fontsize=8.1)
fig.text(0.02, 0.015, "A larger mark receives money from more funds. Position has no units. Simulated network of 659 invented funds.", color="#666666", fontsize=7.4)

## ---- py-guardar1 ----
fig.savefig("img/ch14-final-py.png", dpi=200, facecolor="white")

## ---- py-vecinos ----
focus = number["G01-04"]
incoming = holdings[links[:, 1] == focus].sort_values("percent", ascending=False, kind="stable")
outgoing = holdings[links[:, 0] == focus].sort_values("percent", ascending=False, kind="stable")
print(len(incoming), len(outgoing), outgoing["percent"].sum().round(1), outgoing["percent"].max())

fig, ax = plt.subplots(figsize=(7, 4.9), facecolor="#eeeeff")
for table, x, other_end, c in ((incoming, -1, "from", "#257de0"), (outgoing, 1, "to", "#c42b3a")):
    y = np.linspace(1, -1, len(table))
    for h, name, p in zip(y, table[other_end], table["percent"]):
        ax.annotate("", xy=(0, 0) if x < 0 else (x, h), xytext=(x, h) if x < 0 else (0, 0),
                    arrowprops=dict(arrowstyle="-|>", color=c, linewidth=0.5 + p / 5, alpha=0.6, shrinkA=8, shrinkB=11,
                                    connectionstyle=f"arc3,rad={0.12 * h * x:.3f}"))
        a = manager[number[name]]
        ax.scatter(x, h, s=70, color=house_colour.get(a, "#000000"), edgecolor="#333333", linewidth=0.5, zorder=3,
                   marker=dict(mutual="o", investment="s", private="D")[funds["type"][number[name]]])
        ax.text(x * 1.06, h, f"{name}  {p:.1f}%", fontsize=8.6, va="center", ha="right" if x < 0 else "left")
ax.scatter(0, 0, s=330, color=house_colour["G01"], edgecolor="#333333", linewidth=0.8, zorder=4)
ax.text(0, -0.17, "G01-04", fontsize=10, fontweight="bold", ha="center", zorder=5)
ax.text(-1, 1.16, "Invest in G01-04", color="#12519b", fontsize=9.5, fontweight="bold", ha="center")
ax.text(1, 1.16, "G01-04 invests in", color="#a11d2b", fontsize=9.5, fontweight="bold", ha="center")
ax.set(xlim=(-1.5, 1.5), ylim=(-1.12, 1.28))
ax.axis("off")
fig.subplots_adjust(left=0.01, right=0.99, top=0.9, bottom=0.06)
fig.text(0.02, 0.945, "G01-04 holds 71% of its portfolio in eleven other funds", fontsize=12, fontweight="bold")
fig.text(0.02, 0.905, "Share of each fund's portfolio that goes to the next one. The thickness of the arrow is that share", color="#555555", fontsize=8.6)
fig.text(0.02, 0.02, "Circle: mutual fund. Square: investment fund. Diamond: private fund. One colour per manager. Simulated network.", color="#555555", fontsize=7.6)

## ---- py-guardar5 ----
fig.savefig("img/ch14-vecinos-py.png", dpi=200, facecolor=fig.get_facecolor())

## ---- py-ola ----
portfolio = np.zeros((n, n))
portfolio[links[:, 0], links[:, 1]] = holdings["percent"] / 100
focus = number["G01-17"]
step = portfolio[:, focus]
exposure = step.copy()
for _ in range(60):
    step = portfolio @ step
    exposure += step
exposure[focus] = 0
print([int((exposure > u).sum()) for u in (0, 0.001, 0.01)])

## ---- py-impacto ----
fig, panels = plt.subplots(1, 2, figsize=(7, 4))
for ax, k, t in zip(panels, [exposure > 0, exposure > 0.001], ["who is linked", "how much is at stake"]):
    ax.plot(*position[links].transpose(2, 1, 0), color="#c9cfd6", linewidth=0.15)
    ax.scatter(*position[~k].T, s=4, color="#cfd5db", zorder=2)
    ax.scatter(*position[k].T, s=12, color="#f47230", zorder=3)
    ax.scatter(*position[focus], s=60, color="#191919", marker="*", zorder=4)
    ax.set_title(t, fontsize=10, loc="left")
    ax.set_aspect("equal")
    ax.axis("off")
fig.tight_layout()
fig.suptitle("Of 314 funds linked to G01-17, few have anything at stake", x=0.02, y=1.05, ha="left", fontweight="bold")
fig.text(0.02, -0.03, "Left: any link, direct or through others. Right: more than 0.1% of the portfolio. Simulated network.", color="#666666", fontsize=8)

## ---- py-guardar2 ----
fig.savefig("img/ch14-ola-py.png", dpi=200, bbox_inches="tight", facecolor="white")

## ---- py-guardar3 ----
import json
with open("img/ch14-red.js", "w", encoding="utf8") as o:
    o.write("window.RED=" + json.dumps(dict(
        n=[[a, b, "mutual investment private".split().index(t), round(x, 1), round(-y, 1), int(r), c, k]
           for (a, b, t), (x, y), r, c, k in zip(funds.to_numpy(), position, received, colour, fund_colour)],
        e=[[int(a), int(b), float(p)] for (a, b), p in zip(links, holdings["percent"])]), separators=(",", ":")) + ";\n")
