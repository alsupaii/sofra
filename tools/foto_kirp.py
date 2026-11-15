"""Samet'in fotoğrafları (17.10): gelen-foto -> static/img/recipes/<slug>.jpg, kare 720, merkezden kırpma (dx: sağa kaydırma oranı).
Kullanım (sofra/ klasöründen): python tools/foto_kirp.py [çıktı_klasörü/]"""
import sys
from PIL import Image
SRC = 'gelen-foto/'
DST = 'src/main/resources/static/img/recipes/'
M = {
 'sucuklu-yumurta': 'sucukluyumurta.jpg',
 'arnavut-cigeri': 'arnavutciger.webp',
 'kavurmali-yumurta': 'kavurmalıyumurta.jpg',
 'sucuklu-makarna': 'sucuklumakarna.jpg',
 'sucuklu-pide': 'sucuklupide.webp',
 'pastirmali-kuru-fasulye': 'pastırmalıfasulye.webp',
 'tavuk-sis': 'tavuksis.webp',
 'firinda-patatesli-tavuk': 'fırındapatatestavuk.jpg',
 'tavuklu-pilav': 'overhead-view-delicious-teriyaki-chicken-rice-bowl-featuring-sliced-grilled-chicken-drizzled-with-sweet-soy-glaze-sprinkled-with-sesame-seeds-served-white-rice-bl.avif',
 'tavuklu-makarna': 'delicious-chicken-fettuccine-alfredo-black-plate-top-view_84443-72481.avif',
 'tavuklu-nohut-salatasi': 'classic-chicken-caesar-salad-with-grilled-chicken-croutons_84443-69077.avif',
 'bulgurlu-tavuk': 'cauliflower-bulgur-wheat-casserole-with-honey-chicken-and-peaches-1.jpg',
 'fit-nugget': 'fitnugget.jpg',
 'ton-balikli-makarna': 'tuna pasta, top down photo, overhead shot.jpg',
 'firinda-somon': 'baked salmon fillet, top down photo, overhead shot.jpg',
 'hamsi-tava': 'turkish fried anchovies hamsi tava, top down photo, overhead shot.webp',
 'cipura-bugulama': 'steamed sea bream with vegetables, top down photo, overhead shot.webp',
 'firinda-levrek': 'baked sea bass, top down photo, overhead shot foto biraz sagda.webp',
 'karides-guvec': 'turkish shrimp casserole in clay pot, top down photo, overhead shot.webp',
 'karides-tava': 'pan fried shrimp with garlic, top down photo, overhead shot.webp',
 'mezgit-tava': 'fried whiting fish, top down photo, overhead shot.png',
 'firinda-mezgit': 'baked whiting fish, top down photo, overhead shot.webp',
 'firinda-uskumru': 'baked mackerel, top down photo, overhead shot.jpg',
 'yulafli-omlet': 'oat omelette, top down photo, overhead shot.jpg',
 'fit-pankek': 'healthy oat pancakes, top down photo, overhead shot.jpg',
 'ispanakli-omlet': 'spinach omelette, top down photo, overhead shot.jpg',
 'protein-dolu-puding': 'high protein pudding, top down photo, overhead shot.jpg',
 'irmik-helvasi': 'turkish semolina halva, top down photo, overhead shot.jpg',
 'revani': 'turkish revani semolina cake with syrup, top down photo, overhead shot.jpg',
 'islak-kek': 'turkish wet chocolate cake, top down photo, overhead shot.jpg',
 'muhallebi': 'turkish milk pudding with pistachio, top down photo, overhead shot.jpg',
 'brownie': 'chocolate brownie, top down photo, overhead shot.jpg',
 'un-helvasi': 'turkish flour halva, top down photo, overhead shot.jpg',
 'elmali-kurabiye': 'turkish apple cookies, top down photo, overhead shot.jpg',
 'vegan-brownie': 'vegan chocolate brownie, top down photo, overhead shot.webp',
 'humus': 'hummus, top down photo, overhead shot.avif',
 'zeytinyagli-taze-fasulye': 'turkish green beans in olive oil, top down photo, overhead shot.jpg',
 'imam-bayildi': 'imam bayildi stuffed eggplant, top down photo, overhead shot.jpg',
 'ispanak-yemegi': 'turkish spinach stew, top down photo, overhead shot.jpg',
 'patates-yemegi': 'turkish potato stew, top down photo, overhead shot.jpg',
 'yesil-mercimek-yemegi': 'green lentil stew, top down photo, overhead shot.jpg',
 'etsiz-nohut-yemegi': 'chickpea stew, top down photo, overhead shot.jpg',
 'mercimek-koftesi': 'turkish red lentil patties mercimek kofte, top down photo, overhead shot.jpg',
 'kisir': 'turkish bulgur salad kisir, top down photo, overhead shot.jpg',
 'ciger-sote': 'fırıdnasigersote.webp',
}
# ince ayar: slug -> (dx, dy, zoom); dx/dy kırpma kutusunu kaydırma payının oranı (-1..1), zoom >1 yakınlaştırır
ADJ = {
 'mezgit-tava': (0.1, 0, 1.33),
 # shutterstock yazısı alt şeritte: kutuyu yukarı yasla (dy -1) ve hafif yakınlaştır
 'firinda-levrek': (0.9, -1, 1.12),
 'hamsi-tava': (0, -1, 1.12),
 'cipura-bugulama': (0, -1, 1.12),
 'firinda-mezgit': (0, -1, 1.12),
 'un-helvasi': (0.69, 0.37, 1.25),
 'yesil-mercimek-yemegi': (-1, 0.12, 1.2),
 'tavuklu-makarna': (0.03, 0, 1.27),
 'tavuklu-nohut-salatasi': (0, -0.03, 1.25),
 'tavuklu-pilav': (0, 0, 1.13),
 'humus': (0, -0.06, 1.2),
 'arnavut-cigeri': (0, 0, 1.2),
 'karides-tava': (0, -1, 1.15),
 # üstte site tabelası ve soğan kâsesi: kutuyu aşağı yasla
 'ciger-sote': (0, 1, 1.33),
}
def crop(slug, out_dir):
    im = Image.open(SRC + M[slug]).convert('RGB')
    w, h = im.size
    dx, dy, z = ADJ.get(slug, (0, 0, 1))
    s = min(w, h) / z
    l = (w - s) / 2 * (1 + dx); t = (h - s) / 2 * (1 + dy)
    im = im.crop((round(l), round(t), round(l + s), round(t + s))).resize((720, 720), Image.Resampling.LANCZOS)
    im.save(out_dir + slug + '.jpg', quality=86)
    return w, h
if __name__ == '__main__':
    out = sys.argv[1] if len(sys.argv) > 1 else DST
    for slug in M:
        print(slug, crop(slug, out))
