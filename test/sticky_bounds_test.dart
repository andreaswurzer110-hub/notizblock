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
  // beschäftigt, blieb der Zettel auf der Runner-Größe 1280×720 und genau die
  // wurde gespeichert → bei jedem weiteren Start wieder groß.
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
      // Auch ohne gespeicherte Lage (neu angeheftet, Standardgröße).
      expect(
          StickyNoteService.pruefeStartLage(StickyNoteService.linuxRunnerSize,
              StickyNoteService.defaultStickySize, kurz),
          StartLage.nachsetzen);
    });

    test('war 1280×720 selbst gewählt → passt sofort', () {
      expect(
          StickyNoteService.pruefeStartLage(StickyNoteService.linuxRunnerSize,
              StickyNoteService.linuxRunnerSize, kurz),
          StartLage.passt);
    });

    test('andere Größe (Bildschirm kleiner, selbst gezogen) → übernehmen', () {
      expect(StickyNoteService.pruefeStartLage(const Size(380, 563), ziel, kurz),
          StartLage.anders);
    });

    test('nach 2 Minuten wird nicht mehr nachgesetzt', () {
      expect(
          StickyNoteService.pruefeStartLage(StickyNoteService.linuxRunnerSize,
              ziel, const Duration(minutes: 2)),
          StartLage.anders);
    });
  });
}
