## ---- py-datos ----
import pandas as pd

raw = pd.read_csv("data/policy_rate_raw.csv", sep=";", dtype=str)
print(raw.to_string(index=False))

## ---- py-limpiar ----
months = {m: i for i, m in enumerate(
    "Ene Feb Mar Abr May Jun Jul Ago Sep Oct Nov Dic".split(), start=1)}

pieces = raw["fecha"].str.split(" ", expand=True)
tpm = pd.DataFrame({
    "date": pd.to_datetime({"year": pieces[2].astype(int), "month": pieces[1].map(months),
                             "day": pieces[0].astype(int)}),
    "rate": raw["tpm"].str.replace(",", ".").astype(float)})

checks = {  # if something is off, it stops here
    "missing data": tpm.notna().all().all(),
    "dates out of order or repeated": tpm["date"].is_monotonic_increasing and tpm["date"].is_unique,
    "rate out of range": tpm["rate"].between(0, 15, inclusive="neither").all(),
    "rate is not a multiple of 0.25": (4 * tpm["rate"] % 1 == 0).all()}  # the rate moves in quarter points
for name, ok in checks.items():
    if not ok:
        raise ValueError("Check the data: " + name)
print(tpm.tail(3))

## ---- py-primero ----
import matplotlib.pyplot as plt
fig, ax = plt.subplots(figsize=(6, 3.2))
ax.plot(tpm["date"], tpm["rate"])

## ---- py-guardar1 ----
fig.savefig("img/ch04-primero-py.png", dpi=200, bbox_inches="tight")

## ---- py-clave ----
import json
import os
from urllib.parse import urlencode
from urllib.request import urlopen

def download(serie, start, end):
    key = os.environ.get("BDE_TOKEN", "")
    if not key:
        raise SystemExit("BDE_TOKEN is missing. See .env.example")
    base = os.environ.get("BDE_URL", "https://si3.bcentral.cl/SieteRestWS/SieteRestWS.ashx")
    query = urlencode({"token": key, "function": "GetSeries", "timeseries": serie,
                          "firstdate": start, "lastdate": end})
    r = json.load(urlopen(base + "?" + query))
    if r["Codigo"] != 0:
        raise SystemExit(r["Descripcion"])
    obs = pd.DataFrame(r["Series"]["Obs"]).query("statusCode == 'OK'")  # days without data come as ND
    return pd.DataFrame({
        "date": pd.to_datetime(obs["indexDateString"], format="%d-%m-%Y"),
        "rate": obs["value"].astype(float)}).reset_index(drop=True)

## ---- py-final ----
today = pd.Timestamp("2026-12-29")
path = pd.concat([tpm, pd.DataFrame({"date": [today], "rate": tpm["rate"].iloc[-1:].to_list()})])

fig, ax = plt.subplots(figsize=(7, 3.9))
ax.step(path["date"], path["rate"], where="post", color="#257de0", linewidth=2.4)
ax.scatter(tpm["date"].iloc[-1:], tpm["rate"].iloc[-1:], color="#f47230", s=45, zorder=3)
ax.text(pd.Timestamp("2023-09-20"), 10.2, "10.25%, after the first cut")
ax.text(pd.Timestamp("2026-06-15"), 3.5, "4.5% for a full year", ha="center")
ax.text(today, 5.2, "4.75%", ha="right")
ax.set_ylim(0, 11)
ax.set_yticks(range(0, 11, 2))
ax.set_xticks([pd.Timestamp(a, 1, 1) for a in range(2024, 2028)], range(2024, 2028))
ax.grid(axis="y", color="#e6e6e6")
ax.spines[["top", "right", "left"]].set_visible(False)
ax.tick_params(length=0)
ax.set_title("After a year on hold, the rate went up again\n", loc="left", fontweight="bold", fontsize=12)
ax.text(0, 1.03, "Chile's monetary policy rate, %, July 2023 to December 2026", transform=ax.transAxes, color="#666666", fontsize=9.5)
ax.text(0, -0.13, "Each step starts on the day the new rate takes effect. Source: Central Bank of Chile.", transform=ax.transAxes, color="#666666", fontsize=8, va="top")

## ---- py-guardar2 ----
fig.savefig("img/ch04-final-py.png", dpi=200, bbox_inches="tight")
