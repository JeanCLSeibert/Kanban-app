import 'package:flutter/material.dart';
import 'package:kanban/app/common/widgets/project_header.dart';
import 'package:kanban/features/activities/presentation/widget/activity_card.dart';
import 'package:kanban/features/activities/domain/activity.dart';
import 'package:kanban/features/activities/domain/activity_repository.dart';
import 'package:kanban/features/backlog/presentation/pages/backlog_page.dart';
import 'package:kanban/features/profile/presentation/profile_controller.dart';
import 'package:kanban/features/progress/presentation/progress_controller.dart';
import 'package:provider/provider.dart';

class ProjectPage extends StatefulWidget {
  const ProjectPage({super.key, required this.repository});

  final ActivityRepository repository;

  @override
  State<ProjectPage> createState() => _ProjectPageState();
}

class _ProjectPageState extends State<ProjectPage> {
  late Future<List<Activity>> _activitiesFuture;

  @override
  void initState() {
    super.initState();
    _reloadActivities();
  }

  void _reloadActivities() {
    _activitiesFuture = widget.repository.fetchCurrentProject();
  }

  Future<void> _refreshActivities() async {
    setState(_reloadActivities);
    await _activitiesFuture;
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileController>().profile;
    final inProgress = context.watch<ProgressController>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (profile.project != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ProjectHeader(projectName: profile.project!),
            ),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push(BacklogPage.route());
              },
              icon: const Icon(Icons.view_kanban_outlined),
              label: const Text('Abrir backlog'),
            ),
          ),
          FutureBuilder<List<Activity>>(
            future: _activitiesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const CircularProgressIndicator();
              }

              if (snapshot.hasError) {
                return Text('Erro ao carregar atividades');
              }

              final activities = snapshot.data ?? [];
              if (activities.isEmpty) {
                return const Text('Nenhuma atividade encontrada');
              }
              return Expanded(
                child: RefreshIndicator(
                  onRefresh: _refreshActivities,
                  child: ListView(
                    padding: const EdgeInsets.only(top: 8, bottom: 24),
                    children: [
                      for (final activity in activities)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: ActivityCard(
                            activity: activity,
                            isInProgress: inProgress.isInProgress(
                              activity.activtyId,
                            ),
                            onInProgressToggle: () {
                              context.read<ProgressController>().forward(
                                activity,
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
