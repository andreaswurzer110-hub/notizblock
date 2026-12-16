/// Rückgängig/Wiederholen einer offenen Notiz (Editor und Notizzettel).
///
/// Seit 1.40.2 – Andi: „der Button oben sollte einfach das letzte Wort retour
/// machen, am besten sollte da relativ viel retour möglich sein“. Vorher
/// entstand ein Schritt nur bei einer Tipp-Pause (in einem Zug getippt war ein
/// ganzer Absatz EIN Schritt), höchstens 50 Schritte.
///
/// Jetzt:
/// * ein getipptes Wort samt folgendem Leerzeichen/Zeilenumbruch ist ein
///   Schritt;
/// * Löschen (Rücktaste/Entf) ist ein Schritt bis zum nächsten Tippen;
/// * Einfügen, Ausschneiden, Markiertes ersetzen und Formatieren sind je ein
///   eigener Schritt;
/// * eine Tipp-Pause beendet einen Schritt ebenfalls ([commit], der Aufrufer
///   stellt den Zeitgeber);
/// * bis zu [maxSteps] Schritte, solange alle Stände zusammen höchstens
///   [maxSize] groß sind (dann fallen die ältesten weg).
library;

import 'package:flutter/services.dart' show TextSelection;

/// Schreibmarke nach Rückgängig/Wiederholen: hinter der geänderten Stelle
/// wie im Windows-Editor (vorher immer am Textende). Ist der Text gleich
/// geblieben, bleibt sie, wo sie war.
TextSelection caretAfterChange(String from, String to, TextSelection old) {
  if (from == to) {
    if (!old.isValid) return const TextSelection.collapsed(offset: 0);
    return old.copyWith(
      baseOffset: old.baseOffset.clamp(0, to.length),
      extentOffset: old.extentOffset.clamp(0, to.length),
    );
  }
  final shortest = from.length < to.length ? from.length : to.length;
  var prefix = 0;
  while (prefix < shortest &&
      from.codeUnitAt(prefix) == to.codeUnitAt(prefix)) {
    prefix++;
  }
  var suffix = 0;
  while (suffix < shortest - prefix &&
      from.codeUnitAt(from.length - 1 - suffix) ==
          to.codeUnitAt(to.length - 1 - suffix)) {
    suffix++;
  }
  return TextSelection.collapsed(offset: to.length - suffix);
}

/// Art einer Textänderung – bestimmt, wo ein Rückgängig-Schritt endet.
enum EditKind {
  /// Ein Zeichen getippt (mitten im Wort oder nach einem Leerzeichen).
  typed,

  /// Leerzeichen oder Zeilenumbruch direkt nach einem Wort: Wort fertig.
  wordEnd,

  /// Ein Zeichen gelöscht (Rücktaste/Entf).
  deleted,

  /// Alles andere: Einfügen, Ausschneiden, Markiertes ersetzen, Formatieren.
  other,
}

// Leerraum, der ein Wort beendet: Leerzeichen, Tab, LF, CR, geschütztes
// Leerzeichen, ideografisches Leerzeichen.
bool _isSpace(int c) =>
    c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D || c == 0xA0 || c == 0x3000;

/// Ordnet die Änderung von [before] zu [after] ein (siehe [EditKind]).
EditKind classifyEdit(String before, String after) {
  final diff = after.length - before.length;
  if (diff != 1 && diff != -1) return EditKind.other;
  final longer = diff == 1 ? after : before;
  final shorter = diff == 1 ? before : after;
  var i = 0;
  while (i < shorter.length &&
      shorter.codeUnitAt(i) == longer.codeUnitAt(i)) {
    i++;
  }
  // Genau ein Zeichen an Stelle i mehr bzw. weniger, der Rest gleich?
  if (longer.substring(i + 1) != shorter.substring(i)) return EditKind.other;
  if (diff == -1) return EditKind.deleted;
  if (_isSpace(after.codeUnitAt(i)) &&
      i > 0 &&
      !_isSpace(after.codeUnitAt(i - 1))) {
    return EditKind.wordEnd;
  }
  return EditKind.typed;
}

