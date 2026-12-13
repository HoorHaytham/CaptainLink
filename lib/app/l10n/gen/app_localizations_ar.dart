// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get loadErrorTitle => 'مقدرناش نحمّل ده';

  @override
  String get loadErrorBody => 'اتأكد من النت وحاول تاني.';

  @override
  String get proFeature =>
      'ميزة في باقة Pro. غيّر الباقة من البروفايل ← الاشتراك.';

  @override
  String get packageTitle => 'باقة الحصص';

  @override
  String get packageNew => 'باقة جديدة';

  @override
  String get packageSessions => 'عدد الحصص في الباقة';

  @override
  String get packageUsedUp => 'الحصص خلصت. تبدأ باقة جديدة؟';

  @override
  String get confirm => 'تأكيد';

  @override
  String get assessmentNew => 'تقييم جديد';

  @override
  String get assessmentEdit => 'تعديل التقييم';

  @override
  String get assessmentNone => 'مفيش تقييمات لسه';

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
  String get metricHips => 'الهيبس';

  @override
  String get metricChest => 'الصدر';

  @override
  String get metricArm => 'الدراع';

  @override
  String get metricThigh => 'الفخذ';

  @override
  String get assessmentTemplate => 'القياسات';

  @override
  String get assessmentCustom => 'نتايج إضافية';

  @override
  String get assessmentAddCustom => 'ضيف نتيجة';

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
  String get assessmentDeleteTitle => 'تمسح التقييم ده؟';

  @override
  String get assessmentDeleteBody =>
      'النتايج والتقرير والصور هيتمسحوا عندك وعند العميل.';

  @override
  String get assessmentEmpty => 'ضيف نتيجة واحدة على الأقل أو ملف.';

  @override
  String get assessmentFromFile => 'من ملف';

  @override
  String get vsLast => 'عن المرة اللي فاتت';

  @override
  String get fileTooBig => 'الملف كبير أوي (أقصى حاجة 10 ميجا).';

  @override
  String get couldNotOpen => 'مقدرناش نفتح الملف.';

  @override
  String get clientSettings => 'إعدادات العميل';

  @override
  String get pauseClient => 'إيقاف العميل مؤقتًا';

  @override
  String get resumeClient => 'رجّع العميل';

  @override
  String get pauseExplain =>
      'العميل الموقوف بيفضل معاه البرنامج والسجل للقراية بس، وبيفضّي مكان في باقتك.';

  @override
  String get pausedBanner =>
      'موقوف مؤقتًا: للقراية بس دلوقتي. الكابتن يقدر يرجّعه.';

  @override
  String get paused => 'موقوف';

  @override
  String get subscription => 'الاشتراك';

  @override
  String get subscriptionNote => 'نسخة المشروع: مفيش دفع حقيقي، التغيير ببلاش.';

  @override
  String tierClients(int max) {
    return 'لحد $max عميل نشط';
  }

  @override
  String get tierNoLimit => 'من غير حد للعملاء';

  @override
  String get tierFeaturesFree => 'البرامج، التسجيل، الشات، مكتبة التمارين';

  @override
  String get tierFeaturesPaid =>
      'كل اللي في Free + ملخصات AI، تقييمات، باقات حصص';

  @override
  String get tierPriceTbd => 'السعر لسه متحددش';

  @override
  String get tierCurrent => 'باقتك الحالية';

  @override
  String tierSwitch(String tier) {
    return 'حوّل لـ $tier';
  }

  @override
  String tierChanged(String tier) {
    return 'إنت دلوقتي على $tier.';
  }

  @override
  String get downgradeTitle => 'اختار مين يفضل نشط';

  @override
  String downgradeBody(String tier, int max) {
    return 'باقة $tier بتسمح بـ $max عميل نشط. الباقيين هيتوقفوا مؤقتًا: البرنامج والسجل يفضلوا معاهم للقراية بس.';
  }

  @override
  String downgradeConfirm(int count) {
    return 'أوقف $count وحوّل';
  }

  @override
  String get aiSummary => 'ملخص الأسبوع بالذكاء الاصطناعي';

  @override
  String get aiProOnly =>
      'ميزة Pro: Gemini بيقرا أسبوع العميل ويقولك تركز على إيه.';

  @override
  String get aiWrite => 'اكتب ملخص الأسبوع ده';

  @override
  String get aiRewrite => 'اكتبه تاني';

  @override
  String get aiWriting => 'Gemini بيكتب…';

  @override
  String get aiWins => 'إنجازات';

  @override
  String get aiStalled => 'واقف مكانه';

  @override
  String get aiFocus => 'ركّز الأسبوع القادم على';

  @override
  String get aiFailed => 'معرفناش نكتب الملخص. جرّب تاني.';

  @override
  String get aiBusy => 'الذكاء الاصطناعي مشغول. جرّب كمان دقيقة.';

  @override
  String get aiPrivacy =>
      'بنبعت للذكاء الاصطناعي أرقام وأسامي تمارين بس، من غير أسامي ناس.';

  @override
  String get open => 'افتح';

  @override
  String get nudge => 'فكّره';

  @override
  String get nudgeSent => 'اتبعت تذكير';

  @override
  String get sendTestPush => 'ابعتلي إشعار تجربة';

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
  String get tabPackage => 'باقة الحصص';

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

  @override
  String get editPlan => 'عدّل البرنامج';

  @override
  String get buildPlan => 'اعمل برنامج';

  @override
  String get newPlan => 'برنامج جديد';

  @override
  String get addDay => 'ضيف يوم';

  @override
  String get dayName => 'اسم اليوم';

  @override
  String get renameDay => 'غيّر اسم اليوم';

  @override
  String dayNumber(int n) {
    return 'يوم $n';
  }

  @override
  String deleteDayTitle(String name) {
    return 'تمسح $name؟';
  }

  @override
  String get deleteDayBody =>
      'تمارينه هتتشال من البرنامج. التمارين اللي اتعملت قبل كده هتفضل في السجل.';

  @override
  String get longPressDaysHint => 'دوس مطوّل على يوم عشان تضيف أو تمسح أيام';

  @override
  String get noDaysYet => 'لسه مفيش أيام تمرين. ضيف أول يوم.';

  @override
  String get noExercisesInDay => 'لسه مفيش تمارين. دوس \"ضيف تمرين\".';

  @override
  String get addExercise => 'ضيف تمرين';

  @override
  String get addToDay => 'ضيفه لليوم';

  @override
  String exercisesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n تمرين',
      few: '$n تمارين',
      two: 'تمرينين',
      one: 'تمرين واحد',
      zero: 'مفيش تمارين',
    );
    return '$_temp0';
  }

  @override
  String get sets => 'مجموعات';

  @override
  String get reps => 'عدّات';

  @override
  String get time => 'وقت';

  @override
  String get rest => 'راحة';

  @override
  String get weightKg => 'كجم';

  @override
  String get repFrom => 'من';

  @override
  String get repTo => 'لحد';

  @override
  String get seconds => 'ثواني';

  @override
  String get typeRepRange => 'مدى عدّات';

  @override
  String get typeFixedReps => 'عدّات ثابتة';

  @override
  String get typeTime => 'وقت';

  @override
  String get repRangeHint =>
      'تمارين مدى العدّات بس هي اللي بتعلّي الوزن (Level up).';

  @override
  String get bestsHint => 'النوع ده بيسجّل أحسن رقم بدل الـ Level up.';

  @override
  String get supersetWithNext => 'سوبر سِت مع اللي بعده';

  @override
  String get superset => 'سوبر سِت';

  @override
  String get exerciseDetails => 'تفاصيل التمرين';

  @override
  String get youtubeLink => 'لينك يوتيوب (اختياري)';

  @override
  String get notYoutube => 'ده مش لينك يوتيوب';

  @override
  String get remove => 'شيل';

  @override
  String get noWeight => 'من غير وزن';

  @override
  String planSaved(int v) {
    return 'اتحفظ كنسخة $v. التغييرات هتبدأ من الحصة الجاية.';
  }

  @override
  String get saveFailed => 'معرفناش نحفظ. اتأكد من النت وجرّب تاني.';

  @override
  String get unsavedTitle => 'تخرج من غير ما تحفظ؟';

  @override
  String get unsavedBody => 'التعديلات اللي عملتها على البرنامج هتضيع.';

  @override
  String get leave => 'اخرج';

  @override
  String get keepEditing => 'كمّل تعديل';

  @override
  String get startSession => 'ابدأ الحصة';

  @override
  String get resumeSession => 'أكمل الحصة';

  @override
  String get startWorkout => 'ابدأ التمرين';

  @override
  String get otherDay => 'يوم آخر';

  @override
  String get pickDay => 'اختر يومًا';

  @override
  String nextUpDay(String day) {
    return 'التالي: $day';
  }

  @override
  String get liveNow => 'مباشر';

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
  String get colLast => 'آخر مرة';

  @override
  String get colKg => 'كجم';

  @override
  String get colReps => 'عدات';

  @override
  String get colTime => 'الوقت';

  @override
  String get restLabel => 'راحة';

  @override
  String get plus15 => '+15 ث';

  @override
  String get skip => 'تخطَّ';

  @override
  String get levelUp => 'ارفع الوزن';

  @override
  String get goHeavier => 'وصلت للحد الأعلى آخر مرة: زوّد الوزن';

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
      'لما توصل للحد الأعلى من العدات تترقى: وقت وزن أثقل.';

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
  String get noPhotosShared => 'لا توجد صور تقدم مُرسلة بعد.';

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
    return '$n عدّة عن المرة السابقة';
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
  String get mediaPhotos => 'الصور';

  @override
  String get mediaVoice => 'الرسائل الصوتية';

  @override
  String get noMediaYet => 'لا يوجد شيء هنا بعد.';

  @override
  String get aiFocusThisWeek => 'ركّز بقية هذا الأسبوع على';

  @override
  String aiCovers(String week, String when) {
    return 'أسبوع $week · كُتب $when';
  }
}
