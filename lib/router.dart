import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'widgets/bento.dart' show SharedWash;
import 'widgets/card_expand.dart';
import 'widgets/fade_through.dart';
import 'widgets/quick_log_sheet.dart';
import 'widgets/spring_card.dart';
import 'widgets/quiet_tab_bar.dart';
import 'data/providers.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/fuel/fuel_form_screen.dart';
import 'features/fuel/fuel_screen.dart';
import 'features/health/battery_form_screen.dart';
import 'features/health/cover_detail_screen.dart';
import 'features/health/health_screen.dart';
import 'features/health/insurance_form_screen.dart';
import 'features/health/road_tax_form_screen.dart';
import 'features/health/tyre_form_screen.dart';
import 'features/health/tyres_screen.dart';
import 'features/health/warranty_form_screen.dart';
import 'features/insights/insights_screen.dart';
import 'features/more/backup_screen.dart';
import 'features/more/more_screen.dart';
import 'features/more/settings_screen.dart';
import 'features/more/warning_lights_screen.dart';
import 'features/service/service_form_screen.dart';
import 'features/service/service_screen.dart';
import 'features/setup/setup_screen.dart';
import 'features/setup/welcome_view.dart';
import 'features/tour/tab_hints.dart';
import 'features/tour/tour.dart';
import 'features/vehicles/vehicle_form_screen.dart';

class _Tab {
  const _Tab(
    this.path,
    this.label,
    this.icon,
    this.selectedIcon,
    this.screen, [
    this.hint,
  ]);
  final String path;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget screen;

  /// Home has the tour instead.
  final TabHint? hint;
}

const _tabs = <_Tab>[
  _Tab(
    '/dashboard',
    'Home',
    Icons.home_outlined,
    Icons.home_rounded,
    DashboardScreen(),
  ),
  _Tab(
    '/history',
    'History',
    Icons.watch_later_outlined,
    Icons.watch_later_rounded,
    ServiceScreen(),
    TabHint.history,
  ),
  _Tab(
    '/fuel',
    'Fuel',
    Icons.local_gas_station_outlined,
    Icons.local_gas_station_rounded,
    FuelScreen(),
    TabHint.fuel,
  ),
  _Tab(
    '/health',
    'Health',
    Icons.favorite_outline_rounded,
    Icons.favorite_rounded,
    HealthScreen(),
    TabHint.health,
  ),
];

/// The car a pushed page is for (`?vehicle=`).
int _vehicle(GoRouterState state) =>
    int.parse(state.uri.queryParameters['vehicle']!);

/// The record an edit page is for (`/:id/edit`).
int _id(GoRouterState state) => int.parse(state.pathParameters['id']!);

/// The page for a pushed route: it springs open from the tapped card (App
/// Store style) when it was opened by tapping one, otherwise it keeps the
/// usual platform transition. [appBarHeaderOffset] is the generic anchor —
/// the top of the content under the page's AppBar; the cover pages line
/// their header cards up with [coverHeaderOffset] instead.
Page<void> _spring(GoRouterState state, Widget child) =>
    springCardPage(state, child, headerOffset: appBarHeaderOffset);

