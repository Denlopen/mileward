import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/providers.dart';
import '../../theme.dart';
import '../../widgets/bento.dart';
import '../../widgets/glass_dialog.dart';
import '../../widgets/spring_card.dart' show kOpenSpring;
import 'tab_hints.dart';

/// The first tour: a light moves over Home from one real control to the
/// next, with a line about each. It runs once, when there is a car to show,
/// and again from More.

/// What the tour points at, in order.
enum TourStop {
  due(
    'What’s due next',
    'Service, insurance and road tax count down here.',
    pad: 6,
    radius: kCardRadius + 6,
  ),
  log(
    'Log from anywhere',
    '+ logs a fill-up, a service or anything else. The tabs are Home, '
        'History, Fuel and Health.',
    pad: 6,
    radius: 34,
  ),
  car(
    'Your vehicle',
    'Tap its name to edit it, change the colour or add another.',
    pad: 8,
    radius: 18,
  ),
  more(
    'It all stays with you',
    'No account to make. Save a backup file or see this tour again from here.',
    pad: 0,
    radius: 24,
  );

  const TourStop(
    this.title,
    this.text, {
    required this.pad,
    required this.radius,
  });

  final String title;
  final String text;

  /// Room between the control and the edge of the light.
  final double pad;
  final double radius;
}

final _spots = {for (final s in TourStop.values) s: GlobalKey()};

/// Marks the control a [TourStop] points at. One of each on screen.
class TourSpot extends StatelessWidget {
  TourSpot(this.stop, {required this.child}) : super(key: _spots[stop]);
  final TourStop stop;
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Where [stop]'s control is on screen, or null when it isn't.
Rect? _rectOf(TourStop stop) {
  final box = _spots[stop]!.currentContext?.findRenderObject();
  if (box is! RenderBox || !box.attached || !box.hasSize) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// Home may be scrolled, or longer than the screen at a large text size.
Future<void> _bringIntoView(BuildContext context, TourStop stop) async {
  final spot = _spots[stop]!.currentContext;
  final rect = _rectOf(stop);
  if (spot == null || rect == null) return;
  final page = Scrollable.maybeOf(spot)?.position;
  if (page == null) return;
  final media = MediaQuery.of(context);
  final top = media.viewPadding.top + 12;
  final bottom = (_rectOf(TourStop.log)?.top ?? media.size.height) - 16;
  final by = rect.top < top
      ? rect.top - top
      : math.max(0.0, math.min(rect.bottom - bottom, rect.top - top));
  final to = (page.pixels + by).clamp(
    page.minScrollExtent,
    page.maxScrollExtent,
  );
  if ((to - page.pixels).abs() < 1) return;
  if (MediaQuery.disableAnimationsOf(context)) {
    page.jumpTo(to);
    return WidgetsBinding.instance.endOfFrame;
  }
  await page.animateTo(
    to,
    duration: const Duration(milliseconds: 220),
    curve: Curves.easeOutCubic,
  );
  // The last bit of scrolling is only laid out at the end of the frame.
  await WidgetsBinding.instance.endOfFrame;
}

final tourProvider = AsyncNotifierProvider<Tour, bool>(Tour.new);

/// True while the tour is waiting to be shown. An empty file on the phone
/// remembers that it was; the logbook and its backups know nothing of it.
class Tour extends AsyncNotifier<bool> {
  Tour([this._folder = getApplicationSupportDirectory]);
  final Future<Directory> Function() _folder;

  Future<File> _mark() async => File('${(await _folder()).path}/tour_seen');

  @override
  Future<bool> build() async {
    try {
      return !await (await _mark()).exists();
    } catch (_) {
      // Better no tour than one on every start.
      return false;
    }
  }

  void replay() => state = const AsyncData(true);

  Future<void> done() async {
    state = const AsyncData(false);
    try {
      await (await _mark()).create(recursive: true);
    } catch (e) {
      debugPrint('Tour: $e');
    }
  }
}

/// Around the tabs: starts the tour once Home is in view with a car on it
/// and nothing over it.
class TourStarter extends ConsumerStatefulWidget {
  const TourStarter({super.key, required this.onHome, required this.child});
  final bool onHome;
  final Widget child;

  @override
  ConsumerState<TourStarter> createState() => _TourStarterState();
}

class _TourStarterState extends ConsumerState<TourStarter> {
  // Lets the page that was over Home finish closing first.
  static const _wait = Duration(milliseconds: 700);

  Timer? _timer;
  bool _running = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    _timer = null;
    if (!mounted || _running) return;
    _running = true;
    await _bringIntoView(context, TourStop.values.first);
    if (!mounted) return;
    final finished = await showGeneralDialog<bool>(
      context: context,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 320),
      // It draws its own way in, as GlassDialog does.
      transitionBuilder: (_, _, _, child) => child,
      pageBuilder: (_, animation, _) => _TourView(animation: animation),
    );
    _running = false;
    if (!mounted) return;
    // Whoever skips the tour doesn't want the rest of it tab by tab.
    if (finished != true) unawaited(ref.read(tabHintsProvider.notifier).skip());
    await ref.read(tourProvider.notifier).done();
  }

