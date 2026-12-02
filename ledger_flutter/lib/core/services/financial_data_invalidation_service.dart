import 'dart:async';

import 'package:ledger_client/ledger_client.dart';

/// Signals confirmed financial mutations to retained branches for one user.
final class FinancialDataInvalidationService {
  final _changes =
      StreamController<
        ({UuidValue owner, bool references, bool budgetsOnly})
      >.broadcast();

  Stream<UuidValue> changesFor(UuidValue owner) => _changes.stream
      .where((change) => change.owner == owner)
      .map((change) => change.owner);

  /// Account and category edits can change names, availability, and styling.
  Stream<UuidValue> referenceChangesFor(UuidValue owner) => _changes.stream
      .where((change) => change.owner == owner && change.references)
      .map((change) => change.owner);

  Stream<UuidValue> analyticsChangesFor(UuidValue owner) => _changes.stream
      .where((change) => change.owner == owner && !change.budgetsOnly)
      .map((change) => change.owner);

  void notify(
    UuidValue owner, {
    bool references = false,
    bool budgetsOnly = false,
  }) => _changes.add(
    (owner: owner, references: references, budgetsOnly: budgetsOnly),
  );

  Future<void> dispose() => _changes.close();
}
