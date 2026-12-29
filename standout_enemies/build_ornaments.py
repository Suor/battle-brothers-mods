#!/usr/bin/env python3
"""Builds quirk ornaments: brushes/standout_enemies.brush and its gfx atlas.

As vanilla does for its origins' champions, an ornament is the champion's plate with an emblem in
place of the skull. Codex or agy draws each emblem big, in bone, on #00d000:
gfx/_gen/ornaments/wip/emblem_<name>_out.png (ignored by git). It is shrunk, sharpened and given
the skull's colours: sprite se_<emblem>, se_<emblem>_greenskins on the orcs' plate.
Run from anywhere: ./build_ornaments.py
"""
import re, subprocess
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parent
GEN = ROOT / "gfx/_gen/ornaments/wip"
OUT = ROOT / "ornaments"
BASE = ROOT.parent.parent / "base/unpacked_brushes"
BRUSHER = ROOT.parent.parent / "3rdparty/bbrusher.exe"

# the champion plate and its skull's box (x0, x1, y0, y1, inclusive) in it
PLATES = {"bust_miniboss": (43, 61, 18, 41), "bust_miniboss_greenskins": (47, 69, 20, 47)}
EMBLEM = (30, 26)  # the box an emblem fits in, as big as the lone wolf's head
HANGING = {"fangs": (28, 24)}  # those hanging from the plate's rim, their boxes
LOWER = 7  # rows they go lower: farther down the tile in front covers them
SHARPEN = {"snarl": 250}  # unsharp mask percent where 120 isn't enough
DARK = (28, 22, 16)  # outline and shadow, dyed to the skull's darkest


def sprite(sid):
    for md in BASE.glob("*/metadata.xml"):
        m = re.search(rf'<sprite id="{sid}"[^>]*>', md.read_text())
        if m:
            a = dict(re.findall(r'(\w+)="([^"]*)"', m.group(0)))
            img = Image.open(md.parent / a["img"].replace("\\", "/")).convert("RGBA")
            return np.asarray(img).astype(float), a


def luma(rgb):
    return rgb[..., :3] @ [0.3, 0.59, 0.11]


def skull_colours():
    """The skull's lightness to its colour."""
    img, _ = sprite("bust_miniboss")
    x0, x1, y0, y1 = PLATES["bust_miniboss"]
    part = img[y0: y1 - 5, x0: x1 + 1]
    part = part[part[..., 3] > 250]
    lum, rgb = luma(part), part[:, :3]
    bins = np.arange(0, 256, 8)
    idx = np.digitize(lum, bins) - 1
    known = [i for i in range(len(bins)) if (idx == i).any()]
    means = np.array([rgb[idx == i].mean(axis=0) for i in known])
    centers = bins[known] + 4
    return np.stack([np.interp(np.arange(256), centers, means[:, c]) for c in range(3)], axis=1)


def dye(rgba, lut):
    out = rgba.copy()
    out[..., :3] = lut[np.clip(luma(rgba), 0, 255).astype(int)]
    return out


def unskulled(plate):
    """The plate with the skull taken off and the band under it carried across."""
    img, a = sprite(plate)
    x0, x1, _, _ = PLATES[plate]
    left, right = img[:, x0 - 1].copy(), img[:, x1 + 1].copy()
    for x in range(x0, x1 + 1):
        t = (x - x0 + 1) / (x1 - x0 + 2)
        img[:, x] = left * (1 - t) + right * t
    return img, a


