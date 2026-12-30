## ---- py-datos ----
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy.interpolate import CubicSpline

tasas = pd.read_csv("datos/tasas.csv", index_col="mes")
plazos = np.array([1, 3, 6, 12, 24, 36, 48, 60, 120])
Y = tasas.to_numpy()
print(tasas.loc[[170, 209, 240]].to_string())

## ---- py-crudo ----
fig, ax = plt.subplots(figsize=(7, 3.4))
for i, p in enumerate(plazos):
    ax.plot(tasas.index, Y[:, i], label=p, linewidth=1.2)
ax.legend(title="Plazo\n(meses)", loc="center left", bbox_to_anchor=(1, 0.5), frameon=False, fontsize=8)
ax.set_xlabel("mes")
ax.spines[["top", "right"]].set_visible(False)
ax.set_title("Nueve líneas para algo que no son nueve cosas\n", loc="left", fontweight="bold", fontsize=11.5)
ax.text(0, 1.03, "Tasas de interés de un país inventado según el plazo, %", transform=ax.transAxes, color="#666666", fontsize=9)
ax.text(0, -0.24, "Datos simulados.", transform=ax.transAxes, color="#666666", fontsize=8)

## ---- py-guardar0 ----
fig.savefig("img/cap16-crudo-py.png", dpi=200, bbox_inches="tight")

## ---- py-eje ----
fig, ejes = plt.subplots(1, 2, figsize=(7, 3))
ejes[0].plot([str(p) for p in plazos], Y[169], "o-", color="#257de0", markersize=5)
ejes[1].plot(plazos, Y[169], "o-", color="#257de0", markersize=5)
for ax, titulo in zip(ejes, ("El plazo como etiqueta", "El plazo como número")):
    ax.set_title(titulo, loc="left", fontsize=9.5)
    ax.set(ylim=(0, 4), xlabel="plazo en meses")
    ax.spines[["top", "right"]].set_visible(False)
fig.tight_layout()
fig.suptitle("El eje de la izquierda junta plazos que están muy lejos", x=0.02, y=1.09, ha="left", fontweight="bold")
fig.text(0.02, 0.985, "Tasas del mes 170, %", color="#666666", fontsize=9)
fig.text(0.02, -0.04, "Datos simulados.", color="#666666", fontsize=8)

## ---- py-guardar1 ----
fig.savefig("img/cap16-eje-py.png", dpi=200, bbox_inches="tight")

## ---- py-cargas ----
lam = 0.0609

def cargas(plazo):
    x = lam * np.asarray(plazo)
    s = (1 - np.exp(-x)) / x
    return np.column_stack([np.ones(len(x)), s, s - np.exp(-x)])

print(cargas([1, 30, 120]).round(2))

## ---- py-piezas ----
m = np.arange(1, 121)
fig, ax = plt.subplots(figsize=(7, 3.1))
for peso, pieza, c, dy in zip(cargas(m).T, ("nivel", "pendiente", "curvatura"), ("#191919", "#257de0", "#b84a10"), (0, 0.04, -0.04)):
    ax.plot(m, peso, color=c, linewidth=2)
    ax.text(122, peso[-1] + dy, pieza, color=c, va="center", fontsize=9.5)
ax.set(xlim=(0, 140), ylim=(0, 1.05), xlabel="plazo en meses")
ax.set_xticks([1, 12, 30, 60, 120])
ax.spines[["top", "right"]].set_visible(False)
ax.set_title("Tres formas simples que, sumadas, hacen casi cualquier curva\n", loc="left", fontweight="bold", fontsize=11.5)
ax.text(0, 1.03, "Peso de cada pieza según el plazo, modelo de Nelson y Siegel", transform=ax.transAxes, color="#666666", fontsize=9)

## ---- py-guardar2 ----
fig.savefig("img/cap16-piezas-py.png", dpi=200, bbox_inches="tight")

## ---- py-ajuste ----
X = cargas(plazos)
betas = np.linalg.lstsq(X, Y.T, rcond=None)[0].T  # una regresión por mes, todas de una vez
print(betas[[169, 208, 239]].round(2))

error = Y - betas @ X.T
print(np.abs(error).mean().round(3), np.abs(error).max().round(3))

## ---- py-forward ----
def adelante(beta, m):  # tasa forward instantánea
    x = lam * m
    return beta[0] + beta[1] * np.exp(-x) + beta[2] * x * np.exp(-x)

spline = CubicSpline(plazos, Y[239], bc_type="natural")
hoy = {
    "Spline: pasa por todos los puntos": ("#f47230", spline(m), spline(m) + m * spline(m, 1)),
    "Nelson-Siegel: tres números": ("#257de0", cargas(m) @ betas[239], adelante(betas[239], m))}

fig, ejes = plt.subplots(1, 2, figsize=(7, 3.4), sharey=True)
for modelo, (c, tasa, fwd) in hoy.items():
    print(modelo, tasa.min().round(2), tasa.max().round(2), fwd.min().round(2), fwd.max().round(2))
    ejes[0].plot(m, tasa, color=c, linewidth=2, label=modelo)
    ejes[1].plot(m, fwd, color=c, linewidth=2)
