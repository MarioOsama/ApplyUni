/// Golden tests for the text fields (spec 002, T095), in English and Arabic.
///
/// Linux only: font rasterization differs per OS, so baselines made on
/// Windows or macOS never match CI (research R16). Regenerate them in the
/// CI image with the Docker command in quickstart §5.
@Tags(['golden'])
library;

import 'package:apply_uni_app/core/widgets/app_phone_field.dart';
import 'package:apply_uni_app/core/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'golden_helpers.dart';

/// Empty, valid, error, helper and disabled fields, plus a phone field.
List<Widget> _fields(String language) {
  final en = language == 'en';
  return [
    AppTextField(
      label: en ? 'Full name' : 'الاسم الكامل',
      hint: en ? 'As in your passport' : 'كما في جواز السفر',
    ),
    AppTextField(
      label: en ? 'Email' : 'البريد الإلكتروني',
      hint: 'name@example.com',
      isValid: true,
      helperText: en ? 'We never share it' : 'لن نشاركه مع أحد',
    ),
    AppTextField(
      label: en ? 'Password' : 'كلمة المرور',
      errorText: en ? 'Use at least 8 characters' : 'استخدم 8 أحرف على الأقل',
    ),
    AppTextField(
      label: en ? 'Nationality' : 'الجنسية',
      hint: en ? 'Not editable' : 'غير قابل للتعديل',
      enabled: false,
    ),
    AppPhoneField(
      label: en ? 'Phone' : 'رقم الهاتف',
      countryCode: '+20',
      hint: '100 000 0000',
    ),
  ];
}

void main() {
  for (final language in ['en', 'ar']) {
    testWidgets(
      'fields golden ($language)',
      (tester) async {
        await pumpGolden(
          tester,
          locale: Locale(language),
          height: 720,
          children: _fields(language),
        );
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/fields_$language.png'),
        );
      },
      skip: goldenSkip,
    );
  }
}
