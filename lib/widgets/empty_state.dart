import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'bento.dart';
import 'spring_card.dart';

/// An empty screen: one quiet card at the top with a title and a line of
/// help, like the empty History and Fuel tabs.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, required this.message})
    : _error = false;

  const EmptyState.error({
    super.key,
    required this.title,
    required this.message,
  }) : _error = true;

  final String title;
  final String message;
  final bool _error;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = MilewardColors.of(context);
    return PullToClose(
      builder: (context, physics, controller) => ListView(
        controller: controller,
        physics: physics,
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          32 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          BentoCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: _error
                      ? text.titleMedium?.copyWith(color: colors.danger)
                      : text.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(message, style: text.bodySmall?.copyWith(fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
