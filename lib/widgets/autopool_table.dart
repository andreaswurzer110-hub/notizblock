import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/autopool.dart';
import '../screens/autopool_scan_screen.dart';
import '../utils/date_display.dart';
import 'color_picker.dart';
import 'find_bar.dart';
import 'formatted_text_controller.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';

/// Editierbare Autopool-Tabelle (Standardzeile 6 Spalten, verkürzte Zeilen mit
/// 4 oder 2 Feldern möglich – „Zeile hinzufügen" ist ein Menü). Wird sowohl im
/// Vollbild-Editor als auch im Windows-Sticky-Fenster verwendet.
///
/// - Desktop/breit: die Felder der Zeile in einer Reihe; verkürzte Zeilen füllen
///   die Breite mit weniger (dafür breiteren) Feldern.
/// - Handy/schmal: je zwei Felder pro Unterzeile; verkürzte Zeilen haben weniger
///   Unterzeilen und sind dadurch kürzer (gehen nicht so weit nach unten).
/// - Zeilen per ↑/↓ an der Seite umsortierbar. Drag&Drop:
///   - **Desktop:** direkt am Anfasser links mit der Maus ziehen.
///   - **Touch (Android):** über das Kontextmenü → „Verschieben" den Verschiebe-
///     Modus aktivieren (Long-Press am Anfasser startete früher KEIN Drag, weil
///     er mit dem Long-Press fürs Kontextmenü kollidierte). Im Verschiebe-Modus
///     liegt eine halbtransparente Auflage mit Hoch/Runter-Pfeilen über der Zeile;
///     ein Druck darauf greift die Zeile zum Ziehen (s. [_moveOverlay]).
/// - **Zeilen-Kontextmenü** (Rechtsklick auf die Zeile bzw. langer Druck auf den
///   Anfasser links): Verschieben, duplizieren (exakte Kopie direkt darunter),
///   einfärben, markieren (durchgestrichen) und löschen. Diese Aktionen haben
///   KEINE eigenen Buttons mehr an der Seite.
/// - **Spaltenüberschriften umbenennbar** per Rechtsklick / langem Druck auf die
///   Überschrift (eigener Name pro Notiz; auf Standard zurücksetzbar).
/// - Felder sind umrahmt und wachsen mit dem Inhalt (kein Abschneiden).
/// - **„Scannen"** (nur Android) neben „Zeile hinzufügen": öffnet die Kamera,
///   erfasst erst die Inventar-, dann die Seriennummer per Barcode und legt
///   daraus eine neue Zeile mit dem heutigen Datum an (s. [addScannedRow],
///   `screens/autopool_scan_screen.dart`). Im Zeilen-Kontextmenü überschreibt
///   „Scannen" stattdessen die Nummern + das Datum DIESER Zeile
///   ([scanIntoRow]) – z.B. nach „Duplizieren" für ein gleichartiges Gerät.
///
/// Über einen [GlobalKey] auf [AutopoolTableState] können Eltern den aktuellen
/// Stand auslesen ([currentJson]), den Fokus prüfen ([hasFocus]) und externe
/// Änderungen einspielen ([setData]) – genutzt fürs Sticky-Fenster.
class AutopoolTable extends StatefulWidget {
  final String initialData;
  final ValueChanged<String> onChanged;
  final Color textColor;
  final double fontScale;

  const AutopoolTable({
    super.key,
    required this.initialData,
    required this.onChanged,
    this.textColor = Colors.black87,
    this.fontScale = 1.0,
  });

  @override
  State<AutopoolTable> createState() => AutopoolTableState();
}

class AutopoolTableState extends State<AutopoolTable> {
  // Relative Spaltenbreiten (breite Ansicht). Bezeichnung/Dienststelle breiter,
  // Ort/Datum schmaler.
  static const List<int> _flex = [4, 4, 2, 3, 3, 2];
  static const double _narrowBreakpoint = 620;
  // Schmal (Handy): pro Gerät drei Zeilen à zwei Felder.
  static const List<List<int>> _narrowGroups = [
    [0, 1],
    [2, 3],
    [4, 5],
  ];
  // Anfasser/Pfeile links auf Desktop größer, auf Handy kompakt. `_narrow` wird
  // im build() aus der verfügbaren Breite gesetzt.
  bool _narrow = false;
  double get _arrowWidth => _narrow ? 24 : 40;
  double get _iconSize => _narrow ? 18.0 : 24.0;

