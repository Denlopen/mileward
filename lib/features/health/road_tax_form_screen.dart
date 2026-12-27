import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/vehicle_kind.dart';
import '../../design/currency.dart';
import '../more/currency.dart';
import '../service/service_form_logic.dart' show validateCost;
import '../../design/dates.dart';
import '../../widgets/bento.dart';
import '../../widgets/confirm_save.dart';
import '../../widgets/delete_section.dart';
import 'cover_logic.dart';
import '../../widgets/form_group.dart';

/// Display label for a [RoadTaxType] value.
String roadTaxTypeLabel(String t) {
  switch (t) {
    case RoadTaxType.privateVehicle:
      return 'Private vehicle';
    case RoadTaxType.commercialVehicle:
      return 'Commercial vehicle';
    case RoadTaxType.motorcycle:
      return 'Motorcycle';
    default:
      return t;
  }
}

/// Add a road tax ([roadTaxId] null) or edit an existing one.
class RoadTaxFormScreen extends ConsumerStatefulWidget {
  const RoadTaxFormScreen({
    super.key,
    this.roadTaxId,
    required this.vehicleId,
    this.renew = false,
  });
  final int? roadTaxId;
  final int vehicleId;

  /// Start from the current road tax: same type, a year on.
  final bool renew;

  @override
  ConsumerState<RoadTaxFormScreen> createState() => _RoadTaxFormScreenState();
}

