import 'package:flutter/widgets.dart';

/// The shared sample content of the gallery (FR-047), so every section
/// shows the same awkward cases and none invents its own.
///
/// English literals: the gallery is dev-only and never localized (R15).
abstract final class GallerySamples {
  /// A mixed-script name, Arabic with a Latin acronym, which exercises
  /// bidi isolation.
  static const String mixedScriptName = 'جامعة APU';

  /// A long English label that must truncate or wrap, never overflow.
  static const String longEnglishLabel =
      'Bachelor of Science in Computer Science and Artificial Intelligence '
      'with a Year in Industry';

  /// A long Arabic label that must truncate or wrap, never overflow.
  static const String longArabicLabel =
      'بكالوريوس العلوم في علوم الحاسوب والذكاء الاصطناعي مع سنة تدريبية '
      'في الصناعة';

  /// A missing image: `null` makes components show their placeholder.
  static const ImageProvider? missingImage = null;

  /// A broken image: the asset does not exist, so loading fails and
  /// components show their error placeholder.
  static const ImageProvider brokenImage = AssetImage(
    'assets/images/brand/missing.png',
  );

  /// The bundled brand logo, the sample for a working image.
  static const ImageProvider logoImage = AssetImage(
    'assets/images/brand/applyuni_logo_fullcolour.png',
  );

  /// A typical university name.
  static const String universityName = 'Asia Pacific University';

  /// A typical city and country.
  static const String cityCountry = 'Kuala Lumpur, Malaysia';

  /// A typical tuition fee.
  static const String fee = '£12,500';

  /// A typical date.
  static final DateTime date = DateTime(2026, 9, 15);

  /// A typical programme name.
  static const String programmeName = 'BSc Computer Science';

  /// A typical stored document's file name.
  static const String fileName = 'high-school-transcript.pdf';

  /// A second file name, for a row of another kind.
  static const String imageFileName = 'passport.jpg';

  /// A 120-character file name with no spaces: it must ellipsise, never
  /// overflow.
  static const String longFileName =
      'a-very-long-file-name-that-has-no-spaces-and-nowhere-to-break-'
      'so-it-must-be-cut-with-an-ellipsis-at-the-end-of-a-row.pdf';
}
