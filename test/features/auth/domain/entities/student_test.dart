import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../auth_samples.dart';

void main() {
  test('equal by value', () {
    expect(
      sampleStudent,
      const Student(
        firstName: 'Test',
        lastName: 'Student',
        email: 'student@example.com',
      ),
    );
    expect(
      sampleStudent,
      isNot(
        const Student(
          firstName: 'Test',
          lastName: 'Student',
          email: 'other@example.com',
        ),
      ),
    );
  });

  test('empty has no details', () {
    expect(Student.empty.firstName, isEmpty);
    expect(Student.empty.lastName, isEmpty);
    expect(Student.empty.email, isEmpty);
  });

  test('toString prints no personal value (FR-037)', () {
    final text = sampleStudent.toString();
    expect(text, isNot(contains('Test')));
    expect(text, isNot(contains('example.com')));
  });
}
