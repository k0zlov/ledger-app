import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  const Failure(this.message, {required this.reason, this.field});

  final String message;
  final String reason;
  final String? field;

  @override
  List<Object?> get props => [message, reason, field];
}

final class NetworkFailure extends Failure {
  const NetworkFailure(super.message, {required super.reason, super.field});
}

final class ServerFailure extends Failure {
  const ServerFailure(super.message, {required super.reason, super.field});
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {required super.reason, super.field});
}

final class AuthenticationFailure extends Failure {
  const AuthenticationFailure(
    super.message, {
    required super.reason,
    super.field,
  });
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message, {required super.reason, super.field});
}

final class ConflictFailure extends Failure {
  const ConflictFailure(super.message, {required super.reason, super.field});
}

final class UnknownFailure extends Failure {
  const UnknownFailure(super.message, {required super.reason, super.field});
}
