import 'package:apply_uni_app/features/catalogue/data/models/programme_model.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_page.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'programme_page_model.freezed.dart';
part 'programme_page_model.g.dart';

/// `GET programs`'s `data`: one page of 15 (captured 2026-11-07,
/// `programs_*.json`). A page past the last answers with `items: []`.
@Freezed(toJson: false)
abstract class ProgrammePageModel with _$ProgrammePageModel {
  /// Creates a [ProgrammePageModel].
  const factory ProgrammePageModel({
    required List<ProgrammeModel> items,
    required int page,
    required int perPage,
    required int total,
    required int lastPage,
  }) = _ProgrammePageModel;

  const ProgrammePageModel._();

  /// Parses one page object.
  factory ProgrammePageModel.fromJson(Map<String, dynamic> json) =>
      _$ProgrammePageModelFromJson(json);

  /// The page, its programmes mapped.
  ProgrammePage toEntity() => ProgrammePage(
    items: [for (final item in items) item.toEntity()],
    page: page,
    lastPage: lastPage,
    total: total,
  );
}
