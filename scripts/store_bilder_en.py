"""Setzt die englischen Play-Bilder (Handy, Tablet, Vorstellungsgrafik) im Stil der
deutschen Bilder zusammen.

Aufruf: python scripts/store_bilder_en.py <rohbilder-ordner>

Rohbilder (Emulator-Bildschirmfotos, Ablauf in docs/store-eintrag.md):
  Handy 1080×1920: home, widgets, ordner, editor, einkauf, suche, farben, dunkel
  Tablet 1600×2560: t_alle, t_ordner, t_einkauf, t_dunkel
Hintergrund, Rahmen und Schrift werden aus den deutschen Bildern in store/ übernommen
(Hintergrund ohne Text/Handy zeilenweise rekonstruiert). Die Statusleiste wird auf
ein WLAN-Symbol + Akku vereinheitlicht (der Emulator zeigt je nach Vorführmodus mehrere).
Ausgabe: store/en/telefon_en_*.png, tablet_en_*.png, vorstellungsgrafik_en.png
"""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROH = sys.argv[1]
HIER = os.path.dirname(os.path.abspath(__file__))
STORE = os.path.join(HIER, "..", "store")
AUS = os.path.join(STORE, "en")
FONTS = "C:/Users/awurz/Flutter/flutter/bin/cache/artifacts/material_fonts/"
BOLD = FONTS + "roboto-bold.ttf"
REG = FONTS + "roboto-regular.ttf"
RAHMEN = (24, 26, 32)

HANDY = [
    ("home", "Notes that bring you joy",
     "Colorful, clear and the same on all your devices – Android, Windows & Linux"),
    ("widgets", "Right on your home screen", "Note and folder widgets – synced with one tap"),
    ("ordner", "Stay organized with folders", "Bible verses, devotions and everyday life neatly apart"),
    ("editor", "Write without distraction", "Simple editor with undo and redo"),
    ("einkauf", "Shopping lists to check off",
     "With quantities, a completed section and alphabetical sorting"),
    ("suche", "Find everything fast", "Search looks through the titles and text of all notes"),
    ("farben", "A color for every note", "25 colors – from soft pastels to bold"),
    ("dunkel", "Light or dark", "Follows your system – easy on the eyes at night"),
]
TABLET = [
    ("t_alle", 0), ("t_ordner", 2), ("t_einkauf", 4), ("t_dunkel", 7),
]


def hintergrund(vorlage, frame_top, frame_x0, frame_x1, rand=40):
    """Hintergrund der deutschen Vorlage ohne Text und Handy (zeilenweise interpoliert)."""
    a = np.array(Image.open(vorlage).convert("RGB")).astype(float)
    h, w, _ = a.shape
    for y in range(h):
        if y < frame_top - 6:
            x0, x1 = rand, w - rand
        else:
            x0, x1 = frame_x0 - 6, frame_x1 + 6
        l, r = a[y, x0 - 1], a[y, x1]
        t = np.linspace(0, 1, x1 - x0)[:, None]
        a[y, x0:x1] = l * (1 - t) + r * t
    return Image.fromarray(a.round().astype(np.uint8))


