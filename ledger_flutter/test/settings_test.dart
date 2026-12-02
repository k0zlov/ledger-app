import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ledger/application.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/formatting/currency_codes.dart';
import 'package:ledger/core/formatting/ledger_calendar.dart';
import 'package:ledger/core/formatting/ledger_money.dart';
import 'package:ledger/core/navigation/application_shell.dart';
import 'package:ledger/core/theme/app_theme.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/controls/ledger_controls.dart';
import 'package:ledger/core/use_cases/use_case.dart';
import 'package:ledger/features/auth/view/auth_state.dart';
import 'package:ledger/features/settings/data/settings_provider.dart';
import 'package:ledger/features/settings/data/settings_repository_impl.dart';
import 'package:ledger/features/settings/domain/settings_use_cases.dart';
import 'package:ledger/features/settings/view/settings_screen.dart';
import 'package:ledger/generated/app_localizations.dart';
import 'package:ledger/l10n/currency_names.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'auth_fixture.dart';
import 'transactions_fixture.dart';

class _Endpoint extends Mock implements EndpointUserSettings {}

final _first = UuidValue.fromString('5cc1d5b4-bd45-4831-8709-17600cdd2fe1');
final _second = UuidValue.fromString('65a1cc6d-92f1-4f4e-9edb-e4c665c22baf');

