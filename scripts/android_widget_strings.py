#!/usr/bin/env python3
"""Schreibt die Texte der Android-Widgets (res/values*/strings.xml) und
res/xml/locales_config.xml für alle 25 Sprachen der App.

Die Oberfläche der App kommt aus lib/l10n (Flutter). Nur die nativen Teile –
Homescreen-Widgets, deren Auswahlseiten und die Widget-Liste des Launchers –
brauchen eigene Android-Texte. Sie folgen der Gerätesprache bzw. der in den
Android-Einstellungen gewählten App-Sprache.

    python scripts/android_widget_strings.py

`values` (ohne Sprache) ist Englisch: Android nimmt es für jede Sprache, die
hier fehlt (vorher stand dort Deutsch mit „ae/oe“ statt Umlauten).
Gemeinsame Vorgabe aller Apps: Apps/Sprachen-Vorgabe.md.
"""
import os
from xml.sax.saxutils import escape

HERE = os.path.dirname(os.path.abspath(__file__))
RES = os.path.join(os.path.dirname(HERE), "android", "app", "src", "main", "res")

KEYS = ["widget_name", "widget_description", "select_note", "empty_note",
        "no_notes", "widget_home", "widget_sync", "folder_widget_name",
        "folder_widget_description", "select_folder", "no_folders", "all_notes"]

