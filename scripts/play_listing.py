#!/usr/bin/env python3
"""Überträgt den Store-Eintrag (Texte, Vorstellungsgrafik, Handy- und
Tablet-Bildschirmfotos) in allen 25 Sprachen über die Google-Play-Developer-API.

Texte: store/store-texte.json (erzeugt von scripts/store_texte.py, Sprachliste
und Play-Codes: Apps/Sprachen-Vorgabe.md).
Bilder: Deutsch aus store/ (telefon_*.png, tablet_*.png, vorstellungsgrafik.png),
alle anderen Sprachen aus store/en/ (telefon_en_*.png, tablet_en_*.png,
vorstellungsgrafik_en.png). Fehlen die englischen Bilder noch, bekommen die
anderen Sprachen nur Texte – Play zeigt dort dann die deutschen Bilder.
Das App-Symbol bleibt unangetastet (muss dem Symbol in der App entsprechen).

Dienstkonto `play-ci@notizblock-app-497918` – die Schlüsseldatei liegt unter
C:\\Users\\awurz\\Apps\\ und wird nie kopiert.

  python scripts/play_listing.py --dry-run     # nur anzeigen
  python scripts/play_listing.py               # Texte + Bilder aller Sprachen
  python scripts/play_listing.py --nur-texte   # Bilder bleiben, wie sie sind
  (danach geht der Eintrag bei Google in Prüfung)
"""
import argparse
import glob
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
KEYS = [
    os.path.join(ROOT, "android", "play-service-account.json"),
    r"C:\Users\awurz\Apps\notizblock-app-497918-8b46db648a55.json",
]
PACKAGE = "at.aw.notizblock"

# Flutter-Code → Play-Sprachen (Varianten bekommen denselben Text).
PLAY = {
    "de": ["de-DE"], "en": ["en-US", "en-GB"], "cs": ["cs-CZ"], "da": ["da-DK"],
    "es": ["es-ES", "es-419"], "fr": ["fr-FR", "fr-CA"], "hr": ["hr"],
    "it": ["it-IT"], "hu": ["hu-HU"], "nl": ["nl-NL"], "pl": ["pl-PL"],
    "pt": ["pt-BR", "pt-PT"], "ro": ["ro"], "sq": ["sq"], "sk": ["sk"],
    "sl": ["sl"], "tr": ["tr-TR"], "el": ["el-GR"], "bg": ["bg"],
    "ru": ["ru-RU"], "sr": ["sr"], "uk": ["uk"], "ar": ["ar"], "zh": ["zh-CN"],
    "ja": ["ja-JP"],
}


def images(lang):
    """(Vorstellungsgrafik, Handy, Tablet) für eine Sprache, oder None."""
    if lang == "de":
        base, suffix = os.path.join(ROOT, "store"), ""
    else:
        base, suffix = os.path.join(ROOT, "store", "en"), "_en"
    feature = os.path.join(base, f"vorstellungsgrafik{suffix}.png")
    phone = sorted(glob.glob(os.path.join(base, f"telefon{suffix}_*.png")))
    tablet = sorted(glob.glob(os.path.join(base, f"tablet{suffix}_*.png")))
    if not (os.path.exists(feature) and 2 <= len(phone) <= 8 and len(tablet) <= 8):
        return None
    return feature, phone, tablet


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--dry-run", action="store_true")
    p.add_argument("--nur-texte", action="store_true")
    args = p.parse_args()
    try:
        sys.stdout.reconfigure(errors="replace")
    except Exception:
        pass

    texts = json.load(open(os.path.join(ROOT, "store", "store-texte.json"), encoding="utf-8"))
    assert images("de"), "deutsche Bilder fehlen"
    plan = []
    for lang, codes in PLAY.items():
        play = texts[lang]["play"]
        assert len(play["title"]) <= 30 and len(play["short"]) <= 80 and len(play["full"]) <= 4000, lang
        imgs = None if args.nur_texte else images(lang)
        for code in codes:
            plan.append((code, play, imgs))
        print(f"{lang:3} → {', '.join(codes):14} {play['title']}  "
              f"[{'Bilder ' + ('de' if lang == 'de' else 'en') if imgs else 'nur Texte'}]")
    if args.dry_run:
        return

    key = next((k for k in KEYS if os.path.exists(k)), None)
    if key is None:
        sys.exit("Service-Account-JSON nicht gefunden")
    from google.oauth2 import service_account
    from googleapiclient.discovery import build
    from googleapiclient.errors import HttpError
    from googleapiclient.http import MediaFileUpload

    creds = service_account.Credentials.from_service_account_file(
        key, scopes=["https://www.googleapis.com/auth/androidpublisher"])
    edits = build("androidpublisher", "v3", credentials=creds, cache_discovery=False).edits()
    try:
        edit = edits.insert(packageName=PACKAGE, body={}).execute()["id"]
        for code, play, imgs in plan:
            edits.listings().update(packageName=PACKAGE, editId=edit, language=code, body={
                "language": code, "title": play["title"],
                "shortDescription": play["short"], "fullDescription": play["full"],
            }).execute()
            print(f"{code}: Texte")
            if not imgs:
                continue
            feature, phone, tablet = imgs

            def upload(kind, path):
                edits.images().upload(packageName=PACKAGE, editId=edit, language=code, imageType=kind,
                                      media_body=MediaFileUpload(path, mimetype="image/png")).execute()

            for kind in ("featureGraphic", "phoneScreenshots", "sevenInchScreenshots", "tenInchScreenshots"):
                edits.images().deleteall(packageName=PACKAGE, editId=edit, language=code, imageType=kind).execute()
            upload("featureGraphic", feature)
            for s in phone:
                upload("phoneScreenshots", s)
            for s in tablet:
                upload("sevenInchScreenshots", s)
                upload("tenInchScreenshots", s)
            print(f"{code}: {len(phone)} Handy-, {len(tablet)} Tablet-Bilder, Grafik")
        edits.commit(packageName=PACKAGE, editId=edit).execute()
        print("OK - Store-Eintrag gespeichert (Google prüft die Änderung, meist binnen Stunden).")
    except HttpError as e:
        sys.exit(f"\nPlay-API-Fehler:\n{e}")


if __name__ == "__main__":
    main()
