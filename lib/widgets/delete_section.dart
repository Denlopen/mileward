import 'package:material_ui/material_ui.dart';

/// The foot of an edit form: a red outlined "Delete …" button that opens an
/// inline confirmation (Delete / Keep) and scrolls it into view. One look
/// for every record.
class DeleteSection extends StatefulWidget {
  const DeleteSection({
    super.key,
    required this.label,
    required this.title,
    required this.onDelete,
    this.message = defaultMessage,
    this.enabled = true,
  });

  static const defaultMessage =
      'This entry is removed from this phone. This can\'t be undone.';

  /// Button text, e.g. "Delete tyre".
  final String label;

  /// Confirmation heading, e.g. "Delete this tyre?".
  final String title;
  final String message;
  final Future<void> Function() onDelete;
  final bool enabled;

  @override
  State<DeleteSection> createState() => _DeleteSectionState();
}

class _DeleteSectionState extends State<DeleteSection> {
  final _confirmKey = GlobalKey();
  bool _asking = false;
  bool _busy = false;

  void _ask() {
    setState(() => _asking = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _confirmKey.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
    });
  }

  Future<void> _delete() async {
    setState(() => _busy = true);
    await widget.onDelete();
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final enabled = widget.enabled && !_busy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 56),
        Divider(color: scheme.outlineVariant),
        const SizedBox(height: 16),
        if (!_asking)
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: enabled ? _ask : null,
              icon: const Icon(Icons.delete_outline),
              label: Text(widget.label),
              style: OutlinedButton.styleFrom(
                foregroundColor: scheme.error,
                side: BorderSide(color: scheme.error),
                minimumSize: const Size(0, 48),
              ),
            ),
          )
        else
          Container(
            key: _confirmKey,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.errorContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onErrorContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onErrorContainer,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    FilledButton(
                      onPressed: enabled ? _delete : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: scheme.error,
                        foregroundColor: scheme.onError,
                        minimumSize: const Size(0, 48),
                      ),
                      child: const Text('Delete'),
                    ),
                    const SizedBox(width: 12),
                    TextButton(
                      onPressed: () => setState(() => _asking = false),
                      style: TextButton.styleFrom(
                        foregroundColor: scheme.onErrorContainer,
                        minimumSize: const Size(0, 48),
                      ),
                      child: const Text('Keep'),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}
