# Ledger Serverpod server

The backend implements email authentication, profile registration, atomic user
initialization, settings, accounts, categories, transactions, budgets, Dashboard,
and Analytics. Financial endpoints derive ownership from the authenticated
session. Endpoints delegate to feature services, and the generated ORM and
parameterized queries implement persistence. See [DATABASE.md](DATABASE.md) for
the data model, financial arithmetic, and transaction lock order.

## Local development

Resolve dependencies at the workspace root with `flutter pub get`. From this
package, run `serverpod start` or `serverpod runner start`. Pending migrations
apply at runner startup. Use `serverpod runner status` for the active API address.

`config/development.yaml` configures embedded PostgreSQL using
`.serverpod/development/pgdata`. Integration tests use their own embedded database
settings from `config/test.yaml` and require no Docker. Keep
`config/passwords.yaml` and its local database and authentication secrets out of
version control. Serverpod reads JWT secrets through `JwtConfigFromPasswords`.

The email identity provider writes verification and password recovery codes to
server logs in development. Read them from the attached development runner for a
dedicated test account. Serverpod's staging and production configuration uses
its Cloud email service, which requires a working production setup and separate
verification. Keep development logs and session data private.

## Generate and verify

Change endpoint or `*.spy.yaml` source files. The running Serverpod runner
regenerates the server, client, and integration helpers. If generation cannot
run through the runner, use `serverpod generate` here. Use the Serverpod
migration tools when a schema change is required.

```sh
dart analyze --fatal-infos
dart test
```

See the [workspace README](../README.md) for local Flutter startup and platform
scope.
