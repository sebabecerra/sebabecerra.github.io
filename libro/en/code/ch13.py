## ---- py-datos ----
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt

series = pd.read_csv("data/uncertainty.csv")
print(series.describe().loc[["count", "mean", "min", "max"]].round(2))

## ---- py-crudo ----
years = np.arange(11) * 365
fig, ax = plt.subplots(figsize=(7, 2.9))
ax.plot(series["day"], series["index"], color="#257de0", linewidth=0.4)
ax.set_xticks(years + 182, [f"Year {i + 1}" for i in range(11)], fontsize=8)
ax.tick_params(axis="x", length=0)
ax.spines[["top", "right"]].set_visible(False)
fig.tight_layout()
fig.suptitle("The daily figure is noise with something inside", x=0.02, y=1.07, ha="left", fontweight="bold")
fig.text(0.02, 0.965, "Uncertainty index of an invented country, eleven years", color="#666666", fontsize=9)
fig.text(0.02, -0.04, "Simulated data.", color="#666666", fontsize=8)

## ---- py-guardar0 ----
fig.savefig("img/ch13-crudo-py.png", dpi=200, bbox_inches="tight")

## ---- py-media ----
series["smooth"] = series["index"].rolling(30).mean()
series["centred"] = series["index"].rolling(30, center=True).mean()
before = series.loc[series["day"] < 2830, "smooth"].max()
back = series[(series["day"] > 2850) & (series["smooth"] < before)]["day"].min()
print(round(before, 2), back, round((back - 2830) / 365, 1))

## ---- py-ventana ----
z = series[series["day"].between(2790, 2870)]
fig, ax = plt.subplots(figsize=(7, 3.2))
ax.plot(z["day"] - 2830, z["centred"], color="#f47230", linewidth=2)
ax.plot(z["day"] - 2830, z["smooth"], color="#257de0", linewidth=2)
ax.axvline(0, color="#191919", linestyle=":")
ax.text(1, -0.3, "protests\nbegin", fontsize=8.5, va="center")
ax.text(-2, 0.6, "centred: uses 15 days\nthat have not happened yet", color="#b84a10", fontsize=9, ha="right", va="center")
ax.text(26, 0.4, "trailing: only what\nhas already happened", color="#12519b", fontsize=9, va="center")
ax.set(xlim=(-42, 48), ylim=(-0.4, 1.12), xlabel="days since the protests began")
ax.spines[["top", "right"]].set_visible(False)
fig.tight_layout()
fig.suptitle("The centred average runs ahead of the news", x=0.02, y=1.07, ha="left", fontweight="bold")
fig.text(0.02, 0.97, "30-day average around the day the protests begin", color="#666666", fontsize=9)
fig.text(0.02, -0.03, "Simulated data.", color="#666666", fontsize=8)

## ---- py-guardar1 ----
fig.savefig("img/ch13-ventana-py.png", dpi=200, bbox_inches="tight")

## ---- py-eventos ----
events = pd.DataFrame([
    (95, "Foreign\ncrisis"), (840, "Tax\nreform"), (960, "Elections"), (1290, "New\ncabinet"), (1610, "Labour\nreform"),
    (1900, "Elections"), (2330, "Trade\nwar"), (2745, "Dollar at\nrecord high"), (2830, "Protests"),
    (2975, "Lockdown"), (3090, "Activity\nfalls 14%"), (3230, "Lockdown\nends"), (3480, "Referendum"),
    (3710, "War\nabroad")], columns=["day", "label"])
events["value"] = [series.loc[series["day"].between(d, d + 45), "smooth"].max() for d in events["day"]]
print(events[["day", "value"]].round(2).T.to_string(header=False))

## ---- py-pisos ----
def assign_levels(day, width):
    level = []
    for i, (d, w) in enumerate(zip(day, width)):
        clash = [level[j] for j in range(i) if day[j] > d - w]
        level.append(1 + max(clash) if clash else 0)
    return level

width = np.array([36 * max(len(x) for x in t.split("\n")) for t in events["label"]])
left = (events["day"] < 3000).to_numpy()
d = events["day"].to_numpy()
events["level"] = 0
events.loc[left, "level"] = assign_levels(d[left], width[left])
events.loc[~left, "level"] = assign_levels(-d[~left][::-1], width[~left][::-1])[::-1]
print(events["level"].tolist())

