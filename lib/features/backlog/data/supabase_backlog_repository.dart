import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/backlog_item.dart';
import '../domain/backlog_repository.dart';
import '../domain/new_backlog_item.dart';
import 'backlog_item_json.dart';

class SupabaseBacklogRepository implements BacklogRepository {
  SupabaseBacklogRepository(
    this._client, {
    this.requestTimeout = const Duration(seconds: 8),
    this.retryCount = 1,
  });

  final SupabaseClient _client;
  final Duration requestTimeout;
  final int retryCount;

  @override
  Future<List<BacklogItem>> fetchItems() {
    return _guard('carregar o backlog', () async {
      final rows = await _client
          .from('backlog_items')
          .select(backlogItemColumns)
          .order('created_at', ascending: false)
          .retry(count: retryCount, requestTimeout: requestTimeout);

      return [for (final row in rows) backlogItemFromJson(row)];
    });
  }

  @override
  Future<BacklogItem> insert(NewBacklogItem item) {
    return _guard('inserir o item no backlog', () async {
      final row = await _client
          .from('backlog_items')
          .insert(newBacklogItemToJson(item))
          .select(backlogItemColumns)
          .single()
          .retry(count: retryCount, requestTimeout: requestTimeout);

      return backlogItemFromJson(row);
    });
  }

  Future<T> _guard<T>(String action, Future<T> Function() run) async {
    try {
      return await run();
    } catch (error, stackTrace) {
      debugPrint('Não foi possível $action: $error');
      Error.throwWithStackTrace(
        BacklogRepositoryException('Não foi possível $action.', cause: error),
        stackTrace,
      );
    }
  }
}
