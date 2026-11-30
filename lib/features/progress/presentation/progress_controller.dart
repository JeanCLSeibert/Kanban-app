import 'package:flutter/foundation.dart';
import 'package:kanban/features/activities/domain/activity.dart';
import 'package:kanban/features/progress/domain/activity_execution.dart';
import 'package:kanban/features/progress/domain/repositories/progress_repository.dart';

class ProgressController extends ChangeNotifier {
  ProgressController(this._repository);

  final ProgressRepository _repository;

  List<Activity> _inProgress = const [];
  Set<String> _inProgressIds = const {};
  final Set<String> _busyIds = {};
  final Map<String, double> _spentHoursOverrides = {};
  final Map<String, ActivityExecution> _activeExecutions = {};

  List<Activity> get inProgress => _inProgress;

  bool isInProgress(String activityId) => _inProgressIds.contains(activityId);

  bool isBusy(String activityId) => _busyIds.contains(activityId);

  ActivityExecution? activeExecutionFor(String activityId) =>
      _activeExecutions[activityId];

  double spentHoursFor(Activity activity) =>
      _spentHoursOverrides[activity.activtyId] ?? activity.spentHours;

  Future<List<ActivityExecution>> fetchExecutions(String activityId) =>
      _repository.fetchExecutions(activityId);

  Future<bool> forward(Activity activity, {DateTime? finishedAt}) async {
    final activityId = activity.activtyId;
    if (isBusy(activityId)) {
      return isInProgress(activityId);
    }

    _busyIds.add(activityId);
    notifyListeners();
    try {
      if (isInProgress(activityId)) {
        final execution = await _repository.finish(
          activityId,
          finishedAt: finishedAt,
        );
        final updatedSpentHours =
            spentHoursFor(activity) +
            execution.duration.inMicroseconds / Duration.microsecondsPerHour;
        _spentHoursOverrides[activityId] = updatedSpentHours;
        _inProgress = List.unmodifiable(
          _inProgress.where((item) => item.activtyId != activityId),
        );
        _inProgressIds = {..._inProgressIds}..remove(activityId);
        _activeExecutions.remove(activityId);
        return false;
      }

      final execution = await _repository.start(activity);
      _inProgress = List.unmodifiable([
        activity,
        ..._inProgress.where((item) => item.activtyId != activityId),
      ]);
      _inProgressIds = {..._inProgressIds, activityId};
      _activeExecutions[activityId] = execution;
      return true;
    } finally {
      _busyIds.remove(activityId);
      notifyListeners();
    }
  }

  Future<void> load() async {
    try {
      final loaded = await _repository.loadActiveExecutions();
      _inProgress = List.unmodifiable(
        loaded.map((active) => active.activity),
      );
      _inProgressIds = {
        for (final active in loaded) active.activity.activtyId,
      };
      _activeExecutions
        ..clear()
        ..addEntries(
          loaded.map(
            (active) => MapEntry(
              active.activity.activtyId,
              active.execution,
            ),
          ),
        );
    } on Object catch (error) {
      debugPrint('Não foi possível carregar o progresso: $error');
    }
    notifyListeners();
  }
}
