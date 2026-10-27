import 'dart:ui';

import 'package:equatable/equatable.dart';

/// A country a phone number can belong to (spec 003 data-model §10).
class CountryOption extends Equatable {
  /// Creates a [CountryOption].
  const CountryOption({
    required this.iso,
    required this.dialCode,
    required this.nameEn,
    required this.nameAr,
  });

  /// The ISO 3166 alpha-2 code, such as `EG`.
  final String iso;

  /// The dialling code without its `+`, such as `20`.
  final String dialCode;

  /// The English name, from CLDR.
  final String nameEn;

  /// The Arabic name, from CLDR.
  final String nameAr;

  /// The dialling code as shown, such as `+20`.
  String get dialCodeLabel => '+$dialCode';

  /// The name in [locale]'s language: Arabic for `ar`, English otherwise.
  String name(Locale locale) => locale.languageCode == 'ar' ? nameAr : nameEn;

  @override
  List<Object?> get props => [iso, dialCode, nameEn, nameAr];
}
