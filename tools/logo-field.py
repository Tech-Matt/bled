#!/usr/bin/env python3
"""Bakes a word into the shape the start screen is made of.

usage: tools/logo-field.py FONT.ttf WORD HEIGHT [THIN] > bled/logo.blood

Bled can't carry a font file around, so the word gets turned into numbers here, once. Inside the letters
each number says how high the surface of a drop with that outline would stand there, squared, and outside
it's the distance to the nearest edge as a negative number. THIN
takes that much off the letters on every side, in points of the picture. Needs numpy, scipy and Pillow.
"""
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import distance_transform_edt as edt, zoom

W, H, FINE = 330, 150, 2
path, word, tall = sys.argv[1], sys.argv[2], float(sys.argv[3])
thin = float(sys.argv[4]) if len(sys.argv) > 4 else 0.0
font = ImageFont.truetype(path, 400)
box = font.getbbox(word)
im = Image.new("L", (box[2] - box[0], box[3] - box[1]))
ImageDraw.Draw(im).text((-box[0], -box[1]), word, font=font, fill=255)
s = min(tall * FINE / im.height, (W - 40) * FINE / im.width)
im = im.resize((int(im.width * s), int(im.height * s)), Image.LANCZOS)
page = np.zeros((H * FINE, W * FINE))
y, x = (page.shape[0] - im.height) // 2, (page.shape[1] - im.width) // 2
page[y:y + im.height, x:x + im.width] = np.array(im) / 255
inside = page > 0.5
if thin:
    inside = edt(inside) / FINE > thin
far = edt(inside) / FINE - edt(~inside) / FINE
# Blows a bubble into the outline: Poisson's equation, solved the slow and simple way.
up = np.maximum(far, 0)
for _ in range(900):
    up = np.where(inside, 0.25 * (np.roll(up, 1, 0) + np.roll(up, -1, 0) + np.roll(up, 1, 1) + np.roll(up, -1, 1)) + 0.01, 0)
field = zoom(np.where(inside, up, np.maximum(far, -20)), 0.5 / FINE, order=1)
rows, cols = field.shape
print("""/// The word on the start screen, baked from an open font by `tools/logo-field.py`. Don't edit it by hand.
namespace bled.logo

/// The size of the picture it's made for, and of the grid below, which has half as many points each way.
pub const W: f32 = %d.0
pub const H: f32 = %d.0
pub const COLS: u64 = %d
pub const ROWS: u64 = %d
/// In 256ths.
pub const FIELD: [i16; %d] = [""" % (W, H, cols, rows, rows * cols))
flat = [str(int(round(v * 256))) for v in field.ravel()]
for i in range(0, len(flat), 40):
    print("    " + ", ".join(flat[i:i + 40]) + ",")
print("]")
