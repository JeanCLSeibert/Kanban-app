import 'package:kanban/features/activities/domain/activity.dart';
import 'package:kanban/features/activities/domain/activity_image.dart';
import 'package:kanban/features/activities/domain/activity_image_upload.dart';
import 'package:kanban/features/activities/domain/activity_repository.dart';
import 'package:kanban/features/activities/domain/activity_status.dart';
import 'package:kanban/features/activities/domain/new_activity.dart';
import 'package:kanban/features/backlog/domain/backlog_item.dart';

typedef BacklogItemRemover = Future<void> Function(String id);

class FakeActivityRepository implements ActivityRepository {
  FakeActivityRepository({
    this.delay = const Duration(milliseconds: 800),
    this.removeBacklogItem,
    List<Activity>? initialActivities,
  }) : _activities = List.of(initialActivities ?? sampleActivities);

  final Duration delay;
  final BacklogItemRemover? removeBacklogItem;
  final List<Activity> _activities;
  final Map<String, List<ActivityImage>> _imagesByActivity = {};
  int _nextId = 1;
  int _nextImageId = 1;

  static final List<Activity> sampleActivities = [
    Activity(
      activtyId: '1',
      name: 'Desenvolver Kanban',
      status: ActivityStatus.planned,
      plannedHours: 8.0,
      spentHours: 2.4,
      priority: 2,
    ),
    Activity(
      activtyId: '2',
      name: 'Criar tela de perfil',
      status: ActivityStatus.inProgress,
      plannedHours: 6.0,
      spentHours: 3.5,
      priority: 1,
      observation: 'Revisar os campos obrigatórios do perfil.',
      dueDate: DateTime(2026, 12, 15),
    ),
    Activity(
      activtyId: '3',
      name: 'Implementar onboarding',
      status: ActivityStatus.done,
      plannedHours: 4.0,
      spentHours: 4.0,
      priority: 3,
    ),
    Activity(
      activtyId: '4',
      name: 'Configurar persistência',
      status: ActivityStatus.inProgress,
      plannedHours: 10.0,
      spentHours: 7.2,
      priority: 1,
    ),
    Activity(
      activtyId: '5',
      name: 'Escrever testes automatizados',
      status: ActivityStatus.planned,
      plannedHours: 5.0,
      spentHours: 0.0,
      priority: 2,
      observation: 'Cobrir os fluxos de cadastro e encerramento.',
      dueDate: DateTime(2026, 12, 20),
    ),
  ];

  @override
  Future<List<Activity>> fetchCurrentProject() async {
    await Future<void>.delayed(delay);
    return List.unmodifiable(_activities);
  }

  @override
  Future<Activity> insert(NewActivity newActivity) async {
    await Future<void>.delayed(delay);
    final activity = _makeActivity(newActivity);
    _activities.add(activity);
    return activity;
  }

  @override
  Future<Activity> promoteBacklogItem(
    BacklogItem item,
    NewActivity newActivity,
  ) async {
    final remove = removeBacklogItem;
    if (remove == null) {
      throw const ActivityRepositoryException(
        'O repositório fake não foi conectado ao backlog.',
      );
    }

    await Future<void>.delayed(delay);
    await remove(item.id);
    final activity = _makeActivity(newActivity);
    _activities.add(activity);
    return activity;
  }

  @override
  Future<Activity> updateActivityStatus(
    String activityId,
    ActivityStatus status,
  ) async {
    await Future<void>.delayed(delay);
    if (status == ActivityStatus.done) {
      throw const ActivityRepositoryException(
        'Use a conclusão para mover a atividade para Feito.',
      );
    }

    final index = _activities.indexWhere(
      (activity) => activity.activtyId == activityId,
    );
    if (index == -1) {
      throw const ActivityRepositoryException(
        'A atividade não foi encontrada.',
      );
    }
    if (_activities[index].status == ActivityStatus.done) {
      throw const ActivityRepositoryException(
        'Uma atividade concluída não pode ser movida.',
      );
    }

    final updated = _withStatus(_activities[index], status);
    _activities[index] = updated;
    return updated;
  }

  @override
  Future<Activity> completeActivity(String activityId) async {
    await Future<void>.delayed(delay);
    final index = _activities.indexWhere(
      (activity) => activity.activtyId == activityId,
    );
    if (index == -1) {
      throw const ActivityRepositoryException(
        'A atividade não foi encontrada.',
      );
    }

    final activity = _activities[index];
    final completed = _withStatus(activity, ActivityStatus.done);
    _activities[index] = completed;
    return completed;
  }

  @override
  Future<List<ActivityImage>> fetchImages(String activityId) async {
    await Future<void>.delayed(delay);
    return List.unmodifiable(_imagesByActivity[activityId] ?? const []);
  }

  @override
  Future<ActivityImage> addImage(
    String activityId,
    ActivityImageUpload image,
  ) async {
    await Future<void>.delayed(delay);
    if (!_activities.any((activity) => activity.activtyId == activityId)) {
      throw const ActivityRepositoryException(
        'A atividade não foi encontrada.',
      );
    }

    final uploadedImage = ActivityImage(
      id: 'fake-image-${_nextImageId++}',
      activityId: activityId,
      storagePath: '$activityId/${image.fileName}',
      publicUrl: '',
      createdAt: DateTime.now(),
      previewBytes: image.bytes,
    );
    (_imagesByActivity[activityId] ??= []).add(uploadedImage);
    return uploadedImage;
  }

  Activity _makeActivity(NewActivity newActivity) {
    return Activity(
      activtyId: 'fake-activity-${_nextId++}',
      name: newActivity.name,
      status: ActivityStatus.planned,
      plannedHours: newActivity.plannedHours,
      spentHours: 0,
      priority: newActivity.priority,
      observation: newActivity.observation,
      dueDate: newActivity.dueDate,
    );
  }

  Activity _withStatus(Activity activity, ActivityStatus status) {
    return Activity(
      activtyId: activity.activtyId,
      name: activity.name,
      status: status,
      plannedHours: activity.plannedHours,
      spentHours: activity.spentHours,
      priority: activity.priority,
      observation: activity.observation,
      dueDate: activity.dueDate,
    );
  }
}
