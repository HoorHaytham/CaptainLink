// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'CaptainLink';

  @override
  String get tabClients => 'Clients';

  @override
  String get tabLibrary => 'Library';

  @override
  String get tabChat => 'Chat';

  @override
  String get tabProfile => 'Profile';

  @override
  String get tabHome => 'Home';

  @override
  String get tabPlan => 'Plan';

  @override
  String get tabSessions => 'Sessions';

  @override
  String get tabProgress => 'Progress';

  @override
  String get logIn => 'Log in';

  @override
  String get signUp => 'Sign up';

  @override
  String get welcome => 'Your coach, your plan, live.';

  @override
  String get devContinueAsCoach => 'Continue as coach (dev)';

  @override
  String get devContinueAsClient => 'Continue as client (dev)';

  @override
  String get signOut => 'Sign out';

  @override
  String get settings => 'Settings';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String comingSoon(int step) {
    return 'Coming in step $step';
  }
}
