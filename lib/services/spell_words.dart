import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Eigene Wörter der Rechtschreibprüfung („Zum Wörterbuch hinzufügen“): eine
/// Datei `spell_words.txt` im App-Ordner, ein Wort je Zeile. Alle Fenster
/// (Hauptfenster, Notizzettel) teilen sie sich; seit 1.41.0 gleicht der
/// Abgleich sie über Google Drive mit allen Geräten ab (`spell_words.json`),
/// damit ein Wort nur einmal aufgenommen werden muss. Andi: „wäre noch gut
/// wenn sich das Wörterbuch auch über drive synct das ich das wort nur einmal
/// hinzufügen muss“.
///
/// Die Liste wächst nur (es gibt kein Entfernen): Abgleich = Vereinigung.
/// Geschrieben wird nur angehängt, nie neu geschrieben – so geht kein Wort
/// verloren, das ein anderes Fenster gleichzeitig aufnimmt.
class SpellWords {
  SpellWords._();

  static const String fileName = 'spell_words.txt';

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

  static Set<String> parse(String text) => {
        for (final line in const LineSplitter().convert(text))
          if (line.trim().isNotEmpty) line.trim(),
      };

  static Future<Set<String>> read() async {
    final path = await SpellWords.path();
    if (path == null) return <String>{};
    try {
      final file = File(path);
      if (!await file.exists()) return <String>{};
      return parse(await file.readAsString());
    } on FileSystemException catch (e) {
      debugPrint('Eigene Wörter lesen: $e');
      return <String>{};
    }
  }

  /// Wörter anhängen (in einem Schreibvorgang). false = nicht gespeichert.
  static Future<bool> append(Iterable<String> words) async {
    final list = [
      for (final w in words)
        if (w.trim().isNotEmpty && !w.contains('\n')) w.trim(),
    ];
    if (list.isEmpty) return true;
    final path = await SpellWords.path();
    if (path == null) return false;
    try {
      final file = File(path);
      await file.parent.create(recursive: true);
      await file.writeAsString('${list.join('\n')}\n',
          mode: FileMode.append, flush: true);
      return true;
    } on FileSystemException catch (e) {
      debugPrint('Eigene Wörter speichern: $e');
      return false;
    }
  }

  static DateTime? _lastSync;
  static DateTime? _syncedStamp;

  /// Abstand zwischen zwei Abgleichen ohne neues eigenes Wort. Die Notizen
  /// gleichen alle 15 s ab, in jedem Fenster – die Wortliste muss das nicht.
  static const Duration syncInterval = Duration(minutes: 5);

  @visibleForTesting
  static void debugResetSync() {
    _lastSync = null;
    _syncedStamp = null;
  }

  static Future<DateTime?> _stamp() async {
    final path = await SpellWords.path();
    if (path == null) return null;
    try {
      final file = File(path);
      return await file.exists() ? await file.lastModified() : null;
    } on FileSystemException {
      return null;
    }
  }

  /// Ein Abgleich mit Drive. [fetchRemote] liefert, ob die Drive-Datei
  /// existiert, und ihren Inhalt (null = Download gescheitert); [upload]
  /// schreibt sie; [onLocalChanged] meldet neue Wörter von anderen Geräten.
  /// Läuft sofort, wenn hier ein Wort dazukam, sonst höchstens alle
  /// [syncInterval]; false = ausgelassen oder gescheitert.
  static Future<bool> sync({
    required Future<({bool exists, String? content})> Function() fetchRemote,
    required Future<void> Function(String content) upload,
    void Function()? onLocalChanged,
    DateTime? now,
  }) async {
    final time = now ?? DateTime.now();
    final stamp = await _stamp();
    final last = _lastSync;
    if (last != null &&
        stamp == _syncedStamp &&
        time.difference(last) < syncInterval) {
      return false;
    }
    final local = await read();
    final remoteFile = await fetchRemote();
    Set<String>? remote;
    if (remoteFile.exists) {
      final content = remoteFile.content;
      // Download gescheitert: nichts tun, sonst überschriebe der Upload die
      // Wörter der anderen Geräte.
      if (content == null) return false;
      remote = decodeRemote(content) ?? <String>{};
    }
    final plan = planSpellWordsSync(local, remote);
    if (plan.toLocal.isNotEmpty && await append(plan.toLocal)) {
      onLocalChanged?.call();
    }
    final all = plan.upload;
    if (all != null) await upload(encodeRemote(all));
    _lastSync = time;
    _syncedStamp = await _stamp();
    return true;
  }

  /// Inhalt der Drive-Datei `spell_words.json`.
  static String encodeRemote(Iterable<String> words) =>
      jsonEncode({'words': (words.toSet().toList()..sort())});

  /// Wörter aus der Drive-Datei; null = unlesbar.
  static Set<String>? decodeRemote(String content) {
    try {
      final m = jsonDecode(content);
      if (m is! Map || m['words'] is! List) return null;
      return {
        for (final w in m['words'] as List)
          if (w is String && w.trim().isNotEmpty && !w.contains('\n'))
            w.trim(),
      };
    } catch (_) {
      return null;
    }
  }
}

/// Was der Abgleich der eigenen Wörter tun muss.
@immutable
class SpellWordsSyncPlan {
  const SpellWordsSyncPlan(this.toLocal, this.upload);

  /// Wörter anderer Geräte, die hier noch fehlen.
  final Set<String> toLocal;

  /// Neuer Inhalt für Drive (alle Wörter) oder null = Drive ist aktuell.
  final Set<String>? upload;
}

/// Vereinigung beider Listen. [remote] null = auf Drive gibt es noch keine
/// Datei.
SpellWordsSyncPlan planSpellWordsSync(Set<String> local, Set<String>? remote) {
  final known = remote ?? const <String>{};
  final toLocal = known.difference(local);
  final missingRemote = local.difference(known);
  return SpellWordsSyncPlan(
    toLocal,
    missingRemote.isEmpty ? null : {...known, ...local},
  );
}
