## ---- py-datos ----
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt

survey = pd.read_csv("data/income_2025.csv")
print(survey.dtypes, len(survey))

def mean_of(g):  # each row stands for several people
    return np.average(g["income"], weights=g["weight"])

groups = survey.groupby("sex")
averages = pd.DataFrame({"people": groups["weight"].sum(),
                          "average": groups[["income", "weight"]].apply(mean_of)})
print(averages.round())

## ---- py-primero ----
fig, ax = plt.subplots(figsize=(6, 3.4))
ax.bar(averages.index, averages["average"])

## ---- py-guardar1 ----
fig.savefig("img/ch03-primero-py.png", dpi=200, bbox_inches="tight")

## ---- py-serie ----
def tidy_up(ax, title, sub, note, y0=-0.13):
    ax.spines[["top", "right", "left"]].set_visible(False)
    ax.tick_params(length=0)
    ax.set_title(title + "\n", loc="left", fontweight="bold", fontsize=12)
    ax.text(0, 1.03, sub, transform=ax.transAxes, color="#666666", fontsize=9.5)
    ax.text(0, y0, note, transform=ax.transAxes, color="#666666", fontsize=8, va="top")

series = pd.DataFrame({  # official averages from INE
    "women": [499376, 506651, 551327, 586178, 633334, 704953, 756715, 832566],
    "men": [685008, 704274, 692289, 749046, 850412, 919574, 1001510, 1062864],
}, index=range(2018, 2026))
gap = 100 * (series["women"] / series["men"] - 1)

fig, ax = plt.subplots(figsize=(7, 3.3))
ax.plot(gap, color="#f47230", linewidth=2, marker="o")
for x, y in gap.items():
    ax.text(x, y + (1.4 if x > 2019 else -3), f"{y:.1f}", ha="center", fontsize=9)
ax.set_ylim(-32, 0)
ax.grid(axis="y", color="#e6e6e6")
tidy_up(ax, "The gap has narrowed since 2018, though not every year", "Women's average income relative to men's, difference in %", "Source: INE, Supplementary Income Survey, 2018 to 2025.")

## ---- py-guardar2 ----
fig.savefig("img/ch03-serie-py.png", dpi=200, bbox_inches="tight")

## ---- py-orden ----
hourly = survey[(survey["employee"] == 1) & (survey["education"] != "Not classified")].assign(
    pesos=lambda d: d["income"] * d["weight"],
    hours=lambda d: d["hours_month"] * d["weight"])
hourly = hourly.groupby(["education", "sex"])[["pesos", "hours"]].sum()
hourly = (hourly["pesos"] / hourly["hours"]).unstack()
hourly["gap"] = 100 * (hourly["Woman"] / hourly["Man"] - 1)
hourly = hourly.sort_values("gap", ascending=False)

fig, ax = plt.subplots(figsize=(7, 3.6))
ax.hlines(hourly.index, hourly["Woman"], hourly["Man"], color="#d5d9de", linewidth=5, zorder=1)
ax.scatter(hourly["Woman"], hourly.index, color="#f47230", s=60, zorder=2)
ax.scatter(hourly["Man"], hourly.index, color="#257de0", s=60, zorder=2)
for x, k, y in zip(hourly["Man"], hourly.index, hourly["gap"]):
    ax.text(x + 400, k, f"{y:.1f}", va="center", fontsize=9.5)
ax.text(14200, 5.35, "Women", ha="center")
ax.text(18550, 5.35, "Men", ha="center")
ax.set_xlim(0, 21000)
ax.set_ylim(-0.5, 5.8)
ax.xaxis.set_major_formatter(lambda x, _: f"${x:,.0f}")
tidy_up(ax, "The more education, the wider the hourly gap", "Hourly income of employees, in Chilean pesos, and gap in %, 2025", "Source: own calculations from the 2025 Supplementary Income Survey database (INE).")

## ---- py-guardar3 ----
fig.savefig("img/ch03-orden-py.png", dpi=200, bbox_inches="tight")

## ---- py-distribucion ----
def quantile_w(x, w, p):  # percentile with survey weights
    ord = np.argsort(x.to_numpy(), kind="stable")
    x, w = x.to_numpy()[ord], w.to_numpy()[ord]
    cum = w.cumsum() - w / 2
    return np.interp(p, cum / w.sum(), x)

