import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../design/currency.dart';
import '../more/currency.dart';
import '../service/service_form_logic.dart' show validateCost;
import '../../design/dates.dart';
import '../../widgets/bento.dart';
import '../../widgets/confirm_save.dart';
import '../../widgets/delete_section.dart';
import 'cover_logic.dart';
import '../../widgets/form_group.dart';

/// Display label for an [InsuranceType] value.
String insuranceTypeLabel(String t) {
  switch (t) {
    case InsuranceType.roadTax:
      return 'Road tax';
    case InsuranceType.comprehensive:
      return 'Comprehensive';
    case InsuranceType.thirdParty:
      return 'Third party';
    case InsuranceType.fireAndTheft:
      return 'Fire & theft';
    default:
      return t;
  }
}

/// Display label for an [InsuranceStatus] value.
String insuranceStatusLabel(String s) {
  switch (s) {
    case InsuranceStatus.active:
      return 'Active';
    case InsuranceStatus.expired:
      return 'Expired';
    case InsuranceStatus.cancelled:
      return 'Cancelled';
    case InsuranceStatus.claimPending:
      return 'Claim pending';
    default:
      return s;
  }
}

/// Add an insurance record ([insuranceId] null) or edit an existing one.
class InsuranceFormScreen extends ConsumerStatefulWidget {
  const InsuranceFormScreen({
    super.key,
    this.insuranceId,
    required this.vehicleId,
    this.renew = false,
  });
  final int? insuranceId;
  final int vehicleId;

  /// Start from the current policy: same type, insurer and vehicle
  /// details, the next year's dates.
  final bool renew;

  @override
  ConsumerState<InsuranceFormScreen> createState() =>
      _InsuranceFormScreenState();
}

