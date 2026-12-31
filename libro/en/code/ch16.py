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

## ---- py-svensson ----
def loadings4(maturity, lam2=0.2):  # the three from before plus a hump closer to the start
    z = lam2 * np.asarray(maturity)
    return np.column_stack([loadings(maturity), (1 - np.exp(-z)) / z - np.exp(-z)])

X4 = loadings4(maturities)
betas4 = np.linalg.lstsq(X4, Y.T, rcond=None)[0].T
print(betas4[[169, 208, 239]].round(2))
print(np.abs(Y - betas4 @ X4.T).mean().round(3))

## ---- py-prueba ----
def hidden_error(D):  # hides one maturity, fits the other eight and measures the miss
    e = []
    for j in range(1, 8):
        k = np.arange(9) != j
        b = np.linalg.lstsq(D[k], Y[:, k].T, rcond=None)[0]
        e.append(np.abs(Y[:, j] - D[j] @ b))
    return np.mean(e)

e_spline = np.mean([np.abs(Y[:, j] - CubicSpline(np.delete(maturities, j), np.delete(Y, j, 1), axis=1, bc_type="natural")(maturities[j]))
                    for j in range(1, 8)])
test = pd.DataFrame({"seen": [0, np.abs(Y - betas4 @ X4.T).mean(), np.abs(error).mean()],
                       "hidden": [e_spline, hidden_error(X4), hidden_error(X)]}, index=["Spline", "Svensson", "Nelson-Siegel"])
print(test.round(3).to_string())

fig, ax = plt.subplots(figsize=(7, 3.3))
for (model, v), c, dy in zip(test.iterrows(), ("#f47230", "#7a4fc4", "#257de0"), (0, 0.004, -0.004)):
    ax.plot([0, 1], v, "o-", color=c, linewidth=2, markersize=7)
    ax.text(1.04, v.iloc[1] + dy, f"{model} {v.iloc[1]:.3f}", color=c, va="center", fontsize=9.5)
ax.set(xlim=(-0.25, 1.6), ylim=(-0.008, 0.12), xticks=[0, 1], yticks=[0, 0.05, 0.1])
ax.set_xticklabels(["on the points it saw", "on the point we hid"], fontsize=9.5)
ax.spines[["top", "right", "bottom"]].set_visible(False)
ax.tick_params(length=0)
ax.set_title("The one that never misses is the worst at guessing\n", loc="left", fontweight="bold", fontsize=11.5)
ax.text(0, 1.03, "Typical error of each method over 240 months, percentage points", transform=ax.transAxes, color="#666666", fontsize=9)
ax.text(0, -0.24, "Simulated data.", transform=ax.transAxes, color="#666666", fontsize=8)

## ---- py-guardar5 ----
fig.savefig("img/ch16-prueba-py.png", dpi=200, bbox_inches="tight")

## ---- py-memoria ----
before, after = betas[:-1], betas[1:]
phi = (((before - before.mean(0)) * (after - after.mean(0))).sum(0) / ((before - before.mean(0)) ** 2).sum(0))
const = after.mean(0) - phi * before.mean(0)
Q = np.diag(((after - const - phi * before) ** 2).mean(0))  # how much each weight moves from one month to the next
R = np.diag(error.var(axis=0, ddof=1))  # how much noise each maturity carries
print(phi.round(3), np.sqrt(np.diag(Q)).round(2), np.sqrt(np.diag(R)).round(2))

## ---- py-kalman ----
def kalman(Y, H, const, phi, Q, R):
    F, n = np.diag(phi), len(Y)
    b, P = betas[0], np.diag(betas.var(axis=0, ddof=1))
    bp, Pp, bf, Pf = np.zeros((n, 3)), np.zeros((n, 3, 3)), np.zeros((n, 3)), np.zeros((n, 3, 3))
    for t in range(n):
        bp[t], Pp[t] = const + F @ b, F @ P @ F + Q                    # 1. what it expected
        surprise = Y[t] - H @ bp[t]                                 # 2. how far off it was
        K = Pp[t] @ H.T @ np.linalg.inv(H @ Pp[t] @ H.T + R)         # 3. how much to believe the new data
        b, P = bp[t] + K @ surprise, (np.eye(3) - K @ H) @ Pp[t]      # 4. correct
        bf[t], Pf[t] = b, P
    smooth = bf.copy()
    for t in range(n - 2, -1, -1):                                   # 5. go back over the past
        smooth[t] += Pf[t] @ F @ np.linalg.inv(Pp[t + 1]) @ (smooth[t + 1] - bp[t + 1])
    return smooth, P

state, doubt = kalman(Y, X, const, phi, Q, R)
print(state[[169, 208, 239]].round(2))
print(np.abs(np.diff(betas, axis=0)).mean(0).round(2), np.abs(np.diff(state, axis=0)).mean(0).round(2))

## ---- py-factores ----
fig, axes = plt.subplots(3, 1, figsize=(7, 5.4), sharex=True)
for ax, j, title in zip(axes, range(3), ("level", "slope", "curvature")):
    ax.scatter(yields.index, betas[:, j], color="#9aa7b5", s=7)
    ax.plot(yields.index, state[:, j], color="#d9730d", linewidth=1.7)
    ax.set_title(title, loc="left", fontsize=9.5)
    ax.spines[["top", "right"]].set_visible(False)
axes[2].set_xlabel("month")
fig.tight_layout()
fig.suptitle("Kalman separates movement from noise, above all in the curvature", x=0.02, y=1.05, ha="left", fontweight="bold", fontsize=11.5)
fig.text(0.02, 0.995, "Weight of each piece by month. Dots: one regression per month. Line: Kalman filter", color="#666666", fontsize=9)
fig.text(0.02, -0.02, "Simulated data.", color="#666666", fontsize=8)

