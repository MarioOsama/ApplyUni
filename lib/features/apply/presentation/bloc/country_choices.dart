import 'dart:ui';

import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/utils/country_option.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_country.dart';
import 'package:equatable/equatable.dart';

/// What is wrong with the effective country of an application (spec 006,
/// data-model §2.4a).
enum CountryProblem {
  /// Nothing is chosen.
  required,

  /// The server's list is usable and does not hold the country.
  notListed,
}

/// The countries the Country field offers: the server's list joined with the
/// app's own names (spec 006, data-model §2.4a; research R17).
///
/// A server `code` is joined with the catalogue's `iso`. A code the
/// catalogue has no name for is dropped (it could not be shown); a catalogue
/// country the server doesn't list is not offered (the server would refuse
/// it). The matched options sit in a catalogue of their own, so the sort and
/// the search in the shown language are the catalogue's.
///
/// Not personal data, but it is never logged with the student's choice.
class CountryChoices extends Equatable {
  const CountryChoices._(this._options, this._codes);

  /// Joins [server] with [catalogue].
  factory CountryChoices.from({
    required List<ApplyCountry> server,
    required CountryCatalog catalogue,
  }) {
    final matched = <String, CountryOption>{};
    for (final country in server) {
      final option = catalogue.byIso(country.code);
      if (option != null) matched[option.iso] = option;
    }
    return CountryChoices._(
      CountryCatalog(matched.values),
      Set.unmodifiable(matched.keys),
    );
  }

  final CountryCatalog _options;
  final Set<String> _codes;

  /// Whether the list can hold a send back: it matched at least one country.
  /// An empty answer (dev, until 2026-11-21) or one the app has no names for
  /// is not usable.
  bool get isUsable => _codes.isNotEmpty;

  /// How many countries are offered.
  int get length => _codes.length;

  /// Whether the server lists [code] and the app has a name for it.
  bool contains(String code) => _codes.contains(code.toUpperCase());

  /// The offered countries sorted by name in [locale]'s language.
  List<CountryOption> all(Locale locale) => _options.all(locale);

  /// The offered countries matching [query], in [all]'s order.
  List<CountryOption> search(String query, Locale locale) =>
      _options.search(query, locale);

  /// The offered country with ISO code [code], or null.
  CountryOption? byIso(String code) => _options.byIso(code);

  /// The problem with [country] (the effective country), or null.
  ///
  /// Empty is [CountryProblem.required]. With a usable [choices] the code
  /// must be in it ([CountryProblem.notListed]). With no list ([choices] is
  /// null: loading, failed or offline) or an unusable one, the code is
  /// accepted when [catalogue] knows it: the server is lenient, so the list
  /// never holds a send back.
  static CountryProblem? validate({
    required String? country,
    required CountryCatalog catalogue,
    CountryChoices? choices,
  }) {
    final code = country?.trim() ?? '';
    if (code.isEmpty) return CountryProblem.required;
    if (choices != null && choices.isUsable) {
      return choices.contains(code) ? null : CountryProblem.notListed;
    }
    return catalogue.byIso(code) == null ? CountryProblem.notListed : null;
  }

  @override
  List<Object?> get props => [_codes];

  @override
  String toString() => 'CountryChoices(length: $length)';
}
