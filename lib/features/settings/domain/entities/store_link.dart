import 'package:apply_uni_app/core/config/app_contacts.dart';

/// Where Rate ApplyUni goes (spec 009, research R14, FR-049).
abstract final class StoreLink {
  /// The page that asks for a review on the running platform's store, or
  /// null while its id in [contacts] is empty (spec 010 fills them), so the
  /// row stays hidden rather than opening a wrong page.
  ///
  /// [isIos] picks the App Store; any other platform is Android.
  static Uri? ratePage(AppContacts contacts, {required bool isIos}) {
    if (isIos) {
      final id = contacts.appStoreId.trim();
      if (id.isEmpty) return null;
      return Uri.https('apps.apple.com', '/app/id$id', {
        'action': 'write-review',
      });
    }
    final package = contacts.playPackage.trim();
    if (package.isEmpty) return null;
    return Uri.https('play.google.com', '/store/apps/details', {
      'id': package,
    });
  }
}
