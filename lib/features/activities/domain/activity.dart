import 'package:kanban/features/activities/domain/activity_status.dart';

class Activity {
  const Activity({
    required this.activtyId,
    required this.name,
    required this.status,
    required this.plannedHours,
    required this.spentHours,
    this.priority = 2,
    this.observation,
    this.dueDate,
  });

  final String activtyId;
  final String name;
  final ActivityStatus status;
  final double plannedHours;
  final double spentHours;
  final int priority;
  final String? observation;
  final DateTime? dueDate;
}
