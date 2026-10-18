import 'package:flutter/material.dart';
import '../features/startup/presentation/splash_page.dart';

class KanbanApp extends StatelessWidget {
  const KanbanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kanban',
      debugShowCheckedModeBanner: false,
      home: const SplashPage(),
    );
  }
}