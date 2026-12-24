import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'bento.dart';
import 'glass_dialog.dart';
import 'spring_card.dart' show kCloseSpring, kOpenSpring;

/// The springs a card opens and closes on.
final _motion = AnimationStyle(
  curve: kOpenSpring,
  duration: Duration(milliseconds: (kOpenSpring.seconds * 1000).round()),
  reverseCurve: kCloseSpring.flipped,
  reverseDuration: Duration(
    milliseconds: (kCloseSpring.seconds * 1000).round(),
  ),
);

/// Opens a [GlassSheet] from the bottom, over the tab bar too.
Future<T?> showGlassSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true,
  useSafeArea: true,
  isScrollControlled: true,
  // GlassSheet draws the panel and its handle.
  showDragHandle: false,
  // And follows the finger itself: the stock drag has no spring.
  enableDrag: false,
  sheetAnimationStyle: _motion,
  backgroundColor: Colors.transparent,
  elevation: 0,
  barrierColor: glassBarrier(context),
  builder: builder,
);

/// A drawer made of the cards' glass, floating where the tab bar is and as
/// wide as the cards. Its groups lie straight on it, with no cards of their
/// own.
class GlassSheet extends StatefulWidget {
  const GlassSheet({
    super.key,
    this.heading,
    this.pinned,
    this.scrolls = false,
    required this.child,
  });

  final Widget? heading;

  /// Stays under the heading while the rest scrolls, e.g. a search field.
  final Widget? pinned;

  /// Whether [child] scrolls by itself, as a long list does.
  final bool scrolls;
  final Widget child;

  @override
  State<GlassSheet> createState() => _GlassSheetState();
}

class _GlassSheetState extends State<GlassSheet>
    with SingleTickerProviderStateMixin {
  // How far the finger has moved the drawer from its place; down is positive.
  late final _drag = AnimationController.unbounded(vsync: this, value: 0);

  // Lets go like a card: a small give, then still.
  static final _release = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: math.pow(2 * math.pi / kOpenSpring.response, 2).toDouble(),
    ratio: kOpenSpring.dampingRatio,
  );

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }

  void _move(DragUpdateDetails d) {
    final at = _drag.value;
    // It is already fully open, so upwards it gives less and less.
    _drag.value += at <= 0 && d.delta.dy < 0
        ? d.delta.dy * 0.3 * math.exp(at / 16)
        : d.delta.dy;
  }

  void _letGo(double velocity) {
    final height = context.size?.height ?? 0;
    final close =
        velocity > 700 || (_drag.value > height * 0.3 && velocity > -200);
    if (close && (ModalRoute.of(context)?.isCurrent ?? false)) {
      // Keeps the finger's speed while the closing spring takes over.
      _drag.animateWith(
        FrictionSimulation(0.05, _drag.value, math.max(0, velocity)),
      );
      Navigator.of(context).pop();
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _drag.value = 0;
    } else {
      _drag.animateWith(SpringSimulation(_release, _drag.value, 0, velocity));
    }
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    excludeFromSemantics: true,
    onVerticalDragStart: (_) => _drag.stop(),
    onVerticalDragUpdate: _move,
    onVerticalDragEnd: (d) => _letGo(d.velocity.pixelsPerSecond.dy),
    onVerticalDragCancel: () => _letGo(0),
    child: AnimatedBuilder(
      animation: _drag,
      builder: (context, child) =>
          Transform.translate(offset: Offset(0, _drag.value), child: child),
      child: _panel(context),
    ),
  );

  Widget _panel(BuildContext context) {
    final colors = MilewardColors.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        // Where the tab bar ends, or on top of the keyboard.
        math.max(
          MediaQuery.viewPaddingOf(context).bottom,
          MediaQuery.viewInsetsOf(context).bottom + 12,
        ),
      ),
      child: GlassRim(
        child: ClipRSuperellipse(
          borderRadius: const BorderRadius.all(Radius.circular(kCardRadius)),
          child: BackdropFilter(
            filter: glassBlur(),
            child: Material(
              color: colors.glass,
              child: OnSheet(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: colors.secondaryLabel.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    if (widget.heading != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                        child: widget.heading,
                      ),
                    ?widget.pinned,
                    Flexible(
                      child: widget.scrolls
                          ? widget.child
                          : SingleChildScrollView(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: widget.child,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
