import 'package:flutter/widgets.dart';

/// ExerciseDB's tags (body parts, muscles, equipment) in Arabic
/// (rehearsal #35). The API only speaks English and uses a small fixed
/// vocabulary, so one lookup table covers it. Exercise NAMES and
/// machine names stay English (SPEC §5, Hoor's call Dec 13): gyms
/// label machines in English, so that's what clients look for.
/// An unknown tag falls back to the English word, never to nothing.
String exerciseTerm(BuildContext context, String term) {
  if (Localizations.localeOf(context).languageCode != 'ar') return term;
  // Spaces are ignored: the API writes both "body weight" and "bodyweight".
  return _squashed[_squash(term)] ?? term;
}

String _squash(String s) => s.toLowerCase().replaceAll(' ', '');

final _squashed = {for (final e in _ar.entries) _squash(e.key): e.value};

const _ar = {
  // Body parts (the library filter chips).
  'chest': 'الصدر',
  'back': 'الظهر',
  'shoulders': 'الأكتاف',
  'upper arms': 'أعلى الذراعين',
  'lower arms': 'الساعدان',
  'upper legs': 'أعلى الساقين',
  'lower legs': 'أسفل الساقين',
  'waist': 'الخصر',
  'cardio': 'تمارين القلب',
  'neck': 'الرقبة',

  // Muscles.
  'abs': 'عضلات البطن',
  'lower abs': 'أسفل البطن',
  'core': 'عضلات الجذع',
  'obliques': 'العضلات المائلة',
  'pectorals': 'عضلات الصدر',
  'upper chest': 'أعلى الصدر',
  'biceps': 'العضلة ذات الرأسين',
  'triceps': 'العضلة ثلاثية الرؤوس',
  'brachialis': 'العضلة العضدية',
  'forearms': 'الساعدان',
  'wrists': 'الرسغان',
  'wrist flexors': 'قابضات الرسغ',
  'wrist extensors': 'باسطات الرسغ',
  'grip muscles': 'عضلات القبضة',
  'hands': 'اليدان',
  'delts': 'الكتف الدالية',
  'deltoids': 'الكتف الدالية',
  'rear deltoids': 'الكتف الخلفية',
  'rotator cuff': 'الكفة المدوّرة',
  'serratus anterior': 'العضلة المنشارية',
  'lats': 'الظهرية العريضة',
  'latissimus dorsi': 'الظهرية العريضة',
  'traps': 'العضلة شبه المنحرفة',
  'trapezius': 'العضلة شبه المنحرفة',
  'rhomboids': 'العضلات المعيّنية',
  'levator scapulae': 'رافعة الكتف',
  'upper back': 'أعلى الظهر',
  'lower back': 'أسفل الظهر',
  'spine': 'العمود الفقري',
  'sternocleidomastoid': 'عضلة الرقبة الجانبية',
  'glutes': 'عضلات المؤخرة',
  'hip flexors': 'قابضات الورك',
  'abductors': 'العضلات المبعِدة',
  'adductors': 'العضلات المقرِّبة',
  'inner thighs': 'باطن الفخذ',
  'groin': 'أصل الفخذ',
  'quads': 'العضلة الرباعية',
  'quadriceps': 'العضلة الرباعية',
  'hamstrings': 'أوتار الركبة الخلفية',
  'calves': 'السمانة',
  'soleus': 'العضلة النعلية',
  'shins': 'قصبة الساق',
  'ankles': 'الكاحلان',
  'ankle stabilizers': 'مثبتات الكاحل',
  'feet': 'القدمان',
  'cardiovascular system': 'القلب والأوعية الدموية',

  // Simple equipment. Machines are left out on purpose: they stay English.
  'body weight': 'وزن الجسم',
  'barbell': 'بار حديد',
  'olympic barbell': 'بار أولمبي',
  'ez barbell': 'بار EZ',
  'trap bar': 'بار سداسي',
  'dumbbell': 'دمبل',
  'kettlebell': 'كيتل بل',
  'band': 'شريط مطاطي',
  'resistance band': 'شريط مقاومة',
  'rope': 'حبل',
  'medicine ball': 'كرة طبية',
  'stability ball': 'كرة التوازن',
  'bosu ball': 'كرة بوسو',
  'roller': 'أسطوانة',
  'wheel roller': 'عجلة البطن',
  'weighted': 'بأوزان إضافية',
  'assisted': 'بمساعدة',
  'hammer': 'مطرقة',
  'tire': 'إطار',
};
