import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/physics.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/tour/tour.dart';
import '../data/vehicle_kind.dart';
import '../theme.dart';

import 'card_expand.dart';
import 'spring_card.dart' show PullToClose;
import 'text_fit.dart';

/// Building blocks for the bento layout: glass cards of mixed sizes, a
/// Malaysian-style plate, a faint glow of the car's colour, and small
/// drawn charts (sparkline, progress ring, top-down car).

/// Glass card: see-through over the page's [TintGlow], with a light rim.
/// Nothing but that glow is ever behind a card, and it is already soft, so
/// a live blur would cost frames and change nothing. Tappable when [onTap]
/// is set.
class BentoCard extends StatelessWidget {
  const BentoCard({
    super.key,
    required this.child,
    this.onTap,
    this.color,
    this.padding = const EdgeInsets.fromLTRB(18, 16, 18, 16),
    this.semanticLabel,
    this.hasButton = false,
  }) : _section = false;

  /// A tappable part of a card that holds more than one thing. It moves like
  /// a card of its own, but the card around it draws the glass and the edge.
  const BentoCard.section({
    super.key,
    required this.child,
    required VoidCallback this.onTap,
    this.color = Colors.transparent,
    this.padding = const EdgeInsets.fromLTRB(18, 16, 18, 16),
    this.semanticLabel,
  }) : _section = true,
       hasButton = true;

  final bool _section;
  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;

  /// Holds a [CardButton], so pages can grow out of this card even when the
  /// card itself does nothing on a tap.
  final bool hasButton;

  @override
  Widget build(BuildContext context) {
    final face = color ?? MilewardColors.of(context).glass;
    final card = onTap == null && !hasButton
        ? GlassRim(
            child: Material(
              color: face,
              shape: kCardShape,
              clipBehavior: Clip.antiAlias,
              child: Padding(padding: padding, child: child),
            ),
          )
        : _TapCard(
            face: face,
            padding: padding,
            onTap: onTap,
            section: _section,
            child: child,
          );
    if (semanticLabel == null) return card;
    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      container: true,
      child: card,
    );
  }
}

/// Light catching the edge of a card: bright at the top left, gone by the
/// middle, a trace at the bottom right.
class GlassRim extends StatelessWidget {
  const GlassRim({super.key, required this.child, this.radius = kCardRadius});
  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _RimPainter(
      Theme.of(context).brightness == Brightness.light ? 0.95 : 0.26,
      radius,
    ),
    child: child,
  );
}

class _RimPainter extends CustomPainter {
  const _RimPainter(this.strength, this.radius);
  final double strength;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    Color white(double a) => Colors.white.withValues(alpha: a * strength);
    canvas.drawRSuperellipse(
      RSuperellipse.fromRectAndRadius(
        rect.deflate(0.5),
        Radius.circular(radius - 0.5),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [white(1), white(0.15), white(0.45)],
          stops: const [0, 0.55, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_RimPainter old) =>
      old.strength != strength || old.radius != radius;
}

/// The page ground as it looks behind a card, glow included. Goes under a
/// card's picture while a page grows out of it.
Color groundBehindCards(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  return Color.alphaBlend(
    scheme.primary.withValues(alpha: 0.10),
    scheme.surface,
  );
}

/// A glass card as one solid colour, for rows lifted out of one.
Color solidGlass(BuildContext context) => Color.alphaBlend(
  MilewardColors.of(context).glass,
  groundBehindCards(context),
);

/// A tappable card that answers like an App Store card: it sinks a little
/// under the finger, springs back on release, and lands with a small
/// rippling bounce when a page opened from it closes back into it.
class _TapCard extends StatefulWidget {
  const _TapCard({
    required this.face,
    required this.padding,
    required this.onTap,
    required this.section,
    required this.child,
  });

  final Color face;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool section;
  final Widget child;

  @override
  State<_TapCard> createState() => _TapCardState();
}

SpringDescription _spring(double response, double damping) =>
    SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: math.pow(2 * math.pi / response, 2).toDouble(),
      ratio: damping,
    );

/// Release: back to size with a hint of bounce.
final _release = _spring(0.3, 0.6);

/// Landing: a soft give, then one barely-there rebound.
final _landing = _spring(0.34, 0.5);

class _TapCardState extends State<_TapCard>
    with SingleTickerProviderStateMixin {
  late final _scale = AnimationController.unbounded(vsync: this, value: 1);
  final _face = GlobalKey();

  bool get _still => MediaQuery.disableAnimationsOf(context);

  void _down(PointerDownEvent _) {
    // A card that only holds a button must not answer to other touches.
    if (_still || widget.onTap == null) return;
    _scale.animateTo(
      0.96,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
    );
  }

  void _up(PointerEvent _) {
    if (_still || widget.onTap == null) return;
    _scale.animateWith(SpringSimulation(_release, _scale.value, 1, 0));
  }

  /// The page is landing back in this card: carry its motion on as a small
  /// give that starts at full size, moving inward.
  void _land() {
    if (!mounted || _still) return;
    _scale.animateWith(SpringSimulation(_landing, 1, 1, -0.45));
  }

  /// Pages opened from a card, or from a button on it, grow out of the card
  /// (card_expand, spring_card).
  void _mark() {
    final ground = widget.section
        ? solidGlass(context)
        : groundBehindCards(context);
    CardLaunch.mark(
      LaunchOrigin(
        context: context,
        face: _face,
        fill: ground,
        blank: Color.alphaBlend(widget.face, ground),
      ),
      onReturn: _land,
      scale: _scale,
    );
  }

  void _tap() {
    _mark();
    widget.onTap?.call();
  }

  @override
  void dispose() {
    _scale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final face = Material(
      color: widget.face,
      shape: widget.section ? null : kCardShape,
      clipBehavior: widget.section ? Clip.none : Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap == null ? null : _tap,
        // The card answers by moving, not with a ripple.
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.black.withValues(alpha: 0.03),
        child: Padding(
          padding: widget.padding,
          child: _CardMark(mark: _mark, child: widget.child),
        ),
      ),
    );
    return Listener(
      onPointerDown: _down,
      onPointerUp: _up,
      onPointerCancel: _up,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (context, card) =>
            Transform.scale(scale: _scale.value, child: card),
        child: CardSpot(
          child: RepaintBoundary(
            key: _face,
            child: widget.section ? face : GlassRim(child: face),
          ),
        ),
      ),
    );
  }
}

