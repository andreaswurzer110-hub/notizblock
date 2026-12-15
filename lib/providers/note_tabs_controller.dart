import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/note.dart';
import '../services/database_service.dart';

/// Ein offener Tab im Tab-Modus (Windows/Linux, seit 1.38.0).
class NoteTab {
  NoteTab._(this.uid, this.note, this.type, {this.isFresh = false});

  /// Fester Schlüssel für den Editor dieses Tabs (bleibt beim Speichern einer
  /// neuen Notiz gleich, damit Schreibmarke und Rückgängig erhalten bleiben).
  final int uid;

  /// Die Notiz des Tabs; null, solange eine neue Notiz noch nicht gespeichert
  /// ist. Nach dem ersten Speichern setzt der Editor sie über
  /// [NoteTabsController.noteCreated].
  Note? note;

  /// Notiz-Typ (`text`/`autopool`/`shopping`) – bestimmt den Editor.
  final String type;

  /// Über „+“ neu angelegt: Schreibmarke beim ersten Anzeigen gleich in den
  /// Text (wie im Windows-Editor).
  final bool isFresh;

  /// Editor erst bauen, wenn der Tab einmal sichtbar war. Wiederhergestellte
  /// Tabs kosten beim Start so nichts und gleichen nicht alle auf einmal ab.
  bool built = false;

  /// Die Notiz war schon einmal in der Notizliste – erst dann heißt „fehlt“,
  /// dass sie woanders archiviert oder gelöscht wurde (und nicht, dass die
  /// Liste beim Start noch lädt).
  bool seenInList = false;

  bool _closing = false;

  /// Fokus des Tabs: merkt sich das zuletzt bearbeitete Feld, damit die
  /// Schreibmarke beim Zurückwechseln wieder dort steht.
  final FocusScopeNode focus = FocusScopeNode(debugLabel: 'Notiz-Tab');

  /// Vom Editor gesetzt: speichert anstehende Änderungen sofort (der Editor
  /// speichert sonst erst nach einer Tipp-Pause). Wird vor dem Schließen des
  /// Tabs aufgerufen.
  Future<void> Function()? flush;

  String? get noteId => note?.id;
}

/// Offene Tabs + aktiver Tab des Tab-Modus. Die Übersicht („Alle Notizen“) ist
/// immer da und zählt nicht als Tab: [active] == null.
///
/// Wie im Windows-Editor bleiben die offenen Tabs beim nächsten Start
/// erhalten ([TabSessionStore]) – seit 1.38.1 auch ein noch leerer neuer Tab
/// (Andi: „das Tab ohne einer Notiz war weg nach dem Neustart“). Schließt man
/// einen leeren Tab selbst, verschwindet er ohne Spur.
class NoteTabsController extends ChangeNotifier {
  NoteTabsController({
    TabSessionStore? store,
    Future<Note?> Function(String id)? loadNote,
  })  : _store = store ?? TabSessionStore(),
        _loadNote = loadNote ?? DatabaseService.instance.getNoteById;

  final TabSessionStore _store;
  final Future<Note?> Function(String id) _loadNote;
  final List<NoteTab> _tabs = [];
  NoteTab? _active;
  int _nextUid = 0;
  bool _userActed = false;
  bool _disposed = false;

  List<NoteTab> get tabs => List.unmodifiable(_tabs);

  /// Der sichtbare Tab; null = Übersicht.
  NoteTab? get active => _active;

  NoteTab? tabFor(String noteId) {
    for (final tab in _tabs) {
      if (tab.noteId == noteId) return tab;
    }
    return null;
  }

  /// Notiz in einem Tab zeigen. Ist sie schon offen, wird nur dorthin
  /// gewechselt – dieselbe Notiz nie in zwei Tabs.
  void openNote(Note note) {
    _userActed = true;
    final open = tabFor(note.id);
    if (open != null) {
      activate(open);
      return;
    }
    // Aus der Übersicht geöffnet: Die Notiz steht in der Liste.
    final tab = NoteTab._(_nextUid++, note, note.type)..seenInList = true;
    _tabs.add(tab);
    activate(tab);
  }

  /// Neuer Tab mit leerer Notiz (wie „+“ im Windows-Editor).
  void newNote([String type = 'text']) {
    _userActed = true;
    final tab = NoteTab._(_nextUid++, null, type, isFresh: true);
    _tabs.add(tab);
    activate(tab);
  }

