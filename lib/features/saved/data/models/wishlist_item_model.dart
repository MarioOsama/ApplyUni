import 'package:apply_uni_app/core/network/image_url.dart';
import 'package:apply_uni_app/features/saved/data/models/wishlist_date.dart';
import 'package:apply_uni_app/features/saved/data/models/wishlist_program_model.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'wishlist_item_model.freezed.dart';
part 'wishlist_item_model.g.dart';

/// One item of `GET Wishlist` (captured 2026-11-10,
/// `wishlist_list_three_200.json`; data-model §3.1).
@Freezed(toJson: false)
abstract class WishlistItemModel with _$WishlistItemModel {
  /// Creates a [WishlistItemModel].
  ///
  /// [program] is null when the programme left the catalogue: **PROVISIONAL**,
  /// never captured (`wishlist_item_null_program_PROVISIONAL.json`).
  const factory WishlistItemModel({
    required int id,
    required int programId,
    required String createdDate,
    WishlistProgramModel? program,
  }) = _WishlistItemModel;

  const WishlistItemModel._();

  /// Parses one item.
  factory WishlistItemModel.fromJson(Map<String, dynamic> json) =>
      _$WishlistItemModelFromJson(json);

  /// The items in the reply's `data`, as the server sent them. Anything
  /// but a list of objects throws a [FormatException], which the API
  /// client turns into a parse failure.
  static List<WishlistItemModel> listFromData(Object? data) => switch (data) {
    final List<dynamic> items => [
      for (final item in items)
        if (item is Map<String, dynamic>)
          WishlistItemModel.fromJson(item)
        else
          throw const FormatException('Expected a JSON object'),
    ],
    _ => throw const FormatException('Expected a list'),
  };

  /// The row for the Saved list, or null when [program] is null (the row
  /// is dropped: there is nothing to show). Text is trimmed, the logo goes
  /// through the shared image rule and the fee stays as sent.
  SavedProgramme? toEntity() {
    final summary = program;
    if (summary == null) return null;
    return SavedProgramme(
      entryId: id,
      programmeId: programId,
      savedAt: parseWishlistDate(createdDate),
      name: summary.name.trim(),
      universityId: summary.universityId,
      universityName: summary.universityName.trim(),
      universityLogoUrl: CatalogueImageUrl.resolve(summary.universityLogoUrl),
      fee: _trimmedOrNull(summary.feePerYear),
      levelId: summary.degreeId,
      levelName: _trimmedOrNull(summary.degreeName),
      departmentId: summary.departmentId,
      departmentName: _trimmedOrNull(summary.departmentName),
    );
  }

  /// The rows of [items], in the server's order, without the items whose
  /// programme is gone.
  static List<SavedProgramme> toEntities(List<WishlistItemModel> items) => [
    for (final item in items) ?item.toEntity(),
  ];

  /// The programme ids of the items in [items] whose programme is gone
  /// (`program` is null), in the server's order: the rows [toEntities]
  /// drops. **PROVISIONAL**, like the shape itself.
  static List<int> leftCatalogueIds(List<WishlistItemModel> items) => [
    for (final item in items)
      if (item.program == null) item.programId,
  ];

  static String? _trimmedOrNull(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
