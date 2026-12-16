#ifndef RUNNER_USER_DICTIONARY_H_
#define RUNNER_USER_DICTIONARY_H_

#include <string>
#include <vector>

// Benutzerwörterbuch der Rechtschreibprüfung von Windows (seit 1.42.0).
//
// Einstellungen → Eigene Wörter entfernt ein Wort, das „Zum Wörterbuch
// hinzufügen“ per ISpellChecker::Add dorthin geschrieben hat. Bewusst NICHT
// über ISpellChecker2::Remove: das nimmt das Wort nicht heraus, sondern trägt
// es in die Ausschlussliste (default.exc) ein – danach ist es überall rot,
// auch im Windows-Editor und auch, wenn Windows das Wort ohnehin kennt
// (ausprobiert 2026-12-16). Stattdessen fällt die Zeile aus default.dic weg;
// diese Datei bietet Windows in seinen Einstellungen selbst zum Bearbeiten an,
// und die Prüfung (auch eine schon laufende) übernimmt die Änderung sofort.
//
// Dateien: %APPDATA%\Microsoft\Spelling\neutral\default.dic (dorthin schreibt
// Add) und …\<Sprache>\default.dic. UTF-16 LE mit BOM, ein Wort je Zeile.
// Eine Datei in anderem Format bleibt unangetastet. Geändert wird an Ort und
// Stelle (im MSIX dürfen vorhandene Dateien in AppData geändert werden, neue
// landen dagegen im privaten Ordner des Pakets).

// Entfernt [words] (genaue Schreibweise) aus einer default.dic.
// Liefert die Zahl entfernter Zeilen; 0 auch, wenn es die Datei nicht gibt.
int RemoveFromUserDictionaryFile(const std::wstring& path,
                                 const std::vector<std::wstring>& words);

// Entfernt [words] aus neutral\default.dic und <language>\default.dic.
int RemoveFromUserDictionaries(const std::wstring& language,
                               const std::vector<std::wstring>& words);

#endif  // RUNNER_USER_DICTIONARY_H_