def statusleiste(img, ref, fest=None):
    """Symbole rechts in der Statusleiste durch ein WLAN-Symbol + Akku ersetzen.

    fest = (x0, y0, x1, y1, farbe) für den Startbildschirm: dort heben sich die weißen
    Symbole kaum vom hellen Hintergrundbild ab und werden nicht sicher erkannt."""
    a = np.array(img.convert("RGB")).astype(float)
    h, w, _ = a.shape
    sb = int(round(63 * w / 1080)) if w == 1080 else 48
    zone = a[:sb, int(w * 0.6):]
    bgc = np.median(zone.reshape(-1, 3), axis=0)
    if fest:
        x0, y0, x1, y1, farbe_fest = fest
    else:
        farbe_fest = None
        diff = np.abs(zone - bgc).max(axis=2) > 60
        ys, xs = np.where(diff)
        if not len(xs):
            return img
        x0, x1 = xs.min() + int(w * 0.6) - 3, xs.max() + int(w * 0.6) + 4
        y0, y1 = max(ys.min() - 3, 0), min(ys.max() + 4, sb)
    for y in range(y0, y1):  # zeilenweise auffüllen (auch über Hintergrundbild)
        l, r = a[y, x0 - 1], a[y, min(x1, w - 1)]
        t = np.linspace(0, 1, x1 - x0)[:, None]
        a[y, x0:x1] = l * (1 - t) + r * t
    hell = bgc.mean() > 128
    farbe = farbe_fest or ((0, 0, 0) if hell else (255, 255, 255))
    alpha_ref, rh = ref
    s = (y1 - y0 - 7) / rh  # gleiche Höhe wie die vorhandenen Symbole
    m = alpha_ref.resize((max(1, round(alpha_ref.width * s)), max(1, round(alpha_ref.height * s))),
                         Image.LANCZOS)
    out = Image.fromarray(a.round().astype(np.uint8))
    px = x1 - 4 - m.width
    py = (y0 + y1) // 2 - m.height // 2
    out.paste(Image.new("RGB", m.size, farbe), (px, py), m)
    return out


def ref_symbole(pfad):
    """Alpha-Maske 'WLAN + Akku' aus einem Rohbild mit hellem Hintergrund (rechtes WLAN + Akku)."""
    a = np.array(Image.open(pfad).convert("RGB")).astype(float)
    zone = a[:63, 600:]
    bgc = np.median(zone.reshape(-1, 3), axis=0)
    dunkel = (bgc.mean() - zone.mean(axis=2)).clip(0, None) / bgc.mean()
    cols = np.where((dunkel > 0.3).any(axis=0))[0]
    # Läufe = Symbole; die letzten zwei sind WLAN + Akku
    laeufe, s, p = [], cols[0], cols[0]
    for c in cols[1:]:
        if c > p + 3:
            laeufe.append((s, p))
            s = c
        p = c
    laeufe.append((s, p))
    xa, xb = laeufe[-2][0], laeufe[-1][1] + 1
    rows = np.where((dunkel[:, xa:xb] > 0.3).any(axis=1))[0]
    ya, yb = rows.min(), rows.max() + 1
    m = (dunkel[ya:yb, xa:xb] * 255 / dunkel.max()).clip(0, 255).astype(np.uint8)
    return Image.fromarray(m, "L"), yb - ya


def rund(img, r):
    m = Image.new("L", img.size, 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, img.width - 1, img.height - 1], r, fill=255)
    return m


def handy_einsetzen(bild, shot, x0, y0, breite, rand, r_aussen):
    """Handyrahmen (Außenmaß x0,y0, Breite) mit Bildschirmfoto; unten darf es abschneiden."""
    innen_w = breite - 2 * rand
    s = innen_w / shot.width
    innen = shot.resize((innen_w, round(shot.height * s)), Image.LANCZOS)
    hoehe = innen.height + 2 * rand
    d = ImageDraw.Draw(bild)
    d.rounded_rectangle([x0, y0, x0 + breite - 1, y0 + hoehe - 1], r_aussen, fill=RAHMEN)
    bild.paste(innen, (x0 + rand, y0 + rand), rund(innen, r_aussen - rand))


def umbrechen(text, font, maxw):
    zeilen, z = [], ""
    for wort in text.split(" "):
        t = (z + " " + wort).strip()
        if font.getlength(t) <= maxw or not z:
            z = t
        else:
            zeilen.append(z)
            z = wort
    zeilen.append(z)
    return zeilen


