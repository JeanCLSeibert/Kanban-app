import 'backlog_item.dart';
import 'new_backlog_item.dart';

abstract interface class BacklogRepository {
  Future<List<BacklogItem>> fetchItems();

  Future<BacklogItem> insert(NewBacklogItem item);
}

class BacklogRepositoryException implements Exception {
  const BacklogRepositoryException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => 'BacklogRepositoryException: $message';
}
