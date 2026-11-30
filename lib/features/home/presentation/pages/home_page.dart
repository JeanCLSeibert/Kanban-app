import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../activities/domain/activity.dart';
import '../../../activities/presentation/pages/activity_details_page.dart';
import '../../../../app/common/widgets/section_header.dart';
import '../../../../app/common/widgets/status_message.dart';
import '../../../../app/common/widgets/project_header.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_layout.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../activities/presentation/widget/activity_card.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../../profile/presentation/profile_controller.dart';
import '../../../profile/presentation/widgets/profile_prompt_card.dart';
import '../../../profile/presentation/pages/profile_form_page.dart';
import '../../../progress/presentation/progress_controller.dart';
import '../../../progress/domain/repositories/progress_repository.dart';
import '../../../progress/presentation/toggle_activity_execution.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.onOpenProject});

  final VoidCallback? onOpenProject;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _greeting(Profile? profile) {
    final hour = DateTime.now().hour;
    final period = hour < 12
        ? 'Bom dia'
        : (hour < 18 ? 'Boa tarde' : 'Boa noite');
    return profile?.name == null ? '$period!' : '$period, ${profile!.name}!';
  }

  void _openProfileForm() {
    Navigator.of(context).push(ProfileFormPage.route());
  }

  Future<void> _toggleProgress(Activity activity) async {
    try {
      await toggleActivityExecution(context, activity);
    } on ProgressRepositoryException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(error.message)));
      }
    } catch (error) {
      debugPrint('Falha ao alterar execução da atividade: $error');
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Não foi possível registrar a execução.'),
            ),
          );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileController>().profile;
    final progress = context.watch<ProgressController>();
    final activeActivities = progress.inProgress;
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = AppLayout.horizontalPadding(width);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 128,
            backgroundColor: AppColors.background,
            title: const Text('Kanban'),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: EdgeInsets.fromLTRB(
                horizontalPadding,
                0,
                horizontalPadding,
                AppSpacing.sm,
              ),
              title: Text(
                _greeting(profile),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.bold,
                ),
              ),
              background: Container(color: AppColors.background),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              AppSpacing.md,
              horizontalPadding,
              AppSpacing.xl,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                if (profile.project != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: ProjectHeader(projectName: profile.project!),
                  ),
                if (!profile.isComplete)
                  ProfilePromptCard(onPressed: _openProfileForm),
                if (!profile.isComplete) const SizedBox(height: AppSpacing.lg),
                _PrimaryActions(onOpenProject: widget.onOpenProject),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  title: 'Atividades em execução',
                  actionLabel: 'Ver projeto',
                  onAction: widget.onOpenProject,
                ),
                const SizedBox(height: AppSpacing.sm),
              ]),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            sliver: SliverToBoxAdapter(
              child: activeActivities.isEmpty
                  ? const StatusMessage(
                      icon: Icons.pause_circle_outline,
                      message:
                          'Você ainda não está executando nenhuma atividade. '
                          'Acesse o projeto para escolher uma.',
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final activity in activeActivities) ...[
                          ActivityCard(
                            activity: activity,
                            isInProgress: true,
                            isBusy: progress.isBusy(activity.activtyId),
                            spentHours: progress.spentHoursFor(activity),
                            heroTag: 'activity-home-${activity.activtyId}',
                            onTap: () {
                              Navigator.of(context).push(
                                ActivityDetailsPage.route(
                                  activity: activity,
                                  heroTag:
                                      'activity-home-${activity.activtyId}',
                                ),
                              );
                            },
                            onInProgressToggle: () {
                              _toggleProgress(activity);
                            },
                          ),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                        const SizedBox(height: AppSpacing.xl),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryActions extends StatelessWidget {
  const _PrimaryActions({required this.onOpenProject});

  final VoidCallback? onOpenProject;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Organize o próximo passo',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Acompanhe atividades, prioridades e progresso do projeto.',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: Colors.white.withValues(alpha: 0.88)),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              FilledButton.icon(
                onPressed: onOpenProject,
                icon: const Icon(Icons.explore_outlined),
                label: const Text('Ver projeto'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(148, 48),
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.navy,
                ),
              ),
              OutlinedButton.icon(
                onPressed: onOpenProject,
                icon: const Icon(Icons.add),
                label: const Text('Nova atividade'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(148, 48),
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
