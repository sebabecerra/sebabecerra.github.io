## ---- py-datos ----
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy.interpolate import CubicSpline

yields = pd.read_csv("data/yields.csv", index_col="month")
maturities = np.array([1, 3, 6, 12, 24, 36, 48, 60, 120])
Y = yields.to_numpy()
print(yields.loc[[170, 209, 240]].to_string())

## ---- py-crudo ----
fig, ax = plt.subplots(figsize=(7, 3.4))
for i, p in enumerate(maturities):
    ax.plot(yields.index, Y[:, i], label=p, linewidth=1.2)
ax.legend(title="Maturity\n(months)", loc="center left", bbox_to_anchor=(1, 0.5), frameon=False, fontsize=8)
ax.set_xlabel("month")
ax.spines[["top", "right"]].set_visible(False)
ax.set_title("Nine lines for something that is not nine things\n", loc="left", fontweight="bold", fontsize=11.5)
ax.text(0, 1.03, "Interest rates of an invented country by maturity, %", transform=ax.transAxes, color="#666666", fontsize=9)
ax.text(0, -0.24, "Simulated data.", transform=ax.transAxes, color="#666666", fontsize=8)

## ---- py-guardar0 ----
fig.savefig("img/ch16-crudo-py.png", dpi=200, bbox_inches="tight")

## ---- py-eje ----
fig, axes = plt.subplots(1, 2, figsize=(7, 3))
axes[0].plot([str(p) for p in maturities], Y[169], "o-", color="#257de0", markersize=5)
axes[1].plot(maturities, Y[169], "o-", color="#257de0", markersize=5)
for ax, title in zip(axes, ("Maturity as a label", "Maturity as a number")):
    ax.set_title(title, loc="left", fontsize=9.5)
    ax.set(ylim=(0, 4), xlabel="maturity in months")
    ax.spines[["top", "right"]].set_visible(False)
fig.tight_layout()
fig.suptitle("The axis on the left squeezes together distant maturities", x=0.02, y=1.09, ha="left", fontweight="bold")
fig.text(0.02, 0.985, "Rates in month 170, %", color="#666666", fontsize=9)
fig.text(0.02, -0.04, "Simulated data.", color="#666666", fontsize=8)

## ---- py-guardar1 ----
fig.savefig("img/ch16-eje-py.png", dpi=200, bbox_inches="tight")

## ---- py-cargas ----
lam = 0.0609

def loadings(maturity):
    x = lam * np.asarray(maturity)
    s = (1 - np.exp(-x)) / x
    return np.column_stack([np.ones(len(x)), s, s - np.exp(-x)])

print(loadings([1, 30, 120]).round(2))

## ---- py-piezas ----
m = np.arange(1, 121)
fig, ax = plt.subplots(figsize=(7, 3.1))
for weight, piece, c, dy in zip(loadings(m).T, ("level", "slope", "curvature"), ("#191919", "#257de0", "#b84a10"), (0, 0.04, -0.04)):
    ax.plot(m, weight, color=c, linewidth=2)
    ax.text(122, weight[-1] + dy, piece, color=c, va="center", fontsize=9.5)
ax.set(xlim=(0, 140), ylim=(0, 1.05), xlabel="maturity in months")
ax.set_xticks([1, 12, 30, 60, 120])
ax.spines[["top", "right"]].set_visible(False)
ax.set_title("Three simple shapes that add up to almost any curve\n", loc="left", fontweight="bold", fontsize=11.5)
ax.text(0, 1.03, "Weight of each piece by maturity, Nelson and Siegel model", transform=ax.transAxes, color="#666666", fontsize=9)

## ---- py-guardar2 ----
fig.savefig("img/ch16-piezas-py.png", dpi=200, bbox_inches="tight")

## ---- py-ajuste ----
X = loadings(maturities)
betas = np.linalg.lstsq(X, Y.T, rcond=None)[0].T  # one regression per month, all at once
print(betas[[169, 208, 239]].round(2))

error = Y - betas @ X.T
print(np.abs(error).mean().round(3), np.abs(error).max().round(3))

## ---- py-forward ----
def forward(beta, m):  # instantaneous forward rate
    x = lam * m
    return beta[0] + beta[1] * np.exp(-x) + beta[2] * x * np.exp(-x)

spline = CubicSpline(maturities, Y[239], bc_type="natural")
today = {
    "Spline: goes through every point": ("#f47230", spline(m), spline(m) + m * spline(m, 1)),
    "Nelson-Siegel: three numbers": ("#257de0", loadings(m) @ betas[239], forward(betas[239], m))}

fig, axes = plt.subplots(1, 2, figsize=(7, 3.4), sharey=True)
for model, (c, rate, fwd) in today.items():
    print(model, rate.min().round(2), rate.max().round(2), fwd.min().round(2), fwd.max().round(2))
    axes[0].plot(m, rate, color=c, linewidth=2, label=model)
    axes[1].plot(m, fwd, color=c, linewidth=2)
