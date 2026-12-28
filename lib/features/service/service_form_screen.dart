import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/database.dart';
import '../../../data/providers.dart';
import '../../data/vehicle_kind.dart';
import '../fuel/odometer_check.dart';
import '../fuel/odometer_field.dart';
import 'due_km_field.dart';
import 'service_due.dart';
import 'service_form_logic.dart';
import '../../widgets/bento.dart';
import '../../widgets/delete_section.dart';
import '../../design/currency.dart';
import '../more/currency.dart';
import '../more/units.dart';
import '../../design/units.dart';
import '../../widgets/form_group.dart';
import '../../design/dates.dart';

/// Add ([logId] null) or edit an existing service visit.
class ServiceFormScreen extends ConsumerStatefulWidget {
  const ServiceFormScreen({
    super.key,
    required this.vehicleId,
    this.logId,
    this.type,
    this.dueOnly = false,
  });
  final int vehicleId;
  final int? logId;

  /// The type a new visit starts on.
  final String? type;

  /// Shows only when the next one is due, for the visit [logId].
  final bool dueOnly;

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
  final _nextKm = TextEditingController();
  DateTime? _nextDate;
  List<ServiceVisit> _visits = const [];
  late String _picked = widget.type?.isNotEmpty ?? false
      ? widget.type!
      : ServiceVisitType.general;

  /// "Other" is picked: the type is what is typed in [_ownName].
  bool _other = false;
  final _ownName = TextEditingController();

  String get _type =>
      _other ? typeNamed(_ownName.text, ownTypes(_visits)) : _picked;
  VehicleKind _kind = VehicleKind.car;
  String? _fuel;

  int _carKm = 0;

