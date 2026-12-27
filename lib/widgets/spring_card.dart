import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'card_expand.dart';
import 'quiet_tab_bar.dart';

/// App Store style card opening: the tapped card becomes the top of the
/// page. The page is never faded; it is revealed through the card's rounded
/// rectangle as that grows on a spring, with the page's header pinned under
/// the card so the card's text never moves until the page takes over. When
/// both show the same drawing ([SharedPart]) the page starts at the size
/// that matches it to the card's. Back (or pulling down at the top) springs
/// it back.

/// A spring as a curve, so a normal route controller can drive it. Values
/// overshoot 1 slightly before settling, like UIKit's spring animations.
class SpringCurve extends Curve {
  const SpringCurve({
    required this.response,
    required this.dampingRatio,
    required this.seconds,
  });

  /// Seconds per oscillation (UIKit's "response").
  final double response;
  final double dampingRatio;

  /// How long the animation runs. Long enough that the spring's last
  /// wobble is under a pixel; the visible motion ends well before.
  final double seconds;

  SpringSimulation get _sim => SpringSimulation(
    SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: math.pow(2 * math.pi / response, 2).toDouble(),
      ratio: dampingRatio,
    ),
    0,
    1,
    0,
  );

  @override
  double transformInternal(double t) {
    final sim = _sim;
    // Divide by the end value so the last frame lands exactly on 1 instead
    // of jumping the remaining fraction.
    return sim.x(t * seconds) / sim.x(seconds);
  }
}

/// Opening: quick, with a small bounce as it lands.
const kOpenSpring = SpringCurve(
  response: 0.40,
  dampingRatio: 0.78,
  seconds: 0.62,
);

/// Closing: a little firmer, settling into the card.
// Kept short after the motion ends so the card's landing wobble follows
// straight on (the last ~2 px are folded in by the curve's normalising).
const kCloseSpring = SpringCurve(
  response: 0.32,
  dampingRatio: 0.9,
  seconds: 0.36,
);

/// Where the page's header card sits when the page is at rest; the tapped
/// card is lined up with it.
typedef HeaderOffset = Offset Function(MediaQueryData media);

/// How much of the finger's sideways travel the page follows during a
/// predictive back swipe. Under 1 so it feels attached but not loose; the
/// page is still shrinking back into its card the whole time.
const _kBackFollowX = 0.15;

/// Cap on that sideways follow, so one long swipe doesn't fling the page.
const _kBackFollowMax = 50.0;

/// How closely the page chases the finger during a back swipe, per second.
/// Android reports a slow swipe only every few frames, one whole pixel at a
/// time, so a page set straight to each report moves in visible steps. This
/// leaves it about 60 ms behind, and moving on every frame.
const _kBackChase = 32.0;

/// How far into a back swipe the page's corners are fully round, as a share
/// of the swipe. Early, as they are when the page is pulled down: tied to the
/// shrinking alone they stay nearly square until it is close to its card.
const _kBackRound = 0.1;

/// How much a back swipe shrinks the page around its centre, on top of it
/// closing into its card, and the share of the swipe that takes. The card is
/// nearly as wide as the screen, so without this there is no gap beside the
/// page to drift into.
const _kBackShrink = 0.1;
const _kBackShrinkBy = 0.4;

/// The gap (px) the page keeps from the screen's sides as it drifts.
const _kBackEdge = 8.0;

/// How open the page is when the card's picture has fully faded into it.
const _kFaceGone = 0.5;

/// How open the page is when the card's words have gone and the page's start
/// to show. Two sets of figures crossing read as black smudges, so only a
/// [SharedPart], which lies exactly on its double, fades straight across.
const _kWordsGone = 0.2;

/// How open the page is when it starts to melt into a button that has no
/// face of its own.
const _kMelt = 0.35;

/// The share of the closing time that melt is spread over. The spring covers
/// most of the distance early, so a fade tied to distance alone is over in a
/// few frames, before the page has reached the button.
const _kMeltTime = 0.6;

