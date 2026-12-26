import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../design/dates.dart';
import '../../widgets/card_expand.dart';
import '../../widgets/glass_sheet.dart';
import '../../widgets/grouped.dart';
import 'service_form_logic.dart';

/// Asks which service to set a due date for: one of [services], each given as
/// its latest visit, or another.
/// Called from a row's tap; the page picked here closes back into that row.
void showSetDueSheet(
  BuildContext context, {
  required int vehicleId,
  required List<ServiceVisit> services,
}) {
  final row = CardLaunch.origin;
  showGlassSheet<void>(
    context,
    builder: (sheet) {
      void open(String path) {
        if (row != null) CardLaunch.returnTo(row);
        Navigator.of(sheet).pop();
        context.push('$path?vehicle=$vehicleId');
      }

      return GlassSheet(
        heading: Text(
          'Which service?',
          style: Theme.of(sheet).textTheme.titleMedium,
        ),
        child: GroupedList(
          separatorInset: 16,
          children: [
            for (final v in services)
              GroupedTile(
                title: visitTitle(v),
                subtitle: 'Last done ${fmtDate.format(v.date)}',
                onTap: () => open('/service/${v.id}/due'),
              ),
            GroupedTile(
              title: 'Another service',
              subtitle: 'Log it first, with when the next one is due',
              onTap: () => open('/service/new'),
            ),
          ],
        ),
      );
    },
  );
}
