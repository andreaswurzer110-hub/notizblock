import 'package:flutter/material.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';

import '../utils/version_compare.dart';

/// Text einer früheren Version, verglichen mit der aktuellen Notiz.
///
/// Gleiche Zeilen stehen normal da. Abweichende stehen in einem farbigen Kasten
/// mit Beschriftung („Nur in dieser Version“ / „Nur in der aktuellen Notiz“) –
/// die Farbe allein wäre für Farbenblinde zu wenig. Beim Öffnen rollt die
/// Ansicht zur ersten Abweichung.
class VersionDiffView extends StatefulWidget {
  final String versionTitle;
  final String versionText;
  final String currentTitle;
  final String currentText;

  const VersionDiffView({
    super.key,
    required this.versionTitle,
    required this.versionText,
    required this.currentTitle,
    required this.currentText,
  });

  @override
  State<VersionDiffView> createState() => _VersionDiffViewState();
}

class _VersionDiffViewState extends State<VersionDiffView> {
  final _firstChange = GlobalKey();
  late final List<DiffBlock> _title =
      diffText(widget.versionTitle.trim(), widget.currentTitle.trim());
  late final List<DiffBlock> _text =
      diffText(widget.versionText, widget.currentText);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _firstChange.currentContext;
      if (target != null) Scrollable.ensureVisible(target, alignment: 0.2);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final all = [..._title, ..._text];
    final first = all.indexWhere((b) => b.kind != DiffKind.same);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (first < 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(l10n.versionSameText,
                  style: TextStyle(fontSize: 12, color: theme.hintColor)),
            ),
          for (var i = 0; i < all.length; i++) ...[
            // Anker VOR dem Kasten: An einem Kasten, der höher als das Fenster
            // ist, rollt ensureVisible sonst am Anfang vorbei.
            if (i == first) SizedBox(key: _firstChange),
            Padding(
              padding: EdgeInsets.only(bottom: i < _title.length ? 8 : 0),
              child: _block(all[i], theme, l10n, bold: i < _title.length),
            ),
          ],
        ],
      ),
    );
  }

  Widget _block(DiffBlock block, ThemeData theme, AppLocalizations l10n,
      {required bool bold}) {
    final weight = bold ? FontWeight.bold : null;
    if (block.kind == DiffKind.same) {
      return Text(block.text, style: TextStyle(fontWeight: weight));
    }
    final scheme = theme.colorScheme;
    final here = block.kind == DiffKind.onlyVersion;
    final onColor =
        here ? scheme.onTertiaryContainer : scheme.onPrimaryContainer;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
      decoration: BoxDecoration(
        color: here ? scheme.tertiaryContainer : scheme.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            here ? l10n.versionOnlyHere : l10n.versionOnlyCurrent,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w600, color: onColor),
          ),
          Text(block.text, style: TextStyle(fontWeight: weight, color: onColor)),
        ],
      ),
    );
  }
}
