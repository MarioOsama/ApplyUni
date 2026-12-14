import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_signed_in_student_usecase.dart';
import 'package:apply_uni_app/features/contact/domain/entities/contact_message.dart';
import 'package:apply_uni_app/features/contact/domain/entities/contact_outcome.dart';
import 'package:apply_uni_app/features/contact/domain/usecases/send_contact_message_usecase.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_cubit.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_draft_store.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';
import '../auth/sign_up_test_setup.dart';

/// Mock of [GetSignedInStudentUseCase].
class MockGetSignedInStudentUseCase extends Mock
    implements GetSignedInStudentUseCase {}

/// Mock of [SendContactMessageUseCase].
class MockSendContactMessageUseCase extends Mock
    implements SendContactMessageUseCase {}

/// The student of the contact tests, as Layla in CT.1 (a profile with a
/// full phone).
const Student contactStudent = Student(
  firstName: 'Layla',
  lastName: 'Al-Sayed',
  email: 'layla@example.com',
  phoneNumber: '+201001234567',
  userId: '00000000-0000-0000-0000-000000000001',
);

/// [Student] with another phone, or none.
extension StudentPhone on Student {
  /// This student with [phone] as their phone number.
  Student withPhone(String? phone) => Student(
    firstName: firstName,
    lastName: lastName,
    email: email,
    phoneNumber: phone,
    userId: userId,
  );
}

/// Mocked use cases behind a real [ContactCubit], for the cubit, page and
/// route tests.
///
/// By default there is no student (a guest), the send is accepted, the
/// device is online and the country list is [sampleCatalog]; restub any of
/// them in a test.
final class FakeContact {
  /// Creates the mocks with their default answers.
  FakeContact({Student? student}) {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const ContactMessage(name: 'a', phoneE164: '+201000000000', message: 'b'),
    );
    this.student = student;
    when(
      () => send(any()),
    ).thenAnswer((_) async => const Right(ContactOutcome.sent));
    when(
      () => connectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    when(
      () => countries(any()),
    ).thenAnswer((_) async => Right(sampleCatalog));
  }

  /// The student read for the prefill.
  final MockGetSignedInStudentUseCase getStudent =
      MockGetSignedInStudentUseCase();

  /// The send use case.
  final MockSendContactMessageUseCase send = MockSendContactMessageUseCase();

  /// The connectivity check.
  final MockGetConnectivityStatusUseCase connectivity =
      MockGetConnectivityStatusUseCase();

  /// The country list.
  final MockLoadCountriesUseCase countries = MockLoadCountriesUseCase();

  Student? _student;

  /// The student the next prefill reads; null is a guest.
  Student? get student => _student;

  set student(Student? value) {
    _student = value;
    when(
      () => getStudent(any()),
    ).thenAnswer((_) async => Right<Failure, Student?>(value));
  }

  /// Answers the next sends with [outcome].
  void answerWith(ContactOutcome outcome) =>
      when(() => send(any())).thenAnswer((_) async => Right(outcome));

  /// Fails the next sends with [failure].
  void failWith(Failure failure) =>
      when(() => send(any())).thenAnswer((_) async => Left(failure));

  /// The kept-text store the cubits share, as the app's one.
  final ContactDraftStore draftStore = ContactDraftStore();

  /// A new cubit over the mocks.
  ContactCubit cubit() => ContactCubit(
    getStudent: getStudent,
    sendMessage: send,
    loadCountries: countries,
    getConnectivity: connectivity,
    draftStore: draftStore,
  );
}

/// Registers a [ContactCubit] factory in [locator] (the app's `sl` by
/// default) over a [FakeContact], so the Contact us route (spec 009 US7)
/// builds without the network stack. Nothing is registered when a
/// [ContactCubit] already is. Returns the fake, to restub or verify.
FakeContact registerFakeContact({GetIt? locator, Student? student}) {
  final l = locator ?? sl;
  final fake = FakeContact(student: student);
  if (!l.isRegistered<ContactCubit>()) {
    l.registerFactory<ContactCubit>(fake.cubit);
  }
  return fake;
}
