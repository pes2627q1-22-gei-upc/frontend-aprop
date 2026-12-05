enum ProfileFailure implements Exception {
  usernameInUse,

  /// The badge belongs to a level the person has not reached yet (403).
  badgeLocked,
}
