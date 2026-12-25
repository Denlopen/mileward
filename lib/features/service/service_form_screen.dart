import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/database.dart';
import '../../../data/providers.dart';
import '../../data/vehicle_kind.dart';
import '../fuel/odometer_check.dart';
import 'service_form_logic.dart';
import '../../widgets/bento.dart';
import '../../widgets/delete_section.dart';
import '../../design/currency.dart';
import '../more/currency.dart';
import '../more/units.dart';
import '../../design/units.dart';
import '../../widgets/form_group.dart';

/// Add ([logId] null) or edit an existing service visit.
class ServiceFormScreen extends ConsumerStatefulWidget {
  const ServiceFormScreen({super.key, required this.vehicleId, this.logId});
  final int vehicleId;
  final int? logId;

  @override
  ConsumerState<ServiceFormScreen> createState() => _ServiceFormScreenState();
}

class _ServiceFormScreenState extends ConsumerState<ServiceFormScreen> {
  final _formKey = GlobalKey<FormState>();

  /// The day of the record; new ones start on today, when most are logged.
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  final _odometer = TextEditingController();
  final _cost = TextEditingController();
  final _discount = TextEditingController();
  final _notes = TextEditingController();
  String _type = ServiceVisitType.general;
  VehicleKind _kind = VehicleKind.car;

  ServiceVisit? _original;
  bool _loading = true;
  bool _saving = false;
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  bool get _editing => widget.logId != null;

  Currency get _money => ref.read(currencyProvider);
  Units get _units => ref.read(unitsProvider);
  String _shown(double? v) => v == null ? '' : _money.edit(v);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final vehicle = await ref
        .read(databaseProvider)
        .vehicleById(widget.vehicleId);
    _kind = VehicleKind.of(vehicle?.vehicleType);
    if (_editing) {
      final visits = await ref
          .read(databaseProvider)
          .watchServiceVisits(widget.vehicleId)
          .first;
      _original = visits.firstWhere(
        (v) => v.id == widget.logId,
        orElse: () => throw StateError('not found'),
      );
      _date = DateUtils.dateOnly(_original!.date.toLocal());
      final km = _original!.odometerKm;
      _odometer.text = km == null ? '' : '${_units.fromKm(km)}';
      _cost.text = _shown(_original!.cost);
      _discount.text = _shown(_original!.discount);
      _type = _original!.type ?? ServiceVisitType.general;
      _notes.text = _original!.notes ?? '';
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _odometer.dispose();
    _cost.dispose();
    _discount.dispose();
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
    final cost = _money.parse(_cost.text);
    final discount = _money.parse(_discount.text);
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
          visitId: widget.logId,
        )) {
      if (mounted) setState(() => _saving = false);
      return;
    }

    if (_editing) {
      await db.updateServiceVisit(
        widget.logId!,
        ServiceVisitsCompanion(
          id: Value(widget.logId!),
          vehicleId: Value(widget.vehicleId),
          date: Value(date),
          odometerKm: Value(km),
          type: Value(_type),
          cost: Value(cost),
          discount: Value(discount),
          notes: Value(_notes.text.trim().isEmpty ? null : _notes.text.trim()),
          createdAt: Value(_original!.createdAt),
        ),
      );
    } else {
      await db.insertServiceVisit(
        ServiceVisitsCompanion.insert(
          vehicleId: widget.vehicleId,
          date: date,
          odometerKm: Value(km),
          type: Value(_type),
          cost: Value(cost),
          discount: Value(discount),
          notes: Value(_notes.text.trim().isEmpty ? null : _notes.text.trim()),
        ),
      );
    }
    if (mounted) context.pop();
  }

  Future<void> _delete() async {
    setState(() => _saving = true);
    await ref.read(databaseProvider).deleteServiceVisit(widget.logId!);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final gate = formGate(
      loading: _loading,
      missing: _editing && _original == null,
      title: _editing ? 'Edit service visit' : 'Add service visit',
      noun: 'visit',
    );
    if (gate != null) return gate;

    return GlassScaffold(
      title: _editing ? 'Edit service visit' : 'Add service visit',
      body: FormBody(
        formKey: _formKey,
        autovalidateMode: _autovalidate,
        children: [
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
              TextFormField(
                controller: _odometer,
                decoration: fieldDeco(
                  'Odometer (optional)',
                  suffix: _units.distanceUnit,
                  helper: 'Reading at this visit',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textInputAction: TextInputAction.next,
                validator: _units.checkOdometer,
              ),
            ],
          ),
          FormGroup(
            header: 'Type',
            footer: 'Oil change and General restart the service countdown.',
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    // A type saved earlier stays on offer.
                    for (final t in {..._kind.services, _type})
                      ChoiceChip(
                        label: Text(serviceVisitTypeLabel(t)),
                        selected: _type == t,
                        onSelected: (_) => setState(() => _type = t),
                      ),
                  ],
                ),
              ),
            ],
          ),
          FormGroup(
            header: 'Cost and discount',
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _cost,
                      decoration: fieldDeco(
                        'Cost (optional)',
                        suffix: _money.symbol,
                        helper: 'Total before discount',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (raw) => validateCost(raw, _money),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _discount,
                      decoration: fieldDeco(
                        'Discount (optional)',
                        suffix: _money.symbol,
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (raw) =>
                          validateDiscount(raw, _money, costRaw: _cost.text),
                    ),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      'Net cost: $_netCostDisplay',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          FormGroup(
            header: 'Optional details',
            children: [
              TextFormField(
                controller: _notes,
                decoration: fieldDeco(
                  'Notes (optional)',
                  hint: 'Details, shop, etc.',
                ),
                textCapitalization: TextCapitalization.sentences,
                maxLines: 3,
              ),
            ],
          ),
          const SizedBox(height: 28),
          SaveButton(
            label: _editing ? 'Save changes' : 'Add service visit',
            saving: _saving,
            onPressed: _save,
          ),
          if (_editing)
            DeleteSection(
              label: 'Delete service visit',
              title: 'Delete this service visit?',
              enabled: !_saving,
              onDelete: _delete,
            ),
        ],
      ),
    );
  }

  String get _netCostDisplay {
    final cost = _money.parse(_cost.text);
    final discount = _money.parse(_discount.text);
    final net = computeNetCost(cost, discount);
    return net == null ? '—' : _money.text(net);
  }
}