  @override
  Widget build(BuildContext context) {
    final ready =
        (ref.watch(tourProvider).value ?? false) &&
        ref.watch(activeVehicleProvider) != null &&
        widget.onHome &&
        (ModalRoute.isCurrentOf(context) ?? false) &&
        !_running;
    if (!ready) {
      _timer?.cancel();
      _timer = null;
    } else {
      _timer ??= Timer(_wait, _start);
    }
    return widget.child;
  }
}

class _TourView extends StatefulWidget {
  const _TourView({required this.animation});
  final Animation<double> animation;

  @override
  State<_TourView> createState() => _TourViewState();
}

class _TourViewState extends State<_TourView>
    with SingleTickerProviderStateMixin {
  // The light travels on the spring the cards open on.
  late final _move = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (kOpenSpring.seconds * 1000).round()),
    value: 1,
  );

  int _step = 0;
  _Light _from = _Light.none;
  _Light _to = _Light.none;

  TourStop get _stop => TourStop.values[_step];
  bool get _last => _step == TourStop.values.length - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Turning the phone or changing the text size moves the controls.
    MediaQuery.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await _bringIntoView(context, _stop);
      if (!mounted) return;
      setState(() => _from = _to = _Light.on(_stop));
    });
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  Future<void> _go(int step) async {
    setState(() => _step = step);
    await _bringIntoView(context, _stop);
    // Tapped on again while the page was scrolling.
    if (!mounted || _step != step) return;
    final t = kOpenSpring.transform(_move.value);
    _from = _Light.lerp(_from, _to, t);
    _to = _Light.on(_stop);
    if (MediaQuery.disableAnimationsOf(context)) {
      setState(() => _move.value = 1);
    } else {
      _move.forward(from: 0);
    }
  }

  void _close() {
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      Navigator.of(context).pop(_last);
    }
  }

  void _next() => _last ? _close() : _go(_step + 1);

  @override
  Widget build(BuildContext context) {
    final light = Theme.of(context).brightness == Brightness.light;
    final safe = MediaQuery.viewPaddingOf(context);
    return PopScope(
      // Back goes back a stop, and out from the first one.
      canPop: _step == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _go(_step - 1);
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: _next,
        child: AnimatedBuilder(
          animation: Listenable.merge([widget.animation, _move]),
          child: _TourCard(
            step: _step,
            onNext: _next,
            onSkip: _last ? null : _close,
          ),
          builder: (context, card) {
            final shown = Curves.easeOutCubic.transform(widget.animation.value);
            final t = kOpenSpring.transform(_move.value);
            return CustomPaint(
              painter: _LightPainter(
                light: _Light.lerp(_from, _to, t),
                // Closes in on the first control as the tour opens.
                spread: 28 * (1 - shown),
                dim: Colors.black.withValues(
                  alpha: (light ? 0.30 : 0.62) * shown,
                ),
                edge: Colors.white.withValues(
                  alpha: (light ? 0.9 : 0.34) * shown,
                ),
              ),
              child: CustomSingleChildLayout(
                delegate: _BesideLight(_from.rect, _to.rect, t, safe),
                child: ClipRSuperellipse(
                  borderRadius: const BorderRadius.all(
                    Radius.circular(kCardRadius),
                  ),
                  child: BackdropFilter(
                    filter: glassBlur(shown),
                    child: Opacity(opacity: shown, child: card),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The lit part of the screen.
class _Light {
  const _Light(this.rect, this.radius);
  static const none = _Light(Rect.zero, 0);

  factory _Light.on(TourStop stop) {
    final rect = _rectOf(stop);
    return rect == null ? none : _Light(rect.inflate(stop.pad), stop.radius);
  }

  static _Light lerp(_Light a, _Light b, double t) => _Light(
    Rect.lerp(a.rect, b.rect, t)!,
    // The spring runs a little past its end.
    math.max(0, a.radius + (b.radius - a.radius) * t),
  );

  final Rect rect;
  final double radius;
}

class _LightPainter extends CustomPainter {
  const _LightPainter({
    required this.light,
    required this.spread,
    required this.dim,
    required this.edge,
  });
  final _Light light;
  final double spread;
  final Color dim;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    final hole = RSuperellipse.fromRectAndRadius(
      light.rect.inflate(spread),
      Radius.circular(light.radius + spread),
    );
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Offset.zero & size)
        ..addRSuperellipse(hole),
      Paint()..color = dim,
    );
    canvas.drawRSuperellipse(
      hole,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = edge,
    );
  }

  @override
  bool shouldRepaint(_LightPainter old) =>
      old.light.rect != light.rect ||
      old.light.radius != light.radius ||
      old.spread != spread ||
      old.dim != dim ||
      old.edge != edge;
}

/// Puts the words under the light, or over it where there is no room, and
/// carries them along as it moves.
class _BesideLight extends SingleChildLayoutDelegate {
  const _BesideLight(this.from, this.to, this.t, this.safe);
  final Rect from;
  final Rect to;
  final double t;
  final EdgeInsets safe;

  static const _side = 20.0;
  static const _gap = 14.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(
        maxWidth: math.min(340, constraints.maxWidth - 2 * _side),
        maxHeight: math.max(0, constraints.maxHeight - safe.vertical - 24),
      );

  Offset _at(Rect light, Size size, Size card) {
    final top = safe.top + 12;
    final bottom = size.height - safe.bottom - 12 - card.height;
    final under = light.bottom + _gap;
    final y = under <= bottom ? under : light.top - _gap - card.height;
    return Offset(
      (light.center.dx - card.width / 2).clamp(
        _side,
        math.max(_side, size.width - _side - card.width),
      ),
      y.clamp(top, math.max(top, bottom)),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) =>
      Offset.lerp(_at(from, size, childSize), _at(to, size, childSize), t)!;

  @override
  bool shouldRelayout(_BesideLight old) =>
      old.from != from || old.to != to || old.t != t || old.safe != safe;
}

/// The words, on the cards' glass.
class _TourCard extends StatelessWidget {
  const _TourCard({
    required this.step,
    required this.onNext,
    required this.onSkip,
  });
  final int step;
  final VoidCallback onNext;

  /// Null on the last stop.
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stop = TourStop.values[step];
    final count = TourStop.values.length;
    final still = MediaQuery.disableAnimationsOf(context);
    return GlassRim(
      child: Material(
        color: MilewardColors.of(context).glass,
        shape: kCardShape,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 12, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedSwitcher(
                duration: Duration(milliseconds: still ? 0 : 260),
                // One set of words is gone before the next shows.
                switchInCurve: const Interval(0.5, 1),
                switchOutCurve: const Interval(0.5, 1),
                layoutBuilder: (now, before) => Stack(
                  children: [
                    // The old words fade where they are and take no room.
                    for (final w in before)
                      Positioned(top: 0, left: 0, right: 0, child: w),
                    ?now,
                  ],
                ),
                child: Semantics(
                  key: ValueKey(step),
                  scopesRoute: true,
                  namesRoute: true,
                  liveRegion: true,
                  explicitChildNodes: true,
                  label: 'Tour, ${step + 1} of $count',
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(stop.title, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(stop.text, style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (var i = 0; i < count; i++)
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: i == step ? 0.85 : 0.22,
                        ),
                        shape: BoxShape.circle,
                      ),
                    ),
                  const Spacer(),
                  if (onSkip != null)
                    TextButton(
                      onPressed: onSkip,
                      style: TextButton.styleFrom(
                        foregroundColor: theme.colorScheme.onSurface,
                        minimumSize: const Size(56, 40),
                      ),
                      child: const Text('Skip'),
                    ),
                  const SizedBox(width: 4),
                  FilledButton(
                    onPressed: onNext,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(72, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      textStyle: theme.textTheme.labelLarge,
                    ),
                    child: Text(onSkip == null ? 'Done' : 'Next'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
