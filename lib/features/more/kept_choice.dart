import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

/// A setting the user chose, null before that. It is kept in a small file of
/// its own, like the marks of the tour and setup.
abstract class KeptChoice<T> extends AsyncNotifier<T?> {
  KeptChoice(this._name, [this._folder = getApplicationSupportDirectory]);
  final String _name;
  final Future<Directory> Function() _folder;

  /// What stands for a choice in the file, and back.
  String write(T choice);
  T? read(String text);

  Future<File> _file() async => File('${(await _folder()).path}/$_name');

  @override
  Future<T?> build() async {
    try {
      final file = await _file();
      if (!await file.exists()) return null;
      return read((await file.readAsString()).trim());
    } catch (_) {
      return null;
    }
  }

  Future<void> choose(T choice) async {
    state = AsyncData(choice);
    try {
      final file = await _file();
      await file.parent.create(recursive: true);
      await file.writeAsString(write(choice));
    } catch (e) {
      debugPrint('$_name: $e');
    }
  }
}