## ---- py-final ----
fig, ax = plt.subplots(figsize=(7, 5.4), facecolor="#0b0d11")
ax.set_facecolor("#0b0d11")
height = 2.5 + 0.42 * events["level"]
for from_day, to_day, colour, t in [(2830, 2975, "#5a5f69", "protests"), (2975, 3230, "#3a3e46", "lockdown")]:
    ax.axvspan(from_day, to_day, ymax=2.8 / (height.max() + 0.85), color=colour, alpha=0.75, linewidth=0)
for y in (0, 1, 2):
    ax.axhline(y, color="#ffffff", alpha=0.35 if y == 0 else 0.1, linewidth=0.7)
ax.vlines(events["day"], -0.6, height + 0.15, color="#9aa0aa", linestyle=":", linewidth=0.8)
ax.plot(series["day"], series["smooth"], color="#ffb000", linewidth=1.5)
for e, h, i in zip(events.itertuples(), height, left):
    ax.text(e.day + (-12 if i else 12), h, e.label, color="#f2f2f2", fontsize=7.6, linespacing=1.05,
            ha="right" if i else "left", va="center")
    ax.annotate("", xy=(e.day + 18, e.value + 0.05), xytext=(e.day, h + 0.15),
                arrowprops=dict(arrowstyle="-|>", color="#d8d8d8", linewidth=0.7, shrinkA=0, shrinkB=0))
ax.set(xlim=(-260, 4120), ylim=(-0.6, height.max() + 0.25))
ax.set_yticks([0, 1, 2])
ax.set_xticks(years + 182, [f"Year {i + 1}" for i in range(11)])
ax.tick_params(colors="#b8b8b8", length=0, labelsize=8)
ax.spines[:].set_visible(False)
fig.subplots_adjust(left=0.045, right=0.99, top=0.88, bottom=0.1)
fig.text(0.025, 0.95, "After the protests, uncertainty took more than two years to calm down", color="#ffb000", fontsize=11.6, fontweight="bold")
fig.text(0.025, 0.91, "Daily index of an invented country, average of the last 30 days. In quiet years it stays near zero", color="#b8b8b8", fontsize=8.3)
fig.text(0.025, 0.022, "Simulated data and episodes, with the shape of the Becerra and Sagner (2023) index for Chile.", color="#b8b8b8", fontsize=7.6)

## ---- py-guardar2 ----
fig.savefig("img/ch13-final-py.png", dpi=200, facecolor=fig.get_facecolor())

## ---- py-zoom ----
close_up = pd.DataFrame([  # day of the event, and where its text goes
    (2830, 2705, 1.35, "Protests"), (2925, 2790, 1.85, "First cases\nabroad"), (2975, 2880, 2.35, "Lockdown"), (3045, 3045, 2.45, "First savings\nwithdrawal"),
    (3090, 3175, 2.10, "Activity\nfalls 14%"), (3150, 3270, 1.65, "Second\nwithdrawal"), (3230, 3130, 0.32, "End of lockdown\n(255 days)"), (3265, 3385, 1.42, "Stability\nreport"),
    (3380, 3325, -0.2, "Vaccine\nplan"), (3480, 3560, 1.22, "Referendum\n(62%)")], columns=["day", "x", "y", "label"])
close_up["value"] = [series.loc[series["day"].between(d, d + 25), "smooth"].max() for d in close_up["day"]]

def overlaps(t):  # pairs of labels that overlap
    w = [4.7 * max(len(l) for l in e.split("\n")) for e in t["label"]]
    x, y = t["x"].to_numpy(), t["y"].to_numpy()
    return [(i, j) for i in range(len(t)) for j in range(i) if abs(x[i] - x[j]) < w[i] + w[j] and abs(y[i] - y[j]) < 0.3]

print(close_up["value"].round(2).tolist(), overlaps(close_up))

