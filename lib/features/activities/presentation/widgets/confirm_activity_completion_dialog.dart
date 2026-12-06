import 'package:flutter/material.dart';

Future<bool> confirmActivityCompletion(
  BuildContext context,
  String activityName,
) async {
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Concluir atividade?'),
          content: Text(
            '“$activityName” será movida para Feito e não poderá mais ser movida.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Concluir'),
            ),
          ],
        ),
      ) ??
      false;
}
