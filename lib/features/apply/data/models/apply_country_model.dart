import 'package:apply_uni_app/features/apply/domain/entities/apply_country.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'apply_country_model.freezed.dart';
part 'apply_country_model.g.dart';

/// One country of `Dropdowns/Countries`, written from the captured list
/// (`test/fixtures/api/apply/countries_200.json`, 2026-11-22; data-model
/// §2.4a; research R17).
///
/// [iso] (alpha-3, and `"0  "` for 13 entries) and [phoneCode] are read but
/// not mapped: the app joins on [id] and has its own dial codes.
@Freezed(toJson: false)
abstract class ApplyCountryModel with _$ApplyCountryModel {
  /// Creates an [ApplyCountryModel].
  const factory ApplyCountryModel({
    required String id,
    @Default('') String name,
    String? iso,
    String? phoneCode,
  }) = _ApplyCountryModel;

  const ApplyCountryModel._();

  /// Parses one entry.
  factory ApplyCountryModel.fromJson(Map<String, dynamic> json) =>
      _$ApplyCountryModelFromJson(json);

  /// The countries in the envelope's `data`: a list, `[]` when the server has
  /// none. An entry without a string `id` is dropped (nothing to send for
  /// it). A `data` that is not a list throws a [FormatException], which the
  /// API client turns into a parse failure.
  static List<ApplyCountryModel> listFromData(Object? data) {
    if (data is! List<dynamic>) {
      throw const FormatException('Expected a list of countries');
    }
    return [
      for (final entry in data)
        if (entry is Map<String, dynamic> && entry['id'] is String)
          ApplyCountryModel.fromJson(entry),
    ];
  }

  /// The country as the domain reads it.
  ApplyCountry toEntity() => ApplyCountry(code: id, serverName: name.trim());
}
