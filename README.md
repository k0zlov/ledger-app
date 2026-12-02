# Ledger v2

Ledger is a personal finance and budgeting application built for a university
diploma project. It uses Flutter 3.50.0, Dart 3.14.0, Serverpod 4.1.2, and
PostgreSQL. Local development and integration tests use embedded PostgreSQL.

## MVP features

- Email registration, verification, sign-in, password recovery, and JWT sessions
- Dashboard with current balances, monthly cash flow, recent transactions, and budgets
- Income, expenses, and transfers with search, filters, and pagination
- Accounts and income or expense categories with archiving and historical references
- Monthly category budgets with actual spending and overspending
- Spending analytics with monthly history and account or category drill-down
- English and Ukrainian, light and dark themes, and responsive navigation

## Workspace

| Package | Purpose |
| --- | --- |
| [ledger_flutter](ledger_flutter/README.md) | Flutter app, feature architecture, and UI kit |
| [ledger_server](ledger_server/README.md) | Serverpod endpoints, business services, database, and integration tests |
| [ledger_client](ledger_client/README.md) | Generated Dart RPC and protocol package |

## Run locally

Run `flutter pub get` from the repository root. Then start the server from its
package directory.

```sh
cd ledger_server
serverpod start
```

The runner applies pending migrations and can launch the declared Flutter app.
Use `serverpod runner start` from the same directory for a background startup, and
`serverpod runner status` to see the actual ports. The default API is
`http://localhost:8080/`. For a standalone app with the server already running,
run the following from the repository root in a separate terminal.

```sh
cd ledger_flutter
flutter run -d macos --dart-define=SERVER_URL=http://localhost:8080/
```

Substitute `chrome` for `macos` to run in Chrome. Match the URL to the API address
reported by the runner. Serverpod logs verification and recovery codes in
development. Use a dedicated local account and keep codes and logs private.

## Money and dates

Monetary values are stored as signed integers with two decimal places. An amount
of 125.50 is stored as 12550. Every transfer is one transaction with a source and
a destination. The global currency preference changes display formatting and
leaves the stored numbers and balance calculations intact. The app uses a
calendar date for each transaction and UTC timestamps for system events.

Native Dart and PostgreSQL can represent signed 64-bit minor units. JavaScript
web builds can lose precision beyond ±9,007,199,254,740,991 minor units, including
for aggregates. Keep amounts and totals within that range when using the web app.

## Verification

Run `dart analyze --fatal-infos` in each of the three package directories.
Run `dart test` in `ledger_server` and `flutter test` in `ledger_flutter`.
See the package READMEs for generation and build commands.

Chrome and native macOS are verified local demonstration targets. Debug builds
for the iOS simulator and Android also completed. Device and simulator
interaction, Windows, and Linux remain unverified.

## Project boundaries

Forecasting, receipt OCR, CSV import and export, push notifications, scheduled
reports, permanent account deletion, and multi-currency transactions are outside
the MVP. The local email-code workflow is for development. Production still
requires email delivery, HTTPS, managed secrets and key rotation, a database
backup policy, and an explicit browser session security configuration.
