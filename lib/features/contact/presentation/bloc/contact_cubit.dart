import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/country_option.dart';
import 'package:apply_uni_app/core/utils/load_countries_usecase.dart';
import 'package:apply_uni_app/core/utils/phone_input.dart';
import 'package:apply_uni_app/core/utils/phone_prefill.dart';
import 'package:apply_uni_app/core/utils/phone_rules.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_signed_in_student_usecase.dart';
import 'package:apply_uni_app/features/contact/domain/entities/contact_message.dart';
import 'package:apply_uni_app/features/contact/domain/entities/contact_outcome.dart';
import 'package:apply_uni_app/features/contact/domain/usecases/send_contact_message_usecase.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_draft_store.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_message_input.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_name_input.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import 'package:fpdart/fpdart.dart';

export 'contact_state.dart';

/// The Contact us form (spec 009 US7: CT.1 to CT.7 and CT.9).
///
/// It is built for one visit to the route. A guest's text survives the trip
/// to Sign in and back (FR-052a) in two ways: while Sign in is only open
/// over the form the cubit is still here, and [sessionStarted] tells it a
/// session now exists; when signing in replaces the router's stack the form
/// is built again, and [keepForSignIn] has left the text in the
/// [ContactDraftStore] for [init] to restore. Nothing is sent while a send
/// runs or offline, and a failed send keeps every field.
class ContactCubit extends Cubit<ContactState> {
  /// Creates the cubit; call [init] to prefill the form and load the
  /// countries.
  ContactCubit({
    required GetSignedInStudentUseCase getStudent,
    required SendContactMessageUseCase sendMessage,
    required LoadCountriesUseCase loadCountries,
    required GetConnectivityStatusUseCase getConnectivity,
    required ContactDraftStore draftStore,
  }) : _getStudent = getStudent,
       _sendMessage = sendMessage,
       _loadCountries = loadCountries,
       _getConnectivity = getConnectivity,
       _draftStore = draftStore,
       super(const ContactState());

  final GetSignedInStudentUseCase _getStudent;
  final SendContactMessageUseCase _sendMessage;
  final LoadCountriesUseCase _loadCountries;
  final GetConnectivityStatusUseCase _getConnectivity;
  final ContactDraftStore _draftStore;

  // Set before the first await of a send, so a second tap in the same frame
  // sees it.
  bool _running = false;

  /// Fills the name and phone from the signed-in student's profile, and
  /// loads the country names. A guest's form stays empty on Egypt (+20).
  Future<void> init() async {
    _restoreDraft();
    await _prefillFromProfile();
    final result = await _loadCountries(const NoParams());
    if (isClosed) return;
    if (result case Right(value: final catalog)) {
      emit(
        state.copyWith(
          catalog: catalog,
          country: catalog.byIso(state.country.iso) ?? state.country,
        ),
      );
    }
  }

  /// A session now exists (the guest signed in from CT.9): the text typed
  /// so far stays, empty name and phone are filled from the profile, and
  /// Send replaces the sign-in card (FR-052a).
  Future<void> sessionStarted() async {
    if (state.sent != null) return;
    emit(state.copyWith(needsAccount: false));
    await _prefillFromProfile();
  }

  /// Keeps what is typed, for Sign in or Create account to bring back to a
  /// new form (FR-052a). Call it right before opening either.
  void keepForSignIn() {
    if (state.sent != null) return;
    _draftStore.keep(
      ContactDraft(
        name: state.name.value,
        countryIso: state.country.iso,
        phoneDigits: state.phone.value.digits,
        message: state.message.value,
      ),
    );
  }

  /// Forgets the kept text: the student came back from Sign in or Create
  /// account without a session, and this form still has it.
  void discardKept() => _draftStore.clear();

  /// Records a new name.
  void nameChanged(String value) =>
      _edited(state.copyWith(name: ContactNameInput.dirty(value)));

  /// Records a new phone number, typed without the country code.
  void phoneChanged(String value) => _edited(
    state.copyWith(
      phone: PhoneInput.dirty(
        PhoneValue(iso: state.country.iso, digits: value),
      ),
    ),
  );

  /// Records a new message.
  void messageChanged(String value) =>
      _edited(state.copyWith(message: ContactMessageInput.dirty(value)));

  /// Switches the phone number's country and checks the number again
  /// against it.
  void selectCountry(CountryOption country) {
    if (country == state.country || state.isBusy) return;
    final value = PhoneValue(
      iso: country.iso,
      digits: state.phone.value.digits,
    );
    _edited(
      state.copyWith(
        country: country,
        phone: state.phone.isPure
            ? PhoneInput.pure(value)
            : PhoneInput.dirty(value),
      ),
    );
  }

