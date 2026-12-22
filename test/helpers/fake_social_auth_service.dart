import 'dart:collection';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';

/// A scriptable [SocialAuthService] for tests (spec 009 T009), so no test
/// loads the Firebase or Google plugins.
///
/// Queue one result per `signIn` call with [queue]; a call with nothing queued
/// throws a [StateError], so a test that forgot to script a call fails
/// loudly. Every call is recorded in [callLog], which a test can share with
/// other fakes to check the order across them.
class FakeSocialAuthService implements SocialAuthService {
  /// Creates the fake.
  ///
  /// [callLog] is shared when given, so one list can order the calls of
  /// several fakes; otherwise the fake keeps its own.
  FakeSocialAuthService({
    List<String>? callLog,
    this.available = const [SocialProvider.google, SocialProvider.apple],
  }) : callLog = callLog ?? <String>[];

  /// What [available] returns. Settable, to play Android or iPhone.
  @override
  List<SocialProvider> available;

  /// What [revokeApple] returns. Settable, to play a failed withdrawal.
  bool revokeResult = true;

  /// What [deleteSignedInUser] returns. Settable, to play a failed deletion.
  bool deleteUserResult = true;

  /// Held by `signIn` before it answers, to test the "waiting" state. Null
  /// means it answers at once.
  Future<void>? gate;

  /// Every call in order: `signIn:google.com`, `signIn:apple.com`,
  /// `revokeApple`, `deleteSignedInUser` and `signOut`. The Apple code is left
  /// out: tests read it from [revokedCodes].
  final List<String> callLog;

  /// The providers `signIn` was called with, in order.
  final List<SocialProvider> signInCalls = [];

  /// The codes `revokeApple` was called with, in order.
  final List<String> revokedCodes = [];

  /// How many times `deleteSignedInUser` was called.
  int deleteUserCalls = 0;

  /// How many times `signOut` was called.
  int signOutCalls = 0;

  final Queue<SocialSignInResult> _results = Queue();

  /// Queues the answer of the next unanswered `signIn` call.
  void queue(SocialSignInResult result) => _results.add(result);

  /// Queues a [SocialSignedIn] with the given values.
  void queueSignedIn({
    SocialProvider provider = SocialProvider.google,
    String idToken = 'fake-id-token',
    ProviderHints hints = const ProviderHints(),
    String? appleAuthorizationCode,
  }) => queue(
    SocialSignedIn(
      provider: provider,
      idToken: idToken,
      hints: hints,
      appleAuthorizationCode: appleAuthorizationCode,
    ),
  );

  /// Queues a [SocialCancelled].
  void queueCancelled() => queue(const SocialCancelled());

  /// Queues a [SocialFailed] with [reason].
  void queueFailed(SocialFailureReason reason) => queue(SocialFailed(reason));

  /// How many queued results are still waiting for a `signIn` call.
  int get pendingResults => _results.length;

  @override
  Future<SocialSignInResult> signIn(SocialProvider provider) async {
    signInCalls.add(provider);
    callLog.add('signIn:${provider.id}');
    final wait = gate;
    if (wait != null) await wait;
    if (_results.isEmpty) {
      throw StateError('FakeSocialAuthService: no result queued for signIn');
    }
    return _results.removeFirst();
  }

  @override
  Future<bool> revokeApple(String authorizationCode) async {
    revokedCodes.add(authorizationCode);
    callLog.add('revokeApple');
    return revokeResult;
  }

  @override
  Future<bool> deleteSignedInUser() async {
    deleteUserCalls++;
    callLog.add('deleteSignedInUser');
    return deleteUserResult;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    callLog.add('signOut');
  }
}
