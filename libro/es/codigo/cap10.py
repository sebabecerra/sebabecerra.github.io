## ---- py-datos ----
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import matplotlib.dates as mdates
from scipy.stats import norm

ipc = pd.read_csv("datos/ipc_simulado.csv", parse_dates=["fecha"])
print(ipc.tail(3))

## ---- py-primero ----
con_indice = ipc.dropna(subset=["indice"])

fig, ax = plt.subplots(figsize=(7, 3.8))
ax.plot(con_indice["fecha"], con_indice["indice"])

## ---- py-guardar1 ----
fig.savefig("img/cap10-primero-py.png", dpi=200, bbox_inches="tight")

## ---- py-doce ----
s = ipc.set_index("fecha")["indice"]

# Octubre: el mismo cálculo que hace la oficina de estadísticas
print(round(100 * (s["2026-10-01"] / s["2025-10-01"] - 1), 1))

# Enero de 2024: cambia la base, el resultado no sirve
print(round(100 * (s["2024-01-01"] / s["2023-01-01"] - 1), 1))

## ---- py-tema ----
azul, tinta, gris = "#257de0", "#191919", "#666666"

def tema_libro(ax, titulo, bajada, nota):
    for lado in ("top", "right", "left"):
        ax.spines[lado].set_visible(False)
    ax.spines["bottom"].set_color("#cccccc")
    ax.grid(axis="y", color="#e6e6e6", linewidth=0.6)
    ax.set_axisbelow(True)
    ax.tick_params(length=0, colors=gris)
    ax.xaxis.set_major_locator(mdates.YearLocator())
    ax.xaxis.set_major_formatter(mdates.DateFormatter("%Y"))
    ax.set_title(titulo + "\n", loc="left", fontweight="bold", color=tinta)
    ax.text(0, 1.03, bajada, transform=ax.transAxes, color=gris, fontsize=9.5)
    ax.text(0, -0.12, nota, transform=ax.transAxes, color=gris, fontsize=7.5, va="top")

## ---- py-meta ----
ultimo = ipc.iloc[-1]

fig, ax = plt.subplots(figsize=(7, 4.2))
ax.axhspan(2, 4, color="#f0f0f0")
ax.axhline(3, color=gris, linestyle="--", linewidth=0.8)
ax.plot(ipc["fecha"], ipc["var_12m"], color=azul, linewidth=2)
ax.scatter(ultimo["fecha"], ultimo["var_12m"], color=azul, s=28, zorder=3)
ax.annotate(f"{ultimo['var_12m']}%".replace(".", ","), (ultimo["fecha"], ultimo["var_12m"]),
            xytext=(7, -3), textcoords="offset points", color=tinta, fontweight="bold")
ax.text(pd.Timestamp("2021-06-15"), 2.3, "Meta de 3% y rango de 2 a 4%", color=gris, fontsize=8.5)
ax.set_ylim(0, 13)
ax.set_xlim(ipc["fecha"].min(), pd.Timestamp("2027-04-01"))
tema_libro(
    ax,
    "La inflación volvió a alejarse de la meta en 2026",
    "IPC de un país inventado, variación en doce meses (%)",
    "Datos simulados. Último dato: noviembre de 2026.",
)

## ---- py-guardar2 ----
fig.savefig("img/cap10-meta-py.png", dpi=200, bbox_inches="tight")

## ---- py-errores ----
errores = pd.DataFrame({
    "anio": [2023, 2024, 2025],
    "proyectado": [4.2, 3.7, 3.2],  # informe de diciembre del año anterior
    "efectivo": [4.9, 5.0, 2.8],    # inflación efectiva a diciembre
})
errores["error"] = errores["efectivo"] - errores["proyectado"]
rmse = np.sqrt((errores["error"] ** 2).mean())
print(errores)
print(round(rmse, 2))

## ---- py-central ----
# Cierres de año del informe; los otros puntos son supuestos nuestros
anclas = pd.Series(
    [4.5, 4.7, 4.7, 3.5, 3.0, 3.0],
    index=pd.to_datetime(["2026-11-01", "2026-12-01", "2027-01-01",
                          "2027-12-01", "2028-08-01", "2028-12-01"]),
)
meses = pd.date_range("2026-11-01", "2028-12-01", freq="MS")
central = anclas.reindex(meses).interpolate()  # lineal, mes a mes

# Control: el informe publica promedios de 4,1 y 3,1
print(central.groupby(central.index.year).mean().loc[[2027, 2028]].round(2))

## ---- py-abanico ----
h = np.arange(len(meses))                        # meses desde el último dato
sigma = rmse * np.minimum(1, np.sqrt(h / 12))   # crece hasta los 12 meses

def banda(nivel):
    z = norm.ppf(0.5 + nivel / 2)
    return central - z * sigma, central + z * sigma

for nivel in (0.90, 0.66, 0.33):
    bajo, alto = banda(nivel)
    print(nivel, round(bajo["2027-12-01"], 2), round(alto["2027-12-01"], 2))

## ---- py-final ----
reciente = ipc[ipc["fecha"] >= "2024-01-01"]

fig, ax = plt.subplots(figsize=(7, 4.6))
for nivel, color in ((0.90, "#d3e5fa"), (0.66, "#a8cbf4"), (0.33, "#7bb0ed")):
    bajo, alto = banda(nivel)
    ax.fill_between(meses, bajo, alto, color=color, linewidth=0)
ax.axhline(3, color=gris, linestyle="--", linewidth=0.8)
ax.plot(reciente["fecha"], reciente["var_12m"], color=tinta, linewidth=2)
ax.plot(central.index, central, color="#12519b", linewidth=1.8)
for fecha in ("2026-12-01", "2027-12-01", "2028-12-01"):
    fecha = pd.Timestamp(fecha)
    ax.scatter(fecha, central[fecha], color="#12519b", s=24, zorder=3)
    ax.annotate(f"{central[fecha]:.1f}".replace(".", ","), (fecha, central[fecha]), xytext=(0, 8),
                textcoords="offset points", ha="center", color=tinta, fontweight="bold")
ax.text(pd.Timestamp("2024-01-10"), 2.65, "Meta: 3%", color=gris, fontsize=8.5)
ax.set_ylim(0, 7)
ax.set_xlim(pd.Timestamp("2023-12-15"), pd.Timestamp("2029-02-01"))
tema_libro(
    ax,
    "La inflación volvería a 3% recién en 2028",
    "IPC de un país inventado, variación en doce meses (%). Intervalos de 33, 66 y 90%",
    "Datos simulados. Puntos: proyecciones a diciembre del banco central.\nTrayectoria mensual e intervalos: cálculos de este libro.",
)

## ---- py-guardar3 ----
fig.savefig("img/cap10-final-py.png", dpi=200, bbox_inches="tight")
