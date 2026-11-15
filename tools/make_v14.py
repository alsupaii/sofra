"""V14: İngilizce içerik (Samet 17.10: "dil seçeneği; İngilizcede her şey çevrilsin").
Kaynak: tools/en/recipes_en.json (tarif adı + adımlar), tools/en/ingredients_en.json (malzeme adı).
Kullanım (sofra/ klasöründen): python tools/make_v14.py
Eksik çeviriyi CategoryTest değil LanguageTest yakalar: her tarifte İngilizce ad ve Türkçe ile aynı sayıda adım olmalı.
"""
import json

OUT = 'src/main/resources/db/migration/V14__ingilizce.sql'
recipes = json.load(open('tools/en/recipes_en.json', encoding='utf-8'))
ingredients = json.load(open('tools/en/ingredients_en.json', encoding='utf-8'))


def q(s):
    assert "\\" not in s, s
    return "'" + s.replace("'", "''") + "'"


assert len(recipes) == 58 and len(ingredients) == 111, (len(recipes), len(ingredients))
for slug, r in recipes.items():
    assert r['title'] and len(r['title']) <= 120 and r['steps'], slug
for tr, en in ingredients.items():
    assert en and len(en) <= 80, tr

sql = [
    "-- 17.10: İngilizce içerik. Üreteç: tools/make_v14.py. Boş İngilizce alanında Türkçe gösterilir.",
    "ALTER TABLE recipe ADD COLUMN title_en VARCHAR(120) NULL AFTER title,",
    "  ADD COLUMN method_text_en TEXT NULL AFTER method_text;",
    "ALTER TABLE ingredient ADD COLUMN name_en VARCHAR(80) NULL AFTER name;",
    "",
]
for tr, en in ingredients.items():
    sql.append(f"UPDATE ingredient SET name_en = {q(en)} WHERE name = {q(tr)};")
sql.append("")
for slug, r in recipes.items():
    steps = ', '.join(q(s) for s in r['steps'])
    sql.append(f"UPDATE recipe SET title_en = {q(r['title'])}, "
               f"method_text_en = CONCAT_WS(CHAR(10 USING utf8mb4), {steps}) WHERE slug = {q(slug)};")
open(OUT, 'w', encoding='utf-8', newline='\n').write('\n'.join(sql) + '\n')
print(OUT, len(sql), 'satır')