  bool get _isDesktop =>
      Platform.isWindows || Platform.isLinux || Platform.isMacOS;

  // Kamera-Scan nur auf Android: Desktop-Rechner haben selten eine brauchbare
  // Kamera, und ein USB-Handscanner tippt dort ohnehin direkt ins Feld.
  // defaultTargetPlatform statt Platform.isAndroid: gleich auf dem Gerät, aber
  // Widget-Tests (laufen als „Android") sehen den Button und prüfen die Leiste.
  bool get _canScan => defaultTargetPlatform == TargetPlatform.android;

  // Formatiert wird hier nichts – der Controller hebt die Suchtreffer hervor.
  final List<List<FormattedTextController>> _rows = [];
  final List<List<FocusNode>> _focus = [];
  final List<bool> _marked = [];
  // Eigene Zeilenfarbe je Zeile (Hex `#RRGGBB`) oder null = Zebra-Standard.
  final List<String?> _colors = [];
  // Index der Zeile im Verschiebe-Modus (per Kontextmenü aktiviert) oder null.
  // Im Verschiebe-Modus ist die Zeile per Druck greif- und ziehbar; gesetzt nur
  // jeweils EINE Zeile. Wird nach Drag-Ende/Strukturänderung zurückgesetzt.
  int? _moveMode;
  // Benutzerdefinierte Spaltenüberschriften (Länge kAutopoolColCount) oder null
  // = lokalisierte Standardüberschriften. Ein null-Eintrag = diese Spalte Standard.
  List<String?>? _headers;

  @override
  void initState() {
    super.initState();
    _buildControllers(AutopoolData.fromJsonString(widget.initialData));
  }

  void _buildControllers(AutopoolData data) {
    _disposeControllers();
    _rows.clear();
    _focus.clear();
    _marked.clear();
    _colors.clear();
    _moveMode = null;
    for (final r in data.rows) {
      _rows.add([for (final c in r.cells) FormattedTextController(text: c)]);
      _focus.add([for (var i = 0; i < r.cells.length; i++) FocusNode()]);
      _marked.add(r.marked);
      _colors.add(r.color);
    }
    _headers = data.headers;
    if (_rows.isEmpty) _addEmptyRowInternal();
  }

  void _disposeControllers() {
    for (final r in _rows) {
      for (final c in r) {
        c.dispose();
      }
    }
    for (final r in _focus) {
      for (final f in r) {
        f.dispose();
      }
    }
  }

  @override
  void dispose() {
    _disposeControllers();
    _findChanges.dispose();
    super.dispose();
  }

  // --- Öffentliche API (für externe Aktualisierung, v.a. Sticky-Fenster) ---

  /// True, wenn gerade in irgendeiner Zelle getippt wird.
  bool get hasFocus => _focus.any((row) => row.any((f) => f.hasFocus));

  final ValueNotifier<int> _findChanges = ValueNotifier(0);

  /// Für die Suchleiste: meldet, dass sich [findFields] geändert haben kann.
  Listenable get findChanges => _findChanges;

  /// Alle Zellen Zeile für Zeile.
  List<FindField> get findFields => [
        for (var r = 0; r < _rows.length; r++)
          for (var c = 0; c < _rows[r].length; c++)
            FindField(_rows[r][c], _focus[r][c],
                background:
                    _colors[r] == null ? null : _parseColor(_colors[r]!)),
      ];

