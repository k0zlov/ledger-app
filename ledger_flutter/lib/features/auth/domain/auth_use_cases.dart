import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/use_cases/use_case.dart';
import 'package:ledger/features/auth/domain/auth_repository.dart';
import 'package:ledger_client/ledger_client.dart';

final class RestoreSession implements UseCase<Unit, NoParams> {
  const RestoreSession(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) =>
      _repository.restoreSession();
}

final class InitializeUser implements UseCase<AuthenticatedUser, NoParams> {
  const InitializeUser(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, AuthenticatedUser>> call(NoParams params) =>
      _repository.initializeUser();
}

final class SignOut implements UseCase<Unit, NoParams> {
  const SignOut(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) => _repository.signOut();
}

final class SignIn implements UseCase<Unit, SignInInput> {
  const SignIn(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(SignInInput params) =>
      _repository.signIn(params);
}

final class StartRegistration implements UseCase<UuidValue, String> {
  const StartRegistration(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, UuidValue>> call(String params) =>
      _repository.startRegistration(params);
}

final class VerifyRegistration implements UseCase<String, VerifyCodeInput> {
  const VerifyRegistration(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, String>> call(VerifyCodeInput params) =>
      _repository.verifyRegistration(params);
}

final class FinishRegistration
    implements UseCase<Unit, FinishRegistrationInput> {
  const FinishRegistration(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(FinishRegistrationInput params) =>
      _repository.finishRegistration(params);
}

final class StartRecovery implements UseCase<UuidValue, String> {
  const StartRecovery(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, UuidValue>> call(String params) =>
      _repository.startRecovery(params);
}

final class VerifyRecovery implements UseCase<String, VerifyCodeInput> {
  const VerifyRecovery(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, String>> call(VerifyCodeInput params) =>
      _repository.verifyRecovery(params);
}

final class ResetPassword implements UseCase<Unit, ResetPasswordInput> {
  const ResetPassword(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(ResetPasswordInput params) =>
      _repository.resetPassword(params);
}
