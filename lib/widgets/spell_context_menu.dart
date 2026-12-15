import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';

import '../services/spell_check_service.dart';
import 'formatted_text_controller.dart';

/// Fehler, für den das Kontextmenü gerade aufgeht, oder null.
///
/// Rechtsklick (Desktop): das Wort unter der Maus – die Schreibmarke bleibt
/// dabei stehen, wie im Windows-Editor. Langes Drücken (Android): das
/// markierte Wort. Sonst das Wort an der Schreibmarke.
SpellIssue? spellIssueForMenu(EditableTextState state) {
  final controller = state.widget.controller;
  if (controller is! FormattedTextController ||
      controller.spellService == null ||
      controller.spellIssues.isEmpty) {
    return null;
  }
  final sel = state.textEditingValue.selection;
  if (sel.isValid && !sel.isCollapsed) {
    for (final issue in controller.spellIssues) {
      if (issue.start <= sel.start && sel.end <= issue.end) return issue;
    }
  }
  final tap = state.renderEditable.lastSecondaryTapDownPosition;
  if (tap != null) {
    final pos = state.renderEditable.getPositionForPoint(tap);
    return controller.spellIssueAt(pos.offset);
  }
  if (sel.isValid && sel.isCollapsed) {
    return controller.spellIssueAt(sel.baseOffset);
  }
  return null;
}

/// Kontextmenü auf einem rot unterwellten Wort: oben die Vorschläge,
/// „Zum Wörterbuch hinzufügen“ (nur Windows), „Ignorieren“, darunter die
/// gewohnten Einträge. Die Vorschläge holt es beim Öffnen (Windows braucht
/// dafür wenige Millisekunden); bis dahin steht nur der Rest da.
class SpellContextMenu extends StatefulWidget {
  const SpellContextMenu({
    super.key,
    required this.editableTextState,
    required this.issue,
    required this.otherItems,
  });

  final EditableTextState editableTextState;
  final SpellIssue issue;
  final List<ContextMenuButtonItem> otherItems;

  @override
  State<SpellContextMenu> createState() => _SpellContextMenuState();
}

class _SpellContextMenuState extends State<SpellContextMenu> {
  /// Höchstens so viele Vorschläge (der Rest wäre nur Rauschen).
  static const int _maxShown = 5;

  late final FormattedTextController _controller =
      widget.editableTextState.widget.controller as FormattedTextController;
  late final SpellingService _service = _controller.spellService!;
  late final String _language = _controller.spellLanguage;
  late final String _word;
  List<String>? _suggestions;

  @override
  void initState() {
    super.initState();
    final text = _controller.text;
    final issue = widget.issue;
    _word = issue.end <= text.length ? text.substring(issue.start, issue.end) : '';
    _suggestions = _service.cachedSuggestions(issue, _word, _language);
    if (_suggestions == null) {
      _service.suggestionsFor(issue, _word, _language).then((list) {
        if (mounted) setState(() => _suggestions = list);
      });
    }
  }

  /// Steht an der Stelle noch dasselbe Wort? (Sonst nichts ersetzen.)
  bool get _stillThere {
    final text = widget.editableTextState.textEditingValue.text;
    final issue = widget.issue;
    return _word.isNotEmpty &&
        issue.end <= text.length &&
        text.substring(issue.start, issue.end) == _word;
  }

  void _replaceRange(int start, int end, String replacement) {
    final state = widget.editableTextState;
    final value = state.textEditingValue;
    state.userUpdateTextEditingValue(
      TextEditingValue(
        text: value.text.replaceRange(start, end, replacement),
        selection: TextSelection.collapsed(offset: start + replacement.length),
      ),
      SelectionChangedCause.toolbar,
    );
  }

  void _replace(String suggestion) {
    final state = widget.editableTextState;
    if (_stillThere) {
      _replaceRange(widget.issue.start, widget.issue.end, suggestion);
    }
    state.hideToolbar();
  }

  // Doppeltes Wort samt Leerzeichen davor löschen.
  void _deleteWord() {
    final state = widget.editableTextState;
    if (_stillThere) {
      final text = state.textEditingValue.text;
      var start = widget.issue.start;
      while (start > 0 && (text[start - 1] == ' ' || text[start - 1] == '\t')) {
        start--;
      }
      _replaceRange(start, widget.issue.end, '');
    }
    state.hideToolbar();
  }

  void _addToDictionary() {
    widget.editableTextState.hideToolbar();
    if (_word.isNotEmpty) _service.addWord(_word, _language);
  }

  void _ignore() {
    widget.editableTextState.hideToolbar();
    if (_word.isNotEmpty) _service.ignoreWord(_word);
  }

  static bool get _isDesktop =>
      !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final suggestions = _suggestions;
    final spellItems = <ContextMenuButtonItem>[
      if (widget.issue.deleteWord)
        ContextMenuButtonItem(
          label: l10n.spellDeleteRepeated,
          onPressed: _deleteWord,
        )
      else ...[
        for (final s in (suggestions ?? const <String>[]).take(_maxShown))
          ContextMenuButtonItem(label: s, onPressed: () => _replace(s)),
        if (suggestions != null && suggestions.isEmpty)
          ContextMenuButtonItem(label: l10n.spellNoSuggestions, onPressed: null),
      ],
      if (_service.canAddWords)
        ContextMenuButtonItem(
          label: l10n.spellAddToDictionary,
          onPressed: _addToDictionary,
        ),
      ContextMenuButtonItem(label: l10n.spellIgnore, onPressed: _ignore),
    ];
    final anchors = widget.editableTextState.contextMenuAnchors;
    if (!_isDesktop || widget.otherItems.isEmpty) {
      return AdaptiveTextSelectionToolbar.buttonItems(
        anchors: anchors,
        buttonItems: [...spellItems, ...widget.otherItems],
      );
    }
    // Desktop: senkrechte Liste – Trennlinie zwischen Rechtschreibung und den
    // gewohnten Einträgen.
    return AdaptiveTextSelectionToolbar(
      anchors: anchors,
      children: [
        ...AdaptiveTextSelectionToolbar.getAdaptiveButtons(context, spellItems),
        const Divider(height: 9, thickness: 1),
        ...AdaptiveTextSelectionToolbar.getAdaptiveButtons(
            context, widget.otherItems),
      ],
    );
  }
}
