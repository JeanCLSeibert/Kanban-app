import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../domain/backlog_item.dart';
import '../../domain/backlog_item_status.dart';

class BacklogItemCard extends StatelessWidget {
  const BacklogItemCard({super.key, required this.item, this.onConvert});

  final BacklogItem item;
  final VoidCallback? onConvert;

  String get _priorityLabel => switch (item.priority) {
    1 => 'Alta',
    2 => 'Média',
    3 => 'Baixa',
    _ => 'Não definida',
  };

  String get _statusLabel => switch (item.status) {
    BacklogItemStatus.backlog => 'Pendente',
    BacklogItemStatus.inProgress => 'Em andamento',
    BacklogItemStatus.done => 'Concluído',
  };

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.description,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              children: [
                _ItemMetadata(
                  icon: Icons.flag_outlined,
                  label: 'Prioridade $_priorityLabel',
                ),
                _ItemMetadata(icon: Icons.circle_outlined, label: _statusLabel),
              ],
            ),
            if (onConvert != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: onConvert,
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('Transformar em atividade'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ItemMetadata extends StatelessWidget {
  const _ItemMetadata({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.navy),
            const SizedBox(width: AppSpacing.xs),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
