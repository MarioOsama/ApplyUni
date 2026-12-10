import 'package:apply_uni_app/features/settings/domain/entities/contact_target.dart';

/// Opens the app behind a [ContactTarget] (spec 009, US8).
// A contract the data layer implements, like the repositories.
// ignore: one_member_abstracts
abstract interface class ContactLauncher {
  /// Opens [target] and answers whether an app took it. It may throw when
  /// the platform fails; the use case treats that as "could not open".
  Future<bool> open(ContactTarget target);
}
