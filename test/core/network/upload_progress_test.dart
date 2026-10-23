import 'package:apply_uni_app/core/network/upload_outcome.dart';
import 'package:apply_uni_app/core/network/upload_progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fraction is sent / total when total > 0', () {
    expect(const UploadProgress(sent: 50, total: 100).fraction, 0.5);
    expect(const UploadProgress(sent: 100, total: 100).fraction, 1);
    expect(const UploadProgress(sent: 0, total: 100).fraction, 0);
  });

  test('fraction is null when total is unknown (-1)', () {
    expect(const UploadProgress(sent: 50, total: -1).fraction, isNull);
  });

  test('fraction is null when total is 0', () {
    expect(const UploadProgress(sent: 0, total: 0).fraction, isNull);
  });

  test('a negative sent fails the assert', () {
    // Built at run time: a const call would fail at compile time instead.
    UploadProgress make(int sent) => UploadProgress(sent: sent, total: 100);

    expect(() => make(-1), throwsAssertionError);
  });

  test('equal by value', () {
    expect(
      const UploadProgress(sent: 1, total: 2),
      const UploadProgress(sent: 1, total: 2),
    );
    expect(
      const UploadProgress(sent: 1, total: 2),
      isNot(const UploadProgress(sent: 2, total: 2)),
    );
  });

  // UploadOutcome has no logic of its own; its value equality is checked
  // here, next to the other upload value type.
  group('UploadOutcome', () {
    test('UploadCompleted is equal by value', () {
      expect(const UploadCompleted(1), const UploadCompleted(1));
      expect(const UploadCompleted(1), isNot(const UploadCompleted(2)));
    });

    test('UploadCancelled instances are equal', () {
      expect(const UploadCancelled<int>(), const UploadCancelled<int>());
      expect(
        const UploadCancelled<int>(),
        isNot(const UploadCompleted(1)),
      );
    });
  });
}
