import 'package:apply_uni_app/features/settings/domain/entities/link_target.dart';

/// Opens a web page for a [LinkTarget] (spec 009 US10).
// A contract the data layer implements, like the repositories.
// ignore: one_member_abstracts
abstract interface class LinkLauncher {
  /// Opens [target] and answers whether a browser or app took it. It may
  /// throw when the platform fails; the use case treats that as "could not
  /// open".
  Future<bool> open(LinkTarget target);
}