/// Lets a [CardButton] open its page from the card around it.
class _CardMark extends InheritedWidget {
  const _CardMark({required this.mark, required super.child});
  final VoidCallback mark;

  @override
  bool updateShouldNotify(_CardMark old) => false;
}

/// A button on a [BentoCard]. Its page grows out of the whole card and closes
/// back into it, the same as a tap on the card, not out of the small button.
class CardButton extends StatelessWidget {
  const CardButton({
    super.key,
    required this.label,
    required this.path,
    this.style,
  });

  final String label;
  final String path;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: () {
      context.getInheritedWidgetOfExactType<_CardMark>()?.mark();
      context.push(path);
    },
    style: style,
    child: Text(label),
  );
}

/// The one main action of a page opened from a card, right under its first
/// card: the same place and look on every such page.
class PageAction extends StatelessWidget {
  const PageAction({
    super.key,
    required this.label,
    required this.path,
    this.icon = Icons.add_rounded,
  });

  final String label;
  final String path;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: LaunchSource(
      radius: 26,
      builder: (context, origin) => FilledButton.icon(
        onPressed: () {
          CardLaunch.mark(origin);
          context.push(path);
        },
        icon: Icon(icon),
        label: Text(label),
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
      ),
    ),
  );
}

/// Small grey label at the top of a card, with an optional status dot.
class CardLabel extends StatelessWidget {
  const CardLabel(this.text, {super.key, this.dot, this.color});

  final String text;
  final Color? dot;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
      fontWeight: FontWeight.w600,
      color: color ?? MilewardColors.of(context).secondaryLabel,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (dot != null) ...[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
        ],
        Flexible(child: Text(text, style: style)),
      ],
    );
  }
}

/// A big thin number with a small unit after it, e.g. "178 days". Shrinks
/// when it doesn't fit: rupiah run into the millions.
class BigFigure extends StatelessWidget {
  const BigFigure(
    this.value, {
    super.key,
    this.unit,
    this.size = 34,
    this.color,
    this.unitColor,
    this.prefix,
  });

  final String value;
  final String? unit;

  /// Small text before the value, e.g. "RM".
  final String? prefix;
  final double size;
  final Color? color;
  final Color? unitColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = color ?? theme.colorScheme.onSurface;
    final secondary = unitColor ?? MilewardColors.of(context).secondaryLabel;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text.rich(
        TextSpan(
          children: [
            if (prefix != null)
              TextSpan(
                text: '$prefix ',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: math.max(13, size * 0.4),
                  fontWeight: FontWeight.w400,
                  color: secondary,
                ),
              ),
            TextSpan(
              text: value,
              style: theme.textTheme.displaySmall?.copyWith(
                fontSize: size,
                fontWeight: FontWeight.w200,
                letterSpacing: -size * 0.04,
                height: 1,
                color: ink,
              ),
            ),
            if (unit != null)
              TextSpan(
                text: ' $unit',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: math.max(13, size * 0.32),
                  fontWeight: FontWeight.w400,
                  color: secondary,
                ),
              ),
          ],
          style: theme.textTheme.bodyMedium,
        ),
        maxLines: 1,
        softWrap: false,
      ),
    );
  }
}

