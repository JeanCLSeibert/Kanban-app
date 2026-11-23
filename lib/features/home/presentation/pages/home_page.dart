import 'package:flutter/material.dart';
import 'package:kanban/features/activities/presentation/widget/activity_card.dart';
import 'package:kanban/app/theme/app_spacing.dart';
import 'package:kanban/app/theme/app_colors.dart';
import 'package:kanban/features/activities/domain/activity.dart';
import 'package:kanban/features/activities/domain/activity_repository.dart';
import 'package:kanban/features/profile/domain/entities/profile.dart';
import 'package:kanban/features/profile/presentation/pages/profile_form_page.dart';
import 'package:kanban/features/profile/presentation/profile_controller.dart';
import 'package:kanban/features/profile/presentation/profile_scope.dart';
import 'package:kanban/features/profile/presentation/widgets/profile_prompt_card.dart';
import 'package:kanban/features/progress/presentation/progress_controller.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {

  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  @override
  void initState() {
    super.initState();
  }

  String _getGreeting(Profile? profile) {
    String greeting;
    final hour = DateTime.now().hour;
    if (hour < 12) {
      greeting = 'Bom dia';
    } else if (hour < 18) {
      greeting = 'Boa tarde';
    } else {
      greeting = 'Boa noite';
    }

    if (profile?.name != null) {
      return '$greeting, ${profile!.name}!';
    } else {
      return '$greeting!';
    }
  }


  void _openProfileForm() {
    Navigator.of(context).push(ProfileFormPage.route());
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
          Text(
            _getGreeting(profile),
            style: textTheme.headlineSmall?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16.0),
          if (!profile.isComplete) ...[
            const SizedBox(height: AppSpacing.md),
            ProfilePromptCard(onPressed: _openProfileForm),
          ],
          const SizedBox(height: 40.0),
          if (profile.project != null)
            Text(
              'Projeto: ${profile.project}',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.navy.withValues(alpha: 0.7),
              ),
            ),
          inProgress.inProgress.isEmpty
          ?
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.pause, size: 48),
                  const SizedBox(height: 12),
                  const Text(
                    'Você ainda não está executando nenhuma atividade.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
:
          Expanded(
            child: ListView(
            padding: const EdgeInsets.only(top: 8, bottom: 24),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Text(
                  inProgress.inProgress.length == 1
                    ? '1 tarefa em execução'
                    : '${inProgress.inProgress.length} tarefas em execução',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              for (final activity in inProgress.inProgress)
                ActivityCard(activity: activity, isInProgress: inProgress.isInProgress(activity.activtyId), onInProgressToggle: (){
                  context.read<ProgressController>().forward(activity);
                  },
                )
            ],
          )),
         /* FutureBuilder<List<Activity>>(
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
                return const Text('Nenhuma atividade em execução encontrada');
              }
              final activity = activities.first;
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: ActivityCard(activity: activity, isInProgress: inProgress.isInProgress(activity.activtyId), onInProgressToggle: (){
                  context.read<ProgressController>().forward(activity);
                  },),
              );
            },
          ),*/
        ],
      ),
    );
  }
}
