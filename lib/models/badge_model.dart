enum BadgeType { points, streak, perfectDay, perfectDayCount }

class BadgeDefinition {
  final String id;
  final String titleEn;
  final String titleAr;
  final String descriptionEn;
  final String descriptionAr;
  final String emoji;
  final BadgeType type;
  final int requirement;

  const BadgeDefinition({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.descriptionEn,
    required this.descriptionAr,
    required this.emoji,
    required this.type,
    required this.requirement,
  });

  String title(String locale) => locale == 'ar' ? titleAr : titleEn;
  String description(String locale) =>
      locale == 'ar' ? descriptionAr : descriptionEn;
}

class EarnedBadge {
  final String badgeId;
  final DateTime earnedAt;

  const EarnedBadge({required this.badgeId, required this.earnedAt});
}