class _InsuranceFormScreenState extends ConsumerState<InsuranceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _provider = TextEditingController();
  final _policyNumber = TextEditingController();
  final _vehicleDetails = TextEditingController();
  final _notes = TextEditingController();
  final _premium = TextEditingController();

  String _insuranceType = InsuranceType.comprehensive;
  late DateTime _startDate;
  late DateTime _expiryDate;
  String _status = InsuranceStatus.active;
  Insurance? _original;
  bool _loading = true;
  bool _saving = false;
  bool _editing = false;

  String get _title => _editing
      ? 'Edit insurance'
      : (widget.renew ? 'Renew insurance' : 'Add insurance');

  Currency get _money => ref.read(currencyProvider);

  @override
  void initState() {
    super.initState();
    _editing = widget.insuranceId != null;
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, now.day);
    _expiryDate = addMonths(_startDate, 12);
    _load();
  }

  Future<void> _load() async {
    if (_editing) {
      final i = await ref
          .read(databaseProvider)
          .insuranceById(widget.insuranceId!);
      if (i != null) {
        _original = i;
        _provider.text = i.provider ?? '';
        _policyNumber.text = i.policyNumber ?? '';
        _vehicleDetails.text = i.vehicleDetails ?? '';
        _notes.text = i.notes ?? '';
        _premium.text = i.premium == null ? '' : _money.edit(i.premium!);
        _insuranceType = i.insuranceType;
        _startDate = i.startDate;
        _expiryDate = i.expiryDate;
        _status = i.status;
      }
    } else if (widget.renew) {
      final all = await ref
          .read(databaseProvider)
          .watchInsurances(widget.vehicleId)
          .first;
      final c = currentInsurance(all);
      if (c != null) {
        _insuranceType = c.insuranceType;
        _provider.text = c.provider ?? '';
        _vehicleDetails.text = c.vehicleDetails ?? '';
        final term = renewalTerm(c.expiryDate, DateTime.now());
        _startDate = term.start;
        _expiryDate = term.expiry;
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    for (final c in [
      _provider,
      _policyNumber,
      _vehicleDetails,
      _notes,
      _premium,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Trimmed text, or null when empty.
  static String? _opt(TextEditingController c) {
    final t = c.text.trim();
    return t.isEmpty ? null : t;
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

    if (!_editing && _status != InsuranceStatus.cancelled) {
      final rows = await db.watchInsurances(widget.vehicleId).first;
      final twin = sameTerm(_expiryDate, [
        for (final r in rows)
          if (r.status != InsuranceStatus.cancelled) r.expiryDate,
      ]);
      if (twin != null) {
        if (!mounted) return;
        final anyway = await confirmSave(
          context,
          title: 'Already logged?',
          message:
              'This vehicle has insurance ending ${fmtDate.format(twin)}. Saving '
              'another counts both in your spending.',
        );
        if (!anyway) {
          if (mounted) setState(() => _saving = false);
          return;
        }
      }
    }

    if (_editing && _original != null) {
      await db.updateInsurance(
        _original!.id,
        InsuranceCompanion(
          insuranceType: Value(_insuranceType),
          provider: Value(_opt(_provider)),
          policyNumber: Value(_opt(_policyNumber)),
          vehicleDetails: Value(_opt(_vehicleDetails)),
          startDate: Value(_startDate),
          expiryDate: Value(_expiryDate),
          status: Value(_status),
          notes: Value(_opt(_notes)),
          premium: Value(_money.parse(_premium.text)),
        ),
      );
    } else {
      await db.insertInsurance(
        InsuranceCompanion.insert(
          vehicleId: widget.vehicleId,
          insuranceType: _insuranceType,
          provider: Value(_opt(_provider)),
          policyNumber: Value(_opt(_policyNumber)),
          vehicleDetails: Value(_opt(_vehicleDetails)),
          startDate: _startDate,
          expiryDate: _expiryDate,
          status: Value(_status),
          notes: Value(_opt(_notes)),
          premium: Value(_money.parse(_premium.text)),
        ),
      );
    }
    if (mounted) context.pop();
  }

  Future<void> _delete() async {
    await ref.read(databaseProvider).deleteInsurance(widget.insuranceId!);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final gate = formGate(
      loading: _loading,
      missing: _editing && _original == null,
      title: _title,
      noun: 'insurance',
    );
    if (gate != null) return gate;

    return GlassScaffold(
      title: _title,
      body: FormBody(
        formKey: _formKey,
        children: [
          FormGroup(
            header: 'Insurance type',
            children: [
              // Chips wrap on narrow phones; a segmented button split
              // "Comprehensive" mid-word. Road tax has its own section, so
              // it is only offered to old records that already use it.
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in InsuranceType.all)
                    if (t != InsuranceType.roadTax || _insuranceType == t)
                      ChoiceChip(
                        label: Text(insuranceTypeLabel(t)),
                        selected: _insuranceType == t,
                        onSelected: (_) => setState(() => _insuranceType = t),
                      ),
                ],
              ),
              TextFormField(
                key: const Key('insurance-provider'),
                controller: _provider,
                decoration: fieldDeco('Provider (optional)', hint: 'Insurer'),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
              ),
              TextFormField(
                key: const Key('insurance-policy'),
                controller: _policyNumber,
                decoration: fieldDeco(
                  'Policy number (optional)',
                  hint: 'P-2026-001234',
                ),
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.next,
              ),
              TextFormField(
                key: const Key('insurance-vehicle-details'),
                controller: _vehicleDetails,
                decoration: fieldDeco(
                  'Vehicle details (optional)',
                  hint: 'plate, chassis number',
                ),
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.next,
              ),
              TextFormField(
                key: const Key('insurance-premium'),
                controller: _premium,
                decoration: fieldDeco(
                  'Premium (optional)',
                  suffix: _money.symbol,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (raw) => validateCost(raw, _money),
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
                lastDate: DateTime(2040),
                onChanged: (d) => setState(() => _startDate = d),
              ),
              DateField(
                label: 'Expiry date',
                value: _expiryDate,
                firstDate: DateTime(2000),
                lastDate: DateTime(2040),
                onChanged: (d) => setState(() => _expiryDate = d),
              ),
            ],
          ),
          FormGroup(
            header: 'Status',
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in InsuranceStatus.all)
                    ChoiceChip(
                      label: Text(insuranceStatusLabel(s)),
                      selected: _status == s,
                      onSelected: (_) => setState(() => _status = s),
                    ),
                ],
              ),
              TextFormField(
                key: const Key('insurance-notes'),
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
            label: _editing ? 'Save changes' : _title,
            saving: _saving,
            onPressed: _save,
          ),
          if (_editing)
            DeleteSection(
              label: 'Delete insurance',
              title: 'Delete this insurance?',
              enabled: !_saving,
              onDelete: _delete,
            ),
        ],
      ),
    );
  }
}
