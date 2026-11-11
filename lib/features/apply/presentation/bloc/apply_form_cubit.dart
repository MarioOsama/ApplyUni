import 'dart:async';

import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/country_option.dart';
import 'package:apply_uni_app/core/utils/load_countries_usecase.dart';
import 'package:apply_uni_app/core/utils/phone_input.dart';
import 'package:apply_uni_app/core/utils/phone_rules.dart';
import 'package:apply_uni_app/features/apply/domain/entities/applicant_prefill.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/save_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_state.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/full_name_input.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

export 'apply_form_state.dart';

/// The application form (AP.7 / AP.8; spec 006 FR-011, FR-012, research
/// R12).
///
/// It starts from the kept draft when the draft is the same student's, else
/// from the account ([ApplicantPrefill]): a different student, or an id
/// that is empty on either side, refills it, so one student's details never
/// reach another's application (spec Edge Cases). Every change is kept as
/// the draft, which Review reads. It only validates; Review sends.
class ApplyFormCubit extends Cubit<ApplyFormState> {
  /// Creates the cubit for [prefill], the signed-in student's details.
  ApplyFormCubit({
    required ApplicantPrefill prefill,
    required WatchSelectionUseCase watchSelection,
    required GetApplicationDraftUseCase getDraft,
    required SaveApplicationDraftUseCase saveDraft,
    required LoadCountriesUseCase loadCountries,
  }) : _saveDraft = saveDraft,
       _loadCountries = loadCountries,
       super(_initial(prefill, getDraft(), watchSelection.current)) {
    _selection = watchSelection(const NoParams()).listen(_onSelection);
  }

  final SaveApplicationDraftUseCase _saveDraft;
  final LoadCountriesUseCase _loadCountries;
  late final StreamSubscription<Selection?> _selection;

  static ApplyFormState _initial(
    ApplicantPrefill prefill,
    ApplicationDraft? draft,
    Selection? selection,
  ) {
    final owner = prefill.ownerUserId;
    final kept = draft != null && owner.isNotEmpty && draft.ownerUserId == owner
        ? draft
        : null;
    // The draft's values were typed: dirty. The account's are untouched.
    final name = kept == null
        ? FullNameInput.pure(prefill.fullName)
        : FullNameInput.dirty(kept.fullName);
    final phone = kept == null
        ? PhoneInput.pure(
            PhoneValue(iso: prefill.countryIso, digits: prefill.phoneDigits),
          )
        : PhoneInput.dirty(
            PhoneValue(iso: kept.countryIso, digits: kept.phoneDigits),
          );
    return ApplyFormState(
      ownerUserId: owner,
      fullName: name,
      phone: phone,
      country: _countryOf(phone.value.iso),
      selection: selection,
    );
  }

  // The country before the list has loaded: its code from the parser's
  // metadata, never a guess of +20 (research R12).
  static CountryOption _countryOf(String iso) => CountryOption(
    iso: iso,
    dialCode: PhoneRules.dialCodeOf(iso),
    nameEn: iso,
    nameAr: iso,
  );

  /// Loads the country list for the picker. Without it the code keeps
  /// what it shows and the picker has nothing to offer.
  Future<void> init() async {
    final result = (await _loadCountries(const NoParams())).toNullable();
    if (isClosed || result == null) return;
    emit(
      state.copyWith(
        catalog: result,
        country: result.byIso(state.country.iso) ?? state.country,
      ),
    );
  }

  /// Records a new full name.
  void fullNameChanged(String value) => _edited(
    ApplyField.fullName,
    state.copyWith(fullName: FullNameInput.dirty(value)),
  );

  /// Records a new phone number, typed without the country code.
  void phoneChanged(String value) => _edited(
    ApplyField.phone,
    state.copyWith(
      phone: PhoneInput.dirty(
        PhoneValue(iso: state.country.iso, digits: value),
      ),
    ),
  );

  /// Switches the phone's country and checks the number against it.
  void selectCountry(CountryOption country) {
    if (country == state.country) return;
    final value = PhoneValue(
      iso: country.iso,
      digits: state.phone.value.digits,
    );
    _edited(
      ApplyField.phone,
      state.copyWith(
        country: country,
        phone: state.phone.isPure
            ? PhoneInput.pure(value)
            : PhoneInput.dirty(value),
      ),
    );
  }

  /// Marks [fields] as rejected by the server (FR-016): Review sent the
  /// student back here.
  void serverRejected(Set<ApplyField> fields) {
    if (fields.isEmpty) return;
    emit(state.copyWith(serverFieldErrors: fields, showErrors: true));
  }

  /// Review was tapped: shows every message from now on (AP.8), keeps the
  /// draft, and says whether Review may open. It may only with both fields
  /// valid, no field the server rejected, and a selection.
  bool submit() {
    emit(state.copyWith(showErrors: true));
    _keepDraft();
    return state.isFormValid &&
        state.serverFieldErrors.isEmpty &&
        state.selection != null;
  }

  // An edit clears that field's server error: it was about the value sent.
  void _edited(ApplyField field, ApplyFormState next) {
    emit(
      next.copyWith(
        serverFieldErrors: {...next.serverFieldErrors}..remove(field),
      ),
    );
    _keepDraft();
  }

  void _keepDraft() => _saveDraft(
    ApplicationDraft(
      ownerUserId: state.ownerUserId,
      fullName: state.fullName.value,
      countryIso: state.phone.value.iso,
      phoneDigits: state.phone.value.digits,
    ),
  );

  void _onSelection(Selection? selection) {
    if (selection == null || selection == state.selection) return;
    emit(state.copyWith(selection: selection));
  }

  @override
  Future<void> close() async {
    await _selection.cancel();
    return super.close();
  }
}
