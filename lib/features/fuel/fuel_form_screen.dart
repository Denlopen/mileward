import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/database.dart';
import '../../../data/providers.dart';
import '../../widgets/bento.dart';
import '../../widgets/delete_section.dart';
import 'fuel_form_logic.dart';
import 'odometer_check.dart';
import 'odometer_field.dart';
import 'photo_source.dart';
import 'pump_parser.dart';
import 'receipt_parser.dart';
import 'receipt_scanner.dart';
import '../../widgets/form_group.dart';
import '../../widgets/glass_sheet.dart';
import '../../widgets/grouped.dart';
import '../../theme.dart';
import '../../design/currency.dart';
import '../../design/units.dart';
import '../more/currency.dart';
import '../more/units.dart';
import '../service/service_form_logic.dart' show validateCost;
import '../../widgets/units_scope.dart';

/// Add ([logId] null) or edit an existing fuel log.
class FuelFormScreen extends ConsumerStatefulWidget {
  const FuelFormScreen({super.key, required this.vehicleId, this.logId});
  final int vehicleId;
  final int? logId;

  @override
  ConsumerState<FuelFormScreen> createState() => _FuelFormScreenState();
}

class _FuelFormScreenState extends ConsumerState<FuelFormScreen> {
  final _formKey = GlobalKey<FormState>();

  /// The day of the record; new ones start on today, when most are logged.
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  final _odometer = TextEditingController();

  /// In litres or gallons, with the price per one of them.
  final _volume = TextEditingController();
  final _price = TextEditingController();
  final _priceFocus = FocusNode();
  final _total = TextEditingController();
  final _station = TextEditingController();
  final _notes = TextEditingController();

  FuelLog? _original;
  bool _loading = true;
  bool _saving = false;
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  /// The price of the last fill-up, which a new one starts with.
  String? _carried;
  bool _carriedTapped = false;

  /// Whether the total was typed in, so the litres follow it. Otherwise the
  /// total follows the litres.
  bool _fromTotal = false;

  /// The exact total as typed or saved; null when it is litres x price.
  double? _paid;

  /// The price and volume as shown when editing started. Left alone, the
  /// record keeps its own, which may be more exact.
  String? _priceBefore;
  String? _volumeBefore;

  Currency get _money => ref.read(currencyProvider);
  Units get _units => ref.read(unitsProvider);

  /// What the form shows for a price per litre.
  String _editPrice(double perLitre) {
    final v = _units.pricePer(perLitre);
    return _money.editPrice(
      _units.gallons
          ? double.parse(v.toStringAsFixed(_money.whole ? 0 : 3))
          : v,
    );
  }

  /// A price left alone stays valid, also after a change of currency.
  String? _checkPrice(String? raw) =>
      raw == _priceBefore ? null : validatePrice(raw, _money, _units);

  bool get _editing => widget.logId != null;

  @override
  void initState() {
    super.initState();
    _load();
    if (!_editing) _carryPrice();
  }

  /// Pump prices mostly stay the same between fill-ups.
  Future<void> _carryPrice() async {
    // Known already when coming from Home or Fuel, so nothing pops in.
    final logs =
        ref.read(fuelLogsProvider(widget.vehicleId)).value ??
        await ref.read(databaseProvider).watchFuelLogs(widget.vehicleId).first;
    final last = lastFillUp(logs);
    // A scan or the user may have been quicker.
    if (!mounted || last == null || _price.text.isNotEmpty) return;
    // Logged before the currency was changed: no use here.
    if (_money.checkLitre(last.pricePerLiter) != null) return;
    setState(() {
      _carried = _price.text = _editPrice(last.pricePerLiter);
      _workOut();
    });
  }

  /// Fills in whichever of volume and total wasn't typed.
  void _workOut() {
    final price = _money.parse(_price.text);
    final known = price != null && price > 0;
    if (_fromTotal) {
      _paid = validateCost(_total.text, _money) == null
          ? _money.parse(_total.text)
          : null;
      _volume.text = known && _paid != null
          ? _units.editVolume(_paid! / price)
          : '';
    } else {
      _paid = null;
      final volume = double.tryParse(_volume.text.trim());
      final total = known && volume != null ? volume * price : null;
      _total.text = total == null
          ? ''
          : _money.edit(_money.whole ? total.roundToDouble() : total);
    }
  }

  void _typedVolume(String _) => setState(() {
    _fromTotal = false;
    _workOut();
  });

