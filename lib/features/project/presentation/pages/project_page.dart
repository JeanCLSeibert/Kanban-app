import 'package:flutter/material.dart';
import 'package:kanban/features/activities/presentation/widget/activity_card.dart';
import 'package:kanban/app/theme/app_colors.dart';
import 'package:kanban/features/activities/domain/activity.dart';
import 'package:kanban/features/activities/domain/activity_repository.dart';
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
    _activitiesFuture = widget.repository.fetchCurrentProject();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final profile = context.watch<ProfileController>().profile;
    final inProgress = context.watch<ProgressController>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (profile.project != null)
            Text(
              'Projeto: ${profile.project}',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.navy.withValues(alpha: 0.7),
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
              final activity = activities.first;
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: ActivityCard(activity: activity, isInProgress: inProgress.isInProgress(activity.activtyId), onInProgressToggle: (){
                  context.read<ProgressController>().forward(activity);
                  },),
              );
            },
          ),
        ],
      ),
    );
  }
}
