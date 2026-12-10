import 'package:equatable/equatable.dart';

/// A web page the Settings rows open (spec 009 US10, research R14).
class LinkTarget extends Equatable {
  /// A page that opens inside the app, in the in-app browser (Privacy
  /// policy, Terms of use; spec 003's way).
  const LinkTarget.inApp(this.url) : inApp = true;

  /// A page that opens outside the app, in the browser or the store app
  /// (Rate ApplyUni).
  const LinkTarget.external(this.url) : inApp = false;

  /// The address to open.
  final Uri url;

  /// Whether it opens in the in-app browser rather than another app.
  final bool inApp;

  @override
  List<Object?> get props => [url, inApp];
}
