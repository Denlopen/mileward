import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../widgets/glass_sheet.dart';
import '../../widgets/grouped.dart';

/// Asks where the photo comes from: true for the camera, false for the photos
/// on the phone, null when closed. [heading] says what to take a photo of.
Future<bool?> askPhotoSource(BuildContext context, {Widget? heading}) =>
    showGlassSheet<bool>(
      context,
      builder: (sheet) => GlassSheet(
        heading: heading,
        child: GroupedList(
          children: [
            GroupedTile(
              icon: Icons.photo_camera_outlined,
              title: 'Take a photo',
              onTap: () => Navigator.of(sheet).pop(true),
            ),
            GroupedTile(
              icon: Icons.photo_library_outlined,
              title: 'Choose from photos',
              onTap: () => Navigator.of(sheet).pop(false),
            ),
          ],
        ),
      ),
    );

/// The path of a photo just taken or picked, or null when cancelled. It is a
/// copy: pass it to [deletePhotoCopy] when done.
Future<String?> pickPhoto({required bool camera}) async {
  final photo = await ImagePicker().pickImage(
    source: camera ? ImageSource.camera : ImageSource.gallery,
    // No resizing: a resized copy would be a second file to clean up.
    requestFullMetadata: false,
  );
  return photo?.path;
}

/// Tests override this with a photo of their own.
final photoPickerProvider =
    Provider<Future<String?> Function({required bool camera})>(
      (ref) => pickPhoto,
    );

/// The picker copies the photo into its own folder in the app cache. Don't
/// keep photos: delete the copy, and its folder once empty.
Future<void> deletePhotoCopy(String path) async {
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
