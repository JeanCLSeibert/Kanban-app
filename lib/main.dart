import 'dart:io';

import 'package:flutter/material.dart';
import 'package:kanban/app/config/supabase_config.dart';
import 'package:kanban/app/kanban.dart';
import 'package:kanban/features/activities/data/supabase_activity_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  // Necessário antes de qualquer plugin (o Supabase guarda a sessão no aparelho).
  WidgetsFlutterBinding.ensureInitialized();

  if (!Platform.isAndroid && !Platform.isIOS) {
    databaseFactory = databaseFactoryFfi;
  }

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

  runApp(
    KanbanApp(
      // A troca do fake pelo Supabase acontece só nesta linha.
      activityRepository: SupabaseActivityRepository(
        Supabase.instance.client,
      ),
    ),
  );
}
