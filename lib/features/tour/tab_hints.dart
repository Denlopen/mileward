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
import '../../widgets/quiet_tab_bar.dart';
import 'tour.dart';

/// The quiet half of the tour: the first time a tab is opened with something
/// on it, a line about it floats over the tab bar for a moment. Nothing is
/// dimmed or held up, and each line is shown once. Skipping the tour skips
/// these too.
enum TabHint {
  history('Tap a visit to see or change it. Swipe sideways to switch tabs.'),
  fuel('Tap + then Fill-up to scan a receipt or pump instead of typing it in.'),
  health(
    'Tyres turn amber, then red, as they age. Tap Front or Rear for details.',
  );

  const TabHint(this.text);
  final String text;
}

final tabHintsProvider = AsyncNotifierProvider<TabHints, Set<TabHint>>(
  TabHints.new,
);

/// The hints still to be shown. A small file on the phone lists the others.
class TabHints extends AsyncNotifier<Set<TabHint>> {
  TabHints([this._folder = getApplicationSupportDirectory]);
  final Future<Directory> Function() _folder;

  Future<File> _file() async => File('${(await _folder()).path}/hints_seen');

  @override
  Future<Set<TabHint>> build() async {
    try {
      final file = await _file();
      final seen = await file.exists() ? await file.readAsLines() : const [];
      return {
        for (final h in TabHint.values)
          if (!seen.contains(h.name)) h,
      };
    } catch (_) {
      // Better no hints than the same ones on every start.
      return const {};
    }
  }

  void replay() => state = AsyncData(TabHint.values.toSet());

  Future<void> saw(TabHint hint) => _keep({...?state.value}..remove(hint));

  Future<void> skip() => _keep(const {});

  Future<void> _keep(Set<TabHint> left) async {
    state = AsyncData(left);
    try {
      final file = await _file();
      await file.parent.create(recursive: true);
      await file.writeAsString(
        [
          for (final h in TabHint.values)
            if (!left.contains(h)) h.name,
        ].join('\n'),
      );
    } catch (e) {
      debugPrint('Hints: $e');
    }
  }
}

/// Over the tabs: shows [hint], the open tab's, when its time has come.
class TabHintView extends ConsumerStatefulWidget {
  const TabHintView({super.key, required this.hint});
  final TabHint? hint;

  @override
  ConsumerState<TabHintView> createState() => _TabHintViewState();
}

class _TabHintViewState extends ConsumerState<TabHintView> {
  // Lets the tab slide in, or the page over it close, first.
  static const _wait = Duration(milliseconds: 800);

  // Passing through a tab doesn't use up its hint.
  static const _noticed = Duration(seconds: 2);
  static const _rest = Duration(seconds: 5);

  Timer? _timer;
  TabHint? _here;
  bool _up = false;

  /// Kept while it fades out.
  String _text = '';

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _show() {
    final hint = _here;
    if (hint == null ||
        !(ref.read(tabHintsProvider).value ?? {}).contains(hint)) {
      return;
    }
    setState(() {
      _up = true;
      _text = hint.text;
    });
    _timer = Timer(_noticed, () {
      ref.read(tabHintsProvider.notifier).saw(hint);
      // It waits for those who need longer to reach it.
      if (MediaQuery.accessibleNavigationOf(context)) return;
      _timer = Timer(_rest, () => setState(() => _up = false));
    });
  }

  void _close() {
    final hint = _here;
    if (!_up || hint == null) return;
    _timer?.cancel();
    setState(() => _up = false);
    ref.read(tabHintsProvider.notifier).saw(hint);
  }

  /// An empty tab says what to do by itself.
  bool _hasRecords(TabHint hint, int vehicle) =>
      switch (hint) {
        TabHint.history => ref.watch(serviceVisitsProvider(vehicle)).value,
        TabHint.fuel => ref.watch(fuelLogsProvider(vehicle)).value,
        TabHint.health => ref.watch(tyresProvider(vehicle)).value,
      }?.isNotEmpty ??
      false;

  @override
  Widget build(BuildContext context) {
    // Read from the file ahead of the first tab.
    ref.watch(tabHintsProvider);
    final hint = widget.hint;
    final vehicle = ref.watch(activeVehicleProvider);
    final here =
        hint != null &&
            vehicle != null &&
            !(ref.watch(tourProvider).value ?? false) &&
            (ModalRoute.isCurrentOf(context) ?? false) &&
            _hasRecords(hint, vehicle.id)
        ? hint
        : null;
    if (here != _here) {
      _here = here;
      _up = false;
      _timer?.cancel();
      _timer = here == null ? null : Timer(_wait, _show);
    }

    final still = MediaQuery.disableAnimationsOf(context);
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          math.max(
            0,
            MediaQuery.paddingOf(context).bottom - QuietTabBar.gap + 12,
          ),
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: _up ? 1 : 0),
          duration: Duration(milliseconds: still ? 0 : 320),
          curve: Curves.easeOutCubic,
          builder: (context, shown, child) => shown == 0
              ? const SizedBox.shrink()
              : IgnorePointer(
                  ignoring: !_up,
                  child: Transform.translate(
                    offset: Offset(0, 10 * (1 - shown)),
                    child: ClipRSuperellipse(
                      borderRadius: _radius,
                      child: BackdropFilter(
                        filter: glassBlur(shown),
                        child: Opacity(opacity: shown, child: child),
                      ),
                    ),
                  ),
                ),
          child: _HintNote(text: _text, onClose: _close),
        ),
      ),
    );
  }
}

const _radius = BorderRadius.all(Radius.circular(22));

/// The words, on the cards' glass. Any touch sends it away.
class _HintNote extends StatelessWidget {
  const _HintNote({required this.text, required this.onClose});
  final String text;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    onDismiss: onClose,
    child: Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => onClose(),
      child: GlassRim(
        radius: 22,
        child: Material(
          color: MilewardColors.of(context).glass,
          shape: const RoundedSuperellipseBorder(borderRadius: _radius),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
