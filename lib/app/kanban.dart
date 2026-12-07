import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:kanban/app/theme/app_theme.dart';
import 'package:kanban/features/activities/domain/activity_repository.dart';
import 'package:kanban/features/backlog/domain/backlog_repository.dart';
import 'package:kanban/features/explore/presentation/explore_controller.dart';
import 'package:kanban/features/profile/data/sqlite_profile_repository.dart';
import 'package:kanban/features/profile/domain/repositories/profile_repository.dart';
import 'package:kanban/features/profile/presentation/profile_controller.dart';
import 'package:kanban/features/progress/domain/repositories/progress_repository.dart';
import 'package:kanban/features/progress/presentation/progress_controller.dart';
import 'package:provider/provider.dart';

import '../features/startup/presentation/splash_page.dart';

class KanbanApp extends StatelessWidget {
  const KanbanApp({
    super.key,
    this.profileRepository,
    required this.activityRepository,
    required this.backlogRepository,
    required this.progressRepository,
  });

  final ProfileRepository? profileRepository;
  final ActivityRepository activityRepository;
  final BacklogRepository backlogRepository;
  final ProgressRepository progressRepository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ActivityRepository>.value(value: activityRepository),
        Provider<BacklogRepository>.value(value: backlogRepository),
        Provider<ProgressRepository>.value(value: progressRepository),
        ChangeNotifierProvider<ProfileController>(
          create: (_) =>
              ProfileController(profileRepository ?? SqliteProfileRepository()),
        ),
        ChangeNotifierProvider<ProgressController>(
          create: (context) =>
              ProgressController(context.read<ProgressRepository>()),
        ),
        ChangeNotifierProvider<ExploreController>(
          create: (_) => ExploreController(),
        ),
      ],
      child: MaterialApp(
        title: 'Kanban',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const SplashPage(),
      ),
    );
  }
}
