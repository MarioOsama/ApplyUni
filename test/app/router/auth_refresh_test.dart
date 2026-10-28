import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';

void main() {
  late AuthBloc bloc;
  late AuthRefresh refresh;
  late int notified;

  setUp(() {
    bloc = testAuthBloc(const AuthState.unauthenticated());
    refresh = AuthRefresh(bloc);
    notified = 0;
    refresh.addListener(() => notified++);
  });

  tearDown(() => bloc.close());

  test('notifies on a change of kind', () async {
    bloc.add(AuthEvent.accountCreated(sampleSession));
    await pumpEventQueue();

    expect(notified, 1);
    refresh.dispose();
  });

  test(
    'notifies on a change within authenticated (welcomeAcknowledged)',
    () async {
      bloc.add(AuthEvent.accountCreated(sampleSession));
      await pumpEventQueue();
      bloc.add(const AuthEvent.welcomeAcknowledged());
      await pumpEventQueue();

      expect(notified, 2);
      refresh.dispose();
    },
  );

  test('an ignored event changes nothing and notifies nothing', () async {
    bloc.add(const AuthEvent.welcomeAcknowledged());
    await pumpEventQueue();

    expect(notified, 0);
    refresh.dispose();
  });

  test('after dispose, nothing is notified', () async {
    refresh.dispose();
    bloc.add(AuthEvent.signedIn(sampleSession));
    await pumpEventQueue();

    expect(notified, 0);
  });
}
