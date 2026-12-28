import 'dart:math';

import '../services/google_drive_service.dart';

/// Was die Liste „Frühere Versionen“ an den Ständen kennzeichnet.
/// Alle Angaben sind Positionen in der übergebenen Liste.
class VersionMarks {
  /// Der Stand, den die Notiz gerade zeigt; `null` = (noch) nicht im Verlauf.
  final int? current;

  /// Überschriebene Fassungen: auf einem anderen Gerät entstanden und nicht in
  /// den aktuellen Stand eingeflossen.
  final Set<int> diverged;

  /// Letzter gemeinsamer Stand vor einer Abweichung.
  final Set<int> common;

  const VersionMarks({
    this.current,
    this.diverged = const {},
    this.common = const {},
  });
}

/// Findet heraus, welcher Stand aktuell ist und wo Geräte auseinandergelaufen
/// sind.
///
/// Jede Fassung nennt die, auf der sie aufsetzt ([NoteVersion.basedOn]). Von der
/// aktuellen ([current], ihr `modifiedAt`) rückwärts ergibt das eine Kette. Eine
/// Fassung, die von dieser Kette abzweigt, ist nicht eingeflossen – die Stelle
/// der Abzweigung ist der letzte gemeinsame Stand. Lässt sich das nicht belegen
/// (Snapshots vor 1.46.0 nennen keine Basis), wird nichts gekennzeichnet statt
/// falsch gekennzeichnet.
///
/// [currentBase]: Basis der aktuellen Fassung laut Datenbank, für den Fall, dass
/// sie noch nicht hochgeladen ist und deshalb nicht im Verlauf steht.
VersionMarks markVersions(
  List<NoteVersion> versions, {
  required String current,
  String? currentBase,
}) {
  final parent = <String, String>{};
  final device = <String, String>{};
  for (final v in versions) {
    final id = v.version;
    if (id == null) continue;
    final base = v.basedOn;
    if (base != null && base != id) parent.putIfAbsent(id, () => base);
    if (v.device.isNotEmpty) device.putIfAbsent(id, () => v.device);
  }
  if (currentBase != null && currentBase != current) {
    parent.putIfAbsent(current, () => currentBase);
  }

  // Aktuelle Fassung und ihre Vorgänger, neueste zuerst.
  final chain = <String>[];
  for (String? id = current; id != null && !chain.contains(id);) {
    chain.add(id);
    id = parent[id];
  }

  // Abgezweigte Fassung -> Stelle in der Kette, an der sie abzweigt.
  final branchedAt = <String, int>{};
  for (final v in versions) {
    final id = v.version;
    if (id == null || v.deleted || chain.contains(id)) continue;
    final seen = <String>{};
    String? at = id;
    while (at != null && !chain.contains(at) && seen.add(at)) {
      at = parent[at];
    }
    final index = at == null ? -1 : chain.indexOf(at);
    // -1: Herkunft unbekannt. 0: setzt auf dem aktuellen Stand auf, ist also
    // bloß neuer und noch nicht geholt.
    if (index <= 0) continue;
    // Vom selben Gerät übergangen wie bei der Konflikt-Erkennung
    // (`isSkippedChange`): dort hat niemand etwas Fremdes überschrieben.
    final winner = device[chain[index - 1]];
    if (winner != null && winner == device[id]) continue;
    branchedAt[id] = index;
  }
  // Nur das Ende eines Zweigs zählt; seine Zwischenstände stecken darin.
  final inner = {for (final id in branchedAt.keys) parent[id]};
  branchedAt.removeWhere((id, _) => inner.contains(id));

  final positions = <String, int>{};
  for (var i = 0; i < versions.length; i++) {
    final id = versions[i].version;
    if (id != null && !versions[i].deleted) positions.putIfAbsent(id, () => i);
  }
  Set<int> positionsOf(Iterable<String> ids) =>
      ids.map((id) => positions[id]).whereType<int>().toSet();

  return VersionMarks(
    current: positions[current],
    diverged: positionsOf(branchedAt.keys),
    common: positionsOf(branchedAt.values.map((i) => chain[i])),
  );
}

