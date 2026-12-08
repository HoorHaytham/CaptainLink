import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../providers/session_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/sign_up_screen.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/client/client_chat_screen.dart';
import '../screens/client/client_home_screen.dart';
import '../screens/client/client_plan_screen.dart';
import '../screens/client/client_progress_screen.dart';
import '../screens/client/scan_invite_screen.dart';
import '../screens/coach/chats_screen.dart';
import '../screens/coach/client_page_screen.dart';
import '../screens/coach/clients_screen.dart';
import '../screens/coach/library_screen.dart';
import '../screens/coach/plan_builder_screen.dart';
import '../screens/shared/chat_screen.dart';
import '../screens/shared/profile_screen.dart';
import '../screens/shared/session_screen.dart';
import '../widgets/floating_nav_bar.dart';
import 'l10n/gen/app_localizations.dart';
import 'redirect.dart';

/// All the app's screens and the rules for reaching them.
///
/// - `redirect` runs before every navigation (the guard in redirect.dart).
/// - `refreshListenable` re-runs it whenever the session changes, so
///   signing in/out moves the user automatically.
/// - StatefulShellRoute = the bottom bar; each tab keeps its own history.
GoRouter createRouter(SessionProvider session) {
  // The top navigator, ABOVE the tabs. Routes with this parentNavigatorKey
  // cover the bottom bar (chat: keyboard + composer get the full screen).
  final rootKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: splashPath,
    refreshListenable: session,
    redirect: (context, state) => appRedirect(
      role: session.role,
      loading: session.loading,
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(path: splashPath, builder: (_, _) => const SplashScreen()),
      GoRoute(path: loginPath, builder: (_, _) => const LoginScreen()),
      GoRoute(path: signUpPath, builder: (_, _) => const SignUpScreen()),

      // Coach: Clients · Library · Chat · Profile
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _Shell(
          shell: shell,
          items: (l10n) => [
            NavItem(Icons.groups_outlined, l10n.tabClients),
            NavItem(Icons.fitness_center, l10n.tabLibrary),
            NavItem(Icons.chat_bubble_outline, l10n.tabChat),
            NavItem(Icons.person_outline, l10n.tabProfile),
          ],
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: coachHome,
                builder: (_, _) => const ClientsScreen(),
                routes: [
                  // /coach/clients/{linkId}: one client's page.
                  // pathParameters = the {linkId} part of the URL.
                  GoRoute(
                    path: ':linkId',
                    builder: (_, state) => ClientPageScreen(
                      linkId: state.pathParameters['linkId']!,
                    ),
                    routes: [
                      // /coach/clients/{linkId}/plan: the plan builder
                      GoRoute(
                        path: 'plan',
                        builder: (_, state) => PlanBuilderScreen(
                          linkId: state.pathParameters['linkId']!,
                        ),
                      ),
                      // /coach/clients/{linkId}/chat: chat icon on the page
                      GoRoute(
                        path: 'chat',
                        parentNavigatorKey: rootKey,
                        builder: (_, state) =>
                            ChatScreen(linkId: state.pathParameters['linkId']!),
                      ),
                      // /coach/clients/{linkId}/session/{workoutId}
                      GoRoute(
                        path: 'session/:workoutId',
                        builder: (_, state) => SessionScreen(
                          linkId: state.pathParameters['linkId']!,
                          workoutId: state.pathParameters['workoutId']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/coach/library',
                builder: (_, _) => const LibraryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: coachChat,
                builder: (_, _) => const ChatsScreen(),
                routes: [
                  // /coach/chat/{linkId}
                  GoRoute(
                    path: ':linkId',
                    parentNavigatorKey: rootKey,
                    builder: (_, state) =>
                        ChatScreen(linkId: state.pathParameters['linkId']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/coach/profile',
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Client: Home · Plan · Progress · Chat
      // SPEC §4: in-gym clients can't see the plan. Step 4 (links) will
      // show "Sessions" instead of "Plan" for them.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _Shell(
          shell: shell,
          items: (l10n) => [
            NavItem(Icons.home_outlined, l10n.tabHome),
            NavItem(Icons.assignment_outlined, l10n.tabPlan),
            NavItem(Icons.insights_outlined, l10n.tabProgress),
            NavItem(Icons.chat_bubble_outline, l10n.tabChat),
          ],
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: clientHome,
                builder: (_, _) => const ClientHomeScreen(),
                routes: [
                  // /client/home/profile: opened from the avatar
                  GoRoute(
                    path: 'profile',
                    builder: (_, _) => const ProfileScreen(),
                  ),
                  // /client/home/scan: camera to scan the coach's QR
                  GoRoute(
                    path: 'scan',
                    builder: (_, _) => const ScanInviteScreen(),
                  ),
                  // /client/home/session/{linkId}/{workoutId}: watch the
                  // coach log live, or (remote) log my own workout.
                  GoRoute(
                    path: 'session/:linkId/:workoutId',
                    builder: (_, state) => SessionScreen(
                      linkId: state.pathParameters['linkId']!,
                      workoutId: state.pathParameters['workoutId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/client/plan',
                builder: (_, _) => const ClientPlanScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/client/progress',
                builder: (_, _) => const ClientProgressScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/client/chat',
                builder: (_, _) => const ClientChatScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// The page frame around the tabs: current tab + floating bar.
class _Shell extends StatelessWidget {
  const _Shell({required this.shell, required this.items});

  final StatefulNavigationShell shell;
  final List<NavItem> Function(AppLocalizations) items;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // content scrolls behind the floating bar
      body: shell,
      bottomNavigationBar: FloatingNavBar(
        items: items(AppLocalizations.of(context)),
        currentIndex: shell.currentIndex,
        // Tapping the active tab again jumps back to that tab's first page.
        onTap: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
      ),
    );
  }
}