GoRouter buildRouter() => GoRouter(
  initialLocation: '/dashboard',
  routes: [
    GoRoute(
      path: '/setup',
      pageBuilder: (context, state) => state.extra == fromWelcome
          ? fadeThroughPage(state, const SetupScreen())
          : _spring(state, const SetupScreen()),
    ),
    GoRoute(
      path: '/vehicles/new',
      pageBuilder: (context, state) =>
          _spring(state, const VehicleFormScreen()),
    ),
    GoRoute(
      path: '/vehicles/:id/edit',
      pageBuilder: (context, state) =>
          _spring(state, VehicleFormScreen(vehicleId: _id(state))),
    ),
    // The Fuel and History screens again, as pages over Home: a Home card
    // opens into them and they close back into it.
    GoRoute(
      path: '/fuel/log',
      pageBuilder: (context, state) => springCardPage(
        state,
        const FuelScreen(),
        headerOffset: coverHeaderOffset,
      ),
    ),
    GoRoute(
      path: '/history/log',
      pageBuilder: (context, state) => springCardPage(
        state,
        const ServiceScreen(),
        headerOffset: coverHeaderOffset,
      ),
    ),
    GoRoute(
      path: '/fuel/new',
      pageBuilder: (context, state) =>
          _spring(state, FuelFormScreen(vehicleId: _vehicle(state))),
    ),
    GoRoute(
      path: '/fuel/:id/edit',
      pageBuilder: (context, state) => _spring(
        state,
        FuelFormScreen(vehicleId: _vehicle(state), logId: _id(state)),
      ),
    ),
    GoRoute(
      path: '/service/new',
      pageBuilder: (context, state) => _spring(
        state,
        ServiceFormScreen(
          vehicleId: _vehicle(state),
          type: state.uri.queryParameters['type'],
        ),
      ),
    ),
    GoRoute(
      path: '/service/:id/due',
      pageBuilder: (context, state) => _spring(
        state,
        ServiceFormScreen(
          vehicleId: _vehicle(state),
          logId: _id(state),
          dueOnly: true,
        ),
      ),
    ),
    GoRoute(
      path: '/service/:id/edit',
      pageBuilder: (context, state) => _spring(
        state,
        ServiceFormScreen(vehicleId: _vehicle(state), logId: _id(state)),
      ),
    ),
    GoRoute(
      path: '/tyres',
      pageBuilder: (context, state) => springCardPage(
        state,
        TyresScreen(vehicleId: _vehicle(state)),
        headerOffset: coverHeaderOffset,
      ),
    ),
    GoRoute(
      path: '/tyre/new',
      pageBuilder: (context, state) => _spring(
        state,
        TyreFormScreen(
          tyreId: null,
          vehicleId: _vehicle(state),
          wheels: state.uri.queryParameters['wheels']?.split(',') ?? const [],
        ),
      ),
    ),
    GoRoute(
      path: '/tyre/:id/edit',
      pageBuilder: (context, state) => _spring(
        state,
        TyreFormScreen(tyreId: _id(state), vehicleId: _vehicle(state)),
      ),
    ),
    GoRoute(
      path: '/battery/new',
      pageBuilder: (context, state) =>
          _spring(state, BatteryFormScreen(vehicleId: _vehicle(state))),
    ),
    GoRoute(
      path: '/battery/:id/edit',
      pageBuilder: (context, state) => _spring(
        state,
        BatteryFormScreen(batteryId: _id(state), vehicleId: _vehicle(state)),
      ),
    ),
    GoRoute(
      path: '/warranty/new',
      pageBuilder: (context, state) =>
          _spring(state, WarrantyFormScreen(vehicleId: _vehicle(state))),
    ),
    GoRoute(
      path: '/warranty/:id/edit',
      pageBuilder: (context, state) => _spring(
        state,
        WarrantyFormScreen(warrantyId: _id(state), vehicleId: _vehicle(state)),
      ),
    ),
    GoRoute(
      path: '/insurance',
      pageBuilder: (context, state) => springCardPage(
        state,
        InsuranceScreen(vehicleId: _vehicle(state)),
        headerOffset: coverHeaderOffset,
      ),
    ),
    GoRoute(
      path: '/insurance/new',
      pageBuilder: (context, state) => _spring(
        state,
        InsuranceFormScreen(
          insuranceId: null,
          vehicleId: _vehicle(state),
          renew: state.uri.queryParameters['renew'] == '1',
          withRoadTax: state.uri.queryParameters['both'] == '1',
        ),
      ),
    ),
    GoRoute(
      path: '/insurance/:id/edit',
      pageBuilder: (context, state) => _spring(
        state,
        InsuranceFormScreen(
          insuranceId: _id(state),
          vehicleId: _vehicle(state),
        ),
      ),
    ),
    GoRoute(
      path: '/road-tax',
      pageBuilder: (context, state) => springCardPage(
        state,
        RoadTaxScreen(vehicleId: _vehicle(state)),
        headerOffset: coverHeaderOffset,
      ),
    ),
    GoRoute(
      path: '/road-tax/new',
      pageBuilder: (context, state) => _spring(
        state,
        RoadTaxFormScreen(
          roadTaxId: null,
          vehicleId: _vehicle(state),
          renew: state.uri.queryParameters['renew'] == '1',
        ),
      ),
    ),
    GoRoute(
      path: '/road-tax/:id/edit',
      pageBuilder: (context, state) => _spring(
        state,
        RoadTaxFormScreen(roadTaxId: _id(state), vehicleId: _vehicle(state)),
      ),
    ),
    GoRoute(
      path: '/more',
      pageBuilder: (context, state) => _spring(state, const MoreScreen()),
    ),
    GoRoute(
      path: '/warning-lights',
      pageBuilder: (context, state) =>
          _spring(state, const WarningLightsScreen()),
    ),
    GoRoute(
      path: '/backup-restore',
      pageBuilder: (context, state) => _spring(state, const BackupScreen()),
    ),
    GoRoute(
      path: '/insights',
      pageBuilder: (context, state) => _spring(state, const InsightsScreen()),
    ),
    GoRoute(
      path: '/about',
      pageBuilder: (context, state) => _spring(state, const SettingsScreen()),
    ),
    StatefulShellRoute(
      builder: (context, state, shell) => _ShellScaffold(shell: shell),
      // A sideways swipe or a tab tap slides between neighbouring tabs.
      navigatorContainerBuilder: (context, shell, children) => CardTabSwitcher(
        currentIndex: shell.currentIndex,
        onSwipeCommit: (i) => shell.goBranch(i),
        glide: _tabGlide,
        children: children,
      ),
      // Preloaded, so a swipe reveals the neighbour and not a blank page.
      branches: [
        for (final tab in _tabs)
          StatefulShellBranch(
            preload: true,
            routes: [
              GoRoute(
                path: tab.path,
                pageBuilder: (context, state) =>
                    NoTransitionPage(child: tab.screen),
              ),
            ],
          ),
      ],
    ),
  ],
);

