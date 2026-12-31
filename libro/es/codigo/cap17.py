## ---- py-datos ----
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from matplotlib.patches import Rectangle

bolsa = pd.read_csv("datos/bolsa.csv")
print(bolsa.iloc[[0, 1, 239]].T.to_string(header=False))

## ---- py-retornos ----
fechas = ["ayer", "cierre_anio", "hace_1", "hace_5", "hace_10"]
plazos = ["1 día", "Este año", "1 año", "5 años", "10 años"]
for plazo, fecha in zip(plazos, fechas):
    bolsa[plazo] = 100 * (bolsa["hoy"] / bolsa[fecha] - 1)
bolsa["peso"] = 100 * bolsa["valor"] / bolsa["valor"].sum()
print(bolsa.loc[[0, 1, 239], ["codigo", "peso"] + plazos].round(2).to_string(index=False))
print(bolsa[plazos].isna().sum().tolist())

## ---- py-cuenta ----
dia = bolsa["1 día"]
antes = bolsa["valor"] / (1 + dia / 100)
indice = 100 * (bolsa["valor"].sum() / antes.sum() - 1)
aporte = 100 * (bolsa["valor"] - antes) / antes.sum()
diez = bolsa["peso"].nlargest(10).index
print(len(bolsa), (dia > 0).sum(), dia.mean().round(2), indice.round(2))
print(bolsa["peso"][diez].sum().round(1), aporte[diez].sum().round(2), aporte.drop(diez).sum().round(2))

## ---- py-cuadrar ----
def cuadrar(area, x, y, ancho, alto):
    # primero, de peso a píxeles cuadrados
    area = np.asarray(area) / np.sum(area) * ancho * alto
    cajas, i = [], 0
    while i < len(area):
        lado = min(ancho, alto)
        def peor(fila):  # la caja más estirada de la fila; 1 es un cuadrado
            s = fila.sum()
            return max(lado**2 * fila[0] / s**2, s**2 / (lado**2 * fila[-1]))
        j = i + 1
        while j < len(area) and peor(area[i:j + 1]) <= peor(area[i:j]):
            j += 1  # cabe otra si la fila no empeora
        grosor = area[i:j].sum() / lado
        pos = 0
        for a in area[i:j]:
            largo = a / grosor
            cajas.append((x, y + pos, grosor, largo) if ancho >= alto else (x + pos, y, largo, grosor))
            pos += largo
        if ancho >= alto:  # se sigue en el espacio que queda
            x, ancho = x + grosor, ancho - grosor
        else:
            y, alto = y + grosor, alto - grosor
        i = j
    return np.array(cajas)

print(cuadrar([6, 6, 4, 3, 2, 2, 1], 0, 0, 6, 4).round(2))

## ---- py-tiras ----
tec = bolsa[bolsa["sector"] == "Tecnología"].sort_values("peso", ascending=False)
corte = np.append(0, tec["peso"].cumsum() / tec["peso"].sum() * 600)
tiras = np.column_stack([corte[:-1], 0 * corte[1:], np.diff(corte), 0 * corte[1:] + 400])
fig, ejes = plt.subplots(1, 2, figsize=(7, 2.9))
for ax, cajas, t in zip(ejes, (tiras, cuadrar(tec["peso"], 0, 0, 600, 400)), ("En tiras", "Casi cuadradas")):
    for x, y, w, h in cajas:
        ax.add_patch(Rectangle((x, y), w, h, facecolor="#78b9ff", edgecolor="white", linewidth=0.8))
    ax.set(xlim=(0, 600), ylim=(400, 0), aspect="equal")
    ax.set_title(t, loc="left", fontsize=9.5)
    ax.axis("off")
fig.tight_layout()
fig.suptitle("La misma área se compara mejor si es casi un cuadrado", x=0.02, y=1.05, ha="left", fontweight="bold", fontsize=11.5)
fig.text(0.02, -0.03, "Las 32 empresas del sector tecnología. Cada caja tiene la misma área en los dos dibujos. Datos simulados.", color="#666666", fontsize=8)

## ---- py-guardar0 ----
fig.savefig("img/cap17-tiras-py.png", dpi=200, bbox_inches="tight", facecolor="white")

## ---- py-anidar ----
ANCHO, ALTO = 1416, 876

