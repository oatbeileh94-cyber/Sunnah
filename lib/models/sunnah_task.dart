class SunnahTask {
  final String id;
  final String titleEn;
  final String titleAr;
  final String category; // prayers | fasting | dhikr | quran | other
  final String frequency; // daily | weekly_monday | weekly_thursday | weekly_friday | monthly_13 | monthly_14 | monthly_15
  final bool isCustom;
  bool isEnabled;
  String? notificationTime; // "HH:mm"

  SunnahTask({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.category,
    required this.frequency,
    this.isCustom = false,
    this.isEnabled = true,
    this.notificationTime,
  });

  String title(String locale) => locale == 'ar' ? titleAr : titleEn;

  bool isRelevantForDate(DateTime date) {
    switch (frequency) {
      case 'daily':
        return true;
      case 'weekly_monday':
        return date.weekday == DateTime.monday;
      case 'weekly_thursday':
        return date.weekday == DateTime.thursday;
      case 'weekly_friday':
        return date.weekday == DateTime.friday;
      case 'monthly_13':
        return date.day == 13;
      case 'monthly_14':
        return date.day == 14;
      case 'monthly_15':
        return date.day == 15;
      default:
        return true;
    }
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'titleEn': titleEn,
        'titleAr': titleAr,
        'category': category,
        'frequency': frequency,
        'isCustom': isCustom,
        'isEnabled': isEnabled,
        'notificationTime': notificationTime,
      };

  factory SunnahTask.fromMap(Map<String, dynamic> map) => SunnahTask(
        id: map['id'] ?? '',
        titleEn: map['titleEn'] ?? '',
        titleAr: map['titleAr'] ?? '',
        category: map['category'] ?? 'other',
        frequency: map['frequency'] ?? 'daily',
        isCustom: map['isCustom'] ?? false,
        isEnabled: map['isEnabled'] ?? true,
        notificationTime: map['notificationTime'],
      );

  SunnahTask copyWith({
    String? titleEn,
    String? titleAr,
    String? category,
    String? frequency,
    bool? isEnabled,
    String? notificationTime,
  }) =>
      SunnahTask(
        id: id,
        titleEn: titleEn ?? this.titleEn,
        titleAr: titleAr ?? this.titleAr,
        category: category ?? this.category,
        frequency: frequency ?? this.frequency,
        isCustom: isCustom,
        isEnabled: isEnabled ?? this.isEnabled,
        notificationTime: notificationTime ?? this.notificationTime,
      );
}
