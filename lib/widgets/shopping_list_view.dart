import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/shopping_list.dart';
import 'find_bar.dart';
import 'formatted_text_controller.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';

/// Editierbare Einkaufsliste. Zwei Sektionen:
///  - **Einkaufsliste** (oben): je Artikel eine Zeile mit Anfasser, Bezeichnung,
///    einer Mengensteuerung (−/+) und einer Checkbox. Häkchen setzen =
///    „erledigt".
///  - **Erledigt** (unten, einklappbar): abgehakte Artikel. Häkchen entfernen
///    holt den Artikel zurück in die Einkaufsliste – so muss man wiederkehrende
///    Einkäufe nicht neu tippen, sondern nur wieder anhaken.
///
/// **Vorschläge beim Tippen** (seit 1.43.0): Passt der eingetippte Text zu
/// erledigten Artikeln, stehen sie direkt unter der Eingabezeile. Antippen (am
/// PC auch ↓ und Enter) holt den Artikel samt Menge in diese Zeile; unter
/// „Erledigt" verschwindet er. Bewusst in der Liste statt als schwebendes Menü:
/// das wäre im kleinen Notizzettel abgeschnitten und am Handy hinter der
/// Tastatur.
///
/// **Reihenfolge** (wie bei der Autopool-Tabelle):
///  - Drag&Drop am Anfasser links. Auf Desktop sofort mit der Maus, auf Touch
///    per langem Druck. Anders als beim Autopool braucht es hier KEINEN
///    Verschiebe-Modus über ein Kontextmenü: die Einkaufszeile hat kein
///    Kontextmenü, mit dem der Long-Press kollidieren könnte.
///  - Alphabetisch sortieren über den Knopf neben „Artikel hinzufügen"
///    (einmalige Aktion, wechselt zwischen A–Z und Z–A – danach lässt sich von
///    Hand weiter umsortieren).
/// Nur die AKTIVE Liste ist umsortierbar; in der Erledigt-Sektion hat die
/// Reihenfolge keine Bedeutung (sie wird beim Sortieren aber mit sortiert).
///
/// Wird im Vollbild-Editor und im Windows/Linux-Sticky-Fenster verwendet. Über
/// einen [GlobalKey] auf [ShoppingListViewState] können Eltern den aktuellen
/// Stand auslesen ([currentJson]), den Fokus prüfen ([hasFocus]) und externe
/// Änderungen einspielen ([setData]) – genau wie bei der Autopool-Tabelle.
class ShoppingListView extends StatefulWidget {
  final String initialData;
  final ValueChanged<String> onChanged;
  final Color textColor;
  final double fontScale;

  const ShoppingListView({
    super.key,
    required this.initialData,
    required this.onChanged,
    this.textColor = Colors.black87,
    this.fontScale = 1.0,
  });

  @override
  State<ShoppingListView> createState() => ShoppingListViewState();
}

/// Ein Artikel im Bearbeitungszustand: Controller/Fokus fürs Namensfeld plus
/// Menge und Erledigt-Flag.
class _ItemCtrl {
  // Formatiert wird hier nichts – der Controller hebt die Suchtreffer hervor.
  final FormattedTextController controller;
  final FocusNode focus;
  // Zeile unter „Erledigt“ (dort Text statt Feld), um dorthin zu scrollen.
  final GlobalKey doneRow = GlobalKey();
  int quantity;
  bool done;

  _ItemCtrl({required String name, required this.quantity, required this.done})
      : controller = FormattedTextController(text: name),
        focus = FocusNode();

  void dispose() {
    controller.dispose();
    focus.dispose();
  }
}

class ShoppingListViewState extends State<ShoppingListView> {
  final List<_ItemCtrl> _items = [];
  bool _completedExpanded = true;
  // Richtung des NÄCHSTEN Sortierlaufs (der Knopf zeigt sie im Tooltip an).
  bool _sortAscending = true;
  // Zeile, in der gerade getippt wird (nur sie zeigt Vorschläge). Bloßes
  // Hineinklicken in einen Artikel reicht nicht, sonst störten sie dort.
  _ItemCtrl? _suggestFor;
  // Per Pfeiltaste gewählter Vorschlag, -1 = keiner (Enter = neue Zeile).
  int _highlighted = -1;

