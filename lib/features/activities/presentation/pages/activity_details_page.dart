import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kanban/app/common/widgets/status_message.dart';
import 'package:kanban/app/theme/app_colors.dart';
import 'package:kanban/app/theme/app_spacing.dart';
import 'package:kanban/features/activities/domain/activity.dart';
import 'package:kanban/features/activities/domain/activity_image.dart';
import 'package:kanban/features/activities/domain/activity_image_upload.dart';
import 'package:kanban/features/activities/domain/activity_repository.dart';
import 'package:kanban/features/activities/domain/activity_status.dart';
import 'package:kanban/features/activities/presentation/widgets/confirm_activity_completion_dialog.dart';
import 'package:kanban/features/progress/domain/activity_execution.dart';
import 'package:kanban/features/progress/domain/repositories/progress_repository.dart';
import 'package:kanban/features/progress/presentation/progress_controller.dart';
import 'package:kanban/features/progress/presentation/toggle_activity_execution.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class ActivityDetailsPage extends StatefulWidget {
  const ActivityDetailsPage({
    super.key,
    required this.activity,
    required this.heroTag,
  });

  final Activity activity;
  final Object heroTag;

  static Route<Activity?> route({
    required Activity activity,
    required Object heroTag,
  }) {
    return MaterialPageRoute<Activity?>(
      builder: (_) => ActivityDetailsPage(activity: activity, heroTag: heroTag),
    );
  }

  @override
  State<ActivityDetailsPage> createState() => _ActivityDetailsPageState();
}

class _ActivityDetailsPageState extends State<ActivityDetailsPage> {
  late Future<List<ActivityExecution>> _executions;
  late Future<List<ActivityImage>> _images;
  Timer? _clock;
  bool _isCompleting = false;
  bool _isSelectingImage = false;
  bool _isUploadingImage = false;

