import 'package:apply_uni_app/app/dev/notifications/push_address_tools.dart';
import 'package:apply_uni_app/app/router/dev_routes.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/push_address_source.dart';
import 'package:apply_uni_app/features/notifications/data/repositories/push_repository_impl.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_push_messaging_data_source.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

// Distinctive, and nothing the redactor would mask by its shape: finding it
// in a log line, a widget or the semantics can only mean it leaked.
const String _address = 'cSntnlAddr:APA91bQz-sentinel_x7k';

class _Recorder extends LogOutput {
  final List<String> lines = [];

  @override
  void output(OutputEvent event) => lines.addAll(event.lines);
}

/// Dev tools' push tools over the real push repository, as bootstrap wires
/// them, with a logger that keeps every line it writes.
void main() {
  late FakePushMessagingDataSource source;
  late MockPreferencesService preferences;
  late _Recorder recorder;
  late PushRepositoryImpl repository;
  late DevPushServices services;
  late List<String> clipboard;
  late bool inUse;
  late int cleared;

  setUp(() {
    source = FakePushMessagingDataSource()..address = _address;
    preferences = MockPreferencesService();
    recorder = _Recorder();
    inUse = false;
    cleared = 0;
    when(() => preferences.isPushAddressInUse()).thenAnswer((_) async => inUse);
    when(() => preferences.isPushCancelOwed()).thenAnswer((_) async => false);
    when(
      () => preferences.clearNotificationsPrePromptShown(),
    ).thenAnswer((_) async => cleared++);
    repository = PushRepositoryImpl(
      source: source,
      preferences: preferences,
      logger: AppLogger(
        redactor: const Redactor(),
        output: recorder,
      ),
    );
    // The wiring of bootstrap's `DevPushServices`.
    services = DevPushServices(
      addressSent: preferences.isPushAddressInUse,
      address: () async {
        await repository.prefetchAddress();
        return (repository as PushAddressSource).currentAddress();
      },
      showPrePromptAgain: preferences.clearNotificationsPrePromptShown,
    );

    clipboard = [];
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            final args = call.arguments as Map<Object?, Object?>;
            clipboard.add(args['text']! as String);
          }
          return null;
        });
  });

  tearDown(() {
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Future<void> pumpTools(WidgetTester tester) => tester.pumpApp(
    Scaffold(body: PushAddressTools(services: services)),
  );

  Finder row(String title) => find.byWidgetPredicate(
    (w) => w is AppListRow && w.title == title,
    description: 'AppListRow "$title"',
  );

  /// The sentinel must be nowhere a person or a log could read it.
  void expectAddressHidden(WidgetTester tester) {
    expect(find.textContaining(_address), findsNothing);
    expect(find.textContaining('APA91'), findsNothing);
    for (final line in recorder.lines) {
      expect(line, isNot(contains(_address)));
      expect(line, isNot(contains('APA91')));
    }
  }

  testWidgets('Copy push address writes the address to the clipboard and '
      'nothing else shows or logs it', (tester) async {
    await pumpTools(tester);

    await tester.tap(row('Copy push address'));
    await tester.pumpAndSettle();

    expect(clipboard, [_address]);
    // The logger is live (the fetch logs "present: yes"), so an empty
    // record below means nothing leaked, not that nothing was recorded.
    expect(recorder.lines, isNotEmpty);
    expect(find.text('Push address copied'), findsOneWidget);
    expectAddressHidden(tester);
    // Even the semantics tree, which a screen reader reads, has no address.
    final semantics = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.byType(PushAddressTools)).toString(),
      isNot(contains(_address)),
    );
    semantics.dispose();
  });

  testWidgets('Copy push address with no address says so and copies '
      'nothing', (tester) async {
    source.address = null;
    await pumpTools(tester);

    await tester.tap(row('Copy push address'));
    await tester.pumpAndSettle();

    expect(clipboard, isEmpty);
    expect(find.text('No push address on this phone yet'), findsOneWidget);
    expectAddressHidden(tester);
  });

  testWidgets('Address sent follows the flag and a tap reads it again', (
    tester,
  ) async {
    await pumpTools(tester);
    expect(find.textContaining('No: no push address'), findsOneWidget);

    inUse = true;
    await tester.tap(row('Address sent'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Yes: the last sign-in'), findsOneWidget);
    expect(clipboard, isEmpty, reason: 'reading the flag copies nothing');
    expectAddressHidden(tester);
  });

  testWidgets('Show N.6 again clears the flag and says when it takes effect', (
    tester,
  ) async {
    await pumpTools(tester);

    await tester.tap(row('Show N.6 again'));
    await tester.pumpAndSettle();

    expect(cleared, 1);
    expect(find.textContaining('N.6 is due again'), findsOneWidget);
  });

  testWidgets('without services the tools answer nothing and change nothing', (
    tester,
  ) async {
    services = DevPushServices.none;
    await tester.pumpApp(
      const Scaffold(body: PushAddressTools(services: DevPushServices.none)),
    );

    await tester.tap(row('Copy push address'));
    await tester.pumpAndSettle();

    expect(clipboard, isEmpty);
    expect(find.textContaining('No: no push address'), findsOneWidget);
  });

  test('the repository is both contracts (one address, one flag)', () {
    expect(repository, isA<PushRepository>());
    expect(repository, isA<PushAddressSource>());
  });
}
