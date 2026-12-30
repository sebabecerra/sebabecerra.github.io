## ---- py-datos ----
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import matplotlib.dates as mdates
from scipy.stats import norm

cpi = pd.read_csv("data/cpi_chile.csv", parse_dates=["date"])
print(cpi.tail(3))

## ---- py-primero ----
with_index = cpi.dropna(subset=["index"])

fig, ax = plt.subplots(figsize=(7, 3.8))
ax.plot(with_index["date"], with_index["index"])

## ---- py-guardar1 ----
fig.savefig("img/ch10-primero-py.png", dpi=200, bbox_inches="tight")

## ---- py-doce ----
s = cpi.set_index("date")["index"]

# October: the same calculation INE publishes
print(round(100 * (s["2026-10-01"] / s["2025-10-01"] - 1), 1))

# January 2024: the base changes, the result is useless
print(round(100 * (s["2024-01-01"] / s["2023-01-01"] - 1), 1))

## ---- py-tema ----
blue, ink, grey = "#257de0", "#191919", "#666666"

def book_theme(ax, title, subtitle, note):
    for side in ("top", "right", "left"):
        ax.spines[side].set_visible(False)
    ax.spines["bottom"].set_color("#cccccc")
    ax.grid(axis="y", color="#e6e6e6", linewidth=0.6)
    ax.set_axisbelow(True)
    ax.tick_params(length=0, colors=grey)
    ax.xaxis.set_major_locator(mdates.YearLocator())
    ax.xaxis.set_major_formatter(mdates.DateFormatter("%Y"))
    ax.set_title(title + "\n", loc="left", fontweight="bold", color=ink)
    ax.text(0, 1.03, subtitle, transform=ax.transAxes, color=grey, fontsize=9.5)
    ax.text(0, -0.12, note, transform=ax.transAxes, color=grey, fontsize=7.5, va="top")

## ---- py-meta ----
latest = cpi.iloc[-1]

fig, ax = plt.subplots(figsize=(7, 4.2))
ax.axhspan(2, 4, color="#f0f0f0")
ax.axhline(3, color=grey, linestyle="--", linewidth=0.8)
ax.plot(cpi["date"], cpi["annual"], color=blue, linewidth=2)
ax.scatter(latest["date"], latest["annual"], color=blue, s=28, zorder=3)
ax.annotate(f"{latest['annual']}%", (latest["date"], latest["annual"]),
            xytext=(7, -3), textcoords="offset points", color=ink, fontweight="bold")
ax.text(pd.Timestamp("2021-06-15"), 2.3, "3% target and 2–4% range", color=grey, fontsize=8.5)
ax.set_ylim(0, 15)
ax.set_xlim(cpi["date"].min(), pd.Timestamp("2027-04-01"))
book_theme(
    ax,
    "Inflation moved away from the target again in 2026",
    "Chile CPI, twelve-month change (%)",
    "Source: INE, CPI bulletins and press releases. Latest data: November 2026.",
)

## ---- py-guardar2 ----
fig.savefig("img/ch10-meta-py.png", dpi=200, bbox_inches="tight")

## ---- py-errores ----
errors = pd.DataFrame({
    "year": [2023, 2024, 2025],
    "projected": [3.6, 2.9, 3.6],  # December report of the previous year
    "actual": [3.9, 4.5, 3.5],    # INE, December inflation
})
errors["error"] = errors["actual"] - errors["projected"]
rmse = np.sqrt((errors["error"] ** 2).mean())
print(errors)
print(round(rmse, 2))

## ---- py-central ----
# Year-ends from the report; the other points are our assumptions
anchors = pd.Series(
    [4.8, 5.0, 5.0, 3.6, 3.0, 3.0],
    index=pd.to_datetime(["2026-11-01", "2026-12-01", "2027-01-01",
                          "2027-12-01", "2028-08-01", "2028-12-01"]),
)
months = pd.date_range("2026-11-01", "2028-12-01", freq="MS")
central = anchors.reindex(months).interpolate()  # linear, month by month

# Check: the report publishes averages of 4.3 and 3.2
print(central.groupby(central.index.year).mean().loc[[2027, 2028]].round(2))

## ---- py-abanico ----
h = np.arange(len(months))                        # months since the last data point
sigma = rmse * np.minimum(1, np.sqrt(h / 12))   # grows until month 12

def band(level):
    z = norm.ppf(0.5 + level / 2)
    return central - z * sigma, central + z * sigma

for level in (0.90, 0.66, 0.33):
    low, high = band(level)
    print(level, round(low["2027-12-01"], 2), round(high["2027-12-01"], 2))

## ---- py-final ----
recent = cpi[cpi["date"] >= "2024-01-01"]

fig, ax = plt.subplots(figsize=(7, 4.6))
for level, color in ((0.90, "#d3e5fa"), (0.66, "#a8cbf4"), (0.33, "#7bb0ed")):
    low, high = band(level)
    ax.fill_between(months, low, high, color=color, linewidth=0)
ax.axhline(3, color=grey, linestyle="--", linewidth=0.8)
ax.plot(recent["date"], recent["annual"], color=ink, linewidth=2)
ax.plot(central.index, central, color="#12519b", linewidth=1.8)
for date in ("2026-12-01", "2027-12-01", "2028-12-01"):
    date = pd.Timestamp(date)
    ax.scatter(date, central[date], color="#12519b", s=24, zorder=3)
    ax.annotate(f"{central[date]:.1f}", (date, central[date]), xytext=(0, 8),
                textcoords="offset points", ha="center", color=ink, fontweight="bold")
ax.text(pd.Timestamp("2024-01-10"), 2.65, "Target: 3%", color=grey, fontsize=8.5)
ax.set_ylim(0, 7)
ax.set_xlim(pd.Timestamp("2023-12-15"), pd.Timestamp("2029-02-01"))
book_theme(
    ax,
    "Inflation would return to 3% only in 2028",
    "Chile CPI, twelve-month change (%). 33, 66 and 90% intervals",
    "Dots: December projections from the Dec. 2026 Monetary Policy Report, Central Bank of Chile.\nMonthly path and intervals: this book's calculations, not the Central Bank's. Data: INE.",
)

## ---- py-guardar3 ----
fig.savefig("img/ch10-final-py.png", dpi=200, bbox_inches="tight")
