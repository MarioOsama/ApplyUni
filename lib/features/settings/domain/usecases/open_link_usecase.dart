import 'package:apply_uni_app/features/settings/domain/entities/link_target.dart';
import 'package:apply_uni_app/features/settings/domain/repositories/link_launcher.dart';

/// Opens Privacy policy, Terms of use or the store page for Rate (spec 009
/// US10, FR-047, FR-048).
///
/// It never throws: a page that can't open, whether the launcher said no or
/// threw, answers `false`, and the screen shows its toast.
class OpenLinkUseCase {
  /// Creates the use case over [launcher].
  const OpenLinkUseCase(LinkLauncher launcher) : _launcher = launcher;

  final LinkLauncher _launcher;

  /// Opens [target]; true when it opened.
  Future<bool> call(LinkTarget target) async {
    try {
      return await _launcher.open(target);
    } on Object {
      return false;
    }
  }
}
