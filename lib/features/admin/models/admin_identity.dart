/// Firebase identity only. Being signed in does not confer moderator access.
class AdminIdentity {
  const AdminIdentity({required this.uid, required this.email});

  final String uid;
  final String email;
}
