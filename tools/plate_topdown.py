"""Açılı tabak fotoğrafını yaklaşık tepeden görünüme çevirir.
Kullanım: python topdown.py girdi.jpg L T R B k inset cikti.jpg
L T R B: yemek yüzeyinin elips sınır kutusu (piksel). k: uzak/yakın genişlik oranı (1 = düzeltme yok).
inset: kenardan içeri kırpma oranı (ör. 0.03). Çıktı 720x720 JPG.
"""
import math, sys
import numpy as np
from PIL import Image, ImageEnhance

src, L, T, R, B, k, inset, out = sys.argv[1], *map(float, sys.argv[2:8]), sys.argv[8]
color = float(sys.argv[9]) if len(sys.argv) > 9 else 1.08
im = Image.open(src).convert('RGB')
cx, cy, a, b = (L + R) / 2, (T + B) / 2, (R - L) / 2, (B - T) / 2
# Yan çizgiler elipse teğet ve yukarı doğru daralan bir yamuk: genişlik(y) = 2(d + q(y-cy)), d = sqrt(a^2 + q^2 b^2)
q = 0.0
for _ in range(50):
    d = math.sqrt(a * a + q * q * b * b)
    q = d * (1 - k) / (b * (1 + k))
d = math.sqrt(a * a + q * q * b * b)
half_top, half_bot = d - q * b, d + q * b
quad = [(cx - half_top, T), (cx + half_top, T), (cx + half_bot, B), (cx - half_bot, B)]
# Kare çıktıyı kenardan içeri kırp: kenarda kasenin iç duvarı görünmesin.
S = 720
lo, hi = -inset * S, S + inset * S
dst = [(lo, lo), (hi, lo), (hi, hi), (lo, hi)]
A, rhs = [], []
for (x, y), (u, v) in zip(dst, quad):
    A.append([x, y, 1, 0, 0, 0, -u * x, -u * y]); rhs.append(u)
    A.append([0, 0, 0, x, y, 1, -v * x, -v * y]); rhs.append(v)
coef = np.linalg.solve(np.array(A), np.array(rhs))
res = im.transform((S, S), Image.Transform.PERSPECTIVE, tuple(coef), Image.Resampling.BICUBIC)
res = ImageEnhance.Color(res).enhance(color)
res = ImageEnhance.Contrast(res).enhance(1.05)
res.save(out, quality=86)
print('quad', [tuple(round(c) for c in p) for p in quad])
