#include "spell_check.h"

#include "user_dictionary.h"

#include <flutter/standard_method_codec.h>
#include <objbase.h>
#include <wchar.h>

#include <vector>

using flutter::EncodableList;
using flutter::EncodableMap;
using flutter::EncodableValue;
using Microsoft::WRL::ComPtr;

namespace {

// Höchstzahl Vorschläge je Wort (der Windows-Editor zeigt ähnlich viele).
constexpr int kMaxSuggestions = 6;

std::wstring Utf8ToWide(const std::string& s) {
  if (s.empty()) return std::wstring();
  const int n = MultiByteToWideChar(CP_UTF8, 0, s.data(),
                                    static_cast<int>(s.size()), nullptr, 0);
  std::wstring out(n, L'\0');
  MultiByteToWideChar(CP_UTF8, 0, s.data(), static_cast<int>(s.size()),
                      &out[0], n);
  return out;
}

std::string WideToUtf8(const std::wstring& s) {
  if (s.empty()) return std::string();
  const int n = WideCharToMultiByte(CP_UTF8, 0, s.data(),
                                    static_cast<int>(s.size()), nullptr, 0,
                                    nullptr, nullptr);
  std::string out(n, '\0');
  WideCharToMultiByte(CP_UTF8, 0, s.data(), static_cast<int>(s.size()),
                      &out[0], n, nullptr, nullptr);
  return out;
}

const EncodableValue* Arg(const EncodableMap& map, const char* key) {
  auto it = map.find(EncodableValue(key));
  return it == map.end() ? nullptr : &it->second;
}

std::wstring StringArg(const EncodableMap& map, const char* key) {
  const EncodableValue* v = Arg(map, key);
  if (v == nullptr) return std::wstring();
  const auto* s = std::get_if<std::string>(v);
  return s == nullptr ? std::wstring() : Utf8ToWide(*s);
}

// Hauptsprache eines Tags („de“ aus „de-AT“).
std::wstring Primary(const std::wstring& tag) {
  const size_t dash = tag.find(L'-');
  return dash == std::wstring::npos ? tag : tag.substr(0, dash);
}

bool SameIgnoringCase(const std::wstring& a, const std::wstring& b) {
  return _wcsicmp(a.c_str(), b.c_str()) == 0;
}

bool StartsWithIgnoringCase(const std::wstring& s, const std::wstring& prefix) {
  return s.size() >= prefix.size() &&
         _wcsnicmp(s.c_str(), prefix.c_str(), prefix.size()) == 0;
}

}  // namespace

SpellCheckChannel::SpellCheckChannel(flutter::BinaryMessenger* messenger) {
  channel_ = std::make_unique<flutter::MethodChannel<EncodableValue>>(
      messenger, "at.aw.notizblock/spellcheck",
      &flutter::StandardMethodCodec::GetInstance());
  channel_->SetMethodCallHandler(
      [this](const auto& call, auto result) { Handle(call, std::move(result)); });
}

SpellCheckChannel::~SpellCheckChannel() {
  if (channel_) channel_->SetMethodCallHandler(nullptr);
}

std::wstring SpellCheckChannel::ResolveLanguage(const std::wstring& requested) {
  if (requested.empty()) return std::wstring();
  BOOL supported = FALSE;
  if (SUCCEEDED(factory_->IsSupported(requested.c_str(), &supported)) &&
      supported) {
    return requested;
  }
  // Alle Sprachen, für die Windows ein Wörterbuch hat.
  std::vector<std::wstring> languages;
  ComPtr<IEnumString> list;
  if (SUCCEEDED(factory_->get_SupportedLanguages(&list)) && list) {
    LPOLESTR lang = nullptr;
    while (list->Next(1, &lang, nullptr) == S_OK) {
      languages.emplace_back(lang);
      CoTaskMemFree(lang);
    }
  }
  // 1) genauer: „sr-Latn“ -> „sr-Latn-RS“
  for (const auto& lang : languages) {
    if (StartsWithIgnoringCase(lang, requested + L"-")) return lang;
  }
  // 2) Standardland der Sprache: „de“ -> „de-DE“, „fr-BE“ -> „fr-FR“
  const std::wstring primary = Primary(requested);
  std::wstring upper = primary;
  for (auto& c : upper) c = towupper(c);
  for (const auto& lang : languages) {
    if (SameIgnoringCase(lang, primary + L"-" + upper)) return lang;
  }
  // 3) irgendeine Variante der Sprache
  for (const auto& lang : languages) {
    if (SameIgnoringCase(Primary(lang), primary)) return lang;
  }
  return std::wstring();
}

