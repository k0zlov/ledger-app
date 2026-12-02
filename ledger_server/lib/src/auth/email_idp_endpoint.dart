import 'package:ledger_server/src/auth/user_profile_endpoint.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

/// By extending [EmailOtpIdpBaseEndpoint], the email identity provider
/// endpoints, including the passwordless sign-in with one-time passwords, are
/// made available on the server and enable the corresponding sign-in widget on
/// the client.
///
/// Extend [EmailIdpBaseEndpoint] instead for the password based sign-in only.
class EmailIdpEndpoint extends EmailOtpIdpBaseEndpoint {
  @override
  Future<AuthSuccess> finishRegistration(
    Session session, {
    required String registrationToken,
    required String password,
    String? fullName,
  }) async {
    if (fullName == null) {
      return super.finishRegistration(
        session,
        registrationToken: registrationToken,
        password: password,
      );
    }

    final name = validatedFullName(fullName);
    return session.db.transaction((transaction) async {
      final result = await emailIdp.finishRegistration(
        session,
        registrationToken: registrationToken,
        password: password,
        transaction: transaction,
      );
      await AuthServices.instance.userProfiles.changeFullName(
        session,
        result.authUserId,
        name,
        transaction: transaction,
      );
      return result;
    });
  }
}
