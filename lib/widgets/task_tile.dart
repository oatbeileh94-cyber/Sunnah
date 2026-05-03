import 'package:flutter/material.dart';
import '../models/sunnah_task.dart';
import '../theme/app_theme.dart';

class TaskTile extends StatelessWidget {
  final SunnahTask task;
  final bool isCompleted;
  final String locale;
  final VoidCallback onTap;

  const TaskTile({
    super.key,
    required this.task,
    required this.isCompleted,
    required this.locale,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isAr = locale == 'ar';
    final catColors = AppDesign.categoryColors(task.category);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          gradient: isCompleted
              ? LinearGradient(
                  colors: [
                    catColors[0].withOpacity(0.15),
                    catColors[1].withOpacity(0.08),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                )
              : LinearGradient(
                  colors: [AppDesign.card, AppDesign.surface],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCompleted
                ? catColors[0].withOpacity(0.4)
                : AppDesign.cardBorder,
            width: 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Row(
            children: [
              // Left accent bar (category color)
              AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                width: isAr ? 0 : 4,
                height: 68,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: catColors,
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              // Right accent bar for Arabic (RTL)
              if (isAr)
                const SizedBox(width: 14)
              else
                const SizedBox(width: 14),
              // Checkbox
              GestureDetector(
                onTap: onTap,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: isCompleted
                        ? LinearGradient(colors: catColors)
                        : null,
                    color:
                        isCompleted ? null : Colors.transparent,
                    border: isCompleted
                        ? null
                        : Border.all(
                            color: AppDesign.textMuted, width: 1.5),
                    boxShadow: isCompleted
                        ? AppDesign.glowShadow(catColors[0],
                            intensity: 0.4)
                        : null,
                  ),
                  child: isCompleted
                      ? const Icon(Icons.check_rounded,
                          color: Colors.white, size: 16)
                      : null,
                ),
              ),
              const SizedBox(width: 14),
              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: isAr
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAr ? task.titleAr : task.titleEn,
                      style: arabic(
                        isAr ? 15 : 14,
                        weight: FontWeight.w600,
                        color: isCompleted
                            ? catColors[0]
                            : AppDesign.textPrimary,
                      ).copyWith(
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        decorationColor:
                            catColors[0].withOpacity(0.5),
                        decorationThickness: 1.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isAr ? task.titleEn : task.titleAr,
                      style: body(11,
                          color: isCompleted
                              ? catColors[0].withOpacity(0.6)
                              : AppDesign.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              // Right accent bar for Arabic
              if (isAr)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  width: 4,
                  height: 68,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: catColors,
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
