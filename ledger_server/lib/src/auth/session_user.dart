import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

UuidValue requireAuthUserId(Session session) {
  final authUserId = session.authenticated?.authUserId;
  if (authUserId == null) {
    throw NotAuthorizedException(
      reason: AuthenticationFailureReason.unauthenticated,
    );
  }
  return authUserId;
}
