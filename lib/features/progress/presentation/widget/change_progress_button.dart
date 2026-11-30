import 'package:flutter/material.dart';

class ChangeProgressButton extends StatelessWidget {
  const ChangeProgressButton({
    super.key,
    required this.activityName,
    required this.isInProgress,
    required this.onPressed,
    this.isBusy = false,
  });

  final String activityName;
  final bool isInProgress;
  final VoidCallback onPressed;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final label = isInProgress
        ? 'Parar de executar $activityName'
        : 'Executar $activityName';

    return IconButton(
      tooltip: label,
      onPressed: isBusy ? null : onPressed,
      color: isInProgress ? Colors.red.shade700 : null,
      icon: isBusy
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(isInProgress ? Icons.pause : Icons.play_arrow),
    );
  }
}
