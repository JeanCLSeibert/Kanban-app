import '../domain/backlog_item.dart';
import '../domain/backlog_item_status.dart';
import '../domain/new_backlog_item.dart';

const backlogItemColumns = 'id,description,priority,status,created_at';

BacklogItem backlogItemFromJson(Map<String, dynamic> json) {
  return BacklogItem(
    id: json['id'] as String,
    description: json['description'] as String,
    priority: (json['priority'] as num).toInt(),
    status: _backlogItemStatusFromJson(json['status'] as String),
    createdAt: DateTime.parse(json['created_at'] as String).toUtc(),
  );
}

Map<String, Object?> newBacklogItemToJson(NewBacklogItem item) => {
  'description': item.description,
  'priority': item.priority,
};

BacklogItemStatus _backlogItemStatusFromJson(String value) {
  switch (value) {
    case 'backlog':
      return BacklogItemStatus.backlog;
    case 'in_progress':
      return BacklogItemStatus.inProgress;
    case 'done':
      return BacklogItemStatus.done;
    default:
      throw FormatException('Status de BacklogItem desconhecido', value);
  }
}