/// Where the tabs are between two pages, from the pages to the tab bar.
final _tabGlide = ValueNotifier<TabGlide?>(null);

/// Keeps the tab bar in front of the pages that open from behind it.
final _barStage = BarStage();

class _ShellScaffold extends ConsumerWidget {
  const _ShellScaffold({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Until there is a car, the welcome has the screen to itself, unless
    // setup was skipped.
    final welcome =
        (ref.watch(vehiclesProvider).value?.isEmpty ?? false) &&
        !(ref.watch(welcomeSkippedProvider).value ?? false);
    QuietTabBar bar({bool isDouble = false}) => QuietTabBar(
      isDouble: isDouble,
      selectedIndex: shell.currentIndex,
      glide: _tabGlide,
      onSelected: (i) =>
          shell.goBranch(i, initialLocation: i == shell.currentIndex),
      onLog: (button) => showQuickLog(context, ref, button),
      tabs: [
        for (final tab in _tabs)
          QuietTab(
            label: tab.label,
            icon: tab.icon,
            selectedIcon: tab.selectedIcon,
          ),
      ],
    );
    _barStage.copy = welcome ? null : bar(isDouble: true);
    return TourStarter(
      onHome: shell.currentIndex == 0,
      child: Scaffold(
        // Content scrolls out behind the floating tab bar.
        extendBody: true,
        // One wash behind all the tabs: were each to draw its own, a swipe
        // would show the edge where two of them meet.
        body: SharedWash(
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Kept, not removed: the tabs are ready when setup closes.
              Offstage(
                offstage: welcome,
                child: _ClearFloatingBar(child: shell),
              ),
              if (welcome) const WelcomeView(),
              TabHintView(hint: _tabs[shell.currentIndex].hint),
            ],
          ),
        ),
        bottomNavigationBar: welcome
            ? null
            : BarSpot(stage: _barStage, child: bar()),
      ),
    );
  }
}

/// With `extendBody`, the body's padding includes the floating bar but its
/// view padding doesn't, and nested Scaffolds place their floating buttons by
/// view padding. Lift it so those buttons sit above the bar.
///
/// Also fades the page out from the top of the glass to its foot, so it shows
/// through the bar but leaves no words around the gesture handle. Fading the
/// page itself, not painting over it, leaves the wash whole.
class _ClearFloatingBar extends StatelessWidget {
  const _ClearFloatingBar({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        viewPadding: media.viewPadding.copyWith(bottom: media.padding.bottom),
      ),
      child: UnderBar(
        top: media.size.height - media.padding.bottom + QuietTabBar.gap,
        stage: _barStage,
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (rect) {
            final glass = rect.bottom - media.padding.bottom + QuietTabBar.gap;
            return LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: const [Colors.white, Colors.transparent],
            ).createShader(
              Rect.fromLTRB(
                rect.left,
                glass,
                rect.right,
                glass + QuietTabBar.height,
              ),
            );
          },
          child: child,
        ),
      ),
    );
  }
}
