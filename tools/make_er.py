"""V1 şemasından Mermaid ER diyagramı üretir.

Kullanım:  python tools/make_er.py  ->  docs/er.md yazılır.
Kaynak: src/main/resources/db/migration/V1__schema.sql (yalnızca çekirdek tablolar).
"""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SQL = ROOT / "src/main/resources/db/migration/V1__schema.sql"
OUT = ROOT / "docs/er.md"
SKIP = {"PRIMARY", "FOREIGN", "KEY", "UNIQUE", "CONSTRAINT", "INDEX"}

sql = SQL.read_text(encoding="utf-8", errors="ignore")

tables = {}
for name, body in re.findall(r"CREATE TABLE\s+`?(\w+)`?\s*\((.*?)\)\s*(?:ENGINE|DEFAULT|;)", sql, re.S | re.I):
    cols = []
    for line in body.split("\n"):
        line = line.strip().rstrip(",")
        m = re.match(r"`?(\w+)`?\s+(\w+)", line)
        if m and m.group(1).upper() not in SKIP:
            cols.append((m.group(1), m.group(2).upper()))
    tables[name] = cols

rels = []
for owner, body in re.findall(r"CREATE TABLE\s+`?(\w+)`?\s*\((.*?)\)\s*(?:ENGINE|DEFAULT|;)", sql, re.S | re.I):
    for ref in re.findall(r"REFERENCES\s+`?(\w+)`?", body, re.I):
        rels.append((ref, owner))

def mermaid_type(t):
    return {"BIGINT": "bigint", "INT": "int", "INTEGER": "int", "VARCHAR": "varchar", "TEXT": "text",
            "DATETIME": "datetime", "TIMESTAMP": "timestamp", "TINYINT": "int", "SMALLINT": "int", "DECIMAL": "decimal"}.get(t.split("(")[0], "string")

lines = ["erDiagram"]
for t, cols in tables.items():
    lines.append(f"  {t} {{")
    for c, typ in cols[:8]:
        lines.append(f"    {mermaid_type(typ)} {c}")
    if len(cols) > 8:
        lines.append(f"    string etc")
    lines.append("  }")
for parent, child in rels:
    if parent in tables and child in tables:
        lines.append(f"  {parent} ||--o{{ {child} : \"\"")

OUT.parent.mkdir(exist_ok=True)
OUT.write_text(
    "# Veri modeli (V1 şeması)\n\n"
    "Bu diyagram `tools/make_er.py` ile `V1__schema.sql` dosyasından üretilir. "
    "Sonraki migration'lar (sipariş, hesap, etiket) bu görünümde yer almaz.\n\n"
    "```mermaid\n" + "\n".join(lines) + "\n```\n",
    encoding="utf-8")
print("yazıldı:", OUT, "| tablo:", len(tables), "| ilişki:", len(rels))
