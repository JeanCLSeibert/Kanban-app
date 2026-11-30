class NewBacklogItem {
  factory NewBacklogItem({required String description, required int priority}) {
    final normalizedDescription = description.trim();
    final descriptionLength = normalizedDescription.runes.length;

    if (descriptionLength < 10 || descriptionLength > 1000) {
      throw ArgumentError.value(
        description,
        'description',
        'Deve conter entre 10 e 1000 caracteres.',
      );
    }

    if (priority < 1 || priority > 3) {
      throw ArgumentError.value(
        priority,
        'priority',
        'Deve estar entre 1 e 3.',
      );
    }

    return NewBacklogItem._(
      description: normalizedDescription,
      priority: priority,
    );
  }

  const NewBacklogItem._({required this.description, required this.priority});

  final String description;
  final int priority;
}
