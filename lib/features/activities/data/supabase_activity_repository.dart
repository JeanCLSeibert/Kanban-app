import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../backlog/domain/backlog_item.dart';
import '../domain/activity.dart';
import '../domain/activity_image.dart';
import '../domain/activity_image_upload.dart';
import '../domain/activity_repository.dart';
import '../domain/activity_status.dart';
import '../domain/new_activity.dart';
import 'activity_json.dart';

class SupabaseActivityRepository implements ActivityRepository {
  SupabaseActivityRepository(
    this._client, {
    this.requestTimeout = const Duration(seconds: 8),
    this.retryCount = 1,
  });

  final SupabaseClient _client;

  /// Quanto cada tentativa pode esperar.
  final Duration requestTimeout;

  /// Novas tentativas automáticas em falhas de rede, timeout ou servidor.
  final int retryCount;

  static const String _imagesBucket = 'activities';
  static const String _activitiesColumns =
      'id,name,status,planned_hours,spent_hours,priority,observation,due_date';

  @override
  Future<List<Activity>> fetchCurrentProject() {
    return _guard('carregar as atividades', () async {
      final rows = await _client
          .from('activities')
          .select(_activitiesColumns)
          .order('name', ascending: true)
          .retry(count: retryCount, requestTimeout: requestTimeout);

      return [for (final row in rows) activityFromJson(row)];
    });
  }

  @override
  Future<Activity> insert(NewActivity activity) {
    return _guard('cadastrar a atividade', () async {
      final row = await _client
          .from('activities')
          .insert(newActivityToJson(activity))
          .select(_activitiesColumns)
          .single()
          .timeout(requestTimeout);
      return activityFromJson(row);
    });
  }

  @override
  Future<Activity> promoteBacklogItem(BacklogItem item, NewActivity activity) {
    return _guard('transformar o item do backlog em atividade', () async {
      final response = await _client
          .rpc(
            'promote_backlog_item_to_activity',
            params: {
              'p_backlog_item_id': item.id,
              'p_name': activity.name,
              'p_priority': activity.priority,
              'p_planned_hours': activity.plannedHours,
              'p_observation': activity.observation,
              'p_due_date': activity.dueDate == null
                  ? null
                  : '${activity.dueDate!.year}-'
                        '${activity.dueDate!.month.toString().padLeft(2, '0')}-'
                        '${activity.dueDate!.day.toString().padLeft(2, '0')}',
            },
          )
          .timeout(requestTimeout);
      if (response is! Map) {
        throw const FormatException('Resposta de atividade inválida.');
      }
      return activityFromJson(Map<String, dynamic>.from(response));
    });
  }

  @override
  Future<Activity> completeActivity(String activityId) {
    return _guard('concluir a atividade', () async {
      final response = await _client
          .rpc('complete_activity', params: {'p_activity_id': activityId})
          .timeout(requestTimeout);
      if (response is! Map) {
        throw const FormatException('Resposta de atividade inválida.');
      }
      return activityFromJson(Map<String, dynamic>.from(response));
    });
  }

  @override
  Future<Activity> updateActivityStatus(
    String activityId,
    ActivityStatus status,
  ) {
    return _guard('alterar o status da atividade', () async {
      if (status == ActivityStatus.done) {
        throw const FormatException(
          'Atividades devem ser concluídas pela ação de conclusão.',
        );
      }

      final response = await _client
          .rpc(
            'update_activity_status',
            params: {
              'p_activity_id': activityId,
              'p_status': switch (status) {
                ActivityStatus.planned => 'planned',
                ActivityStatus.inProgress => 'in_progress',
                ActivityStatus.done => throw StateError(
                  'Status concluído não pode ser movido.',
                ),
              },
            },
          )
          .timeout(requestTimeout);
      if (response is! Map) {
        throw const FormatException('Resposta de atividade inválida.');
      }
      return activityFromJson(Map<String, dynamic>.from(response));
    });
  }

  @override
  Future<List<ActivityImage>> fetchImages(String activityId) {
    return _guard('carregar as imagens da atividade', () async {
      final rows = await _client
          .from('activity_images')
          .select('id,activity_id,storage_path,created_at')
          .eq('activity_id', activityId)
          .order('created_at')
          .retry(count: retryCount, requestTimeout: requestTimeout);

      return [
        for (final row in rows)
          _activityImageFromJson(Map<String, dynamic>.from(row)),
      ];
    });
  }

  @override
  Future<ActivityImage> addImage(String activityId, ActivityImageUpload image) {
    return _guard('enviar a imagem da atividade', () async {
      final extension = switch (image.contentType) {
        'image/jpeg' => 'jpg',
        'image/png' => 'png',
        'image/webp' => 'webp',
        _ => throw const FormatException('Formato de imagem não suportado.'),
      };
      final randomSuffix = Random.secure().nextInt(0x7fffffff);
      final fileName =
          '${DateTime.now().microsecondsSinceEpoch}_$randomSuffix.$extension';
      final storagePath = '$activityId/$fileName';

      await _client.storage
          .from(_imagesBucket)
          .uploadBinary(
            storagePath,
            image.bytes,
            fileOptions: FileOptions(
              contentType: image.contentType,
              upsert: false,
            ),
          )
          .timeout(requestTimeout);

      final Map<String, dynamic> row;
      try {
        row = Map<String, dynamic>.from(
          await _client
              .from('activity_images')
              .insert({'activity_id': activityId, 'storage_path': storagePath})
              .select('id,activity_id,storage_path,created_at')
              .single()
              .timeout(requestTimeout),
        );
      } on Object catch (error, stackTrace) {
        debugPrint(
          'A imagem foi enviada, mas não vinculada à atividade. '
          'Caminho no Storage: $storagePath. Erro: $error',
        );
        Error.throwWithStackTrace(
          ActivityRepositoryException(
            'A imagem foi enviada, mas não foi possível vinculá-la à atividade.',
            cause: error,
          ),
          stackTrace,
        );
      }
      return _activityImageFromJson(Map<String, dynamic>.from(row));
    });
  }

  ActivityImage _activityImageFromJson(Map<String, dynamic> json) {
    final storagePath = json['storage_path'] as String;
    return ActivityImage(
      id: json['id'] as String,
      activityId: json['activity_id'] as String,
      storagePath: storagePath,
      publicUrl: _client.storage.from(_imagesBucket).getPublicUrl(storagePath),
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    );
  }

  /// Toda falha vira a exceção de domínio.
  Future<T> _guard<T>(String action, Future<T> Function() run) async {
    try {
      return await run();
    } catch (error, stackTrace) {
      debugPrint('Não foi possível $action: $error');
      Error.throwWithStackTrace(
        ActivityRepositoryException('Não foi possível $action.', cause: error),
        stackTrace,
      );
    }
  }
}