def anidar(d, niveles, caja, franja):
    # reparte el primer nivel y, dentro de cada caja, el siguiente
    x, y, w, h = caja
    grupo = d.groupby(niveles[0], sort=False)["peso"].sum().sort_values(ascending=False, kind="stable")
    filas = []
    for nombre, p, (gx, gy, gw, gh) in zip(grupo.index, grupo, cuadrar(grupo, x, y, w, h)):
        filas.append((niveles[0], nombre, p, gx, gy, gw, gh))
        if len(niveles) > 1:
            f = min(franja[0], gh / 3)  # franja para el nombre
            filas += anidar(d[d[niveles[0]] == nombre], niveles[1:], (gx, gy + f, gw, gh - f), franja[1:])
    return filas

mapa = pd.DataFrame(anidar(bolsa, ["sector", "industria", "codigo"], (0, 0, ANCHO, ALTO), (22, 14)),
                    columns=["nivel", "nombre", "peso", "x", "y", "ancho", "alto"])
print(mapa["nivel"].value_counts().to_dict())
print(mapa.head(4).round(1).to_string(index=False))

## ---- py-color ----
tope = dict(zip(plazos, [3, 40, 60, 150, 300]))

def pintar(r, tope):
    if np.isnan(r):
        return "#565d68"  # sin dato
    fuerza = 0.30 + 0.70 * min(abs(r) / tope, 1)
    puro = np.array([0, 255, 102] if r > 0 else [255, 38, 38])
    return "#%02x%02x%02x" % tuple(np.floor((fuerza * puro + (1 - fuerza) * 11) + 0.5).astype(int))

print([pintar(r, 3) for r in (-3, -0.5, 0.5, 3, np.nan)])

## ---- py-letra ----
def letra(texto, w, h):
    # alto de la letra: lo que permita el lado más apretado de la caja
    t = min((w - 8) / (0.74 * len(texto)), 0.40 * h, 40)
    return t if t >= 12 else 0

print([round(letra(*a), 1) for a in (("TEC1", 300, 250), ("MAT12", 30, 20), ("ENE4", 60, 40))])

## ---- py-dibujar ----
sectores = dict(zip(mapa.loc[mapa["nivel"] == "sector", "nombre"],
    ["#78b9ff", "#b793ff", "#22c55e", "#8395ff", "#ff9cbc", "#e7e3ff", "#ff985f", "#f4c84d", "#d8df53", "#b7ece0", "#ff6767"]))
datos = bolsa.set_index("codigo")

def tinta(c):
    rgb = np.array([int(c[i:i + 2], 16) for i in (1, 3, 5)]) @ [0.299, 0.587, 0.114]
    return "#0b0b0b" if rgb > 105 else "#f2f2f2"

def dibujar(ax, plazo, mapa=mapa, k=1.0):  # k achica letras y bordes en los mapas pequeños
    for m in mapa.itertuples():
        if m.nivel == "codigo":
            e = datos.loc[m.nombre]
            c = sectores[e["sector"]] if plazo == "peso" else pintar(e[plazo], tope[plazo])
            v = f"{e['peso']:.1f}%" if plazo == "peso" else ("" if np.isnan(e[plazo]) else f"{e[plazo]:+.1f}%")
            ax.add_patch(Rectangle((m.x, m.y), m.ancho, m.alto, facecolor=c, edgecolor="#0b0b0b", linewidth=0.7 * k))
            t = letra(m.nombre, m.ancho, m.alto)
            if t:
                ax.text(m.x + 5, m.y + 4, m.nombre, fontsize=0.35 * k * t, fontweight="bold", color=tinta(c), va="top")
            if t and m.alto > 2.3 * t + 8 and 0.42 * len(v) * t < m.ancho - 8:
                ax.text(m.x + 5, m.y + 6 + 1.25 * t, v.replace(".", ","), fontsize=0.35 * k * max(0.62 * t, 11), color=tinta(c), va="top")
        elif k == 1 and m.ancho > 40:
            es_sector = m.nivel == "sector"
            texto = f"{m.nombre} {m.peso:.0f}%" if es_sector else m.nombre
            t = 14.5 if es_sector else 10
            cabe = int(m.ancho / (0.56 * t))
            if len(texto) <= cabe:
                ax.text(m.x + 4, m.y + (11 if es_sector else 7), texto, fontsize=0.35 * t, va="center",
                        color="#ffffff" if es_sector else "#aab2bc", fontweight="bold" if es_sector else "normal")
    ax.set(xlim=(0, ANCHO), ylim=(ALTO, 0))
    ax.set_aspect("equal")
    ax.axis("off")

