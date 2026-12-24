import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../vehicles/vehicle_form_logic.dart';
import '../../widgets/bento.dart';
import '../../widgets/delete_section.dart';
import '../../widgets/form_group.dart';
import 'battery_form_logic.dart';

/// Add a battery ([batteryId] null) or edit an existing one.
class BatteryFormScreen extends ConsumerStatefulWidget {
  const BatteryFormScreen({super.key, this.batteryId, required this.vehicleId});
  final int? batteryId;
  final int vehicleId;

  @override
  ConsumerState<BatteryFormScreen> createState() => _BatteryFormScreenState();
}

class _BatteryFormScreenState extends ConsumerState<BatteryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _brand = TextEditingController();
  final _model = TextEditingController();
  final _capacity = TextEditingController();

  DateTime? _installedDate;
  DateTime? _warrantyExpiry;
  DateTime? _removalDate;
  Battery? _original;

  /// The car's batteries, without the one being edited.
  List<Battery> _others = const [];
  bool _loading = true;
  bool _saving = false;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _editing = widget.batteryId != null;
    _load();
  }

  Future<void> _load() async {
    if (_editing) {
      final db = ref.read(databaseProvider);
      final b = await db.batteryById(widget.batteryId!);
      if (b != null) {
        _original = b;
        _brand.text = b.brand;
        _model.text = b.model ?? '';
        _capacity.text = b.capacityAh == null ? '' : b.capacityAh.toString();
        _installedDate = b.installedDate;
        _warrantyExpiry = b.warrantyExpiry;
        _removalDate = b.removalDate;
        _others = [
          for (final o in await db.watchBatteries(b.vehicleId).first)
            if (o.id != b.id) o,
        ];
      }
    } else {
      _others = await ref
          .read(databaseProvider)
          .watchBatteries(widget.vehicleId)
          .first;
      // Save needs a fitted date; most batteries are logged when fitted.
      final now = DateTime.now();
      _installedDate = DateTime(now.year, now.month, now.day);
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    for (final c in [_brand, _model, _capacity]) {
      c.dispose();
    }
    super.dispose();
  }

  /// A battery already in the car stays as it is when edited; a new one, or
  /// one brought back from Past, takes over from the one fitted.
  ({List<Battery> off, DateTime? removed}) get _fit {
    final was = _original;
    return was != null && was.removalDate == null
        ? (off: const [], removed: _removalDate)
        : fitBattery(_installedDate!, _others, removed: _removalDate);
  }

  /// What saving does to the battery already in the car.
  String? get _fitNote {
    final fit = _fit;
    if (fit.off.isNotEmpty) {
      return 'Replaces the ${fit.off.first.brand}. '
          'It moves to Past on the installed date.';
    }
    if (_removalDate == null && fit.removed != null) {
      return 'A newer battery was fitted after this date, '
          'so this one goes to Past.';
    }
    return null;
  }

  int? get _capacityValue {
    final t = _capacity.text.trim().replaceAll(',', '');
    return t.isEmpty ? null : int.parse(t);
  }

  Future<void> _takeOut(AppDatabase db, List<Battery> off) async {
    for (final b in off) {
      await db.updateBattery(
        b.id,
        BatteriesCompanion(removalDate: Value(_installedDate)),
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_removalDate?.isBefore(_installedDate!) ?? false) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Removal date must be after installed date.'),
        ),
      );
      return;
    }

    final db = ref.read(databaseProvider);
    setState(() => _saving = true);
    final fit = _fit;

    if (_editing && _original != null) {
      await db.transaction(() async {
        await _takeOut(db, fit.off);
        await db.updateBattery(
          _original!.id,
          BatteriesCompanion(
            brand: Value(_brand.text.trim()),
            model: Value(
              _model.text.trim().isEmpty ? null : _model.text.trim(),
            ),
            capacityAh: Value(_capacityValue),
            installedDate: Value(_installedDate!),
            warrantyExpiry: Value(_warrantyExpiry),
            removalDate: Value(fit.removed),
          ),
        );
      });
    } else {
      await db.transaction(() async {
        await _takeOut(db, fit.off);
        await db.insertBattery(
          BatteriesCompanion.insert(
            vehicleId: widget.vehicleId,
            brand: _brand.text.trim(),
            model: Value(
              _model.text.trim().isEmpty ? null : _model.text.trim(),
            ),
            capacityAh: Value(_capacityValue),
            installedDate: _installedDate!,
            warrantyExpiry: Value(_warrantyExpiry),
            removalDate: Value(fit.removed),
          ),
        );
      });
    }
    if (mounted) context.pop();
  }

  Future<void> _delete() async {
    final db = ref.read(databaseProvider);
    final back = batteryComesBack(_original!, _others);
    await db.transaction(() async {
      await db.deleteBattery(_original!.id);
      if (back != null) {
        await db.updateBattery(
          back.id,
          const BatteriesCompanion(removalDate: Value(null)),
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
      title: _editing ? 'Edit battery' : 'Add battery',
      noun: 'battery',
    );
    if (gate != null) return gate;
    final back = _editing ? batteryComesBack(_original!, _others) : null;

    return GlassScaffold(
      title: _editing ? 'Edit battery' : 'Add battery',
      body: FormBody(
        formKey: _formKey,
        children: [
          FormGroup(
            header: 'Battery details',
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
                decoration: fieldDeco('Model (optional)', hint: 'H5 60Ah'),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
              ),
              TextFormField(
                controller: _capacity,
                decoration: fieldDeco('Capacity', suffix: 'Ah'),
                keyboardType: TextInputType.number,
                validator: validateCapacity,
                textInputAction: TextInputAction.next,
              ),
            ],
          ),
          FormGroup(
            header: 'Dates',
            footer: _fitNote,
            children: [
              DateField(
                label: 'Installed date',
                value: _installedDate,
                firstDate: DateTime(2000),
                lastDate: DateTime.now().add(const Duration(days: 1)),
                onChanged: (d) => setState(() => _installedDate = d),
              ),
              DateField(
                label: 'Warranty expiry',
                value: _warrantyExpiry,
                firstDate: DateTime(2000),
                lastDate: DateTime(2040),
                onChanged: (d) => setState(() => _warrantyExpiry = d),
                initialPick: DateTime.now().add(const Duration(days: 365)),
                onCleared: () => setState(() => _warrantyExpiry = null),
                emptyText: 'Not set',
              ),
              DateField(
                label: 'Removal date',
                value: _removalDate,
                firstDate: DateTime(2000),
                lastDate: DateTime.now().add(const Duration(days: 1)),
                onChanged: (d) => setState(() => _removalDate = d),
                onCleared: () => setState(() => _removalDate = null),
                emptyText: 'Still installed',
              ),
            ],
          ),
          const SizedBox(height: 28),
          SaveButton(
            label: _editing ? 'Save changes' : 'Add battery',
            saving: _saving,
            onPressed: _save,
          ),
          if (_editing)
            DeleteSection(
              label: 'Delete battery',
              title: 'Delete this battery?',
              message: back == null
                  ? DeleteSection.defaultMessage
                  : 'The ${back.brand} it replaced is fitted again. '
                        "This can't be undone.",
              enabled: !_saving,
              onDelete: _delete,
            ),
        ],
      ),
    );
  }
}
