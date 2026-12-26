import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/odometer_box.dart';
import '../../data/providers.dart';
import '../../data/vehicle_kind.dart';
import '../../design/tint.dart';
import '../../widgets/bento.dart';
import '../../widgets/delete_section.dart';
import '../../widgets/swatch_button.dart';
import '../fuel/odometer_field.dart';
import 'kind_picker.dart';
import 'vehicle_form_logic.dart';
import '../more/units.dart';
import '../../design/units.dart';
import '../../widgets/form_group.dart';

/// Add a vehicle ([vehicleId] null) or edit an existing one.
class VehicleFormScreen extends ConsumerStatefulWidget {
  const VehicleFormScreen({super.key, this.vehicleId});
  final int? vehicleId;

  @override
  ConsumerState<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends ConsumerState<VehicleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _make = TextEditingController();
  final _model = TextEditingController();
  final _year = TextEditingController();
  final _plate = TextEditingController();
  final _nickname = TextEditingController();
  final _odometer = TextEditingController();
  final _paintName = TextEditingController();

  VehicleKind _kind = VehicleKind.car;
  String _fuel = 'petrol';
  int? _paintArgb;
  Vehicle? _original;

  /// Where a scan found the odometer, until a new vehicle is saved with it.
  Rect? _odometerBox;
  bool _loading = true;
  bool _saving = false;
  String? _plateError;
  // After the first Save attempt, re-check fields as the user fixes them.
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  bool get _editing => widget.vehicleId != null;

