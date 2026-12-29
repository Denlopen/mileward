import 'dart:async' show unawaited;
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry, kReleaseMode;
import 'package:flutter/services.dart' show SystemUiOverlayStyle, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'data/providers.dart';
import 'design/tint.dart';
import 'dev/demo_data.dart';
import 'features/more/currency.dart';
import 'features/more/units.dart';
import 'widgets/units_scope.dart';
import 'features/reminders/reminder_scheduler.dart';
import 'features/setup/welcome_view.dart' show welcomeSkippedProvider;
import 'router.dart';
import 'theme.dart';
import 'widgets/bento.dart' show systemBars;
import 'widgets/money.dart';

const _demo = bool.fromEnvironment('MILEWARD_DEMO');

void main() {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  // The OFL travels with the bundled font; list it with the app's licences.
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Inter',
    ], await rootBundle.loadString('assets/fonts/Inter-OFL.txt'));
    // Photo scanning: native libraries, so Flutter doesn't list them itself.
    for (final name in [
      'PaddleOCR',
      'ONNX Runtime',
      'ONNX Runtime components',
    ]) {
      yield LicenseEntryWithLineBreaks([
        name,
      ], await rootBundle.loadString('assets/licences/$name.txt'));
    }
  });
  final container = ProviderContainer();
  if (_demo && !kReleaseMode) {
    seedDemoData(container.read(databaseProvider));
  }
  if (Platform.isAndroid || Platform.isIOS) {
    // Fire and forget: reminders must never block or crash startup.
    ReminderScheduler(
      container.read(databaseProvider),
      LocalNotificationSink(),
    ).start().catchError((Object e) => debugPrint('Reminders: $e'));
  }
  runApp(
    UncontrolledProviderScope(container: container, child: const MilewardApp()),
  );
  unawaited(_holdLaunchScreen(binding, container));
}

/// Keeps Android's launch screen up until it is known whether there is a car,
/// so neither Home nor the welcome flashes before the other.
Future<void> _holdLaunchScreen(
  WidgetsBinding binding,
  ProviderContainer container,
) async {
  binding.deferFirstFrame();
  final cars = container.listen(vehiclesProvider.future, (_, _) {});
  try {
    await Future.wait<Object?>([
      cars.read(),
      container.read(welcomeSkippedProvider.future),
      container.read(currencyChoiceProvider.future),
      container.read(unitsChoiceProvider.future),
      container.read(zoneRegionProvider.future),
    ]).timeout(const Duration(seconds: 2));
  } catch (_) {
    // Home shows a slow or failed load itself.
  } finally {
    cars.close();
    binding.allowFirstFrame();
  }
}

class MilewardApp extends ConsumerStatefulWidget {
  const MilewardApp({super.key});

  @override
  ConsumerState<MilewardApp> createState() => _MilewardAppState();
}

class _MilewardAppState extends ConsumerState<MilewardApp> {
  late final GoRouter _router = buildRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The whole app wears the active vehicle's tint.
    final seed = seedFor(ref.watch(activeVehicleProvider));
    return MoneyScope(
      currency: ref.watch(currencyProvider),
      child: UnitsScope(
        units: ref.watch(unitsProvider),
        child: MaterialApp.router(
          title: 'Mileward',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(seed, Brightness.light),
          darkTheme: buildTheme(seed, Brightness.dark),
          routerConfig: _router,
          builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: systemBars(Theme.of(context).brightness),
            child: child!,
          ),
        ),
      ),
    );
  }
}
