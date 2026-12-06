import 'package:kanban/features/activities/domain/activity.dart';
import 'package:kanban/features/activities/domain/activity_image.dart';
import 'package:kanban/features/activities/domain/activity_image_upload.dart';
import 'package:kanban/features/activities/domain/activity_status.dart';
import 'package:kanban/features/activities/domain/new_activity.dart';
import 'package:kanban/features/backlog/domain/backlog_item.dart';

/// Contrato usado pelas telas para carregar o catálogo de atividades.
abstract interface class ActivityRepository {
  /// Uma lista vazia significa que não há atividades cadastradas.
  /// Falhas de rede, servidor, timeout ou dados inesperados lançam
  /// [ActivityRepositoryException].
  Future<List<Activity>> fetchCurrentProject();

  Future<Activity> insert(NewActivity activity);

  Future<Activity> promoteBacklogItem(BacklogItem item, NewActivity activity);

  /// Atualiza entre os status ativos; atividades concluídas usam
  /// [completeActivity] e não podem voltar a outro status.
  Future<Activity> updateActivityStatus(
    String activityId,
    ActivityStatus status,
  );

  Future<Activity> completeActivity(String activityId);

  Future<List<ActivityImage>> fetchImages(String activityId);

  Future<ActivityImage> addImage(String activityId, ActivityImageUpload image);
}

class ActivityRepositoryException implements Exception {
  const ActivityRepositoryException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => 'ActivityRepositoryException: $message ($cause)';
}
