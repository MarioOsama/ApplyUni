import 'package:apply_uni_app/features/saved/data/models/wishlist_date.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'wishlist_entry_model.freezed.dart';
part 'wishlist_entry_model.g.dart';

/// The reply to `POST Wishlist/{programId}`: the saved entry
/// (`test/fixtures/api/saved/wishlist_add_200.json`, 2026-11-10).
///
/// Saving the same programme again answers the same entry.
@Freezed(toJson: false)
abstract class WishlistEntryModel with _$WishlistEntryModel {
  /// Creates a [WishlistEntryModel].
  const factory WishlistEntryModel({
    required int id,
    required int programId,
    required String createdDate,
  }) = _WishlistEntryModel;

  const WishlistEntryModel._();

  /// Parses the reply's `data`.
  factory WishlistEntryModel.fromJson(Map<String, dynamic> json) =>
      _$WishlistEntryModelFromJson(json);

  /// When it was saved, in UTC.
  DateTime get savedAt => parseWishlistDate(createdDate);
}
