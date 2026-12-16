#ifndef RUNNER_SPELL_CHECK_H_
#define RUNNER_SPELL_CHECK_H_

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>
#include <spellcheck.h>
#include <wrl/client.h>

#include <map>
#include <memory>
#include <string>

// Rechtschreibprüfung von Windows (dieselbe wie im Windows-Editor, seit 1.39.0)
// als Methodenkanal „at.aw.notizblock/spellcheck“ für Dart
// (lib/services/spell_check_service.dart). Läuft im Plattform-Thread, COM ist
// dort per CoInitializeEx in main.cpp eingerichtet. Jeder Prozess (Hauptfenster
// und jeder Notizzettel) hat seine eigene Instanz.
//
// Methoden:
//  check   {language, texts: [..]} -> {language: aufgelöst | null,
//           results: [[start, länge, aktion, ersetzung, …] je Text]}
//           Positionen in UTF-16-Einheiten wie Dart-Strings.
//  suggest {language, word} -> [Vorschläge]
//  add     {language, word} -> bool (Benutzerwörterbuch von Windows)
//  remove  {language, words: [..]} -> int (Zeilen aus default.dic, 1.42.0)
class SpellCheckChannel {
 public:
  explicit SpellCheckChannel(flutter::BinaryMessenger* messenger);
  ~SpellCheckChannel();

  SpellCheckChannel(const SpellCheckChannel&) = delete;
  SpellCheckChannel& operator=(const SpellCheckChannel&) = delete;

 private:
  void Handle(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);

  // Prüfer für die angefragte Sprache (z. B. „de-AT“, „de“, „sr-Latn“) oder
  // nullptr, wenn Windows dafür kein Wörterbuch hat. [resolved] bekommt die
  // tatsächlich genutzte Sprache.
  ISpellChecker* CheckerFor(const std::wstring& requested,
                            std::wstring* resolved);
  std::wstring ResolveLanguage(const std::wstring& requested);

  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;
  Microsoft::WRL::ComPtr<ISpellCheckerFactory> factory_;
  bool factory_failed_ = false;
  // Nach angefragter Sprache; leerer Prüfer = nicht unterstützt.
  std::map<std::wstring, Microsoft::WRL::ComPtr<ISpellChecker>> checkers_;
  std::map<std::wstring, std::wstring> resolved_;
};

#endif  // RUNNER_SPELL_CHECK_H_
