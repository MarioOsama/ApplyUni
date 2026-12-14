import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// "By creating an account you agree to our Terms and Privacy Policy."
/// under the Create account button (A.3, FR-010).
///
/// "Terms" and "Privacy Policy" are links with full 48 tap targets
/// (FR-038): each is an `AppTextLink` placed inside the sentence, so a
/// line that holds one is as tall as the target, instead of the links
/// being text spans no finger or screen reader can aim at. The sentence
/// comes from one l10n string with `{terms}` and `{privacy}`, so each
/// language keeps its own word order.
///
/// When a link can't be opened, [linkFailed] shows the l10n message
/// under the sentence, announced as it appears; the form keeps its values.
class ConsentLine extends StatelessWidget {
  /// Creates the line.
  const ConsentLine({
    required this.onTerms,
    required this.onPrivacy,
    this.linkFailed = false,
    this.whenContinuing = false,
    super.key,
  });

  /// Opens the Terms.
  final VoidCallback onTerms;

  /// Opens the Privacy Policy.
  final VoidCallback onPrivacy;

  /// Whether the last link failed to open.
  final bool linkFailed;

  /// Whether the sentence says "By continuing …" (Complete your account,
  /// A.17) instead of "By creating an account …".
  final bool whenContinuing;

  // Stand-ins for the placeholders, from the private-use area, so they
  // can't appear in a translation.
  static const String _terms = '\u{E000}';
  static const String _privacy = '\u{E001}';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final style = context.appText.bodyNote.copyWith(
      color: colors.textSecondary,
    );
    final sentence = whenContinuing
        ? l10n.completeAccountConsent(_terms, _privacy)
        : l10n.signUpConsent(_terms, _privacy);

    InlineSpan link(String label, VoidCallback onTap) => WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: AppTextLink(label: label, onTap: onTap),
    );

    final spans = <InlineSpan>[];
    final buffer = StringBuffer();
    void flush() {
      if (buffer.isEmpty) return;
      spans.add(TextSpan(text: buffer.toString()));
      buffer.clear();
    }

    for (final char in sentence.split('')) {
      if (char == _terms || char == _privacy) {
        flush();
        spans.add(
          char == _terms
              ? link(l10n.signUpConsentTerms, onTerms)
              : link(l10n.signUpConsentPrivacy, onPrivacy),
        );
      } else {
        buffer.write(char);
      }
    }
    flush();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s6,
      children: [
        Text.rich(
          TextSpan(children: spans),
          style: style,
          textAlign: TextAlign.center,
        ),
        if (linkFailed)
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.linkOpenFailed,
              textAlign: TextAlign.center,
              style: context.appText.message.copyWith(color: colors.error),
            ),
          ),
      ],
    );
  }
}
