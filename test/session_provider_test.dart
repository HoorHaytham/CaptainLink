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
}
