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

  @override
  String get ok => 'تمام';

  @override
  String get addClient => 'ضيف عميل';

  @override
  String get clientType => 'نوع العميل';

  @override
  String get typeInGym => 'في الجيم';

  @override
  String get typeRemote => 'أونلاين';

  @override
  String get typeInGymHint => 'إنت اللي بتدير التمرين. هو مش بيشوف الخطة.';

  @override
  String get typeRemoteHint => 'بياخد الخطة كاملة ويسجل تمرينه بنفسه.';

  @override
  String get weeklyTarget => 'عدد التمارين في الأسبوع';

  @override
  String get weekStartsOn => 'الأسبوع بيبدأ يوم';

  @override
  String get inviteHow => 'ابعت الدعوة إزاي';

  @override
  String get inviteByQr => 'كود QR';

  @override
  String get inviteByEmail => 'إيميل';

  @override
  String get clientEmail => 'إيميل العميل';

  @override
  String get createInvite => 'اعمل الدعوة';

  @override
  String inviteSentTo(String email) {
    return 'الدعوة اتبعتت لـ $email. هتظهرله لما يسجل دخول.';
  }

  @override
  String get scanToJoin => 'خلي العميل يعمل سكان للكود ده من CaptainLink';

  @override
  String get pendingInvites => 'دعوات مستنية';

  @override
  String get qrInvite => 'دعوة QR';

  @override
  String get cancelInvite => 'الغي الدعوة';

  @override
  String clientCount(int count, int max, String tier) {
    return '$count من $max عملاء · $tier';
  }

  @override
  String clientCountUnlimited(int count, String tier) {
    return '$count عملاء · $tier';
  }

  @override
  String get limitReachedTitle => 'وصلت للحد الأقصى';

  @override
  String limitReachedBody(String tier, int max) {
    return 'باقة $tier بتسمح بـ $max عملاء نشطين. وقّف عميل أو رقّي باقتك عشان تضيف تاني.';
  }

  @override
  String get noClientsYet => 'لسه مفيش عملاء. دوس \"ضيف عميل\" وابعت أول دعوة.';

  @override
  String get noClientsInFilter => 'مفيش عملاء هنا.';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterBehind => 'متأخرين';

  @override
  String weekProgress(int done, int target) {
    return '$done/$target الأسبوع ده';
  }

  @override
  String get noSessionSet => 'مفيش ميعاد محدد';

  @override
  String nextSession(String when) {
    return 'الجاي: $when';
  }

  @override
  String lastWorkout(String when) {
    return 'آخر تمرين: $when';
  }

  @override
  String get noWorkoutsYet => 'لسه مفيش تمارين';

  @override
  String daysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'من $n يوم',
      few: 'من $n أيام',
      two: 'من يومين',
      one: 'امبارح',
      zero: 'النهارده',
    );
    return '$_temp0';
  }

  @override
  String get tabOverview => 'نظرة عامة';

  @override
  String get tabHistory => 'السجل';

  @override
  String get tabAssessments => 'التقييمات';

  @override
  String get tabPackage => 'الباكدج';

  @override
  String get thisWeek => 'الأسبوع ده';

  @override
  String planVersion(int v) {
    return 'نسخة $v';
  }

  @override
  String get noPlanYet => 'لسه مفيش خطة';

  @override
  String get edited => 'متعدّل';

  @override
  String setsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مجموعة',
      few: '$n مجموعات',
      two: 'مجموعتين',
      one: 'مجموعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get packageRemoteNote => 'الباكدجات لعملاء الجيم بس.';

  @override
  String get noPackageYet => 'لسه مفيش باكدج';

  @override
  String packageLeft(int left, int total) {
    return 'فاضل $left من $total حصة';
  }

  @override
  String get invitesForYou => 'دعوات ليك';

  @override
  String inviteFrom(String coach) {
    return '$coach بعتلك دعوة';
  }

  @override
  String inviteDetails(String type, int target) {
    return '$type · $target تمارين في الأسبوع';
  }

  @override
  String get accept => 'اقبل';

  @override
  String get scanCoachQr => 'اعمل سكان لكود الكابتن';

  @override
  String get pointCamera => 'وجّه الكاميرا على كود الكابتن';

  @override
  String joinCoachTitle(String coach) {
    return 'تنضم لـ $coach؟';
  }

  @override
  String joined(String coach) {
    return 'إنت دلوقتي مع $coach';
  }

  @override
  String get joinFailed =>
      'معرفناش نضمك. ممكن الدعوة اتستخدمت، أو الكابتن وصل للحد الأقصى.';

  @override
  String get notAnInvite => 'الكود ده مش دعوة CaptainLink';

  @override
  String get inviteGone => 'الدعوة دي اتستخدمت أو اتلغت';

  @override
  String get myCoach => 'الكابتن بتاعك';

  @override
  String get libraryBrowse => 'المكتبة';

  @override
  String get libraryMine => 'تماريني';

  @override
  String get searchExercises => 'دوّر على تمرين (بالإنجليزي)';

  @override
  String get libraryOffline => 'مفيش نت: دي التمارين المحفوظة';

  @override
  String get libraryLoadFailed => 'معرفناش نحمّل التمارين. اتأكد من النت.';

  @override
  String get retry => 'حاول تاني';

  @override
  String get noExercisesFound => 'مفيش تمارين';

  @override
  String get newExercise => 'تمرين جديد';

  @override
  String get exerciseName => 'اسم التمرين';

  @override
  String get bodyPart => 'جزء الجسم';

  @override
  String get noteOptional => 'ملاحظة (اختياري)';

  @override
  String get noCustomYet =>
      'لسه مفيش تمارين خاصة بيك. ضيف الحركات اللي مش في المكتبة.';

  @override
  String deleteExerciseTitle(String name) {
    return 'تمسح $name؟';
  }

  @override
  String get deleteExerciseBody =>
      'البرامج اللي بتستخدمه هتفضل محتفظة بنسختها.';

  @override
  String get delete => 'مسح';

  @override
  String get targetMuscles => 'العضلات';

  @override
  String get equipment => 'الأدوات';

  @override
  String get howToDoIt => 'إزاي تعمله';

  @override
  String get customTag => 'خاص';

  @override
  String get nameTooLong => 'أقصى حاجة 60 حرف';

  @override
  String get fieldRequired => 'مطلوب';
}
