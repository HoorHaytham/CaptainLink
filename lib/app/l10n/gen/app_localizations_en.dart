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

  @override
  String get name => 'Name';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get noAccount => 'New here? Create an account';

  @override
  String get haveAccount => 'Already have an account? Log in';

  @override
  String get createAccount => 'Create your account';

  @override
  String get iAmA => 'I am a';

  @override
  String get roleCoach => 'Coach';

  @override
  String get roleClient => 'Client';

  @override
  String get errNameEmpty => 'Enter your name';

  @override
  String get errEmailInvalid => 'Enter a valid email';

  @override
  String get errPasswordShort => 'At least 6 characters';

  @override
  String get enterEmailFirst => 'Type your email above first';

  @override
  String resetSent(String email) {
    return 'Reset link sent to $email';
  }

  @override
  String get authErrEmailInUse => 'An account with this email already exists';

  @override
  String get authErrWrongLogin => 'Wrong email or password';

  @override
  String get authErrWeakPassword => 'Password is too weak';

  @override
  String get authErrNetwork => 'No internet connection';

  @override
  String get authErrTooMany => 'Too many tries. Wait a minute and try again';

  @override
  String get authErrGeneric => 'Something went wrong. Try again';

  @override
  String get editName => 'Edit name';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get loadingAccount => 'Loading your account…';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get addPhoto => 'Add photo (optional)';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get photoUploadFailed => 'Couldn\'t upload the photo. Try again';
}