  @override
  void initState() {
    super.initState();
    _reloadExecutions();
    _reloadImages();
    _clock = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted &&
          context.read<ProgressController>().isInProgress(
            widget.activity.activtyId,
          )) {
        setState(() {});
      }
    });
  }

  void _reloadExecutions() {
    _executions = context.read<ProgressController>().fetchExecutions(
      widget.activity.activtyId,
    );
  }

  void _reloadImages() {
    _images = context.read<ActivityRepository>().fetchImages(
      widget.activity.activtyId,
    );
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  Future<void> _toggleExecution() async {
    try {
      final changed = await toggleActivityExecution(context, widget.activity);
      if (changed != null && mounted) {
        setState(_reloadExecutions);
      }
    } on ProgressRepositoryException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(error.message)));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Não foi possível registrar a execução.'),
            ),
          );
      }
      debugPrint('Falha ao alterar execução da atividade: $error');
    }
  }

  Future<void> _completeActivity() async {
    if (_isCompleting) {
      return;
    }

    setState(() => _isCompleting = true);
    try {
      final confirmed = await confirmActivityCompletion(
        context,
        widget.activity.name,
      );
      if (!confirmed || !mounted) {
        return;
      }

      final controller = context.read<ProgressController>();
      if (controller.isInProgress(widget.activity.activtyId)) {
        final stopped = await toggleActivityExecution(context, widget.activity);
        if (!mounted || stopped != false) {
          return;
        }
      }

      final completed = await context
          .read<ActivityRepository>()
          .completeActivity(widget.activity.activtyId);
      if (mounted) {
        Navigator.of(context).pop(completed);
      }
    } on ActivityRepositoryException catch (error) {
      _showError(error.message);
    } on ProgressRepositoryException catch (error) {
      _showError(error.message);
    } catch (error) {
      debugPrint('Falha ao concluir atividade: $error');
      _showError('Não foi possível concluir a atividade.');
    } finally {
      if (mounted) {
        setState(() => _isCompleting = false);
      }
    }
  }

  void _showError(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _addImage() async {
    if (_isSelectingImage || _isUploadingImage) {
      return;
    }

    setState(() => _isSelectingImage = true);
    try {
      final selected = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 80,
      );
      if (selected == null || !mounted) {
        return;
      }

      final contentType = _imageContentType(selected.name);
      final bytes = await selected.readAsBytes();
      if (!mounted) {
        return;
      }
      final image = ActivityImageUpload(
        bytes: bytes,
        fileName: selected.name,
        contentType: contentType,
      );

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Adicionar imagem à atividade?'),
          content: SizedBox(
            width: 420,
            height: 320,
            child: Image.memory(
              bytes,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Center(
                child: Icon(Icons.broken_image_outlined, size: 40),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Enviar imagem'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) {
        return;
      }

      setState(() {
        _isSelectingImage = false;
        _isUploadingImage = true;
      });
      await context.read<ActivityRepository>().addImage(
        widget.activity.activtyId,
        image,
      );
      if (mounted) {
        setState(_reloadImages);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text('Imagem adicionada.')));
      }
    } on ActivityRepositoryException catch (error) {
      _showError(error.message);
    } on ArgumentError catch (error) {
      _showError(error.message?.toString() ?? 'Imagem inválida.');
    } catch (error) {
      debugPrint('Falha ao adicionar imagem à atividade: $error');
      _showError('Não foi possível adicionar a imagem.');
    } finally {
      if (mounted) {
        setState(() {
          _isSelectingImage = false;
          _isUploadingImage = false;
        });
      }
    }
  }

  String _imageContentType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    return switch (extension) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => throw ArgumentError.value(
        fileName,
        'fileName',
        'Selecione uma imagem JPEG, PNG ou WebP.',
      ),
    };
  }

  void _openGallery(List<ActivityImage> images, int initialIndex) {
    showDialog<void>(
      context: context,
      builder: (_) => _ActivityImageGallery(
        images: images,
        initialIndex: initialIndex,
        activityName: widget.activity.name,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ProgressController>();
    final activity = widget.activity;
    final running = controller.isInProgress(activity.activtyId);
    final priorityLabel = switch (activity.priority) {
      1 => 'Alta',
      2 => 'Média',
      3 => 'Baixa',
      _ => 'Não definida',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Detalhe da atividade')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Hero(
                          tag: widget.heroTag,
                          child: Material(
                            type: MaterialType.transparency,
                            child: Text(
                              activity.name,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    color: AppColors.navy,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'Status: ${running ? ActivityStatus.inProgress.label : activity.status.label}',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Tempo registrado: '
                          '${controller.spentHoursFor(activity).toStringAsFixed(2)} h',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        Text(
                          'Estimativa: ${activity.plannedHours.toStringAsFixed(1)} h',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          'Prioridade: $priorityLabel',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        if (activity.observation case final observation?)
                          if (observation.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Observação',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(observation),
                          ],
                        if (activity.dueDate case final dueDate?) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Prazo: ${_formatDate(dueDate)}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Galeria de imagens',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _isSelectingImage || _isUploadingImage
                          ? null
                          : _addImage,
                      icon: _isSelectingImage || _isUploadingImage
                          ? const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.add_photo_alternate_outlined),
                      label: Text(
                        _isUploadingImage
                            ? 'Enviando'
                            : _isSelectingImage
                            ? 'Preparando'
                            : 'Adicionar imagem',
                      ),
                    ),
                  ],
                ),
                FutureBuilder<List<ActivityImage>>(
                  future: _images,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const SizedBox(
                        height: 96,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    if (snapshot.hasError) {
                      return StatusMessage(
                        icon: Icons.cloud_off_outlined,
                        message: 'Não foi possível carregar as imagens.',
                        actionLabel: 'Tentar novamente',
                        onAction: () => setState(_reloadImages),
                      );
                    }

                    final images = snapshot.data ?? const [];
                    if (images.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                        child: Text('Esta atividade ainda não possui imagens.'),
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _ActivityImageCover(
                          image: images.first,
                          activityName: activity.name,
                          onTap: () => _openGallery(images, 0),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        SizedBox(
                          height: 116,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: images.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: AppSpacing.sm),
                            itemBuilder: (context, index) {
                              return _ActivityImageThumbnail(
                                image: images[index],
                                activityName: activity.name,
                                onTap: () => _openGallery(images, index),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                if (activity.status != ActivityStatus.done)
                  FilledButton.icon(
                    onPressed:
                        _isCompleting || controller.isBusy(activity.activtyId)
                        ? null
                        : _completeActivity,
                    icon: _isCompleting
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: const Text('Concluir atividade'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                if (activity.status != ActivityStatus.done)
                  const SizedBox(height: AppSpacing.sm),
                if (running || activity.status != ActivityStatus.done)
                  FilledButton.icon(
                    onPressed:
                        _isCompleting || controller.isBusy(activity.activtyId)
                        ? null
                        : _toggleExecution,
                    icon: controller.isBusy(activity.activtyId)
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(running ? Icons.stop : Icons.play_arrow),
                    label: Text(
                      running ? 'Encerrar execução' : 'Iniciar execução',
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Histórico de execuções',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: AppSpacing.sm),
                FutureBuilder<List<ActivityExecution>>(
                  future: _executions,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(AppSpacing.lg),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    if (snapshot.hasError) {
                      return StatusMessage(
                        icon: Icons.cloud_off_outlined,
                        message: 'Não foi possível carregar o histórico de execução.',
                        actionLabel: 'Tentar novamente',
                        onAction: () => setState(_reloadExecutions),
                      );
                    }

                    final executions = snapshot.data ?? const [];
                    if (executions.isEmpty) {
                      return const StatusMessage(
                        icon: Icons.history,
                        message: 'Esta atividade ainda não possui execuções.',
                      );
                    }

                    return Column(
                      children: [
                        for (final execution in executions)
                          _ExecutionCard(execution: execution),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityImageCover extends StatelessWidget {
  const _ActivityImageCover({
    required this.image,
    required this.activityName,
    required this.onTap,
  });

  final ActivityImage image;
  final String activityName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Material(
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 220,
            child: _ActivityImageContent(
              image: image,
              activityName: activityName,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityImageThumbnail extends StatelessWidget {
  const _ActivityImageThumbnail({
    required this.image,
    required this.activityName,
    required this.onTap,
  });

  final ActivityImage image;
  final String activityName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 144,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Material(
          child: InkWell(
            onTap: onTap,
            child: _ActivityImageContent(
              image: image,
              activityName: activityName,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityImageGallery extends StatefulWidget {
  const _ActivityImageGallery({
    required this.images,
    required this.initialIndex,
    required this.activityName,
  });

  final List<ActivityImage> images;
  final int initialIndex;
  final String activityName;

  @override
  State<_ActivityImageGallery> createState() => _ActivityImageGalleryState();
}

class _ActivityImageGalleryState extends State<_ActivityImageGallery> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: const Text('Galeria'),
        ),
        body: PageView.builder(
          controller: _pageController,
          itemCount: widget.images.length,
          itemBuilder: (context, index) => Center(
            child: InteractiveViewer(
              child: _ActivityImageContent(
                image: widget.images[index],
                activityName: widget.activityName,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityImageContent extends StatelessWidget {
  const _ActivityImageContent({
    required this.image,
    required this.activityName,
    required this.fit,
  });

  final ActivityImage image;
  final String activityName;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final previewBytes = image.previewBytes;
    if (previewBytes != null) {
      return Image.memory(
        previewBytes,
        fit: fit,
        semanticLabel: 'Imagem da atividade $activityName',
        errorBuilder: (_, _, _) => _imageError(),
      );
    }

    return Image.network(
      image.publicUrl,
      fit: fit,
      semanticLabel: 'Imagem da atividade $activityName',
      loadingBuilder: (context, child, progress) {
        if (progress == null) {
          return child;
        }
        return const Center(child: CircularProgressIndicator());
      },
      errorBuilder: (_, _, _) => _imageError(),
    );
  }

  Widget _imageError() {
    return const ColoredBox(
      color: Color(0xFFEAEAEA),
      child: Center(child: Icon(Icons.broken_image_outlined, size: 40)),
    );
  }
}

class _ExecutionCard extends StatelessWidget {
  const _ExecutionCard({required this.execution});

  final ActivityExecution execution;

  @override
  Widget build(BuildContext context) {
    final end = execution.finishedAt;
    final duration = execution.duration;

    return Card(
      child: ListTile(
        leading: Icon(
          end == null ? Icons.timer_outlined : Icons.check_circle_outline,
          color: AppColors.navy,
        ),
        title: Text(
          '${_formatDateTime(execution.startedAt)} – '
          '${end == null ? 'Em andamento' : _formatDateTime(end)}',
        ),
        subtitle: Text(
          end == null
              ? 'Em andamento · ${_formatDuration(duration)}'
              : 'Duração: ${_formatDuration(duration)}',
        ),
      ),
    );
  }
}

String _formatDateTime(DateTime value) {
  final local = value.toLocal();
  String twoDigits(int number) => number.toString().padLeft(2, '0');
  return '${twoDigits(local.day)}/${twoDigits(local.month)}/${local.year} '
      '${twoDigits(local.hour)}:${twoDigits(local.minute)}';
}

String _formatDate(DateTime value) {
  final local = value.toLocal();
  String twoDigits(int number) => number.toString().padLeft(2, '0');
  return '${twoDigits(local.day)}/${twoDigits(local.month)}/${local.year}';
}

String _formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  if (hours == 0) {
    return '$minutes min';
  }
  return '$hours h ${minutes.toString().padLeft(2, '0')} min';
}
