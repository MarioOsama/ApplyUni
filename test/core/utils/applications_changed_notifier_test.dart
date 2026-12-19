import 'package:apply_uni_app/core/utils/applications_changed_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ApplicationsChangedNotifier notifier;

  setUp(() => notifier = ApplicationsChangedNotifier());

  tearDown(() => notifier.dispose());

  // Lets pending stream events be delivered.
  Future<void> flush() => Future<void>.delayed(Duration.zero);

  test('emits once per notify', () async {
    var count = 0;
    notifier.changes.listen((_) => count++);

    notifier.notify();
    await flush();
    expect(count, 1);

    notifier
      ..notify()
      ..notify();
    await flush();
    expect(count, 3);
  });

  test('does not emit without a notify', () async {
    var count = 0;
    notifier.changes.listen((_) => count++);

    await flush();

    expect(count, 0);
  });

  test('every listener gets each emission', () async {
    var first = 0;
    var second = 0;
    notifier.changes.listen((_) => first++);
    notifier.changes.listen((_) => second++);

    notifier.notify();
    await flush();

    expect(first, 1);
    expect(second, 1);
  });

  test('a late listener does not get earlier events', () async {
    notifier.notify();
    await flush();
    var count = 0;
    notifier.changes.listen((_) => count++);

    await flush();

    expect(count, 0);
  });

  test('emits nothing after dispose, and notify does not throw', () async {
    var count = 0;
    var done = false;
    notifier.changes.listen((_) => count++, onDone: () => done = true);

    await notifier.dispose();
    notifier.notify();
    await flush();

    expect(count, 0);
    expect(done, isTrue);
  });
}
