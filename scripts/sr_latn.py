#!/usr/bin/env python3
"""Erzeugt Serbisch in lateinischer Schrift aus der kyrillischen Fassung.

Serbisch wird in beiden Schriften geschrieben; die Umschrift ist eindeutig
(ein kyrillischer Buchstabe = ein lateinischer Buchstabe bzw. Lj/Nj/Dž).
Deshalb wird `app_sr_Latn.arb` nie von Hand gepflegt, sondern nach jeder
Änderung an `app_sr.arb` neu erzeugt:

    python scripts/sr_latn.py

Danach `flutter gen-l10n`. Gemeinsame Vorgabe aller Apps:
Apps/Sprachen-Vorgabe.md.
"""
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
L10N = os.path.join(os.path.dirname(HERE), "lib", "l10n")

MAP = {
    "А": "A", "Б": "B", "В": "V", "Г": "G", "Д": "D", "Ђ": "Đ", "Е": "E",
    "Ж": "Ž", "З": "Z", "И": "I", "Ј": "J", "К": "K", "Л": "L", "Љ": "Lj",
    "М": "M", "Н": "N", "Њ": "Nj", "О": "O", "П": "P", "Р": "R", "С": "S",
    "Т": "T", "Ћ": "Ć", "У": "U", "Ф": "F", "Х": "H", "Ц": "C", "Ч": "Č",
    "Џ": "Dž", "Ш": "Š",
    "а": "a", "б": "b", "в": "v", "г": "g", "д": "d", "ђ": "đ", "е": "e",
    "ж": "ž", "з": "z", "и": "i", "ј": "j", "к": "k", "л": "l", "љ": "lj",
    "м": "m", "н": "n", "њ": "nj", "о": "o", "п": "p", "р": "r", "с": "s",
    "т": "t", "ћ": "ć", "у": "u", "ф": "f", "х": "h", "ц": "c", "ч": "č",
    "џ": "dž", "ш": "š",
}

# Wo die Umschrift allein nicht passt: das lateinische Alphabet endet auf Ž,
# das kyrillische auf Ш.
OVERRIDES = {
    "shoppingSortAZ": "Poređaj po abecedi (A–Ž)",
    "shoppingSortZA": "Poređaj po abecedi (Ž–A)",
}


def to_latin(text: str) -> str:
    out = []
    for i, ch in enumerate(text):
        latin = MAP.get(ch, ch)
        # Großes Љ/Њ/Џ in einem ganz groß geschriebenen Wort → LJ/NJ/DŽ
        if len(latin) == 2 and ch.isupper():
            nxt = text[i + 1] if i + 1 < len(text) else ""
            if nxt.isupper():
                latin = latin.upper()
        out.append(latin)
    return "".join(out)


def main():
    src = json.load(open(os.path.join(L10N, "app_sr.arb"), encoding="utf-8-sig"))
    dst = {"@@locale": "sr_Latn"}
    for key, value in src.items():
        if key.startswith("@"):
            continue
        dst[key] = OVERRIDES.get(key, to_latin(value))
    path = os.path.join(L10N, "app_sr_Latn.arb")
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        json.dump(dst, f, ensure_ascii=False, indent=2)
        f.write("\n")
    print(f"{path}: {len(dst) - 1} Texte")


if __name__ == "__main__":
    main()
