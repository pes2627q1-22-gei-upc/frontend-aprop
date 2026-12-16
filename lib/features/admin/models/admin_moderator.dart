/// Profile returned by the backend after authorizing an active moderator.
class AdminModerator {
  const AdminModerator({
    required this.id,
    required this.username,
    required this.name,
    required this.email,
  });

  final String id;
  final String username;
  final String name;
  final String email;

  String get displayName => name.trim().isEmpty ? username : name;
}
