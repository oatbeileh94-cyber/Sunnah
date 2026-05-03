import 'package:cloud_firestore/cloud_firestore.dart';

class TaskCompletion {
  final String id;
  final String userId;
  final String taskId;
  final DateTime date;
  final DateTime completedAt;

  TaskCompletion({
    required this.id,
    required this.userId,
    required this.taskId,
    required this.date,
    required this.completedAt,
  });

  static String dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'taskId': taskId,
        'date': dateKey(date),
        'completedAt': Timestamp.fromDate(completedAt),
      };

  factory TaskCompletion.fromMap(String id, Map<String, dynamic> map) =>
      TaskCompletion(
        id: id,
        userId: map['userId'] ?? '',
        taskId: map['taskId'] ?? '',
        date: DateTime.parse(map['date'] ?? dateKey(DateTime.now())),
        completedAt: (map['completedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
}
