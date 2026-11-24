import 'package:flutter/widgets.dart';

/// A sheet's body text with its first [emphasis] set in [emphasisStyle]:
/// the frames' inline `<b>` naming a programme (AP.2, F.9).
///
/// Shared by the confirmation and account sheets. [emphasis] null or empty,
/// or a part [body] doesn't contain, shows [body] plain.
class EmphasisedBody extends StatelessWidget {
  /// Creates the text.
  const EmphasisedBody({
    required this.body,
    required this.emphasis,
    required this.style,
    required this.emphasisStyle,
    super.key,
  });

  /// The whole text.
  final String body;

  /// The part of [body] to emphasise, or null for none.
  final String? emphasis;

  /// The body's style.
  final TextStyle style;

  /// The emphasised part's style.
  final TextStyle emphasisStyle;

  @override
  Widget build(BuildContext context) {
    final emphasis = this.emphasis;
    final at = emphasis == null || emphasis.isEmpty
        ? -1
        : body.indexOf(emphasis);
    if (emphasis == null || at < 0) return Text(body, style: style);
    final end = at + emphasis.length;
    // The style goes on the Text, not the span, so the phone's bold-text
    // setting still applies to it.
    return Text.rich(
      style: style,
      TextSpan(
        children: [
          TextSpan(text: body.substring(0, at)),
          TextSpan(text: emphasis, style: emphasisStyle),
          TextSpan(text: body.substring(end)),
        ],
      ),
    );
  }
}
