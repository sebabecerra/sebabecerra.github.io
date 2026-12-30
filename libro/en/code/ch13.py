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
    (2975, "Lockdown"), (3090, "Activity\nfalls 15%"), (3230, "Lockdown\nends"), (3480, "Referendum"),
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
