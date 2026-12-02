# Ledger Flutter app

This package implements Ledger's personal finance UI. Run the Serverpod backend
first using the [workspace setup](../README.md).

## Architecture

Features keep presentation, domain contracts and use cases, and data adapters
within their feature directories. The use case contract returns
`Either<Failure, T>`. Data adapters reuse the generated Serverpod protocol and
map RPC errors into the app's Failure types.

`di_container.dart` owns manual get_it registrations. Typed GoRouter routes
delegate composition to ScreenFactory. ScreenFactory creates screen-scoped
Cubits through BlocProvider and passes collaborators through constructors.
Application owns `MaterialApp.router`, and AuthCubit holds the current user's
session and application settings. The retained shell supports desktop sidebar
and mobile bottom navigation. LedgerTheme and the shared UI kit supply the
visual system.

Successful changes publish an owner-scoped financial data change. Visible
branches refresh their relevant queries. Inactive branches reload once when
reselected. A budget-only change refreshes the Dashboard budget preview and
Budgets. Account and category updates invalidate active form selections and
historical display data. Explicit navigation handoffs apply the supplied
month, account, and category scope to the retained Transactions branch.
Sign-out disposes the authenticated branch state.

## Tooling

Run these from `ledger_flutter` with the workspace dependencies resolved.

```sh
dart run build_runner build
flutter gen-l10n
dart analyze --fatal-infos
flutter test
flutter build web
flutter build macos --debug
```

Edit the typed route source and the English and Ukrainian ARB files in
`lib/l10n`. The generators produce the route and localization Dart files.
The main entry point is `lib/main.dart`. The Serverpod runner launches
`lib/driver.dart` for development tooling.

The app defaults to the API address in `assets/config.json`. Use
`--dart-define=SERVER_URL=...` to set an explicit address for a standalone run.
Remember Me stores the session using platform secure storage where available.
The macOS local build uses the app-local Keychain. Unchecked sessions stay in
memory, including refreshed credentials.
