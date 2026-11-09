import '../domain/entities/profile.dart';

// Chaves em snake_case: os mesmos nomes servirão de colunas no banco.
extension ProfileJson on Profile {
  Map<String, Object?> toJson() => {
    'name': name,
    'project': project,
  };
}

Profile profileFromJson(Map<String, Object?> json) {
  return Profile(
    name: switch (json['name']) {
      final String name when name.trim().isNotEmpty => name,
      _ => null,
    },
    project: switch (json['project']) {
      final String project when project.trim().isNotEmpty => project,
      _ => null,
    },
  );
}
