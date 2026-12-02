import 'package:ledger_server/src/auth/session_user.dart';
import 'package:ledger_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

class UserProfileEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<UserProfileModel> setFullName(Session session, String fullName) async {
    final owner = requireAuthUserId(session);
    return AuthServices.instance.userProfiles.changeFullName(
      session,
      owner,
      validatedFullName(fullName),
    );
  }
}

String validatedFullName(String value) {
  final name = value.trim();
  if (name.isEmpty || name.length > 100 || name.contains('\u0000')) {
    throw UserProfileValidationException(
      message: 'Enter a name of 1 to 100 characters.',
    );
  }
  return name;
}
