import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/database.dart';
import '../../../data/providers.dart';
import '../../data/vehicle_kind.dart';
import '../fuel/odometer_check.dart';
import '../fuel/odometer_field.dart';
import '../vehicles/vehicle_form_logic.dart';
import '../more/units.dart';
import '../../design/units.dart';
import '../../theme.dart';
import '../../widgets/bento.dart';
import '../../widgets/delete_section.dart';
import '../../widgets/form_group.dart';
import 'tyre_form_logic.dart';

/// Add tyres ([tyreId] null) or edit one.
///
/// Adding: pick one or more wheels (or a pair, or all four) and save one
/// tyre per wheel; details can be copied from a tyre already on the car.
/// A tyre added to a wheel that has one replaces it on the fitting date,
/// unless it is the older of the two (see [fitTyre]).
class TyreFormScreen extends ConsumerStatefulWidget {
  const TyreFormScreen({
    super.key,
    this.tyreId,
    required this.vehicleId,
    this.wheels = const [],
  });
  final int? tyreId;
  final int vehicleId;

  /// The wheels to start with when adding; none picks [firstOpenWheel].
  final List<String> wheels;

  @override
  ConsumerState<TyreFormScreen> createState() => _TyreFormScreenState();
}

class _TyreFormScreenState extends ConsumerState<TyreFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _brand = TextEditingController();
  final _model = TextEditingController();
  final _size = TextEditingController();
  final _odometer = TextEditingController();

  /// Editing: the one wheel. Adding: every chosen wheel.
  String? _position = WheelPosition.frontLeft;
  final Set<String> _wheels = {};

  /// Most tyres are logged the day they're fitted.
  DateTime _fittingDate = DateUtils.dateOnly(DateTime.now());
  DateTime? _replacementDate;
  Tyre? _original;
  VehicleKind _kind = VehicleKind.car;

  /// The car's tyres, without the one being edited.
  List<Tyre> _carTyres = const [];
  TyreSpec? _copied;
  bool _loading = true;
  bool _saving = false;
  bool _wheelError = false;

  bool get _editing => widget.tyreId != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = ref.read(databaseProvider);
    final vehicle = await db.vehicleById(widget.vehicleId);
    _kind = VehicleKind.of(vehicle?.vehicleType);
    if (_editing) {
      final tyre = await db.tyreById(widget.tyreId!);
      if (tyre != null) {
        _original = tyre;
        _brand.text = tyre.brand;
        _model.text = tyre.model ?? '';
        _size.text = tyre.size ?? '';
        final km = tyre.odometerKm;
        _odometer.text = km == null ? '' : '${_units.fromKm(km)}';
        _position = tyre.wheelPosition;
        _fittingDate = tyre.fittingDate;
        _replacementDate = tyre.replacementDate;
        _carTyres = [
          for (final t in await db.watchTyres(tyre.vehicleId).first)
            if (t.id != tyre.id) t,
        ];
      }
    } else {
      _carTyres = await db.watchTyres(widget.vehicleId).first;
      final asked = widget.wheels.where(_kind.wheels.contains);
      _wheels.addAll(
        asked.isEmpty ? [firstOpenWheel(_carTyres, _kind.wheels)] : asked,
      );
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    for (final c in [_brand, _model, _size, _odometer]) {
      c.dispose();
    }
    super.dispose();
  }

  void _copy(TyreSpec spec) => setState(() {
    _copied = spec;
    _brand.text = spec.brand;
    _model.text = spec.model ?? '';
    _size.text = spec.size ?? '';
  });

  void _pick(Iterable<String> wheels) => setState(() {
    _wheels
      ..clear()
      ..addAll(wheels);
    _wheelError = false;
  });

  Units get _units => ref.read(unitsProvider);
  int? get _odometerValue =>
      _units.readKm(_odometer.text, was: _original?.odometerKm);

  String? get _modelValue =>
      _model.text.trim().isEmpty ? null : _model.text.trim();

  String? get _sizeValue =>
      _size.text.trim().isEmpty ? null : _size.text.trim();

  ({List<Tyre> off, DateTime? replaced}) _fit(String wheel) =>
      fitTyre(wheel, _fittingDate, _carTyres, replaced: _replacementDate);

  ({List<Tyre> swap, List<Tyre> off, DateTime? replaced}) get _move => moveTyre(
    _original!,
    _position,
    _fittingDate,
    _carTyres,
    replaced: _replacementDate,
  );

  /// What saving an edited tyre does to the one on the chosen wheel.
  String? get _moveNote {
    final move = _move;
    final name = wheelLabel(_position, short: true);
    if (move.swap.isNotEmpty) {
      return 'Swaps with the tyre on $name, which moves to '
          '${wheelLabel(_original!.wheelPosition, short: true)}.';
    }
    if (move.off.isNotEmpty) {
      return 'Replaces the tyre on $name. '
          'It moves to Past on the fitting date.';
    }
    if (_replacementDate == null && move.replaced != null) {
      return '$name had a newer tyre after this date, '
          'so this one goes to Past.';
    }
    return null;
  }

  /// What saving does to the tyres already on the chosen wheels.
  String? get _wheelNote {
    if (_replacementDate != null) return null;
    final off = <String>[];
    final past = <String>[];
    for (final p in _kind.wheels) {
      if (!_wheels.contains(p)) continue;
      final fit = _fit(p);
      final name = wheelLabel(p, short: true);
      if (fit.replaced != null) past.add(name);
      if (fit.off.isNotEmpty) off.add(name);
    }
    final notes = [
      if (off.isNotEmpty)
        'Replaces the tyre on ${off.join(', ')}. '
            'It moves to Past on the fitting date.',
      if (past.isNotEmpty)
        '${past.join(', ')} had a newer tyre after this date, '
            'so this one goes to Past.',
    ];
    return notes.isEmpty ? null : notes.join(' ');
  }

  Future<void> _save() async {
    final fieldsOk = _formKey.currentState!.validate();
    if (!_editing && _wheels.isEmpty) {
      setState(() => _wheelError = true);
      return;
    }
    if (!fieldsOk) return;
    if (_replacementDate?.isBefore(_fittingDate) ?? false) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Replacement date must be after fitting date.'),
        ),
      );
      return;
    }

    final db = ref.read(databaseProvider);
    setState(() => _saving = true);

    final km = _odometerValue;
    final same =
        _original?.odometerKm == km && _original?.fittingDate == _fittingDate;
    if (!same &&
        !await readingIsFine(
          context,
          db,
          widget.vehicleId,
          km: km,
          date: _fittingDate,
          was: _original?.odometerKm,
          tyreId: widget.tyreId,
        )) {
      if (mounted) setState(() => _saving = false);
      return;
    }

    if (_editing) {
      final move = _move;
      await db.transaction(() async {
        for (final other in move.swap) {
          await db.updateTyre(
            other.id,
            TyresCompanion(wheelPosition: Value(_original!.wheelPosition)),
          );
        }
        for (final other in move.off) {
          await db.updateTyre(
            other.id,
            TyresCompanion(replacementDate: Value(_fittingDate)),
          );
        }
        await db.updateTyre(
          _original!.id,
          TyresCompanion(
            wheelPosition: Value(_position),
            brand: Value(_brand.text.trim()),
            model: Value(_modelValue),
            size: Value(_sizeValue),
            fittingDate: Value(_fittingDate),
            odometerKm: Value(_odometerValue),
            replacementDate: Value(move.replaced),
          ),
        );
      });
      if (mounted) context.pop();
      return;
    }

    final wheels = [
      for (final p in _kind.wheels)
        if (_wheels.contains(p)) p,
    ];
    await db.transaction(() async {
      for (final wheel in wheels) {
        final fit = _fit(wheel);
        // The tyres coming off that wheel move to Past.
        for (final old in fit.off) {
          await db.updateTyre(
            old.id,
            TyresCompanion(replacementDate: Value(_fittingDate)),
          );
        }
        await db.insertTyre(
          TyresCompanion.insert(
            vehicleId: widget.vehicleId,
            wheelPosition: Value(wheel),
            brand: _brand.text.trim(),
            model: Value(_modelValue),
            size: Value(_sizeValue),
            fittingDate: _fittingDate,
            odometerKm: Value(_odometerValue),
            replacementDate: Value(fit.replaced),
          ),
        );
      }
    });
    if (mounted) context.pop();
  }

  Future<void> _delete() async {
    final db = ref.read(databaseProvider);
    final back = comesBack(_original!, _carTyres);
    await db.transaction(() async {
      await db.deleteTyre(_original!.id);
      if (back != null) {
        await db.updateTyre(
          back.id,
          const TyresCompanion(replacementDate: Value(null)),
        );
      }
    });
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final gate = formGate(
      loading: _loading,
      missing: _editing && _original == null,
      title: _editing ? 'Edit tyre' : 'Add tyre',
      noun: 'tyre',
    );
    if (gate != null) return gate;

    final copyOptions = _editing
        ? const <TyreSpec>[]
        : tyreCopyOptions(_carTyres);
    final count = _wheels.length;
    final back = _editing ? comesBack(_original!, _carTyres) : null;

    return GlassScaffold(
      title: _editing ? 'Edit tyre' : 'Add tyre',
      body: FormBody(
        formKey: _formKey,
        children: [
          if (_editing)
            FormGroup(
              header: 'Position on vehicle',
              footer: _moveNote,
              children: [
                SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: [
                    for (final p in _kind.wheels)
                      ButtonSegment(
                        value: p,
                        label: Text(wheelLabel(p, short: true)),
                      ),
                  ],
                  selected: {?_position},
                  emptySelectionAllowed: _position == null,
                  onSelectionChanged: (s) =>
                      setState(() => _position = s.first),
                ),
              ],
            )
          else
            _WheelPicker(
              wheels: _kind.wheels,
              selected: _wheels,
              note: _wheelNote,
              error: _wheelError,
              onChanged: _pick,
            ),
          if (copyOptions.isNotEmpty)
            FormGroup(
              header: 'Same as',
              children: [
                for (final s in copyOptions)
                  _CopyRow(
                    spec: s,
                    chosen: _copied?.sameSpec(s) ?? false,
                    onTap: () => _copy(s),
                  ),
              ],
            ),
          FormGroup(
            header: 'Tyre details',
            children: [
              TextFormField(
                controller: _brand,
                decoration: fieldDeco('Brand', hint: 'Brand name'),
                textCapitalization: TextCapitalization.words,
                validator: (v) => validateRequired(v, 'brand'),
                textInputAction: TextInputAction.next,
              ),
              TextFormField(
                controller: _model,
                decoration: fieldDeco('Model (optional)', hint: 'Model name'),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
              ),
              TextFormField(
                controller: _size,
                decoration: fieldDeco('Size (optional)', hint: _kind.tyreSize),
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.next,
              ),
              OdometerField(
                controller: _odometer,
                vehicleId: widget.vehicleId,
                date: _fittingDate,
                was: _original?.odometerKm,
                tyreId: widget.tyreId,
                label: 'Odometer (optional)',
                helper: 'Reading at fitting',
                enabled: !_saving,
                textInputAction: TextInputAction.next,
                validator: _units.checkOdometer,
              ),
            ],
          ),
          FormGroup(
            header: 'Dates',
            children: [
              DateField(
                label: 'Fitting date',
                value: _fittingDate,
                firstDate: DateTime(2000),
                lastDate: DateTime.now().add(const Duration(days: 1)),
                onChanged: (d) => setState(() => _fittingDate = d),
              ),
              DateField(
                label: 'Replacement date',
                value: _replacementDate,
                firstDate: DateTime(2000),
                lastDate: DateTime.now().add(const Duration(days: 1)),
                onChanged: (d) => setState(() => _replacementDate = d),
                onCleared: () => setState(() => _replacementDate = null),
                emptyText: 'Not replaced yet',
              ),
            ],
          ),
          const SizedBox(height: 28),
          SaveButton(
            label: _editing
                ? 'Save changes'
                : (count <= 1 ? 'Add tyre' : 'Add $count tyres'),
            saving: _saving,
            onPressed: _save,
          ),
          if (_editing)
            DeleteSection(
              label: 'Delete tyre',
              title: 'Delete this tyre?',
              message: back == null
                  ? DeleteSection.defaultMessage
                  : 'The ${back.brand} it replaced goes back on '
                        '${wheelLabel(back.wheelPosition, short: true)}. '
                        "This can't be undone.",
              enabled: !_saving,
              onDelete: _delete,
            ),
        ],
      ),
    );
  }
}

