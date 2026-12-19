import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:flutter/widgets.dart';

/// A [Text] for caller-supplied content that can be cut with an ellipsis.
///
/// The ellipsis goes at the end of the paragraph, in the paragraph's
/// direction. In the Arabic app an English badge is an RTL paragraph, so
/// the "…" lands on the left and the real cut, on the right, has no marker.
/// This lays the text out in its content's own direction (from its first
/// strong character, [contentDirection]), so English ends in "…" on the
/// right and Arabic on the left, in both app languages.
///
/// Only the layout direction follows the content. The text stays aligned to
/// the ambient start side (right in Arabic, left in English), or to the
/// [textAlign] the call site asks for, so a component looks the same as
/// before. Text with no strong character (digits, symbols) uses the
/// ambient direction.
///
/// Use it only for content the caller supplies; strings the component owns
/// come from `context.l10n` and already match the locale.
class ContentText extends StatelessWidget {
  /// Creates a text showing [data].
  const ContentText(
    this.data, {
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
    super.key,
  });

  /// The text to show, exactly as passed.
  final String data;

  /// The text style, as for [Text.style].
  final TextStyle? style;

  /// How the text aligns in its box. Null, [TextAlign.start] and
  /// [TextAlign.end] resolve against the ambient direction, not the
  /// content's.
  final TextAlign? textAlign;

  /// The line limit, as for [Text.maxLines].
  final int? maxLines;

  /// How a cut is shown, as for [Text.overflow].
  final TextOverflow? overflow;

  /// Whether the text wraps, as for [Text.softWrap].
  final bool? softWrap;

  /// The screen-reader label, as for [Text.semanticsLabel].
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final ambient = Directionality.of(context);
    final isRtl = ambient == TextDirection.rtl;
    // Explicit, because `start` would resolve against the content's direction.
    final align = switch (textAlign) {
      null || TextAlign.start => isRtl ? TextAlign.right : TextAlign.left,
      TextAlign.end => isRtl ? TextAlign.left : TextAlign.right,
      final other => other,
    };
    // The label is set here, in the ambient direction: a `Text` whose
    // direction differs from its surroundings has its semantics label wrapped
    // in embedding marks (U+202A/U+202C), which would show up in merged row
    // labels and in tests.
    return Semantics(
      label: semanticsLabel ?? data,
      textDirection: ambient,
      child: ExcludeSemantics(
        child: Text(
          data,
          style: style,
          textAlign: align,
          textDirection: contentDirection(data) ?? ambient,
          maxLines: maxLines,
          overflow: overflow,
          softWrap: softWrap,
        ),
      ),
    );
  }
}
