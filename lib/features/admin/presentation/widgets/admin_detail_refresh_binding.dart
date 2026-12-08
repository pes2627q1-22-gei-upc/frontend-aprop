import 'dart:async';

import 'package:flutter/foundation.dart';

/// Coalesces external invalidations until a detail finishes its current operation.
/// Reload functions are ViewModel methods that expose failures through their state.
class AdminDetailRefreshBinding {
  AdminDetailRefreshBinding({
    required this._model,
    required this._signal,
    required this._isBusy,
    required this._reload,
  }) {
    _model.addListener(_schedule);
    _signal?.addListener(_invalidate);
  }
  final Listenable _model;
  final Listenable? _signal;
  final bool Function() _isBusy;
  final Future<void> Function() _reload;
  bool _pending = false, _queued = false, _disposed = false;
  void _invalidate() {
    _pending = true;
    _schedule();
  }

  void _schedule() {
    if (_disposed || !_pending || _queued || _isBusy()) return;
    _queued = true;
    scheduleMicrotask(() {
      _queued = false;
      if (_disposed || _isBusy()) return;
      _pending = false;
      unawaited(_reload());
    });
  }

  void dispose() {
    _disposed = true;
    _model.removeListener(_schedule);
    _signal?.removeListener(_invalidate);
  }
}
