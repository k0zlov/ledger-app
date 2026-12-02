import 'package:ledger_client/ledger_client.dart';

final class TransactionProvider {
  const TransactionProvider(this._client);

  final Client _client;

  Future<TransactionPage> getAll(TransactionFilter filter) =>
      _client.transaction.getAll(filter);

  Future<TransactionDetails> get(int id) => _client.transaction.get(id);

  Future<TransactionDetails> create(CreateTransactionRequest request) =>
      _client.transaction.create(request);

  Future<TransactionDetails> update(
    ({int id, UpdateTransactionRequest request}) input,
  ) => _client.transaction.update(input.id, input.request);

  Future<void> delete(int id) => _client.transaction.delete(id);
}
