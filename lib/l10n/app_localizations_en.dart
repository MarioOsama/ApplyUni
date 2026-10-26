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

  @override
  String get tabExplore => 'Explore';

  @override
  String get tabSaved => 'Saved';

  @override
  String get tabApplications => 'Applications';

  @override
  String get tabProfile => 'Profile';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionBack => 'Back';

  @override
  String get actionClose => 'Close';

  @override
  String get actionSave => 'Save';

  @override
  String get actionShare => 'Share';

  @override
  String get notificationsLabel => 'Notifications';

  @override
  String get notificationsUnreadLabel => 'Notifications, new unread';

  @override
  String notificationsUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread notifications',
      one: '1 unread notification',
    );
    return '$_temp0';
  }

  @override
  String get switchLanguageLabel => 'Switch language';

  @override
  String get loadingLabel => 'Loading';

  @override
  String get validLabel => 'Valid';

  @override
  String stepOfTotal(int step, int total) {
    return '$step of $total';
  }

  @override
  String get selectCountryCodeLabel => 'Select country code';

  @override
  String get notificationUnreadLabel => 'Unread';

  @override
  String universityFeeLine(String fee) {
    return 'From $fee / year';
  }

  @override
  String timelineStepDoneLabel(String step) {
    return '$step, completed';
  }

  @override
  String timelineStepCurrentLabel(String step) {
    return '$step, current step';
  }

  @override
  String timelineStepUpcomingLabel(String step) {
    return '$step, upcoming';
  }

  @override
  String get placeholderComingSoon => 'Coming soon';

  @override
  String get placeholderExploreBody => 'Find universities and programmes here.';

  @override
  String get placeholderSavedBody =>
      'Universities and programmes you save will appear here.';

  @override
  String get placeholderApplicationsBody =>
      'Your applications and their status will appear here.';

  @override
  String get placeholderProfileBody =>
      'Your profile and settings will appear here.';

  @override
  String get devToolsLabel => 'Dev tools';
}
