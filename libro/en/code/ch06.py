## ---- py-datos ----
import pandas as pd
import matplotlib.pyplot as plt

sales = pd.read_csv("data/supermarket_sales.csv", parse_dates=["date"], index_col="date")
print(sales.tail(3))

## ---- py-primero ----
recent = sales.loc["2021":]
fig, ax = plt.subplots(figsize=(6, 3.2))
ax.plot(recent["original"])

## ---- py-guardar1 ----
fig.savefig("img/ch06-primero-py.png", dpi=200, bbox_inches="tight")

## ---- py-variaciones ----
sales["monthly"] = 100 * sales["original"].pct_change(1)
sales["annual"] = 100 * sales["original"].pct_change(12)
sales["monthly_adjusted"] = 100 * sales["adjusted"].pct_change(1)
print(sales[["monthly", "annual", "monthly_adjusted"]].tail(4).round(1))

## ---- py-estacional ----
def tidy_up(ax, title, sub, note, y0=-0.13):
    ax.spines[["top", "right", "left"]].set_visible(False)
    ax.tick_params(length=0)
    ax.grid(axis="y", color="#e6e6e6")
    ax.set_axisbelow(True)
    ax.set_title(title + "\n", loc="left", fontweight="bold", fontsize=12)
    ax.text(0, 1.03, sub, transform=ax.transAxes, color="#666666", fontsize=9.5)
    ax.text(0, y0, note, transform=ax.transAxes, color="#666666", fontsize=8, va="top")

index = (100 * sales["original"] / sales["trend"]).loc["2015":]
profile = index.groupby([index.index.month, index.index.year]).first().unstack()
print(profile.mean(axis=1).round().astype(int).to_list())

fig, ax = plt.subplots(figsize=(7, 3.8))
ax.axhline(100, color="#666666", linewidth=1)
ax.plot(profile.drop(columns=2026), color="#c3c8ce", linewidth=1.2)
ax.plot(profile[2026], color="#f47230", linewidth=2.8)
ax.text(10.1, 104.5, "2026", fontweight="bold", ha="center")
ax.text(11.75, 125.5, "December, 22% above trend", ha="right")
ax.set_xticks(range(1, 13), ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sept", "Oct", "Nov", "Dec"])
tidy_up(ax, "December always wins", "Supermarket sales in Chile, trend = 100, each line is a year, 2015 to 2026", "Source: own calculations with INE data, Supermarket Sales Index.")

## ---- py-guardar2 ----
fig.savefig("img/ch06-estacional-py.png", dpi=200, bbox_inches="tight")

## ---- py-base ----
bases = pd.DataFrame({
    "base_2018": sales["original"],
    "base_2009": 100 * sales["original"] / sales.loc["2009", "original"].mean()})
bases[["annual_2018", "annual_2009"]] = 100 * bases.pct_change(12)
print(bases.tail(2).round(2).to_string())

## ---- py-trimestre ----
by_quarter = sales["original"].groupby(sales.index.to_period("Q")).agg(["mean", "count"])
print(by_quarter.tail(3).round(2))

## ---- py-final ----
d = sales.loc["2023":]
fig, axs = plt.subplots(2, 2, figsize=(7, 4.6))
panels = [("original", "Level, 2018 = 100"), ("adjusted", "Seasonally adjusted level, 2018 = 100"),
           ("annual", "Twelve-month change, %"), ("monthly_adjusted", "Seasonally adjusted monthly change, %")]
for i, (ax, (column, title)) in enumerate(zip(axs.flat, panels)):
    if i < 2:
        ax.plot(d[column], color="#257de0", linewidth=1.6)
        ax.scatter(d.index[-1], d[column].iloc[-1], color="#f47230", s=25, zorder=3)
        ax.set_ylim(90, 128)
    else:
        ax.bar(d.index, d[column], width=24, color=["#a8cbf4"] * (len(d) - 1) + ["#f47230"])
        ax.axhline(0, color="#666666", linewidth=1)
    ax.set_title(title, loc="left", fontsize=10)
    ax.set_xticks([pd.Timestamp(a, 1, 1) for a in range(2023, 2027)], range(2023, 2027))
    ax.grid(axis="y", color="#e6e6e6")
    ax.set_axisbelow(True)
    ax.spines[["top", "right", "left"]].set_visible(False)
    ax.tick_params(length=0, labelsize=9)
fig.tight_layout(h_pad=1.5)
fig.suptitle("One October: +0.1% on the year, -2.2% on the month", x=0.02, y=1.1, ha="left", fontweight="bold")
fig.text(0.02, 1.015, "Supermarket sales in Chile, January 2023 to October 2026", color="#666666", fontsize=9.5)
fig.text(0.02, -0.01, "Constant prices. Source: INE, Supermarket Sales Index, spliced series.", color="#666666", fontsize=8, va="top")

## ---- py-guardar3 ----
fig.savefig("img/ch06-final-py.png", dpi=200, bbox_inches="tight")
