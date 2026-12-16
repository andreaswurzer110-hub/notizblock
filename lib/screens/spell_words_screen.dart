import 'package:flutter/material.dart';
import 'package:notizblock/l10n/generated/app_localizations.dart';

import '../services/spell_check_service.dart';
import '../services/spell_words.dart';

/// Einstellungen → Eigene Wörter (seit 1.42.0): Wörter, die mit „Zum
/// Wörterbuch hinzufügen“ aufgenommen wurden, ansehen und wieder entfernen.
/// Andi: „falls man ein falsche hinzugefügt hat“. Das Entfernen gleicht der
/// Abgleich mit den anderen Geräten ab (siehe SpellWords).
class SpellWordsScreen extends StatefulWidget {
  const SpellWordsScreen({super.key, this.synced = false});

  /// Angemeldet bei Google Drive: Hinweis, dass die Liste mitwandert.
  final bool synced;

  @override
  State<SpellWordsScreen> createState() => _SpellWordsScreenState();
}

class _SpellWordsScreenState extends State<SpellWordsScreen> {
  List<String>? _words;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final words = (await SpellWords.read()).toList()
      ..sort((a, b) {
        final c = a.toLowerCase().compareTo(b.toLowerCase());
        return c != 0 ? c : a.compareTo(b);
      });
    if (mounted) setState(() => _words = words);
  }

  Future<void> _remove(String word) async {
    setState(() => _words = [...?_words]..remove(word));
    final service = SpellingService.instance;
    final ok = service != null
        ? await service.removeWord(word)
        : await SpellWords.remove(word);
    if (!ok) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final words = _words;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.spellOwnWords)),
      body: words == null
          ? const Center(child: CircularProgressIndicator())
          : words.isEmpty
              ? _empty(l10n)
              : ListView(
                  children: [
                    if (widget.synced)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                        child: Text(
                          l10n.spellOwnWordsSynced,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    for (final w in words)
                      ListTile(
                        title: Text(w),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: l10n.delete,
                          onPressed: () => _remove(w),
                        ),
                      ),
                  ],
                ),
    );
  }

  Widget _empty(AppLocalizations l10n) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.menu_book_outlined,
                  size: 72, color: Colors.grey.shade400),
              const SizedBox(height: 20),
              Text(
                l10n.spellOwnWordsEmpty,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      );
}
