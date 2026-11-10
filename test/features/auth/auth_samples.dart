import 'package:apply_uni_app/features/auth/domain/entities/auth_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';

/// Sample values for the auth tests. All fake: none is a real account.

/// The student in `login_success_200.json`, as the app reads it.
const Student sampleStudent = Student(
  firstName: 'Test',
  lastName: 'Student',
  email: 'student@example.com',
  phoneNumber: '01000000000',
  userId: '00000000-0000-0000-0000-000000000001',
);

/// The fake GUID every auth fixture uses.
const String sampleUserId = '00000000-0000-0000-0000-000000000001';

/// The `exp` claim and `data.expiration` of `login_success_200.json`.
final DateTime sampleExpiresAt = DateTime.utc(2100, 1, 2);

/// A session as the fixture's sign-in reply gives it, with a short token.
final Session sampleSession = Session(
  token: 'header.payload.sig',
  userId: sampleUserId,
  expiresAt: sampleExpiresAt,
  student: sampleStudent,
);

/// A sign-in with the fixture's email.
const SignInParams sampleSignIn = SignInParams(
  email: 'student@example.com',
  password: ' Pa55 word ',
);

/// A Create account with the fake values the captures masked to.
const CreateAccountParams sampleCreateAccount = CreateAccountParams(
  firstName: 'Test',
  lastName: 'Student',
  email: 'student+003@example.com',
  phoneE164: '+201000000000',
  password: ' Pa55 word ',
);
