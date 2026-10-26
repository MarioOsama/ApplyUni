import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// The app name shown in the task switcher and the title bar. It is the brand name and is always written in Latin script in every language; never translate or transliterate it.
  ///
  /// In en, this message translates to:
  /// **'ApplyUni'**
  String get appTitle;

  /// Accessibility label read by screen readers for the control that switches the app's language.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get languageSwitchLabel;

  /// Label of a developer and QA tool on the Profile tab that sends a fake error to crash reporting, to check that personal data is removed. Shown only in debug builds of the production app; end users never see it.
  ///
  /// In en, this message translates to:
  /// **'Send test error'**
  String get testErrorButtonLabel;

  /// Name of the English language in the language switch. Always written in English, its own script, in every language, so a user can find it whatever the current language is.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Name of the Arabic language in the language switch. Always written in Arabic, its own script, in every language, so a user can find it whatever the current language is.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// Shown when a request fails because the device is offline or the connection dropped. Generic message, never server text.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get errorNetwork;

  /// Shown when a request times out (connecting, waiting for the response, or uploading). Generic message, never server text.
  ///
  /// In en, this message translates to:
  /// **'The server is taking too long to respond. Please try again.'**
  String get errorTimeout;

  /// Shown when the server rejects the saved session (HTTP 401) and the user must sign in again. Generic message, never server text.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get errorUnauthorized;

  /// Shown when the server rejects a request for a reason on the user's side (an HTTP 4xx error other than 401 or a validation error). Generic message, never server text.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t complete your request. Please try again.'**
  String get errorRequestRejected;

  /// Shown when the server itself fails (an HTTP 5xx error). Generic message, never server text.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Please try again later.'**
  String get errorServer;

  /// Shown when the server rejects some of the submitted information and no field-specific message is available. Generic message, never server text.
  ///
  /// In en, this message translates to:
  /// **'Some information is missing or invalid. Please check and try again.'**
  String get errorValidation;

  /// Shown when data saved on the device cannot be read or written. Generic message, never server text.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t access data saved on this device.'**
  String get errorStorage;

  /// Shown for any error that fits no other category, including a response the app cannot read. Generic message, never server text.
  ///
  /// In en, this message translates to:
  /// **'Something unexpected happened. Please try again.'**
  String get errorUnknown;

  /// Title of the screen shown when the app is asked to open a page that does not exist, for example from an outdated link.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get notFoundTitle;

  /// Body text on the 'page not found' screen, below the title.
  ///
  /// In en, this message translates to:
  /// **'This page doesn\'t exist or is no longer available.'**
  String get notFoundMessage;

  /// Button on the 'page not found' screen that returns the user to the app's home screen.
  ///
  /// In en, this message translates to:
  /// **'Go home'**
  String get goHome;

  /// Short strip shown at the top of a screen while the device has no network connection. It disappears when the connection returns.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get offlineBanner;

  /// Label of the Explore tab in the bottom tab bar, where students discover universities and programmes. Keep it to one short word so it fits under the tab icon.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get tabExplore;

  /// Label of the Saved tab in the bottom tab bar, which lists the universities and programmes the student has saved. Keep it to one short word so it fits under the tab icon.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get tabSaved;

  /// Label of the Applications tab in the bottom tab bar, which lists the student's university applications and their status. Keep it short so it fits under the tab icon.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get tabApplications;

  /// Label of the Profile tab in the bottom tab bar, which holds the student's account and settings. Keep it to one short word so it fits under the tab icon.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// Button on an error message that tries the failed action again, for example reloading a screen that could not load.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// Accessibility label read by screen readers for the back button (an arrow icon) at the top of a screen. It returns to the previous screen.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// Accessibility label read by screen readers for the close button (an X icon) at the top of a full-screen flow. It closes the flow.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// Accessibility label read by screen readers for the heart icon button that saves a university or programme to the student's Saved list. It means 'save to my list', not 'store a file'.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// Accessibility label read by screen readers for the share icon button at the top of a university or programme page. It opens the device's share sheet.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get actionShare;

  /// Accessibility label read by screen readers for the notifications bell icon at the top of the main screens, when there are no unread notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsLabel;

  /// Accessibility label read by screen readers for the notifications bell icon at the top of the main screens, when there are unread notifications and the bell shows a dot without a number.
  ///
  /// In en, this message translates to:
  /// **'Notifications, new unread'**
  String get notificationsUnreadLabel;

  /// Accessibility label read by screen readers for the notifications bell when it shows a number badge. count is the number of unread notifications; keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unread notification} other{{count} unread notifications}}'**
  String notificationsUnreadCount(int count);

  /// Accessibility label read by screen readers for the language toggle at the top of the main screens, which shows a short text such as 'EN · ع'. It switches the app between English and Arabic.
  ///
  /// In en, this message translates to:
  /// **'Switch language'**
  String get switchLanguageLabel;

  /// Accessibility label that screen readers announce for loading placeholders (grey skeleton shapes and spinners) while content is loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loadingLabel;

  /// Accessibility label read by screen readers for the check icon shown at the end of a text field when what the user typed is valid.
  ///
  /// In en, this message translates to:
  /// **'Valid'**
  String get validLabel;

  /// Progress count next to the step indicator of a multi-step flow, for example '2 of 5'. step is the current step and total the number of steps; keep {step} and {total} unchanged, they are shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{step} of {total}'**
  String stepOfTotal(int step, int total);

  /// Accessibility label read by screen readers for the country-code button at the start of the phone number field, which shows a code such as +20. Tapping it lets the user choose the country code.
  ///
  /// In en, this message translates to:
  /// **'Select country code'**
  String get selectCountryCodeLabel;

  /// Accessibility label read by screen readers at the end of a notification in the notifications list when the user hasn't opened it yet. The row also shows a small dot.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notificationUnreadLabel;

  /// Line under a university's name on a small university card, giving its lowest yearly tuition fee. fee is the amount exactly as the server sends it, for example 7000 or $7,000; keep {fee} unchanged.
  ///
  /// In en, this message translates to:
  /// **'From {fee} / year'**
  String universityFeeLine(String fee);

  /// Accessibility label read by screen readers for a finished step in an application's status timeline (shown with a check mark). step is the step's name as shown, for example 'Visa fee paid'; keep {step} unchanged.
  ///
  /// In en, this message translates to:
  /// **'{step}, completed'**
  String timelineStepDoneLabel(String step);

  /// Accessibility label read by screen readers for the step in progress in an application's status timeline (shown as a highlighted dot). step is the step's name as shown, for example 'Visa fee paid'; keep {step} unchanged.
  ///
  /// In en, this message translates to:
  /// **'{step}, current step'**
  String timelineStepCurrentLabel(String step);

  /// Accessibility label read by screen readers for a step not reached yet in an application's status timeline (shown as an empty ring). step is the step's name as shown, for example 'Visa fee paid'; keep {step} unchanged.
  ///
  /// In en, this message translates to:
  /// **'{step}, upcoming'**
  String timelineStepUpcomingLabel(String step);

  /// Title of the temporary screen shown in a tab whose feature is not built yet. Replaced by real content in later releases.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get placeholderComingSoon;

  /// Body text on the temporary screen of the Explore tab, below the 'Coming soon' title, saying what the tab will hold. Replaced by real content in later releases.
  ///
  /// In en, this message translates to:
  /// **'Find universities and programmes here.'**
  String get placeholderExploreBody;

  /// Body text on the temporary screen of the Saved tab, below the 'Coming soon' title, saying what the tab will hold. Replaced by real content in later releases.
  ///
  /// In en, this message translates to:
  /// **'Universities and programmes you save will appear here.'**
  String get placeholderSavedBody;

  /// Body text on the temporary screen of the Applications tab, below the 'Coming soon' title, saying what the tab will hold. Replaced by real content in later releases.
  ///
  /// In en, this message translates to:
  /// **'Your applications and their status will appear here.'**
  String get placeholderApplicationsBody;

  /// Body text on the temporary screen of the Profile tab, below the 'Coming soon' title, saying what the tab will hold. Replaced by real content in later releases.
  ///
  /// In en, this message translates to:
  /// **'Your profile and settings will appear here.'**
  String get placeholderProfileBody;

  /// Label of a developer and QA button that opens the developer tools. Shown only in development builds; end users never see it in the production app.
  ///
  /// In en, this message translates to:
  /// **'Dev tools'**
  String get devToolsLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