  /// Nur für Tests: erzwingt den Desktop- (`true`) bzw. Touch-Zweig (`false`).
  /// `null` = echte Plattform. Nötig, weil `Platform.is…` im Test immer die
  /// Rechner-Plattform meldet – der Touch-Pfad wäre auf Windows sonst gar
  /// nicht prüfbar (und genau dort saß der Fehler mit dem Tooltip).
  @visibleForTesting
  static bool? debugForceDesktop;

  bool get _isDesktop =>
      debugForceDesktop ??
      (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

  @override
  void initState() {
    super.initState();
    _build(ShoppingListData.fromJsonString(widget.initialData));
  }

  _ItemCtrl _newItem({String name = '', int quantity = 1, bool done = false}) {
    final item = _ItemCtrl(name: name, quantity: quantity, done: done);
    // Feld verlassen → Vorschläge weg.
    item.focus.addListener(() {
      if (mounted && !item.focus.hasFocus && _suggestFor == item) {
        setState(_clearSuggestions);
      }
    });
    return item;
  }

  void _build(ShoppingListData data) {
    _disposeItems();
    _items.clear();
    _clearSuggestions();
    for (final i in data.items) {
      _items.add(_newItem(name: i.name, quantity: i.quantity, done: i.done));
    }
    // Ganz leere Liste (z.B. neue Notiz): eine leere Startzeile zeigen, damit
    // man sofort lostippen kann – analog zur Autopool-Tabelle. Wird beim
    // Speichern ohnehin verworfen, solange nichts eingetragen wird.
    if (_items.isEmpty) {
      _items.add(_newItem());
    }
  }

  void _disposeItems() {
    for (final i in _items) {
      i.dispose();
    }
  }

  @override
  void dispose() {
    _disposeItems();
    _findChanges.dispose();
    super.dispose();
  }

  // --- Öffentliche API (für externe Aktualisierung, v.a. Sticky-Fenster) ---

  /// True, wenn gerade in irgendeinem Artikelfeld getippt wird.
  bool get hasFocus => _items.any((i) => i.focus.hasFocus);

  final ValueNotifier<int> _findChanges = ValueNotifier(0);

  /// Für die Suchleiste: meldet, dass sich [findFields] geändert haben kann.
  Listenable get findChanges => _findChanges;

  /// Artikel in der Reihenfolge der Anzeige: Einkaufsliste, dann „Erledigt“.
  List<FindField> get findFields => [
        for (final i in _items)
          if (!i.done) FindField(i.controller, i.focus),
        for (final i in _items)
          if (i.done)
            FindField(i.controller, i.focus, onReveal: () => _revealDone(i)),
      ];

  void _revealDone(_ItemCtrl item) {
    if (!_completedExpanded) {
      setState(() => _completedExpanded = true);
      WidgetsBinding.instance.addPostFrameCallback((_) => _revealDone(item));
      return;
    }
    final row = item.doneRow.currentContext?.findRenderObject();
    row?.showOnScreen(rect: row.paintBounds.inflate(40));
  }

  // Jede Änderung an den Zeilen läuft über setState.
  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _findChanges.value++;
  }

  /// Aktueller Stand als JSON-String (für Speichern). Leere Zeilen (kein Name)
  /// werden weggelassen – sie sind nur UI-Platzhalter einer neuen Zeile.
  String get currentJson => _toData().toJsonString();

  /// Inhalt durch externe Daten ersetzen (nur aufrufen, wenn nicht fokussiert).
  void setData(String json) {
    setState(() => _build(ShoppingListData.fromJsonString(json)));
  }

  ShoppingListData _toData() => ShoppingListData([
        for (final i in _items)
          if (i.controller.text.trim().isNotEmpty)
            ShoppingItem(i.controller.text.trim(),
                quantity: i.quantity, done: i.done),
      ]);

  void _emitChange() => widget.onChanged(currentJson);

  // --- Aktionen ---

