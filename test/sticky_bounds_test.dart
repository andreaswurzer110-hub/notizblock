import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:notizblock/services/sticky_note_service.dart';

/// Regressionsschutz für „Widget öffnet sich nicht mehr" (1.29.2):
/// Der 2-Sekunden-Poll hat die Fensterlage eines MINIMIERTEN Fensters
/// gespeichert. Windows meldet dafür -32000/-32000 in Titelleisten-Größe →
/// das Widget ging danach bei jedem Start unsichtbar außerhalb des Bildschirms
/// auf und war auch durch neues Anheften nicht zurückzuholen.
void main() {
  test('normale Fensterlagen werden akzeptiert', () {
    expect(
      StickyNoteService.isPlausibleBounds(const Rect.fromLTWH(76, 187, 362, 572)),
      isTrue,
    );
    // Zweiter Monitor links vom Hauptmonitor = negative X-Werte, völlig normal.
    expect(
      StickyNoteService.isPlausibleBounds(
          const Rect.fromLTWH(-1349, 19, 320, 827)),
      isTrue,
    );
  });

  test('minimiertes Fenster (Windows-Platzhalterlage) wird verworfen', () {
    expect(
      StickyNoteService.isPlausibleBounds(
          const Rect.fromLTWH(-32000, -32000, 160, 39)),
      isFalse,
    );
  });

  test('entartete Größen werden verworfen', () {
    expect(StickyNoteService.isPlausibleBounds(const Rect.fromLTWH(100, 100, 0, 0)),
        isFalse);
    expect(
        StickyNoteService.isPlausibleBounds(const Rect.fromLTWH(100, 100, 80, 400)),
        isFalse);
    expect(
        StickyNoteService.isPlausibleBounds(const Rect.fromLTWH(100, 100, 400, 40)),
        isFalse);
  });

  test('NaN/Unendlich werden verworfen', () {
    expect(
      StickyNoteService.isPlausibleBounds(
          Rect.fromLTWH(double.nan, 10, 300, 300)),
      isFalse,
    );
    expect(
      StickyNoteService.isPlausibleBounds(
          Rect.fromLTWH(10, 10, double.infinity, 300)),
      isFalse,
    );
  });

  // Linux (bis 1.37.2 real auf Zorin): War der Fenstermanager beim Start
  // beschäftigt, blieb der Zettel auf der Runner-Größe (damals 1280×720) und
  // genau die wurde gespeichert → bei jedem weiteren Start wieder groß.
  group('Startlage (Linux)', () {
    const ziel = Size(380, 600);
    const kurz = Duration(seconds: 3);

    test('angeforderte Größe erreicht → passt (auch ±2 px)', () {
      expect(StickyNoteService.pruefeStartLage(ziel, ziel, kurz),
          StartLage.passt);
      expect(StickyNoteService.pruefeStartLage(const Size(381, 598), ziel, kurz),
          StartLage.passt);
    });

    test('noch Runner-Größe → nachsetzen, nicht speichern', () {
      expect(
          StickyNoteService.pruefeStartLage(
              StickyNoteService.linuxRunnerSize, ziel, kurz),
          StartLage.nachsetzen);
    });

    test('Runner-Größe selbst gewählt (= Standardgröße) → passt sofort', () {
      expect(
          StickyNoteService.pruefeStartLage(StickyNoteService.linuxRunnerSize,
              StickyNoteService.defaultStickySize, kurz),
          StartLage.passt);
      expect(
          StickyNoteService.pruefeStartLage(StickyNoteService.linuxRunnerSize,
              StickyNoteService.linuxRunnerSize, kurz),
          StartLage.passt);
    });

    test('andere Größe (Bildschirm kleiner, selbst gezogen) → übernehmen', () {
      expect(StickyNoteService.pruefeStartLage(const Size(380, 563), ziel, kurz),
          StartLage.anders);
    });

    // 1.38.0 in Andis Zorin-VM (1024×768): Die 1280×720 der Vorlage schnitt
    // Mutter auf 1024×720 zu, das galt als „anders“ und wurde gespeichert. Der
    // Runner legt Zettel deshalb klein an – die Zahl dort muss passen.
    test('Runner legt Zettel mit linuxRunnerSize an (kleiner als jeder '
        'Bildschirm)', () {
      final runner =
          File('linux/runner/my_application.cc').readAsStringSync();
      final w = StickyNoteService.linuxRunnerSize.width.toInt();
      final h = StickyNoteService.linuxRunnerSize.height.toInt();
      expect(runner, contains('gtk_window_set_default_size(window, $w, $h);'));
      expect(w, lessThanOrEqualTo(640));
      expect(h, lessThanOrEqualTo(480));
    });

    test('nach 2 Minuten wird nicht mehr nachgesetzt', () {
      expect(
          StickyNoteService.pruefeStartLage(StickyNoteService.linuxRunnerSize,
              ziel, const Duration(minutes: 2)),
          StartLage.anders);
    });
  });
}
