class NewActivity {
  factory NewActivity({
    required String name,
    required int priority,
    required double plannedHours,
    String? observation,
    DateTime? dueDate,
  }) {
    final normalizedName = name.trim();
    if (normalizedName.isEmpty || normalizedName.runes.length > 1000) {
      throw ArgumentError.value(
        name,
        'name',
        'Deve conter entre 1 e 1000 caracteres.',
      );
    }

    if (priority < 1 || priority > 3) {
      throw ArgumentError.value(
        priority,
        'priority',
        'Deve estar entre 1 e 3.',
      );
    }

    if (!plannedHours.isFinite ||
        plannedHours < 0 ||
        plannedHours > 999999.99) {
      throw ArgumentError.value(
        plannedHours,
        'plannedHours',
        'Deve estar entre 0 e 999999,99 horas.',
      );
    }

    final normalizedObservation = observation?.trim();
    if (normalizedObservation != null &&
        normalizedObservation.runes.length > 2000) {
      throw ArgumentError.value(
        observation,
        'observation',
        'Deve conter no máximo 2000 caracteres.',
      );
    }

    return NewActivity._(
      name: normalizedName,
      priority: priority,
      plannedHours: plannedHours,
      observation:
          normalizedObservation == null || normalizedObservation.isEmpty
          ? null
          : normalizedObservation,
      dueDate: dueDate == null
          ? null
          : DateTime(dueDate.year, dueDate.month, dueDate.day),
    );
  }

  const NewActivity._({
    required this.name,
    required this.priority,
    required this.plannedHours,
    this.observation,
    this.dueDate,
  });

  final String name;
  final int priority;
  final double plannedHours;
  final String? observation;
  final DateTime? dueDate;
}
