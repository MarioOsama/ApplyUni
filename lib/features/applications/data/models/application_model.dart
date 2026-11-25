import 'package:apply_uni_app/core/utils/written_day.dart';
import 'package:apply_uni_app/features/applications/data/models/application_department_model.dart';
import 'package:apply_uni_app/features/applications/data/models/application_item_model.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'application_model.freezed.dart';
part 'application_model.g.dart';

/// One application of `GET Application/mine`: `{applicationId, sheetId,
/// department, createdDate, items}` (spec 007 data-model §1.2;
/// `test/fixtures/api/applications/mine_*.json`, 2026-11-25).
///
/// `sheetId` and the department's name are parsed but never mapped: the app
/// doesn't show them.
@Freezed(toJson: false)
abstract class ApplicationModel with _$ApplicationModel {
  /// Creates an [ApplicationModel].
  const factory ApplicationModel({
    required int applicationId,
    required ApplicationDepartmentModel department,
    String? sheetId,
    String? createdDate,
    @Default(<ApplicationItemModel>[]) List<ApplicationItemModel> items,
  }) = _ApplicationModel;

  const ApplicationModel._();

  /// Parses the `data` of `GET Application/{id}`: a `data` that is not an
  /// object throws a [FormatException], which the API client turns into a
  /// parse failure.
  factory ApplicationModel.fromData(Object? data) => switch (data) {
    final Map<String, dynamic> map => ApplicationModel.fromJson(map),
    _ => throw const FormatException('Expected a JSON object'),
  };

  /// Parses one application.
  factory ApplicationModel.fromJson(Map<String, dynamic> json) =>
      _$ApplicationModelFromJson(json);

  /// The card's data. The first item gives the programme (every item of an
  /// application is the same programme, spec 006 FR-002); with no items
  /// both are null. The items keep the server's order.
  ///
  /// Throws a [FormatException] when `createdDate` is missing or does not
  /// start with a real day: a card can't show a made-up date, and a wrong
  /// one would mislead the student. The repository turns it into a
  /// failure.
  ApplicationSummary toEntity() {
    final sentOn = writtenDay(createdDate);
    if (sentOn == null) {
      throw const FormatException('An application has no readable date');
    }
    final universities = [for (final item in items) item.toEntity()];
    final first = universities.isEmpty ? null : universities.first;
    return ApplicationSummary(
      id: applicationId,
      departmentId: department.id,
      sentOn: sentOn,
      programmeName: first?.programmeName,
      firstProgrammeId: first?.programmeId,
      universities: universities,
    );
  }

  // `sheetId` identifies the student's records (FR-030).
  @override
  String toString() =>
      'ApplicationModel(applicationId: $applicationId, '
      'items: ${items.length})';
}
