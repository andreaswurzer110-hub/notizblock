import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/autopool.dart';
import '../models/note.dart';
import '../models/shopping_list.dart';
import '../providers/notes_provider.dart';
import '../services/database_service.dart';
import '../services/google_drive_service.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';
import '../utils/date_display.dart';
import '../utils/steuerzeichen.dart';
import '../utils/version_compare.dart';
import 'version_diff_view.dart';

/// Versionsverlauf einer Notiz: die in Google Drive liegenden früheren Stände
/// ansehen und bei Bedarf wiederherstellen.
///
/// Die Snapshots schreibt der Sync ohnehin bei jedem Hochladen (`history/`,
/// die neuesten 30 je Notiz). Sichtbar gemacht sind sie vor allem für den Fall,
/// dass zwei Geräte dieselbe Notiz geändert haben: dabei gewinnt die neuere
/// Fassung, die andere ist hier zu finden. Die Liste kennzeichnet deshalb den
/// aktuell angezeigten Stand, überschriebene Fassungen und den letzten
/// gemeinsamen Stand davor ([markVersions]); eine geöffnete Version zeigt die
/// Unterschiede zur aktuellen Notiz.
///
/// [onRestore] wird gebraucht, wenn kein [NotesProvider] verfügbar ist – etwa
/// im Sticky-Fenster, das ein eigener Prozess ohne Provider ist. Dort schreibt
/// der Aufrufer den Stand selbst (über den DatabaseService) und aktualisiert
/// seine Anzeige. Ohne Angabe läuft das Wiederherstellen über den Provider.
Future<void> showVersionHistory(
  BuildContext context,
  Note note, {
  Future<void> Function(Note version)? onRestore,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);

  if (!GoogleDriveService.instance.isSignedIn) {
    messenger.showSnackBar(SnackBar(
      content: Text(l10n.notSignedIn),
      behavior: SnackBarBehavior.floating,
    ));
    return;
  }

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => _VersionList(note: note, onRestore: onRestore),
  );
}

class _VersionList extends StatefulWidget {
  final Note note;
  final Future<void> Function(Note version)? onRestore;

  const _VersionList({required this.note, this.onRestore});

  @override
  State<_VersionList> createState() => _VersionListState();
}

class _VersionListState extends State<_VersionList> {
  late Future<_History> _future;

  /// So viele der neuesten Stände werden höchstens geladen, um den aktuellen
  /// zu finden (nur bei Snapshots vor 1.46.0 nötig).
  static const int _maxLookups = 5;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  /// Der Stand, den die Notiz jetzt hat. Kommt während der Anzeige ein Abgleich
  /// dazwischen, kennt ihn der Provider; das Sticky-Fenster hat keinen.
  Note get _current =>
      (widget.onRestore == null
          ? context.read<NotesProvider?>()?.getNoteById(widget.note.id)
          : null) ??
      widget.note;

  Future<_History> _load() async {
    final current = _current;
    final id = current.modifiedAt.toIso8601String();
    final drive = GoogleDriveService.instance;
    final versions = await drive.getNoteVersions(current.id);

    // Snapshots vor 1.46.0 nennen ihre Fassung nur im Inhalt. Der aktuelle
    // Stand ist fast immer einer der neuesten – nur dort nachsehen.
    for (var i = 0; i < versions.length && i < _maxLookups; i++) {
      if (versions.any((v) => v.version == id)) break;
      if (versions[i].version != null) continue;
      final note = await drive.loadNoteVersion(versions[i].fileId);
      if (note == null) continue;
      versions[i] = versions[i].withVersion(note.modifiedAt.toIso8601String());
    }

    // Noch nicht hochgeladen: Worauf der Stand aufsetzt, weiß die Datenbank.
    String? base;
    if (!versions.any((v) => v.version == id)) {
      try {
        base = await DatabaseService.instance.getSyncBase(current.id);
      } catch (e) {
        debugPrint('Basis für den Versionsverlauf nicht lesbar: $e');
      }
    }
    return _History(
      versions,
      markVersions(versions, current: id, currentBase: base),
      current,
    );
  }

