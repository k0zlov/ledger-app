import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/infrastructure/serverpod_failures.dart';
import 'package:ledger/features/settings/data/settings_provider.dart';
import 'package:ledger/features/settings/domain/settings_repository.dart';
import 'package:ledger_client/ledger_client.dart';

final class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._provider);
  final SettingsProvider _provider;

  @override
  Future<Either<Failure, UserSettings>> get() => runServerpod(_provider.get);

  @override
  Future<Either<Failure, UserSettings>> update(
    UpdateUserSettingsRequest request,
  ) => runServerpod(() => _provider.update(request));
}
