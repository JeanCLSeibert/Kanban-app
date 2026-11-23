import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:kanban/app/theme/app_theme.dart';
import 'package:kanban/features/explore/presentation/explore_controller.dart';
import 'package:kanban/features/profile/data/local_profile_repository.dart';
import 'package:kanban/features/profile/domain/repositories/profile_repository.dart';
import 'package:kanban/features/profile/presentation/profile_controller.dart';
import 'package:kanban/features/progress/data/repositories/sqlite_progress_repository.dart';
import 'package:kanban/features/progress/domain/repositories/progress_repository.dart';
import 'package:kanban/features/progress/presentation/progress_controller.dart';
import 'package:provider/provider.dart';
import '../features/startup/presentation/splash_page.dart';

class KanbanApp extends StatelessWidget {
  const KanbanApp({super.key, this.profileRepository});

  final ProfileRepository? profileRepository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ProfileController>(
          create: (_) => ProfileController(
            profileRepository ?? LocalProfileRepository(),
          ),
        ),
        ChangeNotifierProvider<ProgressController>(
          create: (_) => ProgressController(
            SqliteProgressRepository(),
          ),
        ),
        ChangeNotifierProvider<ExploreController>(create: (_)=>ExploreController()),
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
