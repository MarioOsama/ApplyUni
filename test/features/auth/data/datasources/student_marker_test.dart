import 'package:apply_uni_app/features/auth/data/datasources/student_marker.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../auth_samples.dart';

void main() {
  test('known FNV-1a 64-bit vectors', () {
    expect(studentMarker(''), 'cbf29ce484222325');
    expect(studentMarker('a'), 'af63dc4c8601ec8c');
    expect(studentMarker('foobar'), '85944171f73967e8');
  });

  test('16 lower-case hex digits', () {
    expect(studentMarker(sampleUserId), matches(RegExp(r'^[0-9a-f]{16}$')));
  });

  test('ignores the case of the id', () {
    const id = '0A1B2C3D-0000-0000-0000-00000000ABCD';
    expect(studentMarker(id), studentMarker(id.toLowerCase()));
  });

  test('different ids give different markers', () {
    expect(
      studentMarker(sampleUserId),
      isNot(studentMarker('00000000-0000-0000-0000-000000000002')),
    );
  });

  test('never contains the id', () {
    expect(studentMarker(sampleUserId), isNot(contains('0000-')));
  });
}