/// How open the page is when it starts to give way to what lies behind it: the
/// cards around its own, and the ground under it. By now it reaches no further
/// than their padding. Any sooner and their words show through it. The spring
/// is slow here, so this short stretch still takes a good few frames.
const _kSpill = 0.045;

/// How solid a page is as it melts into a bare button: [t] is how open it
/// is, [time] what is left of the route's clock (null under a back swipe,
/// where the finger sets the pace).
double _melt(double t, double? time) => math.max(
  (t / _kMelt).clamp(0.0, 1.0),
  time == null
      ? 0.0
      : Curves.easeInOut.transform((time / _kMeltTime).clamp(0.0, 1.0)),
);

/// Where the header of a page under a standard [AppBar] sits: the top of
/// the content, at the page margin — the first thing under the bar. The
/// tapped card is lined up with it as the page opens.
Offset appBarHeaderOffset(MediaQueryData media) =>
    // 56 is the standard toolbar height; the bar sits on the status bar.
    Offset(20, media.padding.top + 56.0);

final _decided = <String, LaunchedCard?>{};

/// A pushed page that opens from its card (App Store style) when it was
/// opened by tapping one, otherwise the usual platform transition.
Page<void> springCardPage(
  GoRouterState state,
  Widget child, {
  required HeaderOffset headerOffset,
}) {
  // Decide once per page: go_router rebuilds pages of open routes, and a
  // page that changes type is replaced (losing its state).
  final key = state.pageKey.value;
  final launch = _decided.containsKey(key)
      ? _decided[key]
      : (_decided[key] = CardLaunch.take());
  if (_decided.length > 64) _decided.remove(_decided.keys.first);
  if (launch == null) return MaterialPage(key: state.pageKey, child: child);
  return SpringCardPage(
    key: state.pageKey,
    card: launch,
    headerOffset: headerOffset,
    child: child,
  );
}

class SpringCardPage extends Page<void> {
  const SpringCardPage({
    required LocalKey super.key,
    required this.card,
    required this.headerOffset,
    required this.child,
  });

  /// What the page grows out of and closes back into.
  final LaunchedCard card;
  final HeaderOffset headerOffset;
  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) => SpringCardRoute._(this);
}

/// Not a PageRoute on purpose: the page underneath then keeps still instead
/// of playing Android's zoom-out at the same time.
class SpringCardRoute extends ModalRoute<void> {
  SpringCardRoute._(SpringCardPage page) : super(settings: page);

  SpringCardPage get _page => settings as SpringCardPage;

  /// What this page opened from and closes back into.
  LaunchedCard get card => _page.card;

  /// How far (px) the page is pulled down to close it; 0 at rest.
  final pull = ValueNotifier<double>(0);

  /// How far (px) the page has followed the finger sideways while pulled.
  final pullX = ValueNotifier<double>(0);

  /// Linear open-fraction driven by the predictive back gesture: 1 fully
  /// open, 0 shrunk back into the card. Null when no back gesture is
  /// steering the page, so the route's own spring transition drives it.
  final backT = ValueNotifier<double?>(null);

  /// How far (px) the page has followed the finger sideways during a
  /// predictive back swipe; 0 when no gesture is steering it.
  final backFollowX = ValueNotifier<double>(0);

  // Home stays drawn underneath so it shows around the page while it is
  // pulled down; the route's barrier still hides it from screen readers.
  @override
  bool get opaque => false;
  @override
  bool get maintainState => true;

  bool _landed = false;
  bool _refreshed = false;

  final _pageKey = GlobalKey();

  /// The page's [SharedPart], if it has one, from the page's corner.
  Rect? _part;

  /// Taken as the page starts to move either way, when it is laid out and
  /// matching it to the card can't make it jump.
  void _measurePart() =>
      _part = SharedPart.rectIn(_pageKey.currentContext) ?? _part;