fig, axs = plt.subplots(2, 1, figsize=(7, 4.6), sharex=True, sharey=True)
for ax, who, color in zip(axs, ["Man", "Woman"], ["#257de0", "#f47230"]):
    d = survey[survey["sex"] == who]
    bracket = np.minimum(d["income"] // 200_000, 15)
    share = 100 * d["weight"].groupby(bracket).sum() / d["weight"].sum()
    median_w = quantile_w(d["income"], d["weight"], 0.5) / 1e6
    average = mean_of(d) / 1e6
    print(who, round(average, 3), round(median_w, 3))
    ax.bar(share.index * 0.2 + 0.1, share, width=0.18, color=color)
    ax.axvline(median_w, color="#191919")
    ax.axvline(average, color="#191919", linestyle="--")
    ax.text(median_w - 0.03, 26, "Median", ha="right", fontsize=9)
    ax.text(average + 0.03, 26, "Mean", fontsize=9)
    ax.text(3.2, 26, who, ha="right", fontweight="bold")
    ax.spines[["top", "right", "left"]].set_visible(False)
    ax.tick_params(length=0)
axs[1].set_xticks([0, 0.5, 1, 1.5, 2, 2.5, 3.1], ["0", "0.5", "1", "1.5", "2", "2.5", "3 or more"])
fig.suptitle("The mean sits far from the person in the middle", x=0.08, y=1.04, ha="left", fontweight="bold")
fig.text(0.08, 0.96, "% of employed people by bracket of net monthly income, in millions of pesos, 2025", color="#666666", fontsize=9.5)
fig.text(0.08, 0.02, "Source: own calculations from the 2025 Supplementary Income Survey database (INE).", color="#666666", fontsize=8, va="top")

## ---- py-guardar4 ----
fig.savefig("img/ch03-distribucion-py.png", dpi=200, bbox_inches="tight")

## ---- py-partes ----
bands = ["Up to 30 hours", "31 to 40", "41 to 45", "Over 45"]
band = pd.cut(survey["hours_week"], [0, 30, 40, 45, 168], labels=bands)
parts = survey.groupby(["sex", band], observed=True)["weight"].sum().unstack()
parts = 100 * parts.div(parts.sum(axis=1), axis=0)

fig, ax = plt.subplots(figsize=(7, 2.2))
left = np.zeros(2)
for name, color in zip(bands, ["#f47230", "#d3e5fa", "#a8cbf4", "#7bb0ed"]):
    b = ax.barh(parts.index, parts[name], left=left, color=color,
                edgecolor="white", linewidth=1.5, height=0.6, label=name)
    ax.bar_label(b, fmt="%.0f", label_type="center", color="#191919")
    left += parts[name].to_numpy()
ax.legend(loc="lower left", bbox_to_anchor=(-0.02, 0.95), ncols=4, frameon=False, fontsize=9)
ax.set_xticks([])
tidy_up(ax, "One in four women works 30 hours or less\n\n", "", "Source: own calculations from the 2025 Supplementary Income Survey database (INE).", y0=-0.02)
ax.spines["bottom"].set_visible(False)
ax.text(0, 1.19, "% of employed people by usual weekly hours, 2025", transform=ax.transAxes, color="#666666", fontsize=9.5)

## ---- py-guardar5 ----
fig.savefig("img/ch03-partes-py.png", dpi=200, bbox_inches="tight")

## ---- py-final ----
p = np.arange(5, 96, 5)

def gap_at(base):
    m = base[base["sex"] == "Woman"]
    h = base[base["sex"] == "Man"]
    return 100 * (quantile_w(m["income"], m["weight"], p / 100)
                  / quantile_w(h["income"], h["weight"], p / 100) - 1)

curve = pd.DataFrame({"everyone": gap_at(survey),
                      "over_30": gap_at(survey[survey["hours_week"] > 30])}, index=p)
print(curve.loc[[10, 25, 50, 75, 95]].round(1))

fig, ax = plt.subplots(figsize=(7, 4.3))
ax.axhline(0, color="#666666", linewidth=1)
ax.axhline(-21.7, color="#666666", linewidth=1, linestyle="--")
ax.plot(curve["everyone"], color="#7f8790", linewidth=2)
ax.plot(curve["over_30"], color="#f47230", linewidth=2.8)
ax.text(24, -44, "All employed people", color="#555b62")
ax.text(18, 2, "Those working more than 30 hours", fontweight="bold")
ax.text(58, -25.2, "Gap in the average: -21.7%", color="#666666", fontsize=9)
ax.set_xticks([10, 25, 50, 75, 90], ["10\n(low incomes)", "25", "50\n(median)", "75", "90\n(high incomes)"])
ax.set_ylim(-55, 5)
ax.grid(axis="y", color="#e6e6e6")
tidy_up(ax, "The average of -21.7% hides two gaps", "Women's monthly income relative to men's at the same percentile, %, 2025", "Each percentile is computed separately for women and men. It does not compare equal jobs.\nSource: own calculations from the 2025 Supplementary Income Survey database (INE).", y0=-0.16)

## ---- py-guardar6 ----
fig.savefig("img/ch03-final-py.png", dpi=200, bbox_inches="tight")
