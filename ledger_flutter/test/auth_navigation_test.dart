import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger/application.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/navigation/application_shell.dart';
import 'package:ledger/core/navigation/routes.dart';
import 'package:ledger/core/navigation/screen_factory.dart';
import 'package:ledger/core/theme/ledger_layout.dart';
import 'package:ledger/di_container.dart';
import 'package:ledger/features/auth/domain/auth_repository.dart';
import 'package:ledger/features/dashboard/domain/dashboard_repository.dart';
import 'package:ledger/features/settings/view/settings_screen.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_fixture.dart';
import 'dashboard_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(getIt.reset);

  testWidgets(
    'guard awaits initialization, restores deep link, and removes shell on sign-out',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1440, 1000);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final owner = UuidValue.fromString(
        '5cc1d5b4-bd45-4831-8709-17600cdd2fe1',
      );
      final repository = MockAuthRepository();
      final dashboard = DashboardFixtureRepository();
      final events = StreamController<UuidValue?>.broadcast();
      addTearDown(events.close);
      UuidValue? current;
      final restore = Completer<Either<Failure, Unit>>();
      final prepare = Completer<Either<Failure, AuthenticatedUser>>();
      when(() => repository.userId).thenAnswer((_) => current);
      when(() => repository.sessionChanges).thenAnswer((_) => events.stream);
      when(
        () => repository.rejectedSessions,
      ).thenAnswer((_) => const Stream.empty());
      when(repository.restoreSession).thenAnswer((_) => restore.future);
      when(repository.initializeUser).thenAnswer((_) => prepare.future);
      when(repository.signOut).thenAnswer((_) async {
        current = null;
        events.add(null);
        return right(unit);
      });
      await tester.runAsync(() async {
        await registerDependencies(
          clientFactory: () async => Client('http://localhost:8080/'),
        );
        await getIt.unregister<AuthRepository>();
        getIt.registerSingleton<AuthRepository>(repository);
        await getIt.unregister<DashboardRepository>();
        getIt.registerSingleton<DashboardRepository>(dashboard);
      });

      await tester.pumpWidget(ScreenFactory.renderApplication());
      final router = getIt<GoRouter>()..go(const ForecastRoute().location);
      await tester.pump();
      expect(find.text('Opening Ledger'), findsOneWidget);
      expect(find.byType(LedgerApplicationShell), findsNothing);
      expect(dashboard.requested, isEmpty);

      restore.complete(right(unit));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, const SignInRoute().location);
      expect(find.text('Welcome Back'), findsOneWidget);

      current = owner;
      events.add(owner);
      await tester.pump();
      await tester.pump();
      expect(find.text('Setting Up Ledger'), findsOneWidget);
      expect(find.byType(LedgerApplicationShell), findsNothing);
      expect(dashboard.requested, isEmpty);

      prepare.complete(right(authUser(owner)));
      await tester.pumpAndSettle();
      expect(
        router.state.uri.toString(),
        const AnalyticsRoute(forecast: true).location,
      );
      expect(find.text('Ledger Tester'), findsOneWidget);
      expect(find.text('tester@example.com'), findsOneWidget);
      expect(
        tester.widget<Application>(find.byType(Application)).themeMode,
        ThemeMode.dark,
      );
      final previousShell = tester.element(find.byType(LedgerApplicationShell));

      router.go(const SignUpRoute().location);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, const DashboardRoute().location);
      expect(dashboard.requested, hasLength(1));
      router.go(const SettingsRoute().location);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Sign Out').hitTestable(),
        300,
        scrollable: find.descendant(
          of: find.byType(SettingsScreen),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();
      expect(previousShell.mounted, isFalse);
      expect(find.text('Ledger Tester'), findsNothing);
      expect(
        tester.widget<Application>(find.byType(Application)).themeMode,
        ThemeMode.system,
      );
      router.go(const ForecastRoute().location);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, const SignInRoute().location);
      expect(find.byType(LedgerApplicationShell), findsNothing);
    },
  );

  testWidgets('auth uses a desktop card and a scrollable mobile layout', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 1000);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.runAsync(
      () => registerDependencies(
        clientFactory: () async => Client('http://localhost:8080/'),
        sessionStorage: emptySessionStorage(),
      ),
    );
    await tester.pumpWidget(ScreenFactory.renderApplication());
    await tester.pumpAndSettle();
    final card = find.byKey(const Key('auth-card'));
    expect(tester.getSize(card).width, const LedgerLayout().authCardWidth);
    expect(find.text('Welcome Back'), findsOneWidget);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Hide password'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'draft@example.com');

    tester.view.physicalSize = const Size(390, 420);
    await tester.pumpAndSettle();
    expect(card, findsNothing);
    expect(find.text('Sign in to manage your finances.'), findsOneWidget);
    expect(find.text('draft@example.com'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Sign Up'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(find.text('Create Your Account'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
