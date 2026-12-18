import 'package:equatable/equatable.dart';

/// One phone number the app can open in WhatsApp or the dialler (spec 009,
/// research R12).
class ContactPoint extends Equatable {
  /// Creates a point for the country with ISO 3166-1 alpha-2 [countryCode]
  /// (such as `SA`) and the number [e164] (such as `+966535233261`).
  ///
  /// [isMain] marks the company's main line, which lists show first.
  ///
  /// [display] is how the number is written when the phone-number parser's
  /// grouping reads badly (Egypt's and the main line's, ST.9 and ST.10); it
  /// is shown only, never dialled.
  const ContactPoint({
    required this.countryCode,
    required this.e164,
    this.isMain = false,
    this.display,
  });

  /// The country's ISO 3166-1 alpha-2 code. Its name comes from 003's CLDR
  /// asset, in the active language.
  final String countryCode;

  /// The number in E.164 form: `+`, the country code and the number, with no
  /// spaces.
  final String e164;

  /// Whether this is the main line, shown before the country lines.
  final bool isMain;

  /// The number as it is shown, or null to let the parser group [e164].
  final String? display;

  @override
  List<Object?> get props => [countryCode, e164, isMain, display];
}

/// How a student can reach Abeer Education outside the app, and where the
/// app lives in the stores (spec 009, research R12 and R14).
///
/// These are public numbers and addresses, the same in both flavors. They
/// come from applyuni.com/contact, read on 2026-12-08. Change them here only.
///
/// The constructor is const with the real values as defaults, so a test can
/// build another set, for example one with store ids to check that Rate
/// shows.
class AppContacts extends Equatable {
  /// Creates the contact set. Without arguments it is the real one.
  const AppContacts({
    this.whatsApp = defaultWhatsApp,
    this.phones = defaultPhones,
    this.supportEmail = defaultSupportEmail,
    this.appStoreId = defaultAppStoreId,
    this.playPackage = defaultPlayPackage,
  });

  /// The real contact set, for the app.
  static const AppContacts standard = AppContacts();

  /// The WhatsApp numbers, by country.
  static const List<ContactPoint> defaultWhatsApp = [
    ContactPoint(countryCode: 'SA', e164: '+966535233261'),
    ContactPoint(countryCode: 'SA', e164: '+966553051598'),
    ContactPoint(countryCode: 'AE', e164: '+971586463589'),
    ContactPoint(
      countryCode: 'EG',
      e164: '+201118555757',
      display: '+20 111 855 5757',
    ),
    ContactPoint(countryCode: 'SD', e164: '+249967222335'),
    ContactPoint(countryCode: 'MY', e164: '+601128008596'),
    ContactPoint(countryCode: 'MY', e164: '+601127229537'),
  ];

  /// The call numbers: the main line first, then one or more per country.
  ///
  /// Malaysia's is the visible "+60 11-2800 8596" on the page: its `tel:`
  /// link drops digits.
  static const List<ContactPoint> defaultPhones = [
    ContactPoint(
      countryCode: 'AE',
      e164: '+97145850528',
      isMain: true,
      display: '+971 4 585 0528',
    ),
    ContactPoint(countryCode: 'AE', e164: '+971589983341'),
    ContactPoint(
      countryCode: 'EG',
      e164: '+201118555757',
      display: '+20 111 855 5757',
    ),
    ContactPoint(countryCode: 'SA', e164: '+966553051598'),
    ContactPoint(countryCode: 'SA', e164: '+966539356061'),
    ContactPoint(countryCode: 'MY', e164: '+601128008596'),
    ContactPoint(countryCode: 'SD', e164: '+249967222335'),
  ];

  /// The Google Play package of the app (spec 010, research R12). Only the
  /// prod build is published, so the dev flavor's own id is not used here.
  static const String defaultPlayPackage = 'com.abeereducation.applyuni';

  /// The App Store id of the app (Apple ID 6757854719). The iOS app ships as
  /// version 2.0.0 of Abeer's existing "Applyuni" listing, whose bundle id is
  /// `com.abeerEducation` (spec 010, A-164).
  static const String defaultAppStoreId = '6757854719';

  /// The support address the Email button opens.
  static const String defaultSupportEmail = 'contact@applyuni.com';

  /// The WhatsApp numbers, by country.
  final List<ContactPoint> whatsApp;

  /// The call numbers. The main line ([ContactPoint.isMain]) comes first.
  final List<ContactPoint> phones;

  /// The support email address.
  final String supportEmail;

  /// The App Store id of the app. If it is empty on iPhone, Rate ApplyUni is
  /// hidden (FR-049).
  final String appStoreId;

  /// The Google Play package of the app. While it is empty on Android, Rate
  /// ApplyUni is hidden (FR-049).
  final String playPackage;

  @override
  List<Object?> get props => [
    whatsApp,
    phones,
    supportEmail,
    appStoreId,
    playPackage,
  ];
}
