import 'package:freezed_annotation/freezed_annotation.dart';

part 'submit_application_response_model.freezed.dart';
part 'submit_application_response_model.g.dart';

/// `data` of an accepted `Application/apply` (captured 2026-11-10,
/// `test/fixtures/api/apply/apply_success_200.json` and
/// `apply_updated_200.json`; data-model §2.5).
///
/// Only [id] and [uniId] are used. [uniName] joins names with commas, which
/// names can contain, so names come from the catalogue instead; [updated]
/// means "replaced" on today's one-application server and is ignored
/// (research R7).
@Freezed(toJson: false)
abstract class SubmitApplicationResponseModel
    with _$SubmitApplicationResponseModel {
  /// Creates a [SubmitApplicationResponseModel].
  const factory SubmitApplicationResponseModel({
    required String id,
    required String uniId,
    String? uniName,
    bool? updated,
  }) = _SubmitApplicationResponseModel;

  const SubmitApplicationResponseModel._();

  /// Parses `data`.
  factory SubmitApplicationResponseModel.fromJson(Map<String, dynamic> json) =>
      _$SubmitApplicationResponseModelFromJson(json);

  /// [uniId]'s university ids (`"1,5"`), trimmed; parts that aren't numbers
  /// are dropped.
  List<int> get universityIds => [
    for (final part in uniId.split(',')) ?int.tryParse(part.trim()),
  ];
}
