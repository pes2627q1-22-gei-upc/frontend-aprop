/// Safe, typed errors. Server messages and Firebase tokens never reach the UI.
enum AdminFailure implements Exception {
  invalidCredentials,
  invalidEmail,
  passwordRequired,
  network,
  tooManyRequests,
  popupBlocked,
  sessionExpired,
  forbidden,
  unavailable,
  invalidResponse,
  unexpected,
}
