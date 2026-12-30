## ---- py-datos ----
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import matplotlib.dates as mdates

raw = pd.read_csv("data/currencies_oil.csv", parse_dates=["date"], index_col="date")
names_of = {
    "BRENT": "Brent oil", "BRL": "Brazilian real", "MXN": "Mexican peso",
    "EUR": "Euro", "JPY": "Japanese yen", "CNY": "Chinese yuan",
    "ZAR": "South African rand", "CAD": "Canadian dollar", "NOK": "Norwegian krone"}
print(raw.tail(2))

## ---- py-primero ----
fig, ax = plt.subplots(figsize=(6, 3.4))
ax.plot(raw, label=raw.columns)
ax.legend()

## ---- py-guardar1 ----
fig.savefig("img/ch07-primero-py.png", dpi=200, bbox_inches="tight")

## ---- py-invertir ----
currencies = [c for c in raw.columns if c != "BRENT"]
in_dollars = raw.copy()
in_dollars[currencies] = 1 / raw[currencies]

def base100(d, base):
    return 100 * d / d.loc[pd.Timestamp(base)]

print(base100(in_dollars, "2025-12-31").tail(1).round(1))

## ---- py-partidas ----
starts = ["2024-12-31", "2025-12-22", "2025-12-31", "2026-04-07"]
gains = pd.DataFrame({b: base100(in_dollars, b).iloc[-1] - 100 for b in starts})
print(gains.round(1))

## ---- py-doble ----
def tidy_up(ax):
    ax.spines[["top", "right", "left"]].set_visible(False)
    ax.tick_params(length=0, labelsize=9)
    ax.grid(axis="y", color="#e6e6e6")
    ax.set_axisbelow(True)

def title(fig, title, sub, note):
    h = fig.get_figheight()
    fig.suptitle(title, x=0.02, y=1 + 0.45 / h, ha="left", fontweight="bold")
    fig.text(0.02, 1 + 0.1 / h, sub, color="#666666", fontsize=9.5)
    fig.text(0.02, -0.01, note, color="#666666", fontsize=8, va="top")

d = in_dollars.loc["2025-12-31":]
fig, axs = plt.subplots(1, 2, figsize=(7, 3))
for ax, low, high, sub in [(axs[0], 9.6, 11.1, '"They move together"'), (axs[1], 0, 12, '"They have nothing in common"')]:
    ax.plot(d["BRENT"], color="#257de0")
    ax.set_ylim(50, 150)
    tidy_up(ax)
    ax.set_title(sub, loc="left", fontsize=11, fontweight="bold")
    ax2 = ax.twinx()
    ax2.plot(100 * d["NOK"], color="#f47230")
    ax2.set_ylim(low, high)
    ax2.spines[:].set_visible(False)
    ax2.tick_params(length=0, labelsize=9)
    ax.xaxis.set_major_locator(mdates.MonthLocator([1, 5, 9]))
    ax.xaxis.set_major_formatter(mdates.DateFormatter("%m/%y"))
fig.tight_layout(w_pad=2)
title(fig, "The same data, two different right-hand axes", "Brent (blue, left) and US cents per Norwegian krone (orange, right)", "Daily data to 22 December 2026. Sources: Federal Reserve (H.10) and EIA.")

print("levels", round(d["BRENT"].corr(d["NOK"]), 2))
print("changes", round(np.log(d["BRENT"]).diff().corr(np.log(d["NOK"]).diff()), 2))

## ---- py-guardar2 ----
fig.savefig("img/ch07-doble-py.png", dpi=200, bbox_inches="tight")

## ---- py-fechas ----
ranking = 100 * in_dollars[currencies].iloc[-1] / in_dollars[currencies] - 100
print(ranking.iloc[:-1].idxmax(axis=1).value_counts())

colours = {"CNY": "#257de0", "BRL": "#f47230"}
fig, ax = plt.subplots(figsize=(7, 3.4))
ax.plot(ranking.drop(columns=list(colours)), color="#d5d9de", linewidth=1)
for c, k in colours.items():
    ax.plot(ranking[c], color=k, linewidth=1.6, label=names_of[c])
ax.axhline(0, color="#666666", linewidth=1)
ax.legend(loc="lower left", bbox_to_anchor=(-0.02, 0.98), ncols=4, frameon=False, fontsize=9)
ax.xaxis.set_major_locator(mdates.MonthLocator([1, 7]))
ax.xaxis.set_major_formatter(mdates.DateFormatter("%m/%Y"))
tidy_up(ax)
fig.tight_layout()
title(fig, "The real gains 9% or loses 9%, depending on where you start", "Gain against the dollar up to 22 December 2026, by starting date, %", "Daily data to 22 December 2026. Source: Federal Reserve, H.10 release.")

## ---- py-guardar3 ----
fig.savefig("img/ch07-fechas-py.png", dpi=200, bbox_inches="tight")

## ---- py-escala ----
index = base100(in_dollars, "2025-12-31").loc["2025-12-31":]
fig, axs = plt.subplots(1, 3, figsize=(7, 2.5), sharey=True)
for ax, c in zip(axs, ["EUR", "BRENT", "BRL"]):
    ax.axhline(100, color="#666666", linewidth=1)
    ax.plot(index[c], color="#257de0")
    ax.set_title(names_of[c], fontsize=10)
    ax.xaxis.set_major_locator(mdates.MonthLocator([1, 7]))
    ax.xaxis.set_major_formatter(mdates.DateFormatter("%m/%y"))
    tidy_up(ax)
fig.tight_layout()
title(fig, "Oil moved in a league of its own", "31 December 2025 = 100, same scale in all three panels", "Daily data to 22 December 2026. Sources: Federal Reserve (H.10) and EIA.")

## ---- py-guardar4 ----
fig.savefig("img/ch07-escala-py.png", dpi=200, bbox_inches="tight")

## ---- py-final ----
order = index[currencies].iloc[-1].sort_values(ascending=False).index
fig, axs = plt.subplots(2, 4, figsize=(7.4, 3.9), sharex=True, sharey=True)
for ax, c in zip(axs.flat, order):
    ax.plot(index[currencies], color="#d5d9de", linewidth=0.5)
    ax.axhline(100, color="#666666", linewidth=0.8)
    ax.plot(index[c], color="#257de0", linewidth=1.6)
    latest = index[c].iloc[-1]
    ax.scatter(index.index[-1], latest, color="#f47230", s=16, zorder=3)
    ax.text(index.index[-1], 87, f"{latest - 100:+.1f}%", ha="right", fontweight="bold", fontsize=9.5)
    ax.set_ylim(86, 113)
    ax.set_title(names_of[c], loc="left", fontsize=9.5)
    ax.xaxis.set_major_locator(mdates.MonthLocator([1, 7]))
    ax.xaxis.set_major_formatter(mdates.DateFormatter("%m/%y"))
    tidy_up(ax)
fig.tight_layout()
title(fig, "In 2026 almost all these currencies lost ground to the dollar", "Value of each currency in dollars, 31 December 2025 = 100. In grey, the other seven", "Daily data to 22 December 2026. Source: Federal Reserve, H.10 release.")

## ---- py-guardar5 ----
fig.savefig("img/ch07-final-py.png", dpi=200, bbox_inches="tight")
