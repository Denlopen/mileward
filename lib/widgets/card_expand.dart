import 'dart:math' as math;
import 'dart:ui' as ui show Image;

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/physics.dart' show SpringDescription, SpringSimulation;
import 'package:flutter/rendering.dart'
    show
        OpacityLayer,
        PaintingContext,
        PipelineOwner,
        RenderProxyBox,
        RenderRepaintBoundary;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// The plumbing behind Mileward's transitions: whatever the user taps (a
/// card, a row, a button) marks itself just before it navigates, so the
/// page it opens can grow out of it and close back into it. Pages use
/// `springCardPage` (spring_card.dart); a page opened without a mark keeps
/// the platform transition.
abstract final class CardLaunch {
  static LaunchedCard? _pending;

  /// Remember [origin] as what the next page grows out of. [onReturn] runs
  /// when that page closes back into it; [scale] is its live press scale.
  static void mark(
    LaunchOrigin origin, {
    VoidCallback? onReturn,
    ValueListenable<double>? scale,
  }) {
    _pending?.dispose();
    _pending = null;
    final rect = origin.measure();
    if (rect == null) return;
    _pending = LaunchedCard._(origin, rect, onReturn, scale);
  }

  /// What was marked last. A row that opens a sheet keeps it for [returnTo].
  static LaunchOrigin? get origin => _pending?._origin;

  /// Where the page should close to if the thing tapped is gone by then,
  /// e.g. a row in a sheet that has since been dismissed.
  static void returnTo(LaunchOrigin origin) => _pending?._fallback = origin;

  /// What was tapped just now, if anything; each mark is used once.
  static LaunchedCard? take() {
    final p = _pending;
    _pending = null;
    // A tap that didn't open a page must not leak into a later, unrelated
    // navigation.
    if (p != null &&
        clock.now().difference(p._at) > const Duration(milliseconds: 600)) {
      p.dispose();
      return null;
    }
    return p;
  }
}

/// Something on screen a page can grow out of: where it is, its corner
/// radius, and a picture of it.
class LaunchOrigin {
  const LaunchOrigin({
    required this.context,
    required this.face,
    this.radius = kCardRadius,
    this.fill,
    this.blank,
    this.bare = false,
  });

  /// Measured for the position, so it must not sit inside a press scale.
  final BuildContext context;

  /// Key of the RepaintBoundary that draws it.
  final GlobalKey face;
  final double radius;

  /// Painted behind the picture, for rows that have no background.
  final Color? fill;

  /// What it looks like with its words gone, when that isn't [fill]: a glass
  /// card is lighter than the ground it lets through.
  final Color? blank;

  /// Nothing is drawn behind it (an icon, a text button), so there is no
  /// face for a page to land on: the page turns to [fill] and melts away.
  final bool bare;

  Rect? measure() {
    if (!context.mounted) return null;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  ui.Image? capture() {
    final box = face.currentContext?.findRenderObject();
    if (box is! RenderRepaintBoundary) return null;
    try {
      return box.toImageSync(
        pixelRatio: View.of(face.currentContext!).devicePixelRatio,
      );
    } catch (_) {
      // Not painted yet this frame.
      return null;
    }
  }
}

/// Marks what lies behind the floating tab bar, whose glass starts [top] from
/// the top of the screen. A page closing into a card that reaches under the
/// bar has to end up behind it too.
class UnderBar extends InheritedWidget {
  const UnderBar({
    super.key,
    required this.top,
    required this.stage,
    required super.child,
  });
  final double top;
  final BarStage stage;

  /// The bar [context] is behind, if it is behind one.
  static BarStage? stageOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<UnderBar>()?.stage;

  /// The glass over [rect], if [context] is behind the bar and reaches it.
  static double? over(BuildContext context, Rect rect) {
    final top = context.getInheritedWidgetOfExactType<UnderBar>()?.top;
    return top != null && rect.bottom > top ? top : null;
  }

  @override
  bool updateShouldNotify(UnderBar old) => old.top != top || old.stage != stage;
}

/// Lets the tab bar stay in front of a page that opens from a card behind it.
/// Pages are drawn over the whole tab screen, bar included, so while one is
/// moving it draws a double of the bar on top of itself, and the bar itself
/// is not drawn.
class BarStage extends ChangeNotifier {
  /// The double, kept up to date by the tab screen; null while it has no bar.
  Widget? copy;

