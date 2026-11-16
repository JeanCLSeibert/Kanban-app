import 'package:kanban/features/activities/domain/activity.dart';
import 'package:kanban/features/activities/domain/activity_repository.dart';
import 'package:kanban/features/activities/domain/activity_status.dart';


class FakeActivityRepository implements ActivityRepository {
  const FakeActivityRepository({
    this.delay = const Duration(milliseconds: 800),
  });

  final Duration delay;

  static const List<Activity> _activities = [
    Activity(
      activtyId: '1',
      name: 'Desenvolver Kanban',
      status: ActivityStatus.planned,
      plannedHours: 8.0,
      spentHours: 2.4,
    ),
  ];

  @override
  Future<List<Activity>> fetchCurrentProject() async {
    await Future<void>.delayed(delay);
    return _activities;
  }
}
