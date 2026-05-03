import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import '../../providers/tasks_provider.dart';
import '../../providers/locale_provider.dart';
import '../../constants/app_strings.dart';
import '../../constants/badge_definitions.dart';
import '../../models/task_completion.dart';
import '../../theme/app_theme.dart';
import '../badges/badges_screen.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  Map<String, Set<String>> _weeklyData = {};
  Map<String, Set<String>> _monthlyData = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final tasks = context.read<TasksProvider>();
    final w = await tasks.getWeeklyCompletions();
    final m = await tasks.getMonthlyCompletions();
    if (mounted) setState(() { _weeklyData = w; _monthlyData = m; _loading = false; });
  }

  List<DateTime> _weekDays() {
    final now = DateTime.now();
    final mon = now.subtract(Duration(days: now.weekday - 1));
    return List.generate(7, (i) => mon.add(Duration(days: i)));
  }

  int _streak() {
    int s = 0;
    var d = DateTime.now();
    for (int i = 0; i < 60; i++) {
      final key = TaskCompletion.dateKey(d);
      if ((_weeklyData[key] ?? _monthlyData[key] ?? {}).isEmpty) break;
      s++;
      d = d.subtract(const Duration(days: 1));
    }
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>().locale;
    final tasks = context.watch<TasksProvider>();
    final s = t(locale);
    final isAr = locale == 'ar';
    const daysEn = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    const daysAr = ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'];
    final days = isAr ? daysAr : daysEn;
    final weekDays = _weekDays();
    final totalMonth = _monthlyData.values.fold<int>(0, (sum, set) => sum + set.length);
    final streak = _streak();

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppDesign.bg,
        body: _loading
            ? const Center(child: CircularProgressIndicator(color: AppDesign.emerald, strokeWidth: 2))
            : RefreshIndicator(
                color: AppDesign.emerald,
                backgroundColor: AppDesign.card,
                onRefresh: _load,
                child: CustomScrollView(
                  slivers: [
                    // Header
                    SliverToBoxAdapter(
                      child: Container(
                        decoration: const BoxDecoration(gradient: AppDesign.headerGradient),
                        child: SafeArea(
                          bottom: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                            child: Column(
                              crossAxisAlignment: isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                              children: [
                                Text(s.progress, style: headline(26, weight: FontWeight.w800)),
                                const SizedBox(height: 16),
                                // Stats row
                                Row(
                                  children: [
                                    _StatBadge(
                                      icon: '🔥',
                                      value: '$streak',
                                      label: s.streak,
                                      gradientColors: const [Color(0xFFF97316), Color(0xFFEF4444)],
                                    ),
                                    const SizedBox(width: 12),
                                    _StatBadge(
                                      icon: '✅',
                                      value: '$totalMonth',
                                      label: s.totalCompleted,
                                      gradientColors: const [AppDesign.emeraldLight, Color(0xFF0D9488)],
                                    ),
                                    const SizedBox(width: 12),
                                    _StatBadge(
                                      icon: '⭐',
                                      value: '${tasks.totalPoints}',
                                      label: isAr ? 'نقاط' : 'Points',
                                      gradientColors: const [AppDesign.goldLight, AppDesign.gold],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([

                          // Badges shortcut
                          GestureDetector(
                            onTap: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => const BadgesScreen())),
                            child: Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppDesign.gold.withOpacity(0.15),
                                    AppDesign.purple.withOpacity(0.1),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppDesign.gold.withOpacity(0.25)),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [AppDesign.goldLight, AppDesign.gold],
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: AppDesign.glowShadow(AppDesign.gold, intensity: 0.3),
                                    ),
                                    child: const Text('🏆', style: TextStyle(fontSize: 20)),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          isAr ? 'الإنجازات والشارات' : 'Achievements & Badges',
                                          style: headline(15, weight: FontWeight.w700, color: AppDesign.goldLight),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          isAr
                                              ? '${tasks.earnedBadgeIds.length} من ${allBadges.length} شارة مكتسبة'
                                              : '${tasks.earnedBadgeIds.length}/${allBadges.length} badges earned',
                                          style: body(12, color: AppDesign.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    isAr ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                                    color: AppDesign.gold,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Weekly calendar
                          _Card(
                            title: s.weeklyProgress,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: List.generate(7, (i) {
                                final day = weekDays[i];
                                final key = TaskCompletion.dateKey(day);
                                final done = (_weeklyData[key] ?? {}).length;
                                final total = tasks.todayTasks.length.clamp(1, 999);
                                final isToday = day.day == DateTime.now().day && day.month == DateTime.now().month;
                                final hasPassed = !day.isAfter(DateTime.now());
                                final hasData = hasPassed && done > 0;
                                final fullDay = hasPassed && done >= total;

                                return Column(
                                  children: [
                                    Text(days[i],
                                        style: body(11,
                                            color: isToday ? AppDesign.emerald : AppDesign.textMuted,
                                            weight: isToday ? FontWeight.w700 : FontWeight.w500)),
                                    const SizedBox(height: 6),
                                    AnimatedContainer(
                                      duration: const Duration(milliseconds: 300),
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: fullDay
                                            ? const LinearGradient(
                                                colors: [AppDesign.emeraldLight, Color(0xFF0D9488)])
                                            : hasData
                                                ? LinearGradient(colors: [
                                                    AppDesign.emerald.withOpacity(0.3),
                                                    AppDesign.emerald.withOpacity(0.1),
                                                  ])
                                                : null,
                                        color: hasPassed && !hasData ? AppDesign.card : null,
                                        border: isToday
                                            ? Border.all(color: AppDesign.emerald, width: 2)
                                            : null,
                                        boxShadow: fullDay
                                            ? AppDesign.glowShadow(AppDesign.emerald, intensity: 0.3)
                                            : null,
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${day.day}',
                                          style: body(12,
                                              weight: FontWeight.w700,
                                              color: fullDay
                                                  ? Colors.white
                                                  : isToday
                                                      ? AppDesign.emerald
                                                      : AppDesign.textSecondary),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    if (hasPassed)
                                      Text('$done',
                                          style: body(10, color: AppDesign.textMuted)),
                                  ],
                                );
                              }),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Category breakdown
                          _Card(
                            title: s.monthlyStats,
                            child: Column(
                              children: ['prayers', 'fasting', 'dhikr', 'quran', 'other'].map((cat) {
                                final catTasks = tasks.allTasks.where((tt) => tt.category == cat && tt.isEnabled).toList();
                                if (catTasks.isEmpty) return const SizedBox.shrink();
                                final done = _monthlyData.values.fold<int>(0, (sum, set) =>
                                    sum + set.where((id) => catTasks.any((tt) => tt.id == id)).length);
                                final possible = (catTasks.length * _monthlyData.length.clamp(1, 31)).toDouble();
                                final rate = possible == 0 ? 0.0 : (done / possible).clamp(0.0, 1.0);
                                final catColors = AppDesign.categoryColors(cat);
                                final label = _catLabel(cat, locale);

                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                width: 10,
                                                height: 10,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  gradient: LinearGradient(colors: catColors),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(label, style: arabic(13, weight: FontWeight.w600)),
                                            ],
                                          ),
                                          Text('${(rate * 100).toInt()}%',
                                              style: body(12,
                                                  color: catColors[0], weight: FontWeight.w700)),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      LinearPercentIndicator(
                                        lineHeight: 6,
                                        percent: rate,
                                        linearGradient: LinearGradient(colors: catColors),
                                        backgroundColor: AppDesign.card,
                                        barRadius: const Radius.circular(3),
                                        padding: EdgeInsets.zero,
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  String _catLabel(String cat, String locale) {
    final s = t(locale);
    switch (cat) {
      case 'prayers': return s.categoryPrayers;
      case 'fasting': return s.categoryFasting;
      case 'dhikr': return s.categoryDhikr;
      case 'quran': return s.categoryQuran;
      default: return s.categoryOther;
    }
  }
}

class _StatBadge extends StatelessWidget {
  final String icon;
  final String value;
  final String label;
  final List<Color> gradientColors;

  const _StatBadge({
    required this.icon,
    required this.value,
    required this.label,
    required this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: gradientColors.map((c) => c.withOpacity(0.12)).toList()),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: gradientColors[0].withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 4),
            Text(value,
                style: headline(20,
                    weight: FontWeight.w900, color: gradientColors[0])),
            const SizedBox(height: 2),
            Text(label,
                style: body(10, color: AppDesign.textMuted),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final String title;
  final Widget child;

  const _Card({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: headline(15, weight: FontWeight.w700)),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
