enum AdminModerationFailure implements Exception {
  sessionExpired,
  forbidden,
  ownEvent,
  selfModeration,
  protectedModerator,
  notFound,
  conflict,
  invalidInput,
  unavailable,
  alertsUnavailable,
  invalidResponse,
  network,
  unexpected;

  bool get rejectsAccess => this == sessionExpired || this == forbidden;
}
