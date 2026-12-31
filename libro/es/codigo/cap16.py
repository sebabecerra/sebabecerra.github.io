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

## ---- py-svensson ----
def cargas4(plazo, lam2=0.2):  # las tres de antes y una joroba más cerca del comienzo
    z = lam2 * np.asarray(plazo)
    return np.column_stack([cargas(plazo), (1 - np.exp(-z)) / z - np.exp(-z)])

X4 = cargas4(plazos)
betas4 = np.linalg.lstsq(X4, Y.T, rcond=None)[0].T
print(betas4[[169, 208, 239]].round(2))
print(np.abs(Y - betas4 @ X4.T).mean().round(3))

## ---- py-prueba ----
def escondido(D):  # esconde un plazo, ajusta con los otros ocho y mide cuánto se equivoca
    e = []
    for j in range(1, 8):
        k = np.arange(9) != j
        b = np.linalg.lstsq(D[k], Y[:, k].T, rcond=None)[0]
        e.append(np.abs(Y[:, j] - D[j] @ b))
    return np.mean(e)

e_spline = np.mean([np.abs(Y[:, j] - CubicSpline(np.delete(plazos, j), np.delete(Y, j, 1), axis=1, bc_type="natural")(plazos[j]))
                    for j in range(1, 8)])
prueba = pd.DataFrame({"visto": [0, np.abs(Y - betas4 @ X4.T).mean(), np.abs(error).mean()],
                       "oculto": [e_spline, escondido(X4), escondido(X)]}, index=["Spline", "Svensson", "Nelson-Siegel"])
print(prueba.round(3).to_string())

fig, ax = plt.subplots(figsize=(7, 3.3))
for (modelo, v), c, dy in zip(prueba.iterrows(), ("#f47230", "#7a4fc4", "#257de0"), (0, 0.004, -0.004)):
    ax.plot([0, 1], v, "o-", color=c, linewidth=2, markersize=7)
    ax.text(1.04, v.iloc[1] + dy, f"{modelo} {v.iloc[1]:.3f}".replace(".", ","), color=c, va="center", fontsize=9.5)
ax.set(xlim=(-0.25, 1.6), ylim=(-0.008, 0.12), xticks=[0, 1], yticks=[0, 0.05, 0.1])
ax.set_xticklabels(["en los puntos que vio", "en el punto que le escondimos"], fontsize=9.5)
ax.spines[["top", "right", "bottom"]].set_visible(False)
ax.tick_params(length=0)
ax.set_title("El que nunca falla es el que peor adivina\n", loc="left", fontweight="bold", fontsize=11.5)
ax.text(0, 1.03, "Error típico de cada método en 240 meses, puntos porcentuales", transform=ax.transAxes, color="#666666", fontsize=9)
ax.text(0, -0.24, "Datos simulados.", transform=ax.transAxes, color="#666666", fontsize=8)

## ---- py-guardar5 ----
fig.savefig("img/cap16-prueba-py.png", dpi=200, bbox_inches="tight")

## ---- py-memoria ----
antes, despues = betas[:-1], betas[1:]
phi = (((antes - antes.mean(0)) * (despues - despues.mean(0))).sum(0) / ((antes - antes.mean(0)) ** 2).sum(0))
const = despues.mean(0) - phi * antes.mean(0)
Q = np.diag(((despues - const - phi * antes) ** 2).mean(0))  # cuánto se mueve cada peso de un mes a otro
R = np.diag(error.var(axis=0, ddof=1))  # cuánto ruido trae cada plazo
print(phi.round(3), np.sqrt(np.diag(Q)).round(2), np.sqrt(np.diag(R)).round(2))