/// Number plate in the Malaysian style: white letters on black.
class PlateBadge extends StatelessWidget {
  const PlateBadge(this.plate, {super.key, this.large = false});

  final String plate;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Plate $plate',
      excludeSemantics: true,
      child: Container(
        // Room around the letters, whatever the text size.
        height:
            MediaQuery.textScalerOf(context).scale(large ? 18 : 12.5) +
            (large ? 14 : 9.5),
        padding: EdgeInsets.symmetric(horizontal: large ? 12 : 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          borderRadius: BorderRadius.circular(large ? 7 : 5),
          // On a black ground the plate needs its rim, like the real one.
          border: Theme.of(context).brightness == Brightness.dark
              ? Border.all(color: Colors.white.withValues(alpha: 0.35))
              : null,
        ),
        child: Text(
          plate.toUpperCase(),
          style: TextStyle(
            fontFamily: 'Inter',
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: large ? 18 : 12.5,
            letterSpacing: large ? 2.2 : 1.5,
            height: 1,
          ),
        ),
      ),
    );
  }
}

/// Soft pools of the car's colour behind a page's cards. It stays put while
/// they scroll over it, which is what makes them read as glass.
class TintGlow extends StatelessWidget {
  const TintGlow({super.key, this.opacity = 1});

  /// Fades it by its own paint, without a layer.
  final double opacity;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _GlowPainter(
          Theme.of(context).colorScheme.primary,
          opacity *
              (Theme.of(context).brightness == Brightness.light ? 0.34 : 0.42),
        ),
      ),
    ),
  );
}

class _GlowPainter extends CustomPainter {
  const _GlowPainter(this.color, this.strength);
  final Color color;
  final double strength;

  // One soft white blob, drawn once and then tinted. Live gradients this
  // size cost three full-screen shaders on every frame of every scroll.
  static final ui.Image _blob = _makeBlob();

  static ui.Image _makeBlob() {
    const side = 128.0;
    final recorder = ui.PictureRecorder();
    const rect = Rect.fromLTWH(0, 0, side, side);
    Canvas(recorder).drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFFFFFFF), Color(0x73FFFFFF), Color(0x00FFFFFF)],
          stops: [0, 0.5, 1],
        ).createShader(rect),
    );
    final picture = recorder.endRecording();
    final image = picture.toImageSync(side.toInt(), side.toInt());
    picture.dispose();
    return image;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final hsl = HSLColor.fromColor(color);
    // Neighbouring hues, so the wash shifts a little down the page.
    Color shift(double by) => hsl.withHue((hsl.hue + by + 360) % 360).toColor();
    void pool(double x, double y, double radius, Color c, double a) {
      canvas.drawImageRect(
        _blob,
        Offset.zero & Size(_blob.width.toDouble(), _blob.height.toDouble()),
        Rect.fromCircle(
          center: Offset(size.width * x, size.height * y),
          radius: size.width * radius,
        ),
        Paint()
          ..filterQuality = FilterQuality.medium
          ..colorFilter = ColorFilter.mode(
            c.withValues(alpha: a * strength),
            BlendMode.srcIn,
          ),
      );
    }

    canvas.clipRect(Offset.zero & size);
    pool(0.10, 0.10, 1.0, color, 1);
    pool(1.05, 0.46, 0.85, shift(28), 0.8);
    pool(0.05, 0.86, 0.9, shift(-24), 0.7);
  }

  @override
  bool shouldRepaint(_GlowPainter old) =>
      old.color != color || old.strength != strength;
}

/// The phone's own bars: clear, so the page runs on behind them, with icons
/// that show up on it.
SystemUiOverlayStyle systemBars(Brightness brightness) {
  final icons = brightness == Brightness.light
      ? Brightness.dark
      : Brightness.light;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: icons,
    statusBarBrightness: brightness,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: icons,
    // Otherwise Android lays a pale strip behind the Back, Home and Recents
    // buttons.
    systemNavigationBarContrastEnforced: false,
  );
}

/// The ground every page stands on: the car's colour, with a see-through
/// Scaffold over it. The tabs share one wash, drawn by the shell, so it holds
/// still and only their cards move when swiping between them; anything opened
/// over them brings its own.
class GlassScaffold extends StatelessWidget {
  const GlassScaffold({super.key, this.title, this.action, required this.body});

