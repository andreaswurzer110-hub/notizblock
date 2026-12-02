import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Datumsangaben laufen über `lib/utils/date_display.dart` (App-Sprache).
/// Bis 1.37.1 zeigten Einkaufsliste und Autopool die Zeit oben fest deutsch
/// („2.12. 09:21“), auch in einer englischen App – gefunden bei den
/// englischen Play-Bildern (2026-12-02).
void main() {
  test('kein fest deutsches DateFormat außerhalb von date_display.dart', () {
    final fest = RegExp(r"DateFormat(\.\w+)?\([^)]*'de'");
    final treffer = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final pfad = f.path.replaceAll('\\', '/');
      if (pfad.endsWith('utils/date_display.dart')) continue;
      final zeilen = f.readAsLinesSync();
      for (var i = 0; i < zeilen.length; i++) {
        // Aufruf kann über zwei Zeilen gehen
        final s = zeilen[i] + (i + 1 < zeilen.length ? zeilen[i + 1] : '');
        if (fest.hasMatch(s)) treffer.add('$pfad:${i + 1}');
      }
    }
    expect(treffer, isEmpty);
  });
}
