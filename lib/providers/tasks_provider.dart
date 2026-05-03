import 'package:flutter/material.dart';
import '../models/sunnah_task.dart';
import '../models/badge_model.dart';
import '../models/task_completion.dart';
import '../constants/predefined_tasks.dart';
import '../constants/badge_definitions.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';

class TasksProvider extends ChangeNotifier {
  final FirestoreService _db = FirestoreService();

  List<SunnahTask> _customTasks = [];
  Set<String> _enabledTaskIds = {};
  Set<String> _completedTodayIds = {};
  Map<String, String> _notificationTimes = {};

  // Points & Badges
  int _totalPoints = 0;
  Set<String> _earnedBadgeIds = {};
  Map<String, DateTime> _badgeEarnedAt = {};
  int _perfectDaysCount = 0;
  List<BadgeDefinition> _pendingBadges = [];

  bool _isLoading = false;
  String? _userId;

  bool get isLoading => _isLoading;
  int get totalPoints => _totalPoints;
  Set<String> get earnedBadgeIds => _earnedBadgeIds;
  List<BadgeDefinition> get pendingBadges => _pendingBadges;

  DateTime? getBadgeEarnedAt(String badgeId) => _badgeEarnedAt[badgeId];

  void clearPendingBadges() {
    _pendingBadges = [];
  }

  List<SunnahTask> get allTasks {
    final tasks = [...predefinedTasks, ..._customTasks];
    return tasks.map((t) {
      t.isEnabled = _enabledTaskIds.contains(t.id);
      return t;
    }).toList();
  }

  List<SunnahTask> get todayTasks {
    final now = DateTime.now();
    return allTasks
        .where((t) => t.isEnabled && t.isRelevantForDate(now))
        .toList();
  }

  Map<String, List<SunnahTask>> get todayTasksByCategory {
    final result = <String, List<SunnahTask>>{};
    for (final task in todayTasks) {
      result.putIfAbsent(task.category, () => []).add(task);
    }
    return result;
  }

  bool isCompleted(String taskId) => _completedTodayIds.contains(taskId);

  int get completedTodayCount => _completedTodayIds
      .where((id) => todayTasks.any((t) => t.id == id))
      .length;

  int get totalTodayCount => todayTasks.length;

  double get todayProgress =>
      totalTodayCount == 0 ? 0 : completedTodayCount / totalTodayCount;

  Future<void> loadForUser(String userId) async {
    if (_userId == userId && !_isLoading) return;
    _userId = userId;
    _isLoading = true;
    notifyListeners();

    try {
      final settings = await _db.getUserSettings(userId);
      if (settings != null) {
        _enabledTaskIds =
            List<String>.from(settings['enabledTaskIds'] ?? []).toSet();
        final times = Map<String, dynamic>.from(
            settings['notificationTimes'] ?? {});
        _notificationTimes =
            times.map((k, v) => MapEntry(k, v.toString()));
        _totalPoints = (settings['totalPoints'] ?? 0) as int;
        _perfectDaysCount = (settings['perfectDaysCount'] ?? 0) as int;
        final badges =
            Map<String, dynamic>.from(settings['earnedBadges'] ?? {});
        _earnedBadgeIds = badges.keys.toSet();
        _badgeEarnedAt = badges.map((k, v) {
          final ts = v;
          if (ts == null) return MapEntry(k, DateTime.now());
          try {
            return MapEntry(k, (ts as dynamic).toDate() as DateTime);
          } catch (_) {
            return MapEntry(k, DateTime.now());
          }
        });
      }
      _customTasks = await _db.getCustomTasks(userId);
      _completedTodayIds =
          await _db.getCompletedTaskIds(userId, DateTime.now());
    } catch (_) {}

    _isLoading = false;
    notifyListeners();
  }

  Future<void> toggleCompletion(String taskId) async {
    if (_userId == null) return;
    final wasCompleted = _completedTodayIds.contains(taskId);
    if (wasCompleted) {
      _completedTodayIds.remove(taskId);
      _totalPoints = (_totalPoints - 1).clamp(0, 999999);
      await _db.removeCompletion(_userId!, taskId, DateTime.now());
      await _db.incrementPoints(_userId!, -1);
    } else {
      _completedTodayIds.add(taskId);
      _totalPoints++;
      await _db.addCompletion(_userId!, taskId, DateTime.now());
      await _db.incrementPoints(_userId!, 1);
    }
    notifyListeners();
    await _checkAndAwardBadges();
  }

