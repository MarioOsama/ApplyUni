import 'package:apply_uni_app/features/documents/presentation/widgets/file_size_text.dart';
import 'package:flutter_test/flutter_test.dart';

const int _mb = 1024 * 1024;

void main() {
  group('formatFileSizeMb', () {
    test('rounds mebibytes UP to one decimal', () {
      expect(formatFileSizeMb(15 * _mb + 1), '15.1 MB');
      expect(formatFileSizeMb(8 * _mb + 1), '8.1 MB');
      // 8.4 MiB exactly is 8.4, not 8.5.
      expect(formatFileSizeMb((8.4 * _mb).round()), '8.4 MB');
      expect(formatFileSizeMb(16 * _mb - 1), '16.0 MB');
    });

    test('an exact tenth is not rounded up', () {
      expect(formatFileSizeMb(15 * _mb), '15.0 MB');
      expect(formatFileSizeMb(_mb), '1.0 MB');
      expect(formatFileSizeMb(_mb * 5 ~/ 2), '2.5 MB');
    });

    test('small and odd sizes', () {
      expect(formatFileSizeMb(0), '0.0 MB');
      expect(formatFileSizeMb(1), '0.1 MB');
      expect(formatFileSizeMb(-5), '0.0 MB');
    });

    test('large sizes keep Western digits and the dot', () {
      expect(formatFileSizeMb(1234 * _mb), '1234.0 MB');
    });
  });
}