ISpellChecker* SpellCheckChannel::CheckerFor(const std::wstring& requested,
                                             std::wstring* resolved) {
  if (!factory_ && !factory_failed_) {
    if (FAILED(CoCreateInstance(__uuidof(SpellCheckerFactory), nullptr,
                                CLSCTX_INPROC_SERVER,
                                IID_PPV_ARGS(&factory_)))) {
      factory_failed_ = true;
    }
  }
  if (!factory_) return nullptr;
  auto found = checkers_.find(requested);
  if (found == checkers_.end()) {
    ComPtr<ISpellChecker> checker;
    const std::wstring lang = ResolveLanguage(requested);
    if (!lang.empty()) {
      if (FAILED(factory_->CreateSpellChecker(lang.c_str(), &checker))) {
        checker.Reset();
      }
    }
    resolved_[requested] = checker ? lang : std::wstring();
    found = checkers_.emplace(requested, checker).first;
  }
  if (resolved != nullptr) *resolved = resolved_[requested];
  return found->second.Get();
}

void SpellCheckChannel::Handle(
    const flutter::MethodCall<EncodableValue>& call,
    std::unique_ptr<flutter::MethodResult<EncodableValue>> result) {
  const auto* args = std::get_if<EncodableMap>(call.arguments());
  if (args == nullptr) {
    result->Error("bad-args", "Argumente fehlen");
    return;
  }
  const std::wstring language = StringArg(*args, "language");
  std::wstring resolved;
  ISpellChecker* checker = CheckerFor(language, &resolved);
  const std::string& method = call.method_name();

  if (method == "check") {
    EncodableMap reply;
    reply[EncodableValue("language")] =
        checker ? EncodableValue(WideToUtf8(resolved)) : EncodableValue();
    EncodableList results;
    const EncodableValue* texts_value = Arg(*args, "texts");
    const auto* texts =
        texts_value ? std::get_if<EncodableList>(texts_value) : nullptr;
    if (checker != nullptr && texts != nullptr) {
      for (const auto& item : *texts) {
        EncodableList flat;
        const auto* text = std::get_if<std::string>(&item);
        const std::wstring wide = text ? Utf8ToWide(*text) : std::wstring();
        ComPtr<IEnumSpellingError> errors;
        if (!wide.empty() && SUCCEEDED(checker->Check(wide.c_str(), &errors)) &&
            errors) {
          ComPtr<ISpellingError> error;
          while (errors->Next(&error) == S_OK) {
            ULONG start = 0, length = 0;
            CORRECTIVE_ACTION action = CORRECTIVE_ACTION_NONE;
            LPWSTR replacement = nullptr;
            error->get_StartIndex(&start);
            error->get_Length(&length);
            error->get_CorrectiveAction(&action);
            error->get_Replacement(&replacement);
            flat.emplace_back(static_cast<int32_t>(start));
            flat.emplace_back(static_cast<int32_t>(length));
            flat.emplace_back(static_cast<int32_t>(action));
            flat.emplace_back(
                WideToUtf8(replacement ? replacement : L""));
            CoTaskMemFree(replacement);
            error.Reset();
          }
        }
        results.emplace_back(std::move(flat));
      }
    }
    reply[EncodableValue("results")] = EncodableValue(std::move(results));
    result->Success(EncodableValue(std::move(reply)));
    return;
  }

  if (method == "suggest") {
    EncodableList suggestions;
    const std::wstring word = StringArg(*args, "word");
    ComPtr<IEnumString> list;
    if (checker != nullptr && !word.empty() &&
        SUCCEEDED(checker->Suggest(word.c_str(), &list)) && list) {
      LPOLESTR suggestion = nullptr;
      while (list->Next(1, &suggestion, nullptr) == S_OK) {
        if (static_cast<int>(suggestions.size()) < kMaxSuggestions) {
          suggestions.emplace_back(WideToUtf8(suggestion));
        }
        CoTaskMemFree(suggestion);
      }
    }
    result->Success(EncodableValue(std::move(suggestions)));
    return;
  }

  if (method == "add") {
    const std::wstring word = StringArg(*args, "word");
    const bool ok =
        checker != nullptr && !word.empty() && SUCCEEDED(checker->Add(word.c_str()));
    result->Success(EncodableValue(ok));
    return;
  }

  // In den Einstellungen entfernte eigene Wörter (seit 1.42.0) auch aus dem
  // Benutzerwörterbuch von Windows nehmen – als Zeile aus default.dic, nicht
  // per ISpellChecker2::Remove (siehe user_dictionary.h). Wörter, die dort
  // nicht stehen, stören nicht.
  if (method == "remove") {
    std::vector<std::wstring> list;
    const EncodableValue* words = Arg(*args, "words");
    const auto* items = words ? std::get_if<EncodableList>(words) : nullptr;
    if (items != nullptr) {
      for (const auto& item : *items) {
        const auto* s = std::get_if<std::string>(&item);
        if (s != nullptr && !s->empty()) list.push_back(Utf8ToWide(*s));
      }
    }
    const std::wstring folder = resolved.empty() ? language : resolved;
    result->Success(
        EncodableValue(RemoveFromUserDictionaries(folder, list)));
    return;
  }

  result->NotImplemented();
}
