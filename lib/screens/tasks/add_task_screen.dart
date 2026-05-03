import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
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
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(s.addCustomTask, style: GoogleFonts.cairo()),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                controller: _nameEnCtrl,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(labelText: s.taskNameEn),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? s.errorName : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameArCtrl,
                textDirection: TextDirection.rtl,
                decoration: InputDecoration(labelText: s.taskNameAr),
              ),
              const SizedBox(height: 20),
              Text(s.category,
                  style: GoogleFonts.cairo(
                      fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _categories.map((cat) {
                  final selected = _category == cat;
                  return ChoiceChip(
                    label: Text(catLabel(cat),
                        style: GoogleFonts.cairo(
                            color: selected
                                ? Colors.white
                                : AppColors.textDark)),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    onSelected: (_) => setState(() => _category = cat),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Text(s.frequency,
                  style: GoogleFonts.cairo(
                      fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _frequencies.map((freq) {
                  final selected = _frequency == freq;
                  return ChoiceChip(
                    label: Text(freqLabel(freq),
                        style: GoogleFonts.cairo(
                            color: selected
                                ? Colors.white
                                : AppColors.textDark)),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    onSelected: (_) => setState(() => _frequency = freq),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : Text(s.save,
                          style: GoogleFonts.cairo(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
