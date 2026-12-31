## ---- py-datos ----
import pandas as pd
import matplotlib.pyplot as plt

cpi = pd.read_csv("data/cpi_chile.csv", parse_dates=["date"])
prices = pd.read_csv("data/daily_prices.csv", parse_dates=["date"])
prices = prices[prices["date"] >= "2026-01-01"].dropna(subset=["brent"])

## ---- py-estilo ----
blue = "#257de0"

def house_style(ax, title, subtitle, note, base=9):
    ax.spines[["top", "left", "right"]].set_visible(False)
    ax.spines["bottom"].set_color("#cccccc")
    ax.grid(axis="y", color="#e6e6e6", linewidth=0.6)
    ax.set_axisbelow(True)
    ax.tick_params(length=0, colors="#666666", labelsize=base)
    ax.annotate(title, (0, 1), xytext=(0, 2.1 * base), xycoords="axes fraction", textcoords="offset points",
                fontsize=1.25 * base, fontweight="bold", color="#191919")
    ax.annotate(subtitle, (0, 1), xytext=(0, 0.7 * base), xycoords="axes fraction", textcoords="offset points",
                fontsize=base, color="#666666")
    ax.annotate(note, (0, 0), xytext=(0, -2.9 * base), xycoords="axes fraction", textcoords="offset points",
                fontsize=0.8 * base, color="#666666")

## ---- py-comparar ----
fig, axs = plt.subplots(2, 2, figsize=(7, 5.6))
for ax, d, column in ((axs[0, 0], cpi, "annual"), (axs[0, 1], prices, "brent")):
    ax.plot(d["date"], d[column])
    ax.tick_params(axis="x", rotation=45)
for ax, d, column, t, s, n in (
        (axs[1, 0], cpi, "annual", "Inflation is back above 4%", "Twelve-month change, %", "Source: INE."),
        (axs[1, 1], prices, "brent", "Oil ends the year above 90 dollars", "Brent, dollars per barrel, 2026", "Source: EIA.")):
    ax.plot(d["date"], d[column], color=blue, linewidth=1.8)
    house_style(ax, t, s, n, base=7.5)
    ax.set_ylim(0)
axs[1, 0].xaxis.set_major_formatter(plt.matplotlib.dates.DateFormatter("%Y"))
axs[1, 1].xaxis.set_major_formatter(plt.matplotlib.dates.DateFormatter("%m"))
fig.tight_layout(h_pad=2)

## ---- py-guardar1 ----
fig.savefig("img/ch18-estilo-py.png", dpi=200, facecolor="white")

## ---- py-medidas ----
sizes = {"report": (6.5, 3.8, 9), "slide": (13.3, 7.5, 24)}  # width, height, base

def save_chart(chart, use, note):
    width, height, base = sizes[use]
    fig, ax = plt.subplots(figsize=(width, height))
    chart(ax, base)
    fig.savefig(note + "-" + use + ".png", dpi=200, bbox_inches="tight")
    plt.close(fig)

def line_chart(ax, base):
    ax.plot(cpi["date"], cpi["annual"], color=blue, linewidth=base / 5)
    ax.xaxis.set_major_formatter(plt.matplotlib.dates.DateFormatter("%Y"))
    ax.set_ylim(0, 15)
    house_style(ax, "Inflation is back above 4%", "Twelve-month change, %", "Source: INE.", base)

save_chart(line_chart, "report", "img/ch18-inflation")
save_chart(line_chart, "slide", "img/ch18-inflation")

## ---- py-guardar2 ----
import os
fig, axs = plt.subplots(1, 2, figsize=(7, 2.7))
for ax, b in zip(axs, (3.2, 7.6)):
    line_chart(ax, b)
axs[0].text(0, 1.32, "With report-sized type", transform=axs[0].transAxes, fontsize=8, color="#c2410c", fontweight="bold")
axs[1].text(0, 1.32, "With slide-sized type", transform=axs[1].transAxes, fontsize=8, color="#c2410c", fontweight="bold")
fig.subplots_adjust(left=0.05, right=0.985, top=0.75, bottom=0.16, wspace=0.16)
fig.savefig("img/ch18-lamina-py.png", dpi=200, facecolor="white")
for u in ("report", "slide"):
    os.remove(f"img/ch18-inflation-{u}.png")

## ---- py-parrafo ----
import textwrap

months = "January,February,March,April,May,June,July,August,September,October,November,December".split(",")