  @override
  void install() {
    super.install();
    final c = controller!;
    c.addListener(() {
      if (_part == null && c.status == AnimationStatus.forward) _measurePart();
      // Just before the card's picture fades back in, take a new one: what
      // was saved on this page has reached the card by now.
      if (!_refreshed &&
          c.status == AnimationStatus.reverse &&
          kCloseSpring.flipped.transform(c.value) < _kFaceGone) {
        _refreshed = true;
        _page.card.refresh();
      }
      if (c.status == AnimationStatus.reverse &&
          kCloseSpring.flipped.transform(c.value) <= 0.03) {
        _land();
      }
    });
    c.addStatusListener((status) {
      if (status == AnimationStatus.forward) _landed = _refreshed = false;
      if (status == AnimationStatus.reverse) {
        _page.card.refresh();
        _measurePart();
      }
      if (status == AnimationStatus.dismissed) _land();
    });
  }

  /// Starts the card's landing wobble exactly once per landing, whether the
  /// page came home through the route's own transition or a committed
  /// predictive back gesture.
  void _land() {
    if (_landed) return;
    _landed = true;
    _page.card.onReturn?.call();
  }

  /// Used by the predictive back commit: the page is already shrunk into its
  /// card via [backT], so drop the transition controller to dismissed and the
  /// pop removes the page at once instead of replaying the close animation.
  void dismissTransition() {
    controller?.value = 0.0;
  }

  @override
  Color? get barrierColor => null;
  @override
  String? get barrierLabel => null;
  @override
  bool get barrierDismissible => false;
  @override
  Duration get transitionDuration =>
      Duration(milliseconds: (kOpenSpring.seconds * 1000).round());
  @override
  Duration get reverseTransitionDuration =>
      Duration(milliseconds: (kCloseSpring.seconds * 1000).round());

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => _page.child;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return FadeTransition(opacity: animation, child: child);
    }
    return _SpringCardBack(
      route: this,
      child: _CardMorph(
        animation: CurvedAnimation(
          parent: animation,
          curve: kOpenSpring,
          reverseCurve: kCloseSpring.flipped,
        ),
        raw: animation,
        card: _page.card,
        headerOffset: _page.headerOffset(MediaQuery.of(context)),
        part: () => _part,
        pageKey: _pageKey,
        pull: pull,
        pullX: pullX,
        backT: backT,
        backFollowX: backFollowX,
        child: child,
      ),
    );
  }

  @override
  void dispose() {
    _page.card.dispose();
    pull.dispose();
    pullX.dispose();
    backT.dispose();
    backFollowX.dispose();
    super.dispose();
  }
}

/// How small the page gets at a full pull, like the App Store.
const _kPullShrink = 0.16;

/// Pull distance (px) that closes the page on release.
const _kPullToClose = 110.0;

/// How much of the finger's sideways travel the page follows. Under 1 so it
/// feels attached but not loose; the downward pull shrinks it instead.
const _kPullFollowX = 0.4;

class _CardMorph extends StatelessWidget {
  const _CardMorph({
    required this.animation,
    required this.raw,
    required this.card,
    required this.headerOffset,
    required this.part,
    required this.pageKey,
    required this.pull,
    required this.pullX,
    required this.backT,
    required this.backFollowX,
    required this.child,
  });