  /// Shown in a bar with a back button. Every page but the tabs has one.
  final String? title;

  /// At the end of that bar.
  final Widget? action;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    // Gesture navigation keeps the screen's side edges for itself, and its
    // handle is thin. Some phones report side edges with the buttons too.
    final buttons =
        MediaQuery.systemGestureInsetsOf(context).left == 0 ||
        MediaQuery.viewPaddingOf(context).bottom >= 40;
    // A page opened straight from a notification has no tabs under it.
    final onTabs =
        SharedWash.of(context) && !(ModalRoute.canPopOf(context) ?? false);
    final page = Scaffold(
      backgroundColor: Colors.transparent,
      appBar: title == null
          ? null
          : AppBar(
              title: Text(title),
              actions: [?action],
              actionsPadding: const EdgeInsets.only(right: 8),
              backgroundColor: Colors.transparent,
              // Left alone it reads a clear bar as black and turns the
              // clock white.
              systemOverlayStyle: systemBars(Theme.of(context).brightness),
            ),
      // The page ends above the phone's buttons, so none of its own can lie
      // under them, wherever it is scrolled to.
      body: buttons && !onTabs
          ? SafeArea(top: false, left: false, right: false, child: body)
          : body,
    );
    if (onTabs) return page;
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const TintGlow(),
          if (buttons) _ClearButtons(child: page) else page,
        ],
      ),
    );
  }
}

/// Fades a page out above the phone's Back, Home and Recents buttons, so its
/// text never runs through them. The tabs fade out under their own bar.
class _ClearButtons extends StatelessWidget {
  const _ClearButtons({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Nothing while the keyboard covers them.
    final bar = MediaQuery.paddingOf(context).bottom;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) {
        final end = bar == 0 ? rect.bottom + 16 : rect.bottom - bar;
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [Colors.black, Colors.transparent],
        ).createShader(Rect.fromLTRB(rect.left, end - 16, rect.right, end));
      },
      child: child,
    );
  }
}

/// The wash the tabs share, with [child] over it.
class SharedWash extends InheritedWidget {
  SharedWash({super.key, required Widget child})
    : super(
        child: Stack(fit: StackFit.expand, children: [const TintGlow(), child]),
      );

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SharedWash>() != null;

  @override
  bool updateShouldNotify(SharedWash old) => false;
}

/// Marks what lies on a glass sheet, which is one panel already: groups on it
/// draw no card of their own.
class OnSheet extends InheritedWidget {
  const OnSheet({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OnSheet>() != null;

  @override
  bool updateShouldNotify(OnSheet old) => false;
}

/// The glass card behind grouped rows and form fields.
class GlassPanel extends StatelessWidget {
  const GlassPanel({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (OnSheet.of(context)) return child;
    return GlassRim(
      child: Material(
        color: MilewardColors.of(context).glass,
        shape: kCardShape,
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

/// A tab's page: a plate and title, then [children]. Opened over Home
/// instead, the [GlassScaffold] around it has the title.
class TabPage extends StatelessWidget {
  const TabPage({
    super.key,
    required this.plate,
    required this.title,
    required this.children,
    this.subtitle,
    this.trailing,
    this.onTitleTap,
  });

  final String plate;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTitleTap;
  final List<Widget> children;

  /// Only Home's name opens the car menu, so only Home's is on the tour.
  Widget _nameSpot(Widget name) =>
      onTitleTap == null ? name : TourSpot(TourStop.car, child: name);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = MilewardColors.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom + 24;
    // Opened from a Home card, over Home, rather than as a tab.
    final pushed = ModalRoute.canPopOf(context) ?? false;

    Widget heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _nameSpot(
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontSize: 32,
                      letterSpacing: -0.7,
                    ),
                  ),
                ),
              ),
              if (onTitleTap != null)
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: colors.secondaryLabel,
                ),
            ],
          ),
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              subtitle!,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                color: colors.secondaryLabel,
              ),
            ),
          ),
      ],
    );
    if (onTitleTap != null) {
      heading = InkWell(
        onTap: onTitleTap,
        borderRadius: BorderRadius.circular(12),
        child: heading,
      );
    }

    Widget list([ScrollPhysics? physics, ScrollController? controller]) =>
        ListView(
          controller: controller,
          physics: physics,
          padding: EdgeInsets.fromLTRB(20, pushed ? 4 : 6, 20, bottom),
          children: [
            if (!pushed) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: [
                    PlateBadge(plate),
                    const Spacer(),
                    SizedBox(height: 48, child: trailing),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 22),
                child: heading,
              ),
            ],
            ...children,
          ],
        );

    return SafeArea(
      bottom: false,
      child: pushed
          ? PullToClose(
              builder: (context, physics, controller) =>
                  list(physics, controller),
            )
          : list(),
    );
  }
}

