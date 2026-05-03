import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/tasks_provider.dart';
import '../../providers/locale_provider.dart';
import '../../constants/badge_definitions.dart';
import '../../theme/app_theme.dart';

class BadgesScreen extends StatelessWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>().locale;
    final tasks = context.watch<TasksProvider>();
    final isAr = locale == 'ar';
    final earned = tasks.earnedBadgeIds;

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppDesign.bg,
        body: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Container(
                decoration: const BoxDecoration(gradient: AppDesign.headerGradient),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      // Back row
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppDesign.card,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppDesign.cardBorder),
                                ),
                                child: Icon(
                                  isAr ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_rounded,
                                  color: AppDesign.textPrimary,
                                  size: 18,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Points banner
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                        child: Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF2A1800), Color(0xFF3D2500)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: AppDesign.gold.withOpacity(0.3)),
                            boxShadow: AppDesign.glowShadow(AppDesign.gold, intensity: 0.15),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    colors: [AppDesign.goldLight, AppDesign.gold],
                                  ),
                                  boxShadow: AppDesign.glowShadow(AppDesign.gold, intensity: 0.4),
                                ),
                                child: const Center(
                                    child: Text('⭐', style: TextStyle(fontSize: 30))),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${tasks.totalPoints}',
                                      style: headline(38, weight: FontWeight.w900, color: AppDesign.goldLight),
                                    ),
                                    Text(
                                      isAr ? 'نقطة إجمالية' : 'Total Points',
                                      style: body(14, color: AppDesign.gold.withOpacity(0.7)),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${earned.length}/${allBadges.length}',
                                    style: headline(18, weight: FontWeight.w800, color: AppDesign.textPrimary),
                                  ),
                                  Text(
                                    isAr ? 'شارة' : 'badges',
                                    style: body(12, color: AppDesign.textMuted),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Grid
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.8,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, i) {
                    final badge = allBadges[i];
                    final isEarned = earned.contains(badge.id);
                    final earnedAt = tasks.getBadgeEarnedAt(badge.id);
                    return _BadgeCard(
                      badge: badge,
                      isEarned: isEarned,
                      earnedAt: earnedAt,
                      locale: locale,
                    );
                  },
                  childCount: allBadges.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgeCard extends StatelessWidget {
  final dynamic badge;
  final bool isEarned;
  final DateTime? earnedAt;
  final String locale;

  const _BadgeCard({
    required this.badge,
    required this.isEarned,
    required this.earnedAt,
    required this.locale,
  });

  String _fmt(DateTime d, String locale) {
    const mEn = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    const mAr = ['يناير','فبراير','مارس','أبريل','مايو','يونيو','يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر'];
    return locale == 'ar' ? '${d.day} ${mAr[d.month - 1]}' : '${mEn[d.month - 1]} ${d.day}';
  }

  @override
  Widget build(BuildContext context) {
    final isAr = locale == 'ar';
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(16),
      decoration: isEarned
          ? BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppDesign.gold.withOpacity(0.12),
                  AppDesign.purple.withOpacity(0.06),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppDesign.gold.withOpacity(0.35), width: 1.5),
              boxShadow: AppDesign.glowShadow(AppDesign.gold, intensity: 0.12),
            )
          : cardDecoration(radius: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: isEarned
                      ? LinearGradient(
                          colors: [
                            AppDesign.gold.withOpacity(0.2),
                            AppDesign.goldLight.withOpacity(0.1),
                          ],
                        )
                      : null,
                  color: isEarned ? null : AppDesign.surface,
                  border: isEarned
                      ? Border.all(color: AppDesign.gold.withOpacity(0.3))
                      : null,
                ),
              ),
              Text(
                badge.emoji,
                style: TextStyle(
                  fontSize: 32,
                  color: isEarned ? null : null,
                ),
              ),
              if (!isEarned)
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppDesign.bg.withOpacity(0.65),
                  ),
                  child: const Icon(Icons.lock_outline_rounded,
                      color: AppDesign.textMuted, size: 22),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            badge.title(locale),
            style: (isAr ? arabic(13, weight: FontWeight.w700) : headline(13, weight: FontWeight.w700))
                .copyWith(color: isEarned ? AppDesign.goldLight : AppDesign.textSecondary),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 5),
          if (isEarned && earnedAt != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppDesign.emerald.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppDesign.emerald.withOpacity(0.2)),
              ),
              child: Text(
                _fmt(earnedAt!, locale),
                style: body(10, color: AppDesign.emerald, weight: FontWeight.w600),
              ),
            )
          else
            Text(
              badge.description(locale),
              style: body(11, color: AppDesign.textMuted),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }
}
