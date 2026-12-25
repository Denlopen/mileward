import 'dart:io';

import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'ocr_rows.dart';

/// Turns a receipt photo into text, on the device. Tests override
/// [receiptScannerProvider] with a fake.
abstract class ReceiptScanner {
  /// Lets the user take or pick a photo and returns its text, or null when
  /// they cancel. When [enough] says a reading is missing something, it may
  /// read the photo a second way.
  Future<String?> scan({
    required bool camera,
    required bool Function(String text) enough,
  });
}

class TesseractReceiptScanner implements ReceiptScanner {
  const TesseractReceiptScanner();

  @override
  Future<String?> scan({
    required bool camera,
    required bool Function(String text) enough,
  }) async {
    final photo = await ImagePicker().pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      // No resizing: a resized copy would be a second file to clean up.
      requestFullMetadata: false,
    );
    if (photo == null) return null;

    try {
      return await readReceipt(photo.path, enough: enough);
    } finally {
      await _deleteCopy(photo.path);
    }
  }
}

/// TextReader.kt.
const _reader = MethodChannel('mileward/text');

/// The text in the photo at [path]. Reads it again another way when the first
/// reading isn't [enough]; if neither is, the first one stands.
Future<String> readReceipt(
  String path, {
  required bool Function(String text) enough,
}) async {
  final first = await _read(path, evenShadows: false);
  if (enough(first)) return first;
  final second = await _read(path, evenShadows: true);
  return enough(second) ? second : first;
}

Future<String> _read(String path, {required bool evenShadows}) async {
  final lines = await _reader.invokeListMethod<Map<Object?, Object?>>('read', {
    'path': path,
    'evenShadows': evenShadows,
  });
  // Labels and values can come back as separate columns; put each printed
  // row back together so the parser sees "Volume (L)   24.39".
  return joinRows([
    for (final line in lines ?? const <Map<Object?, Object?>>[])
      (
        text: line['text']! as String,
        left: line['left']! as double,
        top: line['top']! as double,
        bottom: line['bottom']! as double,
      ),
  ]);
}

/// The picker copies the photo into its own folder in the app cache. Don't
/// keep receipts: delete the copy, and its folder once empty.
Future<void> _deleteCopy(String path) async {
  try {
    final file = File(path);
    await file.delete();
    final dir = file.parent;
    final cache = await getTemporaryDirectory();
    if (dir.parent.path == cache.path && await dir.list().isEmpty) {
      await dir.delete();
    }
  } on FileSystemException {
    // Already gone.
  }
}

final receiptScannerProvider = Provider<ReceiptScanner>(
  (ref) => const TesseractReceiptScanner(),
);
