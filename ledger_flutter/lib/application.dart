import 'package:go_router/go_router.dart';
import 'package:ledger/core/theme/app_theme.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/internal/ledger_focus_visibility.dart';
import 'package:ledger/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class Application extends StatelessWidget {
  const Application({
    required this.router,
    this.themeMode = ThemeMode.system,
    this.locale,
    super.key,
  });

  // Ledger uses material_ui, which provides its own localization types for
  // date pickers and Cupertino widgets alongside the Flutter delegates.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = [
    ...AppLocalizations.localizationsDelegates,
    ...GlobalMaterialLocalizations.delegates,
  ];

  final GoRouter router;
  final ThemeMode themeMode;
  final Locale? locale;

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Ledger',
    debugShowCheckedModeBanner: false,
    routerConfig: router,
    builder: (context, child) => LedgerFocusVisibility(child: child!),
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: themeMode,
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: localizationsDelegates,
    themeAnimationDuration: LedgerTheme.light.motion.themeDuration,
    themeAnimationCurve: LedgerTheme.light.motion.themeCurve,
  );
}
