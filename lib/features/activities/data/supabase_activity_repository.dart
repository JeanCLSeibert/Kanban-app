import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/activity.dart';
import '../domain/activity_repository.dart';
import 'activity_json.dart';

class SupabaseActivityRepository implements ActivityRepository {
  SupabaseActivityRepository(
    this._client, {
    this.requestTimeout = const Duration(seconds: 8),
    this.retryCount = 1,
  });

  final SupabaseClient _client;

  /// Quanto cada tentativa pode esperar.
  final Duration requestTimeout;

  /// Novas tentativas automáticas em falhas de rede, timeout ou servidor.
  final int retryCount;

  static const String _activitiesColumns =
      'id,name,status,planned_hours,spent_hours';

  @override
  Future<List<Activity>> fetchCurrentProject() {
    return _guard('carregar as atividades', () async {
      final rows = await _client
          .from('activities')
          .select(_activitiesColumns)
          .order('name', ascending: true)
          .retry(
            count: retryCount,
            requestTimeout: requestTimeout,
          );

      return [
        for (final row in rows)
          activityFromJson(row),
      ];
    });
  }

  /// Toda falha vira a exceção de domínio.
  Future<T> _guard<T>(String action, Future<T> Function() run) async {
    try {
      return await run();
    } catch (error, stackTrace) {
      debugPrint('Não foi possível $action: $error');
      Error.throwWithStackTrace(
        ActivityRepositoryException(
          'Não foi possível $action.',
          cause: error,
        ),
        stackTrace,
      );
    }
  }
}
