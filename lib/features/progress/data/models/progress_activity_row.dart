import 'package:kanban/features/activities/domain/activity.dart';
import 'package:kanban/features/activities/domain/activity_status.dart';


extension ProgressActivityRow on Activity {
  Map<String, Object?> toRow({required DateTime savedAt}) {
    return {
      'id': activtyId,
      'name': name,
      'status': status.name,
      'planned_hours': plannedHours,
      'spent_hours': spentHours,
      'saved_at': savedAt.millisecondsSinceEpoch,
    };
  }
}

Activity activityFromRow(Map<String, Object?> row) {
  final statusName = row['status'] as String?;
  final status = ActivityStatus.values
      .firstWhere((e) => e.name == statusName,
          orElse: () => ActivityStatus.planned);

  return Activity(
    activtyId: row['id']! as String,
    name: row['name']! as String,
    status: status,
    plannedHours: (row['planned_hours']! as num).toDouble(),
    spentHours: (row['spent_hours']! as num).toDouble(),
  );
}