  // Jede Änderung an den Zeilen läuft über setState.
  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _findChanges.value++;
  }

  /// Aktueller Stand als JSON-String (für Speichern).
  String get currentJson => _toData().toJsonString();

  /// Inhalt durch externe Daten ersetzen (nur aufrufen, wenn nicht fokussiert).
  void setData(String json) {
    setState(() => _buildControllers(AutopoolData.fromJsonString(json)));
  }

  AutopoolData _toData() => AutopoolData([
        for (var i = 0; i < _rows.length; i++)
          AutopoolRow([for (final c in _rows[i]) c.text],
              marked: _marked[i], color: _colors[i]),
      ], headers: _headers);

  void _emitChange() => widget.onChanged(currentJson);

  Color _parseColor(String hex) =>
      Color(int.parse('FF${hex.replaceFirst('#', '')}', radix: 16));

  void _addEmptyRowInternal({int cols = kAutopoolColCount}) {
    _rows.add([for (var i = 0; i < cols; i++) FormattedTextController()]);
    _focus.add([for (var i = 0; i < cols; i++) FocusNode()]);
    _marked.add(false);
    _colors.add(null);
  }

  // Neue (leere) Zeile mit `cols` Feldern (2/4/6) anhängen.
  void _addRow([int cols = kAutopoolColCount]) {
    setState(() {
      _addEmptyRowInternal(cols: cols);
      _moveMode = null;
    });
    _emitChange();
  }

  // Exakte Kopie der Zeile (Inhalt, Feldanzahl, Markierung, Farbe) direkt
  // darunter einfügen.
  void _duplicateRow(int index) {
    setState(() {
      _rows.insert(index + 1,
          [for (final c in _rows[index]) FormattedTextController(text: c.text)]);
      _focus.insert(
          index + 1, [for (var i = 0; i < _rows[index].length; i++) FocusNode()]);
      _marked.insert(index + 1, _marked[index]);
      _colors.insert(index + 1, _colors[index]);
      _moveMode = null;
    });
    _emitChange();
  }

  void _deleteRow(int index) {
    setState(() {
      for (final c in _rows[index]) {
        c.dispose();
      }
      for (final f in _focus[index]) {
        f.dispose();
      }
      _rows.removeAt(index);
      _focus.removeAt(index);
      _marked.removeAt(index);
      _colors.removeAt(index);
      _moveMode = null;
      if (_rows.isEmpty) _addEmptyRowInternal();
    });
    _emitChange();
  }

  void _moveRow(int index, int delta) {
    final target = index + delta;
    if (target < 0 || target >= _rows.length) return;
    setState(() {
      _rows.insert(target, _rows.removeAt(index));
      _focus.insert(target, _focus.removeAt(index));
      _marked.insert(target, _marked.removeAt(index));
      _colors.insert(target, _colors.removeAt(index));
    });
    _emitChange();
  }

  // Drag&Drop-Reorder (ReorderableListView liefert beim Verschieben nach unten
  // ein newIndex hinter der entfernten Position → um 1 korrigieren).
  void _reorderRow(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex -= 1;
      _rows.insert(newIndex, _rows.removeAt(oldIndex));
      _focus.insert(newIndex, _focus.removeAt(oldIndex));
      _marked.insert(newIndex, _marked.removeAt(oldIndex));
      _colors.insert(newIndex, _colors.removeAt(oldIndex));
      _moveMode = null;
    });
    _emitChange();
  }

  /// Neue volle Zeile mit gescannter Inventar- und Seriennummer und dem Datum
  /// (vom „Scannen"-Button). Ist die letzte Zeile eine völlig leere volle Zeile
  /// ohne Markierung und Farbe (z.B. die Startzeile einer neuen Notiz), wird sie
  /// befüllt statt eine weitere anzuhängen. Danach wird die Zeile ins Bild
  /// gescrollt.
  void addScannedRow({
    required String inventory,
    required String serial,
    required String date,
  }) {
    final last = _rows.length - 1;
    final reuseLast = _rows[last].length == kAutopoolColCount &&
        _rows[last].every((c) => c.text.trim().isEmpty) &&
        !_marked[last] &&
        _colors[last] == null;
    setState(() {
      if (!reuseLast) _addEmptyRowInternal();
      _rows.last[kAutopoolInventoryCol].text = inventory;
      _rows.last[kAutopoolSerialCol].text = serial;
      _rows.last[kAutopoolDateCol].text = date;
      _moveMode = null;
    });
    _emitChange();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ctx = _focus.last.first.context;
      if (ctx != null && ctx.mounted) {
        Scrollable.ensureVisible(ctx,
            alignment: 0.5, duration: const Duration(milliseconds: 300));
      }
    });
  }

  /// Gescannte Nummern + Datum in eine bestehende volle Zeile schreiben
  /// (Zeilen-Kontextmenü „Scannen"; typisch nach „Duplizieren": gleiches Gerät,
  /// nur Inventar-/Seriennummer und Datum sind neu). Nur erfasste Nummern
  /// überschreiben – eine nicht gescannte bleibt stehen, damit z.B. das bloße
  /// Nachscannen der Inventarnummer die Seriennummer nicht löscht. Das Datum
  /// wird immer auf heute gesetzt.
  void scanIntoRow(
    int index, {
    required String inventory,
    required String serial,
    required String date,
  }) {
    if (index < 0 ||
        index >= _rows.length ||
        _rows[index].length != kAutopoolColCount) {
      return;
    }
    setState(() {
      final row = _rows[index];
      if (inventory.isNotEmpty) row[kAutopoolInventoryCol].text = inventory;
      if (serial.isNotEmpty) row[kAutopoolSerialCol].text = serial;
      row[kAutopoolDateCol].text = date;
      _moveMode = null;
    });
    _emitChange();
  }

  // Sperre gegen Doppeltipp: sonst öffnen sich zwei Scanner (zwei Kamera-
  // Sitzungen) übereinander.
  bool _scanOpen = false;

  // Scanner öffnen; liefert die erfassten Nummern samt heutigem Datum (in der
  // Sprache der App, der Scanner zeigt es schon an) oder null.
  Future<(AutopoolScanResult, String)?> _scan(List<String> cols) async {
    if (_scanOpen) return null;
    _scanOpen = true;
    final today = DateDisplay.date(context, DateTime.now());
    final AutopoolScanResult? result;
    try {
      result = await showAutopoolScanner(
        context,
        inventoryLabel: _colLabel(kAutopoolInventoryCol, cols),
        serialLabel: _colLabel(kAutopoolSerialCol, cols),
        dateLabel: _colLabel(kAutopoolDateCol, cols),
        date: today,
      );
    } finally {
      _scanOpen = false;
    }
    if (result == null || !mounted) return null;
    return (result, today);
  }

  Future<void> _scanNewRow(List<String> cols) async {
    final scan = await _scan(cols);
    if (scan == null) return;
    final (result, today) = scan;
    addScannedRow(
        inventory: result.inventory, serial: result.serial, date: today);
  }

  Future<void> _scanIntoRow(int index, List<String> cols) async {
    // Die Zeile selbst merken, nicht nur ihren Index: Während die Kamera offen
    // ist, kann ein Abgleich Zeilen verschieben oder ersetzen.
    final row = _rows[index];
    final scan = await _scan(cols);
    if (scan == null) return;
    final (result, today) = scan;
    final now = _rows.indexOf(row);
    if (now >= 0) {
      scanIntoRow(now,
          inventory: result.inventory, serial: result.serial, date: today);
    } else {
      // Zeile gibt es nicht mehr → Nummern nicht verlieren, neue Zeile.
      addScannedRow(
          inventory: result.inventory, serial: result.serial, date: today);
    }
  }

  void _toggleMark(int index) {
    setState(() => _marked[index] = !_marked[index]);
    _emitChange();
  }

  void _setRowColor(int index, String? hex) {
    setState(() => _colors[index] = hex);
    _emitChange();
  }

  // Eine Spaltenüberschrift setzen (null/leer = zurück auf Standard).
  void _setColumnHeader(int col, String? name) {
    setState(() {
      final h = List<String?>.filled(kAutopoolColCount, null);
      if (_headers != null) {
        for (var i = 0; i < kAutopoolColCount; i++) {
          h[i] = _headers![i];
        }
      }
      final trimmed = name?.trim();
      h[col] = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
      _headers = h.any((e) => e != null) ? h : null;
    });
    _emitChange();
  }

  // Effektive Überschrift einer Spalte: eigener Name oder lokalisierter Standard.
  String _colLabel(int c, List<String> defaults) {
    final custom = _headers?[c];
    return (custom != null && custom.isNotEmpty) ? custom : defaults[c];
  }

  List<String> _columns(AppLocalizations l) => [
        l.autopoolColName,
        l.autopoolColOfficeVersion,
        l.autopoolColLocation,
        l.autopoolColInventory,
        l.autopoolColSerial,
        l.autopoolColDate,
      ];

  // --- Kontextmenüs ---

  // Inhalt eines Menüeintrags: Symbol + Text. Der Text bricht bei großer
  // Systemschrift um, statt über den Rand zu laufen – Popup-Menüs sind höchstens
  // 280 breit, „Markieren / Markierung entfernen" war bei 1,5-facher Schrift
  // abgeschnitten.
  static Widget _menuLabel(IconData icon, String label, {Color? color}) =>
      Row(children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 12),
        Flexible(
          child: Text(label,
              style: color == null ? null : TextStyle(color: color)),
        ),
      ]);

  RelativeRect _menuPosition(Offset globalPos) {
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;
    return RelativeRect.fromRect(
      globalPos & const Size(40, 40),
      Offset.zero & overlay.size,
    );
  }

  // Zeilen-Kontextmenü: Verschieben / Duplizieren / Scannen (nur Android, nur
  // volle Zeilen – nur die haben Serien- und Datumsspalte) / Einfärben /
  // Markieren / Löschen.
  Future<void> _showRowMenu(int index, Offset globalPos) async {
    if (index < 0 || index >= _rows.length) return;
    final l = AppLocalizations.of(context)!;
    final action = await showMenu<String>(
      context: context,
      position: _menuPosition(globalPos),
      items: [
        // „Verschieben" nur sinnvoll, wenn es mehr als eine Zeile gibt.
        if (_rows.length > 1)
          PopupMenuItem(
            value: 'move',
            child: _menuLabel(Icons.swap_vert, l.autopoolMoveRow),
          ),
        PopupMenuItem(
          value: 'duplicate',
          child: _menuLabel(Icons.content_copy, l.autopoolDuplicateRow),
        ),
        if (_canScan && _rows[index].length == kAutopoolColCount)
          PopupMenuItem(
            value: 'scan',
            child: _menuLabel(Icons.qr_code_scanner, l.autopoolScan),
          ),
        PopupMenuItem(
          value: 'color',
          child: _menuLabel(Icons.palette_outlined, l.autopoolRowColor),
        ),
        PopupMenuItem(
          value: 'mark',
          child: _menuLabel(Icons.format_strikethrough, l.autopoolMarkRow),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'delete',
          child: _menuLabel(Icons.delete_outline, l.autopoolDeleteRow,
              color: Colors.red),
        ),
      ],
    );
    if (action == null || !mounted || index >= _rows.length) return;
    switch (action) {
      case 'move':
        // Verschiebe-Modus an: Zeile bekommt die Drag-Auflage (s. _buildRow).
        setState(() => _moveMode = index);
        break;
      case 'duplicate':
        _duplicateRow(index);
        break;
      case 'scan':
        await _scanIntoRow(index, _columns(l));
        break;
      case 'color':
        final chosen = await showRowColorPickerSheet(
          context,
          current: _colors[index],
          title: l.autopoolRowColor,
          noColorLabel: l.autopoolNoColor,
        );
        if (chosen == null || !mounted || index >= _rows.length) return;
        _setRowColor(index, chosen.isEmpty ? null : chosen);
        break;
      case 'mark':
        _toggleMark(index);
        break;
      case 'delete':
        _deleteRow(index);
        break;
    }
  }

  // Überschriften-Kontextmenü: Spalte umbenennen / auf Standard zurücksetzen.
  Future<void> _showHeaderMenu(
      int col, Offset globalPos, List<String> defaults) async {
    final l = AppLocalizations.of(context)!;
    final hasCustom = _headers?[col] != null;
    final action = await showMenu<String>(
      context: context,
      position: _menuPosition(globalPos),
      items: [
        PopupMenuItem(
          value: 'rename',
          child: _menuLabel(Icons.edit_outlined, l.autopoolRenameColumn),
        ),
        if (hasCustom)
          PopupMenuItem(
            value: 'reset',
            child: _menuLabel(Icons.restart_alt, l.autopoolResetColumn),
          ),
      ],
    );
    if (action == null || !mounted) return;
    if (action == 'rename') {
      final newName = await _promptColumnName(_colLabel(col, defaults));
      if (newName != null && mounted) _setColumnHeader(col, newName);
    } else if (action == 'reset') {
      _setColumnHeader(col, null);
    }
  }

  Future<String?> _promptColumnName(String current) async {
    final l = AppLocalizations.of(context)!;
    final ctrl = TextEditingController(text: current);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l.autopoolRenameColumn),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l.autopoolColumnLabel),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: Text(l.save),
          ),
        ],
      ),
    );
    ctrl.dispose();
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cols = _columns(l);

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < _narrowBreakpoint;
        _narrow = narrow;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(cols, narrow),
            const SizedBox(height: 6),
            // Zeilen umsortierbar per ↑/↓ ODER per Drag&Drop am Anfasser (links).
            // shrinkWrap + NeverScrollable, weil das Ganze in einer äußeren
            // SingleChildScrollView steckt (Editor wie Sticky-Fenster).
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: _rows.length,
              onReorder: _reorderRow,
              // Verschiebe-Modus endet, sobald der Griff losgelassen wird – auch
              // ohne Sortierung (Tippen ohne Ziehen = Abbrechen).
              onReorderEnd: (_) {
                if (_moveMode != null) setState(() => _moveMode = null);
              },
              proxyDecorator: (child, index, animation) => Material(
                color: Colors.transparent,
                elevation: 6,
                borderRadius: BorderRadius.circular(6),
                child: child,
              ),
              itemBuilder: (context, i) => _buildRow(i, cols, narrow),
            ),
            const SizedBox(height: 8),
            // Wrap statt Row: bei großer Schrift auf schmalen Handys rutscht
            // „Scannen" in die nächste Zeile, statt abgeschnitten zu werden.
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                _addRowButton(l),
                if (_canScan) _scanButton(l, cols),
              ],
            ),
          ],
        );
      },
    );
  }

  // „Zeile hinzufügen" als Menü: volle Zeile (6) oder verkürzt (4 / 2 Felder).
  Widget _addRowButton(AppLocalizations l) {
    PopupMenuItem<int> item(int cols, String label) => PopupMenuItem<int>(
          value: cols,
          child: _menuLabel(
              cols == kAutopoolColCount
                  ? Icons.table_rows_outlined
                  : Icons.view_column_outlined,
              label),
        );
    return PopupMenuButton<int>(
      tooltip: l.autopoolAddRow,
      onSelected: (cols) => _addRow(cols),
      itemBuilder: (context) => [
        item(kAutopoolColCount, l.autopoolAddRowFull),
        item(4, l.autopoolAddRow4),
        item(2, l.autopoolAddRow2),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add, size: 20, color: widget.textColor),
            const SizedBox(width: 8),
            Text(
              l.autopoolAddRow,
              style: TextStyle(
                color: widget.textColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            Icon(Icons.arrow_drop_down, size: 20, color: widget.textColor),
          ],
        ),
      ),
    );
  }

  // „Scannen": Kamera öffnen, Inventar- + Seriennummer erfassen → neue Zeile.
  // Optik wie „Zeile hinzufügen".
  Widget _scanButton(AppLocalizations l, List<String> cols) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => _scanNewRow(cols),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.qr_code_scanner, size: 20, color: widget.textColor),
            const SizedBox(width: 8),
            Text(
              l.autopoolScan,
              style: TextStyle(
                color: widget.textColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Spaltenüberschrift (einmal oben). Breit: eine Zeile; schmal: zwei Zeilen.
  // Jede Überschrift ist per Rechtsklick / langem Druck umbenennbar.
  Widget _buildHeader(List<String> cols, bool narrow) {
    Widget label(int c) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onSecondaryTapDown: (d) =>
              _showHeaderMenu(c, d.globalPosition, cols),
          onLongPressStart: (d) => _showHeaderMenu(c, d.globalPosition, cols),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
            child: Text(
              _colLabel(c, cols),
              style: TextStyle(
                fontSize: 11 * widget.fontScale,
                fontWeight: FontWeight.bold,
                color: widget.textColor.withValues(alpha: 0.7),
              ),
            ),
          ),
        );

    if (narrow) {
      return Column(
        children: [
          for (var g = 0; g < _narrowGroups.length; g++) ...[
            if (g > 0) const SizedBox(height: 4),
            Row(children: [
              SizedBox(width: _arrowWidth),
              for (final c in _narrowGroups[g]) Expanded(child: label(c)),
            ]),
          ],
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(width: _arrowWidth),
        for (var c = 0; c < kAutopoolColCount; c++)
          Expanded(flex: _flex[c], child: label(c)),
      ],
    );
  }

  Widget _buildRow(int index, List<String> cols, bool narrow) {
    // Feldanzahl dieser Zeile (2, 4 oder 6) – steuert, wie viele Felder/
    // Unterzeilen gerendert werden.
    final n = _rows[index].length;
    // Eigene Zeilenfarbe? Dann diese als Hintergrund + passende Textfarbe (Kontrast
    // zur Zeilenfarbe, unabhängig von der Notizfarbe). Sonst Zebra + Notiz-Textfarbe.
    final customHex = _colors[index];
    final customColor = customHex != null ? _parseColor(customHex) : null;
    final rowTextColor = customColor != null
        ? (ThemeData.estimateBrightnessForColor(customColor) == Brightness.dark
            ? Colors.white
            : Colors.black87)
        : widget.textColor;
    final bg = customColor ??
        widget.textColor.withValues(alpha: index.isEven ? 0.04 : 0.11);

    final Widget cells;
    if (narrow) {
      // Verkürzte Zeile = weniger Unterzeilen (n~/2 Gruppen à zwei Feldern),
      // damit sie nicht so weit nach unten geht.
      cells = Column(
        children: [
          for (var g = 0; g < n ~/ 2; g++) ...[
            if (g > 0) const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final c in _narrowGroups[g])
                  Expanded(
                      child: _cell(index, c, _colLabel(c, cols), rowTextColor)),
              ],
            ),
          ],
        ],
      );
    } else {
      // Verkürzte Zeile füllt die Breite mit den ersten n Feldern (Desktop passt
      // sich der Fensterbreite an, weil die Expanded-Felder den Platz aufteilen).
      cells = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var c = 0; c < n; c++)
            Expanded(
                flex: _flex[c],
                child: _cell(index, c, _colLabel(c, cols), rowTextColor)),
        ],
      );
    }

    final row = GestureDetector(
      // Rechtsklick irgendwo auf der Zeile öffnet das Zeilenmenü (Desktop). Über
      // den Zellen gewinnt das Textfeld die Geste (zeigt dessen Textmenü) – das
      // ist gewollt. Der Anfasser links ist der zuverlässige Auslöser (auch
      // Long-Press auf Android), s. _arrows().
      onSecondaryTapDown: (d) => _showRowMenu(index, d.globalPosition),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.symmetric(vertical: 2),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
                width: _arrowWidth, child: _arrows(index, rowTextColor)),
            Expanded(child: cells),
          ],
        ),
      ),
    );

    // Im Verschiebe-Modus liegt eine halbtransparente Auflage über der ganzen
    // Zeile (Hoch/Runter-Pfeile als Hinweis). Die Auflage ist zugleich der
    // Drag-Griff: ein Druck darauf greift die Zeile zum Ziehen – so kollidiert
    // das Verschieben nicht mehr mit dem Long-Press fürs Kontextmenü.
    return KeyedSubtree(
      key: ObjectKey(_rows[index]),
      child: _moveMode == index
          ? Stack(
              children: [
                row,
                Positioned.fill(
                  child: ReorderableDragStartListener(
                    index: index,
                    child: _moveOverlay(rowTextColor),
                  ),
                ),
              ],
            )
          : row,
    );
  }

  // Halbtransparente Auflage der im Verschiebe-Modus aktiven Zeile. Die äußere
  // Container-`color` (ColoredBox → HitTestBehavior.opaque) fängt den Druck auf
  // der GANZEN Fläche ab, damit der ReorderableDragStartListener überall greift
  // (nicht nur auf den Pfeil-Icons). Innen nur Optik: Rahmen + Pfeile.
  Widget _moveOverlay(Color color) {
    return Container(
      color: color.withValues(alpha: 0.04),
      child: MouseRegion(
        cursor: SystemMouseCursors.grab,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 2),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: color.withValues(alpha: 0.5), width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.keyboard_arrow_up,
                  size: _iconSize, color: color.withValues(alpha: 0.5)),
              Icon(Icons.drag_indicator,
                  size: _iconSize, color: color.withValues(alpha: 0.55)),
              Icon(Icons.keyboard_arrow_down,
                  size: _iconSize, color: color.withValues(alpha: 0.5)),
            ],
          ),
        ),
      ),
    );
  }

  // Linke Spalte: ↑ / Anfasser / ↓. Der Anfasser ist zugleich der zuverlässige
  // Auslöser für das Zeilen-Kontextmenü (Rechtsklick + langer Druck auf Android),
  // ohne die Textauswahl in den Zellen zu stören.
  Widget _arrows(int index, Color color) {
    final l = AppLocalizations.of(context)!;
    final last = _rows.length - 1;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onSecondaryTapDown: (d) => _showRowMenu(index, d.globalPosition),
      onLongPressStart: (d) => _showRowMenu(index, d.globalPosition),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _iconBtn(
            Icons.keyboard_arrow_up,
            l.moveUp,
            index > 0 ? () => _moveRow(index, -1) : null,
            color,
          ),
          // Anfasser für Drag&Drop. Auf Desktop direkt mit der Maus ziehbar.
          // Auf Touch (Android) KEIN Sofort-Drag hier – das kollidierte mit dem
          // Long-Press fürs Kontextmenü, sodass Ziehen gar nicht mehr ging.
          // Touch verschiebt stattdessen über das Kontextmenü → „Verschieben"
          // (Verschiebe-Modus, s. _buildRow/_moveOverlay).
          _buildDragHandle(index, color),
          _iconBtn(
            Icons.keyboard_arrow_down,
            l.moveDown,
            index < last ? () => _moveRow(index, 1) : null,
            color,
          ),
        ],
      ),
    );
  }

  // Anfasser-Icon. Nur auf Desktop in einen ReorderableDragStartListener gehüllt
  // (Maus-Sofort-Drag); auf Touch ein reines Icon, damit der Long-Press fürs
  // Kontextmenü greift (Touch zieht über den Verschiebe-Modus).
  Widget _buildDragHandle(int index, Color color) {
    final handle = Padding(
      padding: EdgeInsets.symmetric(vertical: _narrow ? 1 : 2),
      child: Icon(
        Icons.drag_indicator,
        size: _iconSize,
        color: color.withValues(alpha: 0.55),
      ),
    );
    if (!_isDesktop) return handle;
    return ReorderableDragStartListener(
      index: index,
      child: MouseRegion(cursor: SystemMouseCursors.grab, child: handle),
    );
  }

  Widget _iconBtn(
      IconData icon, String tooltip, VoidCallback? onPressed, Color color) {
    return IconButton(
      iconSize: _iconSize,
      padding: EdgeInsets.all(_narrow ? 1 : 3),
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(),
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(
        icon,
        size: _iconSize,
        color: color.withValues(alpha: onPressed == null ? 0.2 : 0.6),
      ),
    );
  }

  Widget _cell(int row, int col, String label, Color cellTextColor) {
    final marked = _marked[row];
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: BorderSide(color: cellTextColor.withValues(alpha: 0.25)),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      child: TextField(
        controller: _rows[row][col],
        focusNode: _focus[row][col],
        onChanged: (_) => _emitChange(),
        maxLines: null,
        textCapitalization: TextCapitalization.sentences,
        style: TextStyle(
          fontSize: 13 * widget.fontScale,
          color: cellTextColor.withValues(alpha: marked ? 0.55 : 1.0),
          decoration: marked ? TextDecoration.lineThrough : null,
          decorationColor: cellTextColor,
          decorationThickness: 2,
        ),
        decoration: InputDecoration(
          isDense: true,
          // Keine Füllfarbe: die Zelle zeigt die Notiz-/Zeilenfarbe, nur der
          // Rahmen umgibt sie. Sonst dunkle Theme-Füllung über der Notizfarbe.
          filled: false,
          hintText: label,
          hintStyle: TextStyle(
            color: cellTextColor.withValues(alpha: 0.35),
            fontSize: 11 * widget.fontScale,
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          border: border,
          enabledBorder: border,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(color: cellTextColor.withValues(alpha: 0.6)),
          ),
        ),
      ),
    );
  }
}
