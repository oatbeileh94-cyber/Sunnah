import '../models/sunnah_task.dart';

final List<SunnahTask> predefinedTasks = [
  // ─── Prayers (Daily) ───────────────────────────────────────────────────────
  SunnahTask(
    id: 'fajr_sunnah',
    titleEn: 'Fajr Sunnah (2 Rakaat)',
    titleAr: 'سنة الفجر (ركعتان)',
    category: 'prayers',
    frequency: 'daily',
  ),
  SunnahTask(
    id: 'dhuhr_sunnah_before',
    titleEn: 'Dhuhr Sunnah Before (4 Rakaat)',
    titleAr: 'سنة الظهر القبلية (٤ ركعات)',
    category: 'prayers',
    frequency: 'daily',
  ),
  SunnahTask(
    id: 'dhuhr_sunnah_after',
    titleEn: 'Dhuhr Sunnah After (2 Rakaat)',
    titleAr: 'سنة الظهر البعدية (ركعتان)',
    category: 'prayers',
    frequency: 'daily',
  ),
  SunnahTask(
    id: 'maghrib_sunnah',
    titleEn: 'Maghrib Sunnah (2 Rakaat)',
    titleAr: 'سنة المغرب (ركعتان)',
    category: 'prayers',
    frequency: 'daily',
  ),
  SunnahTask(
    id: 'isha_sunnah',
    titleEn: 'Isha Sunnah (2 Rakaat)',
    titleAr: 'سنة العشاء (ركعتان)',
    category: 'prayers',
    frequency: 'daily',
  ),
  SunnahTask(
    id: 'witr',
    titleEn: 'Witr Prayer',
    titleAr: 'صلاة الوتر',
    category: 'prayers',
    frequency: 'daily',
  ),
  SunnahTask(
    id: 'duha',
    titleEn: 'Duha Prayer (2–8 Rakaat)',
    titleAr: 'صلاة الضحى (٢–٨ ركعات)',
    category: 'prayers',
    frequency: 'daily',
  ),
  SunnahTask(
    id: 'tahajjud',
    titleEn: 'Tahajjud / Qiyam al-Layl',
    titleAr: 'صلاة التهجد / قيام الليل',
    category: 'prayers',
    frequency: 'daily',
    isEnabled: false,
  ),

  // ─── Dhikr (Daily) ─────────────────────────────────────────────────────────
  SunnahTask(
    id: 'morning_adhkar',
    titleEn: 'Morning Adhkar',
    titleAr: 'أذكار الصباح',
    category: 'dhikr',
    frequency: 'daily',
  ),
  SunnahTask(
    id: 'evening_adhkar',
    titleEn: 'Evening Adhkar',
    titleAr: 'أذكار المساء',
    category: 'dhikr',
    frequency: 'daily',
  ),
  SunnahTask(
    id: 'ayat_kursi',
    titleEn: 'Ayat al-Kursi After Each Prayer',
    titleAr: 'آية الكرسي بعد كل صلاة',
    category: 'dhikr',
    frequency: 'daily',
  ),
  SunnahTask(
    id: 'sleep_dua',
    titleEn: 'Sleep Du\'a & Right Side',
    titleAr: 'دعاء النوم والنوم على الجنب الأيمن',
    category: 'dhikr',
    frequency: 'daily',
  ),

  // ─── Quran (Daily) ─────────────────────────────────────────────────────────
  SunnahTask(
    id: 'quran_daily',
    titleEn: 'Daily Quran Reading',
    titleAr: 'قراءة القرآن اليومية',
    category: 'quran',
    frequency: 'daily',
  ),

  // ─── Other (Daily) ─────────────────────────────────────────────────────────
  SunnahTask(
    id: 'miswak',
    titleEn: 'Miswak',
    titleAr: 'السواك',
    category: 'other',
    frequency: 'daily',
  ),

  // ─── Fasting (Weekly) ──────────────────────────────────────────────────────
  SunnahTask(
    id: 'fast_monday',
    titleEn: 'Fasting on Monday',
    titleAr: 'صيام يوم الاثنين',
    category: 'fasting',
    frequency: 'weekly_monday',
  ),
  SunnahTask(
    id: 'fast_thursday',
    titleEn: 'Fasting on Thursday',
    titleAr: 'صيام يوم الخميس',
    category: 'fasting',
    frequency: 'weekly_thursday',
  ),

  // ─── Quran + Other (Friday) ────────────────────────────────────────────────
  SunnahTask(
    id: 'kahf_friday',
    titleEn: 'Surah Al-Kahf (Friday)',
    titleAr: 'سورة الكهف (يوم الجمعة)',
    category: 'quran',
    frequency: 'weekly_friday',
  ),
  SunnahTask(
    id: 'ghusl_friday',
    titleEn: 'Friday Ghusl',
    titleAr: 'غسل الجمعة',
    category: 'other',
    frequency: 'weekly_friday',
  ),

  // ─── Fasting (White Days) ──────────────────────────────────────────────────
  SunnahTask(
    id: 'white_day_13',
    titleEn: 'White Day Fast — 13th',
    titleAr: 'صيام الأيام البيض — ١٣',
    category: 'fasting',
    frequency: 'monthly_13',
  ),
  SunnahTask(
    id: 'white_day_14',
    titleEn: 'White Day Fast — 14th',
    titleAr: 'صيام الأيام البيض — ١٤',
    category: 'fasting',
    frequency: 'monthly_14',
  ),
  SunnahTask(
    id: 'white_day_15',
    titleEn: 'White Day Fast — 15th',
    titleAr: 'صيام الأيام البيض — ١٥',
    category: 'fasting',
    frequency: 'monthly_15',
  ),
];
