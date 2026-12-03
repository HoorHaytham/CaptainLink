// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'كابتن لينك';

  @override
  String get tabClients => 'العملاء';

  @override
  String get tabLibrary => 'المكتبة';

  @override
  String get tabChat => 'المحادثة';

  @override
  String get tabProfile => 'حسابي';

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabPlan => 'الخطة';

  @override
  String get tabSessions => 'الجلسات';

  @override
  String get tabProgress => 'التقدم';

  @override
  String get logIn => 'تسجيل الدخول';

  @override
  String get signUp => 'حساب جديد';

  @override
  String get welcome => 'الكوتش بتاعك وخطتك، لايف.';

  @override
  String get devContinueAsCoach => 'ادخل ككوتش (تجربة)';

  @override
  String get devContinueAsClient => 'ادخل كعميل (تجربة)';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get settings => 'الإعدادات';

  @override
  String get theme => 'المظهر';

  @override
  String get themeSystem => 'تلقائي';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'غامق';

  @override
  String get language => 'اللغة';

  @override
  String comingSoon(int step) {
    return 'جاية في الخطوة $step';
  }
}
