import 'package:apply_uni_app/features/settings/domain/entities/contact_target.dart';
import 'package:apply_uni_app/features/settings/domain/repositories/contact_launcher.dart';

/// Opens WhatsApp, the dialler or the mail app on a [ContactTarget] (spec 009,
/// US8, FR-055).
///
/// It never throws and never fails with a server error: there is none. A
/// target that can't open, whether the launcher said no or threw, is the
/// [ContactCouldNotOpen] outcome that the screen turns into the CT.8 toast
/// (FR-056).
class OpenContactPointUseCase {
  /// Creates the use case over [launcher].
  const OpenContactPointUseCase(ContactLauncher launcher)
    : _launcher = launcher;

  final ContactLauncher _launcher;

  /// Opens [target].
  Future<ContactOpenOutcome> call(ContactTarget target) async {
    try {
      return await _launcher.open(target)
          ? const ContactOpened()
          : ContactCouldNotOpen(target);
    } on Object {
      return ContactCouldNotOpen(target);
    }
  }
}
