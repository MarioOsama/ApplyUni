import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/country_option.dart';
import 'package:apply_uni_app/core/utils/load_countries_usecase.dart';
import 'package:apply_uni_app/core/utils/phone_input.dart';
import 'package:apply_uni_app/features/auth/domain/entities/pending_social_sign_in.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/complete_social_account_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/discard_social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_pending_social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/start_social_link_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/complete_account_state.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/name_input.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import 'package:fpdart/fpdart.dart';

export 'complete_account_state.dart';

/// The Complete your account form (spec 009, US2: A.17 and A.18): the names,
/// the email when the provider gave none, and the phone.
///
/// It sends nothing while a request or a provider sheet runs, or while
/// offline, so taps and the keyboard's "done" can't create a second account.
/// The provider's token stays in the pending sign-in, never in the state.
class CompleteAccountCubit extends Cubit<CompleteAccountState> {
  /// Creates the cubit.
  CompleteAccountCubit({
    required GetPendingSocialSignInUseCase getPending,
    required CompleteSocialAccountUseCase completeAccount,
    required SocialSignInUseCase signIn,
    required DiscardSocialSignInUseCase discard,
    required StartSocialLinkUseCase startLink,
    required GetConnectivityStatusUseCase getConnectivity,
    required LoadCountriesUseCase loadCountries,
  }) : _getPending = getPending,
       _completeAccount = completeAccount,
       _signIn = signIn,
       _discard = discard,
       _startLink = startLink,
       _getConnectivity = getConnectivity,
       _loadCountries = loadCountries,
       super(const CompleteAccountState());

  final GetPendingSocialSignInUseCase _getPending;
  final CompleteSocialAccountUseCase _completeAccount;
  final SocialSignInUseCase _signIn;
  final DiscardSocialSignInUseCase _discard;
  final StartSocialLinkUseCase _startLink;
  final GetConnectivityStatusUseCase _getConnectivity;
  final LoadCountriesUseCase _loadCountries;

  // Set before the first await of a submit or a provider call, so calls made
  // in the same frame see it; the state only changes after the connectivity
  // check.
  bool _running = false;

  // How the server names each field, compared ignoring case.
  static const Map<String, CompleteAccountField> _serverFields = {
    'firstname': CompleteAccountField.firstName,
    'lastname': CompleteAccountField.lastName,
    'email': CompleteAccountField.email,
    'username': CompleteAccountField.email,
    'phonenumber': CompleteAccountField.phone,
  };

  /// Fills the form from what the provider shared and loads the country
  /// list. The phone starts empty on Egypt (+20) either way.
  Future<void> init() async {
    final pending = _getPending();
    if (pending != null) emit(_prefilled(state, pending));
    final result = await _loadCountries(const NoParams());
    if (isClosed) return;
    if (result case Right(value: final catalog)) {
      emit(state.copyWith(catalog: catalog, country: catalog.defaultCountry));
    }
  }

  /// Records a new first name.
  void firstNameChanged(String value) => _edited(
    CompleteAccountField.firstName,
    state.copyWith(firstName: NameInput.dirty(value)),
  );

  /// Records a new last name.
  void lastNameChanged(String value) => _edited(
    CompleteAccountField.lastName,
    state.copyWith(lastName: NameInput.dirty(value)),
  );

  /// Records a new email. Ignored while the provider's email is locked.
  void emailChanged(String value) {
    if (state.emailLocked) return;
    _edited(
      CompleteAccountField.email,
      state.copyWith(email: EmailInput.dirty(value)),
    );
  }