/// Two cards side by side.
class BentoRow extends StatelessWidget {
  const BentoRow({super.key, required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: left),
          const SizedBox(width: 12),
          Expanded(child: right),
        ],
      ),
    );
  }
}

/// Thin line through [values], with a dot on the last one.
class Sparkline extends StatelessWidget {
  const Sparkline({
    super.key,
    required this.values,
    required this.color,
    this.height = 46,
    this.strokeWidth = 1.8,
    this.bleed = 0,
  });

  final List<double> values;
  final Color color;
  final double height;
  final double strokeWidth;

  /// Above 0 the line runs edge to edge with no end dot, and its colour
  /// fades out over this much extra height below it.
  final double bleed;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height + bleed,
    child: CustomPaint(
      size: Size.infinite,
      painter: _SparkPainter(values, color, strokeWidth, bleed),
    ),
  );
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.values, this.color, this.strokeWidth, this.bleed);
  final List<double> values;
  final Color color;
  final double strokeWidth;
  final double bleed;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final lo = values.reduce(math.min);
    final hi = values.reduce(math.max);
    final span = hi - lo == 0 ? 1.0 : hi - lo;
    const pad = 4.0;
    final side = bleed > 0 ? 0.0 : pad;
    Offset at(int i) => Offset(
      side + i * (size.width - 2 * side) / (values.length - 1),
      pad + (1 - (values[i] - lo) / span) * (size.height - bleed - 2 * pad),
    );
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      // Flat at every point, so the curve never passes a real value.
      final a = at(i - 1), b = at(i), mid = (a.dx + b.dx) / 2;
      path.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
    }
    if (bleed > 0) {
      canvas.drawPath(
        Path.from(path)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close(),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: 0.28),
              color.withValues(alpha: 0.02),
            ],
          ).createShader(Offset.zero & size),
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    if (bleed > 0) return;
    canvas.drawCircle(at(values.length - 1), 3.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      old.values != values || old.color != color || old.bleed != bleed;
}

/// Ring that fills to [fraction] (0..1).
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.fraction,
    required this.color,
    required this.track,
    this.size = 92,
    this.strokeWidth = 9,
    this.child,
  });

  final double fraction;
  final Color color;
  final Color track;
  final double size;
  final double strokeWidth;
  final Widget? child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: _RingPainter(
        fraction.clamp(0, 1).toDouble(),
        color,
        track,
        strokeWidth,
      ),
      child: Center(child: child),
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.fraction, this.color, this.track, this.strokeWidth);
  final double fraction;
  final Color color;
  final Color track;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = rect.deflate(strokeWidth / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, 0, math.pi * 2, false, base..color = track);
    if (fraction > 0) {
      canvas.drawArc(
        r,
        -math.pi / 2,
        math.pi * 2 * fraction,
        false,
        base..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction || old.color != color;
}

/// The vehicle from above, its tyres coloured by status (null = not
/// tracked), with an optional battery outline.
class VehiclePlan extends StatelessWidget {
  const VehiclePlan({
    super.key,
    required this.kind,
    required this.tyre,
    this.battery,
    this.width = 64,
  });

  final VehicleKind kind;

  /// The colour of the tyre on a wheel of [kind].
  final Color? Function(String position) tyre;
  final Color? battery;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = MilewardColors.of(context);
    final painter = switch (kind) {
      VehicleKind.car => _CarPainter.new,
      VehicleKind.motorcycle => _MotorcyclePainter.new,
      VehicleKind.van => _VanPainter.new,
      VehicleKind.pickup => _PickupPainter.new,
    };
    return SizedBox(
      width: width,
      height: width * 1.53,
      child: CustomPaint(
        painter: painter(
          body: theme.colorScheme.surfaceContainer,
          outline: colors.separator,
          glass: theme.colorScheme.primaryContainer,
          missing: colors.separator,
          tyres: [for (final p in kind.wheels) tyre(p)],
          battery: battery,
        ),
      ),
    );
  }
}

/// What the drawings share. Each is on a 150x230 grid, scaled to fit.
abstract class _PlanPainter extends CustomPainter {
  _PlanPainter({
    required this.body,
    required this.outline,
    required this.glass,
    required this.missing,
    required this.tyres,
    required this.battery,
  });
  final Color body;
  final Color outline;
  final Color glass;
  final Color missing;
  final List<Color?> tyres;
  final Color? battery;

