import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:kanban/app/theme/app_theme.dart';
import 'package:kanban/features/profile/data/local_profile_repository.dart';
import 'package:kanban/features/profile/domain/repositories/profile_repository.dart';
import 'package:kanban/features/profile/presentation/profile_controller.dart';
import 'package:kanban/features/profile/presentation/profile_scope.dart';
import 'package:kanban/features/progress/presentation/progress_controller.dart';
import 'package:provider/provider.dart';
import '../features/startup/presentation/splash_page.dart';

class KanbanApp extends StatefulWidget {
  const KanbanApp({super.key, this.profileRepository});

  final ProfileRepository? profileRepository;


  @override
  State<KanbanApp> createState() => _KanbanAppState();
}

class _KanbanAppState extends State<KanbanApp> {
  late final ProfileController _profileController;

  @override
  void initState() {
    super.initState();
    _profileController = ProfileController(
      widget.profileRepository ?? LocalProfileRepository(),
    );
  }

  @override
  void dispose() {
    _profileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Acima do MaterialApp: as rotas empilhadas também enxergam o perfil.
    return ProfileScope(
      controller: _profileController,
      child: ChangeNotifierProvider<ProgressController>(
        create: (_)=>ProgressController(),
        child: MaterialApp(
          title: 'Kanban',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const SplashPage(),
        ),
      ),
    );
  }
}