## ---- py-detalle ----
fig, (top, bottom) = plt.subplots(2, 1, figsize=(7, 5.6), height_ratios=[6, 1], facecolor="white")
for from_day, to_day, colour in [(2830, 2975, "#d9d9d9"), (2975, 3230, "#bdbdbd")]:
    top.axvspan(from_day, to_day, color=colour, linewidth=0)
top.axhline(0, color="black", linewidth=1)
top.plot(series["day"], series["smooth"], color="#ffa500", linewidth=2.6)
for e in close_up.itertuples():
    top.annotate(e.label, xy=(e.day + 10, e.value), xytext=(e.x, e.y), ha="center", va="center", fontsize=7.6,
                    linespacing=1.05, color="#333333", arrowprops=dict(arrowstyle="-|>", color="#333333", linewidth=0.9, shrinkA=1, shrinkB=3))
top.set(xlim=(2640, 3650), ylim=(-0.45, 2.7), yticks=[0, 1, 2])
top.set_xticks(years[8:10], ["start of year 9", "start of year 10"])
bottom.plot(series["day"], series["smooth"], color="#ffa500", linewidth=1.1)
bottom.axvspan(0, 2640, color="#8c8c8c", alpha=0.35, linewidth=0)  # a veil over what is not being looked at
bottom.axvspan(3650, 4015, color="#8c8c8c", alpha=0.35, linewidth=0)
bottom.set(xlim=(0, 4015), yticks=[])
bottom.set_xticks(years + 182, range(1, 12))
for ax in (top, bottom):
    ax.spines[:].set_visible(False)
    ax.tick_params(length=0, labelsize=8, colors="#444444")
fig.subplots_adjust(left=0.045, right=0.985, top=0.885, bottom=0.095, hspace=0.18)
fig.text(0.02, 0.955, "Ten events in under two years, and the peak comes after the lockdown", fontsize=12, fontweight="bold")
fig.text(0.02, 0.918, "A close-up of the crisis. Light grey marks the protests; dark grey, the lockdown", color="#666666", fontsize=8.6)
fig.text(0.02, 0.015, "Below, all eleven years; the part without a veil is the one enlarged. Simulated data and episodes.", color="#666666", fontsize=7.6)

## ---- py-guardar3 ----
fig.savefig("img/ch13-detalle-py.png", dpi=200, facecolor="white")

## ---- py-otras ----
others = pd.read_csv("data/uncertainty_countries.csv")
activity = pd.read_csv("data/activity.csv")
activity["day"] = ((activity["month"] - 0.5) * 365 / 12).round()  # a month is drawn on its middle day
series["narrow"] = others["economy"].rolling(30).mean()
print(activity["change"].agg(["min", "max"]).tolist(), activity.loc[activity["change"].idxmin(), "month"])
print(series[["smooth", "narrow"]].max().round(2).tolist())

## ---- py-doble ----
fig, ax = plt.subplots(figsize=(7, 3.7))
right_axis = ax.twinx()
l1, = ax.plot(series["day"], series["narrow"], color="#1f3fd6", linewidth=1.5)
l2, = ax.plot(series["day"], series["smooth"], color="#ffa500", linewidth=1.8)
l3, = right_axis.plot(activity["day"], activity["change"], "o-", color="#1c7c2c", linewidth=1.5, markersize=2.2)
ax.axhline(0, color="black", linewidth=1)
ax.set(xlim=(0, 4015), ylim=(-3, 3))
right_axis.set(ylim=(-24, 24), yticks=range(-24, 25, 6))  # 24 is 8 times 3: this makes the two zeros coincide
right_axis.tick_params(axis="y", colors="#1c7c2c", length=0, labelsize=8)
ax.tick_params(length=0, labelsize=8)
ax.set_xticks(years + 182, [f"Year {i + 1}" for i in range(11)])
for a in (ax, right_axis):
    a.spines[:].set_visible(False)
ax.legend([l1, l2, l3], ["economic news only", "full index", "activity, % a year (right axis)"], loc="lower left", frameon=False, fontsize=8)
fig.tight_layout()
fig.suptitle("When uncertainty rises, activity falls. Or is it the axis?", x=0.02, y=1.07, ha="left", fontweight="bold", fontsize=12)
fig.text(0.02, 0.98, "Two measures of uncertainty (left axis) and the annual change in activity (right axis)", color="#666666", fontsize=8.8)
fig.text(0.02, -0.03, "Simulated data.", color="#666666", fontsize=8)

