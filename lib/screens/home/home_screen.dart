import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tasks_provider.dart';
import '../../providers/locale_provider.dart';
import '../../constants/app_strings.dart';
import '../../theme/app_theme.dart';
import '../../widgets/category_section.dart';
import '../../widgets/floating_bottom_nav.dart';
import '../../widgets/badge_earned_dialog.dart';
import '../progress/progress_screen.dart';
import '../settings/settings_screen.dart';
import '../badges/badges_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTab = 0;
  static const _categoryOrder = [
    'prayers', 'dhikr', 'quran', 'fasting', 'other'
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _checkPendingBadges();
  }

  void _checkPendingBadges() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final tasks = context.read<TasksProvider>();
      final locale = context.read<LocaleProvider>().locale;
      if (tasks.pendingBadges.isNotEmpty) {
        final badges = List.of(tasks.pendingBadges);
        tasks.clearPendingBadges();
        Future.forEach(badges,
            (badge) async => BadgeEarnedDialog.show(context, badge, locale));
      }
    });
  }

  String _greeting(String locale) {
    final h = DateTime.now().hour;
    final s = t(locale);
    if (h < 12) return s.greetingMorning;
    if (h < 17) return s.greetingAfternoon;
    return s.greetingEvening;
  }

  String _dayLabel(String locale) {
    final now = DateTime.now();
    const daysEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const daysAr = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
    const monthsEn = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    const monthsAr = ['يناير','فبراير','مارس','أبريل','مايو','يونيو','يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر'];
    if (locale == 'ar') {
      return '${daysAr[now.weekday - 1]}، ${now.day} ${monthsAr[now.month - 1]}';
    }
    return '${daysEn[now.weekday - 1]}, ${monthsEn[now.month - 1]} ${now.day}';
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>().locale;
    final s = t(locale);
    final tasks = context.watch<TasksProvider>();
    final isAr = locale == 'ar';

    if (tasks.pendingBadges.isNotEmpty) _checkPendingBadges();

    final pages = [
      _buildHome(context, s, tasks, locale, isAr),
      const ProgressScreen(),
      const SettingsScreen(),
    ];

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppDesign.bg,
        extendBody: true,
        body: pages[_currentTab],
        bottomNavigationBar: FloatingBottomNav(
          currentIndex: _currentTab,
          onTap: (i) => setState(() => _currentTab = i),
          items: [
            FloatingNavItem(
              icon: Icons.home_outlined,
              activeIcon: Icons.home_rounded,
              label: s.home,
            ),
            FloatingNavItem(
              icon: Icons.bar_chart_outlined,
              activeIcon: Icons.bar_chart_rounded,
              label: s.progress,
            ),
            FloatingNavItem(
              icon: Icons.settings_outlined,
              activeIcon: Icons.settings_rounded,
              label: s.settings,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHome(BuildContext context, AppStrings s, TasksProvider tasks,
      String locale, bool isAr) {
    final auth = context.watch<AuthProvider>();
    final name = auth.user?.displayName?.split(' ').first ?? '';
    final byCategory = tasks.todayTasksByCategory;

    return CustomScrollView(
      slivers: [
        // ── Header ────────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(
              gradient: AppDesign.headerGradient,
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top row: greeting + points pill
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: isAr
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_greeting(locale)},',
                                style: body(14,
                                    color: AppDesign.textSecondary),
                              ),
                              Text(
                                name,
                                style: headline(26,
                                    weight: FontWeight.w800,
                                    color: AppDesign.textPrimary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _dayLabel(locale),
                                style: body(13,
                                    color: AppDesign.textMuted,
                                    weight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                        // Points pill + badges tap
                        GestureDetector(
                          onTap: () => Navigator.push(context,
                              MaterialPageRoute(
                                  builder: (_) => const BadgesScreen())),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF2A1A00),
                                  Color(0xFF3D2800)
                                ],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: AppDesign.gold.withOpacity(0.4)),
                              boxShadow: AppDesign.glowShadow(AppDesign.gold,
                                  intensity: 0.2),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('⭐',
                                    style: TextStyle(fontSize: 16)),
                                const SizedBox(width: 6),
                                Text(
                                  '${tasks.totalPoints}',
                                  style: headline(16,
                                      weight: FontWeight.w800,
                                      color: AppDesign.goldLight),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Progress card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppDesign.emerald.withOpacity(0.12),
                            AppDesign.emeraldDark.withOpacity(0.06),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                            color: AppDesign.emerald.withOpacity(0.2)),
                      ),
                      child: Row(
                        children: [
                          CircularPercentIndicator(
                            radius: 50,
                            lineWidth: 7,
                            percent: tasks.todayProgress,
                            center: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${(tasks.todayProgress * 100).toInt()}%',
                                  style: headline(16,
                                      weight: FontWeight.w800,
                                      color: AppDesign.emeraldLight),
                                ),
                              ],
                            ),
                            progressColor: AppDesign.emeraldLight,
                            backgroundColor:
                                AppDesign.emerald.withOpacity(0.12),
                            circularStrokeCap: CircularStrokeCap.round,
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: isAr
                                  ? CrossAxisAlignment.end
                                  : CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.todayTasks,
                                  style: arabic(14,
                                      weight: FontWeight.w700,
                                      color: AppDesign.textPrimary),
                                ),
                                const SizedBox(height: 4),
                                RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '${tasks.completedTodayCount}',
                                        style: headline(28,
                                            weight: FontWeight.w900,
                                            color: AppDesign.emeraldLight),
                                      ),
                                      TextSpan(
                                        text: ' / ${tasks.totalTodayCount}',
                                        style: body(16,
                                            color: AppDesign.textSecondary,
                                            weight: FontWeight.w500),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  isAr ? 'سنة مكتملة اليوم' : 'completed today',
                                  style: body(12,
                                      color: AppDesign.textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // ── Task List ─────────────────────────────────────────────────────
        if (tasks.isLoading)
          const SliverFillRemaining(
            child: Center(
              child: CircularProgressIndicator(
                  color: AppDesign.emerald, strokeWidth: 2),
            ),
          )
        else if (tasks.todayTasks.isEmpty)
          SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppDesign.emerald.withOpacity(0.1),
                    ),
                    child: const Icon(Icons.check_circle_outline_rounded,
                        color: AppDesign.emerald, size: 48),
                  ),
                  const SizedBox(height: 16),
                  Text(s.noTasksToday,
                      style: body(15, color: AppDesign.textSecondary)),
                ],
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                ..._categoryOrder
                    .where((c) => byCategory.containsKey(c))
                    .map((c) => CategorySection(
                          category: c,
                          tasks: byCategory[c]!,
                          completedIds: Set<String>.from(
                            tasks.todayTasks
                                .where((tt) => tasks.isCompleted(tt.id))
                                .map((tt) => tt.id),
                          ),
                          locale: locale,
                          onToggle: (id) => tasks.toggleCompletion(id),
                        )),
              ]),
            ),
          ),
      ],
    );
  }
}
