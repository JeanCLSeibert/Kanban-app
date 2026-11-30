import 'package:kanban/features/activities/domain/activity.dart';
import 'package:kanban/features/progress/domain/activity_execution.dart';
import 'package:kanban/features/progress/domain/repositories/progress_repository.dart';

class FakeProgressRepository implements ProgressRepository {
  FakeProgressRepository({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final List<ActivityExecution> _executions = [];
  final Map<String, Activity> _activities = {};
  int _nextId = 1;

  @override
  Future<List<ActiveActivityExecution>> loadActiveExecutions() async {
    return [
      for (final execution in _executions)
        if (execution.isRunning)
          ActiveActivityExecution(
            activity: _activities[execution.activityId]!,
            execution: execution,
          ),
    ];
  }

  @override
  Future<List<ActivityExecution>> fetchExecutions(String activityId) async {
    final executions =
        _executions
            .where((execution) => execution.activityId == activityId)
            .toList()
          ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return List.unmodifiable(executions);
  }

  @override
  Future<ActivityExecution> start(Activity activity) async {
    if (_executions.any(
      (execution) =>
          execution.activityId == activity.activtyId && execution.isRunning,
    )) {
      throw const ProgressRepositoryException(
        'Esta atividade já possui uma execução em andamento.',
      );
    }

    _activities[activity.activtyId] = activity;
    final execution = ActivityExecution(
      id: 'fake-execution-${_nextId++}',
      activityId: activity.activtyId,
      startedAt: _clock().toUtc(),
    );
    _executions.add(execution);
    return execution;
  }

  @override
  Future<ActivityExecution> finish(
    String activityId, {
    DateTime? finishedAt,
  }) async {
    final index = _executions.lastIndexWhere(
      (execution) => execution.activityId == activityId && execution.isRunning,
    );
    if (index == -1) {
      throw const ProgressRepositoryException(
        'Não há execução em andamento para esta atividade.',
      );
    }

    final current = _executions[index];
    final now = _clock().toUtc();
    final end = finishedAt?.toUtc() ?? now;
    if (end.isBefore(current.startedAt)) {
      throw const ProgressRepositoryException(
        'O horário de término não pode ser anterior ao início.',
      );
    }
    if (end.isAfter(now)) {
      throw const ProgressRepositoryException(
        'O horário de término não pode estar no futuro.',
      );
    }
    final finished = ActivityExecution(
      id: current.id,
      activityId: current.activityId,
      startedAt: current.startedAt,
      finishedAt: end,
    );
    _executions[index] = finished;
    return finished;
  }
}
