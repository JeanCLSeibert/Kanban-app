import 'package:kanban/features/activities/domain/activity_status.dart';

class Activity {
  const Activity({
    required this.id,
    required this.name,
    required this.status,
    required this.plannedHours,
    required this.spentHours,
  });

  final String id;
  final String name;
  final ActivityStatus status;
  final double plannedHours;
  final double spentHours;
}
