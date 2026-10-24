// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ApplyUni';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeFoundationReady => 'The app foundation is ready.';

  @override
  String get languageSwitchLabel => 'App language';

  @override
  String get testErrorButtonLabel => 'Send test error';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get errorNetwork =>
      'No internet connection. Check your connection and try again.';

  @override
  String get errorTimeout =>
      'The server is taking too long to respond. Please try again.';

  @override
  String get errorUnauthorized =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorRequestRejected =>
      'We couldn\'t complete your request. Please try again.';

  @override
  String get errorServer =>
      'Something went wrong on our side. Please try again later.';

  @override
  String get errorValidation =>
      'Some information is missing or invalid. Please check and try again.';

  @override
  String get errorStorage => 'We couldn\'t access data saved on this device.';

  @override
  String get errorUnknown => 'Something unexpected happened. Please try again.';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundMessage =>
      'This page doesn\'t exist or is no longer available.';

  @override
  String get goHome => 'Go home';

  @override
  String get offlineBanner => 'You\'re offline';
}
