import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import 'bento.dart' show PlateBadge;
import 'card_expand.dart';
import 'glass_sheet.dart';
import 'grouped.dart';

/// What the round + logs for the active car, from any tab. With no car yet
/// it opens the vehicle form instead. [button] is the round +: forms close
/// back into it, since the sheet is gone by then.
void showQuickLog(BuildContext context, WidgetRef ref, LaunchOrigin button) {
  final vehicle = ref.read(activeVehicleProvider);
  if (vehicle == null) {
    CardLaunch.mark(button);
    context.push('/setup');
    return;
  }
  final id = vehicle.id;
  showGlassSheet<void>(
    context,
    builder: (sheet) {
      void open(String path) {
        // The form grows out of the tapped row, which marked itself.
        CardLaunch.returnTo(button);
        Navigator.of(sheet).pop();
        context.push('$path?vehicle=$id');
      }

      return GlassSheet(
        heading: Row(
          children: [
            Expanded(
              child: Text(
                'Log for',
                style: Theme.of(sheet).textTheme.titleMedium,
              ),
            ),
            PlateBadge(vehicle.plate),
          ],
        ),
        child: GroupedList(
          children: [
            // Most used first.
            GroupedTile(
              icon: Icons.local_gas_station_outlined,
              title: 'Fill-up',
              subtitle: 'Scan the receipt or pump, or type it in',
              onTap: () => open('/fuel/new'),
            ),
            GroupedTile(
              icon: Icons.build_outlined,
              title: 'Service or repair',
              onTap: () => open('/service/new'),
            ),
            GroupedTile(
              icon: Icons.adjust_rounded,
              title: 'Tyre',
              onTap: () => open('/tyre/new'),
            ),
            GroupedTile(
              icon: Icons.battery_charging_full_outlined,
              title: 'Battery',
              onTap: () => open('/battery/new'),
            ),
            GroupedTile(
              icon: Icons.shield_outlined,
              title: 'Insurance',
              subtitle: 'With road tax, if both end together',
              onTap: () => open('/insurance/new'),
            ),
            GroupedTile(
              icon: Icons.receipt_long_outlined,
              title: 'Road tax',
              onTap: () => open('/road-tax/new'),
            ),
            GroupedTile(
              icon: Icons.verified_outlined,
              title: 'Warranty',
              onTap: () => open('/warranty/new'),
            ),
          ],
        ),
      );
    },
  );
}
