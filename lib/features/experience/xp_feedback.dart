import 'dart:async';

import 'package:flutter/foundation.dart';

import '../auth/models/app_user.dart';
import '../profile/models/user_profile.dart';
import '../profile/repositories/profile_repository.dart';
import 'models/xp_gain.dart';

/// Remembers the signed-in profile's XP and, after a participation action,
/// reads `GET /users/me` again. A gain is published only when experience
/// increased. Failures are swallowed so the action that just succeeded
/// is never rolled back or reported as failed.
class XpFeedback extends ChangeNotifier {
  XpFeedback({required this._profiles});

  final ProfileRepository _profiles;
  ProfileProgress? _snapshot;
  String? _userId;
  int _epoch = 0;
  Future<void>? _baseline;
  Future<void> _tail = Future<void>.value();
  bool _disposed = false;

  XpGain? _pending;
  int _revision = 0;

  /// Latest gain. Stays until the next one replaces it; listeners use
  /// [revision] so they show each gain once.
  XpGain? get pending => _pending;
  int get revision => _revision;

  @override
  void dispose() {
    _disposed = true;
    _epoch++;
    super.dispose();
  }

  void bindAccount(String? userId) {
    if (_disposed || _userId == userId) return;
    _epoch++;
    _userId = userId;
    _snapshot = null;
    _baseline = null;
    _tail = Future<void>.value();
    if (_pending != null) {
      _pending = null;
      _revision++;
      notifyListeners();
    }
  }

  /// A profile read that is not itself an award (opening the profile).
  /// A lower total is ignored so a slow response cannot erase a gain.
  void remember(UserProfile profile) {
    if (_disposed) return;
    if (_userId != null && profile.userId != _userId) return;
    _userId ??= profile.userId;
    final current = _snapshot;
    if (current != null && profile.progress.experience < current.experience) {
      return;
    }
    _snapshot = profile.progress;
  }

  /// Reads the profile once so the next action has something to compare.
  Future<void> ensureBaseline(AppUser user) {
    if (_disposed) return Future<void>.value();
    if (_userId != user.id) bindAccount(user.id);
    if (_snapshot != null) return Future<void>.value();
    final existing = _baseline;
    if (existing != null) return existing;
    final epoch = _epoch;
    final future = _readBaseline(user, epoch);
    _baseline = future;
    return future.whenComplete(() {
      if (identical(_baseline, future)) _baseline = null;
    });
  }

  Future<void> _readBaseline(AppUser user, int epoch) async {
    try {
      final profile = await _profiles.getProfile(user);
      if (_disposed || epoch != _epoch || profile.userId != user.id) return;
      _snapshot ??= profile.progress;
    } catch (_) {
      // The action can still succeed; a later read may establish the baseline.
    }
  }

  /// Refreshes the own profile after a confirmed participation action.
  Future<void> afterAction(AppUser user) {
    if (_disposed) return Future<void>.value();
    if (_userId != user.id) bindAccount(user.id);
    final epoch = _epoch;
    final run = _tail.then((_) => _afterAction(user, epoch));
    _tail = run.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return run;
  }

  Future<void> _afterAction(AppUser user, int epoch) async {
    if (_disposed || epoch != _epoch) return;
    final baseline = _baseline;
    if (_snapshot == null && baseline != null) await baseline;
    if (_disposed || epoch != _epoch) return;
    final previous = _snapshot;
    try {
      final profile = await _profiles.getProfile(user);
      if (_disposed || epoch != _epoch || profile.userId != user.id) return;
      final next = profile.progress;
      if (previous == null) {
        _snapshot ??= next;
        return;
      }
      final gain = xpGainBetween(previous, next);
      final current = _snapshot;
      if (current == null || next.experience >= current.experience) {
        _snapshot = next;
      }
      if (gain == null) return;
      _pending = gain;
      _revision++;
      notifyListeners();
    } catch (_) {
      // Keep the previous snapshot so a later success can still be compared.
    }
  }
}

/// Starts [notify] without letting it change the outcome of the action.
void reportExperienceAward(Future<void> Function()? notify) {
  if (notify == null) return;
  unawaited(
    Future<void>.sync(notify)
        .then<void>((_) {}, onError: (Object _, StackTrace _) {}),
  );
}
