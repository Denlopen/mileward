import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'bento.dart' show GlassPanel, OnSheet, solidGlass;
import 'card_expand.dart';
import 'text_fit.dart';

/// Shared building blocks for the minimal, Apple-like look: a large page
/// title, section headings, and grouped inset lists with hairlines.

/// The one section heading style: small grey caps, as in iOS Settings.
/// Used above groups, forms, months and years.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: MilewardColors.of(context).secondaryLabel,
        letterSpacing: 0.3,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}

/// Small grey uppercase heading above a group, as in iOS Settings.
class GroupHeader extends StatelessWidget {
  const GroupHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(36, 22, 36, 7),
      child: SectionLabel(title),
    );
  }
}

/// Rounded group of rows with hairlines between them.
class GroupedList extends StatelessWidget {
  const GroupedList({
    super.key,
    required this.children,
    this.separatorInset = 58,
  });

  final List<Widget> children;

  /// Where hairlines start: past the icon badge by default; use 16 for rows
  /// without icons.
  final double separatorInset;

  @override
  Widget build(BuildContext context) {
    final colors = MilewardColors.of(context);
    return Padding(
      // A sheet is already as wide as the cards.
      padding: EdgeInsets.symmetric(horizontal: OnSheet.of(context) ? 0 : 20),
      child: GlassPanel(
        child: Column(
          // Hug the rows, also where the parent doesn't scroll (a sheet).
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                Padding(
                  padding: EdgeInsets.only(left: separatorInset),
                  child: Divider(height: 0.5, color: colors.separator),
                ),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// One row in a [GroupedList]: tinted icon badge, title, subtitle,
/// trailing value and a chevron when it opens something.
class GroupedTile extends StatelessWidget {
  const GroupedTile({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.valueEmphasis = false,
    this.danger = false,
    this.onTap,
    this.trailing,
    this.note,
    this.valueCaption,
    this.leading,
  });

  /// Replaces the icon badge (e.g. a paint swatch).
  final Widget? leading;

  final IconData? icon;
  final String title;
  final String? subtitle;

  /// Optional free-text line under the subtitle, cut to one line.
  final String? note;

  /// Small line under [value], e.g. a discount.
  final String? valueCaption;

  /// Short trailing value, e.g. "5 days" or "RM 50.00".
  final String? value;

  /// Value in the label colour and semibold (the row's key figure).
  final bool valueEmphasis;

  /// Overdue or expired: red badge and value.
  final bool danger;
  final VoidCallback? onTap;

  /// Replaces the chevron (e.g. a check mark).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tap = onTap;
    if (tap == null) return _tile(context, null);
    return LaunchSource(
      fill: solidGlass(context),
      builder: (context, origin) => _tile(context, () {
        CardLaunch.mark(origin);
        tap();
      }),
    );
  }

  Widget _tile(BuildContext context, VoidCallback? onTap) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = MilewardColors.of(context);
    final text = theme.textTheme;

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 9, 12, 9),
          child: Row(
            children: [
              if (leading != null) ...[
                SizedBox(width: 30, child: Center(child: leading)),
                const SizedBox(width: 14),
              ] else if (icon != null) ...[
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: danger
                        ? colors.danger.withValues(alpha: 0.12)
                        : scheme.primaryContainer.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(kBadgeRadius),
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: danger ? colors.danger : scheme.primary,
                  ),
                ),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: SideBySide(
                  gap: 8,
                  align: WrapCrossAlignment.center,
                  left: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: text.bodyLarge),
                      if (subtitle != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(subtitle!, style: text.bodySmall),
                        ),
                      if (note != null)
                        Text(
                          note!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall,
                        ),
                    ],
                  ),
                  right: value == null
                      ? null
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: largeText(context)
                              ? CrossAxisAlignment.start
                              : CrossAxisAlignment.end,
                          children: [
                            Text(
                              value!,
                              style: text.bodyMedium?.copyWith(
                                color: danger
                                    ? colors.danger
                                    : (valueEmphasis
                                          ? scheme.onSurface
                                          : colors.secondaryLabel),
                                fontWeight: danger || valueEmphasis
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                            if (valueCaption != null)
                              Text(valueCaption!, style: text.bodySmall),
                          ],
                        ),
                ),
              ),
              if (trailing != null)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: trailing,
                )
              else if (onTap != null)
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: colors.secondaryLabel.withValues(alpha: 0.5),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
