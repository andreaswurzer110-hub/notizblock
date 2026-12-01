import 'package:notizblock/l10n/generated/app_localizations.dart';

import '../services/google_drive_service.dart';

/// Meldung zu einem fehlgeschlagenen Abgleich in der gewählten Sprache.
///
/// Bis 1.34 kam der Text fest auf Deutsch aus dem `GoogleDriveService`
/// (`SyncResult.message`) und stand so auch in einer japanischen Oberfläche.
/// Jetzt liefert der Dienst nur die Art des Fehlers ([SyncFailure]), der Text
/// kommt aus den Übersetzungen.
String syncFailureText(AppLocalizations l10n, SyncResult result) {
  final reason = switch (result.failure) {
    SyncFailure.notSignedIn => l10n.notSignedIn,
    SyncFailure.busy => l10n.syncBusyOtherWindow,
    SyncFailure.folder => l10n.syncFolderFailed,
    SyncFailure.signInExpired => l10n.syncSignInExpired,
    SyncFailure.error => result.detail,
    null => result.message,
  };
  if (reason == null || reason.isEmpty) return l10n.syncFailed;
  return '${l10n.syncFailed}: $reason';
}
