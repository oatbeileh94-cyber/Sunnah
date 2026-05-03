import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../providers/tasks_provider.dart';
import '../../providers/locale_provider.dart';
import '../../constants/app_strings.dart';
import '../../models/sunnah_task.dart';
import '../../theme/app_theme.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameEnCtrl = TextEditingController();
  final _nameArCtrl = TextEditingController();
  String _category = 'other';
  String _frequency = 'daily';
  bool _saving = false;

  static const _categories = ['prayers', 'fasting', 'dhikr', 'quran', 'other'];
  static const _frequencies = [
    'daily', 'weekly_monday', 'weekly_thursday', 'weekly_friday', 'monthly_13'
  ];

  @override
  void dispose() {
    _nameEnCtrl.dispose();
    _nameArCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final tasks = context.read<TasksProvider>();
    final task = SunnahTask(
      id: const Uuid().v4(),
      titleEn: _nameEnCtrl.text.trim(),
      titleAr: _nameArCtrl.text.trim(),
      category: _category,
      frequency: _frequency,
      isCustom: true,
    );
    await tasks.addCustomTask(task);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>().locale;
    final s = t(locale);
    final isAr = locale == 'ar';

    String catLabel(String cat) {
      switch (cat) {
        case 'prayers': return s.categoryPrayers;
        case 'fasting': return s.categoryFasting;
        case 'dhikr': return s.categoryDhikr;
        case 'quran': return s.categoryQuran;
        default: return s.categoryOther;
      }
    }

    String freqLabel(String freq) {
      switch (freq) {
        case 'daily': return s.daily;
        case 'weekly_monday': return s.weeklyMonday;
        case 'weekly_thursday': return s.weeklyThursday;
        case 'weekly_friday': return s.weeklyFriday;
        default: return s.monthlyWhiteDays;
      }
    }

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppDesign.bg,
        appBar: AppBar(
          title: Text(s.addCustomTask, style: arabic(18)),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                controller: _nameEnCtrl,
                textDirection: TextDirection.ltr,
                style: body(14, color: AppDesign.textPrimary),
                decoration: InputDecoration(labelText: s.taskNameEn),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? s.errorName : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameArCtrl,
                textDirection: TextDirection.rtl,
                style: body(14, color: AppDesign.textPrimary),
                decoration: InputDecoration(labelText: s.taskNameAr),
              ),
              const SizedBox(height: 20),
              Text(s.category, style: arabic(14, weight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories.map((cat) {
                  final selected = _category == cat;
                  final catColors = AppDesign.categoryColors(cat);
                  return GestureDetector(
                    onTap: () => setState(() => _category = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: selected
                            ? LinearGradient(colors: catColors)
                            : null,
                        color: selected ? null : AppDesign.card,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected
                              ? catColors[0]
                              : AppDesign.cardBorder,
                        ),
                        boxShadow: selected
                            ? AppDesign.glowShadow(catColors[0],
                                intensity: 0.3)
                            : null,
                      ),
                      child: Text(
                        catLabel(cat),
                        style: arabic(13,
                            weight: FontWeight.w600,
                            color: selected
                                ? Colors.white
                                : AppDesign.textSecondary),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Text(s.frequency, style: arabic(14, weight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _frequencies.map((freq) {
                  final selected = _frequency == freq;
                  return GestureDetector(
                    onTap: () => setState(() => _frequency = freq),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: selected
                            ? const LinearGradient(colors: [
                                AppDesign.emeraldLight,
                                Color(0xFF0D9488)
                              ])
                            : null,
                        color: selected ? null : AppDesign.card,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected
                              ? AppDesign.emerald
                              : AppDesign.cardBorder,
                        ),
                        boxShadow: selected
                            ? AppDesign.glowShadow(AppDesign.emerald,
                                intensity: 0.3)
                            : null,
                      ),
                      child: Text(
                        freqLabel(freq),
                        style: arabic(13,
                            weight: FontWeight.w600,
                            color: selected
                                ? Colors.white
                                : AppDesign.textSecondary),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),
              GradientButton(
                onPressed: _saving ? null : _save,
                isLoading: _saving,
                child: Text(s.save,
                    style: headline(16,
                        weight: FontWeight.w700, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