  final _doubles = <RenderBarSpot>[];

  void _enter(RenderBarSpot spot) {
    _doubles.add(spot);
    notifyListeners();
  }

  void _leave(RenderBarSpot spot) {
    _doubles.remove(spot);
    notifyListeners();
  }
}

/// Holds the tab bar, or its double. Only one of them is ever drawn: the
/// newest double, or the bar when there is none.
///
/// Settled as they are painted, not built, so the two trade places within a
/// frame. The bar keeps its room and its taps either way.
class BarSpot extends SingleChildRenderObjectWidget {
  const BarSpot({
    super.key,
    required this.stage,
    this.isDouble = false,
    required super.child,
  });
  final BarStage stage;
  final bool isDouble;

  @override
  RenderBarSpot createRenderObject(BuildContext context) =>
      RenderBarSpot(stage, isDouble);
}

class RenderBarSpot extends RenderProxyBox {
  RenderBarSpot(this._stage, this.isDouble);
  final BarStage _stage;
  final bool isDouble;

  /// Whether this is the one on screen.
  bool get shown => _stage._doubles.lastOrNull == (isDouble ? this : null);

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _stage.addListener(markNeedsPaint);
    if (isDouble) _stage._enter(this);
  }

  @override
  void detach() {
    _stage.removeListener(markNeedsPaint);
    if (isDouble) _stage._leave(this);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (shown) super.paint(context, offset);
  }
}

/// Sits right around the [RepaintBoundary] that draws a card, and stops
/// showing it while a page that grew out of it is out: the page has taken the
/// card with it. The card keeps its room, and its picture can still be taken.
class CardSpot extends SingleChildRenderObjectWidget {
  const CardSpot({super.key, required super.child});

  @override
  RenderCardSpot createRenderObject(BuildContext context) => RenderCardSpot();
}

class RenderCardSpot extends RenderProxyBox {
  final _lifts = <RenderCardLift>{};

  /// Whether a page has the card.
  bool get empty => _lifts.isNotEmpty;

  void _lift(RenderCardLift by) {
    if (_lifts.add(by) && _lifts.length == 1 && attached) markNeedsPaint();
  }

  void _drop(RenderCardLift by) {
    if (_lifts.remove(by) && _lifts.isEmpty && attached) markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!empty) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    // See-through rather than left out: a card that isn't painted at all
    // misses its repaints, and its next picture would be an old one.
    layer = context.pushOpacity(
      offset,
      0,
      super.paint,
      oldLayer: layer as OpacityLayer?,
    );
  }
}

/// Keeps the card at [spot] lifted out of its place for as long as this is on
/// screen. Settled by coming and going, not by a build, so the card is back
/// in the very frame the page is taken away.
class CardLift extends SingleChildRenderObjectWidget {
  const CardLift({super.key, required this.spot, required super.child});
  final RenderCardSpot? spot;

  @override
  RenderCardLift createRenderObject(BuildContext context) =>
      RenderCardLift(spot);

  @override
  void updateRenderObject(BuildContext context, RenderCardLift renderObject) =>
      renderObject.spot = spot;
}

class RenderCardLift extends RenderProxyBox {
  RenderCardLift(this._spot);

  RenderCardSpot? _spot;
  set spot(RenderCardSpot? to) {
    if (to == _spot) return;
    if (attached) {
      _spot?._drop(this);
      to?._lift(this);
    }
    _spot = to;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _spot?._lift(this);
  }

  @override
  void detach() {
    _spot?._drop(this);
    super.detach();
  }
}

