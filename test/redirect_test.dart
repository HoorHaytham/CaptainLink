import 'package:captain_link/app/redirect.dart';
import 'package:captain_link/models/user_role.dart';
import 'package:flutter_test/flutter_test.dart';

/// Checks the route guard in lib/app/redirect.dart.
/// Run with:  flutter test test/redirect_test.dart
void main() {
  test('while loading, everyone waits on the splash screen', () {
    expect(
      appRedirect(role: null, location: coachHome, loading: true),
      splashPath,
    );
    expect(
      appRedirect(role: null, location: splashPath, loading: true),
      isNull,
    );
  });
  test('after loading, splash sends you on', () {
    expect(appRedirect(role: null, location: splashPath), loginPath);
    expect(appRedirect(role: UserRole.coach, location: splashPath), coachHome);
  });

  group('signed out', () {
    test('can open login and sign up', () {
      expect(appRedirect(role: null, location: loginPath), isNull);
      expect(appRedirect(role: null, location: signUpPath), isNull);
    });
    test('is sent to login from any app page', () {
      expect(appRedirect(role: null, location: coachHome), loginPath);
      expect(appRedirect(role: null, location: '/client/plan'), loginPath);
    });
  });

  group('coach', () {
    test('can open coach pages', () {
      expect(appRedirect(role: UserRole.coach, location: coachHome), isNull);
      expect(
        appRedirect(role: UserRole.coach, location: '/coach/library'),
        isNull,
      );
    });
    test('is sent home from login and from client pages', () {
      expect(appRedirect(role: UserRole.coach, location: loginPath), coachHome);
      expect(
        appRedirect(role: UserRole.coach, location: '/client/plan'),
        coachHome,
      );
    });
  });

  group('client', () {
    test('can open client pages, including nested ones', () {
      expect(appRedirect(role: UserRole.client, location: clientHome), isNull);
      expect(
        appRedirect(role: UserRole.client, location: '/client/home/profile'),
        isNull,
      );
    });
    test('is sent home from sign up and from coach pages', () {
      expect(
        appRedirect(role: UserRole.client, location: signUpPath),
        clientHome,
      );
      expect(
        appRedirect(role: UserRole.client, location: '/coach/clients'),
        clientHome,
      );
    });
  });
}
