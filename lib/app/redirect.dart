import '../models/user_role.dart';

/// Route paths used by the guard.
const loginPath = '/login';
const signUpPath = '/signup';
const coachHome = '/coach/clients';
const clientHome = '/client/home';

/// Where a user of [role] lands after signing in.
String homeFor(UserRole role) =>
    role == UserRole.coach ? coachHome : clientHome;

/// The route guard ("protected routes").
///
/// go_router calls this before EVERY navigation.
/// - [role]: null when signed out, else coach or client.
/// - [location]: the path the user is trying to open, e.g. '/coach/library'.
///
/// Return null to let the navigation happen, or a path to send the user
/// somewhere else instead.
///
/// It is a pure function (no Firebase, no BuildContext), so step 2 can
/// feed it the real Firebase user without changing this logic, and a
/// unit test can check it with plain strings.
String? appRedirect({required UserRole? role, required String location}) {
  final onAuthPage = location == loginPath || location == signUpPath;

  // 1. Signed out: only the login and sign-up pages are allowed.
  if (role == null) return onAuthPage ? null : loginPath;

  // 2. Signed in but on login/sign-up: go to your own home.
  if (onAuthPage) return homeFor(role);

  // 3. Wrong area: coaches stay in /coach, clients stay in /client.
  final area = role == UserRole.coach ? '/coach' : '/client';
  if (!location.startsWith(area)) return homeFor(role);

  // 4. Allowed.
  return null;
}
