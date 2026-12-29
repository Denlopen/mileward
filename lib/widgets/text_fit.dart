import 'package:material_ui/material_ui.dart';

/// Whether the phone's text size is large enough that things made to sit side
/// by side may no longer fit.
bool largeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) >= 13;

/// [left] with [right] at the far end of the line. With large text [right]
/// drops underneath when both don't fit, rather than squeezing [left] until
/// its words break.
class SideBySide extends StatelessWidget {
  const SideBySide({
    super.key,
    required this.left,
    required this.right,
    this.gap = 12,
    this.align = WrapCrossAlignment.start,
  });

  final Widget left;
  final Widget? right;
  final double gap;
  final WrapCrossAlignment align;

  @override
  Widget build(BuildContext context) {
    final right = this.right;
    if (largeText(context)) {
      return SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: align,
          spacing: gap,
          runSpacing: 2,
          children: [left, ?right],
        ),
      );
    }
    return Row(
      crossAxisAlignment: switch (align) {
        WrapCrossAlignment.start => CrossAxisAlignment.start,
        WrapCrossAlignment.center => CrossAxisAlignment.center,
        WrapCrossAlignment.end => CrossAxisAlignment.end,
      },
      children: [
        Expanded(child: left),
        if (right != null) ...[SizedBox(width: gap), right],
      ],
    );
  }
}

/// Two short fields on one line, or one under the other with large text, where
/// half a line is too narrow for an amount.
class FieldPair extends StatelessWidget {
  const FieldPair({
    super.key,
    required this.left,
    required this.right,
    this.leftFlex = 1,
    this.rightFlex = 1,
  });

  final Widget left;
  final Widget right;
  final int leftFlex;
  final int rightFlex;

  @override
  Widget build(BuildContext context) => largeText(context)
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [left, right],
        )
      : Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(flex: leftFlex, child: left),
            Expanded(flex: rightFlex, child: right),
          ],
        );
}

/// One choice out of a few short ones: joined buttons, or chips that wrap
/// when the text is too large for one line.
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  /// Each value and its label.
  final Map<String, String> options;
  final String? selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    if (largeText(context)) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final MapEntry(:key, :value) in options.entries)
              ChoiceChip(
                label: Text(value),
                selected: selected == key,
                onSelected: (_) => onChanged(key),
              ),
          ],
        ),
      );
    }
    return SegmentedButton<String>(
      showSelectedIcon: false,
      segments: [
        for (final MapEntry(:key, :value) in options.entries)
          ButtonSegment(value: key, label: Text(value)),
      ],
      selected: {?selected},
      emptySelectionAllowed: selected == null,
      onSelectionChanged: (s) => onChanged(s.first),
    );
  }
}