  /// Tab zeigen; null = Übersicht.
  void activate(NoteTab? tab) {
    _userActed = true;
    if (tab != null && !_tabs.contains(tab)) return;
    tab?.built = true;
    if (identical(_active, tab)) return;
    _active = tab;
    _changed();
  }

  /// Nächster/voriger Tab (Strg+Tab / Strg+Umschalt+Tab), die Übersicht
  /// gehört in den Kreis.
  void next() => _step(1);
  void previous() => _step(-1);

  void _step(int delta) {
    final order = <NoteTab?>[null, ..._tabs];
    final index = order.indexOf(_active);
    activate(order[(index + delta) % order.length]);
  }

  /// Tab schließen (×, mittlere Maustaste, Strg+W). Speichert vorher, was der
  /// Editor noch nicht gespeichert hat.
  Future<void> close(NoteTab tab) async {
    if (!_tabs.contains(tab) || tab._closing) return;
    tab._closing = true;
    try {
      await tab.flush?.call();
    } catch (e) {
      debugPrint('Tab speichern beim Schließen fehlgeschlagen: $e');
    }
    _remove(tab);
  }

  /// Alle Tabs außer [keep] schließen.
  Future<void> closeOthers(NoteTab keep) async {
    for (final tab in List.of(_tabs)) {
      if (!identical(tab, keep)) await close(tab);
    }
    activate(keep);
  }

  /// Der Editor schließt seinen Tab selbst (Zurück, Archivieren, Löschen) – er
  /// hat dann schon gespeichert.
  void closeFromEditor(NoteTab tab) => _remove(tab);

  /// Eine neue Notiz wurde zum ersten Mal gespeichert.
  void noteCreated(NoteTab tab, Note note) {
    if (!_tabs.contains(tab)) return;
    tab.note = note;
    tab.seenInList = false;
    _changed();
  }

  /// Notizliste hat sich geändert: Tabs von Notizen schließen, die woanders
  /// archiviert oder gelöscht wurden (Übersicht, anderes Gerät). Der sichtbare
  /// Tab bleibt – dort tippt man vielleicht gerade (eine geleerte Notiz löscht
  /// der Editor selbst und legt sie beim Weitertippen neu an).
  void notesChanged(Note? Function(String id) lookup) {
    for (final tab in List.of(_tabs)) {
      final id = tab.noteId;
      if (id == null) continue;
      if (lookup(id) != null) {
        tab.seenInList = true;
      } else if (tab.seenInList && !identical(tab, _active)) {
        _remove(tab);
      }
    }
  }

  void _remove(NoteTab tab) {
    final index = _tabs.indexOf(tab);
    if (index < 0) return;
    _tabs.removeAt(index);
    if (identical(_active, tab)) {
      // Wie im Browser: der rechte Nachbar, sonst der linke, sonst die Übersicht.
      _active = _tabs.isEmpty ? null : _tabs[index.clamp(0, _tabs.length - 1)];
      _active?.built = true;
    }
    _changed();
    // Der FocusScope des Editors hängt bis zum nächsten Bild noch am Knoten.
    WidgetsBinding.instance.addPostFrameCallback((_) => tab.focus.dispose());
  }

  /// Tabs vom letzten Mal wieder öffnen (fehlende/archivierte Notizen fallen
  /// still weg).
  Future<void> restore() async {
    final session = await _store.load();
    if (session == null || _disposed) return;
    final restored = <NoteTab>[];
    NoteTab? wasActive;
    for (var i = 0; i < session.entries.length; i++) {
      final entry = session.entries[i];
      final NoteTab tab;
      final id = entry.noteId;
      if (id == null) {
        // Leerer neuer Tab: wieder leer öffnen, Schreibmarke gleich im Text.
        tab = NoteTab._(_nextUid++, null, entry.newType ?? 'text',
            isFresh: true);
      } else {
        if (tabFor(id) != null) continue;
        final Note? note;
        try {
          note = await _loadNote(id);
        } catch (_) {
          continue;
        }
        if (_disposed) return;
        if (note == null || note.isArchived) continue;
        tab = NoteTab._(_nextUid++, note, note.type);
      }
      restored.add(tab);
      if (i == session.activeIndex) wasActive = tab;
    }
    if (restored.isEmpty) return;
    _tabs.insertAll(0, restored);
    if (!_userActed && wasActive != null) {
      _active = wasActive;
      wasActive.built = true;
    }
    _changed();
  }

  void _changed() {
    if (_disposed) return;
    notifyListeners();
    final active = _active;
    _store.save(TabSession(
      entries: [
        for (final tab in _tabs)
          tab.noteId != null
              ? TabEntry.note(tab.noteId!)
              : TabEntry.fresh(tab.type),
      ],
      activeIndex: active == null ? null : _tabs.indexOf(active),
    ));
  }

