import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/app_banner.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_rejection.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/file_size_text.dart';
import 'package:flutter/widgets.dart';

/// D.6: the danger banner at the top of My documents saying why a picked
/// file was refused on the phone. Nothing was uploaded.
///
/// There are three wordings, one per [FileRejection]. The too-big one names
/// the file ([name], left to right) and its size ("8.4 MB", rounded up, in
/// Western digits); the other two don't need the name.
class FileRejectedBanner extends StatelessWidget {
  /// Creates the banner for [rejection] of the file called [name].
  const FileRejectedBanner({
    required this.rejection,
    required this.name,
    super.key,
  });

  /// Why the file was refused.
  final FileRejection rejection;

  /// The refused file's name, shown only in the too-big wording.
  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (rejection) {
      UnsupportedType() => AppBanner.error(
        title: l10n.documentsRejectedTypeTitle,
        body: l10n.documentsRejectedTypeBody,
      ),
      TooBig(:final sizeBytes) => AppBanner.error(
        title: l10n.documentsRejectedBigTitle,
        body: l10n.documentsRejectedBigBody(
          ltr(name),
          ltr(formatFileSizeMb(sizeBytes)),
        ),
      ),
      Unusable() => AppBanner.error(
        title: l10n.documentsRejectedUnusableTitle,
        body: l10n.documentsRejectedUnusableBody,
      ),
    };
  }
}
