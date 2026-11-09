import 'package:apply_uni_app/features/catalogue/data/catalogue_image_url.dart';
import 'package:apply_uni_app/features/catalogue/data/models/model_values.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'university_model.freezed.dart';
part 'university_model.g.dart';

/// One item of `GET Universities` (captured 2026-11-07,
/// `universities_all_200.json`).
@Freezed(toJson: false)
abstract class UniversityModel with _$UniversityModel {
  /// Creates a [UniversityModel].
  const factory UniversityModel({
    required int id,
    required String name,
    String? slug,
    String? category,
    String? country,
    String? location,
    int? programsCount,
    int? studentsCount,
    num? annualFeeFromUsd,
    String? logoUrl,
    String? imageUrl,
  }) = _UniversityModel;

  const UniversityModel._();

  /// Parses one university object.
  factory UniversityModel.fromJson(Map<String, dynamic> json) =>
      _$UniversityModelFromJson(json);

  /// The university, with trimmed text, the fee without a trailing `.0`
  /// and resolved image addresses.
  University toEntity() => University(
    id: id,
    name: name.trim(),
    slug: trimmedOrNull(slug),
    category: trimmedOrNull(category),
    country: trimmedOrNull(country),
    location: trimmedOrNull(location),
    programmeCount: programsCount,
    studentCount: studentsCount,
    feeFrom: amountText(annualFeeFromUsd),
    logoUrl: CatalogueImageUrl.resolve(logoUrl),
    photoUrl: CatalogueImageUrl.resolve(imageUrl),
  );
}