class _RoadTaxFormScreenState extends ConsumerState<RoadTaxFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _receiptNumber = TextEditingController();
  final _notes = TextEditingController();
  final _amount = TextEditingController();

  String _roadTaxType = RoadTaxType.privateVehicle;
  late DateTime _expiryDate;
  RoadTax? _original;
  bool _loading = true;
  bool _saving = false;
  bool _editing = false;

  String get _title => _editing
      ? 'Edit road tax'
      : (widget.renew ? 'Renew road tax' : 'Add road tax');

  Currency get _money => ref.read(currencyProvider);

  @override
  void initState() {
    super.initState();
    _editing = widget.roadTaxId != null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _expiryDate = addMonths(today, 12);
    _load();
  }

  Future<void> _load() async {
    if (!_editing) {
      final vehicle = await ref
          .read(databaseProvider)
          .vehicleById(widget.vehicleId);
      _roadTaxType = VehicleKind.of(vehicle?.vehicleType).roadTax;
    }
    if (_editing) {
      final r = await ref.read(databaseProvider).roadTaxById(widget.roadTaxId!);
      if (r != null) {
        _original = r;
        _receiptNumber.text = r.receiptNumber ?? '';
        _notes.text = r.notes ?? '';
        _amount.text = r.amount == null ? '' : _money.edit(r.amount!);
        _roadTaxType = r.roadTaxType;
        _expiryDate = r.expiryDate;
      }
    } else if (widget.renew) {
      final all = await ref
          .read(databaseProvider)
          .watchRoadTaxes(widget.vehicleId)
          .first;
      final c = currentRoadTax(all);
      if (c != null) {
        _roadTaxType = c.roadTaxType;
        _expiryDate = renewalTerm(c.expiryDate, DateTime.now()).expiry;
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _receiptNumber.dispose();
    _notes.dispose();
    _amount.dispose();
    super.dispose();
  }

  /// Trimmed text, or null when empty.
  static String? _opt(TextEditingController c) {
    final t = c.text.trim();
    return t.isEmpty ? null : t;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    // Past expiry dates are allowed: logging last year's road tax keeps
    // the cost history complete, and Health already flags it as expired.
    final db = ref.read(databaseProvider);
    setState(() => _saving = true);

    if (!_editing) {
      final rows = await db.watchRoadTaxes(widget.vehicleId).first;
      final twin = sameTerm(_expiryDate, [for (final r in rows) r.expiryDate]);
      if (twin != null) {
        if (!mounted) return;
        final anyway = await confirmSave(
          context,
          title: 'Already logged?',
          message:
              'This vehicle has road tax ending ${fmtDate.format(twin)}. Saving '
              'another counts both in your spending.',
        );
        if (!anyway) {
          if (mounted) setState(() => _saving = false);
          return;
        }
      }
    }

    if (_editing && _original != null) {
      await db.updateRoadTax(
        _original!.id,
        RoadTaxCompanion(
          roadTaxType: Value(_roadTaxType),
          expiryDate: Value(_expiryDate),
          receiptNumber: Value(_opt(_receiptNumber)),
          notes: Value(_opt(_notes)),
          amount: Value(_money.parse(_amount.text)),
        ),
      );
    } else {
      await db.insertRoadTax(
        RoadTaxCompanion.insert(
          vehicleId: widget.vehicleId,
          roadTaxType: _roadTaxType,
          expiryDate: _expiryDate,
          receiptNumber: Value(_opt(_receiptNumber)),
          notes: Value(_opt(_notes)),
          amount: Value(_money.parse(_amount.text)),
        ),
      );
    }
    if (mounted) context.pop();
  }

  Future<void> _delete() async {
    await ref.read(databaseProvider).deleteRoadTax(widget.roadTaxId!);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final gate = formGate(
      loading: _loading,
      missing: _editing && _original == null,
      title: _title,
      noun: 'road tax',
    );
    if (gate != null) return gate;

    return GlassScaffold(
      title: _title,
      body: FormBody(
        formKey: _formKey,
        children: [
          if (!_editing)
            FormGroup(
              children: [
                Material(
                  type: MaterialType.transparency,
                  child: ListTile(
                    key: const Key('road-tax-with-insurance'),
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Insurance too?'),
                    subtitle: const Text('Log both in one form'),
                    trailing: const RowIcon(Icons.chevron_right_rounded),
                    onTap: _saving
                        ? null
                        : () => context.pushReplacement(
                            '/insurance/new?vehicle=${widget.vehicleId}&both=1'
                            '${widget.renew ? '&renew=1' : ''}',
                          ),
                  ),
                ),
              ],
            ),
          FormGroup(
            header: 'Road tax type',
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in RoadTaxType.all)
                    ChoiceChip(
                      label: Text(roadTaxTypeLabel(t)),
                      selected: _roadTaxType == t,
                      onSelected: (_) => setState(() => _roadTaxType = t),
                    ),
                ],
              ),
            ],
          ),
          FormGroup(
            header: 'Expiry date',
            children: [
              DateField(
                label: 'Expiry date',
                value: _expiryDate,
                firstDate: DateTime(2000),
                lastDate: DateTime(2040),
                onChanged: (d) => setState(() => _expiryDate = d),
              ),
              TextFormField(
                key: const Key('road-tax-receipt'),
                controller: _receiptNumber,
                decoration: fieldDeco(
                  'Receipt number (optional)',
                  hint: 'RT-2026-001234',
                ),
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.next,
              ),
              TextFormField(
                key: const Key('road-tax-amount'),
                controller: _amount,
                decoration: fieldDeco(
                  'Amount paid (optional)',
                  suffix: _money.symbol,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (raw) => validateCost(raw, _money),
                textInputAction: TextInputAction.next,
              ),
              TextFormField(
                key: const Key('road-tax-notes'),
                controller: _notes,
                decoration: fieldDeco('Notes (optional)'),
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
              ),
            ],
          ),
          const SizedBox(height: 28),
          SaveButton(
            key: const Key('road-tax-save'),
            label: _editing ? 'Save changes' : _title,
            saving: _saving,
            onPressed: _save,
          ),
          if (_editing)
            DeleteSection(
              label: 'Delete road tax',
              title: 'Delete this road tax?',
              enabled: !_saving,
              onDelete: _delete,
            ),
        ],
      ),
    );
  }
}
