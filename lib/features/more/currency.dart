import 'dart:io';

import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/providers.dart';
import '../../design/currency.dart';
import '../../theme.dart';
import '../../widgets/glass_dialog.dart';
import '../../widgets/glass_sheet.dart';
import '../../widgets/grouped.dart';

final currencyChoiceProvider = AsyncNotifierProvider<CurrencyChoice, Currency?>(
  CurrencyChoice.new,
);

/// The currency amounts are in: ringgit until another one is chosen.
final currencyProvider = Provider<Currency>(
  (ref) => ref.watch(currencyChoiceProvider).value ?? Currency.ringgit,
);

/// The country the phone's time zone is in. Null when it isn't in one, and
/// where the phone can't say.
final zoneRegionProvider = FutureProvider<String?>((ref) async {
  try {
    return await const MethodChannel('mileward/region')
        .invokeMethod<String>('fromTimeZone');
  } catch (_) {
    return null;
  }
});

/// The currency the phone seems to be used with.
Currency guessCurrency(WidgetRef ref) => Currency.guess(
  zone: ref.read(zoneRegionProvider).value,
  language: WidgetsBinding.instance.platformDispatcher.locale.countryCode,
);

/// The currency the user chose, null before that. Its code is kept in a small
/// file, like the marks of the tour and setup.
class CurrencyChoice extends AsyncNotifier<Currency?> {
  CurrencyChoice([this._folder = getApplicationSupportDirectory]);
  final Future<Directory> Function() _folder;

  Future<File> _file() async => File('${(await _folder()).path}/currency');

  @override
  Future<Currency?> build() async {
    try {
      final file = await _file();
      if (!await file.exists()) return null;
      return Currency.byCode((await file.readAsString()).trim());
    } catch (_) {
      return null;
    }
  }

  Future<void> choose(Currency currency) async {
    state = AsyncData(currency);
    try {
      final file = await _file();
      await file.parent.create(recursive: true);
      await file.writeAsString(currency.code);
    } catch (e) {
      debugPrint('Currency: $e');
    }
  }
}

/// The list of currencies in a drawer. Null when closed without choosing.
Future<Currency?> pickCurrency(BuildContext context, Currency now) =>
    showGlassSheet<Currency>(context, builder: (_) => _CurrencySheet(now: now));

class _CurrencySheet extends ConsumerStatefulWidget {
  const _CurrencySheet({required this.now});
  final Currency now;

  @override
  ConsumerState<_CurrencySheet> createState() => _CurrencySheetState();
}

class _CurrencySheetState extends ConsumerState<_CurrencySheet> {
  final _query = TextEditingController();
  final _scroll = ScrollController();

  /// The one in use, the phone's own, and the ones around Malaysia.
  late final _near = {
    widget.now,
    guessCurrency(ref),
    for (final code in ['MYR', 'IDR', 'SGD', 'THB', 'BND'])
      Currency.byCode(code)!,
  };

  @override
  void dispose() {
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _search() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() {});
  }

  Widget _row(Currency c, [String? place]) {
    final chosen = c == widget.now;
    return Semantics(
      selected: chosen,
      child: GroupedTile(
        title: c.name,
        subtitle: place == null ? c.code : '${c.code} · $place',
        value: c.symbol == c.code ? null : c.symbol,
        trailing: chosen
            ? Icon(
                Icons.check_rounded,
                size: 22,
                color: Theme.of(context).colorScheme.primary,
              )
            : const SizedBox(width: 22),
        onTap: () => Navigator.of(context).pop(c),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = MilewardColors.of(context);
    final searching = _query.text.trim().isNotEmpty;
    Widget label(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: SectionLabel(text),
    );
    final rows = searching
        ? [
            for (final (c, place) in Currency.search(_query.text))
              _row(c, place),
          ]
        : [
            label('Suggested'),
            for (final c in _near) _row(c),
            label('All currencies'),
            for (final c in Currency.all)
              if (!_near.contains(c)) _row(c),
          ];

    return GlassSheet(
      heading: Text('Currency', style: theme.textTheme.titleMedium),
      pinned: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: TextField(
          controller: _query,
          onChanged: (_) => _search(),
          autocorrect: false,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Name, code or country',
            isDense: true,
            filled: true,
            fillColor: theme.colorScheme.onSurface.withValues(alpha: 0.06),
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
              borderSide: BorderSide.none,
            ),
            enabledBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
              borderSide: BorderSide.none,
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
              borderSide: BorderSide.none,
            ),
            prefixIcon: Icon(
              Icons.search_rounded,
              size: 20,
              color: colors.secondaryLabel,
            ),
            suffixIcon: _query.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear',
                    icon: Icon(
                      Icons.cancel_rounded,
                      size: 18,
                      color: colors.secondaryLabel,
                    ),
                    onPressed: () {
                      _query.clear();
                      _search();
                    },
                  ),
          ),
        ),
      ),
      scrolls: true,
      // As tall while searching, so the drawer doesn't jump with each letter.
      child: rows.isEmpty
          ? SizedBox.expand(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 28, 16, 16),
                child: Text(
                  'No currency found for “${_query.text.trim()}”.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.secondaryLabel,
                  ),
                ),
              ),
            )
          : ListView.separated(
              controller: _scroll,
              padding: const EdgeInsets.only(bottom: 8),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              itemCount: rows.length,
              itemBuilder: (_, i) => rows[i],
              separatorBuilder: (_, i) =>
                  rows[i] is Padding || rows[i + 1] is Padding
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Divider(height: 0.5, color: colors.separator),
                    ),
            ),
    );
  }
}

/// Picks a currency for the whole app. Amounts already logged keep their
/// numbers, so that is said first when there are any.
Future<void> changeCurrency(BuildContext context, WidgetRef ref) async {
  final now = ref.read(currencyProvider);
  final next = await pickCurrency(context, now);
  if (next == null || next == now || !context.mounted) return;
  final logged = await ref.read(databaseProvider).hasAmounts();
  if (!context.mounted) return;
  if (logged) {
    final sure = await askOnGlass(
      context,
      title: 'Change to ${next.name}?',
      message:
          'Amounts you have already logged are not converted. '
          '${now.text(50)} will show as ${next.text(50)}.',
      yes: 'Change',
      no: 'Cancel',
      yesIsMain: true,
    );
    if (!sure || !context.mounted) return;
  }
  await ref.read(currencyChoiceProvider.notifier).choose(next);
}
