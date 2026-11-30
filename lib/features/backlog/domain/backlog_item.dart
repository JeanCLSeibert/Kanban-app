import 'backlog_item_status.dart';

class BacklogItem {
  const BacklogItem({
    required this.id,
    required this.description,
    required this.priority,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String description;
  final int priority;
  final BacklogItemStatus status;
  final DateTime createdAt;
}
