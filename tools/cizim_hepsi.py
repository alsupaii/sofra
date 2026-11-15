"""58 çizimi B (kesik kâğıt) tarzında üretir ve göz kontrolü için tabaka çıkarır.
Kullanım: python cizim_hepsi.py <scratchpad>"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

import cizim
from cizim_tarifler import T

S = Path(sys.argv[1])
out = S / "cizim-hepsi"
out.mkdir(exist_ok=True)
rows = (S / "tarifler.tsv").read_text(encoding="utf-8").splitlines()[1:]
slugs = [r.split("\t")[0] for r in rows]
names = {r.split("\t")[0]: r.split("\t")[1] for r in rows}
missing = [s for s in slugs if s not in T]
if missing:
    raise SystemExit("tarifi yok: " + ", ".join(missing))
for s in slugs:
    cizim.draw(T[s], "kagit", s).save(out / f"{s}.png")
f = ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 15)
cols, cw = 10, 160
sheet = Image.new("RGB", (cols * cw, ((len(slugs) + cols - 1) // cols) * (cw + 22)), "white")
d = ImageDraw.Draw(sheet)
for i, s in enumerate(slugs):
    x, y = (i % cols) * cw, (i // cols) * (cw + 22)
    sheet.paste(Image.open(out / f"{s}.png").resize((cw - 6, cw - 6)), (x + 3, y + 3))
    d.text((x + 4, y + cw - 2), f"{i + 1}. {names[s][:19]}", fill="black", font=f)
sheet.save(S / "cizim-tabaka.png")
print("cizildi:", len(slugs))