/// Marks a drawing that a card and the page it opens both show, at their own
/// size and place. The transition keeps the two on top of each other, so it
/// reads as one thing growing instead of two crossing. One per card and page.
class SharedPart extends StatelessWidget {
  const SharedPart({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => child;

  /// Where the first one under [root] sits, measured from [root]'s corner.
  static Rect? rectIn(BuildContext? root) {
    if (root == null || !root.mounted) return null;
    final ground = root.findRenderObject();
    RenderObject? found;
    void visit(Element e) {
      if (found != null) return;
      if (e.widget is SharedPart) {
        found = e.findRenderObject();
      } else {
        e.visitChildElements(visit);
      }
    }

    root.visitChildElements(visit);
    final box = found;
    if (ground == null || box is! RenderBox || !box.attached || !box.hasSize) {
      return null;
    }
    return MatrixUtils.transformRect(
      box.getTransformTo(ground),
      Offset.zero & box.size,
    );
  }
}

/// What a page was opened from. [refresh] looks at it again before the
/// page closes: a form may have changed the card it returns to.
class LaunchedCard {
  LaunchedCard._(this._origin, this.rect, this.onReturn, this.scale)
    : radius = _origin.radius,
      fill = _origin.fill,
      blank = _origin.blank ?? _origin.fill,
      bare = _origin.bare,
      barTop = UnderBar.over(_origin.context, rect),
      stage = UnderBar.stageOf(_origin.context),
      part = SharedPart.rectIn(_origin.face.currentContext),
      _spot = _spotOf(_origin),
      image = _origin.capture() {
    // The tap itself can leave the card waiting for a repaint; take the
    // picture right after that frame instead.
    if (image == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_disposed) image ??= _origin.capture();
      });
    }
  }

  final LaunchOrigin _origin;
  bool _disposed = false;
  LaunchOrigin? _fallback;
  final DateTime _at = clock.now();
  final VoidCallback? onReturn;

  /// The live press and landing scale, so a closing page can follow it.
  final ValueListenable<double>? scale;

  Rect rect;
  double radius;
  Color? fill;
  Color? blank;
  bool bare;

  /// Where the tab bar's glass starts, if the card reaches under it.
  double? barTop;

  /// The tab bar the card is behind, which the page then passes behind too.
  BarStage? stage;
  ui.Image? image;

  /// The card's [SharedPart], if it has one, from the card's own corner.
  Rect? part;

  /// True when there is nothing left to close into (a deleted row): the
  /// page then fades as it shrinks instead of landing.
  bool gone = false;

  /// The card's place, once the page can stand in for the card. A [bare]
  /// button stays: the page has no picture of it to show.
  RenderCardSpot? get spot => image == null || bare || gone ? null : _spot;

  // Looked up while the card is sure to be there: a row's sheet closes under
  // the page it opened.
  RenderCardSpot? _spot;
  static RenderCardSpot? _spotOf(LaunchOrigin origin) => origin
      .face
      .currentContext
      ?.findAncestorRenderObjectOfType<RenderCardSpot>();

  void refresh() {
    final (origin, now) = switch (_origin.measure()) {
      final r? => (_origin, r),
      null => (_fallback, _fallback?.measure()),
    };
    if (origin == null || now == null) {
      gone = true;
      return;
    }
    _spot = _spotOf(origin);
    rect = now;
    radius = origin.radius;
    fill = origin.fill;
    blank = origin.blank ?? origin.fill;
    bare = origin.bare;
    barTop = UnderBar.over(origin.context, now);
    stage ??= UnderBar.stageOf(origin.context);
    part = SharedPart.rectIn(origin.face.currentContext);
    final fresh = origin.capture();
    if (fresh == null) return;
    image?.dispose();
    image = fresh;
  }

  void dispose() {
    _disposed = true;
    image?.dispose();
    image = null;
  }
}

/// Makes a row or button something pages can grow out of. Call
/// `CardLaunch.mark(origin)` right before navigating.
class LaunchSource extends StatefulWidget {
  const LaunchSource({
    super.key,
    required this.builder,
    this.radius = 12,
    this.fill,
    this.bare = false,
  });

  final Widget Function(BuildContext context, LaunchOrigin origin) builder;
  final double radius;
  final Color? fill;

  /// See [LaunchOrigin.bare].
  final bool bare;

  @override
  State<LaunchSource> createState() => _LaunchSourceState();
}

class _LaunchSourceState extends State<LaunchSource> {
  final _face = GlobalKey();

  @override
  Widget build(BuildContext context) => CardSpot(
    child: RepaintBoundary(
      key: _face,
      child: widget.builder(
        context,
        LaunchOrigin(
          context: this.context,
          face: _face,
          radius: widget.radius,
          fill: widget.fill,
          bare: widget.bare,
        ),
      ),
    ),
  );
}