  Future<void> _checkAndAwardBadges() async {
    if (_userId == null) return;
    final newBadges = <BadgeDefinition>[];

    for (final badge in allBadges) {
      if (_earnedBadgeIds.contains(badge.id)) continue;

      bool earned = false;
      switch (badge.type) {
        case BadgeType.points:
          earned = _totalPoints >= badge.requirement;
          break;
        case BadgeType.streak:
          final streak = await _calculateCurrentStreak();
          earned = streak >= badge.requirement;
          break;
        case BadgeType.perfectDay:
          earned = completedTodayCount == totalTodayCount &&
              totalTodayCount > 0;
          break;
        case BadgeType.perfectDayCount:
          // Count perfect days from history
          final isPerfectToday = completedTodayCount == totalTodayCount &&
              totalTodayCount > 0;
          final count = _perfectDaysCount + (isPerfectToday ? 1 : 0);
          earned = count >= badge.requirement;
          break;
      }

      if (earned) {
        newBadges.add(badge);
        _earnedBadgeIds.add(badge.id);
        _badgeEarnedAt[badge.id] = DateTime.now();
        await _db.awardBadge(_userId!, badge.id);
      }
    }

    // Track perfect day count
    final isPerfectDay =
        completedTodayCount == totalTodayCount && totalTodayCount > 0;
    final todayKey = TaskCompletion.dateKey(DateTime.now());
    if (isPerfectDay && !_countedPerfectDays.contains(todayKey)) {
      _countedPerfectDays.add(todayKey);
      _perfectDaysCount++;
      await _db.incrementPerfectDays(_userId!);
    }

    if (newBadges.isNotEmpty) {
      _pendingBadges = newBadges;
      notifyListeners();
    }
  }

  final Set<String> _countedPerfectDays = {};

  Future<int> _calculateCurrentStreak() async {
    if (_userId == null) return 0;
    int streak = 0;
    var date = DateTime.now();
    for (int i = 0; i < 31; i++) {
      final ids = await _db.getCompletedTaskIds(_userId!, date);
      if (ids.isEmpty) break;
      streak++;
      date = date.subtract(const Duration(days: 1));
    }
    return streak;
  }

  Future<void> toggleTaskEnabled(String taskId) async {
    if (_userId == null) return;
    if (_enabledTaskIds.contains(taskId)) {
      _enabledTaskIds.remove(taskId);
    } else {
      _enabledTaskIds.add(taskId);
    }
    await _db.updateEnabledTasks(_userId!, _enabledTaskIds.toList());
    notifyListeners();
  }

  Future<void> addCustomTask(SunnahTask task) async {
    if (_userId == null) return;
    _customTasks.add(task);
    _enabledTaskIds.add(task.id);
    await _db.addCustomTask(_userId!, task);
    await _db.updateEnabledTasks(_userId!, _enabledTaskIds.toList());
    notifyListeners();
  }

  Future<void> deleteCustomTask(String taskId) async {
    if (_userId == null) return;
    _customTasks.removeWhere((t) => t.id == taskId);
    _enabledTaskIds.remove(taskId);
    await _db.deleteCustomTask(_userId!, taskId);
    await _db.updateEnabledTasks(_userId!, _enabledTaskIds.toList());
    notifyListeners();
  }

  Future<void> setNotificationTime(
      String taskId, String locale, String? timeStr) async {
    if (_userId == null) return;
    if (timeStr == null) {
      _notificationTimes.remove(taskId);
      await NotificationService.cancel(taskId);
    } else {
      _notificationTimes[taskId] = timeStr;
      final parts = timeStr.split(':');
      final task = allTasks.firstWhere((t) => t.id == taskId,
          orElse: () => predefinedTasks.first);
      await NotificationService.scheduleDaily(
        taskId,
        task.title(locale),
        '',
        int.parse(parts[0]),
        int.parse(parts[1]),
      );
    }
    await _db.updateNotificationTime(_userId!, taskId, timeStr);
    notifyListeners();
  }

  String? getNotificationTime(String taskId) => _notificationTimes[taskId];

  Future<Map<String, Set<String>>> getWeeklyCompletions() async {
    if (_userId == null) return {};
    final now = DateTime.now();
    final from = now.subtract(Duration(days: now.weekday - 1));
    return _db.getCompletionsForDateRange(_userId!, from, now);
  }

  Future<Map<String, Set<String>>> getMonthlyCompletions() async {
    if (_userId == null) return {};
    final now = DateTime.now();
    final from = DateTime(now.year, now.month, 1);
    return _db.getCompletionsForDateRange(_userId!, from, now);
  }
}