ejes[0].scatter(plazos, Y[239], color="#191919", s=18, zorder=3)
ejes[0].legend(frameon=False, fontsize=8.5)
for ax, titulo in zip(ejes, ("Curva de tasas", "Tasas forward que implica")):
    ax.set_title(titulo, loc="left", fontsize=9.5)
    ax.set_xlabel("plazo en meses")
    ax.set_xticks([1, 24, 60, 120])
    ax.spines[["top", "right"]].set_visible(False)
fig.tight_layout()
fig.suptitle("Dos curvas casi iguales que esperan futuros distintos", x=0.02, y=1.08, ha="left", fontweight="bold")
fig.text(0.02, 0.985, "Tasas del mes 240, %", color="#666666", fontsize=9)
fig.text(0.02, -0.04, "Datos simulados.", color="#666666", fontsize=8)

## ---- py-guardar3 ----
fig.savefig("img/cap16-forward-py.png", dpi=200, bbox_inches="tight")

## ---- py-titulo ----
diferencia = pd.Series(Y[:, 8] - Y[:, 0], index=tasas.index)  # tasa a 10 años menos tasa a 1 mes
reves = diferencia[diferencia < 0].index.to_series()
tramos = reves.groupby((reves.diff() != 1).cumsum()).agg(["min", "max", "count"])
print(tramos.to_string(index=False))
print(diferencia.idxmin(), diferencia.min().round(2), diferencia[240].round(2))

## ---- py-final ----
from matplotlib.colors import LinearSegmentedColormap

ambar = LinearSegmentedColormap.from_list("", ["#15171c", "#5c3700", "#a86500", "#ffb000", "#fff3cf"])
fig = plt.figure(figsize=(7, 6.4), facecolor="#0b0d11")
g = fig.add_gridspec(2, 2, left=0.055, right=0.985, top=0.855, bottom=0.115, hspace=0.42, wspace=0.13)
a, b, c = fig.add_subplot(g[0, 0]), fig.add_subplot(g[0, 1]), fig.add_subplot(g[1, :])

for mes, color in ((170, "#4fa8ff"), (209, "#f2f2f2"), (240, "#ffb000")):
    beta = betas[mes - 1]
    a.plot(m, cargas(m) @ beta, color=color, linewidth=1.9)
    a.scatter(plazos, Y[mes - 1], color=color, s=11, zorder=3)
    b.plot(m, adelante(beta, m), color=color, linewidth=1.9)
    c.axvline(mes, color=color, linestyle=":", linewidth=1.1)
    c.text(mes, 122, mes, color=color, fontsize=7.5, ha="center")
a.text(47, 1.9, "mes 170: empinada", color="#4fa8ff", fontsize=8.2, va="center")
a.text(14, 8.6, "mes 209: al revés", color="#f2f2f2", fontsize=8.2, va="center")
a.text(121, 6.1, "mes 240: hoy", color="#ffb000", fontsize=8.2, ha="right", va="center")

imagen = c.pcolormesh(tasas.index, m, cargas(m) @ betas.T, cmap=ambar, shading="nearest", rasterized=True)
c.bar(reves, 8, bottom=-11, width=1, color="#f2f2f2")
c.text(21, -7, "al revés", color="#f2f2f2", fontsize=7.5, ha="right", va="center")
c.set(xlim=(0, 243), ylim=(-12, 120), xlabel="mes", yticks=[1, 24, 60, 120], xticks=range(0, 241, 60))
barra = fig.colorbar(imagen, ax=c, pad=0.015, fraction=0.025)
barra.ax.set_title("%", color="#b8b8b8", fontsize=8)
barra.outline.set_visible(False)

for ax, titulo in ((a, "Tasa según el plazo, %"), (b, "Tasa forward que implica cada curva, %"), (c, "Los 240 meses: tasa por plazo (vertical, en meses)")):
    ax.set_title(titulo, loc="left", color="#f2f2f2", fontsize=9.5, pad=12 if ax is c else 6)
for ax, titulo in ((a, "plazo en meses"), (b, "meses hacia adelante")):
    ax.set(ylim=(0, 9.6), xticks=[1, 24, 60, 120], xlabel=titulo)
    ax.grid(color="#22262e", linewidth=0.6)
for ax in (a, b, c, barra.ax):
    ax.set_facecolor("#0b0d11")
    ax.tick_params(colors="#b8b8b8", length=0, labelsize=8)
    ax.xaxis.label.set(color="#b8b8b8", fontsize=8)
    ax.spines[:].set_visible(False)
fig.text(0.02, 0.955, "La curva pasó 37 meses al revés, y ya volvió a subir con el plazo", color="#ffb000", fontsize=12.5, fontweight="bold")
fig.text(0.02, 0.92, "Tasas de interés de un país inventado. Los puntos son lo observado y las líneas, el modelo de Nelson y Siegel", color="#b8b8b8", fontsize=8.6)
fig.text(0.02, 0.02, "Datos simulados. Al revés: la tasa a 10 años es menor que la tasa a 1 mes.", color="#b8b8b8", fontsize=7.6)

## ---- py-guardar4 ----
fig.savefig("img/cap16-final-py.png", dpi=200, facecolor=fig.get_facecolor())
with open("img/cap16-curva.js", "w") as archivo:  # datos del gráfico interactivo
    archivo.write(f"var CURVA={{'y':{Y.tolist()},'b':{betas.round(3).tolist()}}};")