MockAuthRepository _auth(UuidValue owner, {Stream<UuidValue?>? sessions}) {
  final user = authUser(owner);
  final repo = MockAuthRepository();
  when(() => repo.userId).thenReturn(owner);
  when(
    () => repo.sessionChanges,
  ).thenAnswer((_) => sessions ?? const Stream.empty());
  when(() => repo.rejectedSessions).thenAnswer((_) => const Stream.empty());
  when(repo.restoreSession).thenAnswer((_) async => right(unit));
  when(repo.initializeUser).thenAnswer((_) async => right(user));
  return repo;
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    registerFallbackValue(UpdateUserSettingsRequest());
  });

  test(
    'Settings use cases use generated RPCs and preserve typed failures',
    () async {
      final client = MockLedgerClient();
      final endpoint = _Endpoint();
      final current = authUser(_first).settings;
      when(() => client.userSettings).thenReturn(endpoint);
      when(endpoint.get).thenAnswer((_) async => current);
      when(() => endpoint.update(any())).thenThrow(
        UserSettingsValidationException(
          field: 'currency',
          message: 'Choose a supported currency code.',
        ),
      );
      final repo = SettingsRepositoryImpl(SettingsProvider(client));
      final result = await GetUserSettingsUseCase(repo)(NoParams());
      expect(result.getRight().toNullable(), same(current));
      final request = UpdateUserSettingsRequest(currency: 'bad');
      final update = await UpdateUserSettingsUseCase(repo)(request);
      expect(
        update.getLeft().toNullable(),
        isA<ValidationFailure>().having(
          (failure) => failure.field,
          'field',
          'currency',
        ),
      );
      verify(() => endpoint.update(request)).called(1);
    },
  );

  test(
    'initialization is authoritative and serial saves send only changed fields',
    () async {
      final repo = MockSettingsRepository();
      final initial = authUser(_first).settings;
      final currency = Completer<Either<Failure, UserSettings>>();
      final pending = <UpdateUserSettingsRequest>[];
      when(() => repo.update(any())).thenAnswer((invocation) async {
        final request =
            invocation.positionalArguments.single as UpdateUserSettingsRequest;
        pending.add(request);
        return pending.length == 1
            ? currency.future
            : right(
                initial.copyWith(
                  currency: 'EUR',
                  locale: 'uk',
                  monthlyReportsEnabled: true,
                ),
              );
      });
      final auth = authCubit(_auth(_first), settings: repo);
      addTearDown(auth.close);
      await auth.initialize();
      expect((auth.state as AuthReady).user.settings.currency, 'UAH');
      verifyNever(repo.get);
      var routerNotifications = 0;
      auth.routerRefresh.addListener(() => routerNotifications++);

      final first = auth.updateSettings(
        UpdateUserSettingsRequest(currency: 'EUR'),
      );
      final second = auth.updateSettings(
        UpdateUserSettingsRequest(
          currency: 'EUR',
          locale: 'uk',
          monthlyReportsEnabled: true,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(pending, hasLength(1));
      expect((auth.state as AuthReady).user.settings.currency, 'UAH');
      expect((auth.state as AuthReady).savingSettings, isTrue);
      currency.complete(right(initial.copyWith(currency: 'EUR')));
      await Future.wait([first, second]);
      final saved = auth.state as AuthReady;
      expect(saved.user.settings.currency, 'EUR');
      expect(saved.user.settings.locale, 'uk');
      expect(saved.user.settings.monthlyReportsEnabled, isTrue);
      expect(saved.user.settings.theme, initial.theme);
      expect(saved.user.settings.dateFormat, initial.dateFormat);
      expect(
        saved.user.settings.budgetAlertsEnabled,
        initial.budgetAlertsEnabled,
      );
      expect(saved.savingSettings, isFalse);
      expect(saved.settingsFailure, isNull);
      expect(routerNotifications, 0);
      expect(pending[0].currency, 'EUR');
      expect(pending[0].locale, isNull);
      expect(pending[1].currency, isNull);
      expect(pending[1].locale, 'uk');
      expect(pending[1].monthlyReportsEnabled, isTrue);
    },
  );

  test('failed settings keep confirmed values and reload recovers', () async {
    final repo = MockSettingsRepository();
    final initial = authUser(_first).settings;
    when(
      () => repo.update(any()),
    ).thenAnswer((_) async => left(transactionsTestFailure));
    when(repo.get).thenAnswer(
      (_) async => right(
        initial.copyWith(
          dateFormat: DateFormatType.yearMonthDay,
          theme: AppThemeMode.system,
        ),
      ),
    );
    final auth = authCubit(_auth(_first), settings: repo);
    addTearDown(auth.close);
    await auth.initialize();
    await auth.updateSettings(
      UpdateUserSettingsRequest(theme: AppThemeMode.light),
    );
    expect((auth.state as AuthReady).settingsFailure, transactionsTestFailure);
    expect((auth.state as AuthReady).user.settings.theme, AppThemeMode.dark);
    await auth.refreshSettings();
    final refreshed = auth.state as AuthReady;
    expect(refreshed.settingsFailure, isNull);
    expect(refreshed.user.settings.theme, AppThemeMode.system);
    expect(refreshed.user.settings.dateFormat, DateFormatType.yearMonthDay);
  });

  test(
    'discard in-flight responses and queued updates from a signed-out owner',
    () async {
      final repo = MockSettingsRepository();
      final sessions = StreamController<UuidValue?>.broadcast();
      addTearDown(sessions.close);
      final backendAuth = _auth(_first, sessions: sessions.stream);
      when(backendAuth.signOut).thenAnswer((_) async => right(unit));
      final pending = Completer<Either<Failure, UserSettings>>();
      when(() => repo.update(any())).thenAnswer((_) => pending.future);
      final auth = authCubit(backendAuth, settings: repo);
      addTearDown(auth.close);
      await auth.initialize();
      final a = auth.updateSettings(UpdateUserSettingsRequest(currency: 'EUR'));
      final b = auth.updateSettings(UpdateUserSettingsRequest(locale: 'uk'));
      await Future<void>.delayed(Duration.zero);

      await auth.signOut();
      expect(auth.state, isA<AuthSignedOut>());
      final other = authUser(_second, theme: AppThemeMode.system);
      when(() => backendAuth.userId).thenReturn(_second);
      when(backendAuth.initializeUser).thenAnswer((_) async => right(other));
      sessions.add(_second);
      await Future<void>.delayed(Duration.zero);
      expect((auth.state as AuthReady).user.settings.authUserId, _second);
      pending.complete(
        right(authUser(_first).settings.copyWith(currency: 'EUR')),
      );
      await Future.wait([a, b]);
      expect((auth.state as AuthReady).user.settings, same(other.settings));
      verify(() => repo.update(any())).called(1);
    },
  );

  for (final (width, language) in [
    (320.0, 'uk'),
    (390.0, 'en'),
    (840.0, 'uk'),
    (1024.0, 'uk'),
    (1440.0, 'en'),
  ]) {
    testWidgets('localized Settings fit $width in $language', (tester) async {
      _viewport(tester, width);
      final locale = Locale(language);
      final initial = authUser(_first).settings.copyWith(locale: language);
      final l10n = lookupAppLocalizations(locale);
      final updates = <UpdateUserSettingsRequest>[];
      var signedOut = false;
      await _mount(
        tester,
        settings: initial,
        onUpdate: updates.add,
        onSignOut: () => signedOut = true,
      );
      expect(find.text(l10n.settings), findsOneWidget);
      expect(find.text(l10n.general), findsOneWidget);
      expect(find.text(l10n.appearance), findsOneWidget);
      final selector = tester.widget<LedgerSegmentedControl<AppThemeMode>>(
        find.byType(LedgerSegmentedControl<AppThemeMode>),
      );
      expect(selector.choices.map((choice) => choice.value), [
        AppThemeMode.system,
        AppThemeMode.light,
        AppThemeMode.dark,
      ]);
      await tester.ensureVisible(find.text(l10n.light));
      await tester.tap(find.text(l10n.light));
      expect(updates.single.theme, AppThemeMode.light);

      final switches = tester
          .widgetList<LedgerSwitch>(find.byType(LedgerSwitch))
          .toList();
      expect(switches, hasLength(3));
      switches[0].onChanged?.call(false);
      switches[1].onChanged?.call(true);
      expect(updates[1].budgetAlertsEnabled, isFalse);
      expect(updates[2].monthlyReportsEnabled, isTrue);
      expect(switches[2].onChanged, isNull);

      for (final label in [
        l10n.exportTransactions,
        l10n.importData,
        l10n.deleteAccount,
      ]) {
        final disabled = find.widgetWithText(
          LedgerButton,
          '$label · ${l10n.unavailable}',
        );
        expect(tester.widget<LedgerButton>(disabled).onPressed, isNull);
      }
      await tester.scrollUntilVisible(
        find.text(l10n.signOut).hitTestable(),
        300,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.signOut));
      expect(signedOut, isTrue);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'currency picker filters the full allowlist and sends display currency only',
    (tester) async {
      _viewport(tester, 390);
      final initial = authUser(_first).settings.copyWith(locale: 'uk');
      final changes = <UpdateUserSettingsRequest>[];
      await _mount(tester, settings: initial, onUpdate: changes.add);
      expect(
        ledgerCurrencyCodes.difference(
          currencyDisplayNames['uk']!.keys.toSet(),
        ),
        isEmpty,
      );
      await tester.tap(find.text('UAH'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'швейцар');
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('CHF'));
      await tester.pumpAndSettle();
      expect(changes.single.currency, 'CHF');
      expect(changes.single.locale, isNull);
      final changed = LedgerMoney.format(37450, currency: 'CHF', locale: 'uk');
      final old = LedgerMoney.format(37450, currency: 'UAH', locale: 'uk');
      expect(changed, contains('374,50'));
      expect(old, contains('374,50'));
      expect(changed, isNot(old));
      expect(
        LedgerCalendar.formatDate(
          DateTime.utc(2026, 12),
          format: DateFormatType.yearMonthDay,
          locale: 'uk',
        ),
        '2026-12-01',
      );
    },
  );
}

void _viewport(WidgetTester tester, double width) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(width, 1024);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> _mount(
  WidgetTester tester, {
  required UserSettings settings,
  required ValueChanged<UpdateUserSettingsRequest> onUpdate,
  VoidCallback? onSignOut,
}) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light,
    locale: Locale(settings.locale),
    localizationsDelegates: Application.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: LedgerShellLayout(
        wide: tester.view.physicalSize.width >= 840,
        child: SettingsScreen(
          settings: settings,
          saving: false,
          onUpdate: onUpdate,
          onReload: () {},
          onBack: () {},
          onCategories: () {},
          onSignOut: onSignOut ?? () {},
        ),
      ),
    ),
  ),
);
