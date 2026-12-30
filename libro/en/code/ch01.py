## ---- py-datos ----
import pandas as pd
import matplotlib.pyplot as plt

league = pd.read_csv("data/league_2026.csv")
print(league.head(4))

## ---- py-primero ----
alphabetical = league.sort_values("team")

fig, ax = plt.subplots(figsize=(7, 3.8))
ax.bar(alphabetical["team"], alphabetical["points"])

## ---- py-guardar1 ----
fig.savefig("img/ch01-primero-py.png", dpi=200, bbox_inches="tight")

## ---- py-neutro ----
def ranking(colours, title, subtitle="", weight="normal"):
    fig, ax = plt.subplots(figsize=(7, 5))
    fig.subplots_adjust(left=0.29, right=0.98, top=0.88, bottom=0.07)
    bars = ax.barh(league["team"], league["points"], color=colours, height=0.72)
    ax.bar_label(bars, padding=4, fontsize=9)
    ax.invert_yaxis()  # first place on top
    ax.set_xlim(0, 70)
    ax.set_xticks([])
    ax.tick_params(length=0)
    ax.spines[:].set_visible(False)
    fig.suptitle(title, x=0.02, ha="left", fontweight=weight)
    fig.text(0.02, 0.905, subtitle, color="#666666", fontsize=9.5)
    fig.text(0.02, 0.02, "Source: Chile's Liga de Primera 2026, final table. Points in 30 matches.", color="#666666", fontsize=7.5)
    return fig, ax

fig, ax = ranking("#8fa3b8", "Points by team, Liga de Primera 2026")

## ---- py-guardar2 ----
fig.savefig("img/ch01-neutro-py.png", dpi=200, bbox_inches="tight")

## ---- py-funcion ----
def highlight(chosen, title, subtitle):
    colours = [chosen.get(e, "#d5d9de") for e in league["team"]]
    return ranking(colours, title, subtitle, weight="bold")

## ---- py-lideres ----
leaders = ["Colo Colo", "Universidad de Chile", "Universidad Católica"]

fig, ax = highlight(
    dict.fromkeys(leaders, "#257de0"),
    "Three teams played a different championship",
    "Third place finished 11 points above fourth, the same gap as between 4th and 15th",
)

## ---- py-guardar3 ----
fig.savefig("img/ch01-lideres-py.png", dpi=200, bbox_inches="tight")

## ---- py-final ----
fig, ax = highlight(
    {"Cobresal": "#257de0", "Unión La Calera": "#f47230"},
    "Unión La Calera went down on the same points as Cobresal",
    "Both finished on 33. Goal difference separated them",
)
ax.text(38, "Cobresal", "safe, goal difference −11", va="center", fontsize=9.5)
ax.text(38, "Unión La Calera", "relegated, goal difference −16", va="center", fontsize=9.5, fontweight="bold")

## ---- py-guardar4 ----
fig.savefig("img/ch01-final-py.png", dpi=200, bbox_inches="tight")

## ---- py-eje ----
extremes = league.iloc[[0, -1]]
fig, axs = plt.subplots(1, 2, figsize=(7.6, 1.9), sharey=True)
for ax, start in zip(axs, [0, 25]):
    bars = ax.barh(extremes["team"], extremes["points"], color="#257de0", height=0.55)
    ax.bar_label(bars, padding=4)
    ax.set_xlim(start, start + (65 - start) * 1.2)
    ax.set_xticks([start, 65])
    ax.set_title(f"The axis starts at {start}", loc="left", fontsize=11, fontweight="bold")
    ax.spines[["top", "right", "left"]].set_visible(False)
    ax.tick_params(length=0)
axs[0].invert_yaxis()

## ---- py-guardar5 ----
fig.savefig("img/ch01-eje-py.png", dpi=200, bbox_inches="tight")
