import 'dart:async';

import 'package:captain_link/models/app_user.dart';
import 'package:captain_link/models/user_role.dart';
import 'package:captain_link/providers/session_provider.dart';
import 'package:flutter_test/flutter_test.dart';

/// SessionProvider follows sign-in (uid) and then the user doc (role).
void main() {
  late StreamController<String?> uid;
  late StreamController<AppUser?> doc;
  late SessionProvider session;

  setUp(() {
    uid = StreamController<String?>();
    doc = StreamController<AppUser?>();
    session = SessionProvider(
      uidChanges: uid.stream,
      watchUser: (_) => doc.stream,
    );
  });

  test('starts loading, then signed out', () async {
    expect(session.loading, isTrue);
    uid.add(null);
    await pumpEventQueue();
    expect(session.loading, isFalse);
    expect(session.role, isNull);
  });

  test('signed in: waits for the doc, then has the role', () async {
    uid.add('u1');
    await pumpEventQueue();
    expect(session.loading, isTrue); // knows uid, not the role yet

    doc.add(null); // doc not written yet (just signed up)
    await pumpEventQueue();
    expect(session.loading, isTrue);

    doc.add(
      const AppUser(
        uid: 'u1',
        name: 'A',
        email: 'a@x.co',
        role: UserRole.client,
      ),
    );
    await pumpEventQueue();
    expect(session.loading, isFalse);
    expect(session.role, UserRole.client);
  });

  group('missing profile', () {
    late StreamController<String?> uid2;
    late StreamController<AppUser?> doc2;
    late SessionProvider s2;
    var signedOut = 0;

    setUp(() {
      uid2 = StreamController<String?>();
      doc2 = StreamController<AppUser?>();
      signedOut = 0;
      s2 = SessionProvider(
        uidChanges: uid2.stream,
        watchUser: (_) => doc2.stream,
        onMissingProfile: () async => signedOut++,
        profileGrace: const Duration(milliseconds: 50),
      );
    });

    test('no profile within the grace time: sign out with a notice', () async {
      uid2.add('u1');
      doc2.add(null);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(signedOut, 1);
      expect(s2.profileMissing, isTrue);
      s2.clearNotice();
      expect(s2.profileMissing, isFalse);
    });

    test('a profile that arrives in time: nothing happens', () async {
      uid2.add('u1');
      doc2.add(null); // just signed up, the profile is on its way
      await pumpEventQueue();
      doc2.add(
        const AppUser(
          uid: 'u1',
          name: 'Sam',
          email: 's@x.co',
          role: UserRole.coach,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(signedOut, 0);
      expect(s2.loading, isFalse);
      expect(s2.profileMissing, isFalse);
    });
  });
}
