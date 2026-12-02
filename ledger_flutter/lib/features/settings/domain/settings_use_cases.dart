import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/use_cases/use_case.dart';
import 'package:ledger/features/settings/domain/settings_repository.dart';
import 'package:ledger_client/ledger_client.dart';

final class GetUserSettingsUseCase implements UseCase<UserSettings, NoParams> {
  const GetUserSettingsUseCase(this._repository);
  final SettingsRepository _repository;

  @override
  Future<Either<Failure, UserSettings>> call(NoParams params) =>
      _repository.get();
}

final class UpdateUserSettingsUseCase
    implements UseCase<UserSettings, UpdateUserSettingsRequest> {
  const UpdateUserSettingsUseCase(this._repository);
  final SettingsRepository _repository;

  @override
  Future<Either<Failure, UserSettings>> call(
    UpdateUserSettingsRequest params,
  ) => _repository.update(params);
}
