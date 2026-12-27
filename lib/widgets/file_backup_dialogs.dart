import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../services/file_backup.dart';

/// Vor dem Sichern: mit oder ohne Passwort. [build] erzeugt den Dateiinhalt
/// (das Verschlüsseln dauert absichtlich ein wenig, der Dialog zeigt es an).
/// Liefert den Inhalt oder null bei Abbruch.
Future<Uint8List?> showFileBackupCreateDialog(
  BuildContext context,
  Future<Uint8List> Function(String? password) build,
) =>
    showDialog<Uint8List>(
      context: context,
      builder: (_) => _CreateDialog(build: build),
    );

/// Vor dem Einlesen: sagt, was passiert, und fragt bei einer verschlüsselten
/// Datei das Passwort ab. Liefert den Inhalt oder null bei Abbruch.
Future<FileBackupData?> showFileBackupRestoreDialog(
  BuildContext context,
  FileBackupSource source,
) =>
    showDialog<FileBackupData>(
      context: context,
      builder: (_) => _RestoreDialog(source: source),
    );

class _CreateDialog extends StatefulWidget {
  const _CreateDialog({required this.build});
  final Future<Uint8List> Function(String? password) build;

  @override
  State<_CreateDialog> createState() => _CreateDialogState();
}

class _CreateDialogState extends State<_CreateDialog> {
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  bool _encrypt = false;
  bool _busy = false;
  bool _mismatch = false;
  String? _failure;

  @override
  void dispose() {
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_encrypt && _password.text != _repeat.text) {
      setState(() => _mismatch = true);
      return;
    }
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      final bytes = await widget.build(_encrypt ? _password.text : null);
      if (mounted) navigator.pop(bytes);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failure = '$e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ready = !_busy && (!_encrypt || _password.text.isNotEmpty);
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      scrollable: true,
      title: Text(l10n.fileBackupCreate),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.fileBackupEncrypt),
              value: _encrypt,
              onChanged:
                  _busy ? null : (v) => setState(() => _encrypt = v),
            ),
            if (_encrypt) ...[
              const SizedBox(height: 8),
              _PasswordField(
                controller: _password,
                label: l10n.fileBackupPassword,
                enabled: !_busy,
                autofocus: true,
                onChanged: (_) => setState(() => _mismatch = false),
              ),
              const SizedBox(height: 12),
              _PasswordField(
                controller: _repeat,
                label: l10n.fileBackupPasswordRepeat,
                enabled: !_busy,
                error: _mismatch ? l10n.fileBackupPasswordMismatch : null,
                onChanged: (_) => setState(() => _mismatch = false),
                onSubmitted: ready ? _save : null,
              ),
              const SizedBox(height: 12),
              Text(l10n.fileBackupPasswordWarning),
            ],
            if (_failure != null) Text(l10n.exportFailed(_failure!)),
            if (_busy) const _Busy(),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: ready ? _save : null,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _RestoreDialog extends StatefulWidget {
  const _RestoreDialog({required this.source});
  final FileBackupSource source;

  @override
  State<_RestoreDialog> createState() => _RestoreDialogState();
}

class _RestoreDialogState extends State<_RestoreDialog> {
  final _password = TextEditingController();
  bool _busy = false;
  bool _wrong = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _restore() async {
    final open = widget.source.data;
    if (open != null) {
      Navigator.pop(context, open);
      return;
    }
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      final data = await widget.source.decrypt(_password.text);
      if (mounted) navigator.pop(data);
    } catch (e) {
      debugPrint('Sicherung entschlüsseln fehlgeschlagen: $e');
      if (!mounted) return;
      setState(() {
        _busy = false;
        _wrong = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final encrypted = widget.source.data == null;
    final ready = !_busy && (!encrypted || _password.text.isNotEmpty);
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      scrollable: true,
      title: Text(l10n.fileBackupRestore),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.fileBackupRestoreConfirm),
            if (encrypted) ...[
              const SizedBox(height: 16),
              _PasswordField(
                controller: _password,
                label: l10n.fileBackupPassword,
                enabled: !_busy,
                autofocus: true,
                error: _wrong ? l10n.fileBackupPasswordWrong : null,
                onChanged: (_) => setState(() => _wrong = false),
                onSubmitted: ready ? _restore : null,
              ),
            ],
            if (_busy) const _Busy(),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: ready ? _restore : null,
          child: Text(l10n.restore),
        ),
      ],
    );
  }
}

class _Busy extends StatelessWidget {
  const _Busy();
  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.only(top: 16),
        child: LinearProgressIndicator(),
      );
}

/// Passwortfeld mit Auge zum Anzeigen.
class _PasswordField extends StatefulWidget {
  const _PasswordField({
    required this.controller,
    required this.label,
    required this.enabled,
    required this.onChanged,
    this.error,
    this.autofocus = false,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final bool enabled;
  final bool autofocus;
  final String? error;
  final ValueChanged<String> onChanged;
  final VoidCallback? onSubmitted;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) => TextField(
        controller: widget.controller,
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        obscureText: !_visible,
        autocorrect: false,
        enableSuggestions: false,
        onChanged: widget.onChanged,
        onSubmitted: (_) => widget.onSubmitted?.call(),
        decoration: InputDecoration(
          labelText: widget.label,
          errorText: widget.error,
          errorMaxLines: 4,
          border: const OutlineInputBorder(),
          suffixIcon: IconButton(
            icon: Icon(_visible ? Icons.visibility_off : Icons.visibility),
            onPressed: () => setState(() => _visible = !_visible),
          ),
        ),
      );
}