## ---- py-guardar4 ----
fig.savefig("img/ch13-doble-py.png", dpi=200, bbox_inches="tight", facecolor="white")

## ---- py-apilado ----
fig, (top, bottom) = plt.subplots(2, 1, figsize=(7, 4), sharex=True)
top.plot(series["day"], series["smooth"], color="#ffa500", linewidth=1.8)
bottom.bar(activity["day"], activity["change"], width=24, color=np.where(activity["change"] < 0, "#b3261e", "#1c7c2c"))
for ax, t in ((top, "full index"), (bottom, "activity, annual change in %")):
    ax.axhline(0, color="black", linewidth=0.8)
    ax.axvspan(2975, 3230, color="#dcdcdc", linewidth=0, zorder=0)
    ax.set_title(t, loc="left", fontsize=9)
    ax.spines[:].set_visible(False)
    ax.tick_params(length=0, labelsize=8)
bottom.set(xlim=(0, 4015))
bottom.set_xticks(years + 182, [f"Year {i + 1}" for i in range(11)])
fig.tight_layout()
fig.suptitle("Activity fell during the lockdown and rebounded a year later", x=0.02, y=1.06, ha="left", fontweight="bold", fontsize=12)
fig.text(0.02, 0.975, "The same data, each with its own axis. Grey marks the lockdown", color="#666666", fontsize=8.8)
fig.text(0.02, -0.03, "Simulated data.", color="#666666", fontsize=8)

## ---- py-guardar5 ----
fig.savefig("img/ch13-apilado-py.png", dpi=200, bbox_inches="tight", facecolor="white")

## ---- py-paises ----
countries = ["country_1", "country_2", "country_3"]
print(others[countries].mean().round(1).tolist())
base = others.loc[others["day"] <= 7 * 365, countries].mean()  # the seven quiet years equal 100
hundred = (100 * others[countries] / base).rolling(30).mean()
print(hundred.max().round(0).tolist(), (hundred.idxmax() + 1).tolist())
print([int((hundred.loc[2974:, p] > 200).sum()) for p in countries])

fig, ax = plt.subplots(figsize=(7, 3.9))
for p, c, t, (x, y) in zip(countries, ("#ffa500", "#1f3fd6", "#1c7c2c"), ("Country 1", "Country 2", "Country 3"), ((3190, 335), (2550, 330), (1730, 262))):
    ax.plot(others["day"], hundred[p], color=c, linewidth=1.7)
    ax.text(x, y, t, color="#b36b00" if c == "#ffa500" else c, fontsize=9, fontweight="bold", va="center")
ax.axhline(100, color="#666666", linestyle=":", linewidth=1)
ax.set(xlim=(0, 4015), ylim=(0, 400))
ax.set_xticks(years + 182, [f"Year {i + 1}" for i in range(11)])
ax.tick_params(length=0, labelsize=8)
ax.grid(axis="y", color="#ececec")
ax.set_axisbelow(True)
ax.spines[:].set_visible(False)
fig.tight_layout()
fig.suptitle("The same crisis in three countries, and in one it lasted more than twice as long", x=0.02, y=1.07, ha="left", fontweight="bold", fontsize=12)
fig.text(0.02, 0.98, "Uncertainty index of three invented countries. Each one's average over years 1 to 7 equals 100", color="#666666", fontsize=8.8)
fig.text(0.02, -0.03, "Average of the last 30 days. Simulated data.", color="#666666", fontsize=8)

## ---- py-guardar6 ----
fig.savefig("img/ch13-paises-py.png", dpi=200, bbox_inches="tight", facecolor="white")
import json
with open("img/ch13-serie.js", "w", encoding="utf8") as o:
    o.write("window.SERIE=" + json.dumps(dict(y=[None if np.isnan(v) else round(v, 2) for v in series["smooth"]],
        e=[[int(a), b.replace("\n", " ")] for a, b in sorted((events.set_index("day")["label"].to_dict() | close_up.set_index("day")["label"].to_dict()).items())]),
        ensure_ascii=False, separators=(",", ":")) + ";\n")