/// Wheels for new tyres: quick pairs, then each wheel on its own.
class _WheelPicker extends StatelessWidget {
  const _WheelPicker({
    required this.wheels,
    required this.selected,
    required this.note,
    required this.error,
    required this.onChanged,
  });

  final List<String> wheels;
  final Set<String> selected;
  final String? note;
  final bool error;
  final ValueChanged<Iterable<String>> onChanged;

  static const _front = [WheelPosition.frontLeft, WheelPosition.frontRight];
  static const _rear = [WheelPosition.rearLeft, WheelPosition.rearRight];

  bool _is(List<String> wheels) =>
      selected.length == wheels.length && selected.containsAll(wheels);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = MilewardColors.of(context);

    Widget quick(String label, List<String> wheels) => ChoiceChip(
      label: Text(label),
      selected: _is(wheels),
      onSelected: (_) => onChanged(wheels),
    );

    return FormGroup(
      header: 'Fit to',
      footer: error ? null : note,
      children: [
        if (wheels.length == 4)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                quick('Front pair', _front),
                quick('Rear pair', _rear),
                quick('All four', wheels),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final p in wheels)
                    FilterChip(
                      label: Text(wheelLabel(p, short: true)),
                      selected: selected.contains(p),
                      onSelected: (on) => onChanged(
                        on ? {...selected, p} : ({...selected}..remove(p)),
                      ),
                    ),
                ],
              ),
              if (error)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Pick at least one wheel',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.danger,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A tyre already on the car; tap to copy its brand, model and size.
class _CopyRow extends StatelessWidget {
  const _CopyRow({
    required this.spec,
    required this.chosen,
    required this.onTap,
  });

  final TyreSpec spec;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final detail = [
      ?spec.size,
      if (spec.wheels.isNotEmpty)
        'on ${spec.wheels.map((p) => wheelLabel(p, short: true)).join(', ')}'
      else
        'fitted before',
    ].join(' · ');
    return Semantics(
      button: true,
      selected: chosen,
      label: 'Copy ${spec.name}, $detail',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(spec.name, style: theme.textTheme.bodyLarge),
                    Text(detail, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              RowIcon(
                chosen
                    ? Icons.check_circle_rounded
                    : Icons.content_copy_rounded,
                size: 20,
                color: chosen
                    ? scheme.primary
                    : scheme.onSurface.withValues(alpha: 0.35),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