  final Animation<double> animation;
  final Animation<double> raw;
  final LaunchedCard card;
  final Offset headerOffset;
  final Rect? Function() part;
  final GlobalKey pageKey;
  final ValueNotifier<double> pull;
  final ValueNotifier<double> pullX;
  final ValueListenable<double?> backT;
  final ValueListenable<double> backFollowX;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final full = Offset.zero & box.biggest;
        return AnimatedBuilder(
          animation: Listenable.merge([
            animation,
            pull,
            pullX,
            backT,
            backFollowX,
            ?card.scale,
          ]),
          child: RepaintBoundary(key: pageKey, child: child),
          builder: (context, page) {
            // A predictive back gesture drives [backT] linearly; otherwise the
            // route's spring transition drives [animation]. The widget tree
            // keeps its shape at rest (identity transform, no clip) so the
            // page isn't moved in the tree on the last frame, which would
            // cost a relayout right as it lands.
            final gesture = backT.value;
            final atRest =
                gesture == null &&
                raw.status == AnimationStatus.completed &&
                pull.value == 0 &&
                pullX.value == 0;
            final t = gesture ?? (atRest ? 1.0 : animation.value);
            final p = (pull.value / 300).clamp(0.0, 1.0);

            // Where the whole page sits at the end: full screen, shrunk
            // around its centre while being pulled, and moved along with the
            // finger, so it follows the angle of the swipe. A closing page
            // flies back to its card from wherever it was let go.
            final swiped = gesture == null
                ? 0.0
                : Curves.easeOut.transform(
                    ((1 - gesture) / _kBackShrinkBy).clamp(0.0, 1.0),
                  );
            final s = (1 - _kPullShrink * p) * (1 - _kBackShrink * swiped);
            final target = Rect.fromCenter(
              center: full.center.translate(pullX.value, 40 * p),
              width: full.width * s,
              height: full.height * s,
            );
            // The card as it looks now: its press or landing scale applied
            // about its centre, so a closing page lands on it exactly.
            final k = card.scale?.value ?? 1.0;
            final from = card.rect;
            final start = Rect.fromCenter(
              center: from.center,
              width: from.width * k,
              height: from.height * k,
            );
            // The visible window grows from the card to the page.
            final window = Rect.lerp(start, target, t)!;
            // It drifts with a back swipe only as far as the gap beside it.
            final fx = backFollowX.value
                .clamp(
                  -math.max(0.0, window.left - _kBackEdge),
                  math.max(0.0, full.right - window.right - _kBackEdge),
                )
                .toDouble();
            // Either way of dragging it closed rounds its corners early on.
            final round = math.max(
              p * 3,
              gesture == null ? 0.0 : (1 - gesture) / _kBackRound,
            );
            final radius = math.max(
              0.0,
              lerpDouble(
                card.radius * k,
                kCardRadius * round.clamp(0.0, 1.0),
                t,
              )!,
            );
            // Where the card's corner falls on the page, and how much bigger
            // the page draws what they share: under the header at the same
            // size, or wherever puts the two drawings on top of each other.
            final (head, zoom) = switch ((card.part, part())) {
              (final small?, final big?) when small.width > 0 => (
                big.topLeft - small.topLeft * (big.width / small.width),
                big.width / small.width,
              ),
              _ => (headerOffset, 1.0),
            };
            // The page moves from there (at the card's scale) to its place.
            final startShift = start.topLeft - head * (k / zoom);
            final shift = Offset.lerp(startShift, target.topLeft, t)!;
            final scale = lerpDouble(k / zoom, s, t)!;
            // The spring carries it a little past its place. The far edges
            // stay put meanwhile, or the dimmed Home shows as a dark strip.
            var placed = shift & full.size * scale;
            if (t > 1) placed = placed.expandToInclude(target);

            // A picture of the card rides on the page's header and fades
            // into it, so nothing is swapped on the first or last frame.
            double left(double from, double to) => card.gone
                ? 0.0
                : 1 -
                      Curves.easeInOut.transform(
                        ((t - from) / (to - from)).clamp(0.0, 1.0),
                      );
            final crosses = card.bare || (card.part != null && part() != null);
            final face = left(0, crosses ? _kFaceGone : _kWordsGone);
            // What hides the page's own words until the card's are gone.
            final cover = left(crosses ? 0 : _kWordsGone, _kFaceGone);
            // How much of the page, and of the flat colour under the card's
            // picture, is left. All gone as it lands, so the card is already
            // drawn the way it is about to be, in its emptied place.
            final ground = atRest || card.spot == null
                ? 1.0
                : (t / _kSpill).clamp(0.0, 1.0);
            final faceAt = shift + head * scale;
            final faceScale = zoom * scale;

            return Stack(
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: ColoredBox(
                      color: Colors.black.withValues(
                        alpha: 0.28 * t.clamp(0.0, 1.0),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: CardLift(
                    spot: card.spot,
                    child: LandingMelt(
                      card: start,
                      radius: card.radius * k,
                      // Tied to distance alone: what spills over is gone once
                      // the page is as small as the card.
                      spill: atRest || card.bare || card.gone
                          ? 1
                          : (t / _kSpill).clamp(0.0, 1.0),
                      top: card.barTop,
                      solid: atRest || card.barTop == null
                          ? 1
                          : _melt(t, gesture == null ? raw.value : null),
                      child: Transform.translate(
                        offset: Offset(fx, 0),
                        child: ClipRSuperellipse(
                          clipper: _Window(window, radius),
                          clipBehavior: atRest ? Clip.none : Clip.antiAlias,
                          child: Opacity(
                            opacity: switch (card) {
                              // Nothing left to land in: fade on the way down.
                              LaunchedCard(gone: true) => (t * 1.5).clamp(
                                0.0,
                                1.0,
                              ),
                              // No face to land on: leave the real button behind.
                              LaunchedCard(bare: true) => _melt(
                                t,
                                gesture == null ? raw.value : null,
                              ),
                              // The card's picture can arrive a frame late; until
                              // then leave the real card showing underneath.
                              LaunchedCard(image: null) when raw.value == 0 =>
                                0,
                              _ => 1,
                            },
                            child: Stack(
                              children: [
                                // The card as it is, on the real ground: glass
                                // takes its colour from what lies behind it, and
                                // no one colour matches that everywhere.
                                if (ground < 1)
                                  Positioned(
                                    left: faceAt.dx,
                                    top: faceAt.dy,
                                    width: from.width * faceScale,
                                    height: from.height * faceScale,
                                    child: IgnorePointer(
                                      child: RawImage(
                                        image: card.image,
                                        fit: BoxFit.fill,
                                      ),
                                    ),
                                  ),
                                Positioned.fill(
                                  key: const ValueKey('page'),
                                  child: Opacity(
                                    opacity: ground,
                                    child: Stack(
                                      children: [
                                        Positioned.fill(
                                          child: Transform(
                                            transform: atRest
                                                ? Matrix4.identity()
                                                : (Matrix4.identity()
                                                    ..translateByDouble(
                                                      placed.left,
                                                      placed.top,
                                                      0,
                                                      1,
                                                    )
                                                    ..scaleByDouble(
                                                      placed.width / full.width,
                                                      placed.height /
                                                          full.height,
                                                      1,
                                                      1,
                                                    )),
                                            child: page,
                                          ),
                                        ),
                                        // The picture is only as big as the card. Around
                                        // it the page gives way to the card's colour, or
                                        // a strip of page shows until the very end.
                                        if (cover > 0 &&
                                            (card.image != null || card.bare))
                                          if (card.blank case final blank?)
                                            Positioned.fromRect(
                                              rect: window,
                                              child: IgnorePointer(
                                                child: ColoredBox(
                                                  key: const ValueKey('cover'),
                                                  color: blank.withValues(
                                                    alpha: blank.a * cover,
                                                  ),
                                                ),
                                              ),
                                            ),
                                        if (face > 0 &&
                                            card.image != null &&
                                            !card.bare)
                                          Positioned(
                                            left: faceAt.dx,
                                            top: faceAt.dy,
                                            width: from.width * faceScale,
                                            height: from.height * faceScale,
                                            child: IgnorePointer(
                                              child: Opacity(
                                                opacity: face,
                                                child: DecoratedBox(
                                                  decoration: ShapeDecoration(
                                                    color: card.fill,
                                                    shape: RoundedSuperellipseBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            card.radius *
                                                                faceScale,
                                                          ),
                                                    ),
                                                  ),
                                                  child: RawImage(
                                                    image: card.image,
                                                    fit: BoxFit.fill,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // The page passes behind the tab bar, which slides away below
                // as it opens and comes back up as it closes.
                if (card.stage case BarStage(:final copy?) && final stage
                    when !atRest)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: IgnorePointer(
                      child: ExcludeSemantics(
                        child: BarSpot(
                          stage: stage,
                          isDouble: true,
                          child: FractionalTranslation(
                            translation: Offset(0, t.clamp(0.0, 1.0)),
                            child: copy,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

/// Thins out a page as it lands, wherever it covers something other than its
/// own card: the cards around it, and the foot of the screen when the card
/// reaches behind the tab bar, where the tabs fade out and the page doesn't.
/// It would otherwise hide them until it is removed.
///
/// Takes no layer while nothing is thinned, so an open page costs nothing
/// extra.
class LandingMelt extends SingleChildRenderObjectWidget {
  const LandingMelt({
    super.key,
    required this.card,
    required this.radius,
    required this.spill,
    required this.top,
    required this.solid,
    required super.child,
  });

  /// The card the page lands on, and its corner radius.
  final Rect card;
  final double radius;

  /// How much of the page is left outside [card], 0 to 1.
  final double spill;

  /// Where the bar's glass starts, from the top of the screen.
  final double? top;

  /// How much of the page is left at the foot of that glass, 0 to 1. At 0 it
  /// fades out behind the bar just as the tabs do.
  final double solid;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLandingMelt(card, radius, spill, top ?? 0, solid);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderLandingMelt).update(
        card,
        radius,
        spill,
        top ?? 0,
        solid,
      );
}

class _RenderLandingMelt extends RenderProxyBox {
  _RenderLandingMelt(
    this._card,
    this._radius,
    this._spill,
    this._top,
    this._solid,
  );
  Rect _card;
  double _radius;
  double _spill;
  double _top;
  double _solid;

  bool get _thins => _solid < 1 || _spill < 1;

  void update(
    Rect card,
    double radius,
    double spill,
    double top,
    double solid,
  ) {
    if (card == _card &&
        radius == _radius &&
        spill == _spill &&
        top == _top &&
        solid == _solid) {
      return;
    }
    final layered = alwaysNeedsCompositing;
    final thinned = _thins;
    _card = card;
    _radius = radius;
    _spill = spill;
    _top = top;
    _solid = solid;
    if (layered != alwaysNeedsCompositing) markNeedsCompositingBitsUpdate();
    if (thinned || _thins) markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => child != null && _thins;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_thins) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    final mask = (layer as ShaderMaskLayer?) ?? ShaderMaskLayer();
    mask
      ..shader =
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              Colors.white.withValues(alpha: _solid),
            ],
          ).createShader(
            Rect.fromLTRB(0, _top, size.width, _top + QuietTabBar.height),
          )
      ..maskRect = offset & size
      ..blendMode = BlendMode.dstIn;
    layer = mask;
    context.pushLayer(mask, _paintThinned, offset);
  }

  /// The page, with everything around the card rubbed out by [_spill].
  void _paintThinned(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    if (_spill >= 1) return;
    context.canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(offset & size)
        ..addRSuperellipse(
          RSuperellipse.fromRectAndRadius(
            _card.shift(offset),
            Radius.circular(_radius),
          ),
        ),
      Paint()
        ..blendMode = BlendMode.dstOut
        ..color = Colors.black.withValues(alpha: 1 - _spill),
    );
  }
}

class _Window extends CustomClipper<RSuperellipse> {
  const _Window(this.rect, this.radius);
  final Rect rect;
  final double radius;

  @override
  RSuperellipse getClip(Size size) =>
      RSuperellipse.fromRectAndRadius(rect, Radius.circular(radius));

  @override
  bool shouldReclip(_Window old) => old.rect != rect || old.radius != radius;
}

/// Claims the Android predictive back gesture for a [SpringCardRoute] so the
/// page follows the swipe instead of ignoring it. [SpringCardRoute] is a plain
/// [ModalRoute], so unlike a PageRoute it gets none of the framework's
/// predictive back; this observes the gesture, has [SpringCardRoute.backT]
/// chase the finger while it moves, then settles the page into (commit) or
/// back out of (cancel) the card.
class _SpringCardBack extends StatefulWidget {
  const _SpringCardBack({required this.route, required this.child});

  final SpringCardRoute route;
  final Widget child;

  @override
  State<_SpringCardBack> createState() => _SpringCardBackState();
}

class _SpringCardBackState extends State<_SpringCardBack>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _settle;
  late final Ticker _chase;
  Duration _chasedAt = Duration.zero;
  // Where the finger wants the page, and how it is moving there.
  final _open = _Chaser(1);
  final _drift = _Chaser(0);
  NavigatorState? _navigator;
  bool _claimed = false;
  bool _disposed = false;
  double? _startTouchX;

  @override
  void initState() {
    super.initState();
    _settle = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _chase = createTicker(_follow);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _navigator = Navigator.of(context);
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _settle.dispose();
    _chase.dispose();
    super.dispose();
  }

  /// Moves the page one frame closer to the finger.
  void _follow(Duration elapsed) {
    final dt =
        (elapsed - _chasedAt).inMicroseconds / Duration.microsecondsPerSecond;
    _chasedAt = elapsed;
    widget.route.backT.value = _open.step(dt);
    widget.route.backFollowX.value = _drift.step(dt);
  }

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) {
    final route = widget.route;
    // Only the topmost, finger-driven gesture steers the page. A button press
    // has no swipe to follow, so it falls through to the normal back action.
    if (!route.isCurrent || backEvent.isButtonEvent) return false;
    // A page that answers Back itself, such as setup going back a step, gets
    // it as a plain Back once the swipe is let go.
    if (route.popDisposition == RoutePopDisposition.doNotPop) return false;
    _settle.stop();
    route.card.refresh();
    route._measurePart();
    _claimed = true;
    _startTouchX = backEvent.touchOffset?.dx;
    _open.jumpTo(1 - backEvent.progress);
    _drift.jumpTo(0);
    route.backT.value = _open.value;
    route.backFollowX.value = 0;
    _chasedAt = Duration.zero;
    _chase
      ..stop()
      ..start();
    return true;
  }

  @override
  void handleUpdateBackGestureProgress(PredictiveBackEvent backEvent) {
    if (!_claimed) return;
    _open.target = 1 - backEvent.progress;
    // The page drifts with the finger as it shrinks, damped and capped so the
    // swipe feels attached without the page flying off.
    final touchX = backEvent.touchOffset?.dx;
    final startX = _startTouchX;
    if (touchX == null || startX == null) return;
    var follow = (touchX - startX) * _kBackFollowX;
    if (follow > _kBackFollowMax) follow = _kBackFollowMax;
    if (follow < -_kBackFollowMax) follow = -_kBackFollowMax;
    _drift.target = follow;
  }

  @override
  void handleCommitBackGesture() {
    if (!_claimed) return;
    _claimed = false;
    _settleTo(0.0, commit: true);
  }

  @override
  void handleCancelBackGesture() {
    if (!_claimed) return;
    _claimed = false;
    _settleTo(1.0, commit: false);
  }

  /// Glides the page from wherever the gesture left it to [target] (0 = back
  /// into the card, 1 = fully open), then commits or abandons the pop. The
  /// sideways drift eases back to 0 so the page lands square in its card.
  void _settleTo(double target, {required bool commit}) {
    _chase.stop();
    final route = widget.route;
    final from = route.backT.value ?? (commit ? 1.0 : 0.0);
    final fromFollowX = route.backFollowX.value;
    void tick() {
      final t = Curves.easeOutCubic.transform(_settle.value);
      route.backT.value = lerpDouble(from, target, t)!;
      route.backFollowX.value = fromFollowX * (1 - t);
    }

    _settle
      ..value = 0
      ..addListener(tick);
    _settle.forward().whenCompleteOrCancel(() {
      _settle.removeListener(tick);
      if (_disposed) return;
      route.backFollowX.value = 0;
      if (commit) {
        route.backT.value = 0.0;
        route._land();
        // Drop the transition controller so the pop removes the page at once
        // instead of replaying the close animation over a settled page.
        route.dismissTransition();
        _navigator?.pop();
      } else {
        // Hand the page back to the route's (still open) transition.
        route.backT.value = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// A value drawn to [target] by a spring that never overshoots. It keeps its
/// speed when the target moves, so uneven steps come out as one glide.
class _Chaser {
  _Chaser(this.value) : target = value;
  double value;
  double target;
  double _speed = 0;

  void jumpTo(double to) {
    value = target = to;
    _speed = 0;
  }

  /// Exact for any [dt] in seconds, so a dropped frame can't upset it.
  double step(double dt) {
    final gap = value - target;
    final pull = _speed + _kBackChase * gap;
    final left = math.exp(-_kBackChase * dt);
    value = target + (gap + pull * dt) * left;
    _speed = (_speed - _kBackChase * pull * dt) * left;
    return value;
  }
}

/// Lets the page be pulled down from its top to close, App Store style.
/// [builder] gets the scroll physics to use (scrolling pauses while
/// pulling) and the controller to attach to the page's list.
class PullToClose extends StatefulWidget {
  const PullToClose({super.key, required this.builder, this.canPull});

  /// Asked as a pull starts; false leaves the page where it is.
  final bool Function()? canPull;

  final Widget Function(
    BuildContext context,
    ScrollPhysics? physics,
    ScrollController controller,
  )
  builder;

  @override
  State<PullToClose> createState() => _PullToCloseState();
}

class _PullToCloseState extends State<PullToClose>
    with SingleTickerProviderStateMixin {
  final _scroll = ScrollController();
  late final _settle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );
  bool _pulling = false;
  bool _passed = false;
  // Finger travel since it went down.
  Offset _travel = Offset.zero;

  SpringCardRoute? get _route {
    final r = ModalRoute.of(context);
    return r is SpringCardRoute ? r : null;
  }

  @override
  void dispose() {
    _scroll.dispose();
    _settle.dispose();
    super.dispose();
  }

  void _move(PointerMoveEvent e) {
    _travel += e.delta;
    final route = _route;
    if (route == null || !route.isCurrent) return;
    final atTop = !_scroll.hasClients || _scroll.offset <= 0;
    if (!_pulling) {
      // Downward overall, so a sideways scroll that drifts doesn't pull.
      final down = e.delta.dy > 0 && _travel.dy > _travel.dx.abs() / 2;
      if (!atTop || !down || !(widget.canPull?.call() ?? true)) return;
      setState(() => _pulling = true);
    }
    _settle.stop();
    // Resistance grows with distance, like a rubber band.
    final next = math.max(0.0, route.pull.value + e.delta.dy * 0.8);
    route.pull.value = next;
    route.pullX.value += e.delta.dx * _kPullFollowX;
    final passed = next >= _kPullToClose;
    if (passed != _passed) {
      _passed = passed;
      if (passed) HapticFeedback.selectionClick();
    }
    if (next == 0) {
      setState(() => _pulling = false);
      _springBack(route);
    }
  }

  void _up(PointerEvent _) {
    final route = _route;
    if (route == null || !_pulling) return;
    setState(() => _pulling = false);
    _passed = false;
    if (route.pull.value >= _kPullToClose) {
      Navigator.of(context).pop();
      return;
    }
    _springBack(route);
  }

  /// Glides the page back to rest along the same line it was pulled.
  void _springBack(SpringCardRoute route) {
    final fromY = route.pull.value;
    final fromX = route.pullX.value;
    if (fromY == 0 && fromX == 0) return;
    void tick() {
      final left = 1 - Curves.easeOutCubic.transform(_settle.value);
      route.pull.value = fromY * left;
      route.pullX.value = fromX * left;
    }

    _settle
      ..value = 0
      ..addListener(tick);
    _settle.forward().whenCompleteOrCancel(() => _settle.removeListener(tick));
  }

  @override
  Widget build(BuildContext context) {
    if (_route == null) {
      return widget.builder(context, null, _scroll);
    }
    return Listener(
      onPointerDown: (_) => _travel = Offset.zero,
      onPointerMove: _move,
      onPointerUp: _up,
      onPointerCancel: _up,
      child: widget.builder(
        context,
        _pulling ? const NeverScrollableScrollPhysics() : null,
        _scroll,
      ),
    );
  }
}
