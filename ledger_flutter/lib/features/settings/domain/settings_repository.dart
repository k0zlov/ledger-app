import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger_client/ledger_client.dart';

abstract interface class SettingsRepository {
  Future<Either<Failure, UserSettings>> get();
  Future<Either<Failure, UserSettings>> update(
    UpdateUserSettingsRequest request,
  );
}
