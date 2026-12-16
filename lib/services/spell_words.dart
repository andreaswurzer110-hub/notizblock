import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Eigene Wörter der Rechtschreibprüfung („Zum Wörterbuch hinzufügen“): eine
/// Datei `spell_words.txt` im App-Ordner. Alle Fenster (Hauptfenster,
/// Notizzettel) teilen sie sich; seit 1.41.0 gleicht der Abgleich sie über
/// Google Drive mit allen Geräten ab (`spell_words.json`), damit ein Wort nur
/// einmal aufgenommen werden muss. Andi: „wäre noch gut wenn sich das
/// Wörterbuch auch über drive synct das ich das wort nur einmal hinzufügen
/// muss“.
///
/// Seit 1.42.0 lassen sich Wörter in den Einstellungen wieder entfernen
/// (Andi: „falls man ein falsche hinzugefügt hat“). Damit der Abgleich ein
/// entferntes Wort nicht von einem anderen Gerät zurückbringt, ist die Datei
/// ein Protokoll mit Zeitpunkt; je Wort gilt die jüngste Zeile:
///
///     Wort                      aufgenommen (bis 1.41.0, ohne Zeitpunkt)
///     Wort<TAB>2026-12-16T…Z    aufgenommen
///     -Wort<TAB>2026-12-16T…Z   entfernt (Wörter beginnen nie mit „-“)
///
/// Geschrieben wird nur angehängt, nie neu geschrieben – so geht keine Zeile
/// verloren, die ein anderes Fenster gleichzeitig schreibt.
class SpellWords {
  SpellWords._();

  static const String fileName = 'spell_words.txt';

  /// Zeitpunkt alter Zeilen ohne Zeitpunkt: älter als alles andere.
  static final DateTime legacyTime = DateTime.utc(1970);

  /// Für Tests: Ordner der Datei (sonst der App-Ordner).
  @visibleForTesting
  static String? debugDirectory;

  static String? _path;
  static bool _looked = false;

  /// Pfad der Datei oder null (kein App-Ordner, etwa in Tests).
  static Future<String?> path() async {
    final dir = debugDirectory;
    if (dir != null) return p.join(dir, fileName);
    if (_looked) return _path;
    _looked = true;
    try {
      _path = p.join((await getApplicationSupportDirectory()).path, fileName);
    } catch (e) {
      debugPrint('Eigene Wörter: kein App-Ordner ($e)');
    }
    return _path;
  }

  /// Merkmal, ob sich die Datei geändert hat: Größe und Zeitpunkt. Die Größe
  /// wächst bei jedem Anhängen – der Zeitpunkt allein reicht nicht, Windows
  /// setzt ihn nur etwa alle 15 ms neu.
  static String? stampOf(File file) {
    try {
      if (!file.existsSync()) return null;
      final stat = file.statSync();
      return '${stat.size}|${stat.modified.microsecondsSinceEpoch}';
    } on FileSystemException {
      return null;
    }
  }

  /// Merkmal der Wortliste (siehe [stampOf]); null = keine Datei.
  static Future<String?> stamp() async {
    final path = await SpellWords.path();
    return path == null ? null : stampOf(File(path));
  }

  /// Taugt [word] als Eintrag? (Kein Zeilenumbruch, kein Tab, kein „-“ vorn.)
  static bool isValidWord(String word) =>
      word.isNotEmpty &&
      word == word.trim() &&
      !word.startsWith('-') &&
      !word.contains('\n') &&
      !word.contains('\r') &&
      !word.contains('\t');

  /// Eine Zeile des Protokolls (ohne Zeilenende).
  static String logLine(String word, DateTime time, {bool removed = false}) =>
      '${removed ? '-' : ''}$word\t${time.toUtc().toIso8601String()}';

