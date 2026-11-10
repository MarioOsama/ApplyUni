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

  /// Label above the email field on the Sign in and Create account screens.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// Example shown inside the empty email field on Sign in and Create account. It is an email address, so keep it in Latin script in every language.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get authEmailHint;

  /// Label above the password field on the Sign in and Create account screens.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// Accessibility label read by screen readers for the eye icon at the end of a password field while the password is hidden. Tapping it shows the password.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// Accessibility label read by screen readers for the eye icon at the end of a password field while the password is shown. Tapping it hides the password again.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// Link on the Sign in and Create account screens that opens the app without an account. A guest can browse universities but must sign in to save or apply.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get authContinueAsGuest;

  /// Short word in the middle of a horizontal line on the Sign in screen, between the Sign in button and the Create an account button.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOrDivider;

  /// Step count at the top of the How it works and Create account screens, for example "2 / 3". step is the current step and total the number of steps; keep {step} and {total} unchanged, they are shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{step} / {total}'**
  String stepCounter(int step, int total);

  /// Error under the first name or last name field on Create account when it is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get errorNameEmpty;

  /// Error under the first name or last name field on Create account when the name is longer than 50 characters. Keep the number 50; it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'Use at most 50 characters.'**
  String get errorNameTooLong;

  /// Error under the email field on Sign in or Create account when it is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter your email.'**
  String get errorEmailEmpty;

  /// Error under the email field on Sign in or Create account when what was typed is not an email address.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get errorEmailInvalid;

  /// Error under the email field when the address is longer than 254 characters. Keep the number 254; it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'Use at most 254 characters.'**
  String get errorEmailTooLong;

  /// Error under the phone number field on Create account when it is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number.'**
  String get errorPhoneEmpty;

  /// Error under the phone number field on Create account when the number is not a valid phone number for the chosen country code (for example +20).
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number for this country code.'**
  String get errorPhoneInvalid;

  /// Error under the phone number field on Create account when the number, with its country code, has more than 15 digits. Keep the number 15; it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'Use at most 15 digits, including the country code.'**
  String get errorPhoneTooLong;

  /// Error under the password field on Sign in when it is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get errorPasswordEmpty;

  /// Error under the password field on Create account when the password has fewer than 6 characters (an empty password included). Keep the number 6; it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'Use at least 6 characters.'**
  String get errorPasswordTooShort;

  /// Error under the password field on Create account when the password has more than 100 characters. Keep the number 100; it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'Use at most 100 characters.'**
  String get errorPasswordTooLong;

  /// Error under a field on Create account when the server rejected what was typed there without a reason the app can show.
  ///
  /// In en, this message translates to:
  /// **'Check this and try again.'**
  String get errorFieldRejected;

  /// Large title at the top of the Sign in screen.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get signInTitle;

  /// Line under the title of the Sign in screen. The shortlist is the list of universities and programmes the student saved.
  ///
  /// In en, this message translates to:
  /// **'Your shortlist and applications are waiting.'**
  String get signInSubtitle;

  /// Main button on the Sign in screen that sends the email and password.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInButton;

  /// Link under the password field on the Sign in screen that opens password recovery.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get signInForgotPassword;

  /// Button on the Sign in screen, under the "or" line, that opens the Create account screen.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get signInCreateAccountLink;

  /// Error above the Sign in button when the email and password don't match an account. It must not say which of the two is wrong, or whether the email has an account.
  ///
  /// In en, this message translates to:
  /// **'The email or password is incorrect.'**
  String get signInInvalidCredentials;

  /// Error above the Sign in button when the server refuses more sign-in attempts for now.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again later.'**
  String get signInTooManyAttempts;

  /// Label of the disabled Sign in button after 5 wrong passwords in a row, counting down to when the student can try again. seconds is the number of seconds left (30 at most); keep {seconds} unchanged, it is shown with Western digits (0-9) in every language. "s" is the short form of seconds.
  ///
  /// In en, this message translates to:
  /// **'Try again in {seconds} s'**
  String signInWaitCountdown(int seconds);

  /// Bold first sentence of the note at the top of the Sign in screen when the student was signed out because their session ended. Followed by the sentence in signInExpiredBannerBody.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired.'**
  String get signInExpiredBannerTitle;

  /// Second sentence of the session-expired note at the top of the Sign in screen, after the bold "Your session has expired."
  ///
  /// In en, this message translates to:
  /// **'Please sign in again.'**
  String get signInExpiredBannerBody;

  /// Note at the top of the Sign in screen when the account was created but the app couldn't sign the student in by itself. The email is already filled in.
  ///
  /// In en, this message translates to:
  /// **'Your account was created. Sign in to continue.'**
  String get signInAccountCreatedBanner;

  /// Large title at the top of the Create account screen.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get signUpTitle;

  /// Line under the title of the Create account screen.
  ///
  /// In en, this message translates to:
  /// **'Free. Your shortlist and documents stay in one place.'**
  String get signUpSubtitle;

  /// Label above the first name field on the Create account screen.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get signUpFirstNameLabel;

  /// Label above the last name (family name) field on the Create account screen.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get signUpLastNameLabel;

  /// Label above the phone number field (country code and number) on the Create account screen.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get signUpPhoneLabel;

  /// Example number shown inside the empty phone number field, after the country code (+20, Egypt, by default). Keep the Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'10 1234 5678'**
  String get signUpPhoneHint;

  /// Password checklist item: the length rule.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get passwordRuleLength;

  /// Password checklist item. Only English capitals count.
  ///
  /// In en, this message translates to:
  /// **'A capital letter (A–Z)'**
  String get passwordRuleUpperCase;

  /// Password checklist item. Only English small letters count.
  ///
  /// In en, this message translates to:
  /// **'A small letter (a–z)'**
  String get passwordRuleLowerCase;

  /// Password checklist item. Only the digits 0-9 count.
  ///
  /// In en, this message translates to:
  /// **'A number (0–9)'**
  String get passwordRuleDigit;

  /// Password checklist item: any character that isn't an English letter or 0-9.
  ///
  /// In en, this message translates to:
  /// **'A symbol, such as _ or !'**
  String get passwordRuleSymbol;

  /// Read by screen readers after a met checklist item, such as "A number (0–9), done".
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get checklistItemMet;

  /// Read by screen readers after an unmet checklist item, such as "A number (0–9), not yet".
  ///
  /// In en, this message translates to:
  /// **'not yet'**
  String get checklistItemNotMet;

  /// Password field error when the password is long enough but misses a checklist item.
  ///
  /// In en, this message translates to:
  /// **'Add what’s missing from the list below.'**
  String get errorPasswordWeak;

  /// Main button on the Create account screen that creates the account.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUpButton;

  /// Consent line under the Create account button. terms is the tappable signUpConsentTerms link and privacy the tappable signUpConsentPrivacy link; keep {terms} and {privacy} unchanged.
  ///
  /// In en, this message translates to:
  /// **'By creating an account you agree to our {terms} and {privacy}.'**
  String signUpConsent(String terms, String privacy);

  /// Tappable link inside the consent line on Create account that opens the terms of use in the browser.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get signUpConsentTerms;

  /// Tappable link inside the consent line on Create account that opens the privacy policy in the browser.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get signUpConsentPrivacy;

  /// Short question on Create account before the "Continue as guest" link.
  ///
  /// In en, this message translates to:
  /// **'Not ready?'**
  String get signUpNotReady;

  /// Question at the bottom of Create account before the "Sign in" link.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get signUpHaveAccount;

  /// Link at the bottom of Create account, after "Already have an account?", that opens the Sign in screen.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signUpSignInLink;

  /// Error under the email field on Create account when an account with this email already exists.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account.'**
  String get signUpEmailTaken;

  /// Link under the "This email already has an account" error that opens the Sign in screen.
  ///
  /// In en, this message translates to:
  /// **'Sign in instead'**
  String get signUpEmailTakenAction;

  /// Error above the Create account button when the server refused to create the account and gave no reason the app can show next to a field.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t create your account. Please try again.'**
  String get signUpGeneralError;

  /// Short message shown when the Terms or Privacy Policy page can't be opened, for example because the phone has no browser.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t open the page. Please try again.'**
  String get linkOpenFailed;

  /// Title of the sheet that lists every country to choose the phone number's country code.
  ///
  /// In en, this message translates to:
  /// **'Country code'**
  String get countrySheetTitle;

  /// Hint inside the search field of the country code sheet. The student can type a country name or a code such as 20.
  ///
  /// In en, this message translates to:
  /// **'Search country or code'**
  String get countrySheetSearchHint;

  /// Heading above the currently chosen country at the top of the country code sheet.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get countrySheetSelected;

  /// Heading above the full list of countries in the country code sheet.
  ///
  /// In en, this message translates to:
  /// **'All countries'**
  String get countrySheetAll;

  /// Title of the country code sheet's empty state when no country matches the search; countrySheetNoResults is its body.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get countrySheetNoResultsTitle;

  /// Shown in the country code sheet when no country matches what was typed in the search field.
  ///
  /// In en, this message translates to:
  /// **'No countries match your search.'**
  String get countrySheetNoResults;

  /// Large title on the screen shown right after the account is created. firstName is the first name the student typed; keep {firstName} unchanged.
  ///
  /// In en, this message translates to:
  /// **'You’re in, {firstName}'**
  String accountCreatedTitle(String firstName);

  /// Text under the title of the Account created screen.
  ///
  /// In en, this message translates to:
  /// **'Your account is ready. Save programmes, compare them and apply with one form.'**
  String get accountCreatedBody;

  /// Line on the Account created screen saying which email the student is signed in with. email is the address; keep {email} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String accountCreatedSignedInAs(String email);

  /// Title of the first benefit on the Account created screen: saving universities and programmes.
  ///
  /// In en, this message translates to:
  /// **'Save to your shortlist'**
  String get accountCreatedSaveTitle;

  /// Line under "Save to your shortlist" on the Account created screen.
  ///
  /// In en, this message translates to:
  /// **'Synced across your devices'**
  String get accountCreatedSaveBody;

  /// Title of the second benefit on the Account created screen.
  ///
  /// In en, this message translates to:
  /// **'Apply to several universities'**
  String get accountCreatedApplyTitle;

  /// Line under "Apply to several universities" on the Account created screen.
  ///
  /// In en, this message translates to:
  /// **'One form for all of them'**
  String get accountCreatedApplyBody;

  /// Title of the third benefit on the Account created screen.
  ///
  /// In en, this message translates to:
  /// **'Track every application'**
  String get accountCreatedTrackTitle;

  /// Line under "Track every application" on the Account created screen.
  ///
  /// In en, this message translates to:
  /// **'We’ll tell you when anything changes'**
  String get accountCreatedTrackBody;

  /// Button on the Account created screen that opens the app's main screens.
  ///
  /// In en, this message translates to:
  /// **'Start exploring'**
  String get accountCreatedStart;

  /// Small label with a map pin on the picture of the Welcome screen, the first screen of the app.
  ///
  /// In en, this message translates to:
  /// **'Kuala Lumpur · Malaysia'**
  String get welcomeLocation;

  /// Large title of the Welcome screen, the first screen of the app. Keep the number 2,565 with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'2,565 programmes in Malaysia. We’ll help you pick one.'**
  String get welcomeTitle;

  /// Text under the title of the Welcome screen. Keep the number 28 with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'28 universities, one application form, and a counsellor who follows up for you.'**
  String get welcomeBody;

  /// Main button on the Welcome screen that opens the How it works screen.
  ///
  /// In en, this message translates to:
  /// **'Start exploring'**
  String get welcomeStart;

  /// Second button on the Welcome screen that opens the Sign in screen.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get welcomeHaveAccount;

  /// Large title of the How it works screen, the second of three first-launch screens.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get howItWorksTitle;

  /// Text under the title of the How it works screen, introducing the four numbered steps below it.
  ///
  /// In en, this message translates to:
  /// **'Four steps. You do the first three; we take it from there.'**
  String get howItWorksSubtitle;

  /// Title of step 1 of 4 on the How it works screen.
  ///
  /// In en, this message translates to:
  /// **'Discover programmes & fields'**
  String get howItWorksStep1Title;

  /// Line under the title of step 1 on the How it works screen.
  ///
  /// In en, this message translates to:
  /// **'Browse by field and level'**
  String get howItWorksStep1Body;

  /// Title of step 2 of 4 on the How it works screen.
  ///
  /// In en, this message translates to:
  /// **'Choose programme & university'**
  String get howItWorksStep2Title;

  /// Line under the title of step 2 on the How it works screen.
  ///
  /// In en, this message translates to:
  /// **'Shortlist, then apply to one or several'**
  String get howItWorksStep2Body;

  /// Title of step 3 of 4 on the How it works screen.
  ///
  /// In en, this message translates to:
  /// **'Documents & application'**
  String get howItWorksStep3Title;

  /// Line under the title of step 3 on the How it works screen.
  ///
  /// In en, this message translates to:
  /// **'Your details, passport and supporting files'**
  String get howItWorksStep3Body;

  /// Title of step 4 of 4 on the How it works screen.
  ///
  /// In en, this message translates to:
  /// **'Submit your application'**
  String get howItWorksStep4Title;

  /// Line under the title of step 4 on the How it works screen.
  ///
  /// In en, this message translates to:
  /// **'You authorise; we submit and follow up'**
  String get howItWorksStep4Body;

  /// Note under the four steps on the How it works screen. "Applications" is the name of the app's Applications tab.
  ///
  /// In en, this message translates to:
  /// **'After you submit, follow each university in Applications. A counsellor confirms what’s needed.'**
  String get howItWorksFootnote;

  /// Button on the How it works screen that opens the Create account screen.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get howItWorksContinue;

  /// Line under the title of the temporary Profile tab, which for now only shows the student's name, email and Sign out.
  ///
  /// In en, this message translates to:
  /// **'Full account settings are coming soon.'**
  String get profileComingSoon;

  /// Small label on the temporary Profile tab, above the email the student is signed in with.
  ///
  /// In en, this message translates to:
  /// **'Signed in as'**
  String get profileSignedInAs;

  /// Row on the temporary Profile tab that signs the student out after they confirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get profileSignOut;

  /// Title of the sheet that asks the student to confirm signing out.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutSheetTitle;

  /// Text of the sign-out confirmation sheet, under its title.
  ///
  /// In en, this message translates to:
  /// **'You’ll need your email and password to sign in again. Your applications stay safe in your account.'**
  String get signOutSheetBody;

  /// Main button of the sign-out confirmation sheet that signs the student out.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOutConfirm;

  /// Second button of the sign-out confirmation sheet that closes it and keeps the student signed in.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get signOutCancel;

  /// Line under the Profile tab's title for someone using the app without an account (G.7): they are a guest.
  ///
  /// In en, this message translates to:
  /// **'You’re browsing as a guest'**
  String get guestPromptTitle;

  /// Main button wherever a guest is asked for an account: the 'Sign in to apply' sheet (G.3), the guest Saved, Applications, Profile and Notifications screens (G.4–G.7). It opens the Sign in screen.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get guestPromptSignIn;

  /// Large title of the Reset email screen (step 1 of 3 of password recovery), opened from "Forgot password?" on Sign in.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get forgotPasswordTitle;

  /// Line under the title of the Reset email screen (step 1 of 3 of password recovery). Keep the Western digit 6 in every language.
  ///
  /// In en, this message translates to:
  /// **'Enter your account email and we’ll send you a 6-digit code.'**
  String get resetEmailBody;

  /// Main button on the Reset email screen. It asks the server to email a 6-digit code.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get resetSendCode;

  /// Line under the Send code button while a code is being requested. It shows for every email, as soon as the request starts.
  ///
  /// In en, this message translates to:
  /// **'Sending can take up to a minute.'**
  String get resetSendingHint;

  /// Text at the bottom of the Reset email screen, before the resetSignInLink link. "it" is the password.
  ///
  /// In en, this message translates to:
  /// **'Remembered it?'**
  String get resetRememberedIt;

  /// Link after resetRememberedIt at the bottom of the Reset email screen. It goes back to the Sign in screen.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get resetSignInLink;

  /// Large title of the code screen (step 2 of 3 of password recovery).
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get resetCodeTitle;

  /// Line under the title of the code screen. email is the address the student typed; keep {email} unchanged. The sentence must not say whether the email has an account.
  ///
  /// In en, this message translates to:
  /// **'If {email} has an account, we’ve sent it a code.'**
  String resetCodeSentTo(String email);

  /// Hint under the code boxes on the code screen.
  ///
  /// In en, this message translates to:
  /// **'Didn’t get it? Check your spam folder.'**
  String get resetCodeSpamHint;

  /// Countdown under the code boxes until a new code can be requested. time is minutes and seconds, such as 0:42, formatted by the app with Western digits (0-9) in every language; keep {time} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Resend in {time}'**
  String resetResendIn(String time);

  /// Link under the code boxes, once the countdown ends. It asks for a new code for the same email.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resetResendCode;

  /// Read by screen readers on the countdown line while a new code can't be requested yet.
  ///
  /// In en, this message translates to:
  /// **'Resend code, not available yet'**
  String get resetResendUnavailable;

  /// Announced by screen readers when the countdown ends and a new code can be requested.
  ///
  /// In en, this message translates to:
  /// **'You can request a new code now.'**
  String get resetResendAvailable;

  /// Short confirmation on the code screen after Resend code. It must not say whether the email has an account.
  ///
  /// In en, this message translates to:
  /// **'New code requested. Check your email.'**
  String get resetNewCodeSent;

  /// Shown on the code screen while the code just entered is being checked.
  ///
  /// In en, this message translates to:
  /// **'Checking the code…'**
  String get resetCodeChecking;

  /// Error on the code screen when the code entered is wrong.
  ///
  /// In en, this message translates to:
  /// **'That code didn’t work. Check it, or request a new one.'**
  String get resetCodeWrong;

  /// Error on the code screen when the code is no longer valid.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Request a new one.'**
  String get resetCodeExpired;

  /// Error on the code screen after too many wrong codes: that code no longer works. The resend link still offers a new one once its countdown ends.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong codes. Try again later.'**
  String get resetCodeTooMany;

  /// Read by screen readers for the row of six code boxes on the code screen.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get otpFieldLabel;

  /// Read by screen readers after otpFieldLabel: which box is next, such as "digit 2 of 6". Keep {position} and {total} unchanged.
  ///
  /// In en, this message translates to:
  /// **'digit {position} of {total}'**
  String otpDigitOf(int position, int total);

  /// Large title of the new password screen (step 3 of 3 of password recovery).
  ///
  /// In en, this message translates to:
  /// **'Choose a new password'**
  String get resetNewPasswordTitle;

  /// Label above the new password field, on the new password screen and on Change password.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// Label above the field where the new password is typed again, on the new password screen of password recovery.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// Label above the field where the new password is typed again, on the Change password screen.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPasswordLabel;

  /// Shown with a tick under the confirmation field once it matches the new password.
  ///
  /// In en, this message translates to:
  /// **'Passwords match'**
  String get passwordsMatch;

  /// Error under the confirmation field when it differs from the new password.
  ///
  /// In en, this message translates to:
  /// **'Passwords don’t match.'**
  String get errorPasswordsDontMatch;

  /// Error under the empty confirmation field when the form is submitted.
  ///
  /// In en, this message translates to:
  /// **'Enter the new password again.'**
  String get errorConfirmEmpty;

  /// Main button on the new password screen. It sets the new password and signs the student in.
  ///
  /// In en, this message translates to:
  /// **'Save and sign in'**
  String get resetSaveAndSignIn;

  /// Large title of the screen shown after the password was reset and the student is signed in.
  ///
  /// In en, this message translates to:
  /// **'Password updated'**
  String get passwordUpdatedTitle;

  /// Text under the title of the Password updated screen.
  ///
  /// In en, this message translates to:
  /// **'You’re signed in with your new password. Use it next time you sign in on another device.'**
  String get passwordUpdatedBody;

  /// Line on the Password updated screen saying which email the student is signed in with. email is the address; keep {email} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String passwordUpdatedSignedInAs(String email);

  /// Button on the Password updated screen that opens the app.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get passwordUpdatedContinue;

  /// Note at the top of the Sign in screen when the password was reset but the app couldn't sign the student in by itself. The email is already filled in.
  ///
  /// In en, this message translates to:
  /// **'Password updated. Sign in with your new password.'**
  String get signInPasswordUpdatedBanner;

  /// Row on the Profile tab that opens the Change password screen.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get profileChangePassword;

  /// Large title of the Change password screen.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordTitle;

  /// Line under the title of the Change password screen.
  ///
  /// In en, this message translates to:
  /// **'You’ll stay signed in on this device.'**
  String get changePasswordStaySignedIn;

  /// Label above the current password field on the Change password screen.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPasswordLabel;

  /// Link under the Update password button. It opens password recovery for the signed-in student's own email.
  ///
  /// In en, this message translates to:
  /// **'Forgot your current password?'**
  String get changePasswordForgotCurrent;

  /// Main button on the Change password screen.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get changePasswordButton;

  /// Label of the disabled Update password button after 5 wrong current passwords in a row, counting down to when the student can try again. seconds is the number of seconds left (30 at most); keep {seconds} unchanged, it is shown with Western digits (0-9) in every language. "s" is the short form of seconds.
  ///
  /// In en, this message translates to:
  /// **'Try again in {seconds} s'**
  String changePasswordWaitCountdown(int seconds);

  /// Error under the current password field on Change password when the server says it is wrong.
  ///
  /// In en, this message translates to:
  /// **'Your current password is incorrect.'**
  String get errorCurrentPasswordWrong;

  /// Error under the new password field on Change password when it is the same as the current password.
  ///
  /// In en, this message translates to:
  /// **'Choose a password different from your current one.'**
  String get errorPasswordSameAsCurrent;

  /// Short message shown on the Profile tab after the password was changed, or reset from Change password.
  ///
  /// In en, this message translates to:
  /// **'Password updated'**
  String get passwordUpdatedSnackbar;

  /// Large title at the top of the Explore tab (U.1).
  ///
  /// In en, this message translates to:
  /// **'Find your programme'**
  String get exploreTitle;

  /// Line under the Explore title (U.1).
  ///
  /// In en, this message translates to:
  /// **'Pick a field, then a level.'**
  String get exploreSubtitle;

  /// The short text on Explore's language toggle (U.1), the same in both languages: 'EN' for English and the Arabic letter ain for Arabic. Screen readers hear switchLanguageLabel instead.
  ///
  /// In en, this message translates to:
  /// **'EN · ع'**
  String get exploreLanguageToggle;

  /// Hint inside the university search field on Explore (U.1) and the Universities list (U.4).
  ///
  /// In en, this message translates to:
  /// **'Search universities by name'**
  String get universitySearchHint;

  /// Heading above the field tiles on Explore (U.1), and the second action on the search no-results state (U.6), which returns to Explore.
  ///
  /// In en, this message translates to:
  /// **'Browse by field'**
  String get exploreBrowseByField;

  /// Number of programmes: in the count line on All fields (U.17), and in a university's header on its programmes list (P.2). count picks the plural form; countText is the same number formatted by the app with a comma between thousands (2,565); keep {countText} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{countText} programme} other{{countText} programmes}}'**
  String programmeCount(int count, String countText);

  /// Heading of the universities carousel on Explore (U.1) and title of the Universities list (U.4).
  ///
  /// In en, this message translates to:
  /// **'Universities'**
  String get universitiesTitle;

  /// Link on Explore (U.1): next to the universities carousel, it opens the full list; at the end of the 'Browse by field' heading, it opens All fields (U.17). count is the number of universities or fields; keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'See all {count}'**
  String exploreSeeAll(int count);

  /// What a screen reader announces for the 'See all {count}' link next to the universities carousel on Explore (U.1), so it can't be confused with the fields' link. Not shown on screen. count is at least 2; keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'See all {count} universities'**
  String exploreSeeAllUniversitiesLabel(int count);

  /// What a screen reader announces for the 'See all {count}' link at the end of the 'Browse by field' heading on Explore (U.1), which opens All fields (U.17). Not shown on screen. count is always more than 6; keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'See all {count} fields'**
  String exploreSeeAllFieldsLabel(int count);

  /// Number of fields of study, the first half of the count line on All fields (U.17). Keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 field} other{{count} fields}}'**
  String fieldsCount(int count);

  /// The count line on All fields (U.17), above the tiles: the number of fields, then the programmes at the chosen level (or in all), for example '40 fields · 2,565 programmes'. fields is the fieldsCount text, programmes the programmeCount text.
  ///
  /// In en, this message translates to:
  /// **'{fields} · {programmes}'**
  String allFieldsSummary(String fields, String programmes);

  /// Title of All fields (U.17) when the catalogue has no fields. The body and button are the empty Universities list's (U.11).
  ///
  /// In en, this message translates to:
  /// **'No fields yet'**
  String get allFieldsEmptyTitle;

  /// Line above the Universities list (U.4) when every university is in the same country. country is the country's name exactly as the server sends it (in English for now); keep {count} and {country} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 university in {country}} other{{count} universities in {country}}}'**
  String universitiesCountIn(int count, String country);

  /// Line above the Universities list (U.4) when the universities are in different countries; also the bold start of the field results line (U.2). Keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 university} other{{count} universities}}'**
  String universitiesCount(int count);

  /// Line above the search results on the Universities list (U.5). query is exactly what the student typed; keep {count} and {query} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 result for “{query}”} other{{count} results for “{query}”}}'**
  String searchResultCount(int count, String query);

  /// Heading above the universities that don't match the search, under the matches (U.5).
  ///
  /// In en, this message translates to:
  /// **'Other universities'**
  String get searchOtherUniversities;

  /// Title of the search no-results state (U.6). query is exactly what the student typed; keep {query} unchanged.
  ///
  /// In en, this message translates to:
  /// **'No universities match “{query}”'**
  String searchNoResultsTitle(String query);

  /// Body of the search no-results state (U.6).
  ///
  /// In en, this message translates to:
  /// **'Check the spelling, or try the name in English or Arabic. You can also browse by field.'**
  String get searchNoResultsBody;

  /// Button on the search no-results state (U.6) that empties the search; also read by screen readers for the × button inside the search field.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// Title of the Universities list when the catalogue has none (U.11).
  ///
  /// In en, this message translates to:
  /// **'No universities yet'**
  String get universitiesEmptyTitle;

  /// Body of the empty Universities list (U.11).
  ///
  /// In en, this message translates to:
  /// **'The catalogue is being updated. Pull down to refresh, or check back soon.'**
  String get universitiesEmptyBody;

  /// Button on the empty Universities list (U.11) that loads the list again.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get universitiesEmptyRefresh;

  /// End of a university row on the Universities list (U.4), after the location: its lowest yearly fee. fee is the amount exactly as the server sends it (7000, 5800$); keep {fee} unchanged.
  ///
  /// In en, this message translates to:
  /// **'from {fee} / year'**
  String universityFromFee(String fee);

  /// Read by screen readers for a university's logo. university is the university's name as the server sends it; keep {university} unchanged.
  ///
  /// In en, this message translates to:
  /// **'{university} logo'**
  String universityLogoLabel(String university);

  /// Read by screen readers for a university's photo (Explore's featured card, the top of the university page). Keep {university} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Photo of {university}'**
  String universityPhotoLabel(String university);

  /// Title at the top of the university page while it can't show the university: not found (U.10), error (U.15) and offline (U.16).
  ///
  /// In en, this message translates to:
  /// **'University'**
  String get universityLabel;

  /// Label of the tile with a university's lowest yearly fee (U.4 featured card, U.7).
  ///
  /// In en, this message translates to:
  /// **'Fees from'**
  String get universityFeesFrom;

  /// Label of the tile with a university's number of students (U.4 featured card, U.7).
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get universityStudents;

  /// Label of the tile with a university's number of programmes, heading of the Programmes section on a university's page (U.7), and title of its programmes list (P.2).
  ///
  /// In en, this message translates to:
  /// **'Programmes'**
  String get programmesLabel;

  /// Link after a shortened description (a university's on U.7, a programme's on P.10) that shows the whole text.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get catalogueReadMore;

  /// Link at the end of the Programmes section of a university's page (U.7) and near the end of a programme's page (P.1), which opens the university's full programmes list (P.2).
  ///
  /// In en, this message translates to:
  /// **'See every programme at this university'**
  String get seeEveryProgramme;

  /// Read by screen readers for the level button in the Programmes section of a university's page (U.7), which opens the level sheet. level is the chosen level's name, or 'All levels'; keep {level} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Programme level: {level}'**
  String levelSelectorLabel(String level);

  /// Title of the sheet that picks a programme level, opened from a university's Programmes section (U.7).
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get levelSheetTitle;

  /// First choice in the level sheet (U.7), and the level button's text when no level is chosen: every level is shown.
  ///
  /// In en, this message translates to:
  /// **'All levels'**
  String get levelAll;

  /// Title of the university not-found state (U.10), for a university that is no longer in the catalogue.
  ///
  /// In en, this message translates to:
  /// **'We can’t find this university'**
  String get universityNotFoundTitle;

  /// Body of the university and programme not-found states (U.10, and the same layout for a programme).
  ///
  /// In en, this message translates to:
  /// **'It may have left the catalogue, or the link is out of date.'**
  String get catalogueNotFoundBody;

  /// Main button of the not-found states (U.10), which opens the Universities list.
  ///
  /// In en, this message translates to:
  /// **'Browse universities'**
  String get catalogueBrowseUniversities;

  /// Button that returns to the Explore tab: on the not-found states (U.10) and on the Notifications placeholder (N.1).
  ///
  /// In en, this message translates to:
  /// **'Back to Explore'**
  String get catalogueBackToExplore;

  /// Button on the catalogue's error and offline states that loads the screen again.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get catalogueTryAgain;

  /// Title of the error state on the field results (U.12), a university (U.15), its programmes (P.8) and a programme.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get catalogueErrorTitle;

  /// Title of Explore's error and offline state (U.9).
  ///
  /// In en, this message translates to:
  /// **'We couldn’t load programmes'**
  String get exploreLoadErrorTitle;

  /// Body of Explore's error and offline state (U.9).
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again. If you’re online, the catalogue may be busy.'**
  String get exploreLoadErrorBody;

  /// Title of the Universities list's error and offline state.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t load universities'**
  String get universitiesLoadErrorTitle;

  /// Body of the field results error state (U.12).
  ///
  /// In en, this message translates to:
  /// **'We couldn’t load programmes in this field. Try again in a moment.'**
  String get fieldLoadErrorBody;

  /// Body of the university page's error state (U.15).
  ///
  /// In en, this message translates to:
  /// **'We couldn’t load this university. Try again in a moment.'**
  String get universityLoadErrorBody;

  /// Body of the error state of a university's programmes list (P.8).
  ///
  /// In en, this message translates to:
  /// **'We couldn’t load this university’s programmes. Try again in a moment.'**
  String get programmesLoadErrorBody;

  /// Body of the error state of a programme's page.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t load this programme. Try again in a moment.'**
  String get programmeLoadErrorBody;

  /// Title of the offline state of the field results (U.13), a university (U.16), its programmes (P.9) and a programme.
  ///
  /// In en, this message translates to:
  /// **'Connect to see this'**
  String get catalogueOfflineTitle;

  /// Body of the field results offline state (U.13).
  ///
  /// In en, this message translates to:
  /// **'This field needs a connection.'**
  String get fieldOfflineBody;

  /// Body of the university page's offline state (U.16).
  ///
  /// In en, this message translates to:
  /// **'This university needs a connection.'**
  String get universityOfflineBody;

  /// Body of the offline state of a university's programmes list (P.9).
  ///
  /// In en, this message translates to:
  /// **'This list needs a connection.'**
  String get programmesOfflineBody;

  /// Body of the offline state of a programme's page.
  ///
  /// In en, this message translates to:
  /// **'This programme needs a connection.'**
  String get programmeOfflineBody;

  /// Row at the end of a university's programmes list (P.2) when the next page fails to load; 'Try again' sits next to it.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load more programmes.'**
  String get programmesLoadMoreFailed;

  /// Rest of the field results line (U.2), after the bold number of universities: '15 universities | offer a Diploma in this field'. count is the number of universities (it picks the verb form); level is the chosen level's name; keep {level} unchanged.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{offers a {level} in this field} other{offer a {level} in this field}}'**
  String fieldOfferLevel(int count, String level);

  /// Rest of the field results line (U.2) when no level is chosen: '15 universities | offer programmes in this field'. count is the number of universities (it picks the verb form).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{offers programmes in this field} other{offer programmes in this field}}'**
  String fieldOfferAny(int count);

  /// Link at the end of a university's card on the field results (U.2) that shows the rest of its programmes in the card. level is the chosen level's name; keep {count} and {level} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{+ 1 more {level} programme} other{+ {count} more {level} programmes}}'**
  String fieldMoreAtLevel(int count, String level);

  /// The same link (U.2) when no level is chosen. Keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{+ 1 more programme} other{+ {count} more programmes}}'**
  String fieldMoreAny(int count);

  /// Title of the field results no-results state (U.3) for a chosen level. level is the level's name; keep {level} unchanged.
  ///
  /// In en, this message translates to:
  /// **'No {level} programmes in this field'**
  String fieldNoResultsTitle(String level);

  /// Body of the no-results state (U.3) for a chosen level.
  ///
  /// In en, this message translates to:
  /// **'This pairing has no matches yet. This field has programmes at other levels.'**
  String get fieldNoResultsBody;

  /// Main button of the no-results state (U.3): shows the field's programmes at every level. field is the field's name, in English in both languages; keep {field} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Show all {field} programmes'**
  String fieldShowAll(String field);

  /// Second button of the no-results state (U.3): returns to Explore with the level kept. level is the level's name; keep {level} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Keep {level}, change field'**
  String fieldKeepLevel(String level);

  /// Title of the field results when the field has no programmes at any level (U.3 with no level chosen). field is the field's name, in English in both languages; keep {field} unchanged.
  ///
  /// In en, this message translates to:
  /// **'No {field} programmes yet'**
  String fieldEmptyTitle(String field);

  /// Body of the field results when the field has no programmes at any level.
  ///
  /// In en, this message translates to:
  /// **'Try another field.'**
  String get fieldEmptyBody;

  /// Button of the field results when the field has no programmes at any level: returns to Explore.
  ///
  /// In en, this message translates to:
  /// **'Change field'**
  String get fieldChangeField;

  /// Bold start of the count line on a university's programmes list (P.2) when a level is chosen: '3 Diploma programmes | at this university'. level is the level's name; keep {count} and {level} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 {level} programme} other{{count} {level} programmes}}'**
  String programmesAtLevelCount(int count, String level);

  /// Rest of the count line on a university's programmes list (P.2), after the bold count.
  ///
  /// In en, this message translates to:
  /// **'at this university'**
  String get programmesAtThisUniversity;

  /// Note at the end of a university's programmes list (P.2).
  ///
  /// In en, this message translates to:
  /// **'Fees are shown as the university publishes them. Your counsellor confirms the currency.'**
  String get programmesFeesNote;

  /// Title when a university has no programmes at the chosen level: its programmes list (P.3) and its page's Programmes section (U.7). level is the level's name; keep {level} unchanged.
  ///
  /// In en, this message translates to:
  /// **'No {level} programmes here yet'**
  String programmesNoneAtLevelTitle(String level);

  /// Body of the same state (P.3). level is the level's name; keep {level} unchanged.
  ///
  /// In en, this message translates to:
  /// **'This university doesn’t list {level} programmes right now. Try another level.'**
  String programmesNoneAtLevelBody(String level);

  /// Button of the same state (P.3, U.7's section): shows the university's programmes at every level.
  ///
  /// In en, this message translates to:
  /// **'Show all programmes'**
  String get programmesShowAll;

  /// Title at the top of a programme's page while it can't show the programme: not found, error and offline.
  ///
  /// In en, this message translates to:
  /// **'Programme'**
  String get programmeLabel;

  /// Title of the programme not-found state (U.10's layout), for a programme that is no longer in the catalogue.
  ///
  /// In en, this message translates to:
  /// **'We can’t find this programme'**
  String get programmeNotFoundTitle;

  /// Label at the top of the fee card on a programme's page (P.1).
  ///
  /// In en, this message translates to:
  /// **'Tuition per year'**
  String get programmeTuitionPerYear;

  /// Note under the fee on a programme's page (P.1).
  ///
  /// In en, this message translates to:
  /// **'As published by the university. Your counsellor confirms the currency and full breakdown.'**
  String get programmeFeeNote;

  /// Line in the fee card (P.10) when the catalogue gives only a scholarship percentage. percentage is the number as the server sends it, such as 30; keep {percentage} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{percentage}% scholarship'**
  String programmeScholarshipPercent(String percentage);

  /// Label of the tile with a programme's length (P.1).
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get programmeDuration;

  /// Label of the tile with a programme's study mode, such as full-time (P.10).
  ///
  /// In en, this message translates to:
  /// **'Study mode'**
  String get programmeStudyMode;

  /// Label of the tile with the months a programme starts (P.1).
  ///
  /// In en, this message translates to:
  /// **'Intakes'**
  String get programmeIntakes;

  /// A programme's length when the catalogue gives a whole number of years (P.1, U.2, U.7, P.2). Keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String durationYears(int count);

  /// A programme's length when the catalogue gives a number with a decimal point, such as 1.5. years is that number; keep {years} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{years} years'**
  String durationYearsDecimal(String years);

  /// Heading of a programme's description (P.10).
  ///
  /// In en, this message translates to:
  /// **'About this programme'**
  String get programmeAbout;

  /// Bold start of the counsellor note near the end of a programme's page (P.1).
  ///
  /// In en, this message translates to:
  /// **'Your counsellor confirms'**
  String get programmeCounsellorTitle;

  /// Rest of the counsellor note (P.1), after its bold start; it continues the same sentence.
  ///
  /// In en, this message translates to:
  /// **'entry requirements, English rules and scholarships within two working days.'**
  String get programmeCounsellorBody;

  /// Main button in the bar fixed at the bottom of a programme's page (P.1).
  ///
  /// In en, this message translates to:
  /// **'Apply for this programme'**
  String get programmeApply;

  /// Line under the Apply button (P.1). The 3 is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'Free · about 3 minutes'**
  String get programmeApplyHint;

  /// Read by screen readers for a programme's own image at the top of its page (P.10). programme is the programme's name as the server sends it; keep {programme} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Image of {programme}'**
  String programmeImageLabel(String programme);

  /// Title at the top of the Apply placeholder screen (P.6).
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyTitle;

  /// Title of the Apply placeholder screen (P.6), shown until the application form is built.
  ///
  /// In en, this message translates to:
  /// **'Applications open soon'**
  String get applySoonTitle;

  /// Body of the Apply placeholder screen (P.6).
  ///
  /// In en, this message translates to:
  /// **'The application form is on its way. When it’s ready you’ll start right here, with this programme already picked.'**
  String get applySoonBody;

  /// Heading above the chosen programme's card on the Apply placeholder (P.6).
  ///
  /// In en, this message translates to:
  /// **'Your choice is kept'**
  String get applyChoiceKept;

  /// Read by screen readers for the check mark on the chosen programme's card (P.6).
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get applyChoiceSelected;

  /// Button on the Apply placeholder (P.6) that returns to the programme's page.
  ///
  /// In en, this message translates to:
  /// **'Back to programme'**
  String get applyBackToProgramme;

  /// Title of the sheet a guest sees when they tap Apply (G.3). The frame says 'Log in'; the app says 'Sign in' everywhere.
  ///
  /// In en, this message translates to:
  /// **'Sign in to apply'**
  String get applyPromptTitle;

  /// Body of the 'Sign in to apply' sheet (G.3). programme and university are their names as the server sends them; keep {programme} and {university} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Create a free account or sign in to send your application. We’ll bring you straight back to {programme} at {university}.'**
  String applyPromptMessage(String programme, String university);

  /// Second button on the guest prompts: the 'Sign in to apply' sheet (G.3), the guest Saved, Applications, Profile and Notifications screens (G.4–G.7).
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get accountPromptCreateAccount;

  /// Link at the bottom of the 'Sign in to apply' sheet (G.3) that closes it.
  ///
  /// In en, this message translates to:
  /// **'Stay as a guest'**
  String get accountPromptStay;

  /// Small line above the title of the Saved tab for a guest (G.4).
  ///
  /// In en, this message translates to:
  /// **'Your shortlist'**
  String get guestSavedEyebrow;

  /// Title of the Saved tab for a guest (G.4). The frame says 'Log in'.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep a shortlist'**
  String get guestSavedTitle;

  /// Body of the Saved tab for a guest (G.4). The 3 is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'Save programmes and universities, then compare up to 3 side by side. Your shortlist stays with your account on any phone.'**
  String get guestSavedBody;

  /// Small line above the title of the Applications tab for a guest (G.5).
  ///
  /// In en, this message translates to:
  /// **'Your applications'**
  String get guestApplicationsEyebrow;

  /// Title of the Applications tab for a guest (G.5). The frame says 'Log in'.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your applications'**
  String get guestApplicationsTitle;

  /// Body of the Applications tab for a guest (G.5).
  ///
  /// In en, this message translates to:
  /// **'Track every application from sent to enrolled, and get a note when a university replies.'**
  String get guestApplicationsBody;

  /// Title of the Notifications screen for a guest (G.6). The frame says 'Log in'.
  ///
  /// In en, this message translates to:
  /// **'Sign in to get updates'**
  String get guestNotificationsTitle;

  /// Body of the Notifications screen for a guest (G.6).
  ///
  /// In en, this message translates to:
  /// **'We’ll tell you when a university replies or when we need a document from you.'**
  String get guestNotificationsBody;

  /// Title of the card on the Profile tab for a guest (G.7). The frame says 'Log in'.
  ///
  /// In en, this message translates to:
  /// **'Sign in or create an account'**
  String get guestProfileCardTitle;

  /// Body of the card on the Profile tab for a guest (G.7).
  ///
  /// In en, this message translates to:
  /// **'Apply, keep a shortlist and track your applications.'**
  String get guestProfileCardBody;

  /// Heading above the settings rows on the Profile tab (G.7).
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Label of the Language row on the Profile tab (G.7), and title of the language sheet it opens (G.8).
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageRowLabel;

  /// Line under the title of the language sheet (G.8).
  ///
  /// In en, this message translates to:
  /// **'The app switches right away. Programme and field names stay in English until the catalogue has Arabic.'**
  String get languageSheetBody;

  /// Title of the Notifications screen for a signed-in student until notifications are built (N.1).
  ///
  /// In en, this message translates to:
  /// **'Notifications are on their way'**
  String get notificationsSoonTitle;

  /// Body of the Notifications placeholder (N.1).
  ///
  /// In en, this message translates to:
  /// **'Soon you’ll see replies from universities and notes from your counsellor here.'**
  String get notificationsSoonBody;

  /// A programme's yearly fee in a programme row: on the field results cards (U.2), a university's Programmes section (U.7) and its programmes list (P.2), after the duration ('2 years · 5800 / year'). fee is the amount exactly as the server sends it (5800, 5800$); keep {fee} unchanged.
  ///
  /// In en, this message translates to:
  /// **'{fee} / year'**
  String programmeFeePerYear(String fee);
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
