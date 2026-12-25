import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'bento.dart';

/// A yes-or-no question on glass. True only for [yes]; [no], Back and a tap
/// outside are all false. [yesIsMain] says which answer gets the filled
/// button.
Future<bool> askOnGlass(
  BuildContext context, {
  required String title,
  required String message,
  required String yes,
  required String no,
  required bool yesIsMain,
}) async {
  return await showOnGlass<bool>(context, (ctx, animation) {
        void answer(bool value) => Navigator.of(ctx).pop(value);
        return GlassDialog(
          animation: animation,
          title: title,
          message: message,
          main: yesIsMain ? yes : no,
          onMain: () => answer(yesIsMain),
          other: yesIsMain ? no : yes,
          onOther: () => answer(!yesIsMain),
        );
      }) ??
      false;
}

/// Opens a [GlassFrame] over the page, in the colours of the page it is
/// opened from: setup wears the paint before the app does.
Future<T?> showOnGlass<T>(
  BuildContext context,
  Widget Function(BuildContext context, Animation<double> animation) builder,
) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: glassBarrier(context),
    transitionDuration: const Duration(milliseconds: 220),
    // GlassFrame draws its own way in: a blur can't be faded from outside.
    transitionBuilder: (_, _, _, child) => child,
    pageBuilder: (_, animation, _) =>
        _PageColours(page: context, builder: (ctx) => builder(ctx, animation)),
  );
}

/// Wears the theme of [page], and keeps up with it while it changes: when the
/// phone turns dark, a page may still be fading after the app has finished.
class _PageColours extends StatefulWidget {
  const _PageColours({required this.page, required this.builder});
  final BuildContext page;
  final WidgetBuilder builder;

  @override
  State<_PageColours> createState() => _PageColoursState();
}

class _PageColoursState extends State<_PageColours> {
  ThemeData? _worn;
  late CapturedThemes _themes;

  ThemeData? get _live =>
      widget.page.findAncestorWidgetOfExactType<Theme>()?.data;

  void _take() {
    _worn = _live;
    _themes = InheritedTheme.capture(
      from: widget.page,
      to: Navigator.of(context, rootNavigator: true).context,
    );
  }

  @override
  void initState() {
    super.initState();
    _take();
    WidgetsBinding.instance.addPostFrameCallback(_follow);
  }

  /// Runs after each frame there is; it never asks for one by itself.
  void _follow(Duration _) {
    if (!mounted) return;
    if (widget.page.mounted && _live != _worn) setState(_take);
    WidgetsBinding.instance.addPostFrameCallback(_follow);
  }

  @override
  Widget build(BuildContext context) =>
      _themes.wrap(Builder(builder: widget.builder));
}

/// The light dimming of the page under a glass dialog or sheet.
Color glassBarrier(BuildContext context) => Colors.black.withValues(
  alpha: Theme.of(context).brightness == Brightness.light ? 0.14 : 0.38,
);

/// What shows through glass that lies over a page: blurred until no text can
/// be made out, with its colours lifted, as they grey out under a white
/// face. [t] brings it in, 0 to 1; [sigma] is how far it spreads.
ui.ImageFilter glassBlur([double t = 1, double sigma = 28]) {
  final s = 1 + 0.8 * t;
  // Saturation, on the usual weights for how bright each colour looks.
  final r = 0.213 * (1 - s), g = 0.715 * (1 - s), b = 0.072 * (1 - s);
  return ui.ImageFilter.compose(
    outer: ColorFilter.matrix([
      ...[r + s, g, b, 0, 0],
      ...[r, g + s, b, 0, 0],
      ...[r, g, b + s, 0, 0],
      ...[0, 0, 0, 1, 0],
    ]),
    inner: ui.ImageFilter.blur(sigmaX: sigma * t, sigmaY: sigma * t),
  );
}

/// A card over a page: the same face and rim as the cards under it. Unlike
/// them it has text behind it, so it also blurs.
class GlassFrame extends StatelessWidget {
  const GlassFrame({
    super.key,
    required this.animation,
    required this.label,
    required this.child,
    this.maxWidth = 300,
    this.margin = 24,
    this.padding = const EdgeInsets.fromLTRB(20, 22, 20, 16),
  });

  final Animation<double> animation;
  final String label;
  final Widget child;
  final double maxWidth;
  final double margin;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final panel = GlassRim(
      child: Material(
        color: MilewardColors.of(context).glass,
        shape: kCardShape,
        child: SingleChildScrollView(padding: padding, child: child),
      ),
    );

    return SafeArea(
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(margin),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Semantics(
              scopesRoute: true,
              namesRoute: true,
              explicitChildNodes: true,
              label: label,
              child: AnimatedBuilder(
                animation: animation,
                child: panel,
                builder: (context, child) {
                  final t = Curves.easeOutCubic.transform(animation.value);
                  return Transform.scale(
                    scale: still ? 1 : 0.94 + 0.06 * t,
                    child: ClipRSuperellipse(
                      borderRadius: const BorderRadius.all(
                        Radius.circular(kCardRadius),
                      ),
                      child: BackdropFilter(
                        filter: glassBlur(t),
                        child: Opacity(opacity: t, child: child),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The quieter button beside or under a filled one, as on Home's due card.
ButtonStyle quietButton(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  return FilledButton.styleFrom(
    backgroundColor: scheme.primary.withValues(alpha: 0.12),
    foregroundColor: scheme.onSurface,
  );
}

/// A question on a [GlassFrame], with its two answers.
class GlassDialog extends StatelessWidget {
  const GlassDialog({
    super.key,
    required this.animation,
    required this.title,
    required this.message,
    required this.main,
    required this.onMain,
    required this.other,
    required this.onOther,
  });

  final Animation<double> animation;
  final String title;
  final String message;
  final String main;
  final VoidCallback onMain;
  final String other;
  final VoidCallback onOther;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return GlassFrame(
      animation: animation,
      label: title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, textAlign: TextAlign.center, style: text.titleMedium),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center, style: text.bodyMedium),
          const SizedBox(height: 20),
          FilledButton(onPressed: onMain, child: Text(main)),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: onOther,
            style: quietButton(context),
            child: Text(other),
          ),
        ],
      ),
    );
  }
}
