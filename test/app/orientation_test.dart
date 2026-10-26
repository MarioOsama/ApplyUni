import 'package:apply_uni_app/app/orientation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'lockPortrait sends portraitUp as the only preferred orientation',
    () async {
      final calls = <MethodCall>[];
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
              calls.add(call);
              return null;
            });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );

      await lockPortrait();

      final orientationCalls = calls.where(
        (c) => c.method == 'SystemChrome.setPreferredOrientations',
      );
      expect(orientationCalls, hasLength(1));
      expect(orientationCalls.single.arguments, [
        'DeviceOrientation.portraitUp',
      ]);
    },
  );
}