/// Verlauf der Stände einer Notiz. [T] braucht ein inhaltliches `==`.
class EditHistory<T> {
  EditHistory(
    T initial, {
    this.maxSteps = 1000,
    this.maxSize = 2000000,
    int Function(T state)? sizeOf,
  })  : _checkpoint = initial,
        _last = initial,
        _sizeOf = sizeOf ?? ((_) => 1);

  /// Höchstens so viele Schritte zurück.
  final int maxSteps;

  /// Höchstens so groß dürfen alle gemerkten Stände zusammen sein (in
  /// [sizeOf]-Einheiten, bei Text: Zeichen).
  final int maxSize;

  final int Function(T state) _sizeOf;
  final List<T> _undo = [];
  final List<T> _redo = [];
  int _undoSize = 0;

  // Stand beim letzten abgeschlossenen Schritt.
  T _checkpoint;
  // Stand nach der letzten Änderung.
  T _last;
  // Laufende Eingabe: Tippen oder Löschen, in welchem Feld.
  EditKind? _run;
  Object? _runField;

  /// Stand nach der letzten gemeldeten Änderung.
  T get last => _last;

  /// Anzahl der gemerkten Schritte (für Tests).
  int get undoSteps => _undo.length;

  bool canUndo(T current) => _undo.isNotEmpty || current != _checkpoint;

  bool get canRedo => _redo.isNotEmpty;

  /// Nach jeder eigenen Änderung: [now] ist der neue Stand, [kind] die Art
  /// (null = unbekannt, dann zählt nur die Pause), [field] das geänderte Feld
  /// (ein Feldwechsel beendet den Schritt).
  void changed(T now, {EditKind? kind, Object? field}) {
    if (now == _last) return;
    _redo.clear();
    if (kind == EditKind.other) {
      // Eigener Schritt: Stand davor und danach abschließen.
      _commit(_last);
      _commit(now);
      _run = null;
      _runField = field;
    } else if (kind != null) {
      final run = kind == EditKind.deleted ? EditKind.deleted : EditKind.typed;
      if ((_run != null && _run != run) ||
          (_runField != null && field != _runField)) {
        _commit(_last);
      }
      _run = run;
      _runField = field;
      if (kind == EditKind.wordEnd) _commit(now);
    }
    _last = now;
  }

  /// Tipp-Pause: den Stand nach der letzten Änderung als Schritt abschließen.
  void commit() {
    _commit(_last);
    _run = null;
  }

  /// Letzten Schritt zurücknehmen; liefert den Stand, der jetzt gelten soll
  /// (null = nichts mehr zurückzunehmen). [current] = Stand in den Feldern.
  T? undo(T current) {
    final T target;
    if (current != _checkpoint) {
      // Noch nicht abgeschlossene Eingabe zuerst.
      _redo.add(current);
      target = _checkpoint;
    } else if (_undo.isNotEmpty) {
      _redo.add(_checkpoint);
      target = _undo.removeLast();
      _undoSize -= _sizeOf(target);
      _checkpoint = target;
    } else {
      return null;
    }
    _last = target;
    _run = null;
    _runField = null;
    return target;
  }

  /// Zurückgenommenen Schritt wiederherstellen (null = keiner da).
  T? redo() {
    if (_redo.isEmpty) return null;
    final target = _redo.removeLast();
    _push(_checkpoint);
    _checkpoint = target;
    _last = target;
    _run = null;
    _runField = null;
    return target;
  }

  /// Fremder Stand (anderes Gerät, anderes Fenster) wurde übernommen: der
  /// bisherige Verlauf passt nicht mehr dazu und fällt weg – Rückgängig soll
  /// nie die Änderung eines anderen Geräts still zurücknehmen.
  void reset(T now) {
    _undo.clear();
    _redo.clear();
    _undoSize = 0;
    _checkpoint = now;
    _last = now;
    _run = null;
    _runField = null;
  }

  void _commit(T state) {
    if (state == _checkpoint) return;
    _push(_checkpoint);
    _checkpoint = state;
  }

  void _push(T state) {
    _undo.add(state);
    _undoSize += _sizeOf(state);
    while (_undo.length > maxSteps || (_undoSize > maxSize && _undo.length > 1)) {
      _undoSize -= _sizeOf(_undo.removeAt(0));
    }
  }
}