  /// Protokoll lesen: je Wort die jüngste Zeile (bei gleichem Zeitpunkt die
  /// spätere).
  static Map<String, SpellWordState> parseLog(String text) {
    final out = <String, SpellWordState>{};
    for (final raw in const LineSplitter().convert(text)) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      final tab = line.indexOf('\t');
      var word = tab < 0 ? line : line.substring(0, tab).trim();
      final time = tab < 0
          ? legacyTime
          : DateTime.tryParse(line.substring(tab + 1).trim())?.toUtc();
      if (time == null) continue;
      final removed = word.startsWith('-');
      if (removed) word = word.substring(1);
      if (!isValidWord(word)) continue;
      final next = SpellWordState(time, removed: removed);
      final before = out[word];
      if (before == null || !before.time.isAfter(time)) out[word] = next;
    }
    return out;
  }

  /// Wörter, die gerade gelten.
  static Set<String> activeWords(Map<String, SpellWordState> log) => {
        for (final e in log.entries)
          if (!e.value.removed) e.key,
      };

  /// Entfernte Wörter (für das Benutzerwörterbuch von Windows).
  static Set<String> removedWords(Map<String, SpellWordState> log) => {
        for (final e in log.entries)
          if (e.value.removed) e.key,
      };

  static Future<Map<String, SpellWordState>> readLog() async {
    final path = await SpellWords.path();
    if (path == null) return <String, SpellWordState>{};
    try {
      final file = File(path);
      if (!await file.exists()) return <String, SpellWordState>{};
      return parseLog(await file.readAsString());
    } on FileSystemException catch (e) {
      debugPrint('Eigene Wörter lesen: $e');
      return <String, SpellWordState>{};
    }
  }

  /// Wörter, die gerade gelten.
  static Future<Set<String>> read() async => activeWords(await readLog());

  /// Wörter aufnehmen. false = nicht gespeichert.
  static Future<bool> add(Iterable<String> words, {DateTime? now}) {
    final time = now ?? DateTime.now();
    return _appendLines([
      for (final w in words)
        if (isValidWord(w.trim())) logLine(w.trim(), time),
    ]);
  }

  /// Wort entfernen (Einstellungen → Eigene Wörter). false = nicht
  /// gespeichert.
  static Future<bool> remove(String word, {DateTime? now}) {
    final w = word.trim();
    if (!isValidWord(w)) return Future.value(false);
    return _appendLines([logLine(w, now ?? DateTime.now(), removed: true)]);
  }

  /// Zustände anderer Geräte übernehmen.
  static Future<bool> _applyStates(Map<String, SpellWordState> states) =>
      _appendLines([
        for (final e in states.entries)
          logLine(e.key, e.value.time, removed: e.value.removed),
      ]);

  /// Zeilen anhängen (in einem Schreibvorgang).
  /// Entfernte Wörter, die dieses Gerät schon aus dem Wörterbuch des Systems
  /// genommen hat (Windows, seit 1.42.0) – je Entfernen eine Zeile wie im
  /// Protokoll („-Wort<Tab>Zeitpunkt“). Nicht abgeglichen: gilt je Gerät.
  /// So nimmt die App ein Wort nur einmal heraus und kämpft nicht gegen ein
  /// später im Windows-Editor wieder aufgenommenes.
  static const String forgottenFileName = 'spell_words_forgotten.txt';

  static Future<String?> _forgottenPath() async {
    final path = await SpellWords.path();
    return path == null ? null : p.join(p.dirname(path), forgottenFileName);
  }

  /// Schlüssel eines Entfernens für [readForgotten]/[markForgotten].
  static String forgetKey(String word, DateTime time) =>
      logLine(word, time, removed: true);

  /// Schon auf diesem Gerät erledigte Entfernungen (siehe [forgetKey]).
  static Future<Set<String>> readForgotten() async {
    final path = await _forgottenPath();
    if (path == null) return {};
    try {
      final file = File(path);
      if (!await file.exists()) return {};
      return {
        for (final l in const LineSplitter().convert(await file.readAsString()))
          if (l.trim().isNotEmpty) l.trim(),
      };
    } on FileSystemException {
      return {};
    }
  }

  /// Entfernungen als erledigt merken.
  static Future<void> markForgotten(Iterable<String> keys) async {
    final path = await _forgottenPath();
    if (path != null) await _appendTo(path, keys.toList());
  }

  static Future<bool> _appendLines(List<String> lines) async {
    final path = await SpellWords.path();
    return path != null && await _appendTo(path, lines);
  }

  static Future<bool> _appendTo(String path, List<String> lines) async {
    if (lines.isEmpty) return true;
    try {
      final file = File(path);
      await file.parent.create(recursive: true);
      await file.writeAsString('${lines.join('\n')}\n',
          mode: FileMode.append, flush: true);
      return true;
    } on FileSystemException catch (e) {
      debugPrint('Eigene Wörter speichern: $e');
      return false;
    }
  }

  static DateTime? _lastSync;
  static String? _syncedStamp;

  /// Abstand zwischen zwei Abgleichen ohne eigene Änderung. Die Notizen
  /// gleichen alle 15 s ab, in jedem Fenster – die Wortliste muss das nicht.
  static const Duration syncInterval = Duration(minutes: 5);

  @visibleForTesting
  static void debugResetSync() {
    _lastSync = null;
    _syncedStamp = null;
  }

  /// Ein Abgleich mit Drive. [fetchRemote] liefert, ob die Drive-Datei
  /// existiert, und ihren Inhalt (null = Download gescheitert); [upload]
  /// schreibt sie; [onLocalChanged] meldet Änderungen anderer Geräte.
  /// Läuft sofort, wenn sich hier etwas geändert hat, sonst höchstens alle
  /// [syncInterval]; false = ausgelassen oder gescheitert.
  static Future<bool> sync({
    required Future<({bool exists, String? content})> Function() fetchRemote,
    required Future<void> Function(String content) upload,
    void Function()? onLocalChanged,
    DateTime? now,
  }) async {
    final time = now ?? DateTime.now();
    final stamp = await SpellWords.stamp();
    final last = _lastSync;
    if (last != null &&
        stamp == _syncedStamp &&
        time.difference(last) < syncInterval) {
      return false;
    }
    final local = await readLog();
    final remoteFile = await fetchRemote();
    Map<String, SpellWordState>? remote;
    if (remoteFile.exists) {
      final content = remoteFile.content;
      // Download gescheitert: nichts tun, sonst überschriebe der Upload die
      // Wörter der anderen Geräte.
      if (content == null) return false;
      remote = decodeRemote(content) ?? <String, SpellWordState>{};
    }
    final plan = planSpellWordsSync(local, remote);
    if (plan.toLocal.isNotEmpty && await _applyStates(plan.toLocal)) {
      onLocalChanged?.call();
    }
    final all = plan.upload;
    if (all != null) await upload(encodeRemote(all));
    _lastSync = time;
    _syncedStamp = await SpellWords.stamp();
    return true;
  }

  /// Inhalt der Drive-Datei `spell_words.json`. `words` (die geltenden Wörter)
  /// liest auch 1.41.0; `added`/`removed` tragen die Zeitpunkte.
  static String encodeRemote(Map<String, SpellWordState> states) {
    final names = states.keys.toList()..sort();
    return jsonEncode({
      'words': [
        for (final w in names)
          if (!states[w]!.removed) w,
      ],
      'added': {
        for (final w in names)
          if (!states[w]!.removed) w: states[w]!.time.toIso8601String(),
      },
      'removed': {
        for (final w in names)
          if (states[w]!.removed) w: states[w]!.time.toIso8601String(),
      },
    });
  }

  /// Zustände aus der Drive-Datei; null = unlesbar. Eine Datei von 1.41.0
  /// hat nur `words` – deren Wörter gelten als alt aufgenommen.
  static Map<String, SpellWordState>? decodeRemote(String content) {
    try {
      final m = jsonDecode(content);
      if (m is! Map || m['words'] is! List) return null;
      final out = <String, SpellWordState>{};
      void put(String word, SpellWordState state) {
        if (!isValidWord(word)) return;
        final before = out[word];
        if (before == null || state.isNewerThan(before)) out[word] = state;
      }

      for (final w in m['words'] as List) {
        if (w is String) put(w.trim(), SpellWordState(legacyTime));
      }
      for (final key in const ['added', 'removed']) {
        final map = m[key];
        if (map is! Map) continue;
        for (final e in map.entries) {
          final time = DateTime.tryParse('${e.value}')?.toUtc();
          if (e.key is! String || time == null) continue;
          put((e.key as String).trim(),
              SpellWordState(time, removed: key == 'removed'));
        }
      }
      return out;
    } catch (_) {
      return null;
    }
  }
}

