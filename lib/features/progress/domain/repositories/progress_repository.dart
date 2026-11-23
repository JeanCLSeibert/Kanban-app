import 'package:kanban/features/activities/domain/activity.dart';

abstract interface class ProgressRepository {
  Future<List<Activity>> loadAll();

  Future<bool> isInProgress(String activityId);

  Future<void> add(Activity activity, {DateTime? savedAt});

  Future<void> remove(String activityId);
}