## ---- py-pasos ----
fig, ejes = plt.subplots(2, 2, figsize=(7, 4.9), facecolor="#0b0b0b")
for ax, nivel, t in zip(ejes.flat, ("sector", "industria", "codigo"), ("1. Once sectores", "2. Adentro, 43 industrias", "3. Adentro, 240 empresas")):
    m = mapa[mapa["nivel"] == nivel]
    for x, y, w, h in m[["x", "y", "ancho", "alto"]].to_numpy():
        ax.add_patch(Rectangle((x, y), w, h, facecolor="#3a4150", edgecolor="#0b0b0b", linewidth=0.7))
    ax.set(xlim=(0, ANCHO), ylim=(ALTO, 0), aspect="equal")
    ax.axis("off")
    ax.set_title(t, loc="left", color="#f2f2f2", fontsize=9)
dibujar(ejes[1, 1], "1 día", mapa[mapa["nivel"] == "codigo"], 0.45)
ejes[1, 1].set_title("4. El retorno, en el color", loc="left", color="#f2f2f2", fontsize=9)
fig.subplots_adjust(left=0.015, right=0.985, top=0.95, bottom=0.01, wspace=0.03, hspace=0.1)

## ---- py-guardar1 ----
fig.savefig("img/cap17-pasos-py.png", dpi=200, facecolor=fig.get_facecolor())

## ---- py-peso ----
def lamina(plazo, titulo, bajada, nota):
    fig = plt.figure(figsize=(7, 5.05), facecolor="#0b0b0b")
    dibujar(fig.add_axes([0.0085, 0.045, 0.983, 0.858]), plazo)
    fig.text(0.0085, 0.957, titulo, color="#ffb000", fontsize=12.5, fontweight="bold")
    fig.text(0.0085, 0.92, bajada, color="#b8b8b8", fontsize=8.4)
    fig.text(0.0085, 0.016, nota, color="#b8b8b8", fontsize=7.4)
    return fig

fig = lamina("peso", "Diez empresas son un tercio de esta bolsa", "240 empresas de una bolsa inventada. Área: peso en el índice. Color: sector", "Datos simulados. El porcentaje de cada caja y de cada sector es sobre el índice completo.")

## ---- py-guardar2 ----
fig.savefig("img/cap17-peso-py.png", dpi=200, facecolor=fig.get_facecolor())

## ---- py-final ----
fig = lamina("1 día", "Subió la mayoría de las empresas y el índice bajó", "Retorno de un día de 240 empresas inventadas. Área: peso en el índice. Verde sube, rojo baja, oscuro casi no cambia", "Datos simulados. El color llega a su máximo en 3%.")

## ---- py-guardar3 ----
fig.savefig("img/cap17-final-py.png", dpi=200, facecolor=fig.get_facecolor())

## ---- py-horizontes ----
fig, ejes = plt.subplots(2, 2, figsize=(7, 5.1), facecolor="#0b0b0b")
for ax, plazo in zip(ejes.flat, plazos[1:]):
    dibujar(ax, plazo, mapa[mapa["nivel"] == "codigo"], 0.45)
    r = bolsa[plazo].dropna()
    ax.set_title(f"{plazo}: suben {100 * (r > 0).mean():.0f}%", loc="left", color="#f2f2f2", fontsize=9)
    print(plazo, len(r), round(100 * (r > 0).mean()), r.median().round(1))
fig.subplots_adjust(left=0.015, right=0.985, top=0.865, bottom=0.05, wspace=0.03, hspace=0.11)
fig.text(0.015, 0.95, "A diez años casi todo es verde, y no es una buena noticia", color="#ffb000", fontsize=12, fontweight="bold")
fig.text(0.015, 0.915, "El mismo mapa con cuatro plazos. En gris, empresas que aún no existían", color="#b8b8b8", fontsize=8.4)
fig.text(0.015, 0.015, "Datos simulados. El color llega a su máximo en 40, 60, 150 y 300%, según el plazo.", color="#b8b8b8", fontsize=7.4)

## ---- py-guardar4 ----
fig.savefig("img/cap17-horizontes-py.png", dpi=200, facecolor=fig.get_facecolor())

## ---- py-guardar5 ----
import json
lista = [[e["codigo"], e["empresa"], e["sector"], e["industria"], round(e["peso"], 3)]
         + [None if np.isnan(e[p]) else round(e[p], 3) for p in plazos] for _, e in bolsa.iterrows()]
with open("img/cap17-mapa.js", "w", encoding="utf8") as o:
    o.write("window.BOLSA=" + json.dumps(dict(e=lista, c=sectores), ensure_ascii=False, separators=(",", ":")) + ";\n")