  RRect rr(double x, double y, double w, double h, double r) =>
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));

  void paintTyres(Canvas canvas, List<RRect> spots, double s) {
    for (final (i, spot) in spots.indexed) {
      final c = tyres[i];
      canvas.drawRRect(
        spot,
        c != null
            ? (Paint()..color = c)
            : (Paint()
                ..color = missing
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.5 / s),
      );
    }
  }

  /// Four tyres, where a car, van and pickup all have them.
  void paintCorners(Canvas canvas, double s) => paintTyres(canvas, [
    rr(15, 34, 16, 42, 6),
    rr(119, 34, 16, 42, 6),
    rr(15, 154, 16, 42, 6),
    rr(119, 154, 16, 42, 6),
  ], s);

  /// Door mirrors, to be drawn before the body that covers their roots.
  void paintMirrors(Canvas canvas, Paint line, double y) {
    for (final x in const [20.0, 114.0]) {
      canvas.drawRRect(rr(x, y, 16, 9, 4.5), Paint()..color = body);
      canvas.drawRRect(rr(x, y, 16, 9, 4.5), line);
    }
  }

  void paintBattery(Canvas canvas, RRect spot) {
    if (battery case final c?) {
      canvas.drawRRect(
        spot,
        Paint()
          ..color = c
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
    }
  }

  @override
  bool shouldRepaint(_PlanPainter old) => true;
}

class _CarPainter extends _PlanPainter {
  _CarPainter({
    required super.body,
    required super.outline,
    required super.glass,
    required super.missing,
    required super.tyres,
    required super.battery,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 150x230 grid, scaled to fit.
    final s = size.width / 150;
    canvas.scale(s, s);
    RRect rr(double x, double y, double w, double h, double r) =>
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));
    final line = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1 / s;

    paintMirrors(canvas, line, 84);

    // A rounded nose, near-straight flanks and a squarer tail.
    final shell = Path()
      ..moveTo(75, 6)
      ..cubicTo(104, 6, 116, 18, 118, 48)
      ..cubicTo(120, 90, 120, 140, 119, 186)
      ..cubicTo(118, 214, 106, 224, 75, 224)
      ..cubicTo(44, 224, 32, 214, 31, 186)
      ..cubicTo(30, 140, 30, 90, 32, 48)
      ..cubicTo(34, 18, 46, 6, 75, 6)
      ..close();
    canvas.drawPath(shell, Paint()..color = body);
    canvas.drawPath(shell, line);

    // Windscreen, rear window, then the side windows.
    final pane = Paint()..color = glass;
    canvas.drawPath(
      Path()
        ..moveTo(42, 80)
        ..quadraticBezierTo(75, 60, 108, 80)
        ..lineTo(101, 105)
        ..quadraticBezierTo(75, 96, 49, 105)
        ..close(),
      pane,
    );
    canvas.drawPath(
      Path()
        ..moveTo(49, 170)
        ..quadraticBezierTo(75, 176, 101, 170)
        ..lineTo(107, 190)
        ..quadraticBezierTo(75, 203, 43, 190)
        ..close(),
      pane,
    );
    for (final flip in const [false, true]) {
      double x(double v) => flip ? 150 - v : v;
      canvas.drawPath(
        Path()
          ..moveTo(x(38), 88)
          ..lineTo(x(45), 110)
          ..lineTo(x(45), 165)
          ..lineTo(x(39), 183)
          ..quadraticBezierTo(x(37), 135, x(38), 88)
          ..close(),
        pane,
      );
    }

    paintCorners(canvas, s);
    paintBattery(canvas, rr(55, 20, 40, 26, 6));
  }
}