  void _typedTotal(String raw) => setState(() {
    _fromTotal = true;
    _workOut();
    // Emptied again: back to the total following the litres.
    if (raw.trim().isEmpty) _fromTotal = false;
  });

  /// The first tap takes the whole carried price, so typing replaces it. The
  /// next one places the cursor as usual.
  void _tapPrice() {
    if (_carriedTapped || _carried == null || _price.text != _carried) return;
    _carriedTapped = true;
    _price.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _price.text.length,
    );
  }

  Future<void> _load() async {
    if (_editing) {
      final logs = await ref
          .read(databaseProvider)
          .watchFuelLogs(widget.vehicleId)
          .first;
      _original = logs.firstWhere(
        (l) => l.id == widget.logId,
        orElse: () => throw StateError('not found'),
      );
      _date = DateUtils.dateOnly(_original!.date.toLocal());
      _odometer.text = _units.fromKm(_original!.odometerKm).toString();
      _volumeBefore = _units.editVolume(_units.fromLitres(_original!.liters));
      _volume.text = _volumeBefore!;
      _priceBefore = _editPrice(_original!.pricePerLiter);
      _price.text = _priceBefore!;
      _paid = _original!.totalCost;
      _total.text = _money.edit(_paid!);
      _station.text = _original!.station ?? '';
      _notes.text = _original!.notes ?? '';
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _odometer.dispose();
    _volume.dispose();
    _price.dispose();
    _priceFocus.dispose();
    _total.dispose();
    _station.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }
    final db = ref.read(databaseProvider);
    final date = _date;
    final km = _units.readKm(_odometer.text, was: _original?.odometerKm);
    final volume = double.parse(_volume.text.trim());
    final price = _money.parse(_price.text)!;
    final totalCost = _paid ?? volume * price;
    final liters = _volume.text == _volumeBefore
        ? _original!.liters
        : _units.toLitres(volume);
    final pricePerLiter = _price.text == _priceBefore
        ? _original!.pricePerLiter
        : _units.pricePerLitre(price);
    setState(() => _saving = true);

    final same = _original?.odometerKm == km && _original?.date == date;
    if (!same &&
        !await readingIsFine(
          context,
          db,
          widget.vehicleId,
          km: km,
          date: date,
          was: _original?.odometerKm,
          fuelId: widget.logId,
        )) {
      if (mounted) setState(() => _saving = false);
      return;
    }

    if (_editing) {
      await db.updateFuelLog(
        widget.logId!,
        FuelLogsCompanion(
          id: Value(widget.logId!),
          vehicleId: Value(widget.vehicleId),
          date: Value(date),
          odometerKm: Value(km!),
          liters: Value(liters),
          pricePerLiter: Value(pricePerLiter),
          totalCost: Value(totalCost),
          station: Value(
            _station.text.trim().isEmpty ? null : _station.text.trim(),
          ),
          notes: Value(_notes.text.trim().isEmpty ? null : _notes.text.trim()),
          createdAt: Value(_original!.createdAt),
        ),
      );
    } else {
      await db.insertFuelLog(
        FuelLogsCompanion.insert(
          vehicleId: widget.vehicleId,
          date: date,
          odometerKm: km!,
          liters: liters,
          pricePerLiter: pricePerLiter,
          totalCost: totalCost,
          station: Value(
            _station.text.trim().isEmpty ? null : _station.text.trim(),
          ),
          notes: Value(_notes.text.trim().isEmpty ? null : _notes.text.trim()),
        ),
      );
    }
    if (mounted) context.pop();
  }

  Future<void> _delete() async {
    setState(() => _saving = true);
    await ref.read(databaseProvider).deleteFuelLog(widget.logId!);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final gate = formGate(
      loading: _loading,
      missing: _editing && _original == null,
      title: _editing ? 'Edit fill-up' : 'Add fill-up',
      noun: 'fill-up',
    );
    if (gate != null) return gate;

    return GlassScaffold(
      title: _editing ? 'Edit fill-up' : 'Add fill-up',
      body: FormBody(
        formKey: _formKey,
        autovalidateMode: _autovalidate,
        children: [
          // Adding only: a scan must not quietly overwrite a saved log.
          if (!_editing) ...[
            const SizedBox(height: 16),
            _ScanCard(
              key: const Key('fuel-scan-receipt'),
              scanning: _scanning,
              onTap: _scanning || _saving ? null : _scanReceipt,
            ),
          ],
          FormGroup(
            header: 'Date and odometer',
            children: [
              DateField(
                label: 'Date',
                value: _date,
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
                onChanged: (d) => setState(() => _date = d),
              ),
              OdometerField(
                controller: _odometer,
                vehicleId: widget.vehicleId,
                date: _date,
                was: _original?.odometerKm,
                fuelId: widget.logId,
                helper: 'Reading at this fill-up',
                enabled: !_scanning && !_saving,
                textInputAction: TextInputAction.next,
                validator: (raw) => validateOdometer(raw, _units),
              ),
            ],
          ),
          FormGroup(
            header: 'Amount and price',
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _volume,
                      decoration: fieldDeco(
                        _units.gallons ? 'Gallons' : 'Litres',
                        suffix: _units.volumeUnit,
                        helper: _fromTotal && _volume.text.isNotEmpty
                            ? 'From the total'
                            : 'Amount pumped',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (raw) => validateVolume(raw, _units),
                      onChanged: _typedVolume,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: ListenableBuilder(
                      listenable: _price,
                      builder: (context, _) => TextFormField(
                        controller: _price,
                        focusNode: _priceFocus,
                        decoration: fieldDeco(
                          'Price per ${_units.volumeWord}',
                          suffix: _money.symbol,
                          helper: _carried != null && _price.text == _carried
                              ? 'Same as last time'
                              : 'What you pay per ${_units.volumeWord}',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.next,
                        validator: _checkPrice,
                        onTap: _tapPrice,
                        onChanged: (_) => setState(_workOut),
                      ),
                    ),
                  ),
                ],
              ),
              TextFormField(
                controller: _total,
                decoration: fieldDeco(
                  'Total paid',
                  suffix: _money.symbol,
                  helper:
                      "Don't know the ${_units.volumeWord}s? Type this instead",
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                // Worked out rather than typed: nothing to correct here.
                validator: (raw) =>
                    _fromTotal ? validateCost(raw, _money) : null,
                onChanged: _typedTotal,
              ),
            ],
          ),
          FormGroup(
            header: 'Optional details',
            children: [
              TextFormField(
                controller: _station,
                decoration: fieldDeco(
                  'Station (optional)',
                  hint: 'Station name',
                ),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
              ),
              TextFormField(
                controller: _notes,
                decoration: fieldDeco(
                  'Notes (optional)',
                  hint: 'Added top-up, rain, etc.',
                ),
                textCapitalization: TextCapitalization.sentences,
                maxLines: 3,
              ),
            ],
          ),
          const SizedBox(height: 28),
          SaveButton(
            label: _editing ? 'Save changes' : 'Add fill-up',
            saving: _saving,
            onPressed: _save,
          ),
          if (_editing)
            DeleteSection(
              label: 'Delete fill-up',
              title: 'Delete this fill-up?',
              enabled: !_saving,
              onDelete: _delete,
            ),
        ],
      ),
    );
  }

  bool _scanning = false;

  /// 24.39 -> "24.39", 30.733 -> "30.733", 20 -> "20.00".
  static String _fmt(double v) =>
      v.toStringAsFixed(3).replaceFirst(RegExp(r'(?<=\.\d\d)0$'), '');

  /// Photo of the receipt or pump -> text on the device -> fields. Only values it
  /// gave are filled; nothing is saved until the user taps save.
  Future<void> _scanReceipt() async {
    final camera = await askPhotoSource(context);
    if (camera == null || !mounted) return;

    setState(() => _scanning = true);
    String? text;
    try {
      text = await ref.read(receiptScannerProvider).scan(camera: camera);
    } catch (e) {
      _snack('Could not read the photo: $e');
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
    if (text == null || !mounted) return;

    final r = parseFuelReceipt(text, money: _money);
    if (r.date == null) {
      if (parsePumpScreen(text, money: _money) case final pump?) {
        return _fillFromPump(pump, r.station);
      }
    }
    final filled = <String>[];
    if (r.date != null) {
      final d = r.date!;
      _date = DateUtils.dateOnly(d);
      filled.add('date');
    }
    if (r.liters != null) {
      _volume.text = _fmt(_units.fromLitres(r.liters!));
      filled.add('${_units.volumeWord}s');
    }
    if (r.pricePerLiter != null) {
      _price.text = _money.whole
          ? _money.edit(_units.pricePer(r.pricePerLiter!).roundToDouble())
          : _fmt(_units.pricePer(r.pricePerLiter!));
      filled.add('price');
    }
    if (r.station != null && _station.text.trim().isEmpty) {
      _station.text = r.station!;
      filled.add('station');
    }
    if (r.liters != null) _fromTotal = false;
    if (r.liters != null || r.pricePerLiter != null) _workOut();
    // As printed: litres x price can be a sen out.
    if (r.hasAmounts) {
      _paid = r.total;
      _total.text = _money.edit(r.total!);
    }
    setState(() {});

    if (filled.isEmpty) {
      _snack("Couldn't find fuel details in that photo.");
    } else {
      final list = filled.length == 1
          ? filled.single
          : '${filled.sublist(0, filled.length - 1).join(', ')} and '
                '${filled.last}';
      _snack(
        'Filled $list from the receipt. Check them, then add the '
        'odometer reading.',
      );
    }
  }

  /// The litres from the pump, then the price the owner says they paid: with a
  /// subsidy it isn't the one on the pump.
  Future<void> _fillFromPump(PumpScreen pump, String? station) async {
    final liters = pump.liters;
    if (liters == null) {
      _snack("Couldn't read the ${_units.volumeWord}s on the pump. Type them.");
      return;
    }
    setState(() {
      _volume.text = _fmt(_units.fromLitres(liters));
      if (_station.text.trim().isEmpty) _station.text = station ?? '';
      _fromTotal = false;
      _workOut();
    });

    final price = pump.pricePerLiter;
    if (price != null) {
      final shown = _editPrice(price);
      final last = _carried;
      final picked = shown == last
          ? shown
          : await _askPrice(shown: shown, last: last);
      if (!mounted) return;
      if (picked != null) {
        setState(() {
          _price.text = picked;
          _workOut();
          // As shown: litres x price can be a sen out.
          if (picked == shown && pump.total != null) {
            _paid = pump.total;
            _total.text = _money.edit(pump.total!);
          }
        });
        if (picked.isEmpty) _priceFocus.requestFocus();
      }
    }
    _snack(
      pump.workedOut
          ? "Couldn't read the ${_units.volumeWord}s, so they are worked out "
                'from the total and price on the pump. Check them.'
          : 'Filled ${_units.volumeWord}s from the pump. Check the numbers, '
                'then add the odometer reading.',
    );
  }

  /// The price paid as the form shows it, empty to type another, or null when
  /// closed.
  Future<String?> _askPrice({required String shown, String? last}) {
    String text(String price) =>
        '${_money.symbol} $price per ${_units.volumeWord}';
    return showGlassSheet<String>(
      context,
      builder: (sheet) {
        final theme = Theme.of(sheet);
        void pick(String price) => Navigator.of(sheet).pop(price);
        return GlassSheet(
          heading: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Which price did you pay?',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'With a subsidy, the pump can show more than you pay.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          child: GroupedList(
            children: [
              GroupedTile(
                icon: Icons.local_gas_station_outlined,
                title: text(shown),
                subtitle: 'Shown on the pump',
                onTap: () => pick(shown),
              ),
              if (last != null)
                GroupedTile(
                  icon: Icons.history,
                  title: text(last),
                  subtitle: 'Same as last time',
                  onTap: () => pick(last),
                ),
              GroupedTile(
                icon: Icons.edit_outlined,
                title: 'Another price',
                subtitle: 'Type it in',
                onTap: () => pick(''),
              ),
            ],
          ),
        );
      },
    );
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}

/// Scan a receipt or pump: a pastel card at the top of a new fill-up.
class _ScanCard extends StatelessWidget {
  const _ScanCard({super.key, required this.scanning, required this.onTap});

  final bool scanning;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: scanning ? 'Reading photo' : 'Scan a receipt or pump',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: scheme.primaryContainer,
        shape: kCardShape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: scanning
                      ? Padding(
                          padding: const EdgeInsets.all(11),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: scheme.onPrimary,
                          ),
                        )
                      : Icon(
                          Icons.document_scanner_outlined,
                          size: 22,
                          color: scheme.onPrimary,
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        scanning ? 'Reading photo…' : 'Scan a receipt or pump',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Fills ${unitsOf(context).volumeWord}s, price and '
                        'total. Read on this phone.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                // In line with the icons in the rows below.
                RowIcon(
                  Icons.chevron_right,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
