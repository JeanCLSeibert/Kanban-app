import 'package:flutter/foundation.dart';
import 'package:kanban/features/activities/domain/activity.dart';

class ProgressController extends ChangeNotifier {
  List<Activity> _inProgress = const [];

  Set<String> _inProgressIds = const {};
  
  List<Activity> get inProgress => _inProgress;
  
  bool isInProgress(String activityId) =>
    _inProgressIds.contains(activityId);
  
  bool forward(Activity activity) {
    if (isInProgress(activity.activtyId)) {
      _inProgress = List.unmodifiable(
        _inProgress.where((item) => item.activtyId != activity.activtyId),
      );
      _inProgressIds = {..._inProgressIds}..remove(activity.activtyId);
  
      notifyListeners();
      return false;
    }

    _inProgress = List.unmodifiable([
      activity,
      ..._inProgress.where((item) => item.activtyId != activity.activtyId),
    ]);

    _inProgressIds = {..._inProgressIds, activity.activtyId};
    notifyListeners();
    return true;
  }
}