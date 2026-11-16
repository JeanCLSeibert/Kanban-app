import 'package:kanban/features/activities/domain/activity_status.dart';

class Activity {
  const Activity({
    required this.activtyId,
    required this.name,
    required this.status,
    required this.plannedHours,
    required this.spentHours,
  });

  final String activtyId;
  final String name;
  final ActivityStatus status;
  final double plannedHours;
  final double spentHours;
}