  /// The student left [field]: its message may show from now on.
  void fieldLeft(ContactField field) {
    if (state.touched.contains(field)) return;
    emit(state.copyWith(touched: {...state.touched, field}));
  }

  /// Sends the form.
  ///
  /// Marks every field touched first, synchronously, so the page can move
  /// focus to [ContactState.firstInvalidField] right after calling it.
  Future<void> submit() async {
    if (_running || state.isBusy) return;
    emit(state.copyWith(touched: ContactField.values.toSet()));
    final phone = state.phone.e164;
    if (!state.isFormValid || phone == null) return;

    _running = true;
    try {
      if (await _isOffline()) {
        emit(state.copyWith(status: FormzSubmissionStatus.failure));
        return;
      }
      emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
      final result = await _sendMessage(
        ContactMessage(
          name: state.name.trimmed,
          phoneE164: phone,
          message: state.message.trimmed,
        ),
      );
      if (isClosed) return;
      emit(_onResult(result));
    } finally {
      _running = false;
    }
  }

  ContactState _onResult(Either<Failure, ContactOutcome> result) =>
      switch (result) {
        Right(value: ContactOutcome.sent) => _sent(),
        // A guest's send was refused: the text stays, CT.9 offers Sign in.
        Right(value: ContactOutcome.needsAccount) => state.copyWith(
          status: FormzSubmissionStatus.initial,
          needsAccount: true,
        ),
        // A signed-in student's 401 is an expiry: 003's flow takes over and
        // brings the student back here, so nothing is said.
        Left(value: UnauthorizedFailure()) => state.copyWith(
          status: FormzSubmissionStatus.initial,
        ),
        Left() => state.copyWith(status: FormzSubmissionStatus.failure),
      };

  ContactState _sent() {
    final digits = state.phone.value.digits;
    final iso = state.phone.value.iso;
    final name = state.name.trimmed;
    return state.copyWith(
      status: FormzSubmissionStatus.success,
      // The words are not kept after sending (spec Key Entities); only what
      // CT.5 says back.
      message: const ContactMessageInput.pure(),
      sent: ContactSent(
        firstName: name.split(RegExp(r'\s+')).first,
        phone: PhoneRules.display(iso, digits) ?? state.phone.e164 ?? '',
      ),
    );
  }

  void _restoreDraft() {
    final draft = _draftStore.take();
    if (draft == null) return;
    final value = PhoneValue(iso: draft.countryIso, digits: draft.phoneDigits);
    emit(
      state.copyWith(
        name: ContactNameInput.pure(draft.name),
        message: ContactMessageInput.pure(draft.message),
        phone: PhoneInput.pure(value),
        country: CountryOption(
          iso: draft.countryIso,
          dialCode: PhoneRules.dialCodeOf(draft.countryIso),
          nameEn: draft.countryIso,
          nameAr: draft.countryIso,
        ),
      ),
    );
  }

  Future<void> _prefillFromProfile() async {
    final student = (await _getStudent(const NoParams())).toNullable();
    if (isClosed || student == null) return;
    final next = _prefilled(state, student);
    if (next != state) emit(next);
  }

  // Only what is still empty: a guest's typed values stay (FR-052a).
  ContactState _prefilled(ContactState base, Student student) {
    var next = base;
    var filled = false;
    final fullName = '${student.firstName} ${student.lastName}'.trim();
    if (base.name.value.trim().isEmpty && fullName.isNotEmpty) {
      next = next.copyWith(name: ContactNameInput.pure(fullName));
      filled = true;
    }
    if (base.phone.value.digits.trim().isEmpty) {
      final phone = splitAccountPhone(student.phoneNumber);
      if (phone.digits.isNotEmpty) {
        final country =
            base.catalog?.byIso(phone.iso) ??
            CountryOption(
              iso: phone.iso,
              dialCode: PhoneRules.dialCodeOf(phone.iso),
              nameEn: phone.iso,
              nameAr: phone.iso,
            );
        next = next.copyWith(
          country: country,
          phone: PhoneInput.pure(
            PhoneValue(iso: phone.iso, digits: phone.digits),
          ),
        );
        filled = true;
      }
    }
    return filled ? next.copyWith(prefilled: true) : next;
  }

  // An edit clears the failed banner: it was about the values sent. Edits
  // made while a send runs can't happen (the form is locked).
  void _edited(ContactState next) => emit(
    next.copyWith(
      status: next.status.isFailure
          ? FormzSubmissionStatus.initial
          : next.status,
    ),
  );

  // An unreadable status is not "offline": the request decides.
  Future<bool> _isOffline() async {
    final connectivity = await _getConnectivity(const NoParams());
    return switch (connectivity) {
      Right(value: ConnectivityStatus.offline) => true,
      _ => false,
    };
  }
}
