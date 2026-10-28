import 'dart:async';

import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/foundation.dart';

/// Re-runs the router's guards whenever the session changes, as the
/// router's `refreshListenable` (data-model §9).
///
/// It notifies on **every** new state, not only on a change of kind:
/// `welcomeAcknowledged` stays `authenticated` and must still move the
/// student on from Account created. The bloc already drops equal states,
/// so nothing repeats.
class AuthRefresh extends ChangeNotifier {
  /// Starts listening to [bloc].
  AuthRefresh(AuthBloc bloc) {
    _subscription = bloc.stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<AuthState> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