/// Zustand eines eigenen Wortes: zuletzt aufgenommen oder entfernt, wann.
@immutable
class SpellWordState {
  const SpellWordState(this.time, {this.removed = false});

  final DateTime time;
  final bool removed;

  /// Jüngere Änderung gewinnt; bei gleichem Zeitpunkt das Entfernen.
  bool isNewerThan(SpellWordState other) =>
      time.isAfter(other.time) ||
      (time.isAtSameMomentAs(other.time) && removed && !other.removed);

  @override
  bool operator ==(Object other) =>
      other is SpellWordState &&
      other.time.isAtSameMomentAs(time) &&
      other.removed == removed;

  @override
  int get hashCode => Object.hash(time.millisecondsSinceEpoch, removed);

  @override
  String toString() => '${removed ? 'entfernt' : 'aufgenommen'} $time';
}

/// Was der Abgleich der eigenen Wörter tun muss.
@immutable
class SpellWordsSyncPlan {
  const SpellWordsSyncPlan(this.toLocal, this.upload);

  /// Neuere Zustände anderer Geräte, die hier übernommen werden.
  final Map<String, SpellWordState> toLocal;

  /// Neuer Inhalt für Drive (alle Zustände) oder null = Drive ist aktuell.
  final Map<String, SpellWordState>? upload;
}

/// Je Wort gilt die jüngere Änderung. [remote] null = auf Drive gibt es noch
/// keine Datei.
SpellWordsSyncPlan planSpellWordsSync(Map<String, SpellWordState> local,
    Map<String, SpellWordState>? remote) {
  final known = remote ?? const <String, SpellWordState>{};
  final merged = <String, SpellWordState>{...known};
  final toLocal = <String, SpellWordState>{};
  var remoteOutdated = remote == null && local.isNotEmpty;
  for (final e in local.entries) {
    final r = known[e.key];
    if (r == null || e.value.isNewerThan(r)) {
      merged[e.key] = e.value;
      remoteOutdated = true;
    }
  }
  for (final e in known.entries) {
    final l = local[e.key];
    if (l == null || e.value.isNewerThan(l)) toLocal[e.key] = e.value;
  }
  return SpellWordsSyncPlan(toLocal, remoteOutdated ? merged : null);
}
