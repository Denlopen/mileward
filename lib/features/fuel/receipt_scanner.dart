import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'ocr_rows.dart';

/// Turns a receipt photo into text, on the device. Tests override
/// [receiptScannerProvider] with a fake.
abstract class ReceiptScanner {
  /// Lets the user take or pick a photo and returns its text, or null when
  /// they cancel.
  Future<String?> scan({required bool camera});
}

class MlKitReceiptScanner implements ReceiptScanner {
  const MlKitReceiptScanner();

  @override
  Future<String?> scan({required bool camera}) async {
    final photo = await ImagePicker().pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      // No resizing: a resized copy would be a second file to clean up.
      requestFullMetadata: false,
    );
    if (photo == null) return null;

    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final text = await recognizer.processImage(
        InputImage.fromFilePath(photo.path),
      );
      // Labels and values come back as separate columns; put each printed
      // row back together so the parser sees "Volume (L)   24.39".
      return joinRows([
        for (final block in text.blocks)
          for (final line in block.lines)
            (
              text: line.text,
              left: line.boundingBox.left,
              top: line.boundingBox.top,
              bottom: line.boundingBox.bottom,
            ),
      ]);
    } finally {
      await recognizer.close();
      await _deleteCopy(photo.path);
    }
  }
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
  (ref) => const MlKitReceiptScanner(),
);
