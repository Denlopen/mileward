import 'package:material_ui/material_ui.dart';

import 'glass_dialog.dart';

/// Asks before saving something that looks like a slip but may be right.
/// True to save anyway; closing it any other way goes back to the form.
Future<bool> confirmSave(
  BuildContext context, {
  required String title,
  required String message,
}) => askOnGlass(
  context,
  title: title,
  message: message,
  yes: 'Save anyway',
  no: 'Go back',
  yesIsMain: false,
);
