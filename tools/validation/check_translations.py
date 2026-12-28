"""Check the UTF-8 UI glossary and GDScript format placeholders."""

import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[2]
PLACEHOLDER = re.compile(r"%(?:%|s|d|f)")


def load(locale):
    entries = {}
    for key, raw in re.findall(r'^msgid "([^"]+)"\nmsgstr (".*")$',
                               (ROOT / "localization" / f"{locale}.po").read_text(encoding="utf-8"),
                               re.MULTILINE):
        if key in entries:
            raise ValueError(f"Duplicate {locale} key: {key}")
        entries[key] = json.loads(raw)
    return entries


def main():
    english, vietnamese = load("en"), load("vi")
    if english.keys() != vietnamese.keys():
        raise ValueError(f"Missing keys: {sorted(english.keys() ^ vietnamese.keys())}")
    for key, text in english.items():
        other = vietnamese[key]
        if not text or not other or PLACEHOLDER.findall(text) != PLACEHOLDER.findall(other):
            raise ValueError(f"Missing text or placeholder mismatch: {key}")
    runes = json.loads((ROOT / "data/runes/runes.json").read_text(encoding="utf-8"))["runes"]
    upgrades = json.loads((ROOT / "data/upgrades/upgrades.json").read_text(encoding="utf-8"))["upgrades"]
    required = {f"rune.{rune['id']}.name" for rune in runes} | {f"upgrade.{row['id']}" for row in upgrades}
    for directory in ("scenes", "scripts/features"):
        for path in (ROOT / directory).rglob("*.gd"):
            if directory == "scenes" or "ui" in path.parts:
                code = path.read_text(encoding="utf-8")
                required.update(re.findall(r'"([a-z_]+(?:\.[a-z_]+)+)"', code))
    if required - english.keys():
        raise ValueError(f"Missing UI keys: {sorted(required - english.keys())}")
    if vietnamese["game.title"] != "Vực Thẳm Vô Tận":
        raise ValueError("Incorrect Vietnamese brand")
    print(f"Localization: {len(english)} bilingual keys with matching placeholders.")


if __name__ == "__main__":
    main()
