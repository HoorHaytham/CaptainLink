// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get loadErrorTitle => 'تعذّر التحميل';

  @override
  String get loadErrorBody => 'تحقّق من اتصالك بالإنترنت وحاول مرة أخرى.';

  @override
  String get proFeature =>
      'هذه الميزة في باقة Pro. غيّر باقتك من حسابي ← الاشتراك.';

  @override
  String get packageTitle => 'باقة الحصص';

  @override
  String get packageNew => 'باقة جديدة';

  @override
  String get packageSessions => 'عدد الحصص في الباقة';

  @override
  String get packageUsedUp => 'انتهت حصص الباقة. هل تبدأ باقة جديدة؟';

  @override
  String get assessmentNew => 'تقييم جديد';

  @override
  String get assessmentEdit => 'تعديل التقييم';

  @override
  String get assessmentNone => 'لا توجد تقييمات بعد';

  @override
  String get assessmentDate => 'التاريخ';

  @override
  String get metricWeight => 'الوزن';

  @override
  String get metricBodyFat => 'نسبة الدهون';

  @override
  String get metricMuscle => 'الكتلة العضلية';

  @override
  String get metricWaist => 'الوسط';

  @override
  String get metricHips => 'الأرداف';

  @override
  String get metricChest => 'الصدر';

  @override
  String get metricArm => 'الذراع';

  @override
  String get metricThigh => 'الفخذ';

  @override
  String get assessmentTemplate => 'القياسات';

  @override
  String get assessmentCustom => 'نتائج إضافية';

  @override
  String get assessmentAddCustom => 'أضف نتيجة';

  @override
  String get resultValue => 'القيمة';

  @override
  String get resultUnit => 'الوحدة';

  @override
  String get assessmentFile => 'ملف التقرير (PDF أو صورة)';

  @override
  String get assessmentAttach => 'إرفاق ملف';

  @override
  String get assessmentOpenFile => 'افتح التقرير';

  @override
  String get assessmentPhotos => 'الصور';

  @override
  String get assessmentDeleteTitle => 'هل تحذف هذا التقييم؟';

  @override
  String get assessmentDeleteBody =>
      'ستُحذف النتائج والتقرير والصور عندك وعند المتدرب.';

  @override
  String get assessmentEmpty => 'أضف نتيجة واحدة على الأقل أو ملفًا.';

  @override
  String get assessmentFromFile => 'من ملف';

  @override
  String get vsLast => 'عن المرة السابقة';

  @override
  String get fileTooBig => 'الملف كبير جدًا (الحد الأقصى 10 ميجابايت).';

  @override
  String get couldNotOpen => 'تعذّر فتح الملف.';

  @override
  String get clientSettings => 'إعدادات المتدرب';

  @override
  String get pauseClient => 'إيقاف المتدرب مؤقتًا';

  @override
  String get resumeClient => 'إعادة تفعيل المتدرب';

  @override
  String get pauseExplain =>
      'يحتفظ المتدرب الموقوف بخطته وسجله للقراءة فقط، ويُفرَّغ مكانه في باقتك.';

  @override
  String get pausedBanner =>
      'موقوف مؤقتًا: للقراءة فقط الآن. يمكن للمدرب إعادة تفعيله.';

  @override
  String get paused => 'موقوف';

  @override
  String get subscription => 'الاشتراك';

  @override
  String get subscriptionNote =>
      'نسخة المشروع: لا يوجد دفع حقيقي، والتغيير مجاني.';

  @override
  String tierClients(int max) {
    return 'حتى $max متدربين نشطين';
  }

  @override
  String get tierNoLimit => 'بلا حدّ لعدد المتدربين';

  @override
  String get tierFeaturesFree => 'الخطط، والتسجيل، والمحادثة، ومكتبة التمارين';

  @override
  String get tierFeaturesPaid =>
      'كل ما في الباقة المجانية + ملخصات الذكاء الاصطناعي، والتقييمات، وباقات الحصص';

  @override
  String get tierCurrent => 'باقتك الحالية';

  @override
  String tierSwitch(String tier) {
    return 'انتقل إلى $tier';
  }

  @override
  String tierChanged(String tier) {
    return 'أنت الآن على باقة $tier.';
  }

  @override
  String get downgradeTitle => 'اختر من يبقى نشطًا';

  @override
  String downgradeBody(String tier, int max) {
    return 'تسمح باقة $tier بـ $max متدربين نشطين. سيُوقَف الباقون مؤقتًا، وتبقى خططهم وسجلاتهم للقراءة فقط.';
  }

  @override
  String downgradeConfirm(int count) {
    return 'أوقف $count وانتقل';
  }

  @override
  String get aiSummary => 'ملخص الأسبوع بالذكاء الاصطناعي';

  @override
  String get aiProOnly =>
      'ميزة Pro: يقرأ Gemini أسبوع المتدرب ويقترح عليك ما تركّز عليه.';

  @override
  String get aiWrite => 'اكتب ملخص هذا الأسبوع';

  @override
  String get aiRewrite => 'أعد الكتابة';

  @override
  String get aiWriting => 'يكتب Gemini…';

  @override
  String get aiWins => 'إنجازات';

  @override
  String get aiStalled => 'تمارين متوقفة عن التقدم';

  @override
  String get aiFocus => 'ركّز الأسبوع القادم على';

  @override
  String get aiFailed => 'تعذّرت كتابة الملخص. حاول مرة أخرى.';

  @override
  String get aiBusy => 'الذكاء الاصطناعي مشغول. حاول بعد دقيقة.';

  @override
  String get aiPrivacy =>
      'نرسل إلى الذكاء الاصطناعي أرقامًا وأسماء تمارين فقط، دون أسماء أشخاص.';

  @override
  String get open => 'افتح';

  @override
  String get nudge => 'ذكّره';

  @override
  String get nudgeSent => 'أُرسل التذكير';

  @override
  String get sendTestPush => 'أرسل لي إشعارًا تجريبيًا';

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
  String get tabProgress => 'التقدم';

  @override
  String get logIn => 'تسجيل الدخول';

  @override
  String get signUp => 'حساب جديد';

  @override
  String get welcome => 'مدربك وخطتك، مباشرةً.';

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
    return 'قريبًا في الخطوة $step';
  }

  @override
  String get name => 'الاسم';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get noAccount => 'جديد هنا؟ أنشئ حسابًا';

  @override
  String get haveAccount => 'لديك حساب؟ سجّل الدخول';

  @override
  String get createAccount => 'أنشئ حسابك';

  @override
  String get iAmA => 'أنا';

  @override
  String get roleCoach => 'مدرب';

  @override
  String get roleClient => 'متدرب';

  @override
  String get errNameEmpty => 'اكتب اسمك';

  @override
  String get errEmailInvalid => 'اكتب بريدًا إلكترونيًا صحيحًا';

  @override
  String get errPasswordShort => '6 أحرف على الأقل';

  @override
  String get enterEmailFirst => 'اكتب بريدك الإلكتروني في الأعلى أولًا';

  @override
  String resetSent(String email) {
    return 'أرسلنا رابط تغيير كلمة المرور إلى $email';
  }

  @override
  String get authErrEmailInUse => 'يوجد حساب بهذا البريد الإلكتروني بالفعل';

  @override
  String get authErrWrongLogin => 'البريد الإلكتروني أو كلمة المرور غير صحيحة';

  @override
  String get authErrWeakPassword => 'كلمة المرور ضعيفة';

  @override
  String get authErrNetwork => 'لا يوجد اتصال بالإنترنت';

  @override
  String get authErrTooMany => 'محاولات كثيرة. انتظر دقيقة ثم حاول مرة أخرى';

  @override
  String get authErrGeneric => 'حدثت مشكلة. حاول مرة أخرى';

  @override
  String get editName => 'تعديل الاسم';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get loadingAccount => 'جارٍ تحميل حسابك…';

  @override
  String get camera => 'الكاميرا';

  @override
  String get gallery => 'معرض الصور';

  @override
  String get addPhoto => 'أضف صورة (اختياري)';

  @override
  String get changePhoto => 'غيّر الصورة';

  @override
  String get photoUploadFailed => 'تعذّر رفع الصورة. حاول مرة أخرى';

  @override
  String get ok => 'حسنًا';

  @override
  String get addClient => 'أضف متدربًا';

  @override
  String get clientType => 'نوع المتدرب';

  @override
  String get typeInGym => 'في الصالة';

  @override
  String get typeRemote => 'عن بُعد';

  @override
  String get typeInGymHint => 'أنت من يدير التمرين، ولا يرى المتدرب الخطة.';

  @override
  String get typeRemoteHint => 'يحصل على الخطة كاملة ويسجّل تمارينه بنفسه.';

  @override
  String get weeklyTarget => 'عدد الحصص في الأسبوع';

  @override
  String get weekStartsOn => 'يبدأ الأسبوع يوم';

  @override
  String get inviteHow => 'طريقة إرسال الدعوة';

  @override
  String get inviteByQr => 'كود QR';

  @override
  String get inviteByEmail => 'البريد الإلكتروني';

  @override
  String get clientEmail => 'البريد الإلكتروني للمتدرب';

  @override
  String get createInvite => 'أنشئ الدعوة';

  @override
  String inviteSentTo(String email) {
    return 'أُرسلت الدعوة إلى $email. ستظهر له عند تسجيل الدخول.';
  }

  @override
  String get scanToJoin => 'اطلب من المتدرب مسح هذا الرمز من تطبيق CaptainLink';

  @override
  String get pendingInvites => 'دعوات معلّقة';

  @override
  String get qrInvite => 'دعوة QR';

  @override
  String get cancelInvite => 'ألغِ الدعوة';

  @override
  String clientCount(int count, int max, String tier) {
    return '$count من $max متدربين · $tier';
  }

  @override
  String clientCountUnlimited(int count, String tier) {
    return '$count متدربين · $tier';
  }

  @override
  String get limitReachedTitle => 'بلغت الحد الأقصى';

  @override
  String limitReachedBody(String tier, int max) {
    return 'تسمح باقة $tier بـ $max متدربين نشطين. أوقف متدربًا أو رقِّ باقتك لتضيف آخر.';
  }

  @override
  String get noClientsYet =>
      'لا يوجد متدربون بعد. اضغط \"أضف متدربًا\" وأرسل أول دعوة.';

  @override
  String get noClientsInFilter => 'لا يوجد متدربون هنا.';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterBehind => 'المتأخرون';

  @override
  String get noSessionSet => 'لم يُحدَّد موعد';

  @override
  String nextSession(String when) {
    return 'القادمة: $when';
  }

  @override
  String lastWorkout(String when) {
    return 'آخر تمرين: $when';
  }

  @override
  String get noWorkoutsYet => 'لا توجد تمارين بعد';

  @override
  String daysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'منذ $n يومًا',
      few: 'منذ $n أيام',
      two: 'منذ يومين',
      one: 'أمس',
      zero: 'اليوم',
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
  String get tabPackage => 'باقة الحصص';

  @override
  String get thisWeek => 'هذا الأسبوع';

  @override
  String get noPlanYet => 'لا توجد خطة بعد';

  @override
  String get edited => 'معدّلة';

  @override
  String setsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مجموعة',
      few: '$n مجموعات',
      two: 'مجموعتان',
      one: 'مجموعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get noPackageYet => 'لا توجد باقة بعد';

  @override
  String packageLeft(int left, int total) {
    return 'متبقٍّ $left من $total حصص';
  }

  @override
  String get invitesForYou => 'دعوات لك';

  @override
  String inviteFrom(String coach) {
    return 'أرسل لك $coach دعوة';
  }

  @override
  String get accept => 'اقبل';

  @override
  String get scanCoachQr => 'امسح رمز المدرب';

  @override
  String get pointCamera => 'وجّه الكاميرا نحو رمز المدرب';

  @override
  String joinCoachTitle(String coach) {
    return 'هل تنضم إلى $coach؟';
  }

  @override
  String joined(String coach) {
    return 'أنت الآن مع $coach';
  }

  @override
  String get joinFailed =>
      'تعذّر الانضمام. ربما استُخدمت الدعوة، أو بلغ المدرب الحد الأقصى.';

  @override
  String get notAnInvite => 'هذا الرمز ليس دعوة CaptainLink';

  @override
  String get inviteGone => 'استُخدمت هذه الدعوة أو أُلغيت';

  @override
  String get myCoach => 'مدربك';

  @override
  String get libraryBrowse => 'المكتبة';

  @override
  String get searchExercises => 'ابحث عن تمرين';

  @override
  String get libraryOffline => 'لا يوجد اتصال: هذه التمارين المحفوظة';

  @override
  String get libraryLoadFailed => 'تعذّر تحميل التمارين. تحقّق من الاتصال.';

  @override
  String get retry => 'أعد المحاولة';

  @override
  String get noExercisesFound => 'لا توجد تمارين';

  @override
  String get newExercise => 'تمرين جديد';

  @override
  String get exerciseName => 'اسم التمرين';

  @override
  String get bodyPart => 'جزء الجسم';

  @override
  String get noteOptional => 'ملاحظة (اختياري)';

  @override
  String deleteExerciseTitle(String name) {
    return 'هل تحذف $name؟';
  }

  @override
  String get deleteExerciseBody => 'ستحتفظ الخطط التي تستخدمه بنسختها منه.';

  @override
  String get delete => 'حذف';

  @override
  String get targetMuscles => 'العضلات';

  @override
  String get equipment => 'الأدوات';

  @override
  String get howToDoIt => 'طريقة الأداء';

  @override
  String get customTag => 'خاص';

  @override
  String get nameTooLong => 'الحد الأقصى 60 حرفًا';

  @override
  String get fieldRequired => 'مطلوب';

  @override
  String get buildPlan => 'أنشئ خطة';

  @override
  String get newPlan => 'خطة جديدة';

  @override
  String get addDay => 'أضف يومًا';

  @override
  String get dayName => 'اسم اليوم';

  @override
  String get renameDay => 'غيّر اسم اليوم';

  @override
  String dayNumber(int n) {
    return 'اليوم $n';
  }

  @override
  String deleteDayTitle(String name) {
    return 'هل تحذف $name؟';
  }

  @override
  String get deleteDayBody =>
      'ستُزال تمارينه من الخطة، وتبقى الحصص السابقة في السجل.';

  @override
  String get longPressDaysHint => 'اضغط مطولًا على يوم لإضافة أيام أو حذفها';

  @override
  String get noDaysYet => 'لا توجد أيام تمرين بعد. أضف أول يوم.';

  @override
  String get noExercisesInDay => 'لا توجد تمارين بعد. اضغط \"أضف تمرينًا\".';

  @override
  String get addExercise => 'أضف تمرينًا';

  @override
  String get addToDay => 'أضفه إلى اليوم';

  @override
  String exercisesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n تمرينًا',
      few: '$n تمارين',
      two: 'تمرينان',
      one: 'تمرين واحد',
      zero: 'لا توجد تمارين',
    );
    return '$_temp0';
  }

  @override
  String get sets => 'مجموعات';

  @override
  String get reps => 'تكرارات';

  @override
  String get time => 'وقت';

  @override
  String get rest => 'راحة';

  @override
  String get weightKg => 'كجم';

  @override
  String get repFrom => 'من';

  @override
  String get repTo => 'إلى';

  @override
  String get seconds => 'ثواني';

  @override
  String get typeRepRange => 'نطاق تكرارات';

  @override
  String get typeFixedReps => 'تكرارات ثابتة';

  @override
  String get typeTime => 'وقت';

  @override
  String get repRangeHint =>
      'تمارين نطاق التكرارات وحدها تقترح زيادة الوزن (ترقية).';

  @override
  String get bestsHint => 'يسجّل هذا النوع أفضل رقم بدل الترقية.';

  @override
  String get supersetWithNext => 'سوبر سِت مع التمرين التالي';

  @override
  String get superset => 'سوبر سِت';

  @override
  String get exerciseDetails => 'تفاصيل التمرين';

  @override
  String get youtubeLink => 'رابط يوتيوب (اختياري)';

  @override
  String get notYoutube => 'هذا ليس رابط يوتيوب';

  @override
  String get remove => 'إزالة';

  @override
  String get noWeight => 'بلا وزن';

  @override
  String get saveFailed => 'تعذّر الحفظ. تحقّق من الاتصال وحاول مرة أخرى.';

  @override
  String get unsavedTitle => 'هل تخرج دون حفظ؟';

  @override
  String get unsavedBody => 'ستضيع التعديلات التي أجريتها على الخطة.';

  @override
  String get leave => 'اخرج';

  @override
  String get keepEditing => 'تابع التعديل';

  @override
  String get startSession => 'ابدأ الحصة';

  @override
  String get resumeSession => 'أكمل الحصة';

  @override
  String get otherDay => 'يوم آخر';

  @override
  String get pickDay => 'اختر يومًا';

  @override
  String nextUpDay(String day) {
    return 'التالي: $day';
  }

  @override
  String liveSession(String day) {
    return 'مباشر الآن: $day';
  }

  @override
  String get watch => 'شاهد';

  @override
  String get finishSession => 'إنهاء الحصة';

  @override
  String get finishTitle => 'إنهاء هذه الحصة؟';

  @override
  String get finishBody => 'سيتم تعليم اليوم في تقويم الأسبوع عندكما.';

  @override
  String get finished => 'انتهت';

  @override
  String get colSet => 'المجموعة';

  @override
  String get colKg => 'كجم';

  @override
  String get colReps => 'تكرارات';

  @override
  String get colTime => 'الوقت';

  @override
  String get restLabel => 'راحة';

  @override
  String get plus15 => '+15 ث';

  @override
  String get skip => 'تخطَّ';

  @override
  String get levelUp => 'زِد الوزن';

  @override
  String get goHeavier => 'بلغت الحد الأعلى في المرة السابقة: زِد الوزن';

  @override
  String get notes => 'ملاحظات';

  @override
  String upNext(String name, int n) {
    return 'التالي: $name · مجموعة $n';
  }

  @override
  String get allSetsDone => 'خلصت كل المجموعات. اضغط إنهاء عندما تكون جاهزًا.';

  @override
  String get noSetsYet => 'لا توجد مجموعات بعد. ستظهر هنا أولًا بأول.';

  @override
  String get inProgress => 'جارية';

  @override
  String get edit => 'تعديل';

  @override
  String get locked => 'مقفلة: مرّ أكثر من 24 ساعة';

  @override
  String get editingFinished =>
      'تعديل حصة منتهية. ستظهر التغييرات كـ \"معدّلة\".';

  @override
  String get startFailed => 'تعذّر البدء. تحقق من الاتصال.';

  @override
  String get todayWorkout => 'تمرين اليوم';

  @override
  String get statSessions => 'حصص';

  @override
  String get levelUps => 'ترقيات';

  @override
  String get statStreak => 'أسابيع متتالية';

  @override
  String get recentSessions => 'آخر الحصص';

  @override
  String get yourPlan => 'خطتك';

  @override
  String get inGymPlanNote =>
      'المدرب يحتفظ بخطتك. كل حصة تتمرنها معه تظهر هنا.';

  @override
  String get noSessionsYet => 'لا توجد حصص بعد.';

  @override
  String get noCoachYet =>
      'انضم لمدرب أولًا: امسح الـ QR الخاص به من الرئيسية.';

  @override
  String get personalBests => 'أفضل أرقامك';

  @override
  String get trends => 'التطور';

  @override
  String get levelUpCardEmpty =>
      'عندما تبلغ الحد الأعلى من التكرارات تحصل على ترقية: حان وقت وزن أثقل.';

  @override
  String levelUpCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ترقيات',
      one: 'ترقية واحدة',
    );
    return '$_temp0';
  }

  @override
  String get noProgressYet => 'أنهِ بعض الحصص وسيظهر تطورك هنا.';

  @override
  String get progressPhotos => 'صور التقدم';

  @override
  String get photosPrivateNote => 'خاصة: لا يراها غيرك حتى ترسل واحدة لمدربك.';

  @override
  String get sendToCoach => 'أرسل للمدرب';

  @override
  String get unsend => 'أوقف المشاركة';

  @override
  String get sentToCoach => 'أُرسلت للمدرب';

  @override
  String get deletePhoto => 'حذف الصورة';

  @override
  String get deletePhotoBody => 'ستُحذف الصورة نهائيًا، ومن عند المدرب أيضًا.';

  @override
  String get addProgressPhoto => 'أضف صورة';

  @override
  String get typeMessage => 'رسالة';

  @override
  String get send => 'إرسال';

  @override
  String get voiceNote => 'رسالة صوتية';

  @override
  String recording(String time) {
    return 'جارٍ التسجيل… $time';
  }

  @override
  String get micDenied => 'اسمح باستخدام الميكروفون لإرسال رسائل صوتية.';

  @override
  String get sendPhoto => 'صورة';

  @override
  String get setSessionTime => 'حدد موعد الحصة';

  @override
  String get sendWorkoutDay => 'أرسل يوم تمرين';

  @override
  String get sessionCardTitle => 'الحصة القادمة';

  @override
  String get confirmSession => 'تأكيد';

  @override
  String get sessionConfirmed => 'تم التأكيد';

  @override
  String get waitingForClient => 'في انتظار تأكيد المتدرب';

  @override
  String get deleteForBoth => 'حذفها عندكما أنتما الاثنين؟';

  @override
  String get noMessagesYet => 'لا توجد رسائل بعد. قل مرحبًا!';

  @override
  String get chatReadOnly => 'هذا الارتباط متوقف مؤقتًا: المحادثة للقراءة فقط.';

  @override
  String get sendFailed => 'تعذّر الإرسال. تحقق من الاتصال.';

  @override
  String workoutDayCard(String day) {
    return 'تمرين: $day';
  }

  @override
  String get sessionDoneTitle => 'انتهت الجلسة';

  @override
  String minutesCount(int n) {
    return '$n دقيقة';
  }

  @override
  String get logASetFirst => 'سجّل مجموعة واحدة على الأقل لإنهاء الجلسة.';

  @override
  String doneToday(String day) {
    return 'تمّ اليوم: $day';
  }

  @override
  String get startAnother => 'ابدأ جلسة أخرى';

  @override
  String get startAnotherTitle => 'أتريد بدء جلسة ثانية اليوم؟';

  @override
  String get startAnotherBody =>
      'انتهت جلسة اليوم بالفعل. الجلسة الجديدة تُحتسب جلسة أخرى.';

  @override
  String letsGo(String name) {
    return 'هيّا يا $name!';
  }

  @override
  String dayTrainToday(String time) {
    return 'لديك تمرين اليوم الساعة $time';
  }

  @override
  String get dayWorkoutReady => 'تمرين اليوم جاهز';

  @override
  String get dayDoneToday => 'أحسنت اليوم 💪';

  @override
  String get dayWeekDone => 'حقّقت هدف الأسبوع. أحسنت!';

  @override
  String get dayRest => 'يوم راحة. استعِد نشاطك.';

  @override
  String weekTargetLine(int n, String day) {
    return '$n في الأسبوع · يبدأ يوم $day';
  }

  @override
  String get newSet => 'جديد';

  @override
  String lastShort(String value) {
    return 'السابق: $value';
  }

  @override
  String setsProgress(int done, int total) {
    return 'تمّت $done من $total مجموعات';
  }

  @override
  String get upNextTitle => 'التالي';

  @override
  String setXofY(int n, int of) {
    return 'المجموعة $n من $of';
  }

  @override
  String levelUpMoment(String name) {
    return 'ارتقاء! $name';
  }

  @override
  String get restingNow => 'استراحة';

  @override
  String get planSavedShort => 'تم حفظ الخطة ✓';

  @override
  String get updatedToday => 'عُدّلت اليوم';

  @override
  String updatedOn(String date) {
    return 'عُدّلت $date';
  }

  @override
  String get editDay => 'تعديل اليوم';

  @override
  String get linkSuperset => 'سوبر سِت مع التالي';

  @override
  String get unlinkSuperset => 'إلغاء السوبر سِت';

  @override
  String get repRangeShort => 'نطاق';

  @override
  String get fixedShort => 'ثابت';

  @override
  String get timeShort => 'وقت';

  @override
  String get statDuration => 'المدة';

  @override
  String get statSets => 'المجموعات';

  @override
  String get statVolume => 'الحجم';

  @override
  String bestSetLabel(String value) {
    return 'الأفضل $value';
  }

  @override
  String vsLastKg(String kg) {
    return '$kg كجم عن المرة السابقة';
  }

  @override
  String vsLastReps(String n) {
    return '$n تكرار عن المرة السابقة';
  }

  @override
  String get vsLastSame => 'مثل المرة السابقة';

  @override
  String get firstTime => 'أول مرة';

  @override
  String get coachNote => 'ملاحظة';

  @override
  String progressPhotoCard(String date) {
    return '📸 صورة تقدّم · $date';
  }

  @override
  String get photoNoLongerShared => 'لم تعد الصورة مشارَكة';

  @override
  String get chatMedia => 'الوسائط';

  @override
  String get noMediaYet => 'لا يوجد شيء هنا بعد.';

  @override
  String get aiFocusThisWeek => 'ركّز بقية هذا الأسبوع على';

  @override
  String aiCovers(String week, String when) {
    return 'أسبوع $week · كُتب $when';
  }

  @override
  String get stepsEnglish => 'بالإنجليزية';

  @override
  String get stepsHidden => 'مخفية عن المتدرب';

  @override
  String get stepsShow => 'أظهر \"طريقة الأداء\" للمتدرب';

  @override
  String get stepsYours => 'خطواتك (اختياري)';

  @override
  String get stepsHint => 'اتركها فارغة لعرض خطوات المكتبة بالإنجليزية';

  @override
  String get warmupTitle => 'الإحماء · ديناميكي';

  @override
  String get cooldownTitle => 'التهدئة · ثابت';

  @override
  String get warmupShort => 'الإحماء';

  @override
  String get cooldownShort => 'التهدئة';

  @override
  String get addStretch => 'أضف تمرين إطالة';

  @override
  String get useSavedSet => 'استخدم مجموعة محفوظة';

  @override
  String get saveSet => 'احفظ هذه المجموعة';

  @override
  String get saveToWorkouts => 'احفظ في التمارين المحفوظة';

  @override
  String get savedToWorkouts => 'حُفظ في التمارين المحفوظة';

  @override
  String get librarySaved => 'المحفوظة';

  @override
  String get savedDays => 'أيام التمرين';

  @override
  String get savedWarmups => 'مجموعات الإحماء';

  @override
  String get savedCooldowns => 'مجموعات التهدئة';

  @override
  String get newDayTitle => 'يوم جديد';

  @override
  String get blankDay => 'يوم فارغ';

  @override
  String get fromMyWorkouts => 'من التمارين المحفوظة';

  @override
  String get noSavedYet =>
      'لا يوجد شيء محفوظ بعد. احفظ يومًا أو مجموعة إطالة من خطة لتستخدمها مع متدربين آخرين.';

  @override
  String get noStretchesYet => 'اختياري: أضف تمارين إطالة هنا.';

  @override
  String get introSkip => 'تخطَّ';

  @override
  String get introNext => 'التالي';

  @override
  String get introStart => 'لنبدأ';

  @override
  String introCoachTitle1(String name) {
    return 'أهلًا بك يا كابتن $name';
  }

  @override
  String get introCoachBody1 =>
      'يجمع CaptainLink عملاءك كلهم في مكان واحد: خططهم وجلساتهم وتقدّمهم.';

  @override
  String get introCoachTitle2 => 'ادعُ عملاءك';

  @override
  String get introCoachBody2 =>
      'اعرض رمز QR في الصالة، أو أعطهم رمزًا قصيرًا، أو ادعهم عبر البريد الإلكتروني، دون تبادل أرقام الهواتف.';

  @override
  String get introCoachTitle3 => 'أعدّ خطتهم';

  @override
  String get introCoachBody3 =>
      'أيام وتمارين وإحماء وتهدئة. احفظ اليوم مرة واحدة وأعد استخدامه لأي عميل.';

  @override
  String get introCoachTitle4 => 'سجّل الجلسات مباشرة';

  @override
  String get introCoachBody4 =>
      'سجّل كل مجموعة فيراها عميلك على هاتفه في اللحظة نفسها، مع الترقيات ووقت الراحة.';

  @override
  String introClientTitle1(String name) {
    return 'أهلًا بك يا $name';
  }

  @override
  String get introClientBody1 =>
      'يربطك CaptainLink بمدرّبك: جلساتك وأسبوعك وتقدّمك محدَّثة دائمًا.';

  @override
  String get introClientTitle2 => 'انضمّ إلى مدرّبك';

  @override
  String get introClientBody2 =>
      'امسح رمز QR الخاص بمدرّبك أو اكتب رمز الدعوة. وتظهر الدعوات المرسلة إلى بريدك في الصفحة الرئيسية.';

  @override
  String get introClientTitle3 => 'تدرّبا معًا';

  @override
  String get introClientBody3 =>
      'أثناء الجلسة تظهر كل مجموعة على هاتفك مباشرة، ويُحتسب أسبوعك تلقائيًا.';

  @override
  String get introClientTitle4 => 'ابقَ على تواصل';

  @override
  String get introClientBody4 =>
      'محادثة ورسائل صوتية وصور تقدّم. تبقى صورك خاصة حتى ترسلها.';

  @override
  String get close => 'إغلاق';

  @override
  String get orTypeCode =>
      'ليس لديه التطبيق بعد؟ يمكنه تثبيت CaptainLink والتسجيل كعميل ثم كتابة هذا الرمز:';

  @override
  String get inviteCode => 'رمز الدعوة';

  @override
  String codeLabel(String code) {
    return 'الرمز $code';
  }

  @override
  String waitingFor(String type) {
    return 'بانتظار الانضمام · $type';
  }

  @override
  String get haveCode => 'لديك رمز دعوة؟';

  @override
  String get join => 'انضمام';

  @override
  String get copied => 'تم النسخ';

  @override
  String get noInviteForCode =>
      'لا توجد دعوة مفتوحة بهذا الرمز. تحقّق منه مع مدرّبك.';

  @override
  String get editPhotoSteps => 'تعديل الصورة والخطوات';

  @override
  String get myPhoto => 'صورتي';

  @override
  String get removePhoto => 'إزالة الصورة';

  @override
  String get mySteps => 'خطواتي';

  @override
  String get myStepsHelp =>
      'بأي لغة. كل سطر خطوة. تُنسخ إلى الخطط عند إضافة هذا التمرين.';

  @override
  String get splashQuote1 => 'تكرار واحد أكثر من المرة الماضية.';

  @override
  String get splashQuote2 => 'كل مجموعة تُحتسب.';

  @override
  String get splashQuote3 => 'أقوى من الأسبوع الماضي.';

  @override
  String get splashQuote4 => 'احضر، فمدرّبك يرى كل تكرار.';

  @override
  String get splashQuote5 => 'خطوات صغيرة كل أسبوع.';

  @override
  String get accountNotLoading => 'تعذّر تحميل حسابك.';

  @override
  String get removeClient => 'إزالة العميل';

  @override
  String removeClientTitle(String name) {
    return 'إزالة $name؟';
  }

  @override
  String get removeClientBody =>
      'سيُزال من قائمتك ويتحرّر مكان في اشتراكك. تبقى جلساته ومحادثته وتقييماته محفوظة، ويمكنك دعوته مجددًا لاحقًا.';

  @override
  String clientRemoved(String name) {
    return 'تمت إزالة $name';
  }

  @override
  String get accountGone =>
      'هذا الحساب لم يعد موجودًا. سجّل الدخول بحساب آخر أو أنشئ حسابًا جديدًا.';

  @override
  String get accountNoProfile =>
      'هذا الحساب غير مكتمل لأن ملفه الشخصي مفقود. اضغط إنشاء حساب وسجّل مجددًا بالبريد وكلمة المرور نفسيهما.';

  @override
  String get editExercise => 'تعديل التمرين';

  @override
  String get descriptionOptional => 'الوصف (اختياري)';

  @override
  String get videoTitle => 'فيديو';

  @override
  String get videoLink => 'رابط فيديو (يوتيوب أو أي رابط)';

  @override
  String get notALink => 'الصق رابطًا كاملًا يبدأ بـ https://';

  @override
  String get addVideo => 'أضف فيديو (حتى دقيقة)';

  @override
  String get changeVideo => 'تغيير الفيديو';

  @override
  String get removeVideo => 'إزالة الفيديو';

  @override
  String get recordVideo => 'سجّل فيديو';

  @override
  String videoReady(String mb) {
    return 'فيديو جديد ($mb ميجابايت)، يُرفع عند الحفظ';
  }

  @override
  String get videoUploaded => 'الفيديو الخاص بك';

  @override
  String get videoTooBig => 'هذا الفيديو أكبر من 50 ميجابايت. اختر فيديو أقصر.';

  @override
  String get uploadingVideo => 'جارٍ رفع الفيديو…';

  @override
  String get bodyPartHelp => 'اختر من القائمة أو اكتب بنفسك';

  @override
  String get watchVideo => 'شاهد الفيديو';

  @override
  String get openVideoLink => 'شاهد على يوتيوب';

  @override
  String get openLink => 'افتح رابط الفيديو';

  @override
  String get cantOpenLink => 'تعذّر فتح الرابط.';

  @override
  String get next => 'التالي';

  @override
  String get tourDone => 'فهمت';

  @override
  String tourCount(int n, int total) {
    return '$n من $total';
  }

  @override
  String get takeTour => 'جولة في التطبيق';

  @override
  String get tourInviteTitle => 'ادعُ عملاءك';

  @override
  String get tourInviteBody =>
      'اعرض رمز QR في الصالة، أو شارك رمزًا قصيرًا، أو ادعُ بالبريد. لا حاجة لأرقام الهواتف.';

  @override
  String get tourFiltersTitle => 'اعثر على عملائك بسرعة';

  @override
  String get tourFiltersBody =>
      'صفِّ عملاء الصالة أو عن بُعد، أو اعرف من تأخّر هذا الأسبوع وذكّره.';

  @override
  String get tourClientPageTitle => 'صفحة كل عميل';

  @override
  String get tourClientPageBody =>
      'اضغط على عميل لتبني خطته، وتبدأ جلسة مباشرة، وتحدد الجلسة القادمة، وتتابع التقييمات والباقات.';

  @override
  String get tourSearchTitle => 'أكثر من 1300 تمرين';

  @override
  String get tourSearchBody =>
      'ابحث بالاسم أو صفِّ حسب جزء الجسم. تمارينك الخاصة تظهر أولًا.';

  @override
  String get tourExerciseTitle => 'اجعله خاصًا بك';

  @override
  String get tourExerciseBody =>
      'اضغط على تمرين لترى حركته. القلم يتيح لك إضافة صورتك وفيديو ووصف وخطواتك الخاصة.';

  @override
  String get tourNewExerciseTitle => 'تمارينك الخاصة';

  @override
  String get tourNewExerciseBody =>
      'تمرين غير موجود؟ أضفه باسم بأي لغة مع صورة وفيديو.';

  @override
  String get tourSavedTitle => 'التمارين المحفوظة';

  @override
  String get tourSavedBody =>
      'احفظ يومًا أو إحماءً مرة واحدة واستخدمه لأي عميل.';

  @override
  String get tourChatTitle => 'المحادثة';

  @override
  String get tourChatBodyCoach =>
      'راسل كل عميل: صور ورسائل صوتية ومواعيد جلسات وأيام تمرين.';

  @override
  String get tourResearchTitle => 'أبحاث';

  @override
  String get tourResearchBody =>
      'أحدث الدراسات عن التمرين والصحة. اضغط على أي دراسة لقراءتها على PubMed، واسحب للأسفل للتحديث.';

  @override
  String get tourChatBodyClient =>
      'راسل مدربك، وأرسل رسائل صوتية، وأكّد مواعيد الجلسات.';

  @override
  String get tourSettingsTitle => 'على طريقتك';

  @override
  String get tourSettingsBody =>
      'بدّل بين العربية والإنجليزية، والوضع الفاتح والداكن.';

  @override
  String get tourHomeTitle => 'صفحتك الرئيسية';

  @override
  String get tourHomeBody => 'تمرين اليوم وموعد جلستك وهدف أسبوعك كلها هنا.';

  @override
  String get tourJoinTitle => 'انضم إلى مدربك';

  @override
  String get tourJoinBody =>
      'يمكن لمدربك دعوة بريدك الإلكتروني: ستظهر الدعوة هنا، فقط اضغط قبول. أو امسح رمز QR الخاص به، أو اكتب الرمز القصير الذي أعطاك إياه.';

  @override
  String get tourPlanTitle => 'خطتك';

  @override
  String get tourPlanBody => 'خطة مدربك يومًا بيوم، مع طريقة أداء كل تمرين.';

  @override
  String get tourProgressTitle => 'تقدّمك';

  @override
  String get tourProgressBody =>
      'الترقيات وأفضل أرقامك وصور التقدّم الخاصة التي تختار مشاركتها.';

  @override
  String tierPrice(String price) {
    return '$price ج.م / شهريًا';
  }

  @override
  String get needsYou => 'بحاجة إليك';

  @override
  String needNoPlan(String name) {
    return '$name ليس لديه خطة بعد';
  }

  @override
  String needNoTime(String name) {
    return '$name ليس لديه موعد جلسة';
  }

  @override
  String get needBuild => 'أنشئ الخطة';

  @override
  String get needSetTime => 'حدد الموعد';

  @override
  String get joinTitle => 'انضم إلى مدربك';

  @override
  String joinWait(String email) {
    return 'انتظر الدعوة: عندما يدعو مدربك $email ستظهر هنا مباشرة.';
  }

  @override
  String get joinOr => 'أو انضم الآن:';

  @override
  String planComing(String name) {
    return '$name يُعدّ خطتك';
  }

  @override
  String get planComingBody => 'ستظهر هنا فور حفظها.';

  @override
  String get tourNeedsTitle => 'بحاجة إليك';

  @override
  String get tourNeedsBody =>
      'يظهر هنا العملاء الذين ما زالوا بحاجة إلى خطة أو موعد جلسة، مع زر لإكمال ذلك. تختفي البطاقة عندما لا يبقى شيء.';

  @override
  String get dayPlanComing => 'خطتك في الطريق';

  @override
  String get discardSession => 'تجاهُل';

  @override
  String get discardTitle => 'تجاهُل هذه الحصة؟';

  @override
  String get discardBody => 'ستُحذف ولن يُسجَّل اليوم. لا يمكن التراجع عن ذلك.';

  @override
  String get discardFailed => 'تعذّر التجاهل. تحقّق من الاتصال.';

  @override
  String get invitePackageHint =>
      'الحصص التي دفعها المتدرّب. كل حصة تنتهي تُخصم منها.';

  @override
  String get noPackage => 'بلا باقة';

  @override
  String alreadySaved(String name) {
    return 'محفوظ بالفعل في التمارين المحفوظة باسم «$name»';
  }

  @override
  String get authPointPlan => 'خطتك كاملة على هاتفك';

  @override
  String get authPointLive => 'كل مجموعة تظهر لمدربك مباشرة';

  @override
  String get authPointAi => 'ملخص أسبوعي لتقدمك بالذكاء الاصطناعي';

  @override
  String get addTimeTitle => 'إضافة موعد؟';

  @override
  String get addTimeBody =>
      'يمكنك تحديد ساعة، أو اليوم فقط. ويستطيع المتدرب الحضور وبدء التمرين في أي وقت.';

  @override
  String get dayOnly => 'اليوم فقط';

  @override
  String get pickTime => 'اختيار الساعة';

  @override
  String get dayTrainTodayNoTime => 'لديك تمرين اليوم';

  @override
  String get nudgeCardTitle => 'اطمئنان 👋';

  @override
  String nudgeCardBody(int days) {
    return 'لا تمرين منذ $days يومًا. هل كل شيء على ما يرام؟ رُدّ هنا.';
  }

  @override
  String get nudgeCardNoWorkout =>
      'لا تمرين بعد. هل كل شيء على ما يرام؟ رُدّ هنا.';

  @override
  String get nudgeSentChat => 'أُرسل الاطمئنان إلى المحادثة';

  @override
  String get tabResearch => 'أبحاث';

  @override
  String get researchTitle => 'أحدث الأبحاث';

  @override
  String get researchSubtitle =>
      'أحدث دراسات التمرين والصحة من PubMed. اضغط على أي دراسة لقراءتها.';

  @override
  String get researchLoadFailed => 'تعذّر تحميل الدراسات. تحقّق من الاتصال.';

  @override
  String get researchEmpty => 'لا توجد دراسات الآن.';
}
