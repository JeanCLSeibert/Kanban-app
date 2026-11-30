import 'package:kanban/features/activities/domain/activity.dart';

class ActivityExecution {
  const ActivityExecution({
    required this.id,
    required this.activityId,
    required this.startedAt,
    this.finishedAt,
  });

  final String id;
  final String activityId;
  final DateTime startedAt;
  final DateTime? finishedAt;

  bool get isRunning => finishedAt == null;

  Duration get duration => (finishedAt ?? DateTime.now()).difference(startedAt);

  factory ActivityExecution.fromJson(Map<String, dynamic> json) {
    return ActivityExecution(
      id: json['id'] as String,
      activityId: json['activity_id'] as String,
      startedAt: DateTime.parse(json['started_at'] as String).toLocal(),
      finishedAt: switch (json['finished_at']) {
        final String value => DateTime.parse(value).toLocal(),
        _ => null,
      },
    );
  }
}

class ActiveActivityExecution {
  const ActiveActivityExecution({
    required this.activity,
    required this.execution,
  });

  final Activity activity;
  final ActivityExecution execution;
}
