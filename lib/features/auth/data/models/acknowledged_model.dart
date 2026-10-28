import 'package:apply_uni_app/core/error/exceptions.dart';

/// The `data` of a reply that only says "done": `true` (spec 004
/// data-model §4).
///
/// The four recovery and change-password success replies all carry
/// `data: true` (research R1, `*_success_200.json`). Anything else is a
/// [ParseException], so a changed reply can't pass silently as a success.
class AcknowledgedModel {
  const AcknowledgedModel._();

  /// Checks [data], the unwrapped `data` of the reply.
  ///
  /// Throws [ParseException] unless it is exactly `true`.
  factory AcknowledgedModel.fromData(Object? data) {
    if (data != true) throw const ParseException();
    return const AcknowledgedModel._();
  }
}
