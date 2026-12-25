import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../design/tint.dart';
import '../../widgets/bento.dart';
import '../../widgets/grouped.dart';
import '../../widgets/spring_card.dart';
import '../tour/tab_hints.dart';
import '../tour/tour.dart';
import 'currency.dart';
import 'units.dart';

/// More (from the ••• on Home), laid out like iOS Settings: your vehicles (tap to switch), then
/// Insights, tools and About. The four main records are tabs already, so
/// they aren't repeated here.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicles = ref.watch(vehiclesProvider);
    final active = ref.watch(activeVehicleProvider);

    return GlassScaffold(
      title: 'More',
      body: SafeArea(
        top: false,
        bottom: false,
        child: vehicles.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('Error: $error')),
          data: (list) => PullToClose(
            builder: (context, physics, controller) => ListView(
              controller: controller,
              physics: physics,
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom + 24,
              ),
              children: [
                if (list.isEmpty)
                  GroupedList(
                    children: [
                      GroupedTile(
                        icon: Icons.add_rounded,
                        title: 'Add a vehicle first',
                        subtitle: 'Records need a vehicle.',
                        onTap: () => context.push('/setup'),
                      ),
                    ],
                  )
                else ...[
                  const GroupHeader('Vehicles'),
                  GroupedList(
                    children: [
                      for (final v in list)
                        _vehicleTile(context, ref, v, v.id == active?.id),
                      GroupedTile(
                        icon: Icons.add_rounded,
                        title: 'Add vehicle',
                        onTap: () => context.push('/vehicles/new'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  GroupedList(
                    children: [
                      GroupedTile(
                        icon: Icons.insights_outlined,
                        title: 'Insights',
                        subtitle: 'Spending and cost of ownership',
                        onTap: () => context.push('/insights'),
                      ),
                    ],
                  ),
                ],
                const GroupHeader('Tools'),
                GroupedList(
                  children: [
                    GroupedTile(
                      icon: Icons.warning_amber_rounded,
                      title: 'Warning-light guide',
                      onTap: () => context.push('/warning-lights'),
                    ),
                    GroupedTile(
                      icon: Icons.backup_outlined,
                      title: 'Backup & restore',
                      onTap: () => context.push('/backup-restore'),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                GroupedList(
                  children: [
                    GroupedTile(
                      icon: Icons.payments_outlined,
                      title: 'Currency',
                      value: ref.watch(currencyProvider).symbol,
                      onTap: () => changeCurrency(context, ref),
                    ),
                    GroupedTile(
                      icon: Icons.straighten_rounded,
                      title: 'Units',
                      value: ref.watch(unitsProvider).short,
                      onTap: () => changeUnits(context, ref),
                    ),
                    // It points at Home's cards, so it needs a car too.
                    if (list.isNotEmpty)
                      GroupedTile(
                        icon: Icons.assistant_outlined,
                        title: 'Show the tour',
                        onTap: () {
                          ref.read(tourProvider.notifier).replay();
                          ref.read(tabHintsProvider.notifier).replay();
                          context.pop();
                        },
                      ),
                    GroupedTile(
                      icon: Icons.info_outline_rounded,
                      title: 'About',
                      onTap: () => context.push('/about'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _vehicleTile(
    BuildContext context,
    WidgetRef ref,
    Vehicle v,
    bool isActive,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final paint = v.paintArgb != null ? Color(v.paintArgb!) : seedFor(v);
    return Semantics(
      selected: isActive,
      child: GroupedTile(
        leading: Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: paint,
            shape: BoxShape.circle,
            border: Border.all(color: scheme.outlineVariant, width: 0.5),
          ),
        ),
        title: v.nickname ?? '${v.make} ${v.model}',
        subtitle: v.plate,
        trailing: isActive
            ? Icon(Icons.check_rounded, color: scheme.primary, size: 22)
            : const SizedBox(width: 22),
        onTap: () => ref.read(selectedVehicleIdProvider.notifier).select(v.id),
      ),
    );
  }
}