T = {
    "en": ["Note widget", "Shows a note on the home screen", "Select note",
           "Empty note", "No notes yet", "Open main menu", "Sync now",
           "Folder widget", "Opens the app directly in a folder",
           "Select folder", "No folders yet", "All notes"],
    "de": ["Notiz-Widget", "Zeigt eine Notiz auf dem Startbildschirm an",
           "Notiz auswählen", "Leere Notiz", "Keine Notizen vorhanden",
           "Hauptmenü öffnen", "Jetzt synchronisieren", "Ordner-Widget",
           "Öffnet die App direkt in einem Ordner", "Ordner auswählen",
           "Keine Ordner vorhanden", "Alle Notizen"],
    "cs": ["Widget poznámky", "Zobrazí poznámku na domovské obrazovce",
           "Vybrat poznámku", "Prázdná poznámka", "Zatím žádné poznámky",
           "Otevřít hlavní nabídku", "Synchronizovat nyní", "Widget složky",
           "Otevře aplikaci přímo ve složce", "Vybrat složku",
           "Zatím žádné složky", "Všechny poznámky"],
    "da": ["Note-widget", "Viser en note på startskærmen", "Vælg note",
           "Tom note", "Ingen noter endnu", "Åbn hovedmenu", "Synkroniser nu",
           "Mappe-widget", "Åbner appen direkte i en mappe", "Vælg mappe",
           "Ingen mapper endnu", "Alle noter"],
    "es": ["Widget de nota", "Muestra una nota en la pantalla de inicio",
           "Seleccionar nota", "Nota vacía", "Aún no hay notas",
           "Abrir menú principal", "Sincronizar ahora", "Widget de carpeta",
           "Abre la app directamente en una carpeta", "Seleccionar carpeta",
           "Aún no hay carpetas", "Todas las notas"],
    "fr": ["Widget de note", "Affiche une note sur l’écran d’accueil",
           "Choisir une note", "Note vide", "Aucune note pour l’instant",
           "Ouvrir le menu principal", "Synchroniser maintenant",
           "Widget de dossier", "Ouvre l’app directement dans un dossier",
           "Choisir un dossier", "Aucun dossier pour l’instant",
           "Toutes les notes"],
    "hr": ["Widget bilješke", "Prikazuje bilješku na početnom zaslonu",
           "Odaberi bilješku", "Prazna bilješka", "Još nema bilješki",
           "Otvori glavni izbornik", "Sinkroniziraj sada", "Widget mape",
           "Otvara aplikaciju izravno u mapi", "Odaberi mapu",
           "Još nema mapa", "Sve bilješke"],
    "it": ["Widget nota", "Mostra una nota nella schermata Home",
           "Seleziona nota", "Nota vuota", "Ancora nessuna nota",
           "Apri menu principale", "Sincronizza ora", "Widget cartella",
           "Apre l’app direttamente in una cartella", "Seleziona cartella",
           "Ancora nessuna cartella", "Tutte le note"],
    "hu": ["Jegyzet widget", "Egy jegyzetet jelenít meg a kezdőképernyőn",
           "Jegyzet kiválasztása", "Üres jegyzet", "Még nincsenek jegyzetek",
           "Főmenü megnyitása", "Szinkronizálás most", "Mappa widget",
           "Közvetlenül egy mappában nyitja meg az alkalmazást",
           "Mappa kiválasztása", "Még nincsenek mappák", "Összes jegyzet"],
    "nl": ["Notitiewidget", "Toont een notitie op het startscherm",
           "Notitie kiezen", "Lege notitie", "Nog geen notities",
           "Hoofdmenu openen", "Nu synchroniseren", "Mapwidget",
           "Opent de app direct in een map", "Map kiezen", "Nog geen mappen",
           "Alle notities"],
    "pl": ["Widżet notatki", "Pokazuje notatkę na ekranie głównym",
           "Wybierz notatkę", "Pusta notatka", "Brak notatek",
           "Otwórz menu główne", "Synchronizuj teraz", "Widżet folderu",
           "Otwiera aplikację bezpośrednio w folderze", "Wybierz folder",
           "Brak folderów", "Wszystkie notatki"],
    "pt": ["Widget de nota", "Mostra uma nota na tela inicial",
           "Selecionar nota", "Nota vazia", "Ainda não há notas",
           "Abrir menu principal", "Sincronizar agora", "Widget de pasta",
           "Abre o app diretamente em uma pasta", "Selecionar pasta",
           "Ainda não há pastas", "Todas as notas"],
    "ro": ["Widget notiță", "Afișează o notiță pe ecranul de pornire",
           "Alege notița", "Notiță goală", "Încă nu există notițe",
           "Deschide meniul principal", "Sincronizează acum", "Widget dosar",
           "Deschide aplicația direct într-un dosar", "Alege dosarul",
           "Încă nu există dosare", "Toate notițele"],
    "sq": ["Widget shënimi", "Shfaq një shënim në ekranin bazë",
           "Zgjidh shënimin", "Shënim bosh", "Ende nuk ka shënime",
           "Hap menynë kryesore", "Sinkronizo tani", "Widget dosjeje",
           "Hap aplikacionin drejtpërdrejt në një dosje", "Zgjidh dosjen",
           "Ende nuk ka dosje", "Të gjitha shënimet"],
    "sk": ["Widget poznámky", "Zobrazí poznámku na domovskej obrazovke",
           "Vybrať poznámku", "Prázdna poznámka", "Zatiaľ žiadne poznámky",
           "Otvoriť hlavnú ponuku", "Synchronizovať teraz", "Widget priečinka",
           "Otvorí aplikáciu priamo v priečinku", "Vybrať priečinok",
           "Zatiaľ žiadne priečinky", "Všetky poznámky"],
    "sl": ["Pripomoček zapiska", "Prikaže zapisek na začetnem zaslonu",
           "Izberi zapisek", "Prazen zapisek", "Še ni zapiskov",
           "Odpri glavni meni", "Sinhroniziraj zdaj", "Pripomoček mape",
           "Odpre aplikacijo neposredno v mapi", "Izberi mapo", "Še ni map",
           "Vsi zapiski"],
    "tr": ["Not widget’ı", "Ana ekranda bir not gösterir", "Not seç",
           "Boş not", "Henüz not yok", "Ana menüyü aç", "Şimdi eşitle",
           "Klasör widget’ı", "Uygulamayı doğrudan bir klasörde açar",
           "Klasör seç", "Henüz klasör yok", "Tüm notlar"],
    "el": ["Widget σημείωσης", "Εμφανίζει μια σημείωση στην αρχική οθόνη",
           "Επιλογή σημείωσης", "Κενή σημείωση", "Δεν υπάρχουν ακόμη σημειώσεις",
           "Άνοιγμα κύριου μενού", "Συγχρονισμός τώρα", "Widget φακέλου",
           "Ανοίγει την εφαρμογή απευθείας σε έναν φάκελο",
           "Επιλογή φακέλου", "Δεν υπάρχουν ακόμη φάκελοι",
           "Όλες οι σημειώσεις"],
    "bg": ["Уиджет за бележка", "Показва бележка на началния екран",
           "Избор на бележка", "Празна бележка", "Все още няма бележки",
           "Отваряне на главното меню", "Синхронизиране сега",
           "Уиджет за папка", "Отваря приложението направо в папка",
           "Избор на папка", "Все още няма папки", "Всички бележки"],
    "ru": ["Виджет заметки", "Показывает заметку на главном экране",
           "Выбрать заметку", "Пустая заметка", "Заметок пока нет",
           "Открыть главное меню", "Синхронизировать сейчас", "Виджет папки",
           "Открывает приложение сразу в папке", "Выбрать папку",
           "Папок пока нет", "Все заметки"],
    "sr": ["Виџет белешке", "Приказује белешку на почетном екрану",
           "Изабери белешку", "Празна белешка", "Још нема белешки",
           "Отвори главни мени", "Синхронизуј сада", "Виџет фасцикле",
           "Отвара апликацију директно у фасцикли", "Изабери фасциклу",
           "Још нема фасцикли", "Све белешке"],
    "uk": ["Віджет нотатки", "Показує нотатку на головному екрані",
           "Вибрати нотатку", "Порожня нотатка", "Нотаток поки немає",
           "Відкрити головне меню", "Синхронізувати зараз", "Віджет папки",
           "Відкриває застосунок одразу в папці", "Вибрати папку",
           "Папок поки немає", "Усі нотатки"],
    "ar": ["أداة الملاحظة", "تعرض ملاحظة على الشاشة الرئيسية",
           "اختيار ملاحظة", "ملاحظة فارغة", "لا توجد ملاحظات بعد",
           "فتح القائمة الرئيسية", "مزامنة الآن", "أداة المجلد",
           "تفتح التطبيق مباشرة في مجلد", "اختيار مجلد",
           "لا توجد مجلدات بعد", "كل الملاحظات"],
    "zh": ["笔记小组件", "在主屏幕上显示一条笔记", "选择笔记", "空白笔记",
           "还没有笔记", "打开主菜单", "立即同步", "文件夹小组件",
           "直接在文件夹中打开应用", "选择文件夹", "还没有文件夹", "全部笔记"],
    "ja": ["メモウィジェット", "ホーム画面にメモを表示します", "メモを選択",
           "空のメモ", "メモはまだありません", "メインメニューを開く",
           "今すぐ同期", "フォルダウィジェット", "アプリをフォルダで直接開きます",
           "フォルダを選択", "フォルダはまだありません", "すべてのメモ"],
}

