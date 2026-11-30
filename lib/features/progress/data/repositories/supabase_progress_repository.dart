import 'package:flutter/foundation.dart';
import 'package:kanban/features/activities/data/activity_json.dart';
import 'package:kanban/features/activities/domain/activity.dart';
import 'package:kanban/features/progress/domain/activity_execution.dart';
import 'package:kanban/features/progress/domain/repositories/progress_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseProgressRepository implements ProgressRepository {
  SupabaseProgressRepository(
    this._client, {
    this.requestTimeout = const Duration(seconds: 8),
    this.retryCount = 1,
  });

  final SupabaseClient _client;
  final Duration requestTimeout;
  final int retryCount;

  @override
  Future<List<ActiveActivityExecution>> loadActiveExecutions() {
    return _guard('carregar as execuções ativas', () async {
      final rows = await _client
          .from('activity_executions')
          .select(
            'id,activity_id,started_at,finished_at,'
            'activity:activities!inner('
            'id,name,status,planned_hours,spent_hours,priority,observation,due_date)',
          )
          .filter('finished_at', 'is', null)
          .retry(count: retryCount, requestTimeout: requestTimeout);

      return [
        for (final row in rows)
          ActiveActivityExecution(
            activity: activityFromJson(
              Map<String, dynamic>.from(row['activity'] as Map),
            ),
            execution: ActivityExecution.fromJson(
              Map<String, dynamic>.from(row),
            ),
          ),
      ];
    });
  }

  @override
  Future<List<ActivityExecution>> fetchExecutions(String activityId) {
    return _guard('carregar o histórico de execução', () async {
      final rows = await _client
          .from('activity_executions')
          .select('id,activity_id,started_at,finished_at')
          .eq('activity_id', activityId)
          .order('started_at', ascending: false)
          .retry(count: retryCount, requestTimeout: requestTimeout);

      return [
        for (final row in rows)
          ActivityExecution.fromJson(Map<String, dynamic>.from(row)),
      ];
    });
  }

  @override
  Future<ActivityExecution> start(Activity activity) {
    return _guard('iniciar a execução', () async {
      final response = await _client
          .rpc(
            'start_activity_execution',
            params: {'p_activity_id': activity.activtyId},
          )
          .timeout(requestTimeout);
      return ActivityExecution.fromJson(_asJsonMap(response));
    });
  }

  @override
  Future<ActivityExecution> finish(String activityId, {DateTime? finishedAt}) {
    return _guard('encerrar a execução', () async {
      final response = await _client
          .rpc(
            'finish_activity_execution',
            params: {
              'p_activity_id': activityId,
              'p_finished_at': finishedAt?.toUtc().toIso8601String(),
            },
          )
          .timeout(requestTimeout);
      return ActivityExecution.fromJson(_asJsonMap(response));
    });
  }

  Map<String, dynamic> _asJsonMap(Object? value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    throw const FormatException('Resposta de execução inválida.');
  }

  Future<T> _guard<T>(String action, Future<T> Function() run) async {
    try {
      return await run();
    } on Object catch (error, stackTrace) {
      debugPrint('Não foi possível $action: $error');
      Error.throwWithStackTrace(
        ProgressRepositoryException('Não foi possível $action.', cause: error),
        stackTrace,
      );
    }
  }
}
