import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:notizblock/models/note.dart';
import 'package:notizblock/services/database_service.dart';
import 'package:notizblock/services/device_info_service.dart';
import 'package:notizblock/services/google_drive_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Abgebrochener Upload am Handy -> falscher Konflikt am PC (gemeldet
/// 2026-12-27, „Plan“ nur am Handy geändert).
///
/// Friert Android die App ein, wenn die Datei schon in Drive liegt, bleibt die
/// Basis am Handy auf dem alten Stand. Tippt man weiter, muss der nächste
/// Upload trotzdem den eigenen, in Drive liegenden Stand als `basedOn` nennen.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const id = 'plan';
  final v0 = DateTime(2026, 12, 25, 13, 0);
  final v1 = DateTime(2026, 12, 25, 13, 30); // hochgeladen, Lauf abgebrochen
  final v2 = DateTime(2026, 12, 25, 13, 32); // danach weitergetippt

  Note note(DateTime modified) => Note(
        id: id,
        title: 'Plan',
        content: 'Stand $modified',
        createdAt: v0,
        modifiedAt: modified,
      );

  late Directory dir;

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('sync_interrupted_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => dir.path,
    );
  });

  /// Drive hält [inDrive]; liefert das, was der Abgleich hochlädt.
  Future<Map<String, dynamic>?> sync(Map<String, dynamic> inDrive) async {
    SharedPreferences.setMockInitialValues({'delta_migrated': true});
    Map<String, dynamic>? uploaded;
    http.Response json(Object o) => http.Response(jsonEncode(o), 200,
        headers: {'content-type': 'application/json; charset=utf-8'});
    final client = MockClient((req) async {
      final path = req.url.path;
      if (req.method == 'GET' && path.endsWith('/files/datei')) {
        return json(inDrive);
      }
      if (req.method == 'GET') {
        final q = req.url.queryParameters['q'] ?? '';
        if (q.contains('application/vnd.google-apps.folder')) {
          final name = RegExp("name='([^']+)'").firstMatch(q)!.group(1);
          return json({
            'files': [
              {'id': 'ordner_$name', 'name': name}
            ]
          });
        }
        if (q.contains("'ordner_notes'")) {
          return json({
            'files': [
              {
                'id': 'datei',
                'name': '$id.json',
                'modifiedTime': '2026-12-25T12:30:02.000Z'
              }
            ]
          });
        }
        return json({'files': <Object>[]});
      }
      if (req.method == 'PATCH' && path.endsWith('/files/datei')) {
        // multipart: der zweite Teil ist die Notiz, base64-kodiert.
        final part = RegExp(r'base64\s+([A-Za-z0-9+/=\s]+?)\s*--')
            .firstMatch(req.body)!
            .group(1)!;
        uploaded = jsonDecode(utf8.decode(
                base64.decode(part.replaceAll(RegExp(r'\s'), ''))))
            as Map<String, dynamic>;
      }
      return json({
        'id': 'neu',
        'modifiedTime': DateTime.now().toUtc().toIso8601String()
      });
    });
    GoogleDriveService.instance.driveApiForTest = drive.DriveApi(client);
    final result = await GoogleDriveService.instance.synchronize();
    expect(result.success, isTrue, reason: '${result.detail}');
    lastConflicts = result.conflicts.length;
    return uploaded;
  }

  test('nächster Upload setzt auf dem eigenen Stand in Drive auf', () async {
    final db = DatabaseService.instance;
    await db.insertNote(note(v2));
    await db.setSyncBase(id, v0.toIso8601String());

    final up = await sync({
      ...note(v1).toJson(),
      'basedOn': v0.toIso8601String(),
      'writer': await DeviceInfoService.describe(),
    });

    expect(up!['modifiedAt'], v2.toIso8601String());
    expect(up['basedOn'], v1.toIso8601String());
    expect(lastConflicts, 0);
    // Der PC hatte v1 schon geholt und darf nicht warnen.
    expect(
      GoogleDriveService.isSkippedChange(
        base: v1.toIso8601String(),
        local: v1.toIso8601String(),
        remote: v2.toIso8601String(),
        remoteBasedOn: up['basedOn'] as String?,
      ),
      isFalse,
    );
  });

  test('Gegenprobe: fremder Stand in Drive bleibt ein Konflikt', () async {
    final db = DatabaseService.instance;
    await db.insertNote(note(v2));
    await db.setSyncBase(id, v0.toIso8601String());

    final up = await sync({
      ...note(v1).toJson(),
      'basedOn': v0.toIso8601String(),
      'writer': 'Windows - ANDERER-PC',
    });

    expect(up!['basedOn'], v0.toIso8601String(),
        reason: 'das andere Gerät muss den Verlust erkennen können');
    expect(lastConflicts, 1);
  });
}

int lastConflicts = 0;