class _MotorcyclePainter extends _PlanPainter {
  _MotorcyclePainter({
    required super.body,
    required super.outline,
    required super.glass,
    required super.missing,
    required super.tyres,
    required super.battery,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 150;
    canvas.scale(s, s);
    final fill = Paint()..color = body;
    final line = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1 / s;
    void part(RRect r) {
      canvas.drawRRect(r, fill);
      canvas.drawRRect(r, line);
    }

    // The wheels run under the bodywork.
    paintTyres(canvas, [rr(66, 6, 18, 58, 9), rr(64, 164, 22, 60, 10)], s);

    // Fork legs, foot pegs and mirrors.
    for (final flip in const [false, true]) {
      double x(double v, double w) => flip ? 150 - v - w : v;
      part(rr(x(58, 5), 30, 5, 44, 2.5));
      part(rr(x(40, 18), 140, 18, 7, 3.5));
      // The stem runs from the handlebar up into the mirror.
      canvas.drawLine(
        Offset(flip ? 104 : 46, 72),
        Offset(flip ? 112 : 38, 58),
        Paint()
          ..color = outline
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
      part(rr(x(26, 20), 50, 20, 11, 5.5));
    }

    // Handlebar, swept back to the grips.
    final bar = Path()
      ..moveTo(75, 62)
      ..cubicTo(98, 62, 112, 68, 130, 82)
      ..cubicTo(134, 86, 129, 92, 124, 89)
      ..cubicTo(108, 79, 96, 75, 75, 75)
      ..cubicTo(54, 75, 42, 79, 26, 89)
      ..cubicTo(21, 92, 16, 86, 20, 82)
      ..cubicTo(38, 68, 52, 62, 75, 62)
      ..close();
    canvas.drawPath(bar, fill);
    canvas.drawPath(bar, line);

    // Headlight, a wide tank, a narrow waist and a tapering tail.
    final shell = Path()
      ..moveTo(75, 50)
      ..cubicTo(90, 50, 94, 60, 95, 74)
      ..cubicTo(102, 88, 101, 108, 92, 124)
      ..cubicTo(90, 134, 94, 142, 93, 154)
      ..cubicTo(92, 176, 86, 194, 75, 196)
      ..cubicTo(64, 194, 58, 176, 57, 154)
      ..cubicTo(56, 142, 60, 134, 58, 124)
      ..cubicTo(49, 108, 48, 88, 55, 74)
      ..cubicTo(56, 60, 60, 50, 75, 50)
      ..close();
    canvas.drawPath(shell, fill);
    canvas.drawPath(shell, line);

    // Headlight and seat.
    final pane = Paint()..color = glass;
    canvas.drawRRect(rr(65, 55, 20, 9, 4.5), pane);
    canvas.drawPath(
      Path()
        ..moveTo(64, 126)
        ..quadraticBezierTo(75, 119, 86, 126)
        ..cubicTo(85, 136, 88, 144, 87, 154)
        ..cubicTo(86, 170, 82, 184, 75, 186)
        ..cubicTo(68, 184, 64, 170, 63, 154)
        ..cubicTo(62, 144, 65, 136, 64, 126)
        ..close(),
      pane,
    );
    paintBattery(canvas, rr(60, 84, 30, 22, 6));
  }
}

class _VanPainter extends _PlanPainter {
  _VanPainter({
    required super.body,
    required super.outline,
    required super.glass,
    required super.missing,
    required super.tyres,
    required super.battery,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 150;
    canvas.scale(s, s);
    final line = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1 / s;
    paintMirrors(canvas, line, 80);

    // A blunt nose, then a box all the way back.
    final shell = Path()
      ..moveTo(75, 6)
      ..cubicTo(106, 6, 117, 12, 118, 36)
      ..lineTo(119, 210)
      ..cubicTo(119, 220, 114, 224, 104, 224)
      ..lineTo(46, 224)
      ..cubicTo(36, 224, 31, 220, 31, 210)
      ..lineTo(32, 36)
      ..cubicTo(33, 12, 44, 6, 75, 6)
      ..close();
    canvas.drawPath(shell, Paint()..color = body);
    canvas.drawPath(shell, line);

    // Windscreen, the two front side windows, then the rear doors.
    final pane = Paint()..color = glass;
    canvas.drawPath(
      Path()
        ..moveTo(40, 48)
        ..quadraticBezierTo(75, 32, 110, 48)
        ..lineTo(104, 72)
        ..quadraticBezierTo(75, 64, 46, 72)
        ..close(),
      pane,
    );
    for (final flip in const [false, true]) {
      double x(double v) => flip ? 150 - v : v;
      canvas.drawPath(
        Path()
          ..moveTo(x(37), 56)
          ..lineTo(x(43), 77)
          ..lineTo(x(43), 106)
          ..lineTo(x(37), 108)
          ..close(),
        pane,
      );
    }
    canvas.drawRRect(rr(42, 211, 30, 7, 3), pane);
    canvas.drawRRect(rr(78, 211, 30, 7, 3), pane);

    // Ribs pressed into the long roof.
    final rib = Paint()
      ..color = outline
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (final y in const [122.0, 144.0, 166.0, 188.0]) {
      canvas.drawLine(Offset(50, y), Offset(100, y), rib);
    }

    paintCorners(canvas, s);
    paintBattery(canvas, rr(57, 12, 36, 22, 6));
  }
}

class _PickupPainter extends _PlanPainter {
  _PickupPainter({
    required super.body,
    required super.outline,
    required super.glass,
    required super.missing,
    required super.tyres,
    required super.battery,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 150;
    canvas.scale(s, s);
    final line = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1 / s;
    paintMirrors(canvas, line, 78);

    // A squarer nose than a car's, and a flat tailgate.
    final shell = Path()
      ..moveTo(75, 6)
      ..cubicTo(106, 6, 116, 14, 118, 42)
      ..lineTo(119, 212)
      ..cubicTo(119, 220, 115, 224, 107, 224)
      ..lineTo(43, 224)
      ..cubicTo(35, 224, 31, 220, 31, 212)
      ..lineTo(32, 42)
      ..cubicTo(34, 14, 44, 6, 75, 6)
      ..close();
    canvas.drawPath(shell, Paint()..color = body);
    canvas.drawPath(shell, line);

    // The cab: windscreen, rear window, then the side windows.
    final pane = Paint()..color = glass;
    canvas.drawPath(
      Path()
        ..moveTo(41, 70)
        ..quadraticBezierTo(75, 52, 109, 70)
        ..lineTo(102, 92)
        ..quadraticBezierTo(75, 84, 48, 92)
        ..close(),
      pane,
    );
    canvas.drawPath(
      Path()
        ..moveTo(49, 120)
        ..quadraticBezierTo(75, 124, 101, 120)
        ..lineTo(105, 129)
        ..quadraticBezierTo(75, 134, 45, 129)
        ..close(),
      pane,
    );
    for (final flip in const [false, true]) {
      double x(double v) => flip ? 150 - v : v;
      canvas.drawPath(
        Path()
          ..moveTo(x(37), 77)
          ..lineTo(x(44), 97)
          ..lineTo(x(44), 117)
          ..lineTo(x(38), 126)
          ..close(),
        pane,
      );
    }

    // The open bed, sunk into the body, with a ribbed floor.
    canvas.drawRRect(
      rr(40, 141, 70, 74, 6),
      Paint()..color = outline.withValues(alpha: outline.a * 0.45),
    );
    canvas.drawRRect(rr(40, 141, 70, 74, 6), line);
    final rib = Paint()
      ..color = outline
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (final x in const [54.0, 68.0, 82.0, 96.0]) {
      canvas.drawLine(Offset(x, 150), Offset(x, 206), rib);
    }

    paintCorners(canvas, s);
    paintBattery(canvas, rr(55, 20, 40, 26, 6));
  }
}

/// A row in a list card: title and grey subtitle on the left, a value on
/// the right with an optional status dot. Hairline above unless first.
class BentoListRow extends StatelessWidget {
  const BentoListRow({
    super.key,
    required this.title,
    this.subtitle = '',
    this.value = '',
    this.divider = false,
    this.onTap,
    this.dot,
    this.danger = false,
    this.muted = false,
    this.note,
    this.valueCaption,
  });
  final String title;
  final String subtitle;
  final String value;
  final bool divider;
  final VoidCallback? onTap;
  final Color? dot;
  final bool danger;
  final bool muted;

  /// Optional free-text line under the subtitle, cut to one line.
  final String? note;

  /// Small grey line under [value], e.g. a discount.
  final String? valueCaption;

  @override
  Widget build(BuildContext context) {
    final tap = onTap;
    if (tap == null) return _row(context, null);
    return LaunchSource(
      fill: solidGlass(context),
      builder: (context, origin) => _row(context, () {
        CardLaunch.mark(origin);
        tap();
      }),
    );
  }

  Widget _row(BuildContext context, VoidCallback? onTap) {
    final text = Theme.of(context).textTheme;
    final colors = MilewardColors.of(context);
    return InkWell(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: divider
              ? Border(top: BorderSide(color: colors.separator, width: 0.5))
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: SideBySide(
            left: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: text.bodyLarge?.copyWith(
                    color: muted ? colors.secondaryLabel : null,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(subtitle, style: text.bodySmall),
                ],
                if (note != null && note!.isNotEmpty)
                  Text(
                    note!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall,
                  ),
              ],
            ),
            right: value.isEmpty && dot == null && valueCaption == null
                ? null
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (dot != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 7, right: 6),
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: dot,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      Column(
                        crossAxisAlignment: largeText(context)
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.end,
                        children: [
                          Text(
                            value,
                            style: text.bodyMedium?.copyWith(
                              color: danger
                                  ? colors.danger
                                  : (muted ? colors.secondaryLabel : null),
                              fontWeight: danger
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                          if (valueCaption != null)
                            Text(valueCaption!, style: text.bodySmall),
                        ],
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
