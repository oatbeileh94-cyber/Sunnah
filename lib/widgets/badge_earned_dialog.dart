import 'package:flutter/material.dart';
import '../models/badge_model.dart';
import '../theme/app_theme.dart';

class BadgeEarnedDialog extends StatefulWidget {
  final BadgeDefinition badge;
  final String locale;

  const BadgeEarnedDialog({
    super.key,
    required this.badge,
    required this.locale,
  });

  static Future<void> show(
      BuildContext context, BadgeDefinition badge, String locale) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.7),
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (_, __, ___) =>
          BadgeEarnedDialog(badge: badge, locale: locale),
      transitionBuilder: (_, anim, __, child) => ScaleTransition(
        scale: CurvedAnimation(parent: anim, curve: Curves.elasticOut),
        child: FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  State<BadgeEarnedDialog> createState() => _BadgeEarnedDialogState();
}

class _BadgeEarnedDialogState extends State<BadgeEarnedDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAr = widget.locale == 'ar';

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F1A2E), Color(0xFF141E30)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                  color: AppDesign.gold.withOpacity(0.35), width: 1.5),
              boxShadow: [
                BoxShadow(
                    color: AppDesign.gold.withOpacity(0.2),
                    blurRadius: 40,
                    spreadRadius: 5),
                BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 30,
                    offset: const Offset(0, 10)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Confetti label
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppDesign.emerald.withOpacity(0.15),
                        AppDesign.gold.withOpacity(0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: AppDesign.emerald.withOpacity(0.3)),
                  ),
                  child: Text(
                    isAr ? '🎉 شارة جديدة!' : '🎉 Badge Unlocked!',
                    style: body(13,
                        color: AppDesign.emeraldLight,
                        weight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 24),
                // Pulsing badge icon
                AnimatedBuilder(
                  animation: _pulse,
                  builder: (_, child) => Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2A1800), Color(0xFF3D2500)],
                      ),
                      border: Border.all(
                        color: AppDesign.gold.withOpacity(
                            0.3 + 0.3 * _pulse.value),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppDesign.gold.withOpacity(
                              0.2 + 0.2 * _pulse.value),
                          blurRadius: 20 + 20 * _pulse.value,
                          spreadRadius: 2 + 4 * _pulse.value,
                        ),
                      ],
                    ),
                    child: Center(
                      child:
                          Text(widget.badge.emoji, style: const TextStyle(fontSize: 50)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  widget.badge.title(widget.locale),
                  style:
                      headline(22, weight: FontWeight.w900, color: AppDesign.goldLight),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  widget.badge.description(widget.locale),
                  style: body(14, color: AppDesign.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: GradientButton(
                    colors: const [AppDesign.goldLight, AppDesign.gold],
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      isAr ? 'رائع! 🌟' : 'Awesome! 🌟',
                      style: headline(16, weight: FontWeight.w800, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