enum DiffKind {
  /// Steht in beiden Fassungen.
  same,

  /// Nur in der angesehenen früheren Version.
  onlyVersion,

  /// Nur in der aktuellen Notiz.
  onlyCurrent,
}

/// Zusammenhängende Zeilen gleicher Art.
class DiffBlock {
  final DiffKind kind;
  final String text;
  const DiffBlock(this.kind, this.text);

  @override
  bool operator ==(Object other) =>
      other is DiffBlock && other.kind == kind && other.text == text;
  @override
  int get hashCode => Object.hash(kind, text);
  @override
  String toString() => '${kind.name}: $text';
}

/// Ab dieser Tabellengröße (Zeilen × Zeilen) wird nicht mehr genau verglichen:
/// Der geänderte Teil gilt dann als ganz verschieden.
const int _maxCells = 1000000;

/// Zeilenweiser Vergleich einer früheren [version] mit der [current]en Fassung.
/// Leerraum am Zeilenende zählt nicht als Unterschied.
List<DiffBlock> diffText(String version, String current) {
  final a = version.isEmpty ? const <String>[] : version.split('\n');
  final b = current.isEmpty ? const <String>[] : current.split('\n');
  bool eq(int i, int j) => a[i].trimRight() == b[j].trimRight();

  final blocks = <DiffBlock>[];
  final lines = <String>[];
  DiffKind? kind;
  void flush() {
    if (kind != null) blocks.add(DiffBlock(kind!, lines.join('\n')));
    lines.clear();
  }

  void add(DiffKind k, String line) {
    if (k != kind) {
      flush();
      kind = k;
    }
    lines.add(line);
  }

  // Gleicher Anfang und gleiches Ende bleiben außen vor.
  var start = 0;
  while (start < a.length && start < b.length && eq(start, start)) {
    start++;
  }
  var endA = a.length, endB = b.length;
  while (endA > start && endB > start && eq(endA - 1, endB - 1)) {
    endA--;
    endB--;
  }

  for (var i = 0; i < start; i++) {
    add(DiffKind.same, a[i]);
  }

  final n = endA - start, m = endB - start;
  var i = 0, j = 0;
  if (n > 0 && m > 0 && n * m <= _maxCells) {
    // Längste gemeinsame Zeilenfolge, von hinten aufgebaut.
    final lcs = List.generate(n + 1, (_) => List.filled(m + 1, 0));
    for (var x = n - 1; x >= 0; x--) {
      for (var y = m - 1; y >= 0; y--) {
        lcs[x][y] = eq(start + x, start + y)
            ? lcs[x + 1][y + 1] + 1
            : max(lcs[x + 1][y], lcs[x][y + 1]);
      }
    }
    // Innerhalb einer Änderung erst die Version, dann die aktuelle Notiz –
    // sonst wechseln sich die Kästen Zeile für Zeile ab.
    final pendingCurrent = <String>[];
    void flushCurrent() {
      for (final l in pendingCurrent) {
        add(DiffKind.onlyCurrent, l);
      }
      pendingCurrent.clear();
    }

    while (i < n && j < m) {
      if (eq(start + i, start + j)) {
        flushCurrent();
        add(DiffKind.same, a[start + i]);
        i++;
        j++;
      } else if (lcs[i + 1][j] >= lcs[i][j + 1]) {
        add(DiffKind.onlyVersion, a[start + i++]);
      } else {
        pendingCurrent.add(b[start + j++]);
      }
    }
    while (i < n) {
      add(DiffKind.onlyVersion, a[start + i++]);
    }
    flushCurrent();
  }
  while (i < n) {
    add(DiffKind.onlyVersion, a[start + i++]);
  }
  while (j < m) {
    add(DiffKind.onlyCurrent, b[start + j++]);
  }

  for (var k = endA; k < a.length; k++) {
    add(DiffKind.same, a[k]);
  }
  flush();
  return blocks;
}
