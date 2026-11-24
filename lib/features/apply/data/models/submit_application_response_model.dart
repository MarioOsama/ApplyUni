import 'package:freezed_annotation/freezed_annotation.dart';

part 'submit_application_response_model.freezed.dart';
part 'submit_application_response_model.g.dart';

/// `data` of an accepted `Application/apply` (captured 2026-11-21,
/// `test/fixtures/api/apply/apply_success_200.json`; data-model §2.5;
/// research R16).
///
/// Only [applicationId] and the items' university ids are used. `sheetId`
/// (a per-student identifier), `departmentId` and `createdDate` are
/// deliberately not read.
@Freezed(toJson: false)
abstract class SubmitApplicationResponseModel
    with _$SubmitApplicationResponseModel {
  /// Creates a [SubmitApplicationResponseModel].
  const factory SubmitApplicationResponseModel({
    required int applicationId,
    @Default(<SubmittedItemModel>[]) List<SubmittedItemModel> items,
  }) = _SubmitApplicationResponseModel;

  const SubmitApplicationResponseModel._();

  /// Parses `data`.
  factory SubmitApplicationResponseModel.fromJson(Map<String, dynamic> json) =>
      _$SubmitApplicationResponseModelFromJson(json);

  /// The universities the server says the application went to, in the
  /// order it lists them.
  List<int> get universityIds => [for (final item in items) item.universityId];
}

/// One university of an accepted application.
@Freezed(toJson: false)
abstract class SubmittedItemModel with _$SubmittedItemModel {
  /// Creates a [SubmittedItemModel].
  const factory SubmittedItemModel({
    required int universityId,
    int? programId,
    String? programName,
    String? universityName,
  }) = _SubmittedItemModel;

  /// Parses one item.
  factory SubmittedItemModel.fromJson(Map<String, dynamic> json) =>
      _$SubmittedItemModelFromJson(json);
}
