import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import '../features/tour/tour.dart';
import '../theme.dart';
import 'bento.dart';
import 'card_expand.dart';
import 'glass_dialog.dart' show glassBlur;

/// One tab in a [QuietTabBar].
class QuietTab {
  const QuietTab({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Quiet bottom navigation: the tabs in one glass capsule and, apart from
/// them, a round glass button to log something. The current tab is the
/// filled, full-strength icon, and it fades from one to the next in step with
/// the pages.
///
/// Labels show as tooltips on long-press and are read by screen readers.
/// Use as `Scaffold.bottomNavigationBar` with `extendBody: true`.
class QuietTabBar extends StatelessWidget {
  const QuietTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
    required this.onLog,
    this.glide,
  });

  final List<QuietTab> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// The move between tabs under way, if any.
  final ValueListenable<TabGlide?>? glide;

  /// The round + button; gets the button itself, so what it opens can grow
  /// out of it.
  final ValueChanged<LaunchOrigin> onLog;

  static const height = 56.0;

  /// Clear room above the glass, so the end of a page doesn't touch it.
  static const gap = 16.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final glass = MilewardColors.of(context).glass;
    // Clear of the phone's gesture handle, not resting on it.
    final bottom = math.max(MediaQuery.viewPaddingOf(context).bottom + 8, 20.0);
    const shape = RoundedSuperellipseBorder(
      borderRadius: BorderRadius.all(Radius.circular(height / 2)),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(20, gap, 20, bottom),
      child: TourSpot(
        TourStop.log,
        // One blur pass for both pieces of glass.
        child: BackdropGroup(
          child: SizedBox(
            height: height,
            child: Row(
              children: [
                Expanded(
                  child: _BarGlass(
                    child: Material(
                      color: glass,
                      shape: shape,
                      clipBehavior: Clip.antiAlias,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < tabs.length; i++)
                              Expanded(
                                child: _TabButton(
                                  tab: tabs[i],
                                  selected: i == selectedIndex,
                                  glide: glide,
                                  index: i,
                                  count: tabs.length,
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    onSelected(i);
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Tooltip(
                  message: 'Log',
                  child: Semantics(
                    button: true,
                    label: 'Log a fill-up, service or record',
                    excludeSemantics: true,
                    child: LaunchSource(
                      radius: height / 2,
                      fill: solidGlass(context),
                      builder: (context, origin) => _BarGlass(
                        child: Material(
                          color: glass,
                          shape: shape,
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => onLog(origin),
                            child: SizedBox.square(
                              dimension: height,
                              child: Icon(
                                Icons.add_rounded,
                                size: 26,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The cards' glass, but with the page passing behind it: blurred, less than
/// under a drawer, so shapes and colours still show as they go by.
class _BarGlass extends StatelessWidget {
  const _BarGlass({required this.child});
  final Widget child;

  static const _radius = QuietTabBar.height / 2;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    // White glass over a white card has no edge of its own. Outside only, or
    // it would grey the glass.
    decoration: const ShapeDecoration(
      shape: RoundedSuperellipseBorder(
        borderRadius: BorderRadius.all(Radius.circular(_radius)),
      ),
      shadows: [
        BoxShadow(
          color: Color(0x1A000000),
          blurRadius: 14,
          blurStyle: BlurStyle.outer,
        ),
      ],
    ),
    child: GlassRim(
      radius: _radius,
      child: ClipRSuperellipse(
        borderRadius: const BorderRadius.all(Radius.circular(_radius)),
        child: BackdropFilter.grouped(filter: glassBlur(1, 12), child: child),
      ),
    ),
  );
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.selected,
    required this.glide,
    required this.index,
    required this.count,
    required this.onTap,
  });

  final QuietTab tab;
  final bool selected;
  final ValueListenable<TabGlide?>? glide;
  final int index;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.onSurface;
    final fill = _TabFill(index, selected, glide);
    return Tooltip(
      message: tab.label,
      child: Semantics(
        button: true,
        selected: selected,
        label: '${tab.label}, tab ${index + 1} of $count',
        excludeSemantics: true,
        child: InkResponse(
          onTap: onTap,
          radius: 28,
          child: Center(
            child: Stack(
              children: [
                FadeTransition(
                  opacity: ReverseAnimation(fill),
                  child: Icon(
                    tab.icon,
                    size: 25,
                    color: ink.withValues(alpha: 0.5),
                  ),
                ),
                FadeTransition(
                  opacity: fill,
                  child: Icon(tab.selectedIcon, size: 25, color: ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// How filled in a tab's icon is. Only the two tabs of a move take part, so
/// going from the first to the last doesn't light up those between.
///
/// An animation and not a rebuild: the pages can start a move in the middle
/// of a build, when the bar can be repainted but not rebuilt.
class _TabFill extends Animation<double> {
  const _TabFill(this.index, this.selected, this.glide);
  final int index;
  final bool selected;
  final ValueListenable<TabGlide?>? glide;

  @override
  double get value => switch (glide?.value) {
    null => selected ? 1 : 0,
    (:final from, to: _, :final t) when from == index => 1 - t,
    (from: _, :final to, :final t) when to == index => t,
    _ => 0,
  };

  @override
  AnimationStatus get status => AnimationStatus.forward;

  @override
  void addListener(VoidCallback listener) => glide?.addListener(listener);

  @override
  void removeListener(VoidCallback listener) => glide?.removeListener(listener);

  @override
  void addStatusListener(AnimationStatusListener listener) {}

  @override
  void removeStatusListener(AnimationStatusListener listener) {}
}
