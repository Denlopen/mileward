import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../../widgets/bento.dart';
import '../../widgets/grouped.dart';
import '../../widgets/spring_card.dart';

/// About: what Mileward is, its privacy promise and licence.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _version = 'v1.0.0';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GlassScaffold(
      title: 'About',
      body: PullToClose(
        builder: (context, physics, controller) => ListView(
          controller: controller,
          physics: physics,
          padding: const EdgeInsets.only(top: 12, bottom: 32),
          children: [
            Center(
              child: Column(
                children: [
                  // App-icon style mark.
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(kCardRadius),
                    ),
                    child: Icon(
                      Icons.directions_car_rounded,
                      size: 40,
                      color: scheme.onPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Mileward',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(_version, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const GroupHeader('About'),
            GroupedList(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mileward is the private, open-source logbook for your '
                        'vehicle. Track fuel, service, insurance, road '
                        'tax, tyres, batteries and more.\n\n'
                        'Everything stays on this device: no account, no '
                        'tracking, and no internet needed.',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Free software under the GNU Affero General Public '
                        'License, version 3 or later (AGPL-3.0-or-later).',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            GroupedList(
              children: [
                GroupedTile(
                  icon: Icons.article_outlined,
                  title: 'Open-source licences',
                  subtitle: 'Libraries and the Inter font',
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: 'Mileward',
                    applicationVersion: _version,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
