## ---- py-datos ----
from datetime import date
from pathlib import Path
from urllib.request import urlretrieve
import pandas as pd

def download(url, folder, today=None):
    target = Path(folder) / f"fsi_{today or date.today()}.csv"
    if not target.exists():
        urlretrieve(url, target)
    return target

url = "https://www.financialresearch.gov/financial-stress-index/data/fsi.csv"
file = download(url, "data", date(2026, 12, 29))  # without a date, it uses today's
fsi = pd.read_csv(file, parse_dates=["Date"])
print(fsi.iloc[-3:, :7].to_string())

## ---- py-primero ----
import matplotlib.pyplot as plt
fig, ax = plt.subplots(figsize=(6, 3.4))
ax.plot(fsi["Date"], fsi["OFR FSI"])

## ---- py-guardar1 ----
fig.savefig("img/ch05-primero-py.png", dpi=200, bbox_inches="tight")

## ---- py-revisar ----
def check_data(d, downloaded):
    parts = d[["Credit", "Equity valuation", "Safe assets", "Funding", "Volatility"]].sum(axis=1)
    tests = {
        "no missing data": d.notna().all().all(),
        "dates in order, none repeated": d["Date"].is_monotonic_increasing and d["Date"].is_unique,
        "latest figure is under ten days old": (downloaded - d["Date"].max()).days <= 10,
        "the parts add up to the total": (parts - d["OFR FSI"]).abs().max() < 0.01}
    for name, ok in tests.items():
        if not ok:
            raise ValueError("Failed: " + name)
        print("ok  ", name)

check_data(fsi, pd.Timestamp("2026-12-29"))

## ---- py-comparar ----
def tidy_up(ax, title, sub, note, y0=-0.13):
    ax.spines[["top", "right", "left"]].set_visible(False)
    ax.tick_params(length=0)
    ax.grid(axis="y", color="#e6e6e6")
    ax.set_axisbelow(True)
    ax.set_title(title + "\n", loc="left", fontweight="bold", fontsize=12)
    ax.text(0, 1.03, sub, transform=ax.transAxes, color="#666666", fontsize=9.5)
    ax.text(0, y0, note, transform=ax.transAxes, color="#666666", fontsize=8, va="top")

sales = pd.read_csv("data/sales_two_vintages.csv", parse_dates=["date"], index_col="date")
rev = (100 * sales.pct_change()).tail(14).rename(columns={"v2023": "before", "v2026": "now"})
print(rev.tail(3).round(1))

fig, ax = plt.subplots(figsize=(7, 3.7))
ax.axhline(0, color="#666666", linewidth=1)
ax.vlines(rev.index, rev.min(axis=1), rev.max(axis=1), color="#d5d9de", linewidth=5, zorder=2)
ax.scatter(rev.index, rev["before"], color="#a3a9b0", s=45, zorder=3)
ax.scatter(rev.index, rev["now"], color="#f47230", s=45, zorder=3)
ax.text(pd.Timestamp("2023-08-20"), 0.55, "2023 version: 0.7%", ha="right", color="#555b62", fontsize=9)
ax.text(pd.Timestamp("2023-09-01"), 3.0, "2026 version: 2.7%", ha="center", fontsize=9)
ax.set_ylim(-5, 3.5)
ax.set_xticks(rev.index[[0, 4, 8, 13]], ["Sept 2022", "Jan 2023", "May 2023", "Oct 2023"])
tidy_up(ax, "The past changes too", "Supermarket sales in Chile, seasonally adjusted monthly change, %", "Source: INE, Supermarket Sales Index, series with base years 2014 and 2018.")

## ---- py-guardar2 ----
fig.savefig("img/ch05-comparar-py.png", dpi=200, bbox_inches="tight")

## ---- py-paginas ----
import json
from urllib.request import urlopen

def world_bank(indicator, country, base="https://api.worldbank.org/v2"):
    page, rows = 1, []
    while True:
        info, data = json.load(urlopen(
            f"{base}/country/{country}/indicator/{indicator}?format=json&per_page=100&page={page}"))
        rows += [(int(d["date"]), d["value"]) for d in data]
        if page >= info["pages"]:  # the first part of the reply says how many there are
            return pd.DataFrame(rows, columns=["year", "value"])
        page += 1

## ---- py-final ----
def update_chart(d, downloaded):
    day, v = d["Date"].iloc[-1], d["OFR FSI"].iloc[-1]
    title = "Markets are calmer than their average" if v < 0 else "Financial stress is above its average"
    fig, ax = plt.subplots(figsize=(7, 3.9))
    ax.axhline(0, color="#666666", linewidth=1)
    ax.plot(d["Date"], d["OFR FSI"], color="#257de0", linewidth=1)
    ax.scatter(day, v, color="#f47230", s=30, zorder=3)
    ax.text(day, v - 3.2, f"{v:.1f}", ha="center", fontweight="bold")
    ax.text(pd.Timestamp("2009-02-01"), 28.6, "10 October 2008: 29.3", fontsize=9.5)
    ax.text(pd.Timestamp("2020-07-01"), 9.6, "19 March 2020: 10.3", fontsize=9.5)
    ax.set_ylim(-8, 31)
    ax.set_yticks(range(0, 31, 10))
    tidy_up(ax, title, "OFR Financial Stress Index, daily. Zero is the normal level",
            f"Source: Office of Financial Research, US. Data to {day:%Y-%m-%d}, downloaded on {downloaded:%Y-%m-%d}.")
    return fig

fig = update_chart(fsi, pd.Timestamp("2026-12-29"))

## ---- py-guardar3 ----
fig.savefig("img/ch05-final-py.png", dpi=200, bbox_inches="tight")
