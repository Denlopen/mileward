import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/backup.dart';
import '../../data/providers.dart';
import '../../design/currency.dart';
import '../../design/units.dart';
import '../../widgets/bento.dart';
import '../../widgets/glass_dialog.dart';
import '../../widgets/grouped.dart';
import '../../widgets/spring_card.dart';
import 'currency.dart';
import 'units.dart';

/// Where backup files are saved to and opened from. The real one uses the
/// system's file picker and share sheet; tests override [backupFilesProvider] with a fake.
abstract class BackupFiles {
  /// Lets the user save [bytes] as [fileName]. False when cancelled.
  Future<bool> save(String fileName, Uint8List bytes);

  /// Offers [bytes], as [fileName], to the user's other apps. Android doesn't
  /// say what became of it.
  Future<void> share(String fileName, Uint8List bytes);

  /// Lets the user pick a file. Null when cancelled.
  Future<Uint8List?> open();
}

class SystemBackupFiles implements BackupFiles {
  const SystemBackupFiles();

  @override
  Future<bool> save(String fileName, Uint8List bytes) async =>
      await FilePicker.saveFile(
        fileName: fileName,
        bytes: bytes,
        mimeType: 'application/json',
        dialogTitle: 'Save backup',
      ) !=
      null;

  @override
  Future<void> share(String fileName, Uint8List bytes) async {
    // The folder BackupProvider.kt lets the picked app read from. Only the
    // latest backup stays in it.
    final folder = Directory(
      '${(await getTemporaryDirectory()).path}/shared_backups',
    );
    if (await folder.exists()) await folder.delete(recursive: true);
    await folder.create(recursive: true);
    final file = File('${folder.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    await const MethodChannel('mileward/backup')
        .invokeMethod<void>('share', {'path': file.path});
  }

  @override
  Future<Uint8List?> open() async {
    // Any type: a backup copied around may lose its JSON mime type. The
    // content is checked before anything is restored.
    try {
      final file = await FilePicker.pickFile(dialogTitle: 'Open backup');
      return await file?.readAsBytes();
    } finally {
      // The picker leaves its own copy of the backup in the app's cache.
      try {
        await FilePicker.clearTemporaryFiles();
      } catch (e) {
        debugPrint('Backup copy: $e');
      }
    }
  }
}

final backupFilesProvider = Provider<BackupFiles>(
  (ref) => const SystemBackupFiles(),
);

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _run(Future<void> Function() task) async {
    setState(() => _busy = true);
    try {
      await task();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<Uint8List> _backup() async {
    final json = await exportBackup(
      ref.read(databaseProvider),
      currency: ref.read(currencyProvider).code,
      units: ref.read(unitsProvider).name,
    );
    return utf8.encode(jsonEncode(json));
  }

  Future<void> _share() => _run(() async {
    try {
      final bytes = await _backup();
      await ref
          .read(backupFilesProvider)
          .share(backupFileName(DateTime.now()), bytes);
    } catch (e) {
      _message('Could not share the backup: $e');
    }
  });

  Future<void> _export() => _run(() async {
    try {
      final bytes = await _backup();
      final saved = await ref
          .read(backupFilesProvider)
          .save(backupFileName(DateTime.now()), bytes);
      if (saved) _message('Backup saved.');
    } catch (e) {
      _message('Could not save the backup: $e');
    }
  });

  Future<void> _import() => _run(() async {
    final Uint8List? bytes;
    try {
      bytes = await ref.read(backupFilesProvider).open();
    } catch (e) {
      _message('Could not open the file: $e');
      return;
    }
    if (bytes == null) return; // cancelled

    final Object? json;
    try {
      json = jsonDecode(utf8.decode(bytes));
    } catch (_) {
      _message('This is not a Mileward backup file.');
      return;
    }

    // Refuse other files before asking to replace anything.
    try {
      checkBackup(ref.read(databaseProvider), json);
    } on BackupException catch (e) {
      _message(e.message);
      return;
    }

    // A new phone has nothing to replace, so there is nothing to ask.
    final cars = await ref.read(databaseProvider).watchVehicles().first;
    if (!mounted) return;
    if (cars.isNotEmpty && !await _confirm(_describe(json))) return;

    try {
      final counts = await restoreBackup(ref.read(databaseProvider), json);
      // The amounts are only right in the currency they were logged in.
      final currency = Currency.byCode((json as Map)['currency']);
      if (currency != null && mounted) {
        await ref.read(currencyChoiceProvider.notifier).choose(currency);
      }
      final units = Units.values.asNameMap()[json['units']];
      if (units != null && mounted) {
        await ref.read(unitsChoiceProvider.notifier).choose(units);
      }
      final v = counts['vehicles'] ?? 0;
      if (cars.isEmpty && v > 0 && mounted && Navigator.canPop(context)) {
        // Home with the cars on it says it better than a message.
        Navigator.pop(context);
        return;
      }
      _message('Restored ${v == 1 ? '1 vehicle' : '$v vehicles'}.');
    } on BackupException catch (e) {
      _message(e.message);
    }
  });

  /// "The backup has 2 vehicles and 14 other records." when readable.
  static String? _describe(Object? json) {
    if (json is! Map || json['tables'] is! Map) return null;
    final tables = json['tables'] as Map;
    int count(Object? l) => l is List ? l.length : 0;
    final vehicles = count(tables['vehicles']);
    final others = tables.entries
        .where((e) => e.key != 'vehicles')
        .fold<int>(0, (s, e) => s + count(e.value));
    final v = vehicles == 1 ? '1 vehicle' : '$vehicles vehicles';
    final o = others == 1 ? '1 other record' : '$others other records';
    return 'The backup has $v and $o.';
  }

  Future<bool> _confirm(String? contents) => askOnGlass(
    context,
    title: 'Replace all data?',
    message: [
      ?contents,
      'Everything currently in Mileward will be replaced. '
          'This cannot be undone.',
    ].join('\n\n'),
    yes: 'Replace',
    no: 'Cancel',
    yesIsMain: true,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final empty = ref.watch(vehiclesProvider).value?.isEmpty ?? false;
    // iOS-style footnote under a group.
    Widget footnote(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(36, 8, 36, 0),
      child: Text(text, style: theme.textTheme.bodySmall),
    );

    return GlassScaffold(
      title: 'Backup & restore',
      body: PullToClose(
        builder: (context, physics, controller) => ListView(
          controller: controller,
          physics: physics,
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom + 24,
          ),
          children: [
            const GroupHeader('Backup'),
            GroupedList(
              children: [
                if (defaultTargetPlatform == TargetPlatform.android)
                  GroupedTile(
                    icon: Icons.ios_share_rounded,
                    title: 'Share backup',
                    subtitle: 'To Nextcloud or another app',
                    onTap: _busy ? null : _share,
                  ),
                GroupedTile(
                  icon: Icons.save_alt_rounded,
                  title: 'Export backup',
                  subtitle: 'Save it as a file',
                  onTap: _busy ? null : _export,
                ),
              ],
            ),
            footnote(
              'A backup is one file with all vehicles and records. Keep a copy '
              'off this phone, so it survives losing or resetting it. Mileward '
              'never goes online: the app you share with does the uploading.',
            ),
            const GroupHeader('Restore'),
            GroupedList(
              children: [
                GroupedTile(
                  icon: Icons.restore_rounded,
                  title: 'Import backup',
                  onTap: _busy ? null : _import,
                ),
              ],
            ),
            footnote(
              empty
                  ? 'Opens a backup file and brings back its vehicles and records.'
                  : 'Opens a backup file. It replaces everything currently in '
                        'Mileward; you are asked to confirm first.',
            ),
            if (_busy)
              const Padding(
                padding: EdgeInsets.only(top: 24),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}
