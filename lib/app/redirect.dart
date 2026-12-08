import '../models/user_role.dart';

const splashPath = '/splash';
const loginPath = '/login';
const signUpPath = '/signup';
const coachHome = '/coach/clients';
const clientHome = '/client/home';
const coachChat = '/coach/chat';

String homeFor(UserRole role) =>
    role == UserRole.coach ? coachHome : clientHome;

/// The route guard ("protected routes"). Runs before every navigation.
/// Returns where to send the user instead, or null = "you may go there".
///
/// - still loading the session  → splash screen
/// - signed out                 → only login / sign up
/// - signed in                  → never login / sign up, only own role's area
String? appRedirect({
  required UserRole? role,
  required String location,
  bool loading = false,
}) {
  if (loading) return location == splashPath ? null : splashPath;

  final onAuthPage = location == loginPath || location == signUpPath;
  if (role == null) return onAuthPage ? null : loginPath;
  if (onAuthPage) return homeFor(role);

  final area = role == UserRole.coach ? '/coach' : '/client';
  if (!location.startsWith(area)) return homeFor(role);
  return null;
}
