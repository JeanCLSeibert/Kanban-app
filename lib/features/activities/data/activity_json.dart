import '../domain/activity.dart';
import '../domain/activity_status.dart';

/// Uma linha de activities, como a API REST devolve.
Activity activityFromJson(Map<String, dynamic> json) {
  return Activity(
    activtyId: json['id'] as String,
    name: json['name'] as String,
    status: _activityStatusFromJson(json['status'] as String),
    plannedHours: (json['planned_hours'] as num).toDouble(),
    spentHours: (json['spent_hours'] as num).toDouble(),
  );
}

ActivityStatus _activityStatusFromJson(String value) {
  switch (value) {
    case 'planned':
      return ActivityStatus.planned;
    case 'in_progress':
      return ActivityStatus.inProgress;
    case 'done':
      return ActivityStatus.done;
    default:
      throw FormatException('Status de Activity desconhecido', value);
  }
}
