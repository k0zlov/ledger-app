import 'package:ledger_server/src/generated/protocol.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod(
    'Ledger email registration',
    (sessionBuilder, endpoints) {
      test(
        'commits the validated full name before returning the session',
        () async {
          final session = sessionBuilder.build();
          addTearDown(session.close);
          String? code;
          session.serverpod.initializeAuthServices(
            tokenManagerBuilders: [
              JwtConfig(
                algorithm: JwtAlgorithm.hmacSha512(
                  SecretKey('test-only-registration-signing-key'),
                ),
                refreshTokenHashPepper: 'test-only-registration-refresh-pepper',
              ),
            ],
            identityProviderBuilders: [
              EmailIdpConfig(
                secretHashPepper: 'test-only-registration-email-pepper',
                sendRegistrationVerificationCode:
                    (
                      _, {
                      required email,
                      required accountRequestId,
                      required verificationCode,
                      required transaction,
                    }) {
                      code = verificationCode;
                    },
              ),
            ],
          );

          const email = 'registration-audit@example.com';
          const password = 'TestRegistration123!';
          final request = await endpoints.emailIdp.startRegistration(
            sessionBuilder,
            email: email,
          );
          final token = await endpoints.emailIdp.verifyRegistrationCode(
            sessionBuilder,
            accountRequestId: request,
            verificationCode: code!,
          );
          await expectLater(
            endpoints.emailIdp.finishRegistration(
              sessionBuilder,
              registrationToken: token,
              password: password,
              fullName: '  ',
            ),
            throwsA(isA<UserProfileValidationException>()),
          );

          final auth = await endpoints.emailIdp.finishRegistration(
            sessionBuilder,
            registrationToken: token,
            password: password,
            fullName: '  Ledger Audit  ',
          );
          final profiles = AuthServices.instance.userProfiles;
          final profile = await profiles.findUserProfileByUserId(
            session,
            auth.authUserId,
          );
          expect(profile.email, email);
          expect(profile.fullName, 'Ledger Audit');

          final signedIn = await endpoints.emailIdp.login(
            sessionBuilder,
            email: email,
            password: password,
          );
          expect(signedIn.authUserId, auth.authUserId);
        },
      );
    },
    ephemeralDatabase: true,
    rollbackDatabase: RollbackDatabase.disabled,
  );
}
