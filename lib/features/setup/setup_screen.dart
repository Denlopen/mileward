import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/vehicle_kind.dart';
import '../../design/currency.dart';
import '../../design/tint.dart';
import '../../theme.dart';
import '../../widgets/bento.dart';
import '../../widgets/form_group.dart';
import '../../widgets/spring_card.dart';
import '../../widgets/swatch_button.dart';
import '../more/currency.dart';
import '../more/units.dart';
import '../../design/units.dart';
import '../reminders/reminder_scheduler.dart';
import '../service/due_km_field.dart';
import '../service/service_form_logic.dart';
import '../vehicles/kind_picker.dart';
import '../vehicles/vehicle_form_logic.dart';
import 'welcome_view.dart' show welcomeSkippedProvider;

/// First-time setup: the vehicle, its colour, its last service, then its insurance
/// and road tax, so Home has something to count down from the start. Every
/// step can be skipped; without the vehicle there is nothing to save. Nothing is
/// saved until the end.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  static const _steps = 4;

  final _pages = PageController();
  final _forms = [for (var i = 0; i < _steps; i++) GlobalKey<FormState>()];

  final _make = TextEditingController();
  final _model = TextEditingController();
  final _plate = TextEditingController();
  final _odometer = TextEditingController();
  final _serviceKm = TextEditingController();
  final _nextKm = TextEditingController();
  VehicleKind _kind = VehicleKind.car;
  String _fuel = 'petrol';
  NamedColor? _paint;
  DateTime? _serviced;
  DateTime? _nextService;
  DateTime? _insuranceEnds;
  DateTime? _roadTaxEnds;
  // Not asked: the phone's time zone says it, and More changes it.
  Currency get _currency =>
      ref.read(currencyChoiceProvider).value ?? guessCurrency(ref);
  Units get _units => ref.read(unitsChoiceProvider).value ?? guessUnits(ref);

  int _step = 0;
  bool _typed = false;
  bool _saving = false;
  // The steps whose fields are re-checked as they are corrected.
  final _checked = <int>{};

  @override
  void initState() {
    super.initState();
    ref.read(zoneRegionProvider); // Known by the time setup is done.
  }

  @override
  void dispose() {
    _pages.dispose();
    for (final c in [_make, _model, _plate, _odometer, _serviceKm, _nextKm]) {
      c.dispose();
    }
    super.dispose();
  }

  void _go(int step) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _step = step);
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(step);
    } else {
      _pages.animateToPage(
        step,
        duration: Duration(milliseconds: (kCloseSpring.seconds * 1000).round()),
        curve: kCloseSpring,
      );
    }
  }

  void _next() {
    if (!_forms[_step].currentState!.validate()) {
      setState(() => _checked.add(_step));
      return;
    }
    _step == _steps - 1 ? _finish() : _go(_step + 1);
  }

  /// Leaves the step as it is and moves on. What was entered is kept, except
  /// a reading that can't be right. Skipping the first leaves setup.
  void _skip() {
    if (_step == 0) {
      ref.read(currencyChoiceProvider.notifier).choose(_currency);
      ref.read(unitsChoiceProvider.notifier).choose(_units);
      ref.read(welcomeSkippedProvider.notifier).skip();
      context.pop();
      return;
    }
    if (_step == 2) {
      if (_units.checkOdometer(_odometer.text) != null) _odometer.clear();
      if (_checkServiceKm(_serviceKm.text) != null) _serviceKm.clear();
    }
    _step == _steps - 1 ? _finish() : _go(_step + 1);
  }

  Future<void> _finish() async {
    setState(() => _saving = true);
    final db = ref.read(databaseProvider);
    final int id;
    try {
      id = await db.transaction(() => _save(db));
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save the ${_kind.noun}: $e')),
      );
      return;
    }
    if (!mounted) return;
    ref.read(currencyChoiceProvider.notifier).choose(_currency);
    ref.read(unitsChoiceProvider.notifier).choose(_units);
    ref.read(selectedVehicleIdProvider.notifier).select(id);
    // Asked here, while the dates are on screen, and not over the tour.
    if (_serviced != null || _insuranceEnds != null || _roadTaxEnds != null) {
      try {
        await ref.read(askToNotifyProvider)();
      } catch (e) {
        debugPrint('Reminders: $e');
      }
    }
    if (mounted) context.pop();
  }

  Future<int> _save(AppDatabase db) async {
    final km = _units.readKm(_odometer.text);
    final id = await db.insertVehicle(
      VehiclesCompanion.insert(
        make: _make.text.trim(),
        model: _model.text.trim(),
        plate: normalizePlate(_plate.text),
        vehicleType: Value(_kind.name),
        fuelType: Value(_fuel),
        odometerKm: Value(km ?? 0),
        odometerUpdatedAt: Value(km != null ? DateTime.now() : null),
        paintName: Value(_paint?.name),
        paintArgb: Value(_paint?.color.toARGB32()),
      ),
    );
    if (_serviced case final date?) {
      await db.insertServiceVisit(
        ServiceVisitsCompanion.insert(
          vehicleId: id,
          date: date,
          odometerKm: Value(_units.readKm(_serviceKm.text)),
          type: const Value(ServiceVisitType.general),
          nextDueKm: Value(_units.readKm(_nextKm.text)),
          nextDueDate: Value(_nextService),
        ),
      );
    }
    if (_insuranceEnds case final date?) {
      await db.insertInsurance(
        InsuranceCompanion.insert(
          vehicleId: id,
          insuranceType: InsuranceType.comprehensive,
          startDate: addMonths(date, -12),
          expiryDate: date,
        ),
      );
    }
    if (_roadTaxEnds case final date?) {
      await db.insertRoadTax(
        RoadTaxCompanion.insert(
          vehicleId: id,
          roadTaxType: _kind.roadTax,
          expiryDate: date,
        ),
      );
    }
    return id;
  }

  String? _checkServiceKm(String? raw) {
    final wrong = _units.checkOdometer(raw);
    if (wrong != null) return wrong;
    final then = _units.readKm(raw);
    if (then == null) return null;
    if (_serviced == null) return 'Add the date of the service too';
    final now = _units.readKm(_odometer.text);
    if (now != null && then > now) {
      return 'That is more than the ${_kind.noun} has now';
    }
    return null;
  }

  /// Also speaks for the due date, which has no line of its own.
  String? _checkNext(String? raw) =>
      _units.checkOdometer(raw) ??
      checkDue(
        km: _units.readKm(_serviceKm.text),
        date: _serviced,
        nextKm: _units.readKm(raw),
        nextDate: _nextService,
      );

  /// One step: a title, a line about it, then its fields.
  Widget _page(int step, String title, String text, List<Widget> fields) {
    final theme = Theme.of(context);
    return Form(
      key: _forms[step],
      autovalidateMode: _checked.contains(step)
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      onChanged: () => _typed = true,
      child: PullToClose(
        // A stray swipe must not lose what was entered.
        canPull: () => _step == 0 && !_typed && _paint == null,
        // Not a lazy list: validate() only sees fields that are built.
        builder: (context, physics, controller) => SingleChildScrollView(
          controller: controller,
          physics: physics,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(title, style: theme.textTheme.headlineMedium),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      text,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: MilewardColors.of(context).secondaryLabel,
                      ),
                    ),
                  ],
                ),
              ),
              ...fields,
            ],
          ),
        ),
      ),
    );
  }

  Widget _vehicle() {
    return _page(
      0,
      'Your ${_kind.noun}',
      'Everything you enter stays on this phone.',
      [
        FormGroup(
          children: [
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
            TextFormField(
              controller: _plate,
              decoration: fieldDeco('Plate number', hint: 'ABC 1234'),
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              validator: validatePlate,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final f in _kind.fuels)
                    ChoiceChip(
                      label: Text(fuelTypes[f]!),
                      selected: _fuel == f,
                      onSelected: (_) => setState(() => _fuel = f),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _colour() =>
      _page(1, 'Colour', 'The app takes on the colour of your ${_kind.noun}.', [
        FormGroup(
          children: [
            GridView.count(
              crossAxisCount: 5,
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 8),
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: [
                for (final p in paintPresets)
                  Center(
                    child: SwatchButton(
                      color: p.color,
                      label: p.name,
                      selected: _paint == p,
                      // Tap again to clear.
                      onTap: () =>
                          setState(() => _paint = _paint == p ? null : p),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ]);

  Widget _service() => _page(
    2,
    'Service',
    'The workshop sticker says when the next one is due. '
        'Fill in what you know.',
    [
      FormGroup(
        children: [
          TextFormField(
            controller: _odometer,
            decoration: fieldDeco('Odometer now', suffix: _units.distanceUnit),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textInputAction: TextInputAction.done,
            validator: _units.checkOdometer,
          ),
        ],
      ),
      FormGroup(
        header: 'Last service',
        children: [
          DateField(
            label: 'Date',
            value: _serviced,
            firstDate: DateTime(2000),
            lastDate: DateTime.now(),
            onChanged: (d) => setState(() => _serviced = d),
            onCleared: () => setState(() => _serviced = null),
          ),
          TextFormField(
            controller: _serviceKm,
            decoration: fieldDeco(
              'Odometer at that service',
              suffix: _units.distanceUnit,
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textInputAction: TextInputAction.done,
            validator: _checkServiceKm,
          ),
        ],
      ),
      FormGroup(
        header: 'Next service',
        children: [
          DateField(
            label: 'Due date',
            value: _nextService,
            firstDate: DateTime(2000),
            lastDate: DateTime(2040),
            onChanged: (d) => setState(() => _nextService = d),
            onCleared: () => setState(() => _nextService = null),
          ),
          DueKmField(
            controller: _nextKm,
            label: 'Odometer when due',
            units: _units,
            readings: Listenable.merge([_odometer, _serviceKm]),
            at: () => _units.readKm(_serviceKm.text),
            now: () => _units.readKm(_odometer.text),
            textInputAction: TextInputAction.done,
            validator: _checkNext,
          ),
        ],
      ),
    ],
  );

  Widget _renewals() => _page(
    3,
    'Renewals',
    'You are reminded 30 days before, and on the day. '
        'Leave out any you don’t have.',
    [
      FormGroup(
        children: [
          DateField(
            label: 'Insurance ends',
            value: _insuranceEnds,
            firstDate: DateTime(2000),
            lastDate: DateTime(2040),
            onChanged: (d) => setState(() => _insuranceEnds = d),
            onCleared: () => setState(() => _insuranceEnds = null),
          ),
          DateField(
            label: 'Road tax ends',
            value: _roadTaxEnds,
            firstDate: DateTime(2000),
            lastDate: DateTime(2040),
            onChanged: (d) => setState(() => _roadTaxEnds = d),
            onCleared: () => setState(() => _roadTaxEnds = null),
          ),
        ],
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return PopScope(
      // Back goes back a step, and out from the first one.
      canPop: _step == 0 && !_saving,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && !_saving) _go(_step - 1);
      },
      // The page wears the paint as soon as it is picked.
      child: AnimatedTheme(
        data: buildTheme(_paint?.color ?? fallbackSeed, brightness),
        child: Builder(
          builder: (context) => GlassScaffold(
            // Each step has its own heading; the bar only holds the buttons.
            title: '',
            action: TextButton(
              onPressed: _saving ? null : _skip,
              style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
              child: const Text('Skip'),
            ),
            body: SafeArea(
              top: false,
              child: Column(
                children: [
                  Expanded(
                    child: PageView(
                      controller: _pages,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _vehicle(),
                        _colour(),
                        _service(),
                        _renewals(),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: Row(
                      children: [
                        _Progress(step: _step, count: _steps),
                        const SizedBox(width: 20),
                        Expanded(
                          child: SaveButton(
                            label: _step == _steps - 1 ? 'Finish' : 'Continue',
                            saving: _saving,
                            onPressed: _next,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The tour's dots, for the steps.
class _Progress extends StatelessWidget {
  const _Progress({required this.step, required this.count});
  final int step;
  final int count;

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.onSurface;
    return Semantics(
      label: 'Step ${step + 1} of $count',
      liveRegion: true,
      child: Row(
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 6,
              height: 6,
              margin: const EdgeInsets.only(right: 6),
              decoration: BoxDecoration(
                color: ink.withValues(alpha: i == step ? 0.85 : 0.22),
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }
}
