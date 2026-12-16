#include "user_dictionary.h"

#include <windows.h>

#include <set>

namespace {

// Liest/schreibt die ganze Datei; die Wörterbücher sind klein.
class File {
 public:
  explicit File(const std::wstring& path)
      : handle_(CreateFileW(path.c_str(), GENERIC_READ | GENERIC_WRITE,
                            FILE_SHARE_READ, nullptr, OPEN_EXISTING,
                            FILE_ATTRIBUTE_NORMAL, nullptr)) {}
  ~File() {
    if (ok()) CloseHandle(handle_);
  }
  File(const File&) = delete;
  File& operator=(const File&) = delete;

  bool ok() const { return handle_ != INVALID_HANDLE_VALUE; }

  bool Read(std::string* out) {
    LARGE_INTEGER size;
    if (!GetFileSizeEx(handle_, &size) || size.QuadPart > (1 << 24)) {
      return false;
    }
    out->resize(static_cast<size_t>(size.QuadPart));
    DWORD read = 0;
    return out->empty() ||
           (ReadFile(handle_, &(*out)[0], static_cast<DWORD>(out->size()),
                     &read, nullptr) &&
            read == out->size());
  }

  bool Rewrite(const std::string& data) {
    LARGE_INTEGER zero = {};
    DWORD written = 0;
    return SetFilePointerEx(handle_, zero, nullptr, FILE_BEGIN) &&
           WriteFile(handle_, data.data(), static_cast<DWORD>(data.size()),
                     &written, nullptr) &&
           written == data.size() && SetEndOfFile(handle_) &&
           FlushFileBuffers(handle_);
  }

 private:
  HANDLE handle_;
};

}  // namespace

int RemoveFromUserDictionaryFile(const std::wstring& path,
                                 const std::vector<std::wstring>& words) {
  if (words.empty()) return 0;
  File file(path);
  std::string bytes;
  if (!file.ok() || !file.Read(&bytes)) return 0;
  // Nur UTF-16 LE mit BOM, wie Windows es schreibt.
  if (bytes.size() < 2 || bytes.size() % 2 != 0 ||
      static_cast<unsigned char>(bytes[0]) != 0xFF ||
      static_cast<unsigned char>(bytes[1]) != 0xFE) {
    return 0;
  }
  const std::wstring text(reinterpret_cast<const wchar_t*>(bytes.data() + 2),
                          (bytes.size() - 2) / 2);
  const std::set<std::wstring> remove(words.begin(), words.end());
  std::wstring kept;
  kept.reserve(text.size());
  int removed = 0;
  size_t start = 0;
  while (start < text.size()) {
    size_t end = text.find(L'\n', start);
    const size_t next = end == std::wstring::npos ? text.size() : end + 1;
    if (end == std::wstring::npos) end = text.size();
    std::wstring word = text.substr(start, end - start);
    if (!word.empty() && word.back() == L'\r') word.pop_back();
    if (remove.count(word) != 0) {
      removed++;
    } else {
      kept.append(text, start, next - start);
    }
    start = next;
  }
  if (removed == 0) return 0;
  std::string out("\xFF\xFE", 2);
  out.append(reinterpret_cast<const char*>(kept.data()),
             kept.size() * sizeof(wchar_t));
  return file.Rewrite(out) ? removed : 0;
}

int RemoveFromUserDictionaries(const std::wstring& language,
                               const std::vector<std::wstring>& words) {
  wchar_t appdata[MAX_PATH];
  const DWORD n = GetEnvironmentVariableW(L"APPDATA", appdata, MAX_PATH);
  if (n == 0 || n >= MAX_PATH) return 0;
  const std::wstring base = std::wstring(appdata) + L"\\Microsoft\\Spelling\\";
  int removed = RemoveFromUserDictionaryFile(base + L"neutral\\default.dic",
                                             words);
  // Nur ein schlichtes Sprachkürzel als Ordnername zulassen.
  if (!language.empty() && language.size() < 20 &&
      language.find_first_of(L"\\/.:") == std::wstring::npos) {
    removed += RemoveFromUserDictionaryFile(
        base + language + L"\\default.dic", words);
  }
  return removed;
}