  Units get _units => ref.read(unitsProvider);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_editing) {
      final v = await ref.read(databaseProvider).vehicleById(widget.vehicleId!);
      if (v != null) {
        _original = v;
        _kind = VehicleKind.of(v.vehicleType);
        _make.text = v.make;
        _model.text = v.model;
        _year.text = v.year?.toString() ?? '';
        _plate.text = v.plate;
        _nickname.text = v.nickname ?? '';
        _odometer.text = v.odometerKm == 0
            ? ''
            : '${_units.fromKm(v.odometerKm)}';
        _paintName.text = v.paintName ?? '';
        _fuel = fuelTypes.containsKey(v.fuelType) ? v.fuelType : 'petrol';
        _paintArgb = v.paintArgb;
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    for (final c in [
      _make,
      _model,
      _year,
      _plate,
      _nickname,
      _odometer,
      _paintName,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _plateError = null);
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }
    final db = ref.read(databaseProvider);
    final plate = normalizePlate(_plate.text);
    setState(() => _saving = true);

    if (await db.plateExists(plate, exceptId: widget.vehicleId)) {
      setState(() {
        _saving = false;
        _plateError = 'You already have a vehicle with this plate';
      });
      return;
    }

    final km = _units.readKm(_odometer.text, was: _original?.odometerKm);
    final kmChanged = km != null && km != _original?.odometerKm;
    final year = int.tryParse(_year.text.trim());
    final paintName = optionalText(_paintName.text);

    if (_editing) {
      await db.updateVehicle(
        widget.vehicleId!,
        VehiclesCompanion(
          make: Value(_make.text.trim()),
          model: Value(_model.text.trim()),
          year: Value(year),
          plate: Value(plate),
          nickname: Value(optionalText(_nickname.text)),
          fuelType: Value(_fuel),
          odometerKm: Value(km ?? 0),
          odometerUpdatedAt: kmChanged
              ? Value(DateTime.now())
              : const Value.absent(),
          paintName: Value(paintName),
          paintArgb: Value(_paintArgb),
        ),
      );
    } else {
      final id = await db.insertVehicle(
        VehiclesCompanion.insert(
          make: _make.text.trim(),
          model: _model.text.trim(),
          plate: plate,
          vehicleType: Value(_kind.name),
          year: Value(year),
          nickname: Value(optionalText(_nickname.text)),
          fuelType: Value(_fuel),
          odometerKm: Value(km ?? 0),
          odometerUpdatedAt: Value(km != null ? DateTime.now() : null),
          odometerBox: Value(switch (_odometerBox) {
            final box? => writeOdometerBox(box),
            null => null,
          }),
          paintName: Value(paintName),
          paintArgb: Value(_paintArgb),
        ),
      );
      ref.read(selectedVehicleIdProvider.notifier).select(id);
    }
    if (mounted) context.pop();
  }

  Future<void> _delete() async {
    setState(() => _saving = true);
    await ref.read(databaseProvider).deleteVehicle(widget.vehicleId!);
    if (mounted) context.pop();
  }

  void _pickPaint(NamedColor p) {
    setState(() {
      if (_paintArgb == p.color.toARGB32()) {
        _paintArgb = null; // tap again to clear
      } else {
        // Replace the name only if it was empty or one of our preset names.
        final current = _paintName.text.trim();
        if (current.isEmpty || paintPresets.any((x) => x.name == current)) {
          _paintName.text = p.name;
        }
        _paintArgb = p.color.toARGB32();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // A fuel saved earlier stays on offer.
    final fuels = {..._kind.fuels, _fuel};
    final gate = formGate(
      loading: _loading,
      missing: _editing && _original == null,
      title: _editing ? 'Edit vehicle' : 'Add vehicle',
      noun: 'vehicle',
    );
    if (gate != null) return gate;

    return GlassScaffold(
      title: _editing ? 'Edit vehicle' : 'Add vehicle',
      body: FormBody(
        formKey: _formKey,
        autovalidateMode: _autovalidate,
        children: [
          FormGroup(
            // The kind is chosen once; its records are laid out for it.
            header: _editing ? _kind.label : 'Vehicle',
            children: [
              if (!_editing)
                KindPicker(
                  kind: _kind,
                  onChanged: (k) => setState(() {
                    _fuel = k.fuelAfter(_kind, _fuel);
                    _kind = k;
                  }),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _make,
                      decoration: fieldDeco('Make', hint: 'Brand name'),
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: (v) => validateRequired(v, 'make'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _model,
                      decoration: fieldDeco('Model', hint: 'Model name'),
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: (v) => validateRequired(v, 'model'),
                    ),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _plate,
                      decoration: fieldDeco('Plate number', hint: 'ABC 1234'),
                      textCapitalization: TextCapitalization.characters,
                      textInputAction: TextInputAction.next,
                      forceErrorText: _plateError,
                      validator: validatePlate,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _year,
                      decoration: fieldDeco('Year', hint: '2020'),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      textInputAction: TextInputAction.next,
                      validator: validateYear,
                    ),
                  ),
                ],
              ),
              TextFormField(
                controller: _nickname,
                decoration: fieldDeco(
                  'Nickname (optional)',
                  helper: 'Shown instead of make and model',
                ),
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
              ),
            ],
          ),
          FormGroup(
            header: 'Fuel and odometer',
            children: [
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [
                  for (final f in fuels)
                    ButtonSegment(value: f, label: Text(fuelTypes[f]!)),
                ],
                selected: {_fuel},
                onSelectionChanged: (s) => setState(() => _fuel = s.first),
              ),
              OdometerField(
                controller: _odometer,
                vehicleId: widget.vehicleId,
                date: DateTime.now(),
                box: _odometerBox,
                onBox: (box) => setState(() => _odometerBox = box),
                helper: 'Current reading. Leave blank if you\'re not sure.',
                enabled: !_saving,
                validator: _units.checkOdometer,
              ),
            ],
          ),
          FormGroup(
            header: 'Paint colour',
            children: [
              Text(
                "Tints this ${_kind.noun}'s screens. Pick the closest colour; "
                'you can fine-tune it later under Theme colour.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              GridView.count(
                crossAxisCount: 5,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 8,
                children: [
                  for (final p in paintPresets)
                    Center(
                      child: SwatchButton(
                        color: p.color,
                        label: p.name,
                        selected: _paintArgb == p.color.toARGB32(),
                        onTap: () => _pickPaint(p),
                      ),
                    ),
                ],
              ),
              TextFormField(
                controller: _paintName,
                decoration: fieldDeco('Paint name (optional)', hint: 'Blue'),
                textCapitalization: TextCapitalization.words,
              ),
            ],
          ),
          const SizedBox(height: 28),
          SaveButton(
            label: _editing ? 'Save changes' : 'Add vehicle',
            saving: _saving,
            onPressed: _save,
          ),
          if (_editing)
            DeleteSection(
              label: 'Delete vehicle',
              title: 'Delete ${_original!.plate}?',
              message: 'Its logbook is removed from this phone. This can\'t be undone.',
              enabled: !_saving,
              onDelete: _delete,
            ),
        ],
      ),
    );
  }
}
