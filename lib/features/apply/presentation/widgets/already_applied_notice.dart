import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// The note at the top of Review when some chosen universities already
/// have this application (FR-017, US5).
///
/// Information, not an error: nothing blocks Send. It is drawn from tokens,
/// with no Claude Design frame (approved in the plan), as the guidance
/// card, [AppBanner.info].
class AlreadyAppliedNotice extends StatelessWidget {
  /// Creates the notice naming [universityNames], in the order picked.
  const AlreadyAppliedNotice({required this.universityNames, super.key});

  /// The marked universities' names; never empty.
  final List<String> universityNames;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Each name keeps its own direction inside the sentence.
    final names = universityNames.map(isolate).join(l10n.listSeparator);
    return AppBanner.info(
      body: l10n.applyAlreadyAppliedNotice(universityNames.length, names),
    );
  }
}
