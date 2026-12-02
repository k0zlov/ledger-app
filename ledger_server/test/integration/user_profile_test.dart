import 'package:ledger_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Ledger user profile', (sessionBuilder, endpoints) {
    test('requires authentication', () async {
      await expectLater(
        endpoints.userProfile.setFullName(sessionBuilder, 'A Name'),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test('validates and updates only the authenticated profile', () async {
      final session = sessionBuilder.build();
      addTearDown(session.close);
      session.serverpod.initializeAuthServices(
        tokenManagerBuilders: [
          JwtConfig(
            algorithm: JwtAlgorithm.hmacSha512(
              SecretKey('ledger-test-only-profile-signing-key'),
            ),
            refreshTokenHashPepper: 'ledger-test-only-profile-pepper',
          ),
        ],
      );
      final profiles = AuthServices.instance.userProfiles;

      Future<UuidValue> createProfile(String name, String email) async {
        final user = await AuthUser.db.insertRow(
          session,
          AuthUser(scopeNames: {}),
        );
        final id = user.id!;
        await profiles.createUserProfile(
          session,
          id,
          UserProfileData(fullName: name, email: email),
        );
        return id;
      }

      final owner = await createProfile('Original Name', 'owner@example.com');
      final other = await createProfile('Other Name', 'other@example.com');
      final signedIn = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(
          owner.toString(),
          {},
        ),
      );

      for (final name in ['  ', 'a' * 101]) {
        await expectLater(
          endpoints.userProfile.setFullName(signedIn, name),
          throwsA(isA<UserProfileValidationException>()),
        );
      }
      final profile = await endpoints.userProfile.setFullName(
        signedIn,
        '  Ledger User  ',
      );
      expect(profile.authUserId, owner);
      expect(profile.fullName, 'Ledger User');
      expect(profile.email, 'owner@example.com');
      expect(
        (await profiles.findUserProfileByUserId(session, owner)).fullName,
        'Ledger User',
      );
      expect(
        (await profiles.findUserProfileByUserId(session, other)).fullName,
        'Other Name',
      );
    });
  });
}
