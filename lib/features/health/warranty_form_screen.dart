import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../widgets/bento.dart';
import '../../widgets/delete_section.dart';
import '../../widgets/form_group.dart';

/// Add a warranty ([warrantyId] null) or edit an existing one.
class WarrantyFormScreen extends ConsumerStatefulWidget {
  const WarrantyFormScreen({
    super.key,
    this.warrantyId,
    required this.vehicleId,
  });
  final int? warrantyId;
  final int vehicleId;

  @override
  ConsumerState<WarrantyFormScreen> createState() => _WarrantyFormScreenState();
}

class _WarrantyFormScreenState extends ConsumerState<WarrantyFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _provider = TextEditingController();
  final _description = TextEditingController();
  final _notes = TextEditingController();

  String _warrantyType = WarrantyType.manufacturer;
  late DateTime _startDate;
  late DateTime _expiryDate;
  String _status = WarrantyStatus.active;
  Warranty? _original;
  bool _loading = true;
  bool _saving = false;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _editing = widget.warrantyId != null;
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, now.day);
    _expiryDate = addMonths(_startDate, 36);
    _load();
  }

  Future<void> _load() async {
    if (_editing) {
      final w = await ref
          .read(databaseProvider)
          .warrantyById(widget.warrantyId!);
      if (w != null) {
        _original = w;
        _provider.text = w.provider ?? '';
        _description.text = w.description ?? '';
        _notes.text = w.notes ?? '';
        _warrantyType = w.warrantyType;
        _startDate = w.startDate;
        _expiryDate = w.expiryDate;
        _status = w.status;
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    for (final c in [_provider, _description, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_expiryDate.isBefore(_startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Expiry date must be after start date.')),
      );
      return;
    }

    final db = ref.read(databaseProvider);
    setState(() => _saving = true);

    if (_editing && _original != null) {
      await db.updateWarranty(
        _original!.id,
        WarrantiesCompanion(
          provider: Value(
            _provider.text.trim().isEmpty ? null : _provider.text.trim(),
          ),
          description: Value(
            _description.text.trim().isEmpty ? null : _description.text.trim(),
          ),
          notes: Value(_notes.text.trim().isEmpty ? null : _notes.text.trim()),
          warrantyType: Value(_warrantyType),
          startDate: Value(_startDate),
          expiryDate: Value(_expiryDate),
          status: Value(_status),
        ),
      );
    } else {
      await db.insertWarranty(
        WarrantiesCompanion.insert(
          vehicleId: widget.vehicleId,
          warrantyType: _warrantyType,
          provider: Value(
            _provider.text.trim().isEmpty ? null : _provider.text.trim(),
          ),
          description: Value(
            _description.text.trim().isEmpty ? null : _description.text.trim(),
          ),
          startDate: _startDate,
          expiryDate: _expiryDate,
          status: Value(_status),
          notes: Value(_notes.text.trim().isEmpty ? null : _notes.text.trim()),
        ),
      );
    }
    if (mounted) context.pop();
  }

  Future<void> _delete() async {
    await ref.read(databaseProvider).deleteWarranty(widget.warrantyId!);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final gate = formGate(
      loading: _loading,
      missing: _editing && _original == null,
      title: _editing ? 'Edit warranty' : 'Add warranty',
      noun: 'warranty',
    );
    if (gate != null) return gate;

    return GlassScaffold(
      title: _editing ? 'Edit warranty' : 'Add warranty',
      body: FormBody(
        formKey: _formKey,
        children: [
          FormGroup(
            header: 'Warranty type',
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in WarrantyType.all)
                    ChoiceChip(
                      label: Text(warrantyTypeLabel(t)),
                      selected: _warrantyType == t,
                      onSelected: (_) => setState(() => _warrantyType = t),
                    ),
                ],
              ),
              TextFormField(
                controller: _provider,
                decoration: fieldDeco(
                  'Provider (optional)',
                  hint: 'Maker or dealer',
                ),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
              ),
              TextFormField(
                controller: _description,
                decoration: fieldDeco(
                  'Description (optional)',
                  hint: 'engine, transmission',
                ),
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
              ),
            ],
          ),
          FormGroup(
            header: 'Dates',
            children: [
              DateField(
                label: 'Start date',
                value: _startDate,
                firstDate: DateTime(2000),
                lastDate: DateTime.now().add(const Duration(days: 1)),
                onChanged: (d) => setState(() => _startDate = d),
              ),
              DateField(
                label: 'Expiry date',
                value: _expiryDate,
                firstDate: DateTime(2000),
                lastDate: DateTime(2040),
                onChanged: (d) => setState(() => _expiryDate = d),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final st in WarrantyStatus.all)
                    ChoiceChip(
                      label: Text(warrantyStatusLabel(st)),
                      selected: _status == st,
                      onSelected: (_) => setState(() => _status = st),
                    ),
                ],
              ),
              TextFormField(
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
            label: _editing ? 'Save changes' : 'Add warranty',
            saving: _saving,
            onPressed: _save,
          ),
          if (_editing)
            DeleteSection(
              label: 'Delete warranty',
              title: 'Delete this warranty?',
              enabled: !_saving,
              onDelete: _delete,
            ),
        ],
      ),
    );
  }
}

/// Display label for a [WarrantyType] value.
String warrantyTypeLabel(String t) {
  switch (t) {
    case WarrantyType.manufacturer:
      return 'Manufacturer';
    case WarrantyType.parts:
      return 'Parts';
    case WarrantyType.tyre:
      return 'Tyre';
    case WarrantyType.battery:
      return 'Battery';
    case WarrantyType.extended:
      return 'Extended';
    default:
      return t;
  }
}

/// Display label for a [WarrantyStatus] value.
String warrantyStatusLabel(String s) {
  switch (s) {
    case WarrantyStatus.active:
      return 'Active';
    case WarrantyStatus.expired:
      return 'Expired';
    case WarrantyStatus.claimed:
      return 'Claimed';
    default:
      return s;
  }
}
