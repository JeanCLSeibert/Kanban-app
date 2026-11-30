import 'package:kanban/features/activities/domain/activity.dart';

import '../activity_execution.dart';

abstract interface class ProgressRepository {
  Future<List<ActiveActivityExecution>> loadActiveExecutions();

  Future<List<ActivityExecution>> fetchExecutions(String activityId);

  Future<ActivityExecution> start(Activity activity);

  Future<ActivityExecution> finish(
    String activityId, {
    DateTime? finishedAt,
  });
}

class ProgressRepositoryException implements Exception {
  const ProgressRepositoryException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => 'ProgressRepositoryException: $message';
}
