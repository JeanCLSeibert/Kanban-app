import '../domain/activity.dart';
import '../domain/activity_status.dart';
import '../domain/new_activity.dart';

/// Uma linha de activities, como a API REST devolve.
Activity activityFromJson(Map<String, dynamic> json) {
  return Activity(
    activtyId: json['id'] as String,
    name: json['name'] as String,
    status: _activityStatusFromJson(json['status'] as String),
    plannedHours: (json['planned_hours'] as num).toDouble(),
    spentHours: (json['spent_hours'] as num).toDouble(),
    priority: (json['priority'] as num).toInt(),
    observation: json['observation'] as String?,
    dueDate: switch (json['due_date']) {
      final String value => DateTime.parse(value),
      _ => null,
    },
  );
}

Map<String, Object?> newActivityToJson(NewActivity activity) => {
  'name': activity.name,
  'status': 'planned',
  'planned_hours': activity.plannedHours,
  'spent_hours': 0,
  'priority': activity.priority,
  'observation': activity.observation,
  'due_date': activity.dueDate == null ? null : _dateOnly(activity.dueDate!),
};

String _dateOnly(DateTime value) {
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '${value.year}-$month-$day';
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