  @override
  void dispose() {
    _disposed = true;
    for (final tab in _tabs) {
      tab.focus.dispose();
    }
    super.dispose();
  }
}

/// Ein gespeicherter Tab: die ID seiner Notiz oder – bei einer noch leeren
/// neuen Notiz, die es in der Datenbank noch nicht gibt – nur ihr Typ.
class TabEntry {
  const TabEntry.note(String this.noteId) : newType = null;
  const TabEntry.fresh(String this.newType) : noteId = null;

  final String? noteId;
  final String? newType;
}

/// Gespeicherter Stand der Tabs.
class TabSession {
  const TabSession({required this.entries, this.activeIndex});
  final List<TabEntry> entries;

  /// Stelle des sichtbaren Tabs in [entries]; null = Übersicht.
  final int? activeIndex;
}

/// Offene Tabs in `tabs.json` im AppSupport-Ordner (neben `settings.json`).
/// Eigene Datei, weil sie bei jedem Tabwechsel geschrieben wird: die
/// Notizzettel-Prozesse lesen `settings.json` mit, ein halb geschriebener
/// Stand dort würde sie stören. Nur das Hauptfenster liest und schreibt hier.
class TabSessionStore {
  TabSessionStore({this.directory});

  /// Ordner der Datei; null = AppSupport (für Tests setzbar).
  final Directory? directory;

  static const String fileName = 'tabs.json';

  Future<void> _writing = Future<void>.value();

  /// Fertig, sobald alle angestoßenen Schreibvorgänge durch sind (Tests).
  Future<void> get idle => _writing;

  Future<File> _file() async {
    final dir = directory ?? await getApplicationSupportDirectory();
    return File(p.join(dir.path, fileName));
  }

  Future<TabSession?> load() async {
    try {
      final file = await _file();
      if (!await file.exists()) return null;
      final data = jsonDecode(await file.readAsString());
      if (data is! Map) return null;
      final raw = data['tabs'];
      final entries = <TabEntry>[
        if (raw is List)
          for (final item in raw)
            if (item is String)
              TabEntry.note(item)
            else if (item is Map && item['neu'] is String)
              TabEntry.fresh(item['neu'] as String),
      ];
      var activeIndex = data['activeIndex'] is int
          ? data['activeIndex'] as int
          : null;
      // Datei von 1.38.0: nur die ID des sichtbaren Tabs.
      final activeId = data['active'];
      if (activeIndex == null && activeId is String) {
        final i = entries.indexWhere((e) => e.noteId == activeId);
        if (i >= 0) activeIndex = i;
      }
      return TabSession(entries: entries, activeIndex: activeIndex);
    } catch (e) {
      debugPrint('tabs.json nicht lesbar: $e');
      return null;
    }
  }

  /// Schreiben nacheinander und über eine Zwischendatei, damit nie eine halbe
  /// Datei liegen bleibt.
  Future<void> save(TabSession session) {
    _writing = _writing.then((_) async {
      try {
        final file = await _file();
        final temp = File('${file.path}.tmp');
        final active = session.activeIndex;
        // Leere neue Tabs als {"neu": Typ}; 1.38.0 liest nur die Zeichenketten
        // und überspringt sie. „active“ (ID) bleibt für 1.38.0 mit drin.
        await temp.writeAsString(jsonEncode({
          'tabs': [
            for (final e in session.entries) e.noteId ?? {'neu': e.newType},
          ],
          'active': active == null ? null : session.entries[active].noteId,
          'activeIndex': active,
        }));
        await temp.rename(file.path);
      } catch (e) {
        debugPrint('tabs.json schreiben fehlgeschlagen: $e');
      }
    });
    return _writing;
  }
}

/// Stellt den [NoteTabsController] unterhalb des Tab-Bildschirms bereit. Fehlt
/// er, läuft die App wie bisher mit eigenen Seiten je Notiz.
class NoteTabsScope extends InheritedWidget {
  const NoteTabsScope({
    super.key,
    required this.controller,
    required super.child,
  });

  final NoteTabsController controller;

  /// Ohne Abhängigkeit – zum Öffnen von Notizen aus der Übersicht.
  static NoteTabsController? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<NoteTabsScope>()?.controller;

  @override
  bool updateShouldNotify(NoteTabsScope oldWidget) =>
      !identical(controller, oldWidget.controller);
}
