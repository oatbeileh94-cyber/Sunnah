import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tasks_provider.dart';
import '../../providers/locale_provider.dart';
import '../../constants/app_strings.dart';
import '../../constants/predefined_tasks.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../auth/login_screen.dart';
import '../tasks/add_task_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>().locale;
    final s = t(locale);
    final auth = context.watch<AuthProvider>();
    final tasks = context.watch<TasksProvider>();
    final isAr = locale == 'ar';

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
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    child: Column(
                      crossAxisAlignment: isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Text(s.settings, style: headline(26, weight: FontWeight.w800)),
                        const SizedBox(height: 16),
                        // Profile card
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: cardDecoration(
                            gradient: [AppDesign.emerald.withOpacity(0.1), AppDesign.card],
                            borderColor: AppDesign.emerald.withOpacity(0.2),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    colors: [AppDesign.emeraldLight, Color(0xFF0D9488)],
                                  ),
                                  boxShadow: AppDesign.glowShadow(AppDesign.emerald, intensity: 0.3),
                                ),
                                child: Center(
                                  child: Text(
                                    (auth.user?.displayName ?? 'U')[0].toUpperCase(),
                                    style: headline(22, weight: FontWeight.w900, color: Colors.white),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                  children: [
                                    Text(auth.user?.displayName ?? '',
                                        style: headline(16, weight: FontWeight.w700)),
                                    const SizedBox(height: 2),
                                    Text(auth.user?.email ?? '',
                                        style: body(12, color: AppDesign.textMuted)),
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

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
              sliver: SliverList(
                delegate: SliverChildListDelegate([

                  // Appearance
                  _SectionLabel(isAr ? 'المظهر' : 'Appearance'),
                  _SettingsCard(children: [
                    _SettingsTile(
                      icon: Icons.language_rounded,
                      iconColor: AppDesign.blue,
                      title: s.language,
                      subtitle: isAr ? s.arabic : s.english,
                      trailing: _Toggle(
                        value: isAr,
                        activeColor: AppDesign.emerald,
                        onChanged: (v) {
                          context.read<LocaleProvider>().setLocale(v ? 'ar' : 'en');
                          final uid = auth.user?.uid;
                          if (uid != null) FirestoreService().updateLanguage(uid, v ? 'ar' : 'en');
                        },
                        label: isAr ? 'ع' : 'EN',
                      ),
                    ),
                  ]),
                  const SizedBox(height: 16),

                  // Sunnah Tasks
                  _SectionLabel(isAr ? 'السنن النبوية' : 'Sunnah Tasks'),
                  _SettingsCard(
                    children: predefinedTasks.map((task) {
                      final enabled = tasks.allTasks
                          .firstWhere((tt) => tt.id == task.id, orElse: () => task)
                          .isEnabled;
                      final notifTime = tasks.getNotificationTime(task.id);
                      return _TaskToggleTile(
                        task: task,
                        isEnabled: enabled,
                        notifTime: notifTime,
                        locale: locale,
                        onToggle: () => tasks.toggleTaskEnabled(task.id),
                        onAlarm: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.now(),
                            builder: (ctx, child) => Theme(
                              data: ThemeData.dark().copyWith(
                                colorScheme: const ColorScheme.dark(
                                  primary: AppDesign.emerald,
                                  surface: AppDesign.surface,
                                ),
                              ),
                              child: child!,
                            ),
                          );
                          if (picked != null && context.mounted) {
                            final ts = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                            await tasks.setNotificationTime(task.id, locale, ts);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Custom Tasks
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _SectionLabel(isAr ? 'مهام مخصصة' : 'Custom Tasks'),
                      GestureDetector(
                        onTap: () async {
                          final added = await Navigator.push<bool>(context,
                              MaterialPageRoute(builder: (_) => const AddTaskScreen()));
                          if (added == true && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(t(locale).taskAddedSuccess)));
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                                colors: [AppDesign.emeraldLight, Color(0xFF0D9488)]),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: AppDesign.glowShadow(AppDesign.emerald, intensity: 0.2),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.add_rounded, color: Colors.white, size: 16),
                              const SizedBox(width: 4),
                              Text(isAr ? 'إضافة' : 'Add',
                                  style: body(12, color: Colors.white, weight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _SettingsCard(
                    children: tasks.allTasks.where((tt) => tt.isCustom).isEmpty
                        ? [
                            Padding(
                              padding: const EdgeInsets.all(20),
                              child: Center(
                                child: Text(
                                  isAr ? 'لا توجد مهام مخصصة بعد' : 'No custom tasks yet',
                                  style: body(13, color: AppDesign.textMuted),
                                ),
                              ),
                            )
                          ]
                        : tasks.allTasks.where((tt) => tt.isCustom).map((task) {
                            return _SettingsTile(
                              icon: Icons.auto_awesome_outlined,
                              iconColor: AppDesign.purple,
                              title: locale == 'ar' ? task.titleAr : task.titleEn,
                              trailing: GestureDetector(
                                onTap: () async {
                                  await tasks.deleteCustomTask(task.id);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(t(locale).taskDeletedSuccess)));
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: AppDesign.rose.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppDesign.rose.withOpacity(0.2)),
                                  ),
                                  child: const Icon(Icons.delete_outline_rounded,
                                      color: AppDesign.roseLight, size: 18),
                                ),
                              ),
                            );
                          }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Logout
                  GestureDetector(
                    onTap: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => Directionality(
                          textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
                          child: AlertDialog(
                            backgroundColor: AppDesign.surface,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20)),
                            title: Text(s.logout, style: headline(18)),
                            content: Text(s.logoutConfirm,
                                style: body(14, color: AppDesign.textSecondary)),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: Text(s.cancel,
                                    style: body(14, color: AppDesign.textSecondary)),
                              ),
                              GestureDetector(
                                onTap: () => Navigator.pop(ctx, true),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: AppDesign.rose.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                        color: AppDesign.rose.withOpacity(0.3)),
                                  ),
                                  child: Text(s.confirm,
                                      style: body(14,
                                          color: AppDesign.roseLight,
                                          weight: FontWeight.w700)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                      if (confirmed == true && context.mounted) {
                        await context.read<AuthProvider>().signOut();
                        if (context.mounted) {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(builder: (_) => const LoginScreen()),
                            (_) => false,
                          );
                        }
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppDesign.rose.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppDesign.rose.withOpacity(0.2)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.logout_rounded,
                              color: AppDesign.roseLight, size: 20),
                          const SizedBox(width: 10),
                          Text(s.logout,
                              style: body(15,
                                  color: AppDesign.roseLight,
                                  weight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4, right: 4),
      child: Text(text,
          style: body(12,
              color: AppDesign.textMuted,
              weight: FontWeight.w700)),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: cardDecoration(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: List.generate(children.length * 2 - 1, (i) {
            if (i.isOdd) {
              return const Divider(height: 1, color: AppDesign.cardBorder);
            }
            return children[i ~/ 2];
          }),
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: body(14, color: AppDesign.textPrimary, weight: FontWeight.w600)),
                if (subtitle != null)
                  Text(subtitle!, style: body(12, color: AppDesign.textMuted)),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  final bool value;
  final Color activeColor;
  final ValueChanged<bool> onChanged;
  final String label;

  const _Toggle({
    required this.value,
    required this.activeColor,
    required this.onChanged,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 52,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: value
              ? LinearGradient(
                  colors: [activeColor, activeColor.withOpacity(0.7)])
              : null,
          color: value ? null : AppDesign.surface,
          border: Border.all(
              color: value ? activeColor.withOpacity(0.4) : AppDesign.cardBorder),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 22,
            height: 22,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value ? Colors.white : AppDesign.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _TaskToggleTile extends StatelessWidget {
  final dynamic task;
  final bool isEnabled;
  final String? notifTime;
  final String locale;
  final VoidCallback onToggle;
  final VoidCallback onAlarm;

  const _TaskToggleTile({
    required this.task,
    required this.isEnabled,
    required this.notifTime,
    required this.locale,
    required this.onToggle,
    required this.onAlarm,
  });

  @override
  Widget build(BuildContext context) {
    final isAr = locale == 'ar';
    final catColors = AppDesign.categoryColors(task.category);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 36,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  colors: catColors,
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Text(
                  isAr ? task.titleAr : task.titleEn,
                  style: body(13,
                      color: isEnabled ? AppDesign.textPrimary : AppDesign.textMuted,
                      weight: FontWeight.w600),
                ),
                if (notifTime != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.alarm_rounded,
                          size: 11, color: AppDesign.emerald),
                      const SizedBox(width: 3),
                      Text(notifTime!,
                          style: body(10, color: AppDesign.emerald)),
                    ],
                  ),
              ],
            ),
          ),
          if (isEnabled)
            GestureDetector(
              onTap: onAlarm,
              child: Container(
                padding: const EdgeInsets.all(6),
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: AppDesign.emerald.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.alarm_add_outlined,
                    color: AppDesign.emerald, size: 16),
              ),
            ),
          _Toggle(
            value: isEnabled,
            activeColor: catColors[0],
            onChanged: (_) => onToggle(),
            label: '',
          ),
        ],
      ),
    );
  }
}
