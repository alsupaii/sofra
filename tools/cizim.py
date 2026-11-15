"""Sofra yemek çizimleri: tepeden bakış, çağdaş soyut. Fotoğraf değil, koddan çizim (PIL).

İki tarz:
  geo   : düz geometrik (Bauhaus). Krem zemin, düz renk alanları, kusursuz daire ve elips.
  kagit : kesik kâğıt (Matisse). Renkli zemin, hafif yamuk şekiller, katman gölgesi, kâğıt dokusu.
Her yemek bir tarif (KAP + ZEMİN + ÖĞELER) ile tanımlanır. Rastgelelik tarif adından tohumlanır: çizim hep aynı çıkar.
Kullanım: python cizim.py <çıktı klasörü> <tarz> [slug,slug,...]
"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

N = 720          # çıktı boyu
K = 3            # süper örnekleme (yumuşak kenar)
W = N * K
C = W // 2

CREAM = (243, 239, 230)
INK = (40, 46, 40)


def hexc(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def shade(c, f):
    return tuple(max(0, min(255, int(v * f))) for v in c)


class Pen:
    """Tarza göre şekil çizer. kagit tarzında kenarlar hafif yamuk ve her şeklin altında kâğıt gölgesi var."""

    def __init__(self, img, style, rnd):
        self.img, self.style, self.r = img, style, rnd
        self.d = ImageDraw.Draw(img)

    def _wobble(self, pts, amt):
        if self.style != "kagit":
            return pts
        return [(x + self.r.uniform(-amt, amt), y + self.r.uniform(-amt, amt)) for x, y in pts]

    def ellipse_pts(self, cx, cy, rx, ry, rot=0.0, n=40):
        pts = []
        for i in range(n):
            a = 2 * math.pi * i / n
            x, y = rx * math.cos(a), ry * math.sin(a)
            pts.append((cx + x * math.cos(rot) - y * math.sin(rot), cy + x * math.sin(rot) + y * math.cos(rot)))
        return pts

    def poly(self, pts, fill, shadow=True, outline=None, width=0):
        pts = self._wobble(pts, W * 0.0025)
        if self.style == "kagit" and shadow:
            off = W * 0.006
            self.d.polygon([(x + off, y + off) for x, y in pts], fill=(0, 0, 0, 55))
        self.d.polygon(pts, fill=fill, outline=outline, width=width)

    def ellipse(self, cx, cy, rx, ry, fill, rot=0.0, shadow=True):
        self.poly(self.ellipse_pts(cx, cy, rx, ry, rot), fill, shadow)

    def circle(self, cx, cy, r, fill, shadow=True):
        self.ellipse(cx, cy, r, r, fill, 0, shadow)

    def rrect(self, cx, cy, w, h, rot, fill, shadow=True):
        hw, hh = w / 2, h / 2
        pts = []
        for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
            pts.append((sx * hw, sy * hh))
        pts = [(cx + x * math.cos(rot) - y * math.sin(rot), cy + x * math.sin(rot) + y * math.cos(rot)) for x, y in pts]
        self.poly(pts, fill, shadow)

    def leaf(self, cx, cy, L, rot, fill, shadow=True):
        pts = []
        for i in range(24):
            t = i / 23
            x = (t - 0.5) * L
            y = math.sin(t * math.pi) * L * 0.22
            pts.append((x, y))
        for i in range(24):
            t = 1 - i / 23
            pts.append(((t - 0.5) * L, -math.sin(t * math.pi) * L * 0.22))
        pts = [(cx + x * math.cos(rot) - y * math.sin(rot), cy + x * math.sin(rot) + y * math.cos(rot)) for x, y in pts]
        self.poly(pts, fill, shadow)


# ---------- kaplar ----------
def vessel(p, kind, base):
    """Kabı çizer, yemeğin oturacağı iç dairenin yarıçapını döndürür."""
    if p.style == "geo":
        p.d.ellipse([C - W * .40 + W * .025, C - W * .40 + W * .03, C + W * .40 + W * .025, C + W * .40 + W * .03],
                    fill=shade(base, 0.90))
    if kind == "tava":
        p.rrect(C + W * .40, C + W * .30, W * .36, W * .07, math.radians(37), (52, 52, 56))
        p.circle(C, C, W * .40, (60, 60, 64))
        p.circle(C, C, W * .355, (38, 38, 42), shadow=False)
        return W * .34
    if kind == "guvec":
        p.circle(C, C, W * .40, (176, 92, 56))
        p.circle(C, C, W * .345, (140, 68, 40), shadow=False)
        return W * .33
    if kind == "tahta":
        p.circle(C, C, W * .42, (196, 150, 98))
        p.rrect(C, C - W * .45, W * .10, W * .12, 0, (180, 134, 84))
        return W * .37
    if kind == "kase":
        p.circle(C, C, W * .38, (250, 250, 247))
        p.circle(C, C, W * .30, (226, 224, 216), shadow=False)
        return W * .285
    # tabak
    p.circle(C, C, W * .42, (250, 250, 247))
    p.circle(C, C, W * .33, (240, 239, 233), shadow=False)
    return W * .33


BOAT = {"on": False}


def scatter(r, R, n, margin=0.85):
    out = []
    if BOAT["on"]:  # pide: noktalar yalnız kayığın içine düşer
        for _ in range(n):
            t = r.uniform(.12, .88)
            x = (t - .5) * R * 1.64
            y = r.uniform(-1, 1) * math.sin(t * math.pi) * R * .2
            c, s_ = math.cos(.785), math.sin(.785)
            out.append((C + x * c - y * s_, C + x * s_ + y * c, r.uniform(0, math.pi)))
        return out
    for _ in range(n):
        a = r.uniform(0, 2 * math.pi)
        d = R * margin * math.sqrt(r.uniform(0, 1))
        out.append((C + d * math.cos(a), C + d * math.sin(a), r.uniform(0, math.pi)))
    return out


# ---------- öğeler ----------
def item(p, kind, col, n, size, R):
    r = p.r
    s = W * size
    col = hexc(col) if col else (0, 0, 0)
    if kind == "fasulye":
        for x, y, a in scatter(r, R, n):
            p.ellipse(x, y, s, s * .62, col, a)
    elif kind == "nohut":
        for x, y, _ in scatter(r, R, n):
            p.circle(x, y, s, col)
    elif kind == "kup":
        for x, y, a in scatter(r, R, n, .75):
            p.rrect(x, y, s, s * .85, a, col)
    elif kind == "yaprak":
        for x, y, a in scatter(r, R, n, .8):
            p.leaf(x, y, s, a, col)
    elif kind == "nokta":
        for x, y, _ in scatter(r, R, n, .9):
            p.circle(x, y, s, col, shadow=False)
    elif kind == "yuvarlak":
        for x, y, _ in scatter(r, R, n, .8):
            p.circle(x, y, s, col)
            p.circle(x + s * .2, y - s * .2, s * .25, shade(col, 1.25), shadow=False)
    elif kind == "serit":
        for x, y, a in scatter(r, R, n, .75):
            p.rrect(x, y, s * 2.6, s * .55, a, col)
    elif kind == "yumurta":
        for x, y, _ in scatter(r, R, n, .55):
            pts = [(x + s * (1 + .18 * math.sin(3 * t + 1)) * math.cos(t), y + s * (1 + .18 * math.sin(3 * t + 1)) * math.sin(t))
                   for t in [2 * math.pi * i / 40 for i in range(40)]]
            p.poly(pts, (252, 251, 245))
            p.circle(x + s * .1, y, s * .42, col)
    elif kind == "lekeler":
        for x, y, a in scatter(r, R, n, .75):
            pts = [(x + s * (1 + .16 * math.sin(3 * t + a)) * math.cos(t), y + s * (1 + .16 * math.sin(3 * t + a)) * math.sin(t))
                   for t in [2 * math.pi * i / 40 for i in range(40)]]
            p.poly(pts, col)
    elif kind == "limon":
        for x, y, a in scatter(r, R, n, .7):
            p.circle(x, y, s, (246, 214, 74))
            p.circle(x, y, s * .82, (252, 240, 160), shadow=False)
            for k in range(6):
                t = a + k * math.pi / 3
                p.d.line([(x, y), (x + s * .8 * math.cos(t), y + s * .8 * math.sin(t))], fill=(246, 214, 74), width=K * 3)
    elif kind == "balik":
        for i in range(n):
            a = 2 * math.pi * i / n + r.uniform(-.08, .08)
            cx, cy = C + R * .48 * math.cos(a), C + R * .48 * math.sin(a)
            p.ellipse(cx, cy, s, s * .22, col, a)
            tx, ty = cx + s * 1.05 * math.cos(a), cy + s * 1.05 * math.sin(a)
            n1 = (tx + s * .25 * math.cos(a + 2.6), ty + s * .25 * math.sin(a + 2.6))
            n2 = (tx + s * .25 * math.cos(a - 2.6), ty + s * .25 * math.sin(a - 2.6))
            p.poly([(tx - s * .1 * math.cos(a), ty - s * .1 * math.sin(a)), n1, n2], shade(col, .8))
    elif kind == "halka":
        for x, y, _ in scatter(r, R, n, .75):
            p.d.ellipse([x - s, y - s, x + s, y + s], outline=col, width=int(s * .28))
    elif kind == "kare":
        cols = int(math.ceil(math.sqrt(n)))
        g = s * 2.15
        for i in range(n):
            x = C + (i % cols - (cols - 1) / 2) * g
            y = C + (i // cols - (cols - 1) / 2) * g
            p.rrect(x, y, s * 2, s * 2, r.uniform(-.06, .06), col)
            p.rrect(x - s * .1, y - s * .1, s * 1.6, s * 1.6, 0, shade(col, 1.12), shadow=False)
    elif kind == "karides":
        for x, y, a in scatter(r, R, n, .7):
            outer = [(x + s * math.cos(a + t), y + s * math.sin(a + t)) for t in [i * 4.2 / 30 for i in range(31)]]
            inner = [(x + s * .5 * math.cos(a + t), y + s * .5 * math.sin(a + t)) for t in [4.2 - i * 4.2 / 30 for i in range(31)]]
            p.poly(outer + inner, col)
            for k in range(1, 5):
                t = a + k * 4.2 / 5
                p.d.line([(x + s * .55 * math.cos(t), y + s * .55 * math.sin(t)), (x + s * .95 * math.cos(t), y + s * .95 * math.sin(t))],
                         fill=shade(col, .82), width=K * 3)
    elif kind == "tekbalik":
        for i in range(n):
            a = -0.5 + i * (math.pi / max(n, 1)) * .35
            cx, cy = C + (i - (n - 1) / 2) * s * .55, C + (i - (n - 1) / 2) * s * .25
            p.ellipse(cx, cy, s, s * .36, col, a)
            tx, ty = cx + s * 1.0 * math.cos(a), cy + s * 1.0 * math.sin(a)
            p.poly([(tx - s * .05 * math.cos(a), ty - s * .05 * math.sin(a)),
                    (tx + s * .4 * math.cos(a + .55), ty + s * .4 * math.sin(a + .55)),
                    (tx + s * .4 * math.cos(a - .55), ty + s * .4 * math.sin(a - .55))], shade(col, .8))
            ex, ey = cx - s * .72 * math.cos(a), cy - s * .72 * math.sin(a)
            p.circle(ex, ey, s * .05, (30, 30, 30), shadow=False)
            for k in range(-2, 3):
                bx, by = cx + k * s * .22 * math.cos(a), cy + k * s * .22 * math.sin(a)
                p.d.line([(bx - s * .2 * math.sin(a), by + s * .2 * math.cos(a)), (bx + s * .2 * math.sin(a), by - s * .2 * math.cos(a))],
                         fill=shade(col, .78), width=K * 4)
    elif kind == "fileto":
        for i in range(n):
            x, y = C + (i - (n - 1) / 2) * s * 1.3, C
            p.rrect(x, y, s * 1.1, s * 1.9, .25, col)
            for k in range(-3, 4):
                yy = y + k * s * .24
                p.d.line([(x - s * .45, yy - s * .1), (x + s * .45, yy + s * .1)], fill=shade(col, 1.18), width=K * 4)
    elif kind == "sis":
        for i in range(n):
            y = C + (i - (n - 1) / 2) * s * 1.6
            p.d.line([(C - R * .95, y + s * .3), (C + R * .95, y - s * .3)], fill=(150, 120, 80), width=K * 5)
            for k in range(6):
                x = C - R * .65 + k * R * .26
                p.rrect(x, y + s * .3 - (k / 5) * s * .6, s * .9, s * .8, r.uniform(-.3, .3),
                        col if k % 2 == 0 else shade(col, 1.15))
    elif kind == "pankek":
        for i in range(n):
            off = (n - 1 - i) * s * .08
            p.circle(C + off, C + off, s, shade(col, 1 - .04 * (n - 1 - i)))
    elif kind == "kurabiye":
        for x, y, _ in scatter(r, R, n, .65):
            p.circle(x, y, s, col)
            p.circle(x - s * .15, y - s * .15, s * .7, shade(col, 1.08), shadow=False)
    elif kind == "patlican":
        for i in range(n):
            a = .6 + i * .5
            x, y = C + (i - (n - 1) / 2) * s * 1.1, C
            p.ellipse(x, y, s * 1.25, s * .55, col, a)
            p.ellipse(x, y, s * .95, s * .33, (205, 72, 46), a, shadow=False)
            for k in range(-2, 3):
                p.circle(x + k * s * .3 * math.cos(a), y + k * s * .3 * math.sin(a), s * .08, (232, 140, 70), shadow=False)
    elif kind == "girdap":
        for k in range(n):
            rr = s * (1 - k / (n + 1))
            p.d.arc([C - rr, C - rr, C + rr, C + rr], start=20 + k * 40, end=290 + k * 40, fill=col, width=K * 7)
    elif kind == "tepe":
        for x, y, a in scatter(r, R, n, .35):
            pts = [(x + s * (1 + .12 * math.sin(5 * t + a)) * math.cos(t), y + s * (1 + .12 * math.sin(5 * t + a)) * math.sin(t))
                   for t in [2 * math.pi * i / 48 for i in range(48)]]
            p.poly(pts, col)
            p.ellipse(x - s * .2, y - s * .25, s * .55, s * .35, shade(col, 1.1), a, shadow=False)
    elif kind == "kup-dagit":
        for x, y, a in scatter(r, R, n, .8):
            p.rrect(x, y, s, s, a, shade(col, r.uniform(.9, 1.1)))
    else:
        raise ValueError(kind)


def base(p, kind, col, R):
    col = hexc(col) if col else (0, 0, 0)
    if kind == "duz":
        p.circle(C, C, R, col, shadow=False)
    elif kind == "tane":
        p.circle(C, C, R, col, shadow=False)
        for x, y, a in scatter(p.r, R, 900, .98):
            p.d.ellipse([x - K * 6, y - K * 2.4, x + K * 6, y + K * 2.4], fill=shade(col, p.r.uniform(.88, 1.12)))
    elif kind == "makarna":
        p.circle(C, C, R * .92, shade(col, .92), shadow=False)
        for _ in range(70):
            x, y, a = scatter(p.r, R * .9, 1)[0]
            L = W * .09
            pts = [(x + (t - .5) * L * math.cos(a) + W * .012 * math.sin(t * 9) * -math.sin(a),
                    y + (t - .5) * L * math.sin(a) + W * .012 * math.sin(t * 9) * math.cos(a)) for t in [i / 20 for i in range(21)]]
            p.d.line(pts, fill=shade(col, p.r.uniform(1.0, 1.15)), width=K * 9, joint="curve")
    elif kind == "pizza":
        p.circle(C, C, R, (222, 170, 102))
        p.circle(C, C, R * .86, col, shadow=False)
    elif kind == "pide":
        local = [((t - .5) * R * 2.0, math.sin(t * math.pi) * R * .42) for t in [i / 59 for i in range(60)]]
        local += [((t - .5) * R * 2.0, -math.sin(t * math.pi) * R * .42) for t in [1 - i / 59 for i in range(60)]]

        def rot(pts, sx, sy):
            c, s_ = math.cos(.785), math.sin(.785)
            return [(C + x * sx * c - y * sy * s_, C + x * sx * s_ + y * sy * c) for x, y in pts]
        p.poly(rot(local, 1, 1), (222, 168, 98))
        p.poly(rot(local, .82, .55), col, shadow=False)
    elif kind == "yok":
        pass


def draw(spec, style, seed):
    r = random.Random(seed)
    bg = CREAM if style == "geo" else hexc(spec.get("fon", "#E9D9C0"))
    img = Image.new("RGBA", (W, W), bg + (255,))
    layer = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    p = Pen(layer, style, r)
    R = vessel(p, spec["kap"], bg)
    BOAT["on"] = False
    base(p, spec["zemin"][0], spec["zemin"][1], R)
    BOAT["on"] = spec["zemin"][0] == "pide"
    for it in spec["ogeler"]:
        item(p, it[0], it[1], it[2], it[3], R)
    img.alpha_composite(layer)
    img = img.convert("RGB")
    if style == "kagit":  # kâğıt dokusu
        noise = Image.effect_noise((W // 4, W // 4), 22).resize((W, W)).filter(ImageFilter.GaussianBlur(1))
        img = Image.blend(img, Image.merge("RGB", (noise, noise, noise)), 0.06)
    return img.resize((N, N), Image.LANCZOS)


TARIFLER = {
    "etli-kuru-fasulye": {"kap": "kase", "fon": "#E7C9A6", "zemin": ("duz", "#B8442A"),
                          "ogeler": [("fasulye", "#F2E6CF", 46, .028), ("kup", "#6E3A26", 9, .045), ("yaprak", "#4E8A3A", 4, .05)]},
    "menemen": {"kap": "tava", "fon": "#F0D9A8", "zemin": ("duz", "#D2502E"),
                "ogeler": [("lekeler", "#F4C542", 7, .045), ("serit", "#5E9E3A", 9, .03), ("nokta", "#8A2A1A", 40, .004)]},
    "mercimek-corbasi": {"kap": "kase", "fon": "#CFE0D6", "zemin": ("duz", "#E08A2E"),
                         "ogeler": [("nokta", "#9B2A1A", 60, .005), ("limon", "", 1, .06), ("yaprak", "#6FA35A", 4, .035)]},
    "hamsi-tava": {"kap": "tabak", "fon": "#BFD6E3", "zemin": ("yok", "#000000"),
                   "ogeler": [("balik", "#A9B4BB", 14, .11), ("halka", "#9E3B6E", 4, .03), ("limon", "", 1, .055)]},
    "sucuklu-pizza": {"kap": "tahta", "fon": "#E9CFB5", "zemin": ("pizza", "#C8402C"),
                      "ogeler": [("lekeler", "#F7E7B8", 9, .045), ("yuvarlak", "#8E2A26", 14, .035), ("yaprak", "#3E7A3A", 5, .03)]},
    "revani": {"kap": "tabak", "fon": "#F1D7C9", "zemin": ("yok", "#000000"),
               "ogeler": [("kare", "#E2A94A", 4, .085), ("nokta", "#FFFFFF", 50, .004), ("yaprak", "#8DB255", 4, .02)]},
}

if __name__ == "__main__":
    out, style = Path(sys.argv[1]), sys.argv[2]
    out.mkdir(parents=True, exist_ok=True)
    only = sys.argv[3].split(",") if len(sys.argv) > 3 else list(TARIFLER)
    for slug in only:
        draw(TARIFLER[slug], style, slug).save(out / f"{slug}.png")
    print("cizildi:", len(only), style)
