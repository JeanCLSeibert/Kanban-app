import 'package:flutter/material.dart';
import 'package:kanban/app/theme/app_colors.dart';
import 'package:kanban/features/progress/presentation/widget/change_progress_button.dart';

import '../../../../app/theme/app_spacing.dart';

import 'package:kanban/features/activities/domain/activity.dart';
import 'package:kanban/features/activities/domain/activity_status.dart';

class ActivityCard extends StatelessWidget {
  const ActivityCard({
    super.key,
    required this.activity,
    this.isInProgress = false,
    this.onInProgressToggle,
  });

  final Activity activity;
  final bool isInProgress;
  final VoidCallback? onInProgressToggle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final status = isInProgress ? ActivityStatus.inProgress : activity.status;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    activity.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                ChangeProgressButton(
                  activityName: activity.name,
                  isInProgress: isInProgress,
                  onPressed: onInProgressToggle ?? () {},
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(status),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    status.label,
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ),
                const Spacer(),
                Text(
                  '${activity.spentHours} / ${activity.plannedHours}h',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(ActivityStatus status) {
    switch (status) {
      case ActivityStatus.planned:
        return Colors.grey[700]!;
      case ActivityStatus.inProgress:
        return AppColors.gold;
      case ActivityStatus.done:
        return Colors.green;
    }
  }
}