## ---- py-kalman ----
def kalman(Y, H, const, phi, Q, R):
    F, n = np.diag(phi), len(Y)
    b, P = betas[0], np.diag(betas.var(axis=0, ddof=1))
    bp, Pp, bf, Pf = np.zeros((n, 3)), np.zeros((n, 3, 3)), np.zeros((n, 3)), np.zeros((n, 3, 3))
    for t in range(n):
        bp[t], Pp[t] = const + F @ b, F @ P @ F + Q                    # 1. qué esperaba
        sorpresa = Y[t] - H @ bp[t]                                 # 2. cuánto se equivocó
        K = Pp[t] @ H.T @ np.linalg.inv(H @ Pp[t] @ H.T + R)         # 3. cuánto creerle al dato nuevo
        b, P = bp[t] + K @ sorpresa, (np.eye(3) - K @ H) @ Pp[t]      # 4. corrige
        bf[t], Pf[t] = b, P
    suave = bf.copy()
    for t in range(n - 2, -1, -1):                                   # 5. repasa hacia atrás
        suave[t] += Pf[t] @ F @ np.linalg.inv(Pp[t + 1]) @ (suave[t + 1] - bp[t + 1])
    return suave, P

estado, duda = kalman(Y, X, const, phi, Q, R)
print(estado[[169, 208, 239]].round(2))
print(np.abs(np.diff(betas, axis=0)).mean(0).round(2), np.abs(np.diff(estado, axis=0)).mean(0).round(2))

## ---- py-factores ----
fig, ejes = plt.subplots(3, 1, figsize=(7, 5.4), sharex=True)
for ax, j, titulo in zip(ejes, range(3), ("nivel", "pendiente", "curvatura")):
    ax.scatter(tasas.index, betas[:, j], color="#9aa7b5", s=7)
    ax.plot(tasas.index, estado[:, j], color="#d9730d", linewidth=1.7)
    ax.set_title(titulo, loc="left", fontsize=9.5)
    ax.spines[["top", "right"]].set_visible(False)
ejes[2].set_xlabel("mes")
fig.tight_layout()
fig.suptitle("Kalman separa el movimiento del ruido, sobre todo en la curvatura", x=0.02, y=1.05, ha="left", fontweight="bold", fontsize=11.5)
fig.text(0.02, 0.995, "Peso de cada pieza por mes. Puntos: una regresión por mes. Línea: filtro de Kalman", color="#666666", fontsize=9)
fig.text(0.02, -0.02, "Datos simulados.", color="#666666", fontsize=8)

## ---- py-guardar6 ----
fig.savefig("img/cap16-factores-py.png", dpi=200, bbox_inches="tight")

## ---- py-proyeccion ----
H = cargas(m)
b, P = estado[239], duda
futuro, ancho = np.zeros((13, 3)), np.zeros((13, 120))
futuro[0] = b
for h in range(1, 13):
    b, P = const + phi * b, np.diag(phi) @ P @ np.diag(phi) + Q
    futuro[h] = b
    ancho[h] = 1.645 * np.sqrt(((H @ P) * H).sum(1))  # nueve de cada diez veces
centro = futuro @ H.T
for p in (1, 120):
    print(p, centro[0, p - 1].round(2), centro[12, p - 1].round(2), (centro - ancho)[12, p - 1].round(2), (centro + ancho)[12, p - 1].round(2))

## ---- py-abanico ----
fig, ejes = plt.subplots(1, 2, figsize=(7, 3.3), sharey=True)
for ax, p, i, titulo in zip(ejes, (1, 120), (0, 8), ("Tasa a 1 mes, %", "Tasa a 10 años, %")):
    x = np.arange(240, 253)
    ax.plot(range(169, 241), Y[168:, i], color="#191919", linewidth=1.4)
    ax.fill_between(x, (centro - ancho)[:, p - 1], (centro + ancho)[:, p - 1], color="#f47230", alpha=0.25, linewidth=0)
    ax.plot(x, centro[:, p - 1], "--", color="#c4500f", linewidth=1.8)
    ax.set_title(titulo, loc="left", fontsize=9.5)
    ax.set(xticks=[180, 204, 228, 252], ylim=(0, 10), xlabel="mes")
    ax.spines[["top", "right"]].set_visible(False)
