import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Prozessübergreifende Sperre für den Drive-Abgleich (Desktop).
///
/// Auf Windows/Linux syncen das Hauptfenster und JEDES Notizzettel-Fenster als
/// eigener Prozess alle 15 s – über dieselbe Datenbank und denselben
/// Drive-Ordner. Ohne Absprache liefen sie gleichzeitig; Fenster, die beim
/// Anmelden zusammen starten, takten sogar fast exakt gleich. Am 2026-11-29 an
/// Andis PC gemessen (4 Notizzettel, Hauptfenster zu):
/// - **Falscher Konflikt am PC:** Prozess A holt `notes/<id>.json` (noch der
///   Handy-Stand 13:37), Prozess B lädt in derselben Sekunde die neue
///   PC-Fassung hoch und rückt die Basis vor. A vergleicht danach den alten
///   Handy-Stand mit der NEUEN Basis und hält ihn für eine Fremdänderung, die
///   die PC-Fassung übersprungen hat → „wurde auf zwei Geräten geändert“,
///   obwohl nur am PC getippt wurde.
/// - Dieselbe Fassung ging 3–4× hoch (jeder Prozess las die alte Basis, bevor
///   ein anderer sie fortschrieb) und verdrängte echte Stände aus dem
///   Versionsverlauf (30 pro Notiz).
/// - `last_remote_sync_time` sprang zwischen den Prozessen vor und zurück
///   (shared_preferences schreibt immer die ganze Datei).
///
/// Mit der Sperre gleicht immer nur EIN Prozess ab; die anderen warten und
/// finden danach meist nichts mehr zu tun. Umgesetzt als Dateisperre des
/// Betriebssystems ([RandomAccessFile.lock]) – die löst sich von selbst, wenn
/// ein Prozess abstürzt oder beendet wird, es bleiben keine Altlasten liegen.
///
/// Nur für Desktop gedacht: Auf Android laufen App und Hintergrund-Sync im
/// selben Prozess, und POSIX-Dateisperren gelten pro Prozess.
class SyncLock {
  SyncLock._();

  static const String fileName = 'sync.lock';

  /// Wie oft eine belegte Sperre erneut versucht wird.
  static const Duration pollInterval = Duration(milliseconds: 250);

  /// Länger wartet niemand. Ein Abgleich dauert normal 1–3 s; jeder
  /// Drive-Request bricht nach 30 s ab. Hängt ein Prozess trotzdem länger,
  /// lieber diesen Lauf auslassen als ewig warten.
  static const Duration maxWait = Duration(minutes: 2);

  /// Markiert in der Zone, dass dieser Ablauf die Sperre schon hält – ein
  /// verschachtelter Aufruf (z.B. Wiederholung nach Token-Fehler) darf dann
  /// nicht auf sich selbst warten.
  static final Object _heldKey = Object();

  /// Führt [body] unter der Sperre aus.
  ///
  /// Kommt die Sperre nicht innerhalb von [wait] (Standard [maxWait]) frei,
  /// wird [body] NICHT ausgeführt und `null` geliefert. Lässt sich die
  /// Sperrdatei gar nicht öffnen, läuft [body] ohne Sperre – lieber wie bisher
  /// abgleichen als gar nicht.
  static Future<T?> run<T>(
    Future<T> Function() body, {
    File? lockFile,
    Duration? wait,
  }) async {
    if (Zone.current[_heldKey] == true) return body();

    RandomAccessFile raf;
    try {
      final file = lockFile ?? await _defaultFile();
      raf = await file.open(mode: FileMode.append);
    } catch (e) {
      debugPrint('Sync-Sperre nicht verfügbar, gleiche ohne ab: $e');
      return body();
    }

    final deadline = DateTime.now().add(wait ?? maxWait);
    while (true) {
      try {
        await raf.lock(FileLock.exclusive);
        break;
      } on FileSystemException {
        if (DateTime.now().isAfter(deadline)) {
          await raf.close();
          debugPrint('Sync-Sperre belegt – Abgleich ausgelassen');
          return null;
        }
        await Future<void>.delayed(pollInterval);
      }
    }

    try {
      return await runZoned(body, zoneValues: {_heldKey: true});
    } finally {
      try {
        await raf.unlock();
      } catch (_) {}
      await raf.close();
    }
  }

  static Future<File> _defaultFile() async {
    final dir = await getApplicationSupportDirectory();
    return File(p.join(dir.path, fileName));
  }
}
