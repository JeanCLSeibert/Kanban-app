
class Profile {
  const Profile({
    this.name,
    this.project,
  });

  static const Profile empty = Profile();

  final String? name;
  final String? project;

  bool get isComplete => name != null && project != null;

  Profile copyWith({
    String? name,
    bool clearName = false,
    String? project,
    bool clearProject = false,
  }) {
    return Profile(
      name: clearName ? null : (name ?? this.name),
      project: clearProject ? null : (project ?? this.project),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Profile &&
        other.name == name &&
        other.project == project;
  }

  @override
  int get hashCode => Object.hash(
    name,
    project,
  );
}
