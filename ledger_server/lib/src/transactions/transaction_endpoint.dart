import 'package:ledger_server/src/generated/protocol.dart';
import 'package:ledger_server/src/transactions/transaction_service.dart';
import 'package:serverpod/serverpod.dart';

class TransactionEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<TransactionPage> getAll(Session session, TransactionFilter filter) =>
      TransactionService.getAll(session, filter);

  Future<TransactionDetails> get(Session session, int id) =>
      TransactionService.get(session, id);

  Future<TransactionDetails> create(
    Session session,
    CreateTransactionRequest request,
  ) => TransactionService.create(session, request);

  Future<TransactionDetails> update(
    Session session,
    int id,
    UpdateTransactionRequest request,
  ) => TransactionService.update(session, id, request);

  Future<void> delete(Session session, int id) =>
      TransactionService.delete(session, id);
}
