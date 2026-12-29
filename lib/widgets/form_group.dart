import 'package:material_ui/material_ui.dart';

import 'bento.dart' show GlassPanel, GlassScaffold;
import 'glass_date_picker.dart';
import 'grouped.dart';
import '../design/dates.dart';
import '../theme.dart';
import 'spring_card.dart';

/// A form section in the bento style: a small grey heading, then the
/// fields borderless in one card with hairlines between them.
class FormGroup extends StatelessWidget {
  const FormGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
  });

  final String? header;
  final String? footer;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = MilewardColors.of(context);
    const none = InputBorder.none;
    final fields = theme.copyWith(
      inputDecorationTheme: theme.inputDecorationTheme.copyWith(
        filled: false,
        border: none,
        enabledBorder: none,
        focusedBorder: none,
        errorBorder: none,
        focusedErrorBorder: none,
        disabledBorder: none,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        labelStyle: theme.textTheme.bodyMedium?.copyWith(
          color: colors.secondaryLabel,
        ),
        floatingLabelStyle: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w500,
        ),
        helperStyle: theme.textTheme.bodySmall,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(4, header == null ? 12 : 22, 4, 8),
          child: header == null ? null : SectionLabel(header!),
        ),
        GlassPanel(
          child: Theme(
            data: fields,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0) Divider(height: 0.5, color: colors.separator),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: children[i],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(footer!, style: theme.textTheme.bodySmall),
          ),
      ],
    );
  }
}

/// A date row for a [FormGroup]: label above, the date below
/// ("Thu 4 Dec 2026"), a calendar on glass on tap. With [onCleared] an
/// optional date gets a clear button and shows [emptyText] when unset.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.onCleared,
    this.emptyText = 'Not set',
    this.initialPick,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final VoidCallback? onCleared;
  final DateTime firstDate;
  final DateTime lastDate;
  final String emptyText;

  /// Where the picker opens when [value] is unset (default today).
  final DateTime? initialPick;

  Future<void> _pick(BuildContext context) async {
    var initial = value ?? initialPick ?? DateTime.now();
    if (initial.isBefore(firstDate)) initial = firstDate;
    if (initial.isAfter(lastDate)) initial = lastDate;
    final d = await pickDateOnGlass(
      context,
      label: label,
      initial: initial,
      first: firstDate,
      last: lastDate,
    );
    if (d != null) onChanged(d);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = MilewardColors.of(context);
    final v = value;
    final shown = v == null ? emptyText : fmtLongDate.format(v);
    return Semantics(
      button: true,
      // A node of its own, so the clear button inside stays a second one that
      // screen readers can reach.
      container: true,
      label: '$label, $shown',
      child: InkWell(
        onTap: () => _pick(context),
        child: Row(
          children: [
            Expanded(
              // Around the text only, so the clear button fits beside it and
              // the row keeps its height when a date is set.
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        shown,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: v == null ? colors.secondaryLabel : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (v != null && onCleared != null)
              RowButton(
                tooltip: 'Clear $label',
                onPressed: onCleared,
                foreground: colors.secondaryLabel.withValues(alpha: 0.6),
                icon: Icons.cancel_rounded,
              )
            else
              RowIcon(
                Icons.calendar_today_outlined,
                size: 18,
                color: colors.secondaryLabel.withValues(alpha: 0.6),
              ),
          ],
        ),
      ),
    );
  }
}

/// The width every icon at the end of a form row is centred in, so that they
/// line up under each other whatever their size.
const double kRowIconSlot = 36;

/// An icon at the end of a form row that is not a button of its own.
class RowIcon extends StatelessWidget {
  const RowIcon(this.icon, {super.key, this.size, this.color});

  final IconData icon;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: kRowIconSlot,
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: Icon(icon, size: size, color: color),
    ),
  );
}

/// A round button at the end of a form row, in line with every [RowIcon].
class RowButton extends StatelessWidget {
  const RowButton({
    super.key,
    this.buttonKey,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.foreground,
    this.background,
  });

  final Key? buttonKey;
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? foreground;
  final Color? background;

  @override
  Widget build(BuildContext context) => GestureDetector(
    // Taps just off the circle count too.
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onTap: onPressed,
    child: SizedBox.square(
      dimension: kMinInteractiveDimension,
      child: Align(
        alignment: Alignment.centerRight,
        child: IconButton(
          key: buttonKey,
          tooltip: tooltip,
          style: IconButton.styleFrom(
            backgroundColor: background,
            foregroundColor: foreground,
            fixedSize: const Size.square(kRowIconSlot),
            minimumSize: const Size.square(kRowIconSlot),
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: onPressed,
          icon: Icon(icon, size: 20),
        ),
      ),
    ),
  );
}

/// Field decoration for forms: label inside the field, optional hint,
/// unit suffix and helper line.
InputDecoration fieldDeco(
  String label, {
  String? hint,
  String? suffix,
  String? helper,
}) => InputDecoration(
  // Shrinks rather than ends in "…" when the text size is large.
  label: FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(label),
  ),
  hintText: hint,
  hintMaxLines: 2,
  suffixText: suffix,
  helperText: helper,
);

/// What a form shows before its fields: a spinner while the record loads,
/// or a note when the record being edited was deleted meanwhile. Null when
/// the form itself should show.
Widget? formGate({
  required bool loading,
  required bool missing,
  required String title,
  required String noun,
}) {
  if (!loading && !missing) return null;
  return GlassScaffold(
    title: title,
    body: Center(
      child: loading
          ? const CircularProgressIndicator()
          : Text('This $noun no longer exists.'),
    ),
  );
}

/// The scrolling body every form shares. It pulls down to close like any
/// other page, until something has been typed: a stray swipe must not lose
/// an entry.
class FormBody extends StatefulWidget {
  const FormBody({
    super.key,
    required this.formKey,
    required this.children,
    this.autovalidateMode,
  });

  final GlobalKey<FormState> formKey;
  final AutovalidateMode? autovalidateMode;
  final List<Widget> children;

  @override
  State<FormBody> createState() => _FormBodyState();
}

class _FormBodyState extends State<FormBody> {
  bool _typed = false;

  @override
  Widget build(BuildContext context) => Form(
    key: widget.formKey,
    autovalidateMode: widget.autovalidateMode,
    onChanged: () => _typed = true,
    child: PullToClose(
      canPull: () => !_typed,
      // Not a lazy ListView: every field must stay built so validate()
      // checks fields that are scrolled off-screen too.
      builder: (context, physics, controller) => SingleChildScrollView(
        controller: controller,
        physics: physics,
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          32 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: widget.children,
        ),
      ),
    ),
  );
}

/// The form's main button; shows a spinner while saving.
class SaveButton extends StatelessWidget {
  const SaveButton({
    super.key,
    required this.label,
    required this.saving,
    required this.onPressed,
  });

  final String label;
  final bool saving;

  /// Null while there is nothing to save yet.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: saving ? null : onPressed,
    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
    child: saving
        ? const SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(label),
  );
}
