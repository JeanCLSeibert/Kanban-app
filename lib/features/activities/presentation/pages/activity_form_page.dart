import 'package:flutter/material.dart';
import 'package:kanban/app/theme/app_spacing.dart';
import 'package:kanban/features/activities/domain/activity.dart';
import 'package:kanban/features/activities/domain/activity_repository.dart';
import 'package:kanban/features/activities/domain/new_activity.dart';
import 'package:kanban/features/backlog/domain/backlog_item.dart';
import 'package:provider/provider.dart';

class ActivityFormPage extends StatefulWidget {
  const ActivityFormPage({super.key, this.backlogItem});

  final BacklogItem? backlogItem;

  static Route<Activity?> route({BacklogItem? backlogItem}) {
    return MaterialPageRoute<Activity?>(
      builder: (_) => ActivityFormPage(backlogItem: backlogItem),
    );
  }

  @override
  State<ActivityFormPage> createState() => _ActivityFormPageState();
}

class _ActivityFormPageState extends State<ActivityFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _plannedHoursController = TextEditingController(text: '0');
  final _observationController = TextEditingController();
  late int _priority;
  DateTime? _dueDate;
  bool _isSubmitting = false;

  bool get _isPromoting => widget.backlogItem != null;

  @override
  void initState() {
    super.initState();
    final backlogItem = widget.backlogItem;
    _nameController.text = backlogItem?.description ?? '';
    _priority = backlogItem?.priority ?? 2;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _plannedHoursController.dispose();
    _observationController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty || name.runes.length > 1000) {
      return 'Informe um nome com até 1000 caracteres.';
    }
    return null;
  }

  double? _plannedHours() {
    final value = _plannedHoursController.text.trim().replaceAll(',', '.');
    return double.tryParse(value);
  }

  String? _validatePlannedHours(String? value) {
    final hours = _plannedHours();
    if (hours == null || !hours.isFinite || hours < 0 || hours > 999999.99) {
      return 'Informe um valor entre 0 e 999999,99 horas.';
    }
    return null;
  }

  Future<void> _selectDueDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      helpText: 'Selecione o prazo',
    );
    if (selectedDate != null && mounted) {
      setState(() {
        _dueDate = DateTime(
          selectedDate.year,
          selectedDate.month,
          selectedDate.day,
        );
      });
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) {
      return;
    }

    final newActivity = NewActivity(
      name: _nameController.text,
      priority: _priority,
      plannedHours: _plannedHours()!,
      observation: _observationController.text,
      dueDate: _dueDate,
    );
    final repository = context.read<ActivityRepository>();
    setState(() => _isSubmitting = true);

    try {
      final item = widget.backlogItem;
      final activity = item == null
          ? await repository.insert(newActivity)
          : await repository.promoteBacklogItem(item, newActivity);
      if (mounted) {
        Navigator.of(context).pop(activity);
      }
    } on ActivityRepositoryException catch (error) {
      _showError(error.message);
    } catch (error) {
      debugPrint('Falha ao cadastrar atividade: $error');
      _showError('Não foi possível cadastrar a atividade. Tente novamente.');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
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

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isPromoting ? 'Transformar em atividade' : 'Nova atividade',
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          bottomInset + AppSpacing.lg,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isPromoting
                    ? 'Revise os dados do backlog e defina a estimativa.'
                    : 'Cadastre uma atividade para o projeto.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _nameController,
                enabled: !_isSubmitting,
                autofocus: !_isPromoting,
                maxLength: 1000,
                minLines: 1,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Nome da atividade',
                  border: OutlineInputBorder(),
                ),
                validator: _validateName,
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<int>(
                initialValue: _priority,
                decoration: const InputDecoration(
                  labelText: 'Prioridade',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('Alta')),
                  DropdownMenuItem(value: 2, child: Text('Média')),
                  DropdownMenuItem(value: 3, child: Text('Baixa')),
                ],
                onChanged: _isSubmitting
                    ? null
                    : (priority) {
                        if (priority != null) {
                          setState(() => _priority = priority);
                        }
                      },
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _plannedHoursController,
                enabled: !_isSubmitting,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Horas planejadas',
                  helperText: 'Aceita ponto ou vírgula decimal.',
                  border: OutlineInputBorder(),
                ),
                validator: _validatePlannedHours,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _observationController,
                enabled: !_isSubmitting,
                maxLength: 2000,
                minLines: 2,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Observação (opcional)',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.sm,
                children: [
                  OutlinedButton.icon(
                    onPressed: _isSubmitting ? null : _selectDueDate,
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(
                      _dueDate == null
                          ? 'Definir prazo (opcional)'
                          : 'Prazo: ${_formatDate(_dueDate!)}',
                    ),
                  ),
                  if (_dueDate != null)
                    IconButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => setState(() => _dueDate = null),
                      tooltip: 'Remover prazo',
                      icon: const Icon(Icons.clear),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: _isSubmitting ? null : _submit,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: _isSubmitting
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          semanticsLabel: 'Salvando',
                        ),
                      )
                    : Text(
                        _isPromoting
                            ? 'Transformar em atividade'
                            : 'Cadastrar atividade',
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatDate(DateTime value) {
  final day = value.day.toString().padLeft(2, '0');
  final month = value.month.toString().padLeft(2, '0');
  return '$day/$month/${value.year}';
}
