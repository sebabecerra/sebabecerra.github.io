## ---- py-datos ----
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from scipy import stats

all_years = pd.read_csv("data/co2_gdp.csv")
countries = all_years[all_years["year"] == 2022].set_index("iso")
print(len(countries))
print(countries.loc[["CHL", "IND", "USA"]].to_string())

## ---- py-primero ----
fig, ax = plt.subplots(figsize=(6, 3.6))
ax.scatter(countries["gdp_pc"], countries["co2_pc"])
b, a = np.polyfit(countries["gdp_pc"], countries["co2_pc"], 1)
ax.axline((0, a), slope=b)

## ---- py-guardar1 ----
fig.savefig("img/ch08-primero-py.png", dpi=200, bbox_inches="tight")

## ---- py-modelo ----
x, y = np.log(countries["gdp_pc"]), np.log(countries["co2_pc"])
model = stats.linregress(x, y)
t = stats.t.ppf(0.975, len(x) - 2)
print(round(model.slope, 2), "[", round(model.slope - t * model.stderr, 2), ",",
      round(model.slope + t * model.stderr, 2), "]  R2 =", round(model.rvalue**2, 2))

## ---- py-circulos ----
circles = countries.loc[["CHL", "BRA", "IND"], "population"]
k = circles / circles.max()
print((1 / k).round(1).to_dict())

fig, axs = plt.subplots(1, 2, figsize=(7, 2.7))
for ax, radius, sub in [(axs[0], k, "Radius follows the data (wrong)"), (axs[1], np.sqrt(k), "Area follows the data (right)")]:
    for r, cx, name in zip(radius, [0.15, 0.75, 2.1], ["Chile", "Brazil", "India"]):
        ax.add_patch(plt.Circle((cx, r), r, facecolor="#7bb0ed", edgecolor="#12519b", linewidth=0.6))
        ax.text(cx, -0.22, name, ha="center", fontsize=9.5)
    ax.set(xlim=(-0.2, 3.15), ylim=(-0.3, 2.05), aspect="equal")
    ax.set_title(sub, fontsize=10)
    ax.axis("off")
fig.tight_layout()

def title(fig, title, sub, note):
    h = fig.get_figheight()
    fig.suptitle(title, x=0.02, y=1 + 0.45 / h, ha="left", fontweight="bold")
    fig.text(0.02, 1 + 0.1 / h, sub, color="#666666", fontsize=9.5)
    fig.text(0.02, -0.02, note, color="#666666", fontsize=8, va="top")

title(fig, "Radius or area: same population, two impressions", "Population of Chile, Brazil and India in 2022", "Sources: Global Carbon Project and Maddison Project, via Our World in Data.")

## ---- py-guardar2 ----
fig.savefig("img/ch08-circulos-py.png", dpi=200, bbox_inches="tight")

## ---- py-bandas ----
new_x = np.log(np.geomspace(650, 135000, 100))

def curve(x0):
    n, s = len(x), np.std(y - model.intercept - model.slope * x) * np.sqrt(len(x) / (len(x) - 2))
    h = 1 / n + (x0 - x.mean())**2 / ((x - x.mean())**2).sum()
    mean_ = model.intercept + model.slope * x0
    return mean_, t * s * np.sqrt(h), t * s * np.sqrt(1 + h)

m, e, ep = curve(np.log(22929))
print(np.exp([m, m - ep, m + ep]).round(1))

def tidy_up(ax):
    ax.set_xscale("log")
    ax.set_yscale("log")
    ax.set_xticks([1000, 3000, 10000, 30000, 100000], [f"{v:,}".replace(",", ",") for v in [1000, 3000, 10000, 30000, 100000]])
    ax.set_yticks([0.1, 0.3, 1, 3, 10, 30], ["0.1", "0.3", "1", "3", "10", "30"])
    ax.minorticks_off()
    ax.grid(color="#ebebeb")
    ax.set_axisbelow(True)
    ax.spines[:].set_visible(False)
    ax.tick_params(length=0, labelsize=9)
    ax.set_xlabel("GDP per capita, 2011 international dollars", color="#666666", fontsize=9)
    ax.set_ylabel("CO₂ per person, tonnes", color="#666666", fontsize=9)

