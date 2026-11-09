import 'package:flutter/material.dart';
import 'package:kanban/app/common/widgets/activity_card.dart';
import 'package:kanban/app/theme/app_spacing.dart';
import 'package:kanban/app/theme/app_colors.dart';
import 'package:kanban/features/activities/domain/activity.dart';
import 'package:kanban/features/activities/domain/activity_repository.dart';
import 'package:kanban/features/profile/domain/entities/profile.dart';
import 'package:kanban/features/profile/presentation/pages/profile_form_page.dart';
import 'package:kanban/features/profile/presentation/profile_scope.dart';
import 'package:kanban/features/profile/presentation/widgets/profile_prompt_card.dart';

class HomePage extends StatefulWidget {

  const HomePage({super.key, required this.repository});

  final ActivityRepository repository;


  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Activity>> _activitiesFuture;

  @override
  void initState() {
    super.initState();
    _activitiesFuture = widget.repository.fetchCurrentProject();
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
    final profile = ProfileScope.of(context).profile;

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

              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: ActivityCard(activity: activities.first),
              );
            },
          ),
        ],
      ),
    );
  }
}
