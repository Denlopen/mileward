import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'bento.dart';

/// A page that takes over quietly: what is on screen fades into the shared
/// wash, then the new page comes out of it, rising a little. Going back plays
/// it in reverse.
///
/// The page itself is never faded. Fading a whole form puts it on a layer of
/// its own, and the first time that stalled for a third of a second. The wash
/// fades over it instead, which looks the same.
Page<void> fadeThroughPage(GoRouterState state, Widget child) =>
    CustomTransitionPage(
      key: state.pageKey,
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 320),
      transitionsBuilder: _build,
      child: child,
    );

/// Where the wash is solid, and what lies under it changes.
const _swap = 0.4;
const _washIn = Interval(0, _swap);
const _washOut = Interval(_swap, 1, curve: Curves.easeOut);
const _rise = Interval(_swap, 1, curve: Curves.easeOutCubic);

Widget _build(
  BuildContext context,
  Animation<double> animation,
  Animation<double> _,
  Widget page,
) {
  if (MediaQuery.disableAnimationsOf(context)) {
    return FadeTransition(opacity: animation, child: page);
  }
  return AnimatedBuilder(
    animation: animation,
    builder: (context, page) {
      final t = animation.value;
      return Stack(
        fit: StackFit.expand,
        children: [
          Wash(opacity: _washIn.transform(t)),
          Offstage(
            offstage: t < _swap,
            child: Transform.translate(
              offset: Offset(0, 16 * (1 - _rise.transform(t))),
              child: page,
            ),
          ),
          if (t >= _swap && t < 1)
            IgnorePointer(child: Wash(opacity: 1 - _washOut.transform(t))),
        ],
      );
    },
    child: RepaintBoundary(child: page),
  );
}

/// The ground every page stands on, see-through by [opacity].
class Wash extends StatelessWidget {
  const Wash({super.key, required this.opacity});
  final double opacity;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).colorScheme.surface.withValues(alpha: opacity),
    child: TintGlow(opacity: opacity),
  );
}
