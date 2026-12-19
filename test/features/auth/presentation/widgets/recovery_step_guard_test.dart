import 'dart:async';

import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/recovery_step_guard.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/mocks.dart';
import '../../auth_samples.dart';

void main() {
  late MockPasswordRecoveryBloc bloc;
  late StreamController<PasswordRecoveryState> states;
  late int missing;
  // When onMissing ran: go_router throws if it navigates during a build.
  late List<SchedulerPhase> missingPhases;

  setUp(() {
    bloc = MockPasswordRecoveryBloc();
    missing = 0;
    missingPhases = [];
  });

  Future<void> pump(
    WidgetTester tester,
    RecoveryStep step,
    PasswordRecoveryState state,
  ) async {
    states = StreamController<PasswordRecoveryState>();
    addTearDown(states.close);
    whenListen(bloc, states.stream, initialState: state);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<PasswordRecoveryBloc>.value(
          value: bloc,
          child: RecoveryStepGuard(
            step: step,
            onMissing: () {
              missing++;
              missingPhases.add(SchedulerBinding.instance.schedulerPhase);
            },
            child: const Text('step'),
          ),
        ),
      ),
    );
  }

  const withCode = PasswordRecoveryState(acceptedCode: '481516');
  final ready = <RecoveryStep, PasswordRecoveryState>{
    RecoveryStep.email: const PasswordRecoveryState(),
    RecoveryStep.code: const PasswordRecoveryState(
      requestedEmail: 'student@example.com',
    ),
    RecoveryStep.newPassword: withCode,
    RecoveryStep.done: PasswordRecoveryState(session: sampleSession),
  };

  for (final MapEntry(key: step, value: state) in ready.entries) {
    testWidgets('${step.name}: shows the step when the flow has what it '
        'needs', (tester) async {
      await pump(tester, step, state);
      await tester.pump();
      expect(find.text('step'), findsOneWidget);
      expect(missing, 0);
    });
  }

  for (final step in [
    RecoveryStep.code,
    RecoveryStep.newPassword,
    RecoveryStep.done,
  ]) {
    testWidgets('${step.name}: an empty flow (a cold link) goes to the first '
        'step after the frame, showing nothing (FR-028)', (tester) async {
      await pump(tester, step, const PasswordRecoveryState());
      expect(find.text('step'), findsNothing);
      expect(missing, 1);
      expect(missingPhases, [SchedulerPhase.postFrameCallbacks]);
      await tester.pump();
      expect(missing, 1);
    });
  }

  testWidgets('checks once: the flow clearing what the step needed later '
      "doesn't send the student away", (tester) async {
    await pump(tester, RecoveryStep.newPassword, withCode);
    states.add(const PasswordRecoveryState());
    await tester.pump();
    await tester.pump();
    expect(find.text('step'), findsOneWidget);
    expect(missing, 0);
  });
}
