import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import '../models/note.dart';

/// Inhalt einer Sicherungsdatei.
class FileBackupData {
  final List<Note> notes;
  final List<String> folders;

  const FileBackupData({required this.notes, required this.folders});
}

/// Was beim Einlesen einer Sicherung geschieht (siehe [FileBackup.plan]).
class FileBackupPlan {
  /// Notizen, die es auf dem Gerät nicht (mehr) gibt.
  final List<Note> added;

  /// Notizen, deren Fassung in der Datei neuer ist als die auf dem Gerät.
  final List<Note> updated;

  /// Anzahl der Notizen, bei denen die Fassung auf dem Gerät bleibt.
  final int unchanged;

  const FileBackupPlan(
      {required this.added, required this.updated, required this.unchanged});
}

/// Sicherung aller Notizen in EINE Datei, ohne Google-Konto (seit 1.44.0,
/// Wunsch aus einer Play-Bewertung).
///
/// Anders als der Export (PDF/Text/Word, siehe ExportService) lässt sich diese
/// Datei wieder einlesen: JSON mit allen Feldern der Notizen (Typ, Tabellen-/
/// Listendaten, Formatierung, Farbe, Archiv) und der Ordnerliste.
/// Unverschlüsselt – das steht auch in der Oberfläche.
class FileBackup {
  FileBackup._();

  static const String _format = 'notizblock-backup';
  static const int _version = 1;

  static bool get _isDesktop =>
      Platform.isWindows || Platform.isLinux || Platform.isMacOS;

  static String encode(List<Note> notes, List<String> folders) =>
      const JsonEncoder.withIndent('  ').convert({
        'format': _format,
        'version': _version,
        'createdAt': DateTime.now().toIso8601String(),
        'folders': folders,
        'notes': [for (final n in notes) n.toJson()],
      });

  /// Datei lesen. Wirft [FormatException], wenn sie keine Sicherung oder
  /// beschädigt ist – ganz oder gar nicht, damit nie still etwas fehlt.
  static FileBackupData decode(List<int> bytes) {
    try {
      var text = utf8.decode(bytes);
      if (text.startsWith('\uFEFF')) text = text.substring(1);
      final json = jsonDecode(text) as Map<String, dynamic>;
      if (json['format'] != _format) throw const FormatException('format');
      return FileBackupData(
        notes: [
          for (final n in json['notes'] as List)
            Note.fromJson(n as Map<String, dynamic>),
        ],
        folders: [
          for (final f in (json['folders'] as List? ?? const []))
            if (f is String && f.trim().isNotEmpty) f.trim(),
        ],
      );
    } on FormatException {
      rethrow;
    } catch (e) {
      // Falsche Typen/fehlende Felder (TypeError) genauso behandeln.
      throw FormatException('$e');
    }
  }

  /// Zusammenführen: Fehlendes ergänzen, Älteres ersetzen, Neueres auf dem
  /// Gerät behalten. Gelöscht wird nie etwas.
  static FileBackupPlan plan(List<Note> backup, List<Note> local) {
    final have = {for (final n in local) n.id: n};
    final added = <Note>[];
    final updated = <Note>[];
    var unchanged = 0;
    for (final n in {for (final b in backup) b.id: b}.values) {
      final mine = have[n.id];
      if (mine == null) {
        added.add(n);
      } else if (n.modifiedAt.isAfter(mine.modifiedAt)) {
        updated.add(n);
      } else {
        unchanged++;
      }
    }
    return FileBackupPlan(added: added, updated: updated, unchanged: unchanged);
  }

  /// Frische Änderungszeiten vergeben, Reihenfolge bleibt erhalten.
  ///
  /// Nur für Geräte mit Drive-Abgleich nötig: Der lädt nur hoch, was seit dem
  /// letzten Abgleich geändert wurde, und eine Löschung auf einem anderen Gerät
  /// wäre jünger als die alte Änderungszeit aus der Datei.
  static List<Note> restamp(List<Note> notes, DateTime now) {
    final sorted = [...notes]
      ..sort((a, b) => a.modifiedAt.compareTo(b.modifiedAt));
    return [
      for (var i = 0; i < sorted.length; i++)
        sorted[i].copyWith(modifiedAt: now.add(Duration(milliseconds: i))),
    ];
  }

  /// „Speichern unter"-Dialog; liefert den Pfad oder null bei Abbruch.
  static Future<String?> save(List<Note> notes, List<String> folders) async {
    final bytes = Uint8List.fromList(utf8.encode(encode(notes, folders)));
    final date = DateTime.now().toIso8601String().substring(0, 10);
    // Desktop: selbst schreiben, Android: SAF schreibt (wie ExportService).
    final path = await FilePicker.saveFile(
      fileName: 'Notizblock-Backup-$date.json',
      type: FileType.custom,
      allowedExtensions: const ['json'],
      bytes: _isDesktop ? null : bytes,
      lockParentWindow: true,
    );
    if (path == null || !_isDesktop) return path;
    final target = path.toLowerCase().endsWith('.json') ? path : '$path.json';
    await File(target).writeAsBytes(bytes, flush: true);
    return target;
  }

  /// Datei auswählen und lesen; null bei Abbruch.
  static Future<FileBackupData?> pick() async {
    // Android: alle Dateien anbieten. Manche Dateianbieter melden .json als
    // reinen Text o.ä., mit Filter wäre die Sicherung dann ausgegraut.
    final result = await FilePicker.pickFiles(
      type: _isDesktop ? FileType.custom : FileType.any,
      allowedExtensions: _isDesktop ? const ['json'] : null,
      withData: !_isDesktop,
      lockParentWindow: true,
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.first;
    return decode(file.bytes ?? await File(file.path!).readAsBytes());
  }
}