def texte(bild, titel, unter, mitte_y, k):
    """Titel + Untertitel zentriert um mitte_y (k = Maßstab, Handy 1.0)."""
    d = ImageDraw.Draw(bild)
    fb, fr = ImageFont.truetype(BOLD, round(77 * k)), ImageFont.truetype(REG, round(40 * k))
    tz, uz = umbrechen(titel, fb, 980 * k), umbrechen(unter, fr, 960 * k)
    th, uh, abstand = round(92 * k), round(54 * k), round(40 * k)
    gesamt = len(tz) * th + abstand + len(uz) * uh
    y = mitte_y - gesamt // 2
    w = bild.width
    for z in tz:
        d.text((w / 2, y), z, font=fb, fill=(255, 255, 255), anchor="mt")
        y += th
    y += abstand
    for z in uz:
        d.text((w / 2, y + round(4 * k)), z, font=fr, fill=(251, 252, 254), anchor="mt")
        y += uh


def main():
    os.makedirs(AUS, exist_ok=True)
    ref = ref_symbole(os.path.join(ROH, "einkauf.png"))
    hg = {
        "hell": hintergrund(os.path.join(STORE, "telefon_01.png"), 440, 134, 946),
        "dunkel": hintergrund(os.path.join(STORE, "telefon_08.png"), 440, 134, 946),
        "t_hell": hintergrund(os.path.join(STORE, "tablet_01.png"), 696, 164, 1436, rand=60),
        "t_dunkel": hintergrund(os.path.join(STORE, "tablet_04.png"), 696, 164, 1436, rand=60),
    }
    for i, (name, titel, unter) in enumerate(HANDY, 1):
        fest = (668, 6, 1030, 48, (255, 255, 255)) if name == "widgets" else None
        shot = statusleiste(Image.open(os.path.join(ROH, name + ".png")), ref, fest)
        b = hg["dunkel" if name == "dunkel" else "hell"].copy()
        texte(b, titel, unter, 230, 1.0)
        handy_einsetzen(b, shot, 134, 440, 812, 16, 57)
        b.save(os.path.join(AUS, f"telefon_en_{i:02d}.png"))
    for i, (name, idx) in enumerate(TABLET, 1):
        _, titel, unter = HANDY[idx]
        shot = statusleiste(Image.open(os.path.join(ROH, name + ".png")), ref)
        b = hg["t_dunkel" if name == "t_dunkel" else "t_hell"].copy()
        texte(b, titel, unter, 363, 1.5)
        handy_einsetzen(b, shot, 164, 696, 1272, 16, 57)
        b.save(os.path.join(AUS, f"tablet_en_{i:02d}.png"))
    # Vorstellungsgrafik: Symbol + „Notizblock AW“ bleiben, Untertitel + Handybild neu.
    # Deutsch: Titel Zeilen 280–328, Untertitel 357–441 (x ab 68), Handy ab x 568.
    vg = os.path.join(STORE, "vorstellungsgrafik.png")
    alt = Image.open(vg).convert("RGB")
    a = np.array(alt).astype(float)
    w1 = a.shape[1] - 1
    for y in range(a.shape[0]):  # Handy zeilenweise ausblenden
        l, r = a[y, 561], a[y, w1]
        t = np.linspace(0, 1, w1 - 562)[:, None]
        a[y, 562:w1] = l * (1 - t) + r * t
    y0, y1 = 344, 470  # deutscher Untertitel: spaltenweise (Verlauf läuft senkrecht)
    t = np.linspace(0, 1, y1 - y0)[:, None]
    for x in range(20, 562):
        a[y0:y1, x] = a[y0 - 1, x] * (1 - t) + a[y1, x] * t
    g = Image.fromarray(a.round().astype(np.uint8))
    d = ImageDraw.Draw(g)
    f = ImageFont.truetype(REG, 38)
    for j, z in enumerate(["Simple notes.", "Synced everywhere."]):
        d.text((66, 384 + j * 47), z, font=f, fill=(252, 253, 255), anchor="ls")
    shot = statusleiste(Image.open(os.path.join(ROH, "ordner.png")), ref)
    handy_einsetzen(g, shot, 568, 100, 416, 8, 28)
    g.save(os.path.join(AUS, "vorstellungsgrafik_en.png"))
    print("fertig:", sorted(os.listdir(AUS)))


if __name__ == "__main__":
    main()
