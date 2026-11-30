import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../domain/backlog_repository.dart';
import '../../domain/new_backlog_item.dart';

class BacklogFormPage extends StatefulWidget {
  const BacklogFormPage({super.key});

  static Route<bool> route() {
    return MaterialPageRoute<bool>(builder: (_) => const BacklogFormPage());
  }

  @override
  State<BacklogFormPage> createState() => _BacklogFormPageState();
}

class _BacklogFormPageState extends State<BacklogFormPage> {
  final _formKey = GlobalKey<FormState>();
  int _priority = 2;
  bool _isSubmitting = false;

  Future<void> _submit() async {
    if (_isSubmitting) {
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final description = _descriptionController.text;
    final item = NewBacklogItem(description: description, priority: _priority);
    final repository = context.read<BacklogRepository>();
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _isSubmitting = true);
    try {
      await repository.insert(item);
    } on BacklogRepositoryException {
      if (!mounted) {
        return;
      }
      setState(() => _isSubmitting = false);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text(
              'Não foi possível cadastrar. Verifique a conexão e tente novamente.',
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      return;
    }

    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  final TextEditingController _descriptionController = TextEditingController();

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  String? _validateDescription(String? value) {
    final description = value?.trim() ?? '';
    final length = description.runes.length;
    if (length < 10 || length > 1000) {
      return 'Informe entre 10 e 1000 caracteres.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Scaffold(
      appBar: AppBar(title: const Text('Novo item do backlog')),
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
                'Descreva uma melhoria ou tarefa para o projeto.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _descriptionController,
                autofocus: true,
                minLines: 4,
                maxLines: 8,
                maxLength: 1000,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  labelText: 'Descrição',
                  hintText: 'O que precisa ser feito?',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: _validateDescription,
              ),
              const SizedBox(height: AppSpacing.md),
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
                          semanticsLabel: 'Enviando',
                        ),
                      )
                    : const Text('Cadastrar item'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
