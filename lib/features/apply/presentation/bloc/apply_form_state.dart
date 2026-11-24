import 'dart:ui';

import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/utils/country_option.dart';
import 'package:apply_uni_app/core/utils/phone_input.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/country_choices.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/full_name_input.dart';
import 'package:formz/formz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'apply_form_state.freezed.dart';

/// The application form's fields, in the order they are shown (AP.7).
enum ApplyField {
  /// The full name.
  fullName,

  /// The phone number with its country code.
  phone,

  /// The student's country (spec 006 FR-012a), after the phone.
  country,
}

/// Where the server's list of countries stands, for the Country field's
/// sheet (spec 006 FR-012a).
enum ApplyCountriesStatus {
  /// The list is being read.
  loading,

  /// The list came back (it may still be empty or have no known name).
  loaded,

  /// The list could not be read.
  failed,

  /// The list could not be read for lack of a connection.
  offline,
}

/// The application form (AP.7 / AP.8; spec 006 FR-011, FR-012).
@Freezed(toStringOverride: false)
abstract class ApplyFormState with _$ApplyFormState {
  /// Creates an [ApplyFormState].
  ///
  /// [ownerUserId] is whose draft this is. [country] is the phone's
  /// country: the catalog's entry once [catalog] has loaded, and before
  /// that one built from the parser's dialling code, so a non-Egyptian
  /// account's code never shows as +20 in between. [showErrors] turns the
  /// fields' messages and the banner on after the first Review tap (AP.8).
  /// [serverFieldErrors] are the fields the server rejected (FR-016); an
  /// edit clears its own. [selection] is the last selection seen, kept
  /// when it goes so the page doesn't flash empty while it leaves.
  ///
  /// [homeCountryIso] is the country the student picked, or null while the
  /// Country field follows the phone's country. [countryChoices] is the
  /// server's list joined with the app's names, once [countriesStatus] says
  /// it is loaded.
  const factory ApplyFormState({
    required String ownerUserId,
    required FullNameInput fullName,
    required PhoneInput phone,
    required CountryOption country,
    CountryCatalog? catalog,
    String? homeCountryIso,
    CountryChoices? countryChoices,
    @Default(ApplyCountriesStatus.loading) ApplyCountriesStatus countriesStatus,
    Selection? selection,
    @Default(false) bool showErrors,
    @Default(<ApplyField>{}) Set<ApplyField> serverFieldErrors,
  }) = _ApplyFormState;

  const ApplyFormState._();

  /// Whether every field is valid on the device.
  bool get isFormValid =>
      Formz.validate([fullName, phone]) && countryProblem == null;

  /// The country the application is for: the picked one, else the phone's
  /// (data-model §2.3).
  String get effectiveCountryIso => homeCountryIso ?? country.iso;

  /// What is wrong with the effective country, whether or not it is shown
  /// yet. Until the app's names have loaded only an empty code is wrong.
  CountryProblem? get countryProblem {
    final names = catalog;
    if (names == null) {
      return effectiveCountryIso.trim().isEmpty
          ? CountryProblem.required
          : null;
    }
    return CountryChoices.validate(
      country: effectiveCountryIso,
      catalogue: names,
      // Only a loaded list can hold the country back (data-model §2.4a).
      choices: countriesStatus == ApplyCountriesStatus.loaded
          ? countryChoices
          : null,
    );
  }

  /// The effective country with its names, from the app's catalogue at once
  /// (no wait for the server); null when the field shows empty: the
  /// catalogue has not loaded, or the usable list doesn't hold it.
  CountryOption? get homeCountry {
    final names = catalog;
    if (names == null || countryProblem != null) return null;
    return names.byIso(effectiveCountryIso);
  }

  /// The Country field's error, once shown (not the server's rejection).
  CountryProblem? get countryError => showErrors ? countryProblem : null;

  /// What the Country sheet lists: the server's countries the app has a
  /// name for, sorted by name in [locale]'s language. A list that is loaded
  /// but empty or unnamed offers the whole catalogue, the countries
  /// [countryProblem] accepts.
  List<CountryOption> countryOptions(Locale locale) =>
      _usableChoices?.all(locale) ?? catalog?.all(locale) ?? const [];

  /// [countryOptions] matching [query].
  List<CountryOption> searchCountryOptions(String query, Locale locale) =>
      _usableChoices?.search(query, locale) ??
      catalog?.search(query, locale) ??
      const [];

  CountryChoices? get _usableChoices {
    final choices = countryChoices;
    return countriesStatus == ApplyCountriesStatus.loaded &&
            choices != null &&
            choices.isUsable
        ? choices
        : null;
  }

  /// The full name's error, once shown.
  FullNameInputError? get fullNameError => showErrors ? fullName.error : null;

  /// The phone number's error, once shown.
  PhoneInputError? get phoneError => showErrors ? phone.error : null;

  /// Whether [field] shows the server's rejection (in the app's words).
  bool isRejected(ApplyField field) =>
      showErrors && serverFieldErrors.contains(field);

  /// The fields to fix, in screen order, once shown: AP.8's banner counts
  /// them.
  List<ApplyField> get fieldsToFix => [
    if (fullNameError != null || isRejected(ApplyField.fullName))
      ApplyField.fullName,
    if (phoneError != null || isRejected(ApplyField.phone)) ApplyField.phone,
    if (countryError != null || isRejected(ApplyField.country))
      ApplyField.country,
  ];

  /// Whether the only thing to fix is an empty phone: AP.8's own banner
  /// body ("Add your phone number").
  bool get onlyPhoneMissing =>
      fieldsToFix.length == 1 &&
      phoneError == PhoneInputError.empty &&
      !isRejected(ApplyField.phone);

  // The name, the phone, the country and the owner are personal data
  // (FR-033).
  @override
  String toString() =>
      'ApplyFormState(showErrors: $showErrors, '
      'fieldsToFix: ${fieldsToFix.map((f) => f.name).toList()})';
}
