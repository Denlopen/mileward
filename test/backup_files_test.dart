import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mileward/features/more/backup_screen.dart';

/// A picked file whose copy is gone once the picker has been cleared.
final class _Picked extends PlatformFile {
  _Picked(this._picker);

  final _Picker _picker;

  @override
  Future<Uint8List> readAsBytes() async {
    if (_picker.unreadable) throw Exception('unreadable');
    // Time for a clear that doesn't wait for the read to get in first.
    await Future<void>.delayed(Duration.zero);
    if (_picker.cleared) throw StateError('deleted before it was read');
    return Uint8List.fromList([1, 2, 3]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Picker extends FilePickerPlatform {
  bool cleared = false;
  bool unreadable = false;
  bool failClear = false;

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async => _Picked(this);

  @override
  Future<void> clearTemporaryFiles() async {
    if (failClear) throw Exception('busy');
    cleared = true;
  }
}

void main() {
  late _Picker picker;

  setUp(() => FilePickerPlatform.instance = picker = _Picker());

  test('the copy of an opened backup is deleted once read', () async {
    expect(await const SystemBackupFiles().open(), [1, 2, 3]);
    expect(picker.cleared, isTrue);
  });

  test('the copy is deleted when it cannot be read', () async {
    picker.unreadable = true;
    await expectLater(const SystemBackupFiles().open(), throwsException);
    expect(picker.cleared, isTrue);
  });

  test('a copy that cannot be deleted does not stop the restore', () async {
    picker.failClear = true;
    expect(await const SystemBackupFiles().open(), [1, 2, 3]);
  });
}
