import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:notizblock/services/sync_lock.dart';

/// Nie zwei Abgleiche gleichzeitig (Desktop: jedes Notizzettel-Fenster ist ein
/// eigener Prozess). Liefen sie parallel, meldete der PC Konflikte, obwohl nur
/// an ihm getippt wurde, und lud dieselbe Fassung mehrfach hoch – siehe
/// `SyncLock` und `docs/archiv/stolpersteine.md`.
///
/// Unter Windows gilt eine Dateisperre pro Datei-Handle, deshalb lässt sich
/// „zweiter Prozess“ hier mit einem zweiten Handle im selben Prozess
/// nachstellen. POSIX-Sperren (Linux) gelten pro Prozess – dort nicht prüfbar.
void main() {
  final windowsOnly = Platform.isWindows
      ? false
      : 'POSIX-Dateisperren gelten pro Prozess, im selben Prozess nicht prüfbar';

  late Directory dir;
  late File lockFile;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('sync_lock_test');
    lockFile = File('${dir.path}${Platform.pathSeparator}sync.lock');
  });

  tearDown(() async {
    await dir.delete(recursive: true);
  });

  test('zweiter Abgleich wartet, bis der erste fertig ist', () async {
    final log = <String>[];
    final firstMayFinish = Completer<void>();

    final first = SyncLock.run(() async {
      log.add('A an');
      await firstMayFinish.future;
      log.add('A fertig');
      return 'A';
    }, lockFile: lockFile);
    // A soll die Sperre sicher zuerst haben.
    await Future<void>.delayed(const Duration(milliseconds: 100));

    final second = SyncLock.run(() async {
      log.add('B an');
      return 'B';
    }, lockFile: lockFile);

    await Future<void>.delayed(const Duration(milliseconds: 700));
    expect(log, ['A an'], reason: 'B darf nicht neben A laufen');

    firstMayFinish.complete();
    expect(await first, 'A');
    expect(await second, 'B');
    expect(log, ['A an', 'A fertig', 'B an']);
  }, skip: windowsOnly);

  test('Sperre bleibt belegt -> Lauf wird ausgelassen statt ewig zu warten',
      () async {
    final other = await lockFile.open(mode: FileMode.append);
    await other.lock(FileLock.exclusive);
    var ran = false;
    try {
      final result = await SyncLock.run(() async {
        ran = true;
        return 1;
      }, lockFile: lockFile, wait: const Duration(milliseconds: 400));
      expect(result, isNull);
      expect(ran, isFalse);
    } finally {
      await other.unlock();
      await other.close();
    }
  }, skip: windowsOnly);

  test('Sperre wird auch nach einem Fehler wieder frei', () async {
    await expectLater(
      SyncLock.run<int>(() async => throw StateError('Netz weg'),
          lockFile: lockFile),
      throwsStateError,
    );
    final again = await SyncLock.run(() async => 2,
        lockFile: lockFile, wait: const Duration(milliseconds: 400));
    expect(again, 2);
  });

  test('verschachtelter Aufruf wartet nicht auf sich selbst', () async {
    final result = await SyncLock.run(
      () => SyncLock.run(() async => 42,
          lockFile: lockFile, wait: const Duration(milliseconds: 400)),
      lockFile: lockFile,
    );
    expect(result, 42);
  });
}
