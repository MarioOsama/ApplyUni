import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/field_icons.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../catalogue_fields.dart';

void main() {
  group('fieldIcon (R5)', () {
    final rows = {
      'accounting, banking, finance': AppIcons.landmark,
      'architecture & built environment': AppIcons.building2,
      'computing, technology & games development programmes': AppIcons.cpu,
      'tourism': AppIcons.plane,
      'business, management, marketing': AppIcons.briefcase,
      'engineering': AppIcons.cog,
      'medicine': AppIcons.stethoscope,
      'law': AppIcons.scale,
      'teaching': AppIcons.graduationCap,
      'science': AppIcons.flaskConical,
      'media and communication': AppIcons.megaphone,
      'psychology': AppIcons.brain,
      'sport studies': AppIcons.trophy,
      'economics': AppIcons.chartLine,
      'art, design, multimedia': AppIcons.palette,
    };
    for (final MapEntry(:key, :value) in rows.entries) {
      test('"$key"', () => expect(fieldIcon(key), value));
    }

    test('the typo keeps its icon', () {
      expect(fieldIcon('buissness administration'), AppIcons.briefcase);
    });

    test('an unknown key gets book-open', () {
      expect(fieldIcon('astronomy'), AppIcons.bookOpen);
      expect(fieldIcon(''), AppIcons.bookOpen);
    });

    test('a keyword matches only at the start of a word', () {
      expect(fieldIcon('earth studies'), AppIcons.bookOpen);
      expect(fieldIcon('nanotechnology'), AppIcons.bookOpen);
    });

    // Every captured field, once, so a new row can't quietly move one
    // (the names holding two keywords are the ones that matter).
    test('the 40 captured fields', () {
      final icons = {
        for (final field in capturedFields()) field.key: fieldIcon(field.key),
      };
      expect(icons, hasLength(40));
      expect(icons, {
        'accounting, banking, finance': AppIcons.landmark,
        'agriculture': AppIcons.flaskConical,
        'architecture & built environment': AppIcons.building2,
        'art, design, multimedia': AppIcons.palette,
        'artificial intelligence': AppIcons.cpu,
        'biomedical': AppIcons.stethoscope,
        'biotechnology': AppIcons.flaskConical,
        'buissness administration': AppIcons.briefcase,
        'business, management, marketing': AppIcons.briefcase,
        'childhood education': AppIcons.graduationCap,
        'cinematography': AppIcons.palette,
        'computing, technology & games development programmes': AppIcons.cpu,
        'culinary management': AppIcons.plane,
        'dentistry': AppIcons.stethoscope,
        'economics': AppIcons.chartLine,
        'education, psychology': AppIcons.graduationCap,
        'engineering': AppIcons.cog,
        'fashion design': AppIcons.palette,
        'health': AppIcons.stethoscope,
        'human resource': AppIcons.briefcase,
        'information & communication technology': AppIcons.cpu,
        'interior design': AppIcons.building2,
        'international relations': AppIcons.scale,
        'law': AppIcons.scale,
        'logistics management': AppIcons.briefcase,
        'marketing management': AppIcons.briefcase,
        'media and communication': AppIcons.megaphone,
        'medicine': AppIcons.stethoscope,
        'microbiology': AppIcons.flaskConical,
        'non-engineering': AppIcons.bookOpen,
        'nursing': AppIcons.stethoscope,
        'open & distance learning': AppIcons.graduationCap,
        'pharmacy': AppIcons.stethoscope,
        'philosophy': AppIcons.brain,
        'physiotherapy': AppIcons.stethoscope,
        'psychology': AppIcons.brain,
        'science': AppIcons.flaskConical,
        'sport studies': AppIcons.trophy,
        'teaching': AppIcons.graduationCap,
        'tourism': AppIcons.plane,
      });
    });
  });
}
