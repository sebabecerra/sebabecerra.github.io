## ---- py-datos ----
import pandas as pd

cruda = pd.read_csv("datos/tpm_banco_central.csv", sep=";", dtype=str)
print(cruda.to_string(index=False))

## ---- py-limpiar ----
meses = {m: i for i, m in enumerate(
    "Ene Feb Mar Abr May Jun Jul Ago Sep Oct Nov Dic".split(), start=1)}

trozos = cruda["fecha"].str.split(" ", expand=True)
tpm = pd.DataFrame({
    "fecha": pd.to_datetime({"year": trozos[2].astype(int), "month": trozos[1].map(meses),
                             "day": trozos[0].astype(int)}),
    "tasa": cruda["tpm"].str.replace(",", ".").astype(float)})

pruebas = {  # si algo no cuadra, se detiene aquí
    "faltan datos": tpm.notna().all().all(),
    "fechas desordenadas o repetidas": tpm["fecha"].is_monotonic_increasing and tpm["fecha"].is_unique,
    "tasa fuera de rango": tpm["tasa"].between(0, 15, inclusive="neither").all(),
    "tasa que no es múltiplo de 0,25": (4 * tpm["tasa"] % 1 == 0).all()}  # la tasa se mueve de a cuartos de punto
for nombre, bien in pruebas.items():
    if not bien:
        raise ValueError("Revisa los datos: " + nombre)
print(tpm.tail(3))

## ---- py-primero ----
import matplotlib.pyplot as plt
fig, ax = plt.subplots(figsize=(6, 3.2))
ax.plot(tpm["fecha"], tpm["tasa"])

## ---- py-guardar1 ----
fig.savefig("img/cap04-primero-py.png", dpi=200, bbox_inches="tight")

## ---- py-clave ----
import json
import os
from urllib.parse import urlencode
from urllib.request import urlopen

def bajar(serie, desde, hasta):
    clave = os.environ.get("BDE_TOKEN", "")
    if not clave:
        raise SystemExit("Falta BDE_TOKEN. Mira .env.ejemplo")
    base = os.environ.get("BDE_URL", "https://si3.bcentral.cl/SieteRestWS/SieteRestWS.ashx")
    consulta = urlencode({"token": clave, "function": "GetSeries", "timeseries": serie,
                          "firstdate": desde, "lastdate": hasta})
    r = json.load(urlopen(base + "?" + consulta))
    if r["Codigo"] != 0:
        raise SystemExit(r["Descripcion"])
    obs = pd.DataFrame(r["Series"]["Obs"]).query("statusCode == 'OK'")  # los días sin dato vienen como ND
    return pd.DataFrame({
        "fecha": pd.to_datetime(obs["indexDateString"], format="%d-%m-%Y"),
        "tasa": obs["value"].astype(float)}).reset_index(drop=True)

## ---- py-final ----
hoy = pd.Timestamp("2026-12-29")
linea = pd.concat([tpm, pd.DataFrame({"fecha": [hoy], "tasa": tpm["tasa"].iloc[-1:].to_list()})])

fig, ax = plt.subplots(figsize=(7, 3.9))
ax.step(linea["fecha"], linea["tasa"], where="post", color="#257de0", linewidth=2.4)
ax.scatter(tpm["fecha"].iloc[-1:], tpm["tasa"].iloc[-1:], color="#f47230", s=45, zorder=3)
ax.text(pd.Timestamp("2023-09-20"), 10.2, "10,25%, tras la primera baja")
ax.text(pd.Timestamp("2026-06-15"), 3.5, "4,5% todo un año", ha="center")
ax.text(hoy, 5.2, "4,75%", ha="right")
ax.set_ylim(0, 11)
ax.set_yticks(range(0, 11, 2))
ax.set_xticks([pd.Timestamp(a, 1, 1) for a in range(2024, 2028)], range(2024, 2028))
ax.grid(axis="y", color="#e6e6e6")
ax.spines[["top", "right", "left"]].set_visible(False)
ax.tick_params(length=0)
ax.set_title("Tras un año sin cambios, la tasa volvió a subir\n", loc="left", fontweight="bold", fontsize=12)
ax.text(0, 1.03, "Tasa de política monetaria de Chile, %, julio de 2023 a diciembre de 2026", transform=ax.transAxes, color="#666666", fontsize=9.5)
ax.text(0, -0.13, "Cada escalón empieza el día en que rige la nueva tasa. Fuente: Banco Central de Chile.", transform=ax.transAxes, color="#666666", fontsize=8, va="top")

## ---- py-guardar2 ----
fig.savefig("img/cap04-final-py.png", dpi=200, bbox_inches="tight")
