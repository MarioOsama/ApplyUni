import 'package:apply_uni_app/features/apply/domain/entities/past_application.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'past_application_model.freezed.dart';
part 'past_application_model.g.dart';

/// One application of `Application/mine`, written from the captured list
/// (`test/fixtures/api/apply/mine_three_200.json`, 2026-11-21; data-model
/// §2.6; research R16).
///
/// `fullName`, `phone` and `countryCode` (per student, at the top of
/// `data`), `sheetId`, `department`, `createdDate` and each item's
/// `universityName` and `universityLogoUrl` are not read: they are
/// personal, or not needed here.
@Freezed(toJson: false)
abstract class PastApplicationModel with _$PastApplicationModel {
  /// Creates a [PastApplicationModel].
  const factory PastApplicationModel({
    required int applicationId,
    @Default(<PastApplicationItemModel>[]) List<PastApplicationItemModel> items,
  }) = _PastApplicationModel;

  const PastApplicationModel._();

  /// Parses one application.
  factory PastApplicationModel.fromJson(Map<String, dynamic> json) =>
      _$PastApplicationModelFromJson(json);

  /// The applications in the envelope's `data`: `data.applications`, newest
  /// first, `[]` when the student has none. A `data` that is not an object,
  /// or `applications` missing or not a list, throws a [FormatException],
  /// which the API client turns into a parse failure.
  static List<PastApplicationModel> listFromData(Object? data) {
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object');
    }
    final applications = data['applications'];
    if (applications is! List<dynamic>) {
      throw const FormatException('Expected a list of applications');
    }
    return [
      for (final application in applications)
        if (application is Map<String, dynamic>)
          PastApplicationModel.fromJson(application)
        else
          throw const FormatException('Expected a JSON object'),
    ];
  }

  /// The application as the domain reads it. An item without a programme or
  /// a university id is dropped: it can't take part in a check.
  PastApplication toEntity() => PastApplication(
    id: applicationId,
    items: [
      for (final item in items)
        if (item case PastApplicationItemModel(
          :final programId?,
          :final universityId?,
          :final programName,
        ))
          PastApplicationItem(
            programmeId: programId,
            programmeName: programName?.trim(),
            universityId: universityId,
          ),
    ],
  );

  // Only the id: the rest is the student's application (FR-033).
  @override
  String toString() => 'PastApplicationModel(id: $applicationId)';
}

/// One university of a past application.
@Freezed(toJson: false)
abstract class PastApplicationItemModel with _$PastApplicationItemModel {
  /// Creates a [PastApplicationItemModel].
  const factory PastApplicationItemModel({
    int? programId,
    String? programName,
    int? universityId,
  }) = _PastApplicationItemModel;

  /// Parses one item.
  factory PastApplicationItemModel.fromJson(Map<String, dynamic> json) =>
      _$PastApplicationItemModelFromJson(json);
}