def emblem(name):
    """The drawn emblem keyed off the green, shrunk into the EMBLEM box and sharpened."""
    rgb = np.asarray(Image.open(GEN / f"emblem_{name}_out.png").convert("RGB")).astype(float)
    green = rgb[..., 1] - np.maximum(rgb[..., 0], rgb[..., 2])
    rgb[..., 1] = np.where(green > 0, np.maximum(rgb[..., 0], rgb[..., 2]), rgb[..., 1])
    alpha = np.clip(1 - (green - 40) / 60, 0, 1) * 255
    img = Image.fromarray(np.dstack([rgb, alpha]).astype("uint8"))
    img = img.crop(img.getbbox())
    box = HANGING.get(name, EMBLEM)
    k = min(box[0] / img.width, box[1] / img.height)
    size = (round(img.width * k), round(img.height * k))
    img = img.convert("RGBa").resize(size, Image.LANCZOS).convert("RGBA")
    sharp = SHARPEN.get(name, 120)
    img = img.filter(ImageFilter.UnsharpMask(radius=1, percent=sharp, threshold=0))
    em = np.pad(np.asarray(img).astype(float), ((1, 2), (1, 2), (0, 0)))
    # the skull's light-to-dark range, a dark outline and a shadow down-right: what gives it volume
    lum, solid = luma(em), em[..., 3] > 128
    skull, _ = sprite("bust_miniboss")
    x0, x1, y0, y1 = PLATES["bust_miniboss"]
    part = skull[y0: y1 - 5, x0: x1 + 1]
    lo, hi = np.percentile(lum[solid], [5, 95])
    slo, shi = np.percentile(luma(part)[part[..., 3] > 128], [5, 95])
    want = np.clip(slo + (lum - lo) * (shi - slo) / (hi - lo), 0, 255)
    em[..., :3] *= (want / np.maximum(lum, 1))[..., None]
    edge = np.asarray(Image.fromarray(em[..., 3].astype("uint8")).filter(ImageFilter.MaxFilter(3)))
    shadow = np.roll(edge, (1, 1), axis=(0, 1)) * 0.6
    under = np.maximum(edge, shadow).astype(float)
    k = em[..., 3:] / 255
    out = np.zeros_like(em)
    out[..., :3] = em[..., :3] * k + DARK * (1 - k)
    out[..., 3] = em[..., 3] + under * (1 - k[..., 0])
    return dye(out, skull_colours())


def ornament(plate, name):
    img, a = unskulled(plate)
    em = emblem(name)
    x0, x1, _, y1 = PLATES[plate]
    bottom = y1 + 1 + (LOWER if name in HANGING else 0)
    top = bottom - em.shape[0]
    pad, pad_below = max(0, -top), max(0, bottom - img.shape[0])
    img = np.pad(img, ((pad, pad_below), (0, 0), (0, 0)))
    x, y = (x0 + x1 + 1 - em.shape[1]) // 2, top + pad
    under = img[y: y + em.shape[0], x: x + em.shape[1]]
    k = em[..., 3:] / 255
    under[..., :3] = em[..., :3] * k + under[..., :3] * (1 - k)
    under[..., 3] = em[..., 3] + under[..., 3] * (1 - k[..., 0])
    a["bottom"] = str(int(a["bottom"]) + pad)
    a["top"] = str(int(a["top"]) - pad_below)
    return Image.fromarray(img.clip(0, 255).astype("uint8")), a


def main():
    OUT.mkdir(exist_ok=True)
    for old in OUT.glob("*.png"):
        old.unlink()
    lines = []
    for drawn in sorted(GEN.glob("emblem_*_out.png")):
        name = drawn.name[len("emblem_"): -len("_out.png")]
        for plate in PLATES:
            sid = f"se_{name}" + plate[len("bust_miniboss"):]
            img, a = ornament(plate, name)
            img.save(OUT / f"{sid}.png")
            lines.append(f'  <sprite id="{sid}" offsetY="35" width="{a["width"]}"'
                         f' height="{a["height"]}" img="{sid}.png" left="{a["left"]}"'
                         f' right="{a["right"]}" top="{a["top"]}" bottom="{a["bottom"]}" />')
    (OUT / "metadata.xml").write_text(
        '<brush name="gfx/standout_enemies.png" version="17" b1="2" b5="0">\n'
        + "\n".join(lines) + "\n</brush>\n")
    (ROOT / "brushes").mkdir(exist_ok=True)
    subprocess.run(["wine", str(BRUSHER), "pack", "brushes/standout_enemies.brush", "ornaments"],
                   cwd=ROOT, check=True, stderr=subprocess.DEVNULL)


if __name__ == "__main__":
    main()
