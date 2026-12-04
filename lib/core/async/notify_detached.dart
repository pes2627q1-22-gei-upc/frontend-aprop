import 'dart:async';

/// Starts [notify] without waiting for it and without letting it change the
/// outcome of the action that already succeeded: errors are swallowed.
void notifyDetached(Future<void> Function()? notify) {
  if (notify == null) return;
  unawaited(
    Future<void>.sync(notify)
        .then<void>((_) {}, onError: (Object _, StackTrace _) {}),
  );
}