  void _addItem() {
    final item = _newItem();
    setState(() => _items.add(item));
    _emitChange();
    // Direkt ins neue Feld springen, damit man sofort lostippen kann.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) item.focus.requestFocus();
    });
  }

  void _clearSuggestions() {
    _suggestFor = null;
    _highlighted = -1;
  }

  void _onNameChanged(_ItemCtrl item) {
    setState(() {
      _suggestFor = item;
      _highlighted = -1;
    });
    _emitChange();
  }

  /// Erledigte Artikel, die zum Text der gerade bearbeiteten Zeile passen.
  List<_ItemCtrl> _suggestionsFor(_ItemCtrl item) {
    if (_suggestFor != item) return const [];
    final completed = [for (final i in _items) if (i.done) i];
    return [
      for (final index in matchShoppingNames(item.controller.text,
          [for (final i in completed) i.controller.text]))
        completed[index],
    ];
  }

  /// Vorschlag übernehmen: Der erledigte Artikel wandert in die Zeile, in der
  /// getippt wird. Deren Feld bleibt dasselbe, damit Fokus und Handy-Tastatur
  /// stehen bleiben. Eine hier schon eingestellte Menge geht vor.
  void _useSuggestion(_ItemCtrl item, _ItemCtrl suggestion) {
    final name = suggestion.controller.text.trim();
    setState(() {
      item.controller.value = TextEditingValue(
        text: name,
        selection: TextSelection.collapsed(offset: name.length),
      );
      if (item.quantity == 1) item.quantity = suggestion.quantity;
      _items.remove(suggestion);
      _clearSuggestions();
    });
    suggestion.dispose();
    _emitChange();
  }

  void _setQuantity(_ItemCtrl item, int delta) {
    final next = (item.quantity + delta).clamp(1, 9999);
    if (next == item.quantity) return;
    setState(() => item.quantity = next);
    _emitChange();
  }

  void _toggleDone(_ItemCtrl item) {
    setState(() => item.done = !item.done);
    // Fokus abgeben, damit die Tastatur nicht offen bleibt, während die Zeile
    // in die andere Sektion wandert.
    item.focus.unfocus();
    _emitChange();
  }

  void _deleteItem(_ItemCtrl item) {
    setState(() {
      _items.remove(item);
      if (_suggestFor == item) _clearSuggestions();
    });
    item.dispose();
    _emitChange();
  }

  /// Umsortieren der AKTIVEN Liste per Drag&Drop (Logik in
  /// [reorderActiveItems], damit sie ohne UI testbar ist).
  void _reorderActive(int oldIndex, int newIndex) {
    final next =
        reorderActiveItems(_items, (i) => i.done, oldIndex, newIndex);
    setState(() {
      _items
        ..clear()
        ..addAll(next);
    });
    _emitChange();
  }

  /// Alle Artikel alphabetisch sortieren; die Richtung wechselt bei jedem Druck.
  /// Sortiert wird die flache Liste – dadurch stehen sowohl die aktiven als auch
  /// die erledigten Artikel in ihrer jeweiligen Sektion alphabetisch.
  void _sortAlphabetically() {
    setState(() {
      final ascending = _sortAscending;
      _items.sort((a, b) => compareShoppingNames(
            a.controller.text,
            b.controller.text,
            ascending: ascending,
          ));
      _sortAscending = !ascending;
    });
    _emitChange();
  }

  Color get _tc => widget.textColor;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final active = [for (final i in _items) if (!i.done) i];
    final completed = [for (final i in _items) if (i.done) i];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // shrinkWrap + NeverScrollable, weil das Ganze in einer äußeren
        // SingleChildScrollView steckt (Editor wie Sticky-Fenster) – genau wie
        // bei der Autopool-Tabelle.
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: active.length,
          onReorderItem: _reorderActive,
          proxyDecorator: (child, index, animation) => Material(
            color: Colors.transparent,
            elevation: 6,
            borderRadius: BorderRadius.circular(8),
            child: child,
          ),
          itemBuilder: (context, i) => KeyedSubtree(
            key: ObjectKey(active[i]),
            child: _activeRow(active[i], i),
          ),
        ),
        const SizedBox(height: 4),
        _actionRow(l),
        if (completed.isNotEmpty) ...[
          const SizedBox(height: 8),
          _completedHeader(l, completed.length),
          if (_completedExpanded)
            for (final item in completed) _completedRow(item),
        ],
      ],
    );
  }

  // Zeile in der aktiven Einkaufsliste:
  // [ ⠿ ] [ Artikel ] [ − Menge + ] [ ☐ ] [ 🗑 ]
  // darunter beim Tippen die Vorschläge aus „Erledigt".
  Widget _activeRow(_ItemCtrl item, int index) {
    final suggestions = _suggestionsFor(item);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _dragHandle(index),
              Expanded(child: _nameField(item, suggestions)),
              const SizedBox(width: 4),
              _quantityControl(item),
              const SizedBox(width: 2),
              _checkbox(item),
              _deleteButton(item),
            ],
          ),
          if (suggestions.isNotEmpty) _suggestionBar(item, suggestions),
        ],
      ),
    );
  }

  // Gehört per TextFieldTapRegion zum Textfeld: Sonst nähme am PC schon das
  // Drücken der Maustaste dem Feld den Fokus und die Vorschläge wären weg,
  // bevor der Klick ankommt.
  Widget _suggestionBar(_ItemCtrl item, List<_ItemCtrl> suggestions) {
    return TextFieldTapRegion(
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(_isDesktop ? 20 : 42, 6, 4, 6),
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var i = 0; i < suggestions.length; i++)
              _suggestionChip(item, suggestions[i], i == _highlighted),
          ],
        ),
      ),
    );
  }

  Widget _suggestionChip(
      _ItemCtrl item, _ItemCtrl suggestion, bool highlighted) {
    final radius = BorderRadius.circular(16);
    final qty = suggestion.quantity > 1 ? ' ×${suggestion.quantity}' : '';
    return Material(
      color: _tc.withValues(alpha: highlighted ? 0.22 : 0.08),
      borderRadius: radius,
      child: InkWell(
        canRequestFocus: false,
        borderRadius: radius,
        onTap: () => _useSuggestion(item, suggestion),
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: 12, vertical: _isDesktop ? 6 : 9),
          child: Text(
            '${suggestion.controller.text.trim()}$qty',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 14 * widget.fontScale, color: _tc),
          ),
        ),
      ),
    );
  }

  // Mit Vorschlägen rollt das Feld weiter hoch, sonst lägen sie am Handy hinter
  // der Tastatur. Platz für drei Reihen, aber nie so viel, dass das Feld selbst
  // oben hinausrutscht (Handy quer). viewInsets aus der View: Im Scaffold steht
  // die Tastaturhöhe nicht mehr in der MediaQuery.
  double _suggestionScrollRoom() {
    final row = MediaQuery.textScalerOf(context).scale(20 * widget.fontScale) +
        (_isDesktop ? 12 : 18) +
        6;
    final view = View.of(context);
    // Sichtbare Höhe zwischen Statusleiste und Tastatur, davon ab: Titelleiste
    // und das Eingabefeld selbst.
    final free = (view.physicalSize.height -
                view.viewInsets.bottom -
                view.viewPadding.top) /
            view.devicePixelRatio -
        110;
    return math.max(20, math.min(24 + 3 * row, free));
  }

  // Tasten nur belegen, solange Vorschläge da sind; Enter nur, wenn einer per
  // Pfeiltaste gewählt ist (sonst legt Enter wie immer die nächste Zeile an).
  Map<ShortcutActivator, VoidCallback> _suggestionKeys(
      _ItemCtrl item, List<_ItemCtrl> suggestions) {
    if (suggestions.isEmpty) return const {};
    final chosen = _highlighted >= 0 && _highlighted < suggestions.length
        ? suggestions[_highlighted]
        : null;
    void choose() => _useSuggestion(item, chosen!);
    return {
      const SingleActivator(LogicalKeyboardKey.arrowDown): () => setState(() =>
          _highlighted = (_highlighted + 1).clamp(0, suggestions.length - 1)),
      if (chosen != null) ...{
        const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
            setState(() => _highlighted--),
        const SingleActivator(LogicalKeyboardKey.enter): choose,
        const SingleActivator(LogicalKeyboardKey.numpadEnter): choose,
      },
      const SingleActivator(LogicalKeyboardKey.escape): () =>
          setState(_clearSuggestions),
    };
  }

  // Zeile in der Erledigt-Liste: [ ✓ Artikel (durchgestrichen) ] [ ×N ] [ ☑ ] [ 🗑 ]
  // Häkchen entfernen holt den Artikel zurück in die Einkaufsliste.
  Widget _completedRow(_ItemCtrl item) {
    return Padding(
      key: item.doneRow,
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              // Über den Controller gezeichnet, damit Suchtreffer auch hier
              // hervorgehoben sind.
              child: ListenableBuilder(
                listenable: item.controller,
                builder: (context, _) => Text.rich(
                  item.controller.buildTextSpan(
                    context: context,
                    style: TextStyle(
                      fontSize: 15 * widget.fontScale,
                      color: _tc.withValues(alpha: 0.55),
                      decoration: TextDecoration.lineThrough,
                      decorationColor: _tc.withValues(alpha: 0.55),
                    ),
                    withComposing: false,
                  ),
                ),
              ),
            ),
          ),
          if (item.quantity > 1)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                '×${item.quantity}',
                style: TextStyle(
                  fontSize: 13 * widget.fontScale,
                  color: _tc.withValues(alpha: 0.55),
                ),
              ),
            ),
          _checkbox(item),
          _deleteButton(item),
        ],
      ),
    );
  }

  // Anfasser fürs Umsortieren. Desktop: sofortiges Maus-Drag. Touch: langer
  // Druck startet DIREKT das Ziehen – anders als beim Autopool braucht es
  // keinen Umweg über ein Kontextmenü, weil die Einkaufszeile keine weitere
  // Long-Press-Aktion hat.
  //
  // KEIN Tooltip auf Touch (war real ein Bug in 1.31.2): Flutter löst Tooltips
  // auf Touch-Geräten per LANGEM DRUCK aus – die Sprechblase „Verschieben"
  // gewann damit gegen den Drag-Listener, das Ziehen kam nie zustande und die
  // Blase sah aus wie ein Knopf, der nichts tut. Auf Desktop erscheint der
  // Tooltip beim Überfahren mit der Maus und stört das Ziehen nicht.
  Widget _dragHandle(int index) {
    final icon = Icon(
      Icons.drag_indicator,
      size: 18,
      color: _tc.withValues(alpha: 0.45),
    );

    if (_isDesktop) {
      final l = AppLocalizations.of(context)!;
      return ReorderableDragStartListener(
        index: index,
        child: MouseRegion(
          cursor: SystemMouseCursors.grab,
          // Bewusst derselbe Text wie beim Autopool („Verschieben") – gleiche
          // Geste, gleiche Benennung; kein zusätzlicher Übersetzungsschlüssel.
          child: Tooltip(
            message: l.autopoolMoveRow,
            child: Padding(
              padding: const EdgeInsets.only(right: 2),
              child: icon,
            ),
          ),
        ),
      );
    }

    // Touch: größere Trefferfläche. Das 18-px-Symbol allein ist mit dem Finger
    // kaum zu halten, und daneben liegt sofort das Textfeld – ein Fehlgriff
    // landet dort im Text statt im Ziehen.
    return ReorderableDelayedDragStartListener(
      index: index,
      child: Padding(
        padding: const EdgeInsets.only(right: 2),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(child: icon),
        ),
      ),
    );
  }

  Widget _nameField(_ItemCtrl item, List<_ItemCtrl> suggestions) {
    final l = AppLocalizations.of(context)!;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: _tc.withValues(alpha: 0.25)),
    );
    final field = TextField(
      controller: item.controller,
      focusNode: item.focus,
      onChanged: (_) => _onNameChanged(item),
      scrollPadding: EdgeInsets.fromLTRB(
          20, 20, 20, suggestions.isEmpty ? 20 : _suggestionScrollRoom()),
      // Enter im Artikelfeld legt gleich die nächste Zeile an (flott mehrere
      // Artikel eintippen), statt einen Zeilenumbruch im Feld einzufügen.
      textInputAction: TextInputAction.next,
      onSubmitted: (_) => _addItem(),
      maxLines: 1,
      textCapitalization: TextCapitalization.sentences,
      style: TextStyle(fontSize: 15 * widget.fontScale, color: _tc),
      decoration: InputDecoration(
        isDense: true,
        filled: false,
        hintText: l.shoppingItemHint,
        hintStyle: TextStyle(
          color: _tc.withValues(alpha: 0.35),
          fontSize: 14 * widget.fontScale,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        border: border,
        enabledBorder: border,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: _tc.withValues(alpha: 0.6)),
        ),
      ),
    );
    return CallbackShortcuts(
      bindings: _suggestionKeys(item, suggestions),
      child: field,
    );
  }

  // Kompakte Mengensteuerung: − Zahl +
  Widget _quantityControl(_ItemCtrl item) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _tc.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _qtyButton(
            Icons.remove,
            item.quantity > 1 ? () => _setQuantity(item, -1) : null,
          ),
          Container(
            constraints: const BoxConstraints(minWidth: 22),
            alignment: Alignment.center,
            child: Text(
              '${item.quantity}',
              style: TextStyle(
                fontSize: 14 * widget.fontScale,
                fontWeight: FontWeight.w600,
                color: _tc,
              ),
            ),
          ),
          _qtyButton(Icons.add, () => _setQuantity(item, 1)),
        ],
      ),
    );
  }

  Widget _qtyButton(IconData icon, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(
          icon,
          size: 18,
          color: _tc.withValues(alpha: onTap == null ? 0.25 : 0.75),
        ),
      ),
    );
  }

  Widget _checkbox(_ItemCtrl item) {
    return Checkbox(
      value: item.done,
      onChanged: (_) => _toggleDone(item),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      side: BorderSide(color: _tc.withValues(alpha: 0.6), width: 2),
      fillColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? _tc.withValues(alpha: 0.85)
              : Colors.transparent),
      checkColor: _contrastOn(_tc),
    );
  }

  Widget _deleteButton(_ItemCtrl item) {
    final l = AppLocalizations.of(context)!;
    return IconButton(
      icon: const Icon(Icons.close),
      iconSize: 18,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.all(4),
      constraints: const BoxConstraints(),
      tooltip: l.shoppingDeleteItem,
      color: _tc.withValues(alpha: 0.45),
      onPressed: () => _deleteItem(item),
    );
  }

  // „Artikel hinzufügen" links, Sortier-Knopf rechts. Der Sortier-Knopf steht
  // erst ab zwei Artikeln zur Verfügung – vorher ist er sinnlos und nimmt im
  // schmalen Sticky-Fenster nur Platz weg.
  Widget _actionRow(AppLocalizations l) {
    final sortable =
        _items.where((i) => i.controller.text.trim().isNotEmpty).length > 1;
    return Row(
      // spaceBetween statt Spacer: Der Knopf darf die ganze Breite nutzen (mit
      // Spacer bekam er nur die Hälfte → „Artikel hi…“ bei großer Schrift).
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Flexible: im schmalen Sticky-Fenster wird die Beschriftung kleiner,
        // statt die Zeile überlaufen zu lassen.
        Flexible(child: _addButton(l)),
        if (sortable)
          IconButton(
            icon: const Icon(Icons.sort_by_alpha),
            iconSize: 20,
            visualDensity: VisualDensity.compact,
            tooltip: _sortAscending ? l.shoppingSortAZ : l.shoppingSortZA,
            color: _tc.withValues(alpha: 0.7),
            onPressed: _sortAlphabetically,
          ),
      ],
    );
  }

  Widget _addButton(AppLocalizations l) {
    return InkWell(
      onTap: _addItem,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add, size: 20, color: _tc),
            const SizedBox(width: 8),
            // Lieber etwas kleiner als „Artikel …“.
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  l.shoppingAddItem,
                  softWrap: false,
                  style: TextStyle(color: _tc, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _completedHeader(AppLocalizations l, int count) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: InkWell(
        onTap: () => setState(() => _completedExpanded = !_completedExpanded),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            children: [
              Icon(
                _completedExpanded
                    ? Icons.expand_more
                    : Icons.chevron_right,
                size: 22,
                color: _tc.withValues(alpha: 0.7),
              ),
              const SizedBox(width: 4),
              Text(
                l.shoppingCompleted(count),
                style: TextStyle(
                  fontSize: 13 * widget.fontScale,
                  fontWeight: FontWeight.bold,
                  color: _tc.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Divider(color: _tc.withValues(alpha: 0.2), height: 1),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Kontrastfarbe (Häkchen) auf einer gegebenen Füllfarbe.
  Color _contrastOn(Color c) =>
      ThemeData.estimateBrightnessForColor(c) == Brightness.dark
          ? Colors.white
          : Colors.black;
}
