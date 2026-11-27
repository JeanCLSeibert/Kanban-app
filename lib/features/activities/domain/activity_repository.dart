import 'package:kanban/features/activities/domain/activity.dart';

/// Contrato usado pelas telas para carregar o catálogo de atividades.
abstract interface class ActivityRepository {
  /// Uma lista vazia significa que não há atividades cadastradas.
  /// Falhas de rede, servidor, timeout ou dados inesperados lançam
  /// [ActivityRepositoryException].
  Future<List<Activity>> fetchCurrentProject();
}

class ActivityRepositoryException implements Exception {
  const ActivityRepositoryException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => 'ActivityRepositoryException: $message ($cause)';
}
