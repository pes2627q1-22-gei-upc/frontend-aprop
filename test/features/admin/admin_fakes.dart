import 'dart:async';

import 'package:aprop/features/admin/models/admin_identity.dart';
import 'package:aprop/features/admin/models/admin_moderator.dart';
import 'package:aprop/features/admin/repositories/admin_auth_repository.dart';
import 'package:aprop/features/admin/repositories/admin_access_repository.dart';

const moderatorIdentity = AdminIdentity(
  uid: 'firebase-moderator',
  email: 'mod@example.test',
);
const moderator = AdminModerator(
  id: '11111111-2222-4333-8444-555555555555',
  username: 'moderador',
  name: 'Compte de proves',
  email: 'mod@example.test',
);

Map<String, Object?> moderatorJson() => {
  'id': moderator.id,
  'username': moderator.username,
  'name': moderator.name,
  'email': moderator.email,
  'profile-picture': '',
  'account-state': 'Active',
  'is-admin': true,
};

class FakeAdminAuthRepository implements AdminAuthRepository {
  final changes = StreamController<AdminIdentity?>.broadcast(sync: true);
  AdminIdentity? identity;
  Object? loginError;
  Object? logoutError;
  Completer<void>? loginPending;
  Completer<void>? logoutPending;
  int loginCalls = 0;
  int googleCalls = 0;
  int logoutCalls = 0;
  String? submittedEmail;
  String? submittedPassword;
  bool emitOnLogin = true;
  bool googleChosen = true;

  void emit(AdminIdentity? value) {
    identity = value;
    changes.add(value);
  }

  @override
  Stream<AdminIdentity?> identityChanges() => Stream.multi((controller) {
    controller.add(identity);
    final sub = changes.stream.listen(
      controller.add,
      onError: controller.addError,
      onDone: controller.close,
    );
    controller.onCancel = sub.cancel;
  });

  @override
  Future<String?> currentIdToken() async =>
      identity == null ? null : 'test-token-${identity!.uid}';

  @override
  Future<void> signIn({required String email, required String password}) async {
    loginCalls++;
    submittedEmail = email;
    submittedPassword = password;
    await loginPending?.future;
    if (loginError case final error?) throw error;
    if (emitOnLogin) emit(moderatorIdentity);
  }

  @override
  Future<bool> signInWithGoogle() async {
    googleCalls++;
    await loginPending?.future;
    if (loginError case final error?) throw error;
    if (googleChosen && emitOnLogin) emit(moderatorIdentity);
    return googleChosen;
  }

  @override
  Future<void> signOut() async {
    logoutCalls++;
    await logoutPending?.future;
    if (logoutError case final error?) throw error;
    emit(null);
  }
}

class FakeAdminAccessRepository implements AdminAccessRepository {
  int calls = 0;
  Future<AdminModerator> Function()? response;

  @override
  Future<AdminModerator> verifyAccess() {
    calls++;
    return response?.call() ?? Future.value(moderator);
  }
}
