import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import '../models/note.dart';

/// Inhalt einer Sicherungsdatei.
class FileBackupData {
  final List<Note> notes;
  final List<String> folders;

  const FileBackupData({required this.notes, required this.folders});
}

/// Eine ausgewählte Sicherungsdatei: offen ([data] gesetzt) oder mit Passwort
/// verschlüsselt (dann [decrypt]).
class FileBackupSource {
  final FileBackupData? data;
  final Map<String, dynamic>? _encrypted;

  const FileBackupSource._(this.data, this._encrypted);

  /// Wirft, wenn das Passwort falsch oder die Datei beschädigt ist (beides
  /// lässt sich bei AES-GCM nicht unterscheiden).
  Future<FileBackupData> decrypt(String password) async =>
      FileBackup.decode(await FileBackup.decryptBytes(_encrypted!, password));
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
///
/// Wahlweise mit Passwort verschlüsselt (seit 1.45.0): Schlüssel per
/// PBKDF2-HMAC-SHA256, Inhalt per AES-256-GCM. Salz, Durchläufe und Nonce
/// stehen in der Datei; das Passwort wird nirgends gespeichert.
class FileBackup {
  FileBackup._();

  static const String _format = 'notizblock-backup';
  static const int _version = 1;
  static const String _encryptedFormat = 'notizblock-backup-encrypted';
  static const String _kdf = 'pbkdf2-hmac-sha256';
  static const String _cipher = 'aes-256-gcm';

  /// OWASP-Empfehlung für PBKDF2-HMAC-SHA256.
  static const int _iterations = 600000;

  /// Obergrenze beim Einlesen, damit eine manipulierte Datei die App nicht
  /// stundenlang rechnen lässt.
  static const int _maxIterations = 5000000;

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
      final json = _json(bytes);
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

  /// Dateiinhalt, bei gesetztem [password] verschlüsselt.
  static Future<Uint8List> build(List<Note> notes, List<String> folders,
      {String? password}) async {
    final plain = Uint8List.fromList(utf8.encode(encode(notes, folders)));
    if (password == null) return plain;
    return encryptBytes(plain, password);
  }

  static Future<List<int>> _crypt(
      Future<List<int>> Function(SecretKey key) body,
      String password,
      List<int> salt,
      int iterations) async {
    final key = await Pbkdf2.hmacSha256(iterations: iterations, bits: 256)
        .deriveKeyFromPassword(password: password, nonce: salt);
    return body(key);
  }

  /// Eigenes Isolate: Die Schlüsselableitung legt sonst die Anzeige lahm.
  /// Eigene Methode, damit der Abschluss nur sendbare Werte einfängt.
  static Future<List<int>> _seal(Uint8List plain, String password,
          List<int> salt, List<int> nonce, int iterations) =>
      Isolate.run(() => _crypt((key) async {
            final box = await AesGcm.with256bits()
                .encrypt(plain, secretKey: key, nonce: nonce);
            return [...box.cipherText, ...box.mac.bytes];
          }, password, salt, iterations));

  @visibleForTesting
  static Future<Uint8List> encryptBytes(Uint8List plain, String password,
      {int iterations = _iterations}) async {
    final random = Random.secure();
    List<int> bytes(int n) => [for (var i = 0; i < n; i++) random.nextInt(256)];
    final salt = bytes(16);
    final nonce = bytes(12);
    final data = await _seal(plain, password, salt, nonce, iterations);
    return Uint8List.fromList(utf8.encode(
        const JsonEncoder.withIndent('  ').convert({
      'format': _encryptedFormat,
      'version': _version,
      'kdf': _kdf,
      'iterations': iterations,
      'salt': base64.encode(salt),
      'cipher': _cipher,
      'nonce': base64.encode(nonce),
      'data': base64.encode(data),
    })));
  }

  static Future<List<int>> decryptBytes(
      Map<String, dynamic> file, String password) async {
    final iterations = file['iterations'] as int;
    final salt = base64.decode(file['salt'] as String);
    final nonce = base64.decode(file['nonce'] as String);
    final data = base64.decode(file['data'] as String);
    return Isolate.run(() => _crypt(
        (key) => AesGcm.with256bits().decrypt(
              SecretBox(data.sublist(0, data.length - 16),
                  nonce: nonce, mac: Mac(data.sublist(data.length - 16))),
              secretKey: key,
            ),
        password,
        salt,
        iterations));
  }

  /// Datei öffnen: offene Sicherung gleich lesen, verschlüsselte erkennen.
  /// Wirft [FormatException] bei fremden oder beschädigten Dateien.
  static FileBackupSource open(List<int> bytes) {
    try {
      final json = _json(bytes);
      if (json['format'] != _encryptedFormat) {
        return FileBackupSource._(decode(bytes), null);
      }
      final iterations = json['iterations'] as int;
      if (json['kdf'] != _kdf ||
          json['cipher'] != _cipher ||
          iterations < 1 ||
          iterations > _maxIterations ||
          base64.decode(json['salt'] as String).isEmpty ||
          base64.decode(json['nonce'] as String).length != 12 ||
          base64.decode(json['data'] as String).length < 16) {
        throw const FormatException('encrypted');
      }
      return FileBackupSource._(null, json);
    } on FormatException {
      rethrow;
    } catch (e) {
      throw FormatException('$e');
    }
  }

  static Map<String, dynamic> _json(List<int> bytes) {
    var text = utf8.decode(bytes);
    if (text.startsWith('\uFEFF')) text = text.substring(1);
    return jsonDecode(text) as Map<String, dynamic>;
  }

  /// „Speichern unter"-Dialog; liefert den Pfad oder null bei Abbruch.
  static Future<String?> save(Uint8List bytes) async {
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
  static Future<FileBackupSource?> pick() async {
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
    return open(file.bytes ?? await File(file.path!).readAsBytes());
  }
}