def number(x):
    return f"{x:.1f}".replace(".", ".")

def month_year(f):
    return months[f.month - 1] + " " + str(f.year)

def paragraph(cpi):
    f, v = cpi["date"].iloc[-1], cpi["annual"].iloc[-1]
    d = round(v - 3, 1)
    compare = "exactly on the 3% target" if d == 0 else ("{d} points above the 3% target" if d > 0 else "{d} points below the 3% target").format(d=number(abs(d)))
    before = cpi.iloc[:-1]
    higher = before[before["annual"] >= v]
    c = round(v - before["annual"].iloc[-1], 1)
    if c > 0 and len(higher) and higher.index[-1] < cpi.index[-1] - 6:
        place = "That is the highest figure since {m}.".format(m=month_year(higher["date"].iloc[-1]))
    elif c == 0:
        place = "That is the same figure as the month before."
    else:
        place = ("That is {d} points more than the month before." if c > 0 else "That is {d} points less than the month before.").format(d=number(abs(c)))
    return "In {month} prices were {v}% higher than a year earlier, {compare}. {place}".format(month=month_year(f), v=number(v), compare=compare, place=place)

print(textwrap.fill(paragraph(cpi), 76))

## ---- py-cambio ----
trial = cpi.copy()
trial.loc[trial.index[-1], "annual"] = 2.7
print(textwrap.fill(paragraph(trial), 76))
print(textwrap.fill(paragraph(cpi.iloc[:-4]), 76))

## ---- py-revisar ----
def check(cpi, cutoff):
    problems = []
    all_months = pd.date_range(cpi["date"].min(), cpi["date"].max(), freq="MS")
    if len(all_months) != len(cpi):
        problems.append("months are missing")
    if cpi["annual"].isna().any():
        problems.append("there are empty values")
    if not cpi["annual"].dropna().between(-5, 30).all():
        problems.append("values out of range")
    if cpi["date"].max() != pd.Timestamp(cutoff):
        problems.append("the last figure is not from the cut-off date")
    return "Data are up to date" if not problems else "; ".join(problems)

print(check(cpi, "2026-11-01"))
trial.loc[3, "annual"] = 48
print(check(trial.drop(index=10), "2026-12-01"))

## ---- py-secreto ----
firms = pd.read_csv("data/firms.csv")

def risk(firms):
    g = firms.groupby("sector")["sales"]
    r = pd.DataFrame({"n": g.size(), "total": g.sum(), "largest": g.max(),
                      "second": g.apply(lambda v: v.nlargest(2).iloc[-1])})
    r["error_pct"] = (100 * (r["total"] - r["second"] - r["largest"]) / r["largest"]).round(1)
    r["goes_out"] = (r["n"] >= 4) & (r["error_pct"] >= 20)
    return r

print(risk(firms))

## ---- py-agrupar ----
groups = firms.copy()
groups["sector"] = groups["sector"].replace({"Energy": "Energy and ports", "Ports": "Energy and ports"})
print(risk(groups))

## ---- py-barras ----
fig, axs = plt.subplots(2, 1, figsize=(7, 4.6), height_ratios=[6, 5])
for ax, r, t in ((axs[0], risk(firms), "What was about to be released"), (axs[1], risk(groups), "What can be released")):
    r = r.sort_values("total")
    ax.barh(r.index, r["total"], color=[blue if s else "#f47230" for s in r["goes_out"]], height=0.72)
    for i, (v, s) in enumerate(zip(r["total"], r["goes_out"])):
        ax.text(v + 18, i, f"{v:,}".replace(",", ","), va="center", fontsize=8.5, color="#191919")
    ax.set_title(t, loc="left", fontsize=9.5, fontweight="bold", color="#191919")
    ax.set(xlim=(0, 2100), xticks=[])
    ax.spines[:].set_visible(False)
    ax.tick_params(length=0, labelsize=8.5)
fig.text(0.02, 0.955, "Two bars gave away one firm's sales", fontsize=12, fontweight="bold", color="#191919")
fig.text(0.02, 0.912, "Sales by sector, millions. Simulated data", fontsize=9, color="#666666")
fig.subplots_adjust(left=0.18, right=0.98, top=0.83, bottom=0.03, hspace=0.24)

## ---- py-guardar3 ----
fig.savefig("img/ch18-secreto-py.png", dpi=200, facecolor="white")
