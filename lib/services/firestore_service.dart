import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/sunnah_task.dart';
import '../models/task_completion.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference _userDoc(String uid) => _db.collection('users').doc(uid);

  // ─── Settings ─────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>?> getUserSettings(String uid) async {
    final doc = await _userDoc(uid).get();
    return doc.data() as Map<String, dynamic>?;
  }

  Future<void> updateLanguage(String uid, String locale) =>
      _userDoc(uid).update({'language': locale});

  Future<void> updateEnabledTasks(String uid, List<String> taskIds) =>
      _userDoc(uid).update({'enabledTaskIds': taskIds});

  Future<void> updateNotificationTime(String uid, String taskId, String? time) =>
      _userDoc(uid).update({'notificationTimes.$taskId': time});

  // ─── Completions ──────────────────────────────────────────────────────────

  String _completionId(String taskId, DateTime date) =>
      '${taskId}_${TaskCompletion.dateKey(date)}';

  Future<void> addCompletion(String uid, String taskId, DateTime date) {
    final id = _completionId(taskId, date);
    return _userDoc(uid).collection('completions').doc(id).set({
      'taskId': taskId,
      'date': TaskCompletion.dateKey(date),
      'completedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeCompletion(String uid, String taskId, DateTime date) {
    final id = _completionId(taskId, date);
    return _userDoc(uid).collection('completions').doc(id).delete();
  }

  Future<Set<String>> getCompletedTaskIds(String uid, DateTime date) async {
    final dateStr = TaskCompletion.dateKey(date);
    final snap = await _userDoc(uid)
        .collection('completions')
        .where('date', isEqualTo: dateStr)
        .get();
    return snap.docs.map((d) => d.data()['taskId'] as String).toSet();
  }

  Future<Map<String, Set<String>>> getCompletionsForDateRange(
      String uid, DateTime from, DateTime to) async {
    final fromStr = TaskCompletion.dateKey(from);
    final toStr = TaskCompletion.dateKey(to);
    final snap = await _userDoc(uid)
        .collection('completions')
        .where('date', isGreaterThanOrEqualTo: fromStr)
        .where('date', isLessThanOrEqualTo: toStr)
        .get();
    final result = <String, Set<String>>{};
    for (final doc in snap.docs) {
      final data = doc.data();
      final date = data['date'] as String;
      final taskId = data['taskId'] as String;
      result.putIfAbsent(date, () => {}).add(taskId);
    }
    return result;
  }

  // ─── Points & Badges ──────────────────────────────────────────────────────

  Future<void> incrementPoints(String uid, int delta) =>
      _userDoc(uid).update({'totalPoints': FieldValue.increment(delta)});

  Future<void> awardBadge(String uid, String badgeId) =>
      _userDoc(uid).update({
        'earnedBadges.$badgeId': FieldValue.serverTimestamp(),
      });

  Future<void> incrementPerfectDays(String uid) =>
      _userDoc(uid).update({'perfectDaysCount': FieldValue.increment(1)});

  // ─── Custom Tasks ─────────────────────────────────────────────────────────

  Future<List<SunnahTask>> getCustomTasks(String uid) async {
    final snap = await _userDoc(uid).collection('customTasks').get();
    return snap.docs
        .map((d) => SunnahTask.fromMap({...d.data(), 'id': d.id}))
        .toList();
  }

  Future<void> addCustomTask(String uid, SunnahTask task) =>
      _userDoc(uid).collection('customTasks').doc(task.id).set(task.toMap());

  Future<void> deleteCustomTask(String uid, String taskId) =>
      _userDoc(uid).collection('customTasks').doc(taskId).delete();
}
