import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../../widgets/bento.dart';
import '../../widgets/grouped.dart';
import '../../widgets/spring_card.dart';

/// About: what Mileward is, its privacy promise and licence.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  /// Same as pubspec.yaml; a test keeps the two together.
  static const _version = 'v1.0.0';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassScaffold(
      title: 'About',
      body: PullToClose(
        builder: (context, physics, controller) => ListView(
          controller: controller,
          physics: physics,
          padding: EdgeInsets.only(
            top: 12,
            bottom: 32 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            Center(
              child: Column(
                children: [
                  const _AppIcon(),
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
            const SizedBox(height: 24),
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

/// The launcher icon, with the colours and gauge of tool/icon.py.
class _AppIcon extends StatelessWidget {
  const _AppIcon();

  @override
  Widget build(BuildContext context) => Container(
    width: 76,
    height: 76,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF5B8BBB), Color(0xFF234B73)],
      ),
      borderRadius: BorderRadius.circular(kCardRadius),
    ),
    child: const CustomPaint(painter: _GaugePainter()),
  );
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Android shows the middle 72 units of the icon.
    canvas.scale(size.width / 72);
    const centre = Offset(36, 38.5);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..color = Colors.white;
    canvas.drawArc(
      Rect.fromCircle(center: centre, radius: 22),
      math.pi * 0.75,
      math.pi * 1.5,
      false,
      stroke,
    );
    canvas.drawLine(
      centre,
      centre + Offset.fromDirection(math.pi * 1.75, 13),
      stroke,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) => false;
}