m, e, ep = curve(new_x)
fig, ax = plt.subplots(figsize=(7, 4))
ax.fill_between(np.exp(new_x), np.exp(m - ep), np.exp(m + ep), color="#e9f2fd")
ax.fill_between(np.exp(new_x), np.exp(m - e), np.exp(m + e), color="#7bb0ed")
ax.scatter(countries["gdp_pc"], countries["co2_pc"], color="#666666", s=6)
ax.plot(np.exp(new_x), np.exp(m), color="#12519b")
ax.text(800, 3.6, "where one country falls", color="#666666")
ax.text(800, 0.026, "where the line is", color="#12519b")
ax.plot([1000, 1000], [0.037, 0.15], color="#12519b", linewidth=0.8)
tidy_up(ax)
fig.tight_layout()
title(fig, "Two bands for two questions", "CO₂ per person and GDP per capita, 164 countries, 2022. 95% bands", "Sources: Global Carbon Project and Maddison Project, via Our World in Data.")

## ---- py-guardar3 ----
fig.savefig("img/ch08-bandas-py.png", dpi=200, bbox_inches="tight")

## ---- py-influye ----
error = y - model.intercept - model.slope * x
h = 1 / len(x) + (x - x.mean())**2 / ((x - x.mean())**2).sum()
influence = error**2 * h / (1 - h)**2
print(influence.sort_values(ascending=False).index[:5].to_list())

## ---- py-sendas ----
paths = {"USA": ("United States", 35000, 20.3, "right"), "GBR": ("United Kingdom", 26200, 12.3, "center"),
          "SWE": ("Sweden", 50000, 3.0, "left"), "CHL": ("Chile", 24500, 3.6, "left"),
          "CHN": ("China", 13500, 9.8, "right"), "IND": ("India", 8000, 1.9, "left")}
fig, ax = plt.subplots(figsize=(7, 3.9))
for iso, (name, cx, cy, h) in paths.items():
    d = all_years[all_years["iso"] == iso]
    ax.plot(d["gdp_pc"], d["co2_pc"], marker="o", markersize=2, linewidth=1.2, color="#257de0")
    ax.scatter(d["gdp_pc"].iloc[-1], d["co2_pc"].iloc[-1], color="#f47230", s=40, zorder=3)
    ax.text(cx, cy, name, ha=h, va="center", fontweight="bold", fontsize=9.5)
tidy_up(ax)
ax.set_xlim(1700, 75000)
ax.set_ylim(0.6, 26)
fig.tight_layout()
title(fig, "Growth has not always meant more emissions", "From 1990 to 2022, each point is a year. The circle marks 2022", "Sources: Global Carbon Project and Maddison Project, via Our World in Data.")

## ---- py-guardar4 ----
fig.savefig("img/ch08-sendas-py.png", dpi=200, bbox_inches="tight")

## ---- py-final ----
labels_df = [("Chile", 23500, 3.2), ("China", 18900, 19), ("India", 7350, 4.3), ("United States", 60000, 24),
           ("France", 43000, 3.5), ("Qatar", 118000, 47), ("South Africa", 10500, 9.4), ("Switzerland", 70000, 3.1),
           ("North Korea", 1540, 3), ("Nigeria", 5100, 0.37)]
d = countries.sort_values("population", ascending=False)
fig, ax = plt.subplots(figsize=(7.2, 4.8))
ax.fill_between(np.exp(new_x), np.exp(m - e), np.exp(m + e), color="#e3e6ea")
ax.plot(np.exp(new_x), np.exp(m), color="#666666", linewidth=1)
ax.scatter(d["gdp_pc"], d["co2_pc"], s=2200 * d["population"] / d["population"].max(), alpha=0.8,
           color=np.where(d.index == "CHL", "#f47230", "#257de0"), edgecolor="white", linewidth=0.7)
for name, cx, cy in labels_df:
    ax.text(cx, cy, name, ha="center", va="center", fontsize=9.5,
            fontweight="bold" if name == "Chile" else "normal")
tidy_up(ax)
fig.tight_layout()
title(fig, "Richer countries emit more, with huge differences", "CO₂ per person and GDP per capita in 2022. Circle area shows population", "Log scales. Emissions within each territory, excluding land-use change.\nSources: Global Carbon Project and Maddison Project, via Our World in Data.")

## ---- py-guardar5 ----
fig.savefig("img/ch08-final-py.png", dpi=200, bbox_inches="tight")
