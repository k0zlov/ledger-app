import 'package:ledger_server/src/accounts/account_service.dart';
import 'package:ledger_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';

class AccountEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<List<AccountSummary>> getAll(
    Session session, {
    bool? includeArchived,
  }) =>
      AccountService.getAll(session, includeArchived: includeArchived ?? false);

  Future<AccountSummary> get(Session session, int id) =>
      AccountService.get(session, id);

  Future<AccountSummary> create(
    Session session,
    CreateAccountRequest request,
  ) => AccountService.create(session, request);

  Future<AccountSummary> update(
    Session session,
    int id,
    UpdateAccountRequest request,
  ) => AccountService.update(session, id, request);

  Future<AccountSummary> archive(Session session, int id) =>
      AccountService.archive(session, id);

  Future<AccountSummary> restore(Session session, int id) =>
      AccountService.restore(session, id);
}
