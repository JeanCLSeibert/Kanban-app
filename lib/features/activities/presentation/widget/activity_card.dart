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
    this.isBusy = false,
    this.spentHours,
    this.heroTag,
    this.onTap,
  });

  final Activity activity;
  final bool isInProgress;
  final VoidCallback? onInProgressToggle;
  final bool isBusy;
  final double? spentHours;
  final Object? heroTag;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final status = isInProgress ? ActivityStatus.inProgress : activity.status;
    final priorityLabel = switch (activity.priority) {
      1 => 'Alta',
      2 => 'Média',
      3 => 'Baixa',
      _ => 'Não definida',
    };

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Hero(
                        tag: heroTag ?? 'activity-${activity.activtyId}',
                        child: Material(
                          type: MaterialType.transparency,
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
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _MetadataChip(
                            label: status.label,
                            color: _getStatusColor(status),
                          ),
                          _MetadataChip(
                            label: 'Prioridade $priorityLabel',
                            color: AppColors.navy,
                          ),
                          Text(
                            '${(spentHours ?? activity.spentHours).toStringAsFixed(2)} / ${activity.plannedHours.toStringAsFixed(1)}h',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            if (isInProgress || activity.status != ActivityStatus.done)
              ChangeProgressButton(
                activityName: activity.name,
                isInProgress: isInProgress,
                isBusy: isBusy,
                onPressed: onInProgressToggle ?? () {},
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

class _MetadataChip extends StatelessWidget {
  const _MetadataChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 10),
      ),
    );
  }
}
