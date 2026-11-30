import '../domain/backlog_item.dart';
import '../domain/backlog_item_status.dart';
import '../domain/backlog_repository.dart';
import '../domain/new_backlog_item.dart';

class FakeBacklogRepository implements BacklogRepository {
  FakeBacklogRepository({
    this.delay = const Duration(milliseconds: 800),
    List<BacklogItem> initialItems = const [],
  }) : _items = List.of(initialItems);

  final Duration delay;
  final List<BacklogItem> _items;
  int _nextId = 1;

  @override
  Future<List<BacklogItem>> fetchItems() async {
    await Future<void>.delayed(delay);
    final items = List<BacklogItem>.of(_items)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  @override
  Future<BacklogItem> insert(NewBacklogItem item) async {
    await Future<void>.delayed(delay);

    final createdItem = BacklogItem(
      id: 'fake-${_nextId++}',
      description: item.description,
      priority: item.priority,
      status: BacklogItemStatus.backlog,
      createdAt: DateTime.now().toUtc(),
    );
    _items.add(createdItem);
    return createdItem;
  }

  Future<void> remove(String id) async {
    final initialLength = _items.length;
    _items.removeWhere((item) => item.id == id);
    if (_items.length == initialLength) {
      throw const BacklogRepositoryException('Item do backlog não encontrado.');
    }
  }
}
