import 'package:ledger_client/ledger_client.dart';

final class AccountProvider {
  const AccountProvider(this._client);

  final Client _client;

  Future<List<AccountSummary>> getAll(bool includeArchived) =>
      _client.account.getAll(includeArchived: includeArchived);

  Future<AccountSummary> get(int id) => _client.account.get(id);

  Future<AccountSummary> create(CreateAccountRequest request) =>
      _client.account.create(request);

  Future<AccountSummary> update(int id, UpdateAccountRequest request) =>
      _client.account.update(id, request);

  Future<AccountSummary> archive(int id) => _client.account.archive(id);

  Future<AccountSummary> restore(int id) => _client.account.restore(id);
}
