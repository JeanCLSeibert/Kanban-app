import 'package:flutter/material.dart';
import 'package:kanban/features/activities/domain/activity.dart';
import 'package:kanban/features/progress/presentation/progress_controller.dart';
import 'package:kanban/features/progress/presentation/widget/stop_execution_dialog.dart';
import 'package:provider/provider.dart';

Future<bool?> toggleActivityExecution(
  BuildContext context,
  Activity activity,
) async {
  final controller = context.read<ProgressController>();
  DateTime? finishedAt;

  if (controller.isInProgress(activity.activtyId)) {
    final choice = await showStopExecutionDialog(
      context,
      startedAt: controller.activeExecutionFor(activity.activtyId)?.startedAt,
    );
    if (choice == null) {
      return null;
    }
    finishedAt = choice.finishedAt;
  }

  return controller.forward(activity, finishedAt: finishedAt);
}
