import 'dart:async';

import '../../../core/network/api_client.dart';
import '../models/activity.dart';
import '../repositories/enrollment_repository.dart';
import 'activity_json_mapper.dart';

/// Implementació d'[EnrollmentRepository] connectada al backend de Render
/// (`/events/{id}/signup` i `/users/{userId}/events`).
class HttpEnrollmentRepository
    implements EnrollmentRepository, EnrolledActivitiesCache {
  HttpEnrollmentRepository({
    required this.apiClient,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const Duration _syncFreshness = Duration(seconds: 30);

  final ApiClient apiClient;
  final DateTime Function() _clock;
  final Map<String, Set<String>> _enrolledByUser = {};
  final Map<String, Map<String, Activity>> _activitiesByUser = {};
  final Map<String, DateTime> _syncedAtByUser = {};
  final Map<String, String?> _syncedLanguageByUser = {};
  final Map<String, Object?> _syncedScopeByUser = {};
  final Map<String, _UserEventsFlight> _inFlightUserEvents = {};
  final StreamController<String> _changes = StreamController.broadcast();
  bool _isDisposed = false;

  Set<String> _snapshot(String userId) =>
      Set.unmodifiable(_enrolledByUser[userId] ?? const <String>{});

  bool _isFresh(String userId) {
    final syncedAt = _syncedAtByUser[userId];
    if (syncedAt == null || !_enrolledByUser.containsKey(userId)) return false;
    if (_syncedLanguageByUser[userId] != apiClient.language?.call()) {
      return false;
    }
    if (!identical(
      _syncedScopeByUser[userId],
      apiClient.sessionScope?.call(),
    )) {
      return false;
    }
    return _clock().difference(syncedAt) < _syncFreshness;
  }

  @override
  Activity? cachedEnrolledActivity(String userId, String activityId) {
    if (_syncedLanguageByUser[userId] != apiClient.language?.call()) {
      return null;
    }
    if (!identical(
      _syncedScopeByUser[userId],
      apiClient.sessionScope?.call(),
    )) {
      return null;
    }
    return _activitiesByUser[userId]?[activityId];
  }

  @override
  Stream<Set<String>> watchEnrolledActivityIds(String userId) {
    late final StreamController<Set<String>> controller;
    StreamSubscription<String>? subscription;

    // Cada subscripció ha de rebre almenys un valor, encara que una altra
    // n'hagi demanat el mateix alhora (Inici i l'Agenda en obrir l'app).
    var delivered = false;
    void deliver() {
      if (controller.isClosed) return;
      delivered = true;
      controller.add(_snapshot(userId));
    }

    controller = StreamController<Set<String>>(
      onListen: () {
        if (_isDisposed) {
          controller.addError(StateError('Enrollment repository is closed.'));
          controller.close();
          return;
        }
        subscription = _changes.stream.listen(
          (changedUserId) {
            if (changedUserId == userId) deliver();
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!controller.isClosed) controller.addError(error, stackTrace);
          },
          onDone: controller.close,
        );

        final fresh = _isFresh(userId);
        if (_enrolledByUser.containsKey(userId) &&
            identical(
              _syncedScopeByUser[userId],
              apiClient.sessionScope?.call(),
            )) {
          deliver();
        }
        if (fresh) return;

        unawaited(
          _fetchInitialEnrollments(
            userId,
            controller,
            deliverIfPending: () {
              if (!delivered) deliver();
            },
          ),
        );
      },
      onCancel: () => subscription?.cancel(),
    );

    return controller.stream;
  }

  /// Si la resposta canvia les inscripcions conegudes, avisa totes les
  /// subscripcions; si no, només la que encara no n'ha rebut cap
  /// ([deliverIfPending]). Deduplica peticions concurrents per al mateix usuari.
  Future<void> _fetchInitialEnrollments(
    String userId,
    StreamController<Set<String>> controller, {
    required void Function() deliverIfPending,
  }) async {
    final language = apiClient.language?.call();
    final scope = apiClient.sessionScope?.call();
    final inFlight = _inFlightUserEvents[userId];
    final Future<List<Activity>> future;
    if (inFlight != null &&
        inFlight.language == language &&
        identical(inFlight.scope, scope)) {
      future = inFlight.future;
    } else {
      future = getUserEvents(userId);
      _inFlightUserEvents[userId] = _UserEventsFlight(
        language: language,
        scope: scope,
        future: future,
      );
    }
    try {
      final events = await future;
      if (_isDisposed || controller.isClosed) return;
      if (!identical(scope, apiClient.sessionScope?.call())) return;
      // A newer request (for example after a language change) owns the cache.
      final currentFlight = _inFlightUserEvents[userId];
      if (currentFlight != null && !identical(currentFlight.future, future)) {
        deliverIfPending();
        return;
      }
      final fetchedIds = <String>{for (final e in events) e.id};
      final existing = _enrolledByUser[userId];
      _enrolledByUser[userId] = fetchedIds;
      _activitiesByUser[userId] = {for (final e in events) e.id: e};
      _syncedAtByUser[userId] = _clock();
      _syncedLanguageByUser[userId] = language;
      _syncedScopeByUser[userId] = scope;
      if (existing == null || !_sameSet(existing, fetchedIds)) {
        _changes.add(userId);
      } else {
        deliverIfPending();
      }
    } catch (error, stackTrace) {
      if (_isDisposed || controller.isClosed) return;
      if (!_enrolledByUser.containsKey(userId)) {
        controller.addError(error, stackTrace);
      }
    } finally {
      if (identical(_inFlightUserEvents[userId]?.future, future)) {
        _inFlightUserEvents.remove(userId);
      }
    }
  }

  bool _sameSet(Set<String> a, Set<String> b) =>
      a.length == b.length && a.containsAll(b);

  @override
  Future<void> enroll({
    required String userId,
    required String activityId,
  }) async {
    if (_isDisposed) throw StateError('Enrollment repository is closed.');
    if (userId.isEmpty) throw ArgumentError.value(userId, 'userId');

    try {
      await apiClient.postJson('events/$activityId/signup');
    } on ApiException catch (error) {
      // 400 «event has been canceled»: the server refuses cancelled
      // activities (#320). Other 400s stay generic errors.
      if (error.statusCode == 400 &&
          error.message.toLowerCase().contains('cancel')) {
        // The current API uses the same refusal for Cancelled and Withdrawn.
        // Read the existing detail contract before deciding which state to show.
        // If that read fails, keep the original error instead of guessing.
        Activity? activity;
        try {
          final decoded = await apiClient.getJson('events/$activityId');
          if (decoded is Map<String, Object?>) {
            activity = activityFromJson(decoded);
          }
        } on ApiException {
          throw error;
        } on FormatException {
          throw error;
        }
        if (activity?.isWithdrawn == true) {
          throw const ActivityWithdrawnFailure();
        }
        if (activity?.isCancelled == true) {
          throw const ActivityCancelledFailure();
        }
        rethrow;
      }
      rethrow;
    }
    if (_isDisposed) throw StateError('Enrollment repository is closed.');

    final ids = _enrolledByUser.putIfAbsent(userId, () => <String>{});
    if (ids.add(activityId)) {
      _changes.add(userId);
    }
  }

  @override
  Future<void> unenroll({
    required String userId,
    required String activityId,
  }) async {
    if (_isDisposed) throw StateError('Enrollment repository is closed.');
    if (userId.isEmpty) throw ArgumentError.value(userId, 'userId');

    await apiClient.deleteJson('events/$activityId/signup');
    if (_isDisposed) throw StateError('Enrollment repository is closed.');

    final removed = _enrolledByUser[userId]?.remove(activityId) ?? false;
    _activitiesByUser[userId]?.remove(activityId);
    if (removed) {
      _changes.add(userId);
    }
  }

  /// Consulta l'estat d'inscripció i el total d'assistents (`GET /events/{id}/signup`).
  Future<({bool isEnrolled, int enrolledCount})> getEnrollmentStatus(
    String activityId,
  ) async {
    final decoded = await apiClient.getJson('events/$activityId/signup');
    if (decoded is! Map<String, Object?>) {
      throw ApiException('Resposta invàlida en consultar la inscripció.');
    }
    return (
      isEnrolled: decoded['is-enrolled'] as bool? ?? false,
      enrolledCount: (decoded['enrolled-count'] as num?)?.toInt() ?? 0,
    );
  }

  /// Obté l'agenda d'esdeveniments als quals l'usuari està inscrit (`GET /users/{userId}/events`).
  /// [userId] és l'UUID de l'usuari al backend (`AppUser.serverId`).
  Future<List<Activity>> getUserEvents(
    String userId, {
    String? from,
    String? to,
  }) async {
    final query = <String, String>{
      if (from != null && from.isNotEmpty) 'from': from,
      if (to != null && to.isNotEmpty) 'to': to,
    };
    final decoded = await apiClient.getJson(
      'users/$userId/events',
      queryParameters: query.isEmpty ? null : query,
    );
    if (decoded is! List<Object?>) return const [];
    return [
      for (final item in decoded)
        if (item is Map<String, Object?>) activityFromJson(item),
    ];
  }

  Future<void> dispose() async {
    if (_isDisposed) return;
    _isDisposed = true;
    await _changes.close();
  }
}

class _UserEventsFlight {
  const _UserEventsFlight({
    required this.language,
    required this.scope,
    required this.future,
  });

  final String? language;
  final Object? scope;
  final Future<List<Activity>> future;
}
