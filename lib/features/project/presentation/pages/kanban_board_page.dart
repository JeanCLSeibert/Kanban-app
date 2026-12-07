import 'package:flutter/material.dart';
import 'package:kanban/app/theme/app_colors.dart';
import 'package:kanban/features/activities/domain/activity.dart';
import 'package:kanban/features/activities/domain/activity_repository.dart';
import 'package:kanban/features/activities/domain/activity_status.dart';
import 'package:kanban/features/activities/presentation/pages/activity_details_page.dart';
import 'package:kanban/features/activities/presentation/widget/activity_card.dart';
import 'package:kanban/features/activities/presentation/widgets/confirm_activity_completion_dialog.dart';
import 'package:kanban/features/progress/domain/repositories/progress_repository.dart';
import 'package:kanban/features/progress/presentation/progress_controller.dart';
import 'package:kanban/features/progress/presentation/toggle_activity_execution.dart';
import 'package:provider/provider.dart';

class KanbanBoardPage extends StatefulWidget {
  const KanbanBoardPage({
    super.key,
    required this.repository,
    required this.isSelected,
  });

  final ActivityRepository repository;
  final bool isSelected;

  @override
  State<KanbanBoardPage> createState() => _KanbanBoardPageState();
}

class _KanbanBoardPageState extends State<KanbanBoardPage> {
  late Future<List<Activity>> _activitiesFuture;
  final Set<String> _busyActivityIds = {};

  static const _statuses = [
    ActivityStatus.planned,
    ActivityStatus.inProgress,
    ActivityStatus.done,
  ];

  @override
  void initState() {
    super.initState();
    _reloadActivities();
  }

