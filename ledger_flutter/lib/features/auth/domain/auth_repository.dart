import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

typedef AuthenticatedUser = ({UserProfileModel profile, UserSettings settings});
typedef SignInInput = ({String email, String password, bool remember});
typedef VerifyCodeInput = ({UuidValue id, String code});
typedef FinishRegistrationInput = ({
  String token,
  String password,
  String name,
});
typedef ResetPasswordInput = ({String token, String password});

abstract interface class AuthRepository {
  UuidValue? get userId;
  Stream<UuidValue?> get sessionChanges;
  Stream<UuidValue> get rejectedSessions;

  Future<Either<Failure, Unit>> restoreSession();
  Future<Either<Failure, AuthenticatedUser>> initializeUser();
  Future<Either<Failure, Unit>> signOut();
  Future<Either<Failure, Unit>> signIn(SignInInput input);
  Future<Either<Failure, UuidValue>> startRegistration(String email);
  Future<Either<Failure, String>> verifyRegistration(VerifyCodeInput input);
  Future<Either<Failure, Unit>> finishRegistration(
    FinishRegistrationInput input,
  );
  Future<Either<Failure, UuidValue>> startRecovery(String email);
  Future<Either<Failure, String>> verifyRecovery(VerifyCodeInput input);
  Future<Either<Failure, Unit>> resetPassword(ResetPasswordInput input);
}
