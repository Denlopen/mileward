import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../theme.dart';
import '../../widgets/bento.dart';
import '../../widgets/card_expand.dart';
import '../../widgets/spring_card.dart' show kOpenSpring;

final welcomeSkippedProvider = AsyncNotifierProvider<WelcomeSkipped, bool>(
  WelcomeSkipped.new,
);

/// True once setup was skipped without a car, so the app opens on its tabs
/// from then on. Kept as an empty file, like the tour's.
class WelcomeSkipped extends AsyncNotifier<bool> {
  WelcomeSkipped([this._folder = getApplicationSupportDirectory]);
  final Future<Directory> Function() _folder;

  Future<File> _mark() async => File('${(await _folder()).path}/setup_skipped');

  @override
  Future<bool> build() async {
    try {
      return await (await _mark()).exists();
    } catch (_) {
      return false;
    }
  }

  Future<void> skip() async {
    state = const AsyncData(true);
    try {
      await (await _mark()).create(recursive: true);
    } catch (e) {
      debugPrint('Setup: $e');
    }
  }
}

/// Tells the router that setup follows the welcome, which fades into it.
const fromWelcome = 'welcome';

/// What the app opens on until there is a car or setup was skipped: the
/// whole screen, no tabs. Leads into setup, or into a backup from another
/// phone.
class WelcomeView extends StatelessWidget {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassScaffold(
      body: SafeArea(
        // Scrolls only when large text leaves no room for the dial.
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Expanded(child: _Dial()),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            'Mileward',
                            style: theme.textTheme.headlineLarge,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'A private logbook for your vehicle. '
                          'Everything stays on this phone.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: MilewardColors.of(context).secondaryLabel,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: FilledButton(
                      onPressed: () =>
                          context.push('/setup', extra: fromWelcome),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      child: const Text('Get started'),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: LaunchSource(
                      radius: 24,
                      fill: groundBehindCards(context),
                      bare: true,
                      builder: (context, origin) => TextButton(
                        onPressed: () {
                          CardLaunch.mark(origin);
                          context.push('/backup-restore');
                        },
                        style: TextButton.styleFrom(
                          minimumSize: const Size(64, 48),
                        ),
                        child: const Text('Restore a backup'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Where the needle is, [seconds] after the welcome opens, from 0 to 1 round
/// the dial. It sweeps up, then wavers like a driver holding a steady speed:
/// the speed sags, a little more pedal brings it back, slightly too far.
@visibleForTesting
double needleAt(double seconds) {
  const sweep = 1.4;
  final up = Curves.easeOutCubic.transform((seconds / sweep).clamp(0, 1));
  final t = math.max(0.0, seconds - sweep);

  double wave(double period, [double shift = 0]) =>
      2 * math.pi * t / period + shift;
  // Falls slowly and recovers faster. The other periods share no multiple
  // with it, so no two corrections are alike.
  final p = wave(4.7, math.pi);
  final pedal = math.sin(p + 0.45 * math.sin(p));
  final effort = 0.8 + 0.2 * math.sin(wave(13.1));
  final road = math.sin(wave(7.9));
  final foot = math.sin(wave(1.9));
  final settled = Curves.easeInOut.transform((t / 1.5).clamp(0, 1));
  return needleRest * up +
      settled * (0.011 * effort * pedal + 0.004 * road + 0.001 * foot);
}

/// The speed being held.
@visibleForTesting
const needleRest = 0.42;

/// A gauge running off the right edge, its needle holding a speed.
class _Dial extends StatefulWidget {
  const _Dial();

  @override
  State<_Dial> createState() => _DialState();
}

class _DialState extends State<_Dial> with SingleTickerProviderStateMixin {
  late final _ticker = createTicker(_tick);
  final _needle = ValueNotifier<double>(0);
  double _seconds = 0;
  Duration _last = Duration.zero;

  /// How long another page has been on top, null when there is none.
  double? _covered;

  void _tick(Duration elapsed) {
    final step = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    // A page opening from a card leaves this one drawn, so nothing else stops
    // the needle. It rests once that page has had time to cover it.
    if (_covered case final covered?) {
      _covered = covered + step;
      if (covered > kOpenSpring.seconds) return _ticker.stop();
    }
    // Capped so the needle never jumps after a pause.
    _seconds += math.min(step, 0.05);
    _needle.value = needleAt(_seconds);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final onTop = ModalRoute.isCurrentOf(context) ?? true;
    _covered = onTop ? null : _covered ?? 0;
    if (MediaQuery.disableAnimationsOf(context)) {
      _ticker.stop();
      _needle.value = needleRest;
    } else if (onTop && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _needle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _DialPainter(
          needle: _needle,
          ink: scheme.onSurface,
          accent: scheme.primary,
          glass: MilewardColors.of(context).glass,
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.needle,
    required this.ink,
    required this.accent,
    required this.glass,
  }) : super(repaint: needle);

  final ValueNotifier<double> needle;
  final Color ink;
  final Color accent;
  final Color glass;

  // Clockwise from the lower left, open at the bottom.
  static const _from = math.pi * 0.75;
  static const _turn = math.pi * 1.5;
  static const _ticks = 60;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.height < 80) return;
    final centre = Offset(size.width * 0.74, size.height * 0.54);
    final r = math.min(size.width * 0.64, size.height * 0.46);

    canvas.drawCircle(centre, r, Paint()..color = glass);
    canvas.drawCircle(
      centre,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = glass,
    );

    final reached = needle.value;
    final stroke = Paint()..strokeCap = StrokeCap.round;
    for (var i = 0; i <= _ticks; i++) {
      final at = i / _ticks;
      final major = i % 5 == 0;
      final way = Offset.fromDirection(_from + _turn * at);
      // Fades as the needle crosses it, so a wavering needle doesn't blink it.
      final lit = ((reached - at) * _ticks * 3 + 0.5).clamp(0.0, 1.0);
      canvas.drawLine(
        centre + way * (r * 0.92),
        centre + way * (r * (major ? 0.80 : 0.86)),
        stroke
          ..strokeWidth = major ? 3 : 1.5
          ..color = Color.lerp(
            ink.withValues(alpha: major ? 0.28 : 0.16),
            accent,
            lit,
          )!,
      );
    }

    final way = Offset.fromDirection(_from + _turn * reached);
    canvas.drawLine(
      centre + way * (r * 0.12),
      centre + way * (r * 0.70),
      stroke
        ..strokeWidth = 4
        ..color = ink,
    );
    canvas.drawCircle(
      centre,
      r * 0.06,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = ink,
    );
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.needle != needle ||
      old.ink != ink ||
      old.accent != accent ||
      old.glass != glass;
}
