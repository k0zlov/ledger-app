# Ledger RPC client

This Dart package contains the generated Serverpod RPC client, protocol models,
and typed exceptions used by `ledger_flutter`. It shares dependency resolution
with the rest of the workspace.

Make API changes in `ledger_server` endpoint and `*.spy.yaml` source files.
The Serverpod runner regenerates this package, with `serverpod generate` in
`ledger_server` as the fallback. Run `dart analyze --fatal-infos` here to check
the package.