  String _formatDate(DateTime d) =>
      DateDisplay.long(context, d);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 4),
              child: Row(
                children: [
                  const Icon(Icons.history),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.versionHistory,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(l10n.versionHistoryHint,
                    style: TextStyle(fontSize: 12, color: theme.hintColor)),
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: FutureBuilder<_History>(
                future: _future,
                builder: (ctx, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(l10n.versionHistoryFailed,
                          style: TextStyle(color: theme.hintColor)),
                    );
                  }
                  final history = snapshot.data!;
                  final versions = history.versions;
                  final marks = history.marks;
                  if (versions.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(l10n.versionHistoryEmpty,
                          style: TextStyle(color: theme.hintColor)),
                    );
                  }
                  // Steht der aktuelle Stand noch nicht im Verlauf (gerade erst
                  // geändert), bekommt er eine eigene Zeile obenauf.
                  final extra = marks.current == null ? 1 : 0;
                  return ListView.builder(
                    shrinkWrap: true,
                    itemCount: versions.length + extra,
                    itemBuilder: (ctx, index) {
                      if (index < extra) {
                        final title = history.current.title.trim();
                        return ListTile(
                          leading: const Icon(Icons.edit_note),
                          title: Text(_formatDate(history.current.modifiedAt)),
                          subtitle: _subtitle(
                            [if (title.isNotEmpty) title],
                            [_currentLabel(theme, l10n)],
                          ),
                        );
                      }
                      final i = index - extra;
                      final v = versions[i];
                      // Untertitel: von welchem Gerät der Stand stammt (bei
                      // Konflikten die entscheidende Information) + Titel.
                      final details = <String>[
                        if (v.device.isNotEmpty) v.device,
                        if (v.title.isNotEmpty) v.title,
                        if (v.deleted) l10n.versionDeletedMarker,
                      ];
                      return ListTile(
                        leading: Icon(v.deleted
                            ? Icons.delete_outline
                            : Icons.schedule),
                        title: Text(_formatDate(v.savedAt)),
                        subtitle: _subtitle(details, [
                          if (i == marks.current) _currentLabel(theme, l10n),
                          if (marks.diverged.contains(i))
                            _MarkLabel(
                              icon: Icons.call_split,
                              text: l10n.versionDiverged,
                              color: theme.colorScheme.errorContainer,
                              onColor: theme.colorScheme.onErrorContainer,
                            ),
                          if (marks.common.contains(i))
                            _MarkLabel(
                              icon: Icons.device_hub,
                              text: l10n.versionCommon,
                              color: theme.colorScheme.surfaceContainerHighest,
                              onColor: theme.colorScheme.onSurfaceVariant,
                            ),
                        ]),
                        onTap: () =>
                            _openVersion(v, isCurrent: i == marks.current),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _currentLabel(ThemeData theme, AppLocalizations l10n) => _MarkLabel(
        icon: Icons.visibility_outlined,
        text: l10n.versionCurrent,
        color: theme.colorScheme.primaryContainer,
        onColor: theme.colorScheme.onPrimaryContainer,
      );

  /// Gerät/Titel in einer Zeile, darunter die Kennzeichnungen.
  Widget? _subtitle(List<String> details, List<Widget> labels) {
    if (details.isEmpty && labels.isEmpty) return null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (details.isNotEmpty)
          Text(
            details.join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        if (labels.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Wrap(spacing: 6, runSpacing: 4, children: labels),
          ),
      ],
    );
  }

  /// Einen Stand laden und anzeigen; von dort aus wiederherstellbar.
  /// [isCurrent]: Die Notiz zeigt genau diesen Stand, es gibt nichts
  /// wiederherzustellen.
  Future<void> _openVersion(NoteVersion version,
      {bool isCurrent = false}) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final note = await GoogleDriveService.instance.loadNoteVersion(version.fileId);
    if (!mounted) return;
    if (note == null) {
      messenger.showSnackBar(SnackBar(
        content: Text(l10n.versionHistoryFailed),
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    final current = _current;

    final restore = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(_formatDate(version.savedAt)),
        content: SizedBox(
          width: 420,
          child: VersionDiffView(
            versionTitle: note.title,
            versionText: anzeigeText(_previewOf(note)),
            currentTitle: current.title,
            currentText: anzeigeText(_previewOf(current)),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.close)),
          if (!isCurrent)
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.versionRestore),
            ),
        ],
      ),
    );
    if (restore != true || !mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.versionRestore),
        content: Text(l10n.versionRestoreConfirm(_formatDate(version.savedAt))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.versionRestore),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    // Auf den aktuellen Notizstand anwenden. Der bisherige Inhalt geht dabei
    // NICHT verloren: Der nächste Sync legt ihn als eigenen Snapshot ab
    // (Push schreibt immer erst die Historie).
    if (widget.onRestore != null) {
      await widget.onRestore!(note); // z.B. Sticky-Fenster (kein Provider)
    } else {
      final provider = context.read<NotesProvider>();
      final current = provider.getNoteById(widget.note.id) ?? widget.note;
      await provider.updateNote(current.copyWith(
        title: note.title,
        content: note.content,
        autopoolData: note.autopoolData,
      ));
    }
    if (!mounted) return;
    Navigator.pop(context); // Verlaufsliste schließen
    messenger.showSnackBar(SnackBar(
      content: Text(l10n.versionRestored(_formatDate(version.savedAt))),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 3),
    ));
  }

  /// Lesbare Vorschau des Standes – bei Tabelle/Einkaufsliste aus der
  /// strukturierten Fassung, sonst der Text.
  String _previewOf(Note note) {
    if (note.isAutopool) {
      return AutopoolData.fromJsonString(note.autopoolData).toDisplayText();
    }
    if (note.isShopping) {
      return ShoppingListData.fromJsonString(note.autopoolData).toDisplayText();
    }
    return note.content;
  }
}

class _History {
  final List<NoteVersion> versions;
  final VersionMarks marks;
  final Note current;
  const _History(this.versions, this.marks, this.current);
}

/// Kleine farbige Kennzeichnung an einem Stand. Bricht bei großer Schrift um,
/// statt den Text zu kürzen.
class _MarkLabel extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final Color onColor;

  const _MarkLabel({
    required this.icon,
    required this.text,
    required this.color,
    required this.onColor,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: onColor),
            const SizedBox(width: 4),
            Flexible(
              child: Text(text, style: TextStyle(fontSize: 12, color: onColor)),
            ),
          ],
        ),
      );
}