  /// The highest of the car's other logged readings, and of those from today.
  int _othersKm = 0;
  int _todayKm = 0;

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
    final db = ref.read(databaseProvider);
    final (vehicle, visits, others) = await (
      db.vehicleById(widget.vehicleId),
      db.watchServiceVisits(widget.vehicleId).first,
      db.readings(widget.vehicleId, exceptVisit: widget.logId),
    ).wait;
    _kind = VehicleKind.of(vehicle?.vehicleType);
    _fuel = vehicle?.fuelType;
    _carKm = vehicle?.odometerKm ?? 0;
    _visits = visits;
    for (final r in others) {
      _othersKm = math.max(_othersKm, r.km);
      if (DateUtils.isSameDay(r.date.toLocal(), DateTime.now())) {
        _todayKm = math.max(_todayKm, r.km);
      }
    }
    if (_editing) {
      _original = _visits.firstWhere(
        (v) => v.id == widget.logId,
        orElse: () => throw StateError('not found'),
      );
      _date = DateUtils.dateOnly(_original!.date.toLocal());
      final km = _original!.odometerKm;
      _odometer.text = km == null ? '' : '${_units.fromKm(km)}';
      _cost.text = _shown(_original!.cost);
      _discount.text = _shown(_original!.discount);
      _picked = _original!.type ?? ServiceVisitType.general;
      _notes.text = _original!.notes ?? '';
      final next = _original!.nextDueKm;
      _nextKm.text = next == null ? '' : '${_units.fromKm(next)}';
      _nextDate = _original!.nextDueDate?.toLocal();
    }
    if (mounted) setState(() => _loading = false);
  }

  int? get _typedKm =>
      _units.readKm(_odometer.text, was: _original?.odometerKm);

  /// Whether the reading and its day are as they were saved. By the day: an
  /// older record can carry a time too.
  bool get _sameReading =>
      _original != null &&
      _original!.odometerKm == _typedKm &&
      DateUtils.isSameDay(_original!.date.toLocal(), _date);

  /// A reading taken today is the car's own, even below the one it had.
  bool get _setsCar =>
      _typedKm != null &&
      !_sameReading &&
      DateUtils.isSameDay(_date, DateTime.now());

  /// What the car will read once this is saved, which Home counts from.
  int get _carAfter {
    final km = _typedKm ?? 0;
    if (_sameReading) return _carKm;
    if (_setsCar) return math.max(km, _todayKm);
    // The car had its figure from this visit, so it follows the correction.
    if (_original != null && _original!.odometerKm == _carKm) {
      final left = math.max(km, _othersKm);
      return left == 0 ? _carKm : left;
    }
    return math.max(km, _carKm);
  }

  @override
  void dispose() {
    _odometer.dispose();
    _cost.dispose();
    _discount.dispose();
    _notes.dispose();
    _ownName.dispose();
    _nextKm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }
    final db = ref.read(databaseProvider);
    final date = _date;
    final km = _typedKm;
    final cost = _money.parse(_cost.text);
    final discount = _money.parse(_discount.text);
    final nextKm = _units.readKm(_nextKm.text, was: _original?.nextDueKm);
    setState(() => _saving = true);

    final carKm = _setsCar ? _carAfter : null;
    if (!_sameReading &&
        !await readingIsFine(
          context,
          db,
          widget.vehicleId,
          km: km,
          date: date,
          was: _original?.odometerKm,
          visitId: widget.logId,
          effect: carKm != null && carKm < _carKm
              ? 'Saving sets the ${_kind.noun} to ${_units.distance(carKm)}.'
              : null,
        )) {
      if (mounted) setState(() => _saving = false);
      return;
    }

    await db.transaction(() async {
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
            notes: Value(
              _notes.text.trim().isEmpty ? null : _notes.text.trim(),
            ),
            createdAt: Value(_original!.createdAt),
            nextDueKm: Value(nextKm),
            nextDueDate: Value(_nextDate),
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
            notes: Value(
              _notes.text.trim().isEmpty ? null : _notes.text.trim(),
            ),
            nextDueKm: Value(nextKm),
            nextDueDate: Value(_nextDate),
          ),
        );
      }
      if (carKm != null) {
        await db.updateVehicle(
          widget.vehicleId,
          VehiclesCompanion(
            odometerKm: Value(carKm),
            odometerUpdatedAt: Value(DateTime.now()),
          ),
        );
      }
    });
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
    if (widget.dueOnly) return _dueForm(_original!);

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
              OdometerField(
                controller: _odometer,
                vehicleId: widget.vehicleId,
                date: _date,
                was: _original?.odometerKm,
                visitId: widget.logId,
                label: 'Odometer (optional)',
                helper: 'Reading at this visit',
                enabled: !_saving,
                textInputAction: TextInputAction.next,
                validator: _units.checkOdometer,
              ),
            ],
          ),
          FormGroup(
            header: 'Type',
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    // A type saved earlier stays on offer.
                    for (final t in {
                      ..._kind.servicesFor(_fuel),
                      ...ownTypes(_visits),
                      _picked,
                    })
                      ChoiceChip(
                        label: Text(serviceVisitTypeLabel(t)),
                        selected: !_other && _picked == t,
                        onSelected: (_) => setState(() {
                          _picked = t;
                          _other = false;
                        }),
                      ),
                    ChoiceChip(
                      label: const Text('Other'),
                      selected: _other,
                      onSelected: (_) => setState(() => _other = true),
                    ),
                  ],
                ),
              ),
              if (_other)
                TextFormField(
                  controller: _ownName,
                  autofocus: true,
                  decoration: fieldDeco(
                    'Your own type',
                    hint: 'Power steering',
                    helper: 'Offered again on the next visit',
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(kTypeNameMax),
                  ],
                  validator: (raw) =>
                      (raw ?? '').trim().isEmpty ? 'Enter what was done' : null,
                ),
            ],
          ),
          _dueGroup(),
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
                        'Discount',
                        suffix: _money.symbol,
                        helper: 'Optional',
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

  /// Only the due point, headed by the service it is for.
  Widget _dueForm(ServiceVisit visit) {
    final km = visit.odometerKm;
    final at = km == null ? '' : ' at ${_units.distance(km)}';
    return GlassScaffold(
      title: 'Next ${inSentence(visitTitle(visit))}',
      body: FormBody(
        formKey: _formKey,
        autovalidateMode: _autovalidate,
        children: [
          _dueGroup(lead: 'Last done ${fmtDate.format(_date)}$at. '),
          const SizedBox(height: 28),
          SaveButton(label: 'Save due date', saving: _saving, onPressed: _save),
        ],
      ),
    );
  }

  Widget _dueGroup({String lead = ''}) {
    return ListenableBuilder(
      listenable: Listenable.merge([_odometer, _nextKm, _ownName]),
      builder: (context, _) => FormGroup(
        header: 'Next one due',
        footer:
            '${lead}Copy it from the workshop sticker. Home counts down '
            'to whichever comes first.',
        children: [
          DueKmField(
            controller: _nextKm,
            label: 'Odometer when due (optional)',
            units: _units,
            readings: _odometer,
            at: () => _units.readKm(_odometer.text),
            now: () => _carAfter,
            textInputAction: TextInputAction.next,
            validator: _checkNext,
          ),
          DateField(
            label: 'Due date',
            value: _nextDate,
            firstDate: DateTime(2000),
            lastDate: DateTime(DateTime.now().year + 15),
            onChanged: (d) => setState(() => _nextDate = d),
            onCleared: () => setState(() => _nextDate = null),
          ),
          // Left out when there is nothing to offer: an empty row would
          // still get a divider.
          if (lastGap(_type, _visits, except: widget.logId) case final gap?)
            ?_sameAsLast(gap),
        ],
      ),
    );
  }

  /// Also speaks for the due date, which has no line of its own.
  String? _checkNext(String? raw) =>
      _units.checkOdometer(raw) ??
      checkDue(
        km: _units.readKm(_odometer.text),
        date: _date,
        nextKm: _units.readKm(raw),
        nextDate: _nextDate,
      ) ??
      (widget.dueOnly ? _checkCounts(_units.readKm(raw)) : null);

  /// Here to set a due point, so it must be one Home can count down to.
  String? _checkCounts(int? nextKm) {
    if (_nextDate != null) return null;
    if (nextKm == null) return 'Enter a reading or pick a date';
    return _carKm == 0
        ? 'Pick a date too: this ${_kind.noun} has no odometer reading yet'
        : null;
  }

  /// Offers the gap set last time, while nothing is filled in. The distance
  /// needs this visit's reading to count from.
  Widget? _sameAsLast(DueGap gap) {
    final at = _units.readKm(_odometer.text);
    final km = at == null ? null : gap.km;
    final months = gap.months, days = gap.days;
    final dated = months != null || days != null;
    if (_nextKm.text.isNotEmpty ||
        _nextDate != null ||
        (km == null && !dated)) {
      return null;
    }
    final parts = [
      if (km != null) _units.distance(km),
      if (months != null) months == 1 ? '1 month' : '$months months',
      if (days != null) days == 1 ? '1 day' : '$days days',
    ];
    return Align(
      alignment: Alignment.centerLeft,
      child: ActionChip(
        label: Text('Same as last time: ${parts.join(' or ')}'),
        onPressed: () => setState(() {
          if (km != null) _nextKm.text = '${_units.fromKm(at! + km)}';
          if (months != null) _nextDate = addMonths(_date, months);
          if (days != null) {
            _nextDate = DateTime(_date.year, _date.month, _date.day + days);
          }
        }),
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
