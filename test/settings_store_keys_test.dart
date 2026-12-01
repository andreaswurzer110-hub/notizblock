import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Am Handy liest `SettingsStore` nur die Keys aus `_managedKeys` aus
/// shared_preferences. Fehlt dort ein Key, ist die Einstellung nach jedem
/// App-Neustart weg – unter Windows (Datei statt shared_preferences) merkt
/// man davon nichts, deshalb prüft dieser Test den Quelltext: Jeder Key aus
/// SettingsProvider muss in der Liste stehen. (Gefunden 2026-12-01 im
/// Emulator: Schalter „Textformatierung“ war nach dem Neustart aus.)
void main() {
  test('jeder Einstellungs-Key wird am Handy auch gelesen', () {
    final provider =
        File('lib/providers/settings_provider.dart').readAsStringSync();
    final store = File('lib/services/settings_store.dart').readAsStringSync();
    final listStart = store.indexOf('_managedKeys = [');
    final listEnd = store.indexOf('];', listStart);
    final managed = store.substring(listStart, listEnd);

    final keys = RegExp(r"static const String \w*[kK]ey = '([^']+)'")
        .allMatches(provider)
        .map((m) => m.group(1)!)
        .toList();
    expect(keys, contains('text_formatting'));
    expect(keys.length, greaterThanOrEqualTo(8));
    for (final key in keys) {
      expect(managed, contains("'$key'"), reason: key);
    }
  });
}