  /// Records a new phone number, typed without the country code. A number
  /// another account used is forgotten: this is a new one.
  void phoneChanged(String value) => _edited(
    CompleteAccountField.phone,
    state.copyWith(
      phone: PhoneInput.dirty(
        PhoneValue(iso: state.country.iso, digits: value),
      ),
      phoneTaken: false,
    ),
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
      CompleteAccountField.phone,
      state.copyWith(
        country: country,
        phone: state.phone.isPure
            ? PhoneInput.pure(value)
            : PhoneInput.dirty(value),
        phoneTaken: false,
      ),
    );
  }

  /// The student left [field]: its message may show from now on.
  void fieldLeft(CompleteAccountField field) {
    if (state.touched.contains(field)) return;
    emit(state.copyWith(touched: {...state.touched, field}));
  }

  /// Creates the account from the form.
  ///
  /// Marks every field touched first, synchronously, so the page can move
  /// focus to [CompleteAccountState.firstInvalidField] right after calling
  /// it.
  Future<void> submit() async {
    if (_running || state.isBusy) return;
    emit(state.copyWith(touched: CompleteAccountField.values.toSet()));
    final phone = state.phone.e164;
    if (!state.isFormValid || phone == null) return;

    _running = true;
    try {
      if (await _isOffline()) {
        emit(_failed(CompleteAccountError.offline));
        return;
      }
      emit(
        state.copyWith(
          status: FormzSubmissionStatus.inProgress,
          generalError: null,
        ),
      );
      final result = await _completeAccount(
        CompleteSocialAccountParams(
          firstName: state.firstName.trimmed,
          lastName: state.lastName.trimmed,
          phoneE164: phone,
          email: state.emailLocked ? null : state.email.normalized,
        ),
      );
      if (isClosed) return;
      emit(_onResult(result));
    } finally {
      _running = false;
    }
  }

  /// "Not you? Use another account" (FR-015): signs out of the provider and
  /// opens its account chooser. The form takes the new account's names and
  /// email; the phone stays. Cancelling the chooser changes nothing.
  Future<void> useAnotherAccount() => _askProviderAgain(anotherAccount: true);

  /// The "continue with the provider again" action after the token expired
  /// (the spec's "Waiting too long"): asks the provider again, keeps what
  /// was typed and sends the account again once the provider answers.
  Future<void> continueWithProvider() =>
      _askProviderAgain(anotherAccount: false);

  /// "Link it instead" (FR-013): the pending sign-in becomes a link one, and
  /// the page opens A.23. [CompleteAccountExit.linkExisting] tells it so.
  void linkInstead() {
    if (state.isBusy) return;
    if (_startLink(state.email.value)) {
      emit(state.copyWith(exit: CompleteAccountExit.linkExisting));
    }
  }

  /// Back (FR-016): drops the pending sign-in, signs out of the provider and
  /// tells the page to close. Nothing was created.
  Future<void> leave() async {
    if (_running || state.isBusy) return;
    await _discard();
    if (isClosed) return;
    emit(state.copyWith(exit: CompleteAccountExit.left));
  }

  Future<void> _askProviderAgain({required bool anotherAccount}) async {
    if (_running || state.isBusy) return;
    _running = true;
    try {
      if (await _isOffline()) {
        emit(_failed(CompleteAccountError.offline));
        return;
      }
      emit(state.copyWith(switching: true, generalError: null));
      final result = await _signIn(
        SocialSignInParams(
          provider: state.provider,
          returnTo: _getPending()?.returnTo,
          chooseAnother: anotherAccount,
        ),
      );
      if (isClosed) return;
      await _afterProvider(result, anotherAccount: anotherAccount);
    } finally {
      _running = false;
    }
  }

  Future<void> _afterProvider(
    ProviderSignInResult result, {
    required bool anotherAccount,
  }) async {
    switch (result) {
      case ProviderCancelled():
        // Nothing changed: the earlier token still works until it expires.
        emit(state.copyWith(switching: false));
      case ProviderFailed(:final reason):
        emit(
          state.copyWith(
            switching: false,
            generalError: switch (reason) {
              SocialSignInFailure.network => CompleteAccountError.offline,
              SocialSignInFailure.timeout => CompleteAccountError.timeout,
              _ => CompleteAccountError.providerFailed,
            },
          ),
        );
      case ProviderSignedIn(:final session):
        // The account the student picked has an account already.
        await _discard();
        if (isClosed) return;
        emit(
          state.copyWith(
            switching: false,
            session: session,
            exit: CompleteAccountExit.signedIn,
          ),
        );
      case ProviderNeedsLink():
        emit(state.copyWith(switching: false, exit: CompleteAccountExit.link));
      case ProviderNeedsAccount():
        final pending = _getPending();
        if (pending == null) {
          emit(state.copyWith(switching: false));
          return;
        }
        final sameAccount =
            !anotherAccount &&
            (!state.emailLocked ||
                _lowerTrimmed(pending.hints.email) ==
                    _lowerTrimmed(state.email.value));
        if (!sameAccount) {
          // A different account: its names and email replace the form's.
          emit(_prefilled(state.copyWith(switching: false), pending));
          return;
        }
        emit(state.copyWith(switching: false, expired: false));
        // Where the student left off: send the form again.
        _running = false;
        await submit();
    }
  }

  CompleteAccountState _prefilled(
    CompleteAccountState base,
    PendingSocialSignIn pending,
  ) {
    final hints = pending.hints;
    final email = hints.email?.trim() ?? '';
    return base.copyWith(
      provider: pending.provider,
      firstName: NameInput.pure(hints.firstName?.trim() ?? ''),
      lastName: NameInput.pure(hints.lastName?.trim() ?? ''),
      email: EmailInput.pure(email),
      emailLocked: email.isNotEmpty,
      touched: const {},
      status: FormzSubmissionStatus.initial,
      serverFieldErrors: const {},
      phoneTaken: false,
      expired: false,
      generalError: null,
      exit: null,
    );
  }

  CompleteAccountState _onResult(
    Either<Failure, CompleteAccountOutcome> result,
  ) => switch (result) {
    Right(value: AccountCompleted(:final session)) => state.copyWith(
      status: FormzSubmissionStatus.success,
      session: session,
      exit: CompleteAccountExit.created,
    ),
    Right(value: CompletePhoneTaken()) => state.copyWith(
      status: FormzSubmissionStatus.failure,
      phoneTaken: true,
    ),
    // The email has an account: Link account takes over, with the token.
    Right(value: CompleteEmailTaken()) => state.copyWith(
      status: FormzSubmissionStatus.initial,
      exit: CompleteAccountExit.link,
    ),
    // The token was refused, usually because it expired while the student
    // typed: the form is kept and the provider is asked again.
    Right(value: CompleteRefused()) => state.copyWith(
      status: FormzSubmissionStatus.failure,
      expired: true,
    ),
    Right(value: CompleteAlreadyRegistered()) => _failed(
      CompleteAccountError.unknown,
    ),
    Left(value: ValidationFailure(:final fieldErrors)) => _rejected(
      fieldErrors.keys,
    ),
    Left(value: final failure) => _failed(_errorOf(failure)),
  };

  // Known keys go to their fields; any other key gets one message above the
  // button.
  CompleteAccountState _rejected(Iterable<String> keys) {
    final fields = <CompleteAccountField>{};
    var other = false;
    for (final key in keys) {
      final field = _serverFields[key.toLowerCase()];
      if (field == null ||
          (field == CompleteAccountField.email && state.emailLocked)) {
        other = true;
      } else {
        fields.add(field);
      }
    }
    return state.copyWith(
      status: FormzSubmissionStatus.failure,
      serverFieldErrors: fields,
      generalError: other || fields.isEmpty
          ? CompleteAccountError.rejected
          : null,
    );
  }

  CompleteAccountState _failed(CompleteAccountError error) => state.copyWith(
    status: FormzSubmissionStatus.failure,
    generalError: error,
  );

  static CompleteAccountError _errorOf(Failure failure) => switch (failure) {
    NetworkFailure() => CompleteAccountError.offline,
    TimeoutFailure() => CompleteAccountError.timeout,
    ServerFailure() || UnauthorizedFailure() => CompleteAccountError.server,
    ValidationFailure() => CompleteAccountError.rejected,
    CacheFailure() || UnknownFailure() => CompleteAccountError.unknown,
  };

  // An unreadable status is not "offline": the request decides.
  Future<bool> _isOffline() async {
    final connectivity = await _getConnectivity(const NoParams());
    return switch (connectivity) {
      Right(value: ConnectivityStatus.offline) => true,
      _ => false,
    };
  }

  static String _lowerTrimmed(String? value) =>
      value?.trim().toLowerCase() ?? '';

  // An edit clears that field's server error and the message above the
  // button: they were about the values sent. Edits made while a request runs
  // are kept, so the state matches the fields.
  void _edited(CompleteAccountField field, CompleteAccountState next) {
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