// The settle a released tab swipe springs into: quick start, soft landing,
// barely a bounce — the same spring family the rest of the app uses.
final _swipeSpring = SpringDescription.withDampingRatio(
  mass: 1,
  stiffness: math.pow(2 * math.pi / 0.32, 2).toDouble(),
  ratio: 0.9,
);

/// A move between two tabs, [t] of the way across. [to] is null while there
/// is no tab on that side.
typedef TabGlide = ({int from, int? to, double t});

/// Holds the four tab navigators (go_router's branch container). A sideways
/// swipe drags the two tabs either side of the finger and springs into the
/// neighbour; a tap on the tab bar glides across on the same spring.
class CardTabSwitcher extends StatefulWidget {
  const CardTabSwitcher({
    super.key,
    required this.currentIndex,
    required this.children,
    this.onSwipeCommit,
    this.glide,
  });

  final int currentIndex;
  final List<Widget> children;

  /// Called with the neighbour's index when a swipe is released far enough
  /// (or flicked fast enough) to commit; the shell switches tabs with it.
  final void Function(int index)? onSwipeCommit;

  /// Told of every move as it happens, null at rest, so the tab bar can keep
  /// step with the pages.
  final ValueNotifier<TabGlide?>? glide;

  @override
  State<CardTabSwitcher> createState() => _CardTabSwitcherState();
}

