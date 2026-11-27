import 'package:kanban/features/activities/domain/activity.dart';
import 'package:kanban/features/activities/domain/activity_repository.dart';
import 'package:kanban/features/activities/domain/activity_status.dart';

class FakeActivityRepository implements ActivityRepository {
  const FakeActivityRepository({
    this.delay = const Duration(milliseconds: 800),
  });

  final Duration delay;

  static const List<Activity> _activities = [
    Activity(
      activtyId: '1',
      name: 'Desenvolver Kanban',
      status: ActivityStatus.planned,
      plannedHours: 8.0,
      spentHours: 2.4,
    ),
    Activity(
      activtyId: '2',
      name: 'Criar tela de perfil',
      status: ActivityStatus.inProgress,
      plannedHours: 6.0,
      spentHours: 3.5,
    ),
    Activity(
      activtyId: '3',
      name: 'Implementar onboarding',
      status: ActivityStatus.done,
      plannedHours: 4.0,
      spentHours: 4.0,
    ),
    Activity(
      activtyId: '4',
      name: 'Configurar persistência',
      status: ActivityStatus.inProgress,
      plannedHours: 10.0,
      spentHours: 7.2,
    ),
    Activity(
      activtyId: '5',
      name: 'Escrever testes automatizados',
      status: ActivityStatus.planned,
      plannedHours: 5.0,
      spentHours: 0.0,
    ),
  ];

  @override
  Future<List<Activity>> fetchCurrentProject() async {
    await Future<void>.delayed(delay);
    return _activities;
  }
}
