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

  @override
  String get name => 'الاسم';

  @override
  String get email => 'الإيميل';

  @override
  String get password => 'كلمة السر';

  @override
  String get forgotPassword => 'نسيت كلمة السر؟';

  @override
  String get noAccount => 'جديد هنا؟ اعمل حساب';

  @override
  String get haveAccount => 'عندك حساب؟ سجّل دخول';

  @override
  String get createAccount => 'اعمل حسابك';

  @override
  String get iAmA => 'أنا';

  @override
  String get roleCoach => 'كوتش';

  @override
  String get roleClient => 'عميل';

  @override
  String get errNameEmpty => 'اكتب اسمك';

  @override
  String get errEmailInvalid => 'اكتب إيميل صحيح';

  @override
  String get errPasswordShort => '٦ حروف على الأقل';

  @override
  String get enterEmailFirst => 'اكتب الإيميل فوق الأول';

  @override
  String resetSent(String email) {
    return 'بعتنا لينك تغيير كلمة السر على $email';
  }

  @override
  String get authErrEmailInUse => 'فيه حساب بالإيميل ده بالفعل';

  @override
  String get authErrWrongLogin => 'الإيميل أو كلمة السر غلط';

  @override
  String get authErrWeakPassword => 'كلمة السر ضعيفة';

  @override
  String get authErrNetwork => 'مفيش إنترنت';

  @override
  String get authErrTooMany => 'محاولات كتير. استنى دقيقة وجرب تاني';

  @override
  String get authErrGeneric => 'حصلت مشكلة. جرب تاني';

  @override
  String get editName => 'تعديل الاسم';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get loadingAccount => 'بنحمّل حسابك…';

  @override
  String get camera => 'الكاميرا';

  @override
  String get gallery => 'الصور';

  @override
  String get addPhoto => 'ضيف صورة (اختياري)';

  @override
  String get changePhoto => 'غيّر الصورة';

  @override
  String get photoUploadFailed => 'معرفناش نرفع الصورة. جرب تاني';
}
