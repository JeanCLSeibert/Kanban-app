import 'package:flutter/foundation.dart';
import 'package:kanban/features/activities/domain/activity.dart';
import 'package:kanban/features/progress/domain/repositories/progress_repository.dart';

class ProgressController extends ChangeNotifier {
  ProgressController(this._repository);

  final ProgressRepository _repository;

  List<Activity> _inProgress = const [];

  Set<String> _inProgressIds = const {};
  
  List<Activity> get inProgress => _inProgress;
  
  bool isInProgress(String activityId) =>
    _inProgressIds.contains(activityId);
  
  Future<bool> forward(Activity activity) async {
    if (isInProgress(activity.activtyId)) {
      await _repository.remove(activity.activtyId);
      _inProgress = List.unmodifiable(
        _inProgress.where((item) => item.activtyId != activity.activtyId),
      );
      _inProgressIds = {..._inProgressIds}..remove(activity.activtyId);
  
      notifyListeners();
      return false;
    }

    await _repository.add(activity);
    _inProgress = List.unmodifiable([
      activity,
      ..._inProgress.where((item) => item.activtyId != activity.activtyId),
    ]);

    _inProgressIds = {..._inProgressIds, activity.activtyId};
    notifyListeners();
    return true;
  }

  Future<void> load() async {
    try {
      final loaded = await _repository.loadAll();
      _inProgress = List.unmodifiable(loaded);
      _inProgressIds = {for (final item in loaded) item.activtyId};
    } on Object catch (error) {
      debugPrint('Não foi possível carregar o progresso: $error');
    }
    notifyListeners();
  }
}
