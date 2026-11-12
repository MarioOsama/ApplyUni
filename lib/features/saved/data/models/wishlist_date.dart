/// Reads the `createdDate` of the `Wishlist` replies (spec 006,
/// contracts/apply-saved-api.md §1).
library;

final RegExp _hasOffset = RegExp(r'(Z|[+-]\d{2}:\d{2})$');

/// [value] as a UTC instant.
///
/// The server sends it with an offset on the add reply
/// (`…29.6838456+02:00`) and without one on the list and on a repeated
/// add (`…29.6838456`). With no offset the time is taken as UTC, as the
/// server's clock is presumed to be; the capture can't prove it, and the
/// Saved list only uses the value for its order and a possible "saved on".
///
/// Throws a [FormatException] when [value] is not a date, which the API
/// client turns into a parse failure.
DateTime parseWishlistDate(String value) {
  final text = value.trim();
  return DateTime.parse(_hasOffset.hasMatch(text) ? text : '${text}Z').toUtc();
}
