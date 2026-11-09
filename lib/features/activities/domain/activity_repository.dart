
import 'package:kanban/features/activities/domain/activity.dart';

abstract interface class ActivityRepository {
  Future<List<Activity>> fetchCurrentProject();
}