# Ordnername → Sprache; values = Englisch (Rückfall), values-bs = Kroatisch.
FOLDERS = {lang: f"values-{lang}" for lang in T if lang != "en"}
FOLDERS["en"] = "values"
EXTRA = {"values-bs": "hr"}

CYR = dict(zip(
    "АБВГДЂЕЖЗИЈКЛЉМНЊОПРСТЋУФХЦЧЏШабвгдђежзијклљмнњопрстћуфхцчџш",
    ["A", "B", "V", "G", "D", "Đ", "E", "Ž", "Z", "I", "J", "K", "L", "Lj",
     "M", "N", "Nj", "O", "P", "R", "S", "T", "Ć", "U", "F", "H", "C", "Č",
     "Dž", "Š", "a", "b", "v", "g", "d", "đ", "e", "ž", "z", "i", "j", "k",
     "l", "lj", "m", "n", "nj", "o", "p", "r", "s", "t", "ć", "u", "f", "h",
     "c", "č", "dž", "š"]))


def android_escape(text: str) -> str:
    assert "'" not in text and '"' not in text, text  # typografisches ’ nehmen
    return escape(text)


def write(folder: str, values, with_app_name: bool):
    os.makedirs(os.path.join(RES, folder), exist_ok=True)
    lines = ['<?xml version="1.0" encoding="utf-8"?>', "<resources>"]
    if with_app_name:
        lines.append('    <string name="app_name">Notizblock AW</string>')
    for key, value in zip(KEYS, values):
        lines.append(f'    <string name="{key}">{android_escape(value)}</string>')
    lines.append("</resources>")
    with open(os.path.join(RES, folder, "strings.xml"), "w",
              encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")


def main():
    for lang, values in T.items():
        assert len(values) == len(KEYS), lang
        write(FOLDERS[lang], values, with_app_name=(lang == "en"))
    for folder, lang in EXTRA.items():
        write(folder, T[lang], with_app_name=False)
    write("values-b+sr+Latn",
          ["".join(CYR.get(c, c) for c in v) for v in T["sr"]],
          with_app_name=False)

    tags = ["de", "en", "cs", "da", "es", "fr", "hr", "it", "hu", "nl", "pl",
            "pt", "ro", "sq", "sk", "sl", "sr-Latn", "tr", "el", "bg", "ru",
            "sr", "uk", "ar", "zh", "ja"]
    xml = ['<?xml version="1.0" encoding="utf-8"?>',
           '<!-- Sprachen der App für die Android-Einstellung „App-Sprache“ '
           '(Android 13+). Erzeugt von scripts/android_widget_strings.py -->',
           '<locale-config xmlns:android="http://schemas.android.com/apk/res/android">']
    xml += [f'    <locale android:name="{t}" />' for t in tags]
    xml.append("</locale-config>")
    with open(os.path.join(RES, "xml", "locales_config.xml"), "w",
              encoding="utf-8", newline="\n") as f:
        f.write("\n".join(xml) + "\n")
    print(f"{len(T) + len(EXTRA) + 1} strings.xml, locales_config.xml mit {len(tags)} Sprachen")


if __name__ == "__main__":
    main()