## ---- py-guardar6 ----
fig.savefig("img/ch16-factores-py.png", dpi=200, bbox_inches="tight")

## ---- py-proyeccion ----
H = loadings(m)
b, P = state[239], doubt
future, width = np.zeros((13, 3)), np.zeros((13, 120))
future[0] = b
for h in range(1, 13):
    b, P = const + phi * b, np.diag(phi) @ P @ np.diag(phi) + Q
    future[h] = b
    width[h] = 1.645 * np.sqrt(((H @ P) * H).sum(1))  # nine times out of ten
centre = future @ H.T
for p in (1, 120):
    print(p, centre[0, p - 1].round(2), centre[12, p - 1].round(2), (centre - width)[12, p - 1].round(2), (centre + width)[12, p - 1].round(2))

## ---- py-abanico ----
fig, axes = plt.subplots(1, 2, figsize=(7, 3.3), sharey=True)
for ax, p, i, title in zip(axes, (1, 120), (0, 8), ("1-month rate, %", "10-year rate, %")):
    x = np.arange(240, 253)
    ax.plot(range(169, 241), Y[168:, i], color="#191919", linewidth=1.4)
    ax.fill_between(x, (centre - width)[:, p - 1], (centre + width)[:, p - 1], color="#f47230", alpha=0.25, linewidth=0)
    ax.plot(x, centre[:, p - 1], "--", color="#c4500f", linewidth=1.8)
    ax.set_title(title, loc="left", fontsize=9.5)
    ax.set(xticks=[180, 204, 228, 252], ylim=(0, 10), xlabel="month")
    ax.spines[["top", "right"]].set_visible(False)
fig.tight_layout()
fig.suptitle("In a year the one-month rate could be anywhere from 2.6 to 5.9%", x=0.02, y=1.08, ha="left", fontweight="bold", fontsize=11.5)
fig.text(0.02, 0.985, "Dashed line: projection. Band: nine times out of ten", color="#666666", fontsize=9)
fig.text(0.02, -0.04, "Simulated data.", color="#666666", fontsize=8)

## ---- py-guardar8 ----
fig.savefig("img/ch16-abanico-py.png", dpi=200, bbox_inches="tight")

## ---- py-terminal ----
fig, axes = plt.subplots(2, 2, figsize=(7.6, 6.6), facecolor="#07090d")
(a, b), (c, d) = axes
for k, colour_id, label in ((240, "#ffb000", "month 240 (today)"), (228, "#ff6b6b", "month 228 (a year ago)")):
    a.plot(m, H @ state[k - 1], color=colour_id, linewidth=2, label=label)
    a.plot(maturities, Y[k - 1], "o:", color=colour_id, markersize=3.5, linewidth=0.9)
    b.plot(m, forward(state[k - 1], m), color=colour_id, linewidth=2, label=label)
c.plot(m, H @ state[239], color="#35c2ff", linewidth=2, label="today")
d.plot(m, forward(state[239], m), color="#35c2ff", linewidth=2, label="today")
c.scatter(maturities, Y[239], color="#ffd166", s=14, zorder=3)
for h, colour_id in zip((1, 3, 6, 12), ("#ffb000", "#ff6b6b", "#c792ea", "#7ae582")):
    c.plot(m, H @ future[h], "--", color=colour_id, linewidth=1.6, label=f"+{h}M")
    d.plot(m, forward(future[h], m), "--", color=colour_id, linewidth=1.6, label=f"+{h}M")
for ax, title in zip(axes.flat, ("Filtered curves: today and a year ago, %", "Forward curves, %", "Projected curves, %", "Projected forward curves, %")):
    ax.set_facecolor("#0d1520")
    ax.set_title(title, loc="left", color="#f2f2f2", fontsize=9.5, fontweight="bold", pad=8)
    ax.grid(color="#1d3340", linewidth=0.7)
    ax.set(xlim=(-3, 124), ylim=(4, 6.4), xticks=[1, 24, 60, 120], xlabel="maturity in months" if ax in (a, c) else "months ahead")
    ax.tick_params(colors="#c8d0d8", length=0, labelsize=8)
    ax.xaxis.label.set(color="#c8d0d8", fontsize=8)
    ax.spines[:].set_visible(False)
    ax.legend(frameon=False, fontsize=7.3, labelcolor="#f2f2f2", loc="upper left" if ax in (a, b) else "lower right",
              ncol=1 if ax in (a, b) else 2, handlelength=1.6)
fig.subplots_adjust(left=0.05, right=0.985, top=0.86, bottom=0.11, hspace=0.42, wspace=0.13)
fig.text(0.015, 0.955, "In a year, short rates fell and long rates rose", color="#ffb000", fontsize=12.5, fontweight="bold")
fig.text(0.015, 0.92, "Lines: model. Dots: observed rates. Dashed lines: projection at 1, 3, 6 and 12 months", color="#b8b8b8", fontsize=8.6)
fig.text(0.015, 0.02, "Simulated data. Nelson and Siegel model with a Kalman filter; AR(1) projection of each piece.", color="#b8b8b8", fontsize=7.6)

## ---- py-guardar7 ----
fig.savefig("img/ch16-terminal-py.png", dpi=200, facecolor=fig.get_facecolor())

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
    file.write(f"var CURVA={{'y':{Y.tolist()},'b':{betas.round(3).tolist()},'k':{state.round(3).tolist()},'s':{betas4.round(3).tolist()},'c':{const.round(5).tolist()},'f':{phi.round(5).tolist()}}};")
