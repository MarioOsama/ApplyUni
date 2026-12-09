import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_gradients.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/widgets.dart';

/// The round avatar with a student's initials (spec 009, PR.1, FR-034):
/// white letters on the primary gradient.
///
/// The initials come from [initialsOf]. The avatar is one image to screen
/// readers, read as [semanticLabel] (the letters alone say nothing).
class AppInitialsAvatar extends StatelessWidget {
  /// Creates the avatar for [name].
  ///
  /// [semanticLabel] is the localized "Profile picture of" plus the name; it is
  /// passed in because it needs the active language.
  const AppInitialsAvatar({
    required this.name,
    required this.semanticLabel,
    this.large = false,
    super.key,
  });

  /// The student's full name, as shown beside the avatar.
  final String name;

  /// What a screen reader says for the avatar.
  final String semanticLabel;

  /// Whether the avatar is the larger one Profile details draws (PR.3)
  /// instead of the card's.
  final bool large;

  /// The letters for [name], or `?` when it has none:
  ///
  /// - **Latin** (the first letter is not Arabic): the first letter of the
  ///   first and of the last name part in capitals, so "Layla Al-Sayed" is
  ///   `LA`. A single part gives its first two letters.
  /// - **Arabic**: the first letter of each name part, at most two, with a
  ///   space between so the letters stay apart. The article "ال" is skipped,
  ///   so "ليلى السيد" is `ل س`.
  ///
  /// Parts with no letter (a lone dash or number) are skipped. A name mixing
  /// scripts follows the script of its first letter.
  static String initialsOf(String name) {
    final parts = [
      for (final part in name.trim().split(RegExp(r'\s+')))
        if (_letters(part).isNotEmpty) _letters(part),
    ];
    if (parts.isEmpty) return '?';
    final first = parts.first;
    if (_arabic.hasMatch(first.first)) {
      return parts.take(2).map((part) => _withoutArticle(part).first).join(' ');
    }
    final initials = parts.length == 1
        ? first.take(2).join()
        : first.first + parts.last.first;
    return initials.toUpperCase();
  }

  // "السيد" is the name "Sayed" with the article "ال": its initial is س, as
  // PR.1 draws it, not the article's alef. A part that is only the article
  // keeps it.
  static List<String> _withoutArticle(List<String> letters) =>
      letters.length > 2 &&
          letters[0].startsWith('\u0627') &&
          letters[1].startsWith('\u0644')
      ? letters.sublist(2)
      : letters;

  // The letters of one name part, as whole characters so a combining mark
  // stays with its letter. Digits, hyphens and other marks are dropped.
  static List<String> _letters(String part) => [
    for (final character in part.characters)
      if (_letter.hasMatch(character)) character,
  ];

  static final RegExp _letter = RegExp(r'^\p{L}', unicode: true);
  // The Arabic, Arabic Supplement, Extended-A and presentation-form blocks.
  static final RegExp _arabic = RegExp(
    r'^[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF'
    r'\uFB50-\uFDFF\uFE70-\uFEFF]',
  );

  @override
  Widget build(BuildContext context) {
    final size = large ? AppSizes.avatarLarge : AppSizes.avatar;
    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          gradient: AppGradients.primary,
          shape: BoxShape.circle,
        ),
        // Wide capitals at a large text scale would overflow the circle, so
        // the letters shrink to fit instead.
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.s8),
          child: FittedBox(
            child: Text(
              initialsOf(name),
              maxLines: 1,
              style: context.appText.avatarInitials.copyWith(
                color: AppColors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
