import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// The gallery's "Fields" section.
class FieldsSection extends StatefulWidget {
  /// Creates the section.
  const FieldsSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'Fields';

  @override
  State<FieldsSection> createState() => _FieldsSectionState();
}

class _FieldsSectionState extends State<FieldsSection> {
  static const _email = 'maro@example.com';
  static const _phoneNumber = '7700 900123';

  // Controllers are owned here so a rebuild never resets the sample values;
  // one per field because a controller cannot be shared by two fields.
  late final List<TextEditingController> _controllers = [
    for (final text in [
      _email, // 0 value
      _email, // 1 focus
      'maro@', // 2 error
      _email, // 3 valid
      _email, // 4 disabled
      _phoneNumber, // 5 phone picker
      _phoneNumber, // 6 phone fixed
      _phoneNumber, // 7 phone disabled
      '', // 8 lineStrong
      'Pa55-word', // 9 password
      'Pa55-word', // 10 password error
      'Pa55-word', // 11 password disabled
    ])
      TextEditingController(text: text),
  ];

  // The live code field's value: it is controlled by its owner.
  String _code = '';

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controllers;
    return GallerySection(
      title: FieldsSection.sectionTitle,
      children: [
        const GallerySpecimen(
          label: 'AppTextField: default (empty)',
          child: AppTextField(
            label: 'Email',
            keyboardType: TextInputType.emailAddress,
          ),
        ),
        GallerySpecimen(
          label: 'With a value',
          child: AppTextField(
            label: 'Email',
            keyboardType: TextInputType.emailAddress,
            controller: c[0],
          ),
        ),
        const GallerySpecimen(
          label: 'With a placeholder',
          child: AppTextField(
            label: 'Email',
            keyboardType: TextInputType.emailAddress,
            hint: 'name@example.com',
          ),
        ),
        GallerySpecimen(
          label: 'Focus (forced)',
          child: ForcedInteractionState(
            states: const {WidgetState.focused},
            child: AppTextField(
              label: 'Email',
              keyboardType: TextInputType.emailAddress,
              controller: c[1],
            ),
          ),
        ),
        GallerySpecimen(
          label: 'Error',
          child: AppTextField(
            label: 'Email',
            keyboardType: TextInputType.emailAddress,
            controller: c[2],
            errorText: 'Enter a valid email address',
          ),
        ),
        GallerySpecimen(
          label: 'Valid',
          child: AppTextField(
            label: 'Email',
            keyboardType: TextInputType.emailAddress,
            controller: c[3],
            isValid: true,
          ),
        ),
        const GallerySpecimen(
          label: 'Helper text',
          tag: GalleryTag.derived,
          child: AppTextField(
            label: 'Email',
            keyboardType: TextInputType.emailAddress,
            helperText: 'We never share your email.',
          ),
        ),
        GallerySpecimen(
          label: 'Disabled',
          tag: GalleryTag.derived,
          child: AppTextField(
            label: 'Email',
            keyboardType: TextInputType.emailAddress,
            controller: c[4],
            enabled: false,
          ),
        ),
        GallerySpecimen(
          label: 'Resting border is lineStrong (accepted deviation)',
          tag: GalleryTag.deviation,
          child: AppTextField(label: 'Full name', controller: c[8]),
        ),
        const GallerySpecimen(
          label: 'AppPasswordField: empty (A.10)',
          child: AppPasswordField(label: 'Password'),
        ),
        GallerySpecimen(
          label: 'AppPasswordField: with helper (A.3; tap the eye)',
          child: AppPasswordField(
            label: 'Password',
            controller: c[9],
            helperText: 'At least 6 characters',
          ),
        ),
        GallerySpecimen(
          label: 'AppPasswordField: error',
          child: AppPasswordField(
            label: 'Password',
            controller: c[10],
            errorText: 'Use at least 6 characters.',
          ),
        ),
        const GallerySpecimen(
          label: 'AppChecklist: password rules, partly met (A.14)',
          child: AppChecklist(
            items: [
              AppChecklistItem(label: 'At least 6 characters', met: true),
              AppChecklistItem(label: 'A capital letter (A–Z)', met: false),
              AppChecklistItem(label: 'A small letter (a–z)', met: true),
              AppChecklistItem(label: 'A number (0–9)', met: true),
              AppChecklistItem(label: 'A symbol, such as _ or !', met: false),
            ],
          ),
        ),
        GallerySpecimen(
          label: 'AppPasswordField: disabled',
          tag: GalleryTag.derived,
          child: AppPasswordField(
            label: 'Password',
            controller: c[11],
            enabled: false,
          ),
        ),
        GallerySpecimen(
          label: 'AppPhoneField: with a country picker',
          child: AppPhoneField(
            label: 'Phone',
            countryCode: '+44',
            controller: c[5],
            onCountryCodeTap: () {},
          ),
        ),
        GallerySpecimen(
          label: 'AppPhoneField: fixed code, no picker',
          child: AppPhoneField(
            label: 'Phone',
            countryCode: '+44',
            controller: c[6],
          ),
        ),
        GallerySpecimen(
          label: 'AppPhoneField: error',
          child: AppPhoneField(
            label: 'Phone',
            countryCode: '+44',
            onCountryCodeTap: () {},
            errorText: 'Enter a valid phone number',
          ),
        ),
        GallerySpecimen(
          label: 'AppPhoneField: disabled',
          tag: GalleryTag.derived,
          child: AppPhoneField(
            label: 'Phone',
            countryCode: '+44',
            controller: c[7],
            enabled: false,
          ),
        ),
        GallerySpecimen(
          label: 'AppOtpField: live (A.7; type, paste "481-516", delete)',
          child: AppOtpField(
            length: 6,
            value: _code,
            onChanged: (code) => setState(() => _code = code),
            semanticLabel: 'Code',
            autofocus: false,
          ),
        ),
        GallerySpecimen(
          label: 'AppOtpField: partly filled',
          child: AppOtpField(
            length: 6,
            value: '481',
            onChanged: (_) {},
            semanticLabel: 'Code',
            autofocus: false,
          ),
        ),
        GallerySpecimen(
          label: 'AppOtpField: error',
          tag: GalleryTag.derived,
          child: AppOtpField(
            length: 6,
            value: '',
            onChanged: (_) {},
            hasError: true,
            semanticLabel: 'Code',
            autofocus: false,
          ),
        ),
        GallerySpecimen(
          label: 'AppOtpField: disabled (checking)',
          tag: GalleryTag.derived,
          child: AppOtpField(
            length: 6,
            value: '481516',
            onChanged: (_) {},
            enabled: false,
            semanticLabel: 'Code',
            autofocus: false,
          ),
        ),
      ],
    );
  }
}
