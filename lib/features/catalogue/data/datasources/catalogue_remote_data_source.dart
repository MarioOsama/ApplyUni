import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/features/catalogue/data/models/degree_model.dart';
import 'package:apply_uni_app/features/catalogue/data/models/department_model.dart';
import 'package:apply_uni_app/features/catalogue/data/models/programme_model.dart';
import 'package:apply_uni_app/features/catalogue/data/models/programme_page_model.dart';
import 'package:apply_uni_app/features/catalogue/data/models/university_model.dart';

/// The catalogue endpoints of the Abeer System API (spec 005,
/// contracts/catalogue-api.md §4).
///
/// Every method throws 001's typed `AppException`s and nothing else, and
/// adds no logic: the repository owns the cache, the pool, grouping and the
/// not-found mapping. None of the endpoints is public, so a signed-in
/// student's token is sent and a guest's request goes without one.
class CatalogueRemoteDataSource {
  /// Creates the data source over [_client].
  const CatalogueRemoteDataSource(this._client);

  final ApiClient _client;

  /// Every university, in catalogue order.
  Future<List<UniversityModel>> getUniversities() => _client.get(
    ApiEndpoints.universities,
    parse: (json) => _asList(json, UniversityModel.fromJson),
  );

  /// Every department, one per university and field, as sent.
  Future<List<DepartmentModel>> getDepartments() => _client.get(
    ApiEndpoints.departments,
    parse: (json) => _asList(json, DepartmentModel.fromJson),
  );

  /// Every study level.
  Future<List<DegreeModel>> getDegrees() => _client.get(
    ApiEndpoints.degrees,
    parse: (json) => _asList(json, DegreeModel.fromJson),
  );

  /// One page of 15 programmes, narrowed by whichever of [universityId],
  /// [degreeId], [departmentId] and [query] is set. A null filter isn't
  /// sent.
  ///
  /// [query] is sent as `q`: the server keeps names containing it, case
  /// ignored, but extra spaces in it find nothing (spec 006, research R6).
  Future<ProgrammePageModel> getProgrammes({
    int? universityId,
    int? degreeId,
    int? departmentId,
    String? query,
    int page = 1,
  }) => _client.get(
    ApiEndpoints.programs,
    query: {
      'q': ?query,
      'universityId': ?universityId,
      'degree': ?degreeId,
      'department': ?departmentId,
      'page': page,
    },
    parse: (json) => ProgrammePageModel.fromJson(_asMap(json)),
  );

  /// The programme with [id]. An unknown id answers `400`, thrown as a
  /// `ServerException(400, …)` (the repository reads it as not found).
  Future<ProgrammeModel> getProgramme(int id) => _client.get(
    ApiEndpoints.program(id),
    parse: (json) => ProgrammeModel.fromJson(_asMap(json)),
  );

  static Map<String, dynamic> _asMap(Object? json) => switch (json) {
    final Map<String, dynamic> map => map,
    _ => throw const FormatException('Expected a JSON object'),
  };

  static List<T> _asList<T>(
    Object? json,
    T Function(Map<String, dynamic> json) item,
  ) => switch (json) {
    final List<Object?> list => [for (final entry in list) item(_asMap(entry))],
    _ => throw const FormatException('Expected a JSON list'),
  };
}
