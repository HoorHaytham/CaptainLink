import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/l10n/gen/app_localizations.dart';
import 'app/router.dart';
import 'app/splash_gate.dart';
import 'app/supabase_config.dart';
import 'app/theme.dart';
import 'firebase_options.dart';
import 'providers/research_provider.dart';
import 'providers/library_provider.dart';
import 'providers/session_provider.dart';
import 'providers/settings_provider.dart';
import 'services/auth_service.dart';
import 'services/chat_service.dart';
import 'services/coach_edit_service.dart';
import 'services/custom_exercise_service.dart';
import 'services/saved_workout_service.dart';
import 'services/demo_seed.dart';
import 'services/exercise_api.dart';
import 'services/invite_service.dart';
import 'services/link_service.dart';
import 'services/notifications.dart';
import 'services/photo_service.dart';
import 'services/plan_service.dart';
import 'services/truncation_probe.dart';
import 'services/prefs_service.dart';
import 'services/research_api.dart';
import 'services/push_service.dart';
import 'services/storage_service.dart';
import 'services/assessment_service.dart';
import 'services/summary_service.dart';
import 'services/user_service.dart';
import 'widgets/exercise_tile.dart';
import 'services/workout_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // L8: must be registered before runApp, with a top-level function.
  FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
  // Supabase = file storage only. Instead of its own login, it receives
  // the Firebase ID token on every request (third-party auth). Firebase
  // refreshes that token automatically every hour.
  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabasePublishableKey,
    accessToken: () async => FirebaseAuth.instance.currentUser?.getIdToken(),
  );
  // Read saved settings BEFORE the first frame, so the app opens
  // directly in the right theme/language (no flash).
  final prefs = await PrefsService.load();
  // Missing library GIFs found earlier: tiles skip their image area.
  missingImages.value = prefs.missingImages.toSet();
  missingImages.addListener(
    () => prefs.setMissingImages(missingImages.value.toList()),
  );
  _registerFontLicenses();
  final users = UserService();
  final storage = StorageService();
  final auth = AuthService(users, storage);
  final invites = InviteService();
  final links = LinkService();
  final plans = PlanService();
  final push = PushService();
  final workouts = WorkoutService(push);

  TruncationProbe.start();
  runApp(
    // MultiProvider (L6): puts our providers at the top of the widget
    // tree, so any screen below can read them.
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
        // Plain Provider: services don't change, screens just call them.
        Provider.value(value: users),
        Provider.value(value: storage),
        Provider.value(value: auth),
        Provider.value(value: invites),
        Provider.value(value: links),
        Provider.value(value: plans),
        Provider.value(value: workouts),
        Provider.value(value: CustomExerciseService()),
        Provider.value(value: SavedWorkoutService()),
        Provider.value(value: CoachEditService(storage)),
        Provider.value(value: PhotoService(push)),
        Provider.value(value: ChatService(push)),
        Provider.value(value: push),
        Provider.value(value: SummaryService()),
        Provider.value(value: AssessmentService()),
        Provider.value(value: NotificationService(users)),
        // lazy (the default): made the first time the Library tab opens,
        // then kept, so switching tabs doesn't refetch.
        ChangeNotifierProvider(
          create: (_) => LibraryProvider(ExerciseApi(), prefs),
        ),
        // Lazy too: PubMed is only asked when the Research tab opens.
        ChangeNotifierProvider(
          create: (_) => ResearchProvider(ResearchApi(), prefs),
        ),
        Provider.value(value: DemoSeed(invites, links, plans, workouts)),
        ChangeNotifierProvider(
          create: (_) => SessionProvider(
            uidChanges: auth.uidChanges(),
            watchUser: users.watch,
            onMissingProfile: auth.signOut,
          ),
        ),
      ],
      // Holds the splash for a moment so its animation can play.
      child: CaptainLinkApp(gate: SplashGate()),
    ),
  );
}

class CaptainLinkApp extends StatefulWidget {
  const CaptainLinkApp({super.key, this.gate});

  /// Minimum splash time (null in tests: no waiting).
  final SplashGate? gate;

  @override
  State<CaptainLinkApp> createState() => _CaptainLinkAppState();
}

class _CaptainLinkAppState extends State<CaptainLinkApp> {
  // Created once. Rebuilding the app (e.g. theme change) must not
  // create a new router, or navigation history would reset.
  late final GoRouter _router = createRouter(
    context.read<SessionProvider>(),
    gate: widget.gate,
  );
  // Lets NotificationService show a SnackBar from outside any screen.
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    context.read<NotificationService>().attach(
      router: _router,
      session: context.read<SessionProvider>(),
      messenger: _messenger,
      lang: () => appLanguage(context.read<SettingsProvider>()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final arabic = appLanguage(settings) == 'ar';

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      // Status bar icons for the whole app: dark on light screens, light
      // in dark mode. Screens without an AppBar set none themselves, so
      // without this the splash's white icons would stay on log-in.
      // (The splash's own setting is deeper in the tree, so it wins.)
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: Theme.of(context).brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: child!,
      ),
      theme: buildTheme(Brightness.light, arabic: arabic),
      darkTheme: buildTheme(Brightness.dark, arabic: arabic),
      themeMode: settings.themeMode,
      // Localization: Flutter picks the matching ARB strings and turns on
      // right-to-left layout for Arabic automatically.
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: _router,
      scaffoldMessengerKey: _messenger,
    );
  }
}

/// 'ar' or 'en': the chosen language, else the phone's.
String appLanguage(SettingsProvider settings) {
  final lang =
      settings.locale?.languageCode ??
      WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  return lang == 'ar' ? 'ar' : 'en';
}

/// The bundled fonts are under the SIL Open Font License, which asks us
/// to ship the licence with them. This shows them in Flutter's
/// "Licenses" page.
void _registerFontLicenses() {
  const fonts = ['syne', 'figtree', 'cairo', 'ibmplexsansarabic'];
  LicenseRegistry.addLicense(() async* {
    for (final f in fonts) {
      final text = await rootBundle.loadString(
        'assets/fonts/licenses/$f-OFL.txt',
      );
      yield LicenseEntryWithLineBreaks([f], text);
    }
  });
}
