## ---- py-datos ----
import pandas as pd
import matplotlib.pyplot as plt

prices = pd.read_csv("data/daily_prices.csv", parse_dates=["date"])[["date", "brent"]].dropna()
cpi = pd.read_csv("data/cpi_chile.csv", parse_dates=["date"])
passages = pd.read_csv("data/chokepoints.csv")

prices["year"] = prices["date"].dt.year
close = prices.groupby("year")["brent"].last().shift(1)
prices["change"] = 100 * (prices["brent"] / prices["year"].map(close) - 1)
prices["day"] = prices.groupby("year").cumcount() + 1

## ---- py-cifras ----
current = prices[prices["year"] == 2026]
Hormuz = passages.loc[passages["strait"] == "Hormuz", "q2025h1"].iloc[0]
average = prices.groupby("year")["brent"].mean()
figures = {
    "brent": current["change"].iloc[-1], "brent_max": current["change"].max(),
    "cpi": cpi["annual"].iloc[-1], "cpi_min": cpi["annual"].tail(11).min(),
    "Hormuz": Hormuz, "share": 100 * Hormuz / 79.8,  # world oil shipped by sea, EIA
    "average_2025": average[2025], "average_2026": average[2026]}
for k, v in figures.items():
    print(f"{k:15} {v:6.1f}")

## ---- py-comprobar ----
peak = current.loc[current["change"].idxmax()]
before = prices[(prices["year"] < 2026) & (prices["day"] <= peak["day"])]
print(peak["date"].date(), round(before["change"].max(), 1))
high = cpi[(cpi["annual"] >= cpi["annual"].iloc[-1]) & (cpi["date"] < cpi["date"].max())]
print(high["date"].iloc[-1].date(), high["annual"].iloc[-1])

## ---- py-piezas ----
blue, orange, grey, ink = "#257de0", "#f47230", "#666666", "#191919"

def number(x, d=0):
    return f"{x:.{d}f}".replace(".", ".")

def clean(ax, title, subtitle):
    ax.spines[["top", "left", "right"]].set_visible(False)
    ax.spines["bottom"].set_color("#cccccc")
    ax.tick_params(length=0, colors=grey, labelsize=8)
    ax.set_axisbelow(True)
    ax.annotate(title, (0, 1), xytext=(0, 18), xycoords="axes fraction", textcoords="offset points",
                fontsize=10, fontweight="bold", color=ink)
    ax.annotate(subtitle, (0, 1), xytext=(0, 6), xycoords="axes fraction", textcoords="offset points",
                fontsize=8, color=grey)

def tile(fig, x, figure, text, colour):
    fig.text(x, 0.868, figure, fontsize=25, fontweight="bold", color=colour, va="center")
    fig.text(x, 0.838, text, fontsize=8, color=ink, va="top", linespacing=1.35)

## ---- py-pagina ----
import textwrap

fig = plt.figure(figsize=(7, 8.8), facecolor="white")
fig.text(0.05, 0.965, "A year of expensive oil that ended with inflation rising", fontsize=14.5, fontweight="bold", color=ink)
fig.text(0.05, 0.94, "One-page report. Data to 22 December 2026", fontsize=9, color=grey)
fig.add_artist(plt.Line2D([0.05, 0.965], [0.925, 0.925], color=ink, linewidth=1))

for x, c, t, colour in (
        (0.05, "+" + number(figures["brent"]) + "%", "rise in Brent over the year. On 7 April it reached {x}%, more than any other year by then".format(x=number(figures["brent_max"])), orange),
        (0.37, number(figures["cpi"], 1) + "%", "annual inflation in Chile in November, the highest since March 2025. In February it was {x}%".format(x=number(figures["cpi_min"], 1)), blue),
        (0.69, number(figures["share"]) + "%", "of the oil shipped by sea passed through Hormuz before the crisis: {x} million barrels a day".format(x=number(figures["Hormuz"], 1)), ink)):
    tile(fig, x, c, textwrap.fill(t, 34), colour)

a = fig.add_axes([0.09, 0.4, 0.875, 0.295])
for year, d in prices[prices["year"].between(1988, 2025)].groupby("year"):
    a.plot(d["day"], d["change"], color="#8a8a8a", alpha=0.3, linewidth=0.6)
a.plot(current["day"], current["change"], color=orange, linewidth=2.2)
a.axhline(0, color=ink, linewidth=0.7)
clean(a, "1. No year had started like this since 1988", "Brent, % since the previous close. 2026 and the 38 years before it")
starts = current.groupby(current["date"].dt.month)["day"].min()
a.set_xticks(starts[::2], "Jan,Mar,May,Jul,Sep,Nov".split(","))
a.set_xlim(0, 262)
a.yaxis.set_major_formatter("{x:.0f}%")
a.text(peak["day"] + 4, peak["change"] - 2, "2026", color=orange, fontweight="bold", fontsize=10)

b = fig.add_axes([0.07, 0.08, 0.4, 0.22])
b.axhspan(2, 4, color="#eeeeee")
b.plot(cpi["date"], cpi["annual"], color=blue, linewidth=1.8)
b.scatter(cpi["date"].iloc[-1], cpi["annual"].iloc[-1], color=blue, s=18, zorder=3)
b.text(pd.Timestamp("2021-06-15"), 2.3, "range of 2 to 4%", color=grey, fontsize=7.5)
b.set_ylim(0, 15)
b.xaxis.set_major_formatter(plt.matplotlib.dates.DateFormatter("%Y"))
clean(b, "2. Inflation left the range", "Chile, twelve-month change, %")

c = fig.add_axes([0.69, 0.08, 0.275, 0.22])
o = passages.sort_values("q2025h1")
c.barh(o["strait"], o["q2025h1"], color=[ink if e == "Hormuz" else "#c9cdd2" for e in o["strait"]], height=0.7)
for i, v in enumerate(o["q2025h1"]):
    c.text(v + 0.5, i, number(v, 1), va="center", fontsize=7.5, color=ink)
clean(c, "", "")
c.spines["bottom"].set_visible(False)
c.set(xticks=[], xlim=(0, 27))
fig.text(0.53, 0.3 + 18 / 633, "3. The exposed passage was one of the largest", fontsize=10, fontweight="bold", color=ink)
fig.text(0.53, 0.3 + 6 / 633, "Million barrels a day, 1st half 2025", fontsize=8, color=grey)
fig.text(0.05, 0.022, "Sources: EIA, INE. Target range: Central Bank of Chile. Oil and inflation are shown together, not as cause and effect.", fontsize=6.6, color=grey)

## ---- py-guardar1 ----
fig.savefig("img/ch19-pagina-py.png", dpi=200, facecolor="white")
