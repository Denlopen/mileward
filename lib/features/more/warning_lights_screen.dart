import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../data/vehicle_kind.dart';
import '../../theme.dart';
import '../../widgets/bento.dart';
import '../../widgets/grouped.dart';
import '../../widgets/spring_card.dart';

/// Dashboard warning-light reference guide, for the vehicle being shown.

class WarningLight {
  const WarningLight({
    required this.icon,
    required this.name,
    required this.description,
    required this.urgency,
    this.carOnly = false,
  });
  final IconData icon;
  final String name;
  final String description;
  final WarningUrgency urgency;

  /// Not found on a motorcycle.
  final bool carOnly;
}

enum WarningUrgency { info, warning, danger }

extension WarningUrgencyExt on WarningUrgency {
  /// Badge colour; amber and grey rather than loud orange and blue.
  Color color(BuildContext context) => switch (this) {
    WarningUrgency.info => MilewardColors.of(context).secondaryLabel,
    WarningUrgency.warning => MilewardColors.of(context).caution,
    WarningUrgency.danger => MilewardColors.of(context).danger,
  };

  /// Section heading: what to do, not just how bad it is.
  String get heading => switch (this) {
    WarningUrgency.danger => 'Stop safely',
    WarningUrgency.warning => 'Get it checked soon',
    WarningUrgency.info => 'Good to know',
  };
}

class WarningLightsScreen extends ConsumerWidget {
  const WarningLightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final kind = VehicleKind.of(ref.watch(activeVehicleProvider)?.vehicleType);
    final lights = [
      for (final light in _warningLights)
        if (kind != VehicleKind.motorcycle || !light.carOnly) light,
    ];
    return GlassScaffold(
      title: 'Warning lights',
      body: PullToClose(
        builder: (context, physics, controller) => ListView(
          controller: controller,
          physics: physics,
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom + 24,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Text(
                'What common dashboard lights mean, grouped by what to do.',
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 14),
              ),
            ),
            for (final urgency in [
              WarningUrgency.danger,
              WarningUrgency.warning,
              WarningUrgency.info,
            ]) ...[
              GroupHeader(urgency.heading),
              GroupedList(
                children: [
                  for (final light in lights)
                    if (light.urgency == urgency)
                      _WarningLightRow(light: light),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _WarningLightRow extends StatelessWidget {
  const _WarningLightRow({required this.light});
  final WarningLight light;

  @override
  Widget build(BuildContext context) {
    final color = light.urgency.color(context);
    return GroupedTile(
      leading: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(kBadgeRadius),
        ),
        child: Icon(light.icon, size: 18, color: color),
      ),
      title: light.name,
      subtitle: light.description,
    );
  }
}

// ---------------------------------------------------------------------------
// Static warning-light database
// ---------------------------------------------------------------------------

final List<WarningLight> _warningLights = [
  WarningLight(
    icon: Icons.car_repair,
    name: 'Check engine',
    description: 'Engine management system fault. Could be minor (loose cap) or major (misfire). Get diagnosed soon.',
    urgency: WarningUrgency.warning,
  ),
  WarningLight(
    icon: Icons.oil_barrel_outlined,
    name: 'Oil pressure',
    description: 'Engine oil pressure is low. Stop and check oil level immediately. Continuing may cause engine damage.',
    urgency: WarningUrgency.danger,
  ),
  WarningLight(
    icon: Icons.battery_alert,
    name: 'Battery / Charging',
    description: 'Battery is not charging properly. Could be the alternator, belt, or battery itself. Drive to a mechanic.',
    urgency: WarningUrgency.warning,
  ),
  WarningLight(
    icon: Icons.error_outline,
    name: 'Brake system',
    description: 'Brake fluid low or parking brake engaged. Check fluid level and ensure brake pedal feels firm.',
    urgency: WarningUrgency.danger,
    carOnly: true,
  ),
  WarningLight(
    icon: Icons.thermostat,
    name: 'Engine temperature',
    description: 'Engine is overheating. Pull over, let it cool, check coolant. Running hot can warp the head gasket.',
    urgency: WarningUrgency.danger,
  ),
  WarningLight(
    icon: Icons.album_outlined,
    name: 'ABS',
    description: 'Anti-lock braking system fault. Regular brakes still work, but ABS won\'t activate during hard stops.',
    urgency: WarningUrgency.info,
  ),
  WarningLight(
    icon: Icons.tire_repair,
    name: 'Tyre pressure',
    description: 'One or more tyres are underinflated. Check and inflate to recommended PSI. TPMS resets after filling.',
    urgency: WarningUrgency.warning,
  ),
  WarningLight(
    icon: Icons.health_and_safety_outlined,
    name: 'Airbag',
    description: 'Airbag system fault. Airbags may not deploy in a crash. Have the system diagnosed at a service center.',
    urgency: WarningUrgency.warning,
    carOnly: true,
  ),
  WarningLight(
    icon: Icons.local_gas_station,
    name: 'Fuel low',
    description: 'Fuel tank is nearly empty. Refuel soon — running on fumes can damage the fuel pump.',
    urgency: WarningUrgency.info,
  ),
  WarningLight(
    icon: Icons.event_seat_outlined,
    name: 'Seat belt',
    description: 'Driver or front passenger seat belt is not fastened. Buckle up to dismiss.',
    urgency: WarningUrgency.info,
    carOnly: true,
  ),
];
