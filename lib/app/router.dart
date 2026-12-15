import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/session_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/sign_up_screen.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/client/client_chat_screen.dart';
import '../screens/client/client_home_screen.dart';
import '../screens/client/client_plan_screen.dart';
import '../screens/client/client_progress_screen.dart';
import '../screens/client/scan_invite_screen.dart';
import '../screens/coach/research_screen.dart';
import '../screens/coach/chats_screen.dart';
import '../screens/coach/client_page_screen.dart';
import '../screens/coach/clients_screen.dart';
import '../screens/coach/library_screen.dart';
import '../screens/coach/plan_builder_screen.dart';
import '../screens/shared/chat_screen.dart';
import '../screens/shared/profile_screen.dart';
import '../screens/shared/session_screen.dart';
import '../widgets/adaptive_shell.dart';
import '../widgets/floating_nav_bar.dart';
import '../widgets/user_avatar.dart';
import 'l10n/gen/app_localizations.dart';
import 'redirect.dart';
import 'splash_gate.dart';

/// All the app's screens and the rules for reaching them.
///
/// - `redirect` runs before every navigation (the guard in redirect.dart).
/// - `refreshListenable` re-runs it whenever the session changes, so
///   signing in/out moves the user automatically.
/// - StatefulShellRoute = the bottom bar; each tab keeps its own history.
GoRouter createRouter(SessionProvider session, {SplashGate? gate}) {
  // The top navigator, ABOVE the tabs. Routes with this parentNavigatorKey
  // cover the bottom bar (chat: keyboard + composer get the full screen).
  final rootKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: splashPath,
    // Re-run the guard when the session changes OR the splash's minimum
    // time is over (Listenable.merge = "either of them").
    refreshListenable: gate == null
        ? session
        : Listenable.merge([session, gate]),
    redirect: (context, state) => appRedirect(
      role: session.role,
      // "Loading" until both the session is known and the splash has
      // shown for its minimum time.
      loading: session.loading || !(gate?.done ?? true),
      location: state.matchedLocation,
    ),
    routes: [
      // Splash → app is a cross-fade (see _fade), not a sideways slide.
      GoRoute(
        path: splashPath,
        pageBuilder: (_, state) => _fade(state, const SplashScreen()),
      ),
      GoRoute(
        path: loginPath,
        pageBuilder: (_, state) => _fade(state, const LoginScreen()),
      ),
      GoRoute(path: signUpPath, builder: (_, _) => const SignUpScreen()),

      // Coach: Clients · Library · Chat · Research · Profile
      StatefulShellRoute.indexedStack(
        pageBuilder: (context, state, shell) => _fade(
          state,
          _Shell(
            shell: shell,
            items: (context, l10n) => [
              NavItem(Icons.groups_outlined, l10n.tabClients),
              NavItem(Icons.fitness_center, l10n.tabLibrary),
              NavItem(Icons.chat_bubble_outline, l10n.tabChat),
              NavItem(Icons.science_outlined, l10n.tabResearch),
              _profileItem(context, l10n),
            ],
          ),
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
                        // ?day={id}: open on that day · ?add=1: new day
                        builder: (_, state) => PlanBuilderScreen(
                          linkId: state.pathParameters['linkId']!,
                          dayId: state.uri.queryParameters['day'],
                          addDay: state.uri.queryParameters['add'] == '1',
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
          // Research tab (decided Dec 15): newest papers from PubMed.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/coach/research',
                builder: (_, _) => const ResearchScreen(),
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

      // Client: Home · Plan · Progress · Chat · Profile
      // SPEC §4: in-gym clients can't see the plan. Step 4 (links) will
      // show "Sessions" instead of "Plan" for them.
      StatefulShellRoute.indexedStack(
        pageBuilder: (context, state, shell) => _fade(
          state,
          _Shell(
            shell: shell,
            items: (context, l10n) => [
              NavItem(Icons.home_outlined, l10n.tabHome),
              NavItem(Icons.assignment_outlined, l10n.tabPlan),
              NavItem(Icons.insights_outlined, l10n.tabProgress),
              NavItem(Icons.chat_bubble_outline, l10n.tabChat),
              _profileItem(context, l10n),
            ],
          ),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: clientHome,
                builder: (_, _) => const ClientHomeScreen(),
                routes: [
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
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/client/profile',
                builder: (_, _) => const ProfileScreen(),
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
  final List<NavItem> Function(BuildContext, AppLocalizations) items;

  @override
  Widget build(BuildContext context) => AdaptiveShell(
    items: items(context, AppLocalizations.of(context)),
    currentIndex: shell.currentIndex,
    // Tapping the active tab again jumps back to that tab's first page.
    onTap: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
    child: shell,
  );
}

/// Profile tab: my own photo instead of an icon, so it's clear it's me.
/// watch: a new photo or name updates the bar at once.
NavItem _profileItem(BuildContext context, AppLocalizations l10n) {
  final me = context.watch<SessionProvider>().user;
  return NavItem(
    Icons.person_outline,
    l10n.tabProfile,
    picture: me == null
        ? null
        : (size) => UserAvatar(
            name: me.name,
            photoUrl: me.photoUrl,
            radius: size / 2,
          ),
  );
}

/// A page that fades in (and the old one fades out under it), used
/// when the splash hands over to the app: the berry screen melts into
/// the first real screen instead of sliding away.
CustomTransitionPage<void> _fade(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 500),
      transitionsBuilder: (context, animation, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      ),
    );
