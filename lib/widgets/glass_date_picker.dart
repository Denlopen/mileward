import 'package:material_ui/material_ui.dart';

import '../design/dates.dart';
import '../theme.dart';
import 'glass_dialog.dart';

/// Picks a date from a calendar on glass. Null when it is closed without
/// Done. Tapping the month goes to the years.
Future<DateTime?> pickDateOnGlass(
  BuildContext context, {
  required String label,
  required DateTime initial,
  required DateTime first,
  required DateTime last,
}) => showOnGlass<DateTime>(
  context,
  (_, animation) => _GlassCalendar(
    animation: animation,
    label: label,
    initial: initial,
    first: first,
    last: last,
  ),
);

class _GlassCalendar extends StatefulWidget {
  const _GlassCalendar({
    required this.animation,
    required this.label,
    required this.initial,
    required this.first,
    required this.last,
  });

  final Animation<double> animation;
  final String label;
  final DateTime initial;
  final DateTime first;
  final DateTime last;

  @override
  State<_GlassCalendar> createState() => _GlassCalendarState();
}

class _GlassCalendarState extends State<_GlassCalendar> {
  late DateTime _date = DateUtils.dateOnly(widget.initial);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return GlassFrame(
      animation: widget.animation,
      label: widget.label,
      maxWidth: 348,
      margin: 16,
      padding: const EdgeInsets.fromLTRB(8, 20, 8, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.label,
                  style: text.bodySmall?.copyWith(
                    color: MilewardColors.of(context).secondaryLabel,
                  ),
                ),
                const SizedBox(height: 2),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    fmtLongDate.format(_date),
                    style: text.headlineSmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          CalendarDatePicker(
            initialDate: _date,
            firstDate: widget.first,
            lastDate: widget.last,
            onDateChanged: (d) => setState(() => _date = d),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: quietButton(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(_date),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
