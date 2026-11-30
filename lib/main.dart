import 'package:flutter/material.dart';
import 'package:kanban/app/config/supabase_config.dart';
import 'package:kanban/app/kanban.dart';
import 'package:kanban/features/activities/data/fake_activity_repository.dart';
import 'package:kanban/features/activities/data/supabase_activity_repository.dart';
import 'package:kanban/features/activities/domain/activity_repository.dart';
import 'package:kanban/features/backlog/data/fake_backlog_repository.dart';
import 'package:kanban/features/backlog/data/supabase_backlog_repository.dart';
import 'package:kanban/features/backlog/domain/backlog_repository.dart';
import 'package:kanban/features/progress/data/repositories/fake_progress_repository.dart';
import 'package:kanban/features/progress/data/repositories/supabase_progress_repository.dart';
import 'package:kanban/features/progress/domain/repositories/progress_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _useFakeRepositories = bool.fromEnvironment(
  'USE_FAKE_REPOSITORIES',
  defaultValue: false,
);

Future<void> main() async {
  // Necessário antes de qualquer plugin (o Supabase guarda a sessão no aparelho).
  WidgetsFlutterBinding.ensureInitialized();

  late final ActivityRepository activityRepository;
  late final BacklogRepository backlogRepository;
  late final ProgressRepository progressRepository;

  if (_useFakeRepositories) {
    final fakeBacklogRepository = FakeBacklogRepository();
    activityRepository = FakeActivityRepository(
      removeBacklogItem: fakeBacklogRepository.remove,
    );
    backlogRepository = fakeBacklogRepository;
    progressRepository = FakeProgressRepository();
  } else {
    final config = SupabaseConfig.fromEnvironment();
    final problems = config.problems;
    if (problems.isNotEmpty) {
      throw StateError(
        'Configuração do Supabase incompleta:\n'
        '- ${problems.join('\n- ')}\n'
        'Rode com: flutter run --dart-define-from-file=.env '
        '(modelo em .env.example).',
      );
    }

    await Supabase.initialize(
      url: config.normalizedUrl,
      publishableKey: config.publishableKey,
    );

    final client = Supabase.instance.client;
    activityRepository = SupabaseActivityRepository(client);
    backlogRepository = SupabaseBacklogRepository(client);
    progressRepository = SupabaseProgressRepository(client);
  }

  runApp(
    KanbanApp(
      activityRepository: activityRepository,
      backlogRepository: backlogRepository,
      progressRepository: progressRepository,
    ),
  );
}
