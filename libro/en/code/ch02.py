## ---- py-datos ----
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from matplotlib.colors import LinearSegmentedColormap, to_hex, to_rgb

banks = pd.DataFrame({"bank": [f"Bank {i}" for i in range(1, 6)], "share": [20, 23, 17, 21, 19]})
print(banks)

## ---- py-primero ----
fig, ax = plt.subplots(figsize=(6, 3.6))
ax.pie(banks["share"])
ax.legend(banks["bank"], loc="center left", bbox_to_anchor=(1, 0.5))

## ---- py-guardar1 ----
fig.savefig("img/ch02-primero-py.png", dpi=200, bbox_inches="tight")

## ---- py-cortado ----
banks = banks.sort_values("share", ascending=False)  # largest to smallest

def bars(ax, title):
    ax.bar(banks["bank"], banks["share"], color="#257de0", width=0.7)
    ax.set_title(title, fontsize=11)
    ax.spines[["top", "right", "left"]].set_visible(False)
    ax.tick_params(length=0, labelsize=7.5)

fig, (left, right) = plt.subplots(1, 2, figsize=(7, 3.4))
bars(left, "The axis starts at 16")
left.set_ylim(16, 24)
bars(right, "The axis starts at 0")

## ---- py-guardar2 ----
fig.savefig("img/ch02-cortado-py.png", dpi=200, bbox_inches="tight")

## ---- py-colores ----
def to_linear(x):
    return np.where(x <= 0.04045, x / 12.92, ((x + 0.055) / 1.055) ** 2.4)

def to_screen(x):
    x = np.clip(x, 0, 1)
    return np.where(x <= 0.0031308, 12.92 * x, 1.055 * x ** (1 / 2.4) - 0.055)

def apply_to(colours, matrix_3x3):  # last dimension: red, green, blue
    return to_screen(to_linear(np.asarray(colours)) @ matrix_3x3.T)

to_grey = np.tile([0.2126, 0.7152, 0.0722], (3, 1))
deutan = np.array([[0.367322, 0.860646, -0.227968],
                   [0.280085, 0.672501, 0.047413],
                   [-0.011820, 0.042940, 0.968881]])

red_green = [to_rgb("#d62728"), to_rgb("#2ca02c")]
print([to_hex(c) for c in apply_to(red_green, deutan)])  # red and green, seen with deuteranopia

## ---- py-mapa ----
x, y = np.meshgrid(np.arange(1, 25), np.arange(1, 13))
z = np.exp(-((x - 12.5) ** 2 / 90 + (y - 6.5) ** 2 / 25))

def paint(palette):
    return LinearSegmentedColormap.from_list("", palette)(z)[..., :3]

rainbow_map = paint(["#00007f", "#0000ff", "#00ffff", "#ffff00", "#ff0000", "#7f0000"])
single_hue = paint(["#eef5fd", "#7bb0ed", "#12519b"])

panels = [(rainbow_map, "Rainbow"), (single_hue, "Single hue"),
           (apply_to(rainbow_map, to_grey), "Rainbow, in grey"),
           (apply_to(single_hue, to_grey), "Single hue, in grey")]
fig, axs = plt.subplots(2, 2, figsize=(7, 4.3))
for ax, (image, title) in zip(axs.flat, panels):
    ax.imshow(image)
    ax.set_title(title, loc="left", fontsize=10)
    ax.axis("off")
fig.tight_layout()

## ---- py-guardar3 ----
fig.savefig("img/ch02-mapa-py.png", dpi=200, bbox_inches="tight")

## ---- py-daltonismo ----
months = np.arange(1, 13)
blue_orange = [to_rgb("#257de0"), to_rgb("#f47230")]

panels = [(red_green, "Red and green"), (blue_orange, "Blue and orange"),
           (apply_to(red_green, deutan), "Red and green, with deuteranopia"),
           (apply_to(blue_orange, deutan), "Blue and orange, with deuteranopia")]
fig, axs = plt.subplots(2, 2, figsize=(7, 4.3))
for ax, (colours, title) in zip(axs.flat, panels):
    ax.plot(months, 3 + 0.25 * months, color=colours[0], linewidth=3)
    ax.plot(months, 6 - 0.2 * months, color=colours[1], linewidth=3)
    ax.set_title(title, loc="left", fontsize=10)
    ax.set_xticks([])
    ax.set_yticks([])
    ax.spines[["top", "right"]].set_visible(False)
fig.tight_layout()

## ---- py-guardar4 ----
fig.savefig("img/ch02-daltonismo-py.png", dpi=200, bbox_inches="tight")

## ---- py-final ----
fig, ((angle, area), (color, length_plot)) = plt.subplots(2, 2, figsize=(7, 5.4))
banks = banks.sort_values("bank")  # in the order of their numbers, to give no hints
names, values = list("12345"), banks["share"].to_numpy()

angle.pie(values, labels=names, labeldistance=0.6, startangle=90,
           counterclock=False, colors=["#257de0"],
           wedgeprops={"edgecolor": "white", "linewidth": 2}, textprops={"color": "white"})
area.scatter(range(5), [0] * 5, s=38 * values, color="#257de0")  # s is the area, not the radius
area.set_xlim(-0.7, 4.7)

blues = LinearSegmentedColormap.from_list("", ["#a8cbf4", "#12519b"])
color.bar(range(5), 1, color=blues((values - 15) / 10), width=0.92)
color.set_ylim(-0.6, 1.6)

length_plot.bar(range(5), values, color="#257de0", width=0.7)
for i, name in enumerate(names):
    area.text(i, 0, name, color="white", ha="center", va="center")
    color.text(i, -0.12, name, ha="center", va="top")
    length_plot.text(i, -1, name, ha="center", va="top")
length_plot.set_ylim(-3, 26)

for ax, title in zip((color, length_plot, area, angle),
                      ("Colour", "Length", "Area", "Angle")):
    ax.set_title(title, fontsize=11)
    ax.axis("off")
fig.suptitle("The same five figures: bars show the order, the others make you hunt for it", x=0.05, y=1.02, ha="left", fontweight="bold")
fig.text(0.05, 0.955, "Market share of banks 1 to 5 (%), drawn in four ways", color="#666666", fontsize=9.5)
fig.text(0.05, 0.03, "Simulated data. From largest to smallest: Bank 2 23, Bank 4 21, Bank 1 20, Bank 5 19, Bank 3 17.", color="#666666", fontsize=8)

## ---- py-guardar5 ----
fig.savefig("img/ch02-final-py.png", dpi=200, bbox_inches="tight")