axes[0].scatter(maturities, Y[239], color="#191919", s=18, zorder=3)
axes[0].legend(frameon=False, fontsize=8.5)
for ax, title in zip(axes, ("Yield curve", "Implied forward rates")):
    ax.set_title(title, loc="left", fontsize=9.5)
    ax.set_xlabel("maturity in months")
    ax.set_xticks([1, 24, 60, 120])
    ax.spines[["top", "right"]].set_visible(False)
fig.tight_layout()
fig.suptitle("Two almost identical curves that expect different futures", x=0.02, y=1.08, ha="left", fontweight="bold")
fig.text(0.02, 0.985, "Rates in month 240, %", color="#666666", fontsize=9)
fig.text(0.02, -0.04, "Simulated data.", color="#666666", fontsize=8)

## ---- py-guardar3 ----
fig.savefig("img/ch16-forward-py.png", dpi=200, bbox_inches="tight")

## ---- py-titulo ----
spread = pd.Series(Y[:, 8] - Y[:, 0], index=yields.index)  # 10-year rate minus 1-month rate
inverted = spread[spread < 0].index.to_series()
runs = inverted.groupby((inverted.diff() != 1).cumsum()).agg(["min", "max", "count"])
print(runs.to_string(index=False))
print(spread.idxmin(), spread.min().round(2), spread[240].round(2))

## ---- py-final ----
from matplotlib.colors import LinearSegmentedColormap

amber = LinearSegmentedColormap.from_list("", ["#15171c", "#5c3700", "#a86500", "#ffb000", "#fff3cf"])
fig = plt.figure(figsize=(7, 6.4), facecolor="#0b0d11")
g = fig.add_gridspec(2, 2, left=0.055, right=0.985, top=0.855, bottom=0.115, hspace=0.42, wspace=0.13)
a, b, c = fig.add_subplot(g[0, 0]), fig.add_subplot(g[0, 1]), fig.add_subplot(g[1, :])

for month, colour_id in ((170, "#4fa8ff"), (209, "#f2f2f2"), (240, "#ffb000")):
    beta = betas[month - 1]
    a.plot(m, loadings(m) @ beta, color=colour_id, linewidth=1.9)
    a.scatter(maturities, Y[month - 1], color=colour_id, s=11, zorder=3)
    b.plot(m, forward(beta, m), color=colour_id, linewidth=1.9)
    c.axvline(month, color=colour_id, linestyle=":", linewidth=1.1)
    c.text(month, 122, month, color=colour_id, fontsize=7.5, ha="center")
a.text(47, 1.9, "month 170: steep", color="#4fa8ff", fontsize=8.2, va="center")
a.text(14, 8.6, "month 209: inverted", color="#f2f2f2", fontsize=8.2, va="center")
a.text(121, 6.1, "month 240: today", color="#ffb000", fontsize=8.2, ha="right", va="center")

image = c.pcolormesh(yields.index, m, loadings(m) @ betas.T, cmap=amber, shading="nearest", rasterized=True)
c.bar(inverted, 8, bottom=-11, width=1, color="#f2f2f2")
c.text(21, -7, "inverted", color="#f2f2f2", fontsize=7.5, ha="right", va="center")
c.set(xlim=(0, 243), ylim=(-12, 120), xlabel="month", yticks=[1, 24, 60, 120], xticks=range(0, 241, 60))
colour_bar = fig.colorbar(image, ax=c, pad=0.015, fraction=0.025)
colour_bar.ax.set_title("%", color="#b8b8b8", fontsize=8)
colour_bar.outline.set_visible(False)

for ax, title in ((a, "Rate by maturity, %"), (b, "Forward rate implied by each curve, %"), (c, "All 240 months: rate by maturity (vertical, in months)")):
    ax.set_title(title, loc="left", color="#f2f2f2", fontsize=9.5, pad=12 if ax is c else 6)
for ax, title in ((a, "maturity in months"), (b, "months ahead")):
    ax.set(ylim=(0, 9.6), xticks=[1, 24, 60, 120], xlabel=title)
    ax.grid(color="#22262e", linewidth=0.6)
for ax in (a, b, c, colour_bar.ax):
    ax.set_facecolor("#0b0d11")
    ax.tick_params(colors="#b8b8b8", length=0, labelsize=8)
    ax.xaxis.label.set(color="#b8b8b8", fontsize=8)
    ax.spines[:].set_visible(False)
fig.text(0.02, 0.955, "The curve spent 37 months inverted, and now slopes up again", color="#ffb000", fontsize=12.5, fontweight="bold")
fig.text(0.02, 0.92, "Interest rates of an invented country. Dots are observed; lines are the Nelson and Siegel model", color="#b8b8b8", fontsize=8.6)
fig.text(0.02, 0.02, "Simulated data. Inverted: the 10-year rate is below the 1-month rate.", color="#b8b8b8", fontsize=7.6)

## ---- py-guardar4 ----
fig.savefig("img/ch16-final-py.png", dpi=200, facecolor=fig.get_facecolor())
with open("img/ch16-curva.js", "w") as file:  # data for the interactive chart
    file.write(f"var CURVA={{'y':{Y.tolist()},'b':{betas.round(3).tolist()}}};")
