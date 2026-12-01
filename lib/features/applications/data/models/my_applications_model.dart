import 'package:apply_uni_app/features/applications/data/models/application_model.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'my_applications_model.freezed.dart';
part 'my_applications_model.g.dart';

/// The `data` of `GET Application/mine`: `{fullName, phone, countryCode,
/// applications}` (spec 007 data-model §1.2;
/// `test/fixtures/api/applications/mine_*.json`, 2026-11-25).
///
/// Only `applications` is mapped. The top-level details are the latest
/// send's, which may not match an older application, so they are never
/// shown.
@Freezed(toJson: false)
abstract class MyApplicationsModel with _$MyApplicationsModel {
  /// Creates a [MyApplicationsModel].
  const factory MyApplicationsModel({
    String? fullName,
    String? phone,
    String? countryCode,
    @Default(<ApplicationModel>[]) List<ApplicationModel> applications,
  }) = _MyApplicationsModel;

  const MyApplicationsModel._();

  /// Parses the reply's `data`: a `data` that is not an object throws a
  /// [FormatException], which the API client turns into a parse failure.
  factory MyApplicationsModel.fromData(Object? data) => switch (data) {
    final Map<String, dynamic> map => MyApplicationsModel.fromJson(map),
    _ => throw const FormatException('Expected a JSON object'),
  };

  /// Parses the reply's `data` object.
  factory MyApplicationsModel.fromJson(Map<String, dynamic> json) =>
      _$MyApplicationsModelFromJson(json);

  /// The applications in the server's order (newest first); the app doesn't
  /// re-sort. Throws a [FormatException] for an application with no
  /// readable date (see [ApplicationModel.toEntity]).
  List<ApplicationSummary> toEntity() => [
    for (final application in applications) application.toEntity(),
  ];

  // The name, phone and country code are the student's personal data
  // (FR-030).
  @override
  String toString() =>
      'MyApplicationsModel(applications: ${applications.length})';
}
