import 'package:flutter/material.dart';
import '../models/sunnah_task.dart';
import '../theme/app_theme.dart';
import '../constants/app_strings.dart';
import 'task_tile.dart';

class CategorySection extends StatelessWidget {
  final String category;
  final List<SunnahTask> tasks;
  final Set<String> completedIds;
  final String locale;
  final Function(String) onToggle;

  const CategorySection({
    super.key,
    required this.category,
    required this.tasks,
    required this.completedIds,
    required this.locale,
    required this.onToggle,
  });

  static const _icons = {
    'prayers': Icons.mosque_outlined,
    'fasting': Icons.no_food_outlined,
    'dhikr': Icons.favorite_border_rounded,
    'quran': Icons.menu_book_outlined,
    'other': Icons.auto_awesome_outlined,
  };

  String _label(String locale) {
    final s = t(locale);
    switch (category) {
      case 'prayers': return s.categoryPrayers;
      case 'fasting': return s.categoryFasting;
      case 'dhikr': return s.categoryDhikr;
      case 'quran': return s.categoryQuran;
      default: return s.categoryOther;
    }
  }

  @override
  Widget build(BuildContext context) {
    final catColors = AppDesign.categoryColors(category);
    final icon = _icons[category] ?? Icons.star_outline;
    final label = _label(locale);
    final completed = tasks.where((t) => completedIds.contains(t.id)).length;
    final total = tasks.length;
    final progress = total == 0 ? 0.0 : completed / total;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  catColors[0].withOpacity(0.15),
                  catColors[1].withOpacity(0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: catColors[0].withOpacity(0.2), width: 1),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: catColors),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: AppDesign.glowShadow(catColors[0],
                        intensity: 0.3),
                  ),
                  child: Icon(icon, color: Colors.white, size: 14),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: arabic(13,
                        weight: FontWeight.w700, color: catColors[0]),
                  ),
                ),
                // Mini progress
                Row(
                  children: [
                    Text(
                      '$completed/$total',
                      style: body(11,
                          color: catColors[0].withOpacity(0.7),
                          weight: FontWeight.w600),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 40,
                      height: 4,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor:
                              catColors[0].withOpacity(0.15),
                          valueColor:
                              AlwaysStoppedAnimation<Color>(catColors[0]),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // Tasks
          ...tasks.map((task) => TaskTile(
                task: task,
                isCompleted: completedIds.contains(task.id),
                locale: locale,
                onTap: () => onToggle(task.id),
              )),
        ],
      ),
    );
  }
}