  @override
  void didUpdateWidget(covariant KanbanBoardPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !oldWidget.isSelected) {
      _reloadActivities();
    }
  }

  void _reloadActivities() {
    _activitiesFuture = widget.repository.fetchCurrentProject();
  }

  Future<void> _refreshActivities() async {
    setState(_reloadActivities);
    await _activitiesFuture;
  }

  Future<void> _moveActivity(Activity activity, ActivityStatus status) async {
    if (activity.status == status ||
        activity.status == ActivityStatus.done ||
        _busyActivityIds.contains(activity.activtyId)) {
      return;
    }

    final progress = context.read<ProgressController>();
    if (progress.isBusy(activity.activtyId)) {
      return;
    }

    setState(() => _busyActivityIds.add(activity.activtyId));
    try {
      if (status == ActivityStatus.done) {
        final confirmed = await confirmActivityCompletion(
          context,
          activity.name,
        );
        if (!confirmed || !mounted) {
          return;
        }

        if (progress.isInProgress(activity.activtyId)) {
          final stopped = await toggleActivityExecution(context, activity);
          if (!mounted || stopped != false) {
            return;
          }
        }
        await widget.repository.completeActivity(activity.activtyId);
      } else {
        if (status == ActivityStatus.planned &&
            progress.isInProgress(activity.activtyId)) {
          final stopped = await toggleActivityExecution(context, activity);
          if (!mounted || stopped != false) {
            return;
          }
        }

        final updatedActivity = await widget.repository.updateActivityStatus(
          activity.activtyId,
          status,
        );
        if (status == ActivityStatus.inProgress &&
            !progress.isInProgress(activity.activtyId)) {
          await progress.forward(updatedActivity);
        }
      }

      if (mounted) {
        setState(_reloadActivities);
        _showMessage(
          status == ActivityStatus.done
              ? 'Atividade concluída.'
              : 'Status atualizado.',
        );
      }
    } on ActivityRepositoryException catch (error) {
      if (mounted) {
        setState(_reloadActivities);
        _showMessage(error.message);
      }
    } on ProgressRepositoryException catch (error) {
      if (mounted) {
        setState(_reloadActivities);
        _showMessage(error.message);
      }
    } catch (error) {
      debugPrint('Falha ao mover atividade no quadro: $error');
      _showMessage('Não foi possível atualizar o status da atividade.');
    } finally {
      if (mounted) {
        setState(() => _busyActivityIds.remove(activity.activtyId));
      }
    }
  }

  Future<void> _toggleProgress(Activity activity) async {
    try {
      await toggleActivityExecution(context, activity);
    } on ProgressRepositoryException catch (error) {
      _showMessage(error.message);
    } catch (error) {
      debugPrint('Falha ao alterar execução da atividade: $error');
      _showMessage('Não foi possível registrar a execução.');
    }
  }

  Future<void> _openActivityDetails(Activity activity) async {
    final completed = await Navigator.of(context).push<Activity?>(
      ActivityDetailsPage.route(
        activity: activity,
        heroTag: 'activity-board-${activity.activtyId}',
      ),
    );
    if (completed == null || !mounted) {
      return;
    }

    setState(_reloadActivities);
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quadro Kanban'),
        actions: [
          IconButton(
            tooltip: 'Atualizar quadro',
            onPressed: _refreshActivities,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Activity>>(
        future: _activitiesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Não foi possível carregar o quadro.'),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () => setState(_reloadActivities),
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            );
          }

          final activities = snapshot.data ?? const <Activity>[];
          return LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 900) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final status in _statuses)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: _buildColumn(
                              status,
                              activities,
                              progress,
                              constraints.maxWidth / 3 - 28,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              }

              final columnWidth = (constraints.maxWidth - 32)
                  .clamp(260.0, 340.0)
                  .toDouble();
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final status in _statuses)
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: SizedBox(
                          width: columnWidth,
                          child: _buildColumn(
                            status,
                            activities,
                            progress,
                            columnWidth - 24,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildColumn(
    ActivityStatus status,
    List<Activity> activities,
    ProgressController progress,
    double cardWidth,
  ) {
    final columnActivities = activities
        .where((activity) => activity.status == status)
        .toList();
    return DragTarget<Activity>(
      onWillAcceptWithDetails: (details) =>
          details.data.status != status &&
          details.data.status != ActivityStatus.done &&
          !_busyActivityIds.contains(details.data.activtyId),
      onAcceptWithDetails: (details) => _moveActivity(details.data, status),
      builder: (context, candidates, _) {
        final isHighlighted = candidates.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isHighlighted
                ? AppColors.primary.withValues(alpha: 0.12)
                : Colors.white.withValues(alpha: 0.55),
            border: Border.all(
              color: isHighlighted ? AppColors.primary : Colors.black12,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(_statusIcon(status), color: AppColors.navy),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      status.label,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.navy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.navy.withValues(alpha: 0.1),
                    child: Text('${columnActivities.length}'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: columnActivities.isEmpty
                    ? Center(
                        child: Text(
                          isHighlighted ? 'Solte aqui' : 'Nenhuma atividade',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.black54),
                        ),
                      )
                    : ListView(
                        children: [
                          for (final activity in columnActivities)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _buildActivityCard(
                                activity,
                                progress,
                                cardWidth,
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActivityCard(
    Activity activity,
    ProgressController progress,
    double cardWidth,
  ) {
    final card = ActivityCard(
      activity: activity,
      isInProgress: progress.isInProgress(activity.activtyId),
      isBusy:
          progress.isBusy(activity.activtyId) ||
          _busyActivityIds.contains(activity.activtyId),
      spentHours: progress.spentHoursFor(activity),
      heroTag: 'activity-board-${activity.activtyId}',
      onTap: () => _openActivityDetails(activity),
      onInProgressToggle: () => _toggleProgress(activity),
    );
    if (activity.status == ActivityStatus.done) {
      return card;
    }

    return LongPressDraggable<Activity>(
      data: activity,
      maxSimultaneousDrags: _busyActivityIds.contains(activity.activtyId)
          ? 0
          : 1,
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: cardWidth,
          child: ActivityCard(
            activity: activity,
            isInProgress: progress.isInProgress(activity.activtyId),
            isBusy: true,
            spentHours: progress.spentHoursFor(activity),
            heroTag: 'activity-board-drag-${activity.activtyId}',
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: card),
      child: card,
    );
  }

  IconData _statusIcon(ActivityStatus status) {
    return switch (status) {
      ActivityStatus.planned => Icons.radio_button_unchecked,
      ActivityStatus.inProgress => Icons.play_circle_outline,
      ActivityStatus.done => Icons.check_circle_outline,
    };
  }
}
