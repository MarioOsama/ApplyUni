import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/country_option.dart';
import 'package:apply_uni_app/core/utils/load_countries_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/auth_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/create_account_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/create_account_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/name_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/new_password_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/phone_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_up_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import 'package:fpdart/fpdart.dart';

export 'sign_up_state.dart';

/// The Create account form: inputs, the country code and submit
/// (data-model §8).
///
/// It sends nothing while a request runs, after the account exists, or
/// while offline, so taps and keyboard "done" can't create a second request
/// (SC-006). Every new account is a student account; the data layer sends
/// the type and the user name.
class SignUpCubit extends Cubit<SignUpState> {
  /// Creates the cubit.
  SignUpCubit({
    required CreateAccountUseCase createAccount,
    required GetConnectivityStatusUseCase getConnectivity,
    required LoadCountriesUseCase loadCountries,
  }) : _createAccount = createAccount,
       _getConnectivity = getConnectivity,
       _loadCountries = loadCountries,
       super(const SignUpState());

  final CreateAccountUseCase _createAccount;
  final GetConnectivityStatusUseCase _getConnectivity;
  final LoadCountriesUseCase _loadCountries;

  // Set before the first await of a submit, so calls made in the same frame
  // see it; the state's status only changes after the connectivity check.
  bool _submitting = false;

  // How the server names each field, compared ignoring case
  // (data-model §4, "Server field keys").
  static const Map<String, SignUpField> _serverFields = {
    'firstname': SignUpField.firstName,
    'lastname': SignUpField.lastName,
    'email': SignUpField.email,
    'username': SignUpField.email,
    'phonenumber': SignUpField.phone,
    'password': SignUpField.password,
  };

  /// Loads the country list. The form starts on Egypt (+20) either way; if
  /// the list can't be read the code stays +20 and the picker has nothing
  /// to offer.
  Future<void> init() async {
    final result = await _loadCountries(const NoParams());
    if (isClosed) return;
    if (result case Right(value: final catalog)) {
      emit(state.copyWith(catalog: catalog, country: catalog.defaultCountry));
    }
  }

  /// Records a new first name.
  void firstNameChanged(String value) => _edited(
    SignUpField.firstName,
    state.copyWith(firstName: NameInput.dirty(value)),
  );

  /// Records a new last name.
  void lastNameChanged(String value) => _edited(
    SignUpField.lastName,
    state.copyWith(lastName: NameInput.dirty(value)),
  );

  /// Records a new email; an "already has an account" no longer applies.
  void emailChanged(String value) => _edited(
    SignUpField.email,
    state.copyWith(email: EmailInput.dirty(value), emailTaken: false),
  );

  /// Records a new phone number, typed without the country code.
  void phoneChanged(String value) => _edited(
    SignUpField.phone,
    state.copyWith(
      phone: PhoneInput.dirty(
        PhoneValue(iso: state.country.iso, digits: value),
      ),
    ),
  );

  /// Records a new password.
  void passwordChanged(String value) => _edited(
    SignUpField.password,
    state.copyWith(password: NewPasswordInput.dirty(value)),
  );

  /// Switches the phone number's country and checks the number again
  /// against it.
  void selectCountry(CountryOption country) {
    if (country == state.country) return;
    final value = PhoneValue(
      iso: country.iso,
      digits: state.phone.value.digits,
    );
    _edited(
      SignUpField.phone,
      state.copyWith(
        country: country,
        // An untouched number stays untouched: its message waits for the
        // student to leave the field or submit.
        phone: state.phone.isPure
            ? PhoneInput.pure(value)
            : PhoneInput.dirty(value),
      ),
    );
  }

  /// The student left [field]: its message may show from now on (FR-008).
  void fieldLeft(SignUpField field) {
    if (state.touched.contains(field)) return;
    emit(state.copyWith(touched: {...state.touched, field}));
  }

  /// Creates the account from the typed values.
  ///
  /// Marks every field touched first, synchronously, so the page can move
  /// focus to [SignUpState.firstInvalidField] right after calling it.
  Future<void> submit() async {
    if (_submitting || state.status.isInProgressOrSuccess) return;
    emit(state.copyWith(touched: SignUpField.values.toSet()));
    final phone = state.phone.e164;
    if (!state.isFormValid || phone == null) return;

    _submitting = true;
    try {
      final connectivity = await _getConnectivity(const NoParams());
      if (isClosed) return;
      // An unreadable status is not "offline": the request decides.
      if (connectivity case Right(value: ConnectivityStatus.offline)) {
        emit(_failed(SignUpError.offline));
        return;
      }

      emit(
        state.copyWith(
          status: FormzSubmissionStatus.inProgress,
          generalError: null,
        ),
      );
      final result = await _createAccount(
        CreateAccountParams(
          firstName: state.firstName.trimmed,
          lastName: state.lastName.trimmed,
          email: state.email.normalized,
          phoneE164: phone,
          password: state.password.value,
        ),
      );
      if (isClosed) return;
      emit(_onResult(result));
    } finally {
      _submitting = false;
    }
  }

  SignUpState _onResult(Either<Failure, CreateAccountOutcome> result) =>
      switch (result) {
        Right(value: AccountCreated(:final session)) => state.copyWith(
          status: FormzSubmissionStatus.success,
          session: session,
        ),
        // The account exists: the student signs in by hand (research R3).
        Right(value: CreatedButSignInFailed(:final email)) => state.copyWith(
          status: FormzSubmissionStatus.success,
          createdEmail: email,
        ),
        Right(value: EmailAlreadyUsed()) => state.copyWith(
          status: FormzSubmissionStatus.failure,
          emailTaken: true,
        ),
        Left(value: ValidationFailure(:final fieldErrors)) => _rejected(
          fieldErrors.keys,
        ),
        Left(value: final failure) => _failed(_errorOf(failure)),
      };

  // Known keys go to their fields; any other key gets one message above
  // the button.
  SignUpState _rejected(Iterable<String> keys) {
    final fields = <SignUpField>{};
    var other = false;
    for (final key in keys) {
      final field = _serverFields[key.toLowerCase()];
      if (field == null) {
        other = true;
      } else {
        fields.add(field);
      }
    }
    return state.copyWith(
      status: FormzSubmissionStatus.failure,
      serverFieldErrors: fields,
      generalError: other || fields.isEmpty ? SignUpError.rejected : null,
    );
  }

  SignUpState _failed(SignUpError error) => state.copyWith(
    status: FormzSubmissionStatus.failure,
    generalError: error,
  );

  static SignUpError _errorOf(Failure failure) => switch (failure) {
    NetworkFailure() => SignUpError.offline,
    TimeoutFailure() => SignUpError.timeout,
    ServerFailure() || UnauthorizedFailure() => SignUpError.server,
    ValidationFailure() => SignUpError.rejected,
    CacheFailure() || UnknownFailure() => SignUpError.unknown,
  };

  // An edit clears that field's server error and the message above the
  // button: they were about the values sent. Edits made while a request
  // runs are kept, so the state matches the fields, but don't change what
  // was sent.
  void _edited(SignUpField field, SignUpState next) {
    emit(
      next.copyWith(
        serverFieldErrors: {...next.serverFieldErrors}..remove(field),
        generalError: null,
        status: next.status.isFailure
            ? FormzSubmissionStatus.initial
            : next.status,
      ),
    );
  }
}
