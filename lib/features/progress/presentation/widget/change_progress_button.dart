import 'package:flutter/material.dart';

class ChangeProgressButton extends StatelessWidget {
  const ChangeProgressButton({
    super.key,
    required this.activityName,
    required this.isInProgress,
    required this.onPressed,
  });

  final String activityName;
  final bool isInProgress;
  final VoidCallback onPressed;
  
  @override
  Widget build(BuildContext context) {
    final label = isInProgress
    ? 'Parar de executar $activityName'
    : 'Executar $activityName';

    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      color: isInProgress ? Colors.red.shade700 : null,
      icon: Icon(isInProgress ? Icons.pause : Icons.play_arrow),
    );
  }
}