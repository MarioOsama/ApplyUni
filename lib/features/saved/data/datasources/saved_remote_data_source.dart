import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/features/saved/data/models/wishlist_entry_model.dart';
import 'package:apply_uni_app/features/saved/data/models/wishlist_item_model.dart';

/// The `Wishlist` endpoints of the Abeer System API (spec 006,
/// contracts/apply-saved-api.md §1).
///
/// Every call carries the session's token, so a 401 is an expiry. Every
/// method throws the client's typed `AppException`s and nothing else.
class SavedRemoteDataSource {
  /// Creates the data source over [_client].
  const SavedRemoteDataSource(this._client);

  final ApiClient _client;

  /// The server's message when the programme to save doesn't exist.
  static const String programmeNotFoundMessage = 'Program not found.';

  /// The server's message when the programme to remove isn't saved.
  static const String notInWishlistMessage = 'Program is not in the wishlist.';

  /// The student's saved programmes, newest first (`GET Wishlist`).
  Future<List<WishlistItemModel>> list() => _client.get(
    ApiEndpoints.wishlist,
    parse: WishlistItemModel.listFromData,
  );

  /// Saves programme [programmeId] (`POST Wishlist/{id}`, no body).
  ///
  /// Saving again answers the same entry. Null means the server answered
  /// 400 "Program not found.": the programme left the catalogue (read here
  /// so the repository doesn't depend on the server's wording). Every
  /// other failure is thrown as the client maps it.
  Future<WishlistEntryModel?> add(int programmeId) async {
    try {
      return await _client.post(
        ApiEndpoints.wishlistProgram(programmeId),
        parse: (json) => switch (json) {
          final Map<String, dynamic> map => WishlistEntryModel.fromJson(map),
          _ => throw const FormatException('Expected a JSON object'),
        },
      );
    } on ServerException catch (e) {
      if (_is400(e, programmeNotFoundMessage)) return null;
      rethrow;
    }
  }

  /// Removes programme [programmeId] (`DELETE Wishlist/{id}`).
  ///
  /// 400 "Program is not in the wishlist." counts as removed: it is already
  /// gone. Every other failure is thrown as the client maps it.
  Future<void> remove(int programmeId) async {
    try {
      await _client.delete<void>(
        ApiEndpoints.wishlistProgram(programmeId),
        parse: (_) {},
      );
    } on ServerException catch (e) {
      if (_is400(e, notInWishlistMessage)) return;
      rethrow;
    }
  }

  static bool _is400(ServerException e, String message) =>
      e.statusCode == 400 &&
      e.message?.trim().toLowerCase() == message.toLowerCase();
}
