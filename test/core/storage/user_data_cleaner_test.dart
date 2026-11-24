import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

class _Scope implements UserDataScope {
  _Scope(this.name, this.calls, {this.error});

  final String name;
  final List<String> calls;
  final Error? error;

  @override
  Future<void> onSignedOut() async {
    calls.add('$name signed out');
    final error = this.error;
    if (error != null) throw error;
  }

  @override
  Future<void> onSessionExpired() async {
    calls.add('$name expired');
    final error = this.error;
    if (error != null) throw error;
  }
}

void main() {
  late MockAppLogger logger;
  late List<String> logged;
  late List<String> calls;
  late UserDataCleaner cleaner;

  setUp(() {
    logger = MockAppLogger();
    logged = [];
    calls = [];
    when(() => logger.warning(any())).thenAnswer(
      (i) => logged.add(i.positionalArguments.single as String),
    );
    cleaner = UserDataCleaner(logger: logger);
  });

  test('with no scope, both calls do nothing', () async {
    await cleaner.signedOut();
    await cleaner.sessionExpired();
    expect(logged, isEmpty);
  });

  test('sign-out runs every scope in the order registered', () async {
    cleaner
      ..register(_Scope('a', calls))
      ..register(_Scope('b', calls));

    await cleaner.signedOut();

    expect(calls, ['a signed out', 'b signed out']);
  });

  test('expiry calls onSessionExpired only', () async {
    cleaner
      ..register(_Scope('a', calls))
      ..register(_Scope('b', calls));

    await cleaner.sessionExpired();

    expect(calls, ['a expired', 'b expired']);
  });

  test('a failing scope does not stop the others and is logged by type '
      'only', () async {
    cleaner
      ..register(_Scope('a', calls, error: StateError('student@example.com')))
      ..register(_Scope('b', calls));

    await expectLater(cleaner.signedOut(), completes);
    await expectLater(cleaner.sessionExpired(), completes);

    expect(calls, ['a signed out', 'b signed out', 'a expired', 'b expired']);
    expect(logged, [
      'Clearing _Scope on sign-out failed: StateError',
      'Clearing _Scope on session expiry failed: StateError',
    ]);
    for (final line in logged) {
      expect(line, isNot(contains('student@example.com')));
    }
  });
}
