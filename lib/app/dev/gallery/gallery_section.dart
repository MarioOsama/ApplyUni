import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// How a specimen relates to the Claude Design export (US4 rules).
enum GalleryTag {
  /// A state the export does not draw; its look is derived (FR-051).
  derived('derived'),

  /// A deliberate deviation from the export (FR-040 to FR-043).
  deviation('Δ');

  const GalleryTag(this.label);

  /// The chip text.
  final String label;
}

/// A titled block of specimens in the dev gallery.
///
/// Titles and labels are English literals: the gallery is never
/// user-facing (R15).
class GallerySection extends StatelessWidget {
  /// Creates a section named [title] holding [children].
  const GallerySection({
    required this.title,
    this.children = const [],
    super.key,
  });

  /// The section heading, which the gallery tests look for.
  final String title;

  /// The specimens, usually [GallerySpecimen]s.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: context.appText.heading),
        ),
        for (final child in children) ...[
          SizedBox(height: AppSpacing.s12),
          child,
        ],
        SizedBox(height: AppSpacing.sectionGap),
      ],
    );
  }
}

/// One labelled specimen: a caption, an optional "derived" or "Δ" tag, and
/// the [child] it shows.
class GallerySpecimen extends StatelessWidget {
  /// Creates a specimen captioned [label].
  const GallerySpecimen({
    required this.label,
    required this.child,
    this.tag,
    super.key,
  });

  /// The caption, such as `primary, pressed`.
  final String label;

  /// Marks the specimen derived or a deviation; null for none.
  final GalleryTag? tag;

  /// The component or token shown.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final tag = this.tag;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(label, style: text.caption),
            if (tag != null) AppChip.tagNeutral(label: tag.label),
          ],
        ),
        SizedBox(height: AppSpacing.s6),
        child,
      ],
    );
  }
}
