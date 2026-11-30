import 'package:flutter/material.dart';
import 'package:kanban/app/theme/app_spacing.dart';

class StopExecutionChoice {
  const StopExecutionChoice({this.finishedAt});

  final DateTime? finishedAt;
}

Future<StopExecutionChoice?> showStopExecutionDialog(
  BuildContext context, {
  DateTime? startedAt,
}) {
  return showDialog<StopExecutionChoice>(
    context: context,
    builder: (_) => _StopExecutionDialog(startedAt: startedAt),
  );
}

class _StopExecutionDialog extends StatefulWidget {
  const _StopExecutionDialog({this.startedAt});

  final DateTime? startedAt;

  @override
  State<_StopExecutionDialog> createState() => _StopExecutionDialogState();
}

class _StopExecutionDialogState extends State<_StopExecutionDialog> {
  DateTime? _finishedAt;
  String? _validationError;

  Future<void> _pickFinishDateTime() async {
    final now = DateTime.now();
    final selected = _finishedAt ?? now;
    final date = await showDatePicker(
      context: context,
      initialDate: selected,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year, now.month, now.day),
    );
    if (date == null || !mounted) {
      return;
    }

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(selected),
    );
    if (time == null || !mounted) {
      return;
    }

    setState(() {
      _finishedAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
      _validationError = null;
    });
  }

  bool _isValid(DateTime value) {
    final now = DateTime.now();
    if (value.isAfter(now)) {
      _validationError = 'O horário de término não pode estar no futuro.';
      return false;
    }

    final startedAt = widget.startedAt?.toLocal();
    if (startedAt != null && value.isBefore(startedAt)) {
      _validationError =
          'O horário de término não pode ser anterior ao início.';
      return false;
    }
    return true;
  }

  void _confirm() {
    final finishedAt = _finishedAt;
    if (finishedAt != null && !_isValid(finishedAt)) {
      setState(() {});
      return;
    }

    Navigator.of(context).pop(StopExecutionChoice(finishedAt: finishedAt));
  }

  @override
  Widget build(BuildContext context) {
    final selected = _finishedAt;

    return AlertDialog(
      title: const Text('Encerrar execução'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            selected == null
                ? 'O horário atual do servidor será usado.'
                : 'Término: ${_formatDateTime(selected)}',
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: _pickFinishDateTime,
            icon: const Icon(Icons.edit_calendar_outlined),
            label: const Text('Ajustar data e hora'),
          ),
          if (_validationError case final error?) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              error,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _confirm,
          child: Text(selected == null ? 'Encerrar agora' : 'Salvar horário'),
        ),
      ],
    );
  }
}

String _formatDateTime(DateTime value) {
  final local = value.toLocal();
  String twoDigits(int number) => number.toString().padLeft(2, '0');
  return '${twoDigits(local.day)}/${twoDigits(local.month)}/${local.year} '
      '${twoDigits(local.hour)}:${twoDigits(local.minute)}';
}