fig.tight_layout()
fig.suptitle("En un año la tasa a un mes podría estar entre 2,6 y 5,9%", x=0.02, y=1.08, ha="left", fontweight="bold", fontsize=11.5)
fig.text(0.02, 0.985, "Línea cortada: proyección. Franja: nueve de cada diez veces", color="#666666", fontsize=9)
fig.text(0.02, -0.04, "Datos simulados.", color="#666666", fontsize=8)

## ---- py-guardar8 ----
fig.savefig("img/cap16-abanico-py.png", dpi=200, bbox_inches="tight")

## ---- py-terminal ----
fig, ejes = plt.subplots(2, 2, figsize=(7.6, 6.6), facecolor="#07090d")
(a, b), (c, d) = ejes
for k, color, texto in ((240, "#ffb000", "mes 240 (hoy)"), (228, "#ff6b6b", "mes 228 (hace un año)")):
    a.plot(m, H @ estado[k - 1], color=color, linewidth=2, label=texto)
    a.plot(plazos, Y[k - 1], "o:", color=color, markersize=3.5, linewidth=0.9)
    b.plot(m, adelante(estado[k - 1], m), color=color, linewidth=2, label=texto)
c.plot(m, H @ estado[239], color="#35c2ff", linewidth=2, label="hoy")
d.plot(m, adelante(estado[239], m), color="#35c2ff", linewidth=2, label="hoy")
c.scatter(plazos, Y[239], color="#ffd166", s=14, zorder=3)
for h, color in zip((1, 3, 6, 12), ("#ffb000", "#ff6b6b", "#c792ea", "#7ae582")):
    c.plot(m, H @ futuro[h], "--", color=color, linewidth=1.6, label=f"+{h}M")
    d.plot(m, adelante(futuro[h], m), "--", color=color, linewidth=1.6, label=f"+{h}M")
for ax, titulo in zip(ejes.flat, ("Curvas filtradas: hoy y hace un año, %", "Curvas forward, %", "Curvas proyectadas, %", "Curvas forward proyectadas, %")):
    ax.set_facecolor("#0d1520")
    ax.set_title(titulo, loc="left", color="#f2f2f2", fontsize=9.5, fontweight="bold", pad=8)
    ax.grid(color="#1d3340", linewidth=0.7)
    ax.set(xlim=(-3, 124), ylim=(4, 6.4), xticks=[1, 24, 60, 120], xlabel="plazo en meses" if ax in (a, c) else "meses hacia adelante")
    ax.tick_params(colors="#c8d0d8", length=0, labelsize=8)
    ax.xaxis.label.set(color="#c8d0d8", fontsize=8)
    ax.spines[:].set_visible(False)
    ax.legend(frameon=False, fontsize=7.3, labelcolor="#f2f2f2", loc="upper left" if ax in (a, b) else "lower right",
              ncol=1 if ax in (a, b) else 2, handlelength=1.6)
fig.subplots_adjust(left=0.05, right=0.985, top=0.86, bottom=0.11, hspace=0.42, wspace=0.13)
fig.text(0.015, 0.955, "En un año bajaron las tasas cortas y subieron las largas", color="#ffb000", fontsize=12.5, fontweight="bold")
fig.text(0.015, 0.92, "Líneas: modelo. Puntos: tasas observadas. Líneas cortadas: proyección a 1, 3, 6 y 12 meses", color="#b8b8b8", fontsize=8.6)
fig.text(0.015, 0.02, "Datos simulados. Modelo de Nelson y Siegel con filtro de Kalman; proyección AR(1) de cada pieza.", color="#b8b8b8", fontsize=7.6)

## ---- py-guardar7 ----
fig.savefig("img/cap16-terminal-py.png", dpi=200, facecolor=fig.get_facecolor())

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
    archivo.write(f"var CURVA={{'y':{Y.tolist()},'b':{betas.round(3).tolist()},'k':{estado.round(3).tolist()},'s':{betas4.round(3).tolist()},'c':{const.round(5).tolist()},'f':{phi.round(5).tolist()}}};")