class _CardTabSwitcherState extends State<CardTabSwitcher>
    with SingleTickerProviderStateMixin {
  // Holds the live sideways offset: the finger drags it, a spring
  // releases it.
  late final _swipe = AnimationController.unbounded(vsync: this)
    ..addListener(_tellGlide);
  int? _swipeFrom;
  int? _swipeOther;
  // The tab a swipe has just committed to, until the shell rebuilds with it.
  // On a slow frame the next touch lands first, and must count from here.
  int? _committed;
  double _dragStartX = 0;
  // Where the page already was when the finger caught it.
  double _dragBase = 0;
  double _width = 0;
  int _swipeGen = 0;

  // How far a swipe must travel, or how fast it must flick, to commit.
  static const double _kSwipeCommit = 0.28;
  static const double _kSwipeFling = 480.0;
  // Liquid-glass depth: how much a tab shrinks and dims at the far edge of a
  // swipe, so the pages read as cards receding and approaching, not sliding.
  static const double _kSwipeDepth = 0.05;
  static const double _kSwipeFade = 0.15;

  @override
  void initState() {
    super.initState();
    _tellGlide();
  }

  void _tellGlide() {
    final from = _swipeFrom;
    widget.glide?.value = from == null
        ? null
        : (
            from: from,
            to: _swipeOther,
            t: _swipeOther == null || _width <= 0
                ? 0
                : (-_swipe.value * _dir / _width).clamp(0.0, 1.0),
          );
  }

  @override
  void didUpdateWidget(CardTabSwitcher old) {
    super.didUpdateWidget(old);
    final from = old.currentIndex;
    final to = widget.currentIndex;
    if (from == to) return;
    final committed = _committed;
    _committed = null;
    // A swipe that committed is already springing there, or a finger has
    // caught it since.
    if (committed == to) return;
    if (MediaQuery.disableAnimationsOf(context) || _width <= 0) {
      _swipeGen++;
      _swipe.stop();
      _swipeFrom = _swipeOther = null;
      _tellGlide();
      return;
    }
    // Turned back halfway: carry on from where the tabs are now.
    final start = _swipeFrom == to && _swipeOther == from
        ? _swipe.value + _dir * _width
        : 0.0;
    _swipeGen++;
    _swipeFrom = from;
    _swipeOther = to;
    _swipe.value = start;
    _settle(target: -_dir * _width, velocity: 0);
  }

  /// Which side the other tab comes in from: 1 right, -1 left.
  int get _dir => (_swipeOther! - _swipeFrom!).sign;

  // ---- sideways tab swipe ----

  void _onDragStart(DragStartDetails d) {
    _swipeGen++;
    _swipe.stop();
    // Caught while still settling: pick the page up where it is, measured
    // from the tab that is current now.
    final from = _committed ?? widget.currentIndex;
    var base = 0.0;
    if (_swipeFrom != null && _swipeOther != null) {
      base = _swipe.value;
      if (_swipeOther == from) {
        base += _dir * _width;
        _swipeOther = _swipeFrom;
      }
    }
    _swipeFrom = from;
    _swipe.value = _dragBase = base;
    _dragStartX = d.localPosition.dx;
  }

  void _onDragUpdate(DragUpdateDetails d) {
    final from = _swipeFrom;
    if (from == null) return;
    final offset = _dragBase + d.localPosition.dx - _dragStartX;
    // Dragging left reveals the next tab, dragging right the previous; it
    // swaps if the finger crosses back over the start.
    final side = -offset.sign.toInt();
    if (side != 0 && (_swipeOther == null || _dir != side)) {
      final other = from + side;
      _swipeOther = other < 0 || other >= widget.children.length ? null : other;
    }
    // Exactly under the finger; the spring only takes over on release.
    _swipe.value = _swipeOther == null ? 0 : offset;
  }

  void _onDragEnd(DragEndDetails d) {
    final other = _swipeOther;
    if (_swipeFrom == null || other == null || _width <= 0) {
      _settle(target: 0, velocity: 0);
      return;
    }
    final dir = _dir;
    final velocity = d.velocity.pixelsPerSecond.dx;
    final progress = -_swipe.value * dir / _width;
    final fling = -velocity * dir;
    // A page caught mid-settle can already be far over, so the finger must
    // have moved that way too.
    final toward = -(_swipe.value - _dragBase) * dir > 0;
    // Far enough or flicked, unless it was flicked back the other way.
    if (fling > _kSwipeFling ||
        (toward && progress > _kSwipeCommit && fling > -_kSwipeFling)) {
      _committed = other == widget.currentIndex ? null : other;
      widget.onSwipeCommit?.call(other);
      HapticFeedback.selectionClick();
      _settle(target: -dir * _width, velocity: velocity);
    } else {
      _settle(target: 0, velocity: velocity);
    }
  }

  void _settle({required double target, required double velocity}) {
    final gen = _swipeGen;
    _swipe
        .animateWith(
          SpringSimulation(_swipeSpring, _swipe.value, target, velocity),
        )
        .whenComplete(() {
          if (!mounted || _swipeGen != gen) return;
          setState(() {
            _swipeFrom = null;
            _swipeOther = null;
          });
          _tellGlide();
        });
  }

  @override
  void dispose() {
    _swipe.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        _width = box.maxWidth;
        return GestureDetector(
          // Catches a swipe that starts on a tab on its way out.
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: _onDragStart,
          onHorizontalDragUpdate: _onDragUpdate,
          onHorizontalDragEnd: _onDragEnd,
          // No onHorizontalDragCancel: it fires for every plain tap and
          // vertical scroll, and must not disturb a swipe still settling.
          child: AnimatedBuilder(
            animation: _swipe,
            builder: (context, _) => Stack(
              children: [
                for (var i = 0; i < widget.children.length; i++) _tab(i),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _tab(int i) {
    final swiping = _swipeFrom != null;
    final current = i == widget.currentIndex;
    final visible = swiping ? (i == _swipeFrom || i == _swipeOther) : current;
    // Live horizontal offset while the tabs are moving.
    var dx = 0.0;
    // Liquid-glass depth: the farther a tab sits from the middle of the
    // screen, the smaller and fainter it draws, so the leaving page recedes
    // and the entering one grows toward the finger.
    var scale = 1.0;
    var fade = 1.0;
    if (swiping && visible) {
      dx = i == _swipeFrom ? _swipe.value : _swipe.value + _dir * _width;
      if (_swipeOther != null && _width > 0) {
        final dist = (dx.abs() / _width).clamp(0.0, 1.0);
        scale = 1 - _kSwipeDepth * dist;
        fade = 1 - _kSwipeFade * dist;
      }
    }
    return Positioned.fill(
      key: ValueKey(i),
      child: Offstage(
        offstage: !visible,
        child: TickerMode(
          enabled: visible,
          child: Opacity(
            opacity: fade,
            child: Transform.translate(
              offset: Offset(dx, 0),
              child: Transform.scale(
                scale: scale,
                // A quick tap after a swipe is meant for the tab arriving,
                // not for a card on the one sliding away.
                child: IgnorePointer(
                  ignoring: !current,
                  child: RepaintBoundary(child: widget.children[i]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
