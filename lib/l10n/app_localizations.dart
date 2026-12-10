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

  /// Joins the items of a list written inside a sentence, such as the university names in the already-applied notice on Review: the comma and the space after it. Keep the trailing space.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get listSeparator;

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

  /// Question at the bottom of the Sign in screen (A.5) before the "Create an account" link.
  ///
  /// In en, this message translates to:
  /// **'New to ApplyUni?'**
  String get signInNewHere;

  /// Link on the Sign in screen, after "New to ApplyUni?", that opens the Create account screen.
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

  /// Question at the bottom of the Welcome screen (A.1), before the "Sign in" link that opens the Sign in screen.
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

  /// Button that returns to the Explore tab: on the not-found states (U.10) and on the empty Notifications screen (N.4).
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

  /// Read by screen readers for a programme's own image at the top of its page (P.10). programme is the programme's name as the server sends it; keep {programme} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Image of {programme}'**
  String programmeImageLabel(String programme);

  /// Title of the sheet a guest sees when they tap Continue in the application sheet (G.3 from AP.6). The frame says 'Log in'; the app says 'Sign in' everywhere.
  ///
  /// In en, this message translates to:
  /// **'Sign in to apply'**
  String get applyPromptTitle;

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

  /// A programme's yearly fee in a programme row: on the field results cards (U.2), a university's Programmes section (U.7) and its programmes list (P.2), after the duration ('2 years · 5800 / year'). fee is the amount exactly as the server sends it (5800, 5800$); keep {fee} unchanged.
  ///
  /// In en, this message translates to:
  /// **'{fee} / year'**
  String programmeFeePerYear(String fee);

  /// Small line under "Apply for this programme" on a programme's page (AP.1): what happens after the tap.
  ///
  /// In en, this message translates to:
  /// **'Next: pick up to 5 universities that offer it'**
  String get applyNextHint;

  /// Title of the sheet that asks before changing the programme of an application in progress (AP.2). programme is the new programme's name as the server sends it; keep {programme} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Switch to {programme}?'**
  String applySwitchTitle(String programme);

  /// First sentence of the switch-programme sheet (AP.2). current is the programme now in the application; count is how many universities it goes to (1 to 5); keep {current} unchanged; keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Your application is for {current} at 1 university.} other{Your application is for {current} at {count} universities.}}'**
  String applySwitchCurrent(int count, String current);

  /// Second sentence of the switch-programme sheet (AP.2): how many of the chosen universities will be removed because they don't offer the new programme. The =0 form has no frame. programme is the new programme's name; keep {programme} unchanged; keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{All of them offer {programme}, so they all stay.} =1{1 of them doesn’t offer {programme} and will be removed.} other{{count} of them don’t offer {programme} and will be removed.}}'**
  String applySwitchRemoved(int count, String programme);

  /// Tag on a university row in the switch-programme sheet (AP.2): it offers the new programme and stays in the application.
  ///
  /// In en, this message translates to:
  /// **'Kept'**
  String get applySwitchKept;

  /// Tag on a university row in the switch-programme sheet (AP.2): it doesn't offer the new programme and will leave the application.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get applySwitchRemovedTag;

  /// Main button of the switch-programme sheet (AP.2). It changes the programme at once.
  ///
  /// In en, this message translates to:
  /// **'Switch programme'**
  String get applySwitchConfirm;

  /// Second button of the switch-programme sheet (AP.2): closes it and keeps the current programme. programme is its name as the server sends it; keep {programme} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Keep {programme}'**
  String applySwitchKeep(String programme);

  /// Short message after switching the programme of an application (after AP.2): how many universities were removed. keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Programme switched.} =1{Programme switched. 1 university was removed.} other{Programme switched. {count} universities were removed.}}'**
  String applySwitchedNotice(int count);

  /// Title of the screen listing the universities that offer the chosen programme (AP.3).
  ///
  /// In en, this message translates to:
  /// **'Pick universities'**
  String get applyPickTitle;

  /// Start of the line under the programme name on Pick universities (AP.3): how many universities offer it. keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 university offers it.} other{{count} universities offer it.}}'**
  String applyOfferCount(int count);

  /// Rest of the line under the programme name on Pick universities (AP.3), after the count.
  ///
  /// In en, this message translates to:
  /// **'Pick up to 5: one form goes to each one you pick.'**
  String get applyPickHint;

  /// The same line, short form, when 5 universities are already picked (AP.4).
  ///
  /// In en, this message translates to:
  /// **'Pick up to 5.'**
  String get applyPickHintShort;

  /// Tag on the university the student started from on Pick universities (AP.3).
  ///
  /// In en, this message translates to:
  /// **'Your pick'**
  String get applyYourPick;

  /// Second line of a university row on Pick universities (AP.3): its country (or its own spelling of the programme name) and its yearly fee. place and fee are as the server sends them; keep {place} and {fee} unchanged.
  ///
  /// In en, this message translates to:
  /// **'{place} · {fee} / year'**
  String applyOfferingLine(String place, String fee);

  /// Row at the end of the first five universities on Pick universities (AP.3): shows the rest. keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 more} other{Show {count} more}}'**
  String applyShowMore(int count);

  /// Button at the bottom of Pick universities (AP.3): closes it with the universities ticked. count is how many are ticked (0 to 5); keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'Done · {count} of 5 selected'**
  String applyDoneSelected(int count);

  /// Bold line of the note on Pick universities when 5 are ticked (AP.4); the other rows are disabled.
  ///
  /// In en, this message translates to:
  /// **'That’s 5, the most for one application.'**
  String get applyLimitTitle;

  /// Second line of the same note (AP.4).
  ///
  /// In en, this message translates to:
  /// **'Remove one to pick another.'**
  String get applyLimitBody;

  /// What a screen reader announces while Pick universities loads (AP.3). Not shown on screen.
  ///
  /// In en, this message translates to:
  /// **'Finding the universities that offer it'**
  String get applyOfferingsLoading;

  /// Title of the error state of Pick universities (AP.3) when the list can't load.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t find the universities'**
  String get applyOfferingsErrorTitle;

  /// Body of the same error state (AP.3).
  ///
  /// In en, this message translates to:
  /// **'We couldn’t load the universities that offer this programme. Try again in a moment.'**
  String get applyOfferingsErrorBody;

  /// Body of the offline state of Pick universities (AP.3), under the offline title.
  ///
  /// In en, this message translates to:
  /// **'Finding the universities that offer it needs a connection.'**
  String get applyOfferingsOfflineBody;

  /// Note on Pick universities (AP.3) when only the student's own university offers the programme.
  ///
  /// In en, this message translates to:
  /// **'No other university offers it'**
  String get applyNoOtherTitle;

  /// Line under the same note (AP.3). university is its name as the server sends it; keep {university} unchanged.
  ///
  /// In en, this message translates to:
  /// **'You can still apply to {university} on its own.'**
  String applyNoOtherBody(String university);

  /// Second line of the selection bar shown while an application is in progress (AP.5). count is how many universities are chosen (1 to 5); keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count} of 5 universities'**
  String applyBarCount(int count);

  /// Button on the selection bar (AP.5) that opens the application's universities, and the button at the bottom of the form (AP.7) that opens Review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get applyReview;

  /// What a screen reader announces for the selection bar (AP.5). Not shown on screen. programme is its name; keep {programme} unchanged; keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'Your application: {programme}, {count} of 5 universities'**
  String applyBarLabel(String programme, int count);

  /// Line on the card shown on a university's page when it is in the application in progress (AP.5).
  ///
  /// In en, this message translates to:
  /// **'In your application'**
  String get applyInApplication;

  /// Button on that card (AP.5): removes the university from the application.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get applyRemove;

  /// Title of the sheet listing the application in progress (AP.6), and of the application form (AP.7).
  ///
  /// In en, this message translates to:
  /// **'Your application'**
  String get applyYourApplication;

  /// Button next to the programme in the application sheet (AP.6): goes to Explore to choose another programme.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get applyChange;

  /// Heading of the universities in the application sheet (AP.6).
  ///
  /// In en, this message translates to:
  /// **'Universities'**
  String get applyUniversitiesHeading;

  /// Count next to that heading (AP.6). count is how many universities are chosen (1 to 5); keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count} of 5'**
  String applyCountOfFive(int count);

  /// Line under the programme name in the application sheet (AP.6) and on Review (AP.9): its field and level, as the app shows them elsewhere; keep {field} and {level} unchanged.
  ///
  /// In en, this message translates to:
  /// **'{field} · {level}'**
  String applyProgrammeMeta(String field, String level);

  /// Row in the application sheet (AP.6) that opens Pick universities. Hidden when 5 are chosen.
  ///
  /// In en, this message translates to:
  /// **'Add universities'**
  String get applyAddUniversities;

  /// Main button of the application sheet (AP.6): opens the form. keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Continue · 1 university} other{Continue · {count} universities}}'**
  String applyContinue(int count);

  /// What a screen reader announces for the remove button on a university row (AP.6). Not shown on screen. university is its name; keep {university} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Remove {university}'**
  String applyRemoveUniversity(String university);

  /// Body of the "Sign in to apply" sheet (G.3) when a guest taps Continue in the application sheet (AP.6). programme is its name; keep {programme} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Create a free account or sign in to send your application for {programme}. The universities you picked stay picked.'**
  String applySignInMessage(String programme);

  /// Line under the programme name on the application form (AP.7). keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Sending to 1 university} other{Sending to {count} universities}}'**
  String applySendingTo(int count);

  /// Heading of the student's details on the form (AP.7) and on Review (AP.9).
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get applyYourDetails;

  /// Label of the full name field on the form (AP.7), and of the name on Review (AP.9).
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get applyFullName;

  /// Label of the Country field on the form (AP.7 / AP.8), and of the country on Review (AP.9).
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get applyCountry;

  /// Title of the sheet that lists the countries the student can pick for the application (AP.7 / AP.8).
  ///
  /// In en, this message translates to:
  /// **'Choose your country'**
  String get applyCountrySheetTitle;

  /// Hint of the search field in the country sheet.
  ///
  /// In en, this message translates to:
  /// **'Search countries'**
  String get applyCountrySearchHint;

  /// Error under the Country field when it is empty or its country is not in the server's list (AP.8).
  ///
  /// In en, this message translates to:
  /// **'Choose your country'**
  String get applyErrorCountry;

  /// Error under the Country field after the server rejected the country that was sent (AP.8).
  ///
  /// In en, this message translates to:
  /// **'Choose your country again'**
  String get applyErrorCountryRejected;

  /// Title of the country sheet's error state when the list of countries could not be loaded; the Try again button follows.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the countries'**
  String get applyCountriesLoadError;

  /// Label of the phone field on the form (AP.7), and of the phone on Review (AP.9).
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get applyPhone;

  /// Note under the form's fields (AP.7): editing them doesn't change the account.
  ///
  /// In en, this message translates to:
  /// **'Filled in from your account. Changes here are for this application only.'**
  String get applyAccountNote;

  /// Title of the banner on the form when a field needs fixing (AP.8). keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 thing to fix} other{{count} things to fix}}'**
  String applyFixCount(int count);

  /// Body of that banner when only the phone is missing (AP.8).
  ///
  /// In en, this message translates to:
  /// **'Add your phone number. Everything else is kept.'**
  String get applyFixPhoneEmpty;

  /// Body of that banner in every other case (AP.8): a missing name, a phone number that isn't valid, or both fields.
  ///
  /// In en, this message translates to:
  /// **'Check the marked fields. Everything else is kept.'**
  String get applyFixFields;

  /// Error under the full name field when it is empty (AP.8).
  ///
  /// In en, this message translates to:
  /// **'Enter your full name.'**
  String get applyErrorNameEmpty;

  /// Error under the full name field when it is longer than 101 characters (AP.8).
  ///
  /// In en, this message translates to:
  /// **'Use at most 101 characters.'**
  String get applyErrorNameTooLong;

  /// Error under the phone field when it is empty (AP.8).
  ///
  /// In en, this message translates to:
  /// **'Enter a phone number so the universities can reach you.'**
  String get applyErrorPhoneEmpty;

  /// Title of the Review screen (AP.9), the last step before sending.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get applyReviewTitle;

  /// Heading of the programme section on Review (AP.9).
  ///
  /// In en, this message translates to:
  /// **'Programme'**
  String get applyProgrammeHeading;

  /// Button on each section of Review (AP.9) that opens that part again.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get applyEdit;

  /// What a screen reader announces for the Edit button of a Review section (AP.9). Not shown on screen. section is the section's heading; keep {section} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Edit {section}'**
  String applyEditSection(String section);

  /// Heading of the universities section on Review (AP.9). keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'Universities · {count}'**
  String applyUniversitiesCount(int count);

  /// Note above the send button on Review (AP.9): what happens after sending.
  ///
  /// In en, this message translates to:
  /// **'We send your details to each university on your behalf. A counsellor will call you within two working days.'**
  String get applyNextSteps;

  /// Main button of Review (AP.9): sends the application once. keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Send to 1 university} other{Send to {count} universities}}'**
  String applySendTo(int count);

  /// Title of the banner on Review when sending failed (AP.11).
  ///
  /// In en, this message translates to:
  /// **'We couldn’t send your application'**
  String get applySendFailedTitle;

  /// Body of the same banner (AP.11).
  ///
  /// In en, this message translates to:
  /// **'Nothing was lost. Try again in a moment.'**
  String get applySendFailedBody;

  /// Banner on Review with no connection (AP.12).
  ///
  /// In en, this message translates to:
  /// **'You’re offline. Connect to send; your application is kept.'**
  String get applyOffline;

  /// Button that sends the application again after a failure or with no connection (AP.11, AP.12).
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get applyTryAgain;

  /// Tag on a university row on Review when the student already applied to it for this programme.
  ///
  /// In en, this message translates to:
  /// **'Already applied'**
  String get applyAlreadyAppliedTag;

  /// Notice at the top of Review when some chosen universities already have this application. universities is their names joined by commas; keep {universities} unchanged. count is how many there are (1 to 5) and only picks the form; it is not shown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You already applied to {universities} for this programme. Remove it, or send anyway.} other{You already applied to {universities} for this programme. Remove them, or send anyway.}}'**
  String applyAlreadyAppliedNotice(int count, String universities);

  /// Message on Review when the server answers that some chosen universities no longer exist; they were removed from the application. keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 university is no longer available and was removed. Check and send again.} other{{count} universities are no longer available and were removed. Check and send again.}}'**
  String applyUniversitiesGone(int count);

  /// Title of the screen after a successful send (AP.13). keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Sent to 1 university} other{Sent to {count} universities}}'**
  String applySentTitle(int count);

  /// Body of the same screen (AP.13); the programme name is shown in bold. programme is its name as the server sends it; keep {programme} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Your application for {programme} is on its way. Each university moves at its own pace; a counsellor will call you within two working days.'**
  String applySentBody(String programme);

  /// Main button of the sent screen (AP.13): opens the Applications tab.
  ///
  /// In en, this message translates to:
  /// **'Go to Applications'**
  String get applyGoToApplications;

  /// Second button of the sent screen (AP.13): opens Explore.
  ///
  /// In en, this message translates to:
  /// **'Keep exploring'**
  String get applyKeepExploring;

  /// Short message when a programme or university the student chose (in the application, the comparison or Saved) is no longer in the catalogue. name is its name as the server last sent it; keep {name} unchanged.
  ///
  /// In en, this message translates to:
  /// **'{name} is no longer in the catalogue, so it was removed.'**
  String leftCatalogueNotice(String name);

  /// Title of the Saved tab's screen (F.1).
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedTitle;

  /// Line under the Saved title while the list loads, is empty, failed or is offline (F.3–F.6).
  ///
  /// In en, this message translates to:
  /// **'Your saved programmes'**
  String get savedSubtitle;

  /// Line under the Saved title: how many programmes are saved (F.1). keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 programme} other{{count} programmes}}'**
  String savedCount(int count);

  /// Button on Saved (F.1) that starts picking programmes to compare. Shown with 2 or more saved.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get savedCompare;

  /// Note at the end of the Saved list (F.1).
  ///
  /// In en, this message translates to:
  /// **'Your saved programmes live in your account, so they follow you to a new phone.'**
  String get savedAccountNote;

  /// Header of Saved while picking programmes to compare (F.2). count is how many are picked (0 to 3), total how many are saved; keep {count} unchanged, it is shown with Western digits (0-9) in every language. The same for {total}.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} selected'**
  String savedSelectedCount(int count, int total);

  /// Button that leaves picking programmes to compare (F.2).
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get savedCancel;

  /// Line at the top of Saved while picking programmes to compare (F.2).
  ///
  /// In en, this message translates to:
  /// **'Pick 2 or 3 programmes to compare.'**
  String get savedPickHint;

  /// Button that opens the comparison with the picked programmes (F.2); enabled with 2 or 3. keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Compare 1 programme} other{Compare {count} programmes}}'**
  String savedCompareCount(int count);

  /// Title of the empty Saved list (F.3).
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet'**
  String get savedEmptyTitle;

  /// Body of the empty Saved list (F.3).
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on a programme to keep it here. Compare up to 3 side by side.'**
  String get savedEmptyBody;

  /// Button of the empty Saved list (F.3): opens Explore.
  ///
  /// In en, this message translates to:
  /// **'Explore programmes'**
  String get savedExploreProgrammes;

  /// Title of the Saved list when it can't load (F.5).
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get savedErrorTitle;

  /// Body of the same state (F.5).
  ///
  /// In en, this message translates to:
  /// **'We couldn’t load your saved programmes. Try again in a moment.'**
  String get savedErrorBody;

  /// Title of the Saved list with no connection (F.6), under the offline banner.
  ///
  /// In en, this message translates to:
  /// **'Connect to see your saved programmes'**
  String get savedOfflineTitle;

  /// Body of the same state (F.6).
  ///
  /// In en, this message translates to:
  /// **'They’re kept in your account, so they need a connection to load.'**
  String get savedOfflineBody;

  /// Button that loads the Saved list again (F.5, F.6).
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get savedTryAgain;

  /// Message after saving a programme (F.7).
  ///
  /// In en, this message translates to:
  /// **'Saved to your programmes'**
  String get savedAdded;

  /// Action of that message (F.7): opens the Saved tab.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get savedView;

  /// Message when saving a programme fails; the heart goes back (F.8).
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save this programme. Try again.'**
  String get savedSaveFailed;

  /// Message when removing a saved programme fails; it comes back (F.8's style).
  ///
  /// In en, this message translates to:
  /// **'Couldn’t remove this programme. Try again.'**
  String get savedRemoveFailed;

  /// Action of those messages (F.8): tries the same change again.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get savedRetry;

  /// Message after removing a programme from Saved (F.7's style).
  ///
  /// In en, this message translates to:
  /// **'Removed from Saved'**
  String get savedRemoved;

  /// Action of that message: saves the programme again.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get savedUndo;

  /// Title of the sheet shown when a guest taps the heart (F.9).
  ///
  /// In en, this message translates to:
  /// **'Sign in to save'**
  String get savedPromptTitle;

  /// Body of the same sheet (F.9). programme is its name as the server sends it; keep {programme} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Create a free account or sign in, and we’ll save {programme} right after. Your saved programmes follow you to any phone.'**
  String savedPromptMessage(String programme);

  /// Last button of the same sheet (F.9): closes it.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get savedPromptNotNow;

  /// What a screen reader announces for the empty heart (F.1, P.1). Not shown on screen. programme is its name; keep {programme} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Save {programme}'**
  String savedHeartAdd(String programme);

  /// What a screen reader announces for the filled heart (F.1, P.1). Not shown on screen. programme is its name; keep {programme} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Remove {programme} from Saved'**
  String savedHeartRemove(String programme);

  /// Title of the comparison (C.1). count is how many programmes it holds (1 to 3); keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'Compare · {count}'**
  String compareTitle(int count);

  /// Switch at the top of the comparison (C.1, C.2): hides the rows that are the same for every programme.
  ///
  /// In en, this message translates to:
  /// **'Only show differences'**
  String get compareOnlyDifferences;

  /// Row label in the comparison (C.1): the programme's name.
  ///
  /// In en, this message translates to:
  /// **'Programme'**
  String get compareRowProgramme;

  /// Row label in the comparison (C.1): the yearly fee.
  ///
  /// In en, this message translates to:
  /// **'Fee / year'**
  String get compareRowFee;

  /// Row label in the comparison (C.1).
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get compareRowDuration;

  /// Row label in the comparison (C.1): diploma, bachelor and so on.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get compareRowLevel;

  /// Row label in the comparison (C.1).
  ///
  /// In en, this message translates to:
  /// **'Study mode'**
  String get compareRowStudyMode;

  /// Row label in the comparison (C.1): the months a programme starts.
  ///
  /// In en, this message translates to:
  /// **'Intakes'**
  String get compareRowIntakes;

  /// Row label in the comparison, shown only when a programme lists a scholarship.
  ///
  /// In en, this message translates to:
  /// **'Scholarship'**
  String get compareRowScholarship;

  /// Value in the comparison when a programme doesn't list that detail (C.1).
  ///
  /// In en, this message translates to:
  /// **'Not listed'**
  String get compareNotListed;

  /// Note under the comparison (C.1).
  ///
  /// In en, this message translates to:
  /// **'Fees are shown as each university publishes them. Currencies aren’t stated, so treat them as a guide. Grey values are the same for all.'**
  String get compareFeesNote;

  /// Empty third column of the comparison with 2 programmes (C.3): goes to Explore.
  ///
  /// In en, this message translates to:
  /// **'Add a programme'**
  String get compareAddProgramme;

  /// Message after adding a programme to the comparison (C.4). count is how many it now holds (1 to 3); keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'Added to compare · {count} of 3'**
  String compareAdded(int count);

  /// Message after taking a programme out of the comparison from its page.
  ///
  /// In en, this message translates to:
  /// **'Removed from compare'**
  String get compareRemoved;

  /// Action of the compare messages (C.4, C.5): opens the comparison.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get compareView;

  /// Message when the comparison already holds 3 programmes (C.5).
  ///
  /// In en, this message translates to:
  /// **'You can compare 3 at a time. Remove one first.'**
  String get compareFull;

  /// Title of the comparison with fewer than 2 programmes (C.6).
  ///
  /// In en, this message translates to:
  /// **'Add another programme'**
  String get compareNeedsMoreTitle;

  /// Body of the same state (C.6).
  ///
  /// In en, this message translates to:
  /// **'Compare needs 2 or 3 programmes. Add one from a programme’s page or from Saved.'**
  String get compareNeedsMoreBody;

  /// Button of the same state (C.6): opens Explore.
  ///
  /// In en, this message translates to:
  /// **'Explore programmes'**
  String get compareExploreProgrammes;

  /// Second button of the same state (C.6), for signed-in students: opens the Saved tab.
  ///
  /// In en, this message translates to:
  /// **'Open Saved'**
  String get compareOpenSaved;

  /// What a screen reader announces for the compare button on a programme's page when it isn't in the comparison. Not shown on screen. programme is its name; keep {programme} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Add {programme} to compare'**
  String compareAdd(String programme);

  /// What a screen reader announces for the compare button on a programme's page when it is in the comparison, and for the remove button on a comparison column. Not shown on screen. programme is its name and university the university it is at, so two columns with the same programme name read differently; keep {programme} and {university} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Remove {programme} at {university} from compare'**
  String compareRemove(String programme, String university);

  /// Small line under the Applications title on the empty, loading, error and offline states (MA.3-MA.6). The list itself shows the count instead (MA.1).
  ///
  /// In en, this message translates to:
  /// **'Your applications'**
  String get applicationsSubtitle;

  /// Line under the Applications title when the list is loaded (MA.1): how many applications the student has sent. keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 sent} other{{count} sent}}'**
  String applicationsSentCount(int count);

  /// Number of universities an application was sent to, on each application card (MA.1). keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 university} other{{count} universities}}'**
  String applicationsUniversityCount(int count);

  /// Date line on an application card in the list (MA.1). date is already formatted by the app in the active language (day, month, year); keep {date} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Sent {date}'**
  String applicationsSentOn(String date);

  /// Title of the app bar on one application's details (MA.2) and on its not-found state (MA.7).
  ///
  /// In en, this message translates to:
  /// **'Application'**
  String get applicationsDetailTitle;

  /// Date line on the programme card of one application's details (MA.2). date is already formatted by the app in the active language (day, month, year); keep {date} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Sent on {date}'**
  String applicationsDetailSentOn(String date);

  /// Heading above the list of universities on one application's details (MA.2). keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Sent to 1 university} other{Sent to {count} universities}}'**
  String applicationsSentTo(int count);

  /// Information note at the bottom of one application's details (MA.2). It repeats the promise of the apply flow's note. 'My documents' is the name of the screen documentsTitle.
  ///
  /// In en, this message translates to:
  /// **'A counsellor calls you within two working days of sending. Your documents go to each university from My documents.'**
  String get applicationsNextSteps;

  /// Name shown for a university or programme that has left the catalogue when the application carries no name for it (MA.2).
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get applicationsUnavailable;

  /// Title of the empty Applications tab (MA.3).
  ///
  /// In en, this message translates to:
  /// **'No applications yet'**
  String get applicationsEmptyTitle;

  /// Body of the empty Applications tab (MA.3).
  ///
  /// In en, this message translates to:
  /// **'Pick a programme, choose up to 5 universities that offer it, and send one application. It shows up here.'**
  String get applicationsEmptyBody;

  /// Button of the empty Applications tab (MA.3): opens Explore.
  ///
  /// In en, this message translates to:
  /// **'Explore programmes'**
  String get applicationsEmptyAction;

  /// Title of the Applications tab when the list can't load (MA.5).
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get applicationsErrorTitle;

  /// Body of the same state (MA.5).
  ///
  /// In en, this message translates to:
  /// **'We couldn’t load your applications. Try again in a moment.'**
  String get applicationsErrorBody;

  /// Title of the Applications tab with no connection (MA.6), under the offline banner.
  ///
  /// In en, this message translates to:
  /// **'Connect to see your applications'**
  String get applicationsOfflineTitle;

  /// Body of the same state (MA.6).
  ///
  /// In en, this message translates to:
  /// **'Your applications are kept in your account, so they need a connection to load.'**
  String get applicationsOfflineBody;

  /// Button that loads the applications again (MA.5, MA.6) or one application again (MA.2 error and offline).
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get applicationsTryAgain;

  /// Title when an application's link doesn't match one of the student's applications (MA.7).
  ///
  /// In en, this message translates to:
  /// **'We can’t find this application'**
  String get applicationsNotFoundTitle;

  /// Body of the same state (MA.7).
  ///
  /// In en, this message translates to:
  /// **'The link may be out of date, or the application belongs to another account.'**
  String get applicationsNotFoundBody;

  /// Button of the not-found state (MA.7), and of the apply flow's success screen: opens the Applications tab.
  ///
  /// In en, this message translates to:
  /// **'Go to Applications'**
  String get applicationsGoToApplications;

  /// What a screen reader announces while the Applications list loads (MA.4). Not shown on screen.
  ///
  /// In en, this message translates to:
  /// **'Loading your applications'**
  String get applicationsLoading;

  /// What a screen reader announces while one application's details load (MA.2). Not shown on screen.
  ///
  /// In en, this message translates to:
  /// **'Loading this application'**
  String get applicationsDetailLoading;

  /// What a screen reader announces for a university row on one application's details when the row opens the university (MA.2). Not shown on screen. university is its name; keep {university} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Open {university}'**
  String applicationsOpenUniversity(String university);

  /// Title of the My documents screen (D.1) and of the Profile row that opens it (D.14).
  ///
  /// In en, this message translates to:
  /// **'My documents'**
  String get documentsTitle;

  /// Name of the passport document type: group label on My documents (D.1), choice in the type sheet (D.2), type in the preview (D.15).
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get documentsPassport;

  /// Name of the attachment document type (singular): choice in the type sheet (D.2), title word in the source sheet (D.3), type in the preview (D.16). The group label on My documents (D.1) is the plural 'Attachments'.
  ///
  /// In en, this message translates to:
  /// **'Attachment'**
  String get documentsAttachment;

  /// Group label on My documents (D.1) over the student's attachments: certificates, transcripts and other supporting files. Plural, because the group can hold up to 10 files. The Passport group keeps the label 'Passport'; 'Attachment' (singular) is the name of the document type in the type sheet, the source sheet and the preview.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get documentsAttachmentsGroup;

  /// Counter beside the Attachments group's label on My documents (D.1): how many files the group holds. count is the number of files; keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{count} files}}'**
  String documentsFilesCount(int count);

  /// Counter beside the Passport group's label on My documents (D.1), for example '1 of 1': how many files the group holds out of the most it can hold. Keep {count} and {max} unchanged, they are shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max}'**
  String documentsGroupCountOf(int count, int max);

  /// Note under the Attachment choice in the type sheet (D.2) when the student already has the most attachments the server allows, so the choice is disabled. max is that number (10 today); keep {max} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'You can keep up to {max, plural, =1{1 attachment} other{{max} attachments}}. Delete one to add another.'**
  String documentsAttachmentLimitNote(int max);

  /// Message on a failed upload row (D.5) when the server refused an attachment because the student has the most attachments it allows, and a refreshed list confirms it. It has no Try again, because trying again would fail until a file is deleted. max is that number (10 today); keep {max} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'You already have {max, plural, =1{1 attachment} other{{max} attachments}}. Delete one to add another.'**
  String documentsFailedAttachmentLimit(int max);

  /// Second line of the My documents row on Profile when the passport and at least one attachment are uploaded (D.14). count is the number of attachments; keep {count} unchanged, it is shown with Western digits (0-9) in every language. 'Passport' is the name of the passport document type.
  ///
  /// In en, this message translates to:
  /// **'Passport · {count, plural, =1{1 attachment} other{{count} attachments}}'**
  String documentsSummaryPassportAttachments(int count);

  /// Information note at the bottom of My documents (D.1). 15 MB is the largest file; photos are made smaller by the app. Keep 'PDF', 'JPG', 'PNG' and '15 MB' in Latin script.
  ///
  /// In en, this message translates to:
  /// **'Only you and your counsellor see these. They go to the universities you apply to. PDF, JPG or PNG, up to 15 MB each.'**
  String get documentsPrivacyNote;

  /// Small line under the Upload button of the empty My documents screen (D.10). Keep 'PDF', 'JPG', 'PNG' and '15 MB' in Latin script.
  ///
  /// In en, this message translates to:
  /// **'PDF, JPG or PNG, up to 15 MB each.'**
  String get documentsFormatsHint;

  /// Main button of My documents (D.1, D.10, D.13): opens the sheet that asks what the student is uploading.
  ///
  /// In en, this message translates to:
  /// **'Upload a document'**
  String get documentsUpload;

  /// Second line of a document row (D.1): file type and upload date, with no file size. kind is PDF, JPG or PNG, always in Latin script and left to right. date is already formatted by the app in the active language (day, month, year); keep {date} unchanged. Keep {kind} and {date} unchanged.
  ///
  /// In en, this message translates to:
  /// **'{kind} · {date}'**
  String documentsRowMeta(String kind, String date);

  /// Title of the sheet that asks which type of document is being uploaded (D.2).
  ///
  /// In en, this message translates to:
  /// **'What are you uploading?'**
  String get documentsPickTypeTitle;

  /// Explanation under Passport in the type sheet (D.2).
  ///
  /// In en, this message translates to:
  /// **'The photo page. You can have one; a new one replaces it.'**
  String get documentsPassportHint;

  /// Explanation under Attachment in the type sheet (D.2).
  ///
  /// In en, this message translates to:
  /// **'Certificates, transcripts and any other supporting file.'**
  String get documentsAttachmentHint;

  /// Shown under the Passport choice in the type sheet while a passport is uploading (D.2), and in the document row while its file goes up (D.4).
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get documentsUploading;

  /// Title of the sheet that asks where the passport comes from (D.3).
  ///
  /// In en, this message translates to:
  /// **'Add your passport'**
  String get documentsAddPassportTitle;

  /// Title of the sheet that asks where the attachment comes from (D.3, Attachment).
  ///
  /// In en, this message translates to:
  /// **'Add an attachment'**
  String get documentsAddAttachmentTitle;

  /// Line under the title of the source sheet (D.3). Keep 'PDF', 'JPG', 'PNG' and '15 MB' in Latin script.
  ///
  /// In en, this message translates to:
  /// **'PDF, JPG or PNG, up to 15 MB. Photos are made smaller automatically.'**
  String get documentsSourceHint;

  /// Extra line in the source sheet when the type is Attachment (D.3): one file is added at a time, and up to the server's maximum are kept. max is that number (10 today); keep {max} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'Add one file at a time. You can keep up to {max, plural, =1{1 attachment} other{{max} attachments}}.'**
  String documentsAttachmentNote(int max);

  /// Option of the source sheet (D.3): opens the camera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get documentsSourceCamera;

  /// Explanation under Take a photo when the type is Passport (D.3).
  ///
  /// In en, this message translates to:
  /// **'Lay the photo page flat in good light.'**
  String get documentsSourceCameraPassportHint;

  /// Explanation under Take a photo when the type is Attachment (D.3).
  ///
  /// In en, this message translates to:
  /// **'Lay the page flat in good light.'**
  String get documentsSourceCameraAttachmentHint;

  /// Option of the source sheet (D.3): opens the photo library.
  ///
  /// In en, this message translates to:
  /// **'Choose from photos'**
  String get documentsSourcePhotos;

  /// Explanation under Choose from photos (D.3).
  ///
  /// In en, this message translates to:
  /// **'A photo already on your phone.'**
  String get documentsSourcePhotosHint;

  /// Option of the source sheet (D.3): opens the phone's file picker.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get documentsSourceFile;

  /// Explanation under Choose a file (D.3). Keep 'PDF' in Latin script.
  ///
  /// In en, this message translates to:
  /// **'A PDF or image from Files.'**
  String get documentsSourceFileHint;

  /// Progress of an upload in its document row (D.4). percent is a whole number from 0 to 100; keep {percent} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String documentsProgress(int percent);

  /// Button on a failed upload row (D.5): sends the same file again.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get documentsRetry;

  /// Message on a failed upload row when the phone lost its connection (D.5).
  ///
  /// In en, this message translates to:
  /// **'Upload failed. Check your connection.'**
  String get documentsFailedNetwork;

  /// Message on a failed upload row when the server didn't answer in time (D.5).
  ///
  /// In en, this message translates to:
  /// **'Upload failed. It took too long. Try again.'**
  String get documentsFailedTimeout;

  /// Message on a failed upload row when the server refuses the file for its size (D.5).
  ///
  /// In en, this message translates to:
  /// **'Upload failed. This file is too big.'**
  String get documentsFailedTooLarge;

  /// Message on a failed upload row for any other server problem (D.5).
  ///
  /// In en, this message translates to:
  /// **'Upload failed. Something went wrong on our side. Try again.'**
  String get documentsFailedServer;

  /// Title of the message when the chosen file is not a PDF, JPG or PNG (D.6). Keep 'PDF', 'JPG' and 'PNG' in Latin script in the body.
  ///
  /// In en, this message translates to:
  /// **'That file type isn’t supported'**
  String get documentsRejectedTypeTitle;

  /// Body of the same message (D.6).
  ///
  /// In en, this message translates to:
  /// **'Choose a PDF, JPG or PNG. Nothing was uploaded.'**
  String get documentsRejectedTypeBody;

  /// Title of the message when a PDF is over 15 MB (D.6).
  ///
  /// In en, this message translates to:
  /// **'That file is too big'**
  String get documentsRejectedBigTitle;

  /// Body of the same message (D.6). name is the file's name and size its size with the unit (8.4 MB), both shown with Western digits and left to right (the app isolates them inside the sentence); keep {name} and {size} unchanged.
  ///
  /// In en, this message translates to:
  /// **'{name} is {size}. Choose a PDF, JPG or PNG up to 15 MB. Nothing was uploaded.'**
  String documentsRejectedBigBody(String name, String size);

  /// Title of the message when the chosen file is empty, damaged, or a photo that can't be made smaller and stay readable (D.6).
  ///
  /// In en, this message translates to:
  /// **'We can’t use this file'**
  String get documentsRejectedUnusableTitle;

  /// Body of the same message (D.6).
  ///
  /// In en, this message translates to:
  /// **'It may be empty or damaged, or too large to make smaller. Choose another PDF, JPG or PNG. Nothing was uploaded.'**
  String get documentsRejectedUnusableBody;

  /// Title of the sheet shown when the student refused camera access (D.7).
  ///
  /// In en, this message translates to:
  /// **'Camera access is off'**
  String get documentsCameraOffTitle;

  /// Body of the camera sheet when the type is Passport (D.7). 'Apply Uni' is the app's name in Latin script.
  ///
  /// In en, this message translates to:
  /// **'To photograph your passport, allow camera access for Apply Uni in Settings. You can also choose a photo or a file instead.'**
  String get documentsCameraOffPassportBody;

  /// Body of the camera sheet when the type is Attachment (D.7). 'Apply Uni' is the app's name in Latin script.
  ///
  /// In en, this message translates to:
  /// **'To photograph a document, allow camera access for Apply Uni in Settings. You can also choose a photo or a file instead.'**
  String get documentsCameraOffAttachmentBody;

  /// Title of the sheet shown when photo library access is off (D.7, photos variant).
  ///
  /// In en, this message translates to:
  /// **'Photos access is off'**
  String get documentsPhotosOffTitle;

  /// Body of the photos sheet when the type is Passport (D.7). 'Apply Uni' is the app's name in Latin script.
  ///
  /// In en, this message translates to:
  /// **'To choose a photo of your passport, allow photos access for Apply Uni in Settings. You can also take a photo or choose a file instead.'**
  String get documentsPhotosOffPassportBody;

  /// Body of the photos sheet when the type is Attachment (D.7). 'Apply Uni' is the app's name in Latin script.
  ///
  /// In en, this message translates to:
  /// **'To choose a photo of a document, allow photos access for Apply Uni in Settings. You can also take a photo or choose a file instead.'**
  String get documentsPhotosOffAttachmentBody;

  /// Button of the access sheet (D.7): opens the phone's Settings for this app. Shown only where the app can open them.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get documentsOpenSettings;

  /// Button of the access sheet (D.7): opens the file picker.
  ///
  /// In en, this message translates to:
  /// **'Choose a file instead'**
  String get documentsChooseFileInstead;

  /// Button of the access sheet (D.7): closes it.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get documentsNotNow;

  /// Title of the delete confirmation sheet (D.8). The file's name is shown under it by the app.
  ///
  /// In en, this message translates to:
  /// **'Delete this document?'**
  String get documentsDeleteTitle;

  /// Body of the delete confirmation sheet (D.8).
  ///
  /// In en, this message translates to:
  /// **'Universities you apply to from now on won’t receive it. This can’t be undone.'**
  String get documentsDeleteBody;

  /// Destructive button of the delete confirmation sheet (D.8).
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get documentsDelete;

  /// Button of the delete confirmation sheet (D.8) that keeps the document.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get documentsDeleteCancel;

  /// Message when deleting a document fails; the document stays in the list (D.8's style).
  ///
  /// In en, this message translates to:
  /// **'Couldn’t delete this document. Try again.'**
  String get documentsDeleteFailed;

  /// Title of the sheet shown when the student already has a passport and picks Passport again (D.9).
  ///
  /// In en, this message translates to:
  /// **'Replace your passport?'**
  String get documentsReplacePassportTitle;

  /// Body of the same sheet (D.9). name is the file's name, always shown left to right (the app isolates it inside a sentence); keep {name} unchanged.
  ///
  /// In en, this message translates to:
  /// **'You can keep one passport. The new one replaces {name} once it’s uploaded.'**
  String documentsReplacePassportBody(String name);

  /// Button of the replace sheet (D.9) and of the preview's footer (D.15): goes on to choose the new file.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get documentsReplace;

  /// Button of the replace sheet (D.9): closes it and keeps the file the student has.
  ///
  /// In en, this message translates to:
  /// **'Keep the current one'**
  String get documentsKeepCurrent;

  /// Title of My documents when nothing is uploaded (D.10).
  ///
  /// In en, this message translates to:
  /// **'No documents yet'**
  String get documentsEmptyTitle;

  /// Body of the same state (D.10).
  ///
  /// In en, this message translates to:
  /// **'Upload your passport and supporting files once. We send them to the universities you apply to.'**
  String get documentsEmptyBody;

  /// Title of My documents when it can't load (D.12).
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get documentsErrorTitle;

  /// Body of the same state (D.12).
  ///
  /// In en, this message translates to:
  /// **'We couldn’t load your documents. Try again in a moment.'**
  String get documentsErrorBody;

  /// Title of My documents with no connection (D.13), under the offline banner.
  ///
  /// In en, this message translates to:
  /// **'Connect to see your documents'**
  String get documentsOfflineTitle;

  /// Body of the same state (D.13).
  ///
  /// In en, this message translates to:
  /// **'Documents aren’t kept on this phone, so they need a connection. Uploading and deleting wait until you’re back online.'**
  String get documentsOfflineBody;

  /// Button that loads the documents again (D.12, D.13) or opens the preview again (D.18, D.19).
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get documentsTryAgain;

  /// Second line of the My documents row on Profile when only the passport is missing (D.14).
  ///
  /// In en, this message translates to:
  /// **'Passport missing'**
  String get documentsSummaryNoPassport;

  /// Second line of the My documents row on Profile when the passport is uploaded and no attachment is (D.14).
  ///
  /// In en, this message translates to:
  /// **'No attachments'**
  String get documentsSummaryNoAttachment;

  /// Second line of the My documents row on Profile when neither document is uploaded (D.14).
  ///
  /// In en, this message translates to:
  /// **'Nothing uploaded yet'**
  String get documentsSummaryNone;

  /// Pill on a PDF preview (D.16): the page being read and how many pages there are. Keep {page} and {pages} unchanged, they are shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{page} / {pages}'**
  String documentsPreviewPage(int page, int pages);

  /// Footer of the preview (D.15, D.16, D.17): the document's type, then its file type and upload date. type is Passport or Attachment (documentsPassport or documentsAttachment); meta is the row's second line (documentsRowMeta). Keep {type} and {meta} unchanged.
  ///
  /// In en, this message translates to:
  /// **'{type} · {meta}'**
  String documentsPreviewFooter(String type, String meta);

  /// Hint on an image preview (D.15).
  ///
  /// In en, this message translates to:
  /// **'Pinch to zoom'**
  String get documentsPreviewZoomHint;

  /// Shown while a preview opens (D.17).
  ///
  /// In en, this message translates to:
  /// **'Opening…'**
  String get documentsPreviewOpening;

  /// Title of the preview when the document can't be opened (D.18).
  ///
  /// In en, this message translates to:
  /// **'We couldn’t open this document'**
  String get documentsPreviewErrorTitle;

  /// Body of the same state (D.18).
  ///
  /// In en, this message translates to:
  /// **'It’s still saved in your documents. Try again in a moment.'**
  String get documentsPreviewErrorBody;

  /// Title of the preview when the file is of a kind the app can't show, so trying again would not help (D.18 without Try again).
  ///
  /// In en, this message translates to:
  /// **'We can’t show this file here'**
  String get documentsPreviewCannotShowTitle;

  /// Body of the same state (D.18 without Try again).
  ///
  /// In en, this message translates to:
  /// **'It’s still saved in your documents. It just can’t be previewed.'**
  String get documentsPreviewCannotShowBody;

  /// Title of the preview with no connection (D.19), under the offline banner.
  ///
  /// In en, this message translates to:
  /// **'Connect to open this document'**
  String get documentsPreviewOfflineTitle;

  /// Body of the same state (D.19).
  ///
  /// In en, this message translates to:
  /// **'Documents aren’t kept on this phone, so opening one needs a connection.'**
  String get documentsPreviewOfflineBody;

  /// What a screen reader announces while My documents loads (D.11). Not shown on screen.
  ///
  /// In en, this message translates to:
  /// **'Loading your documents'**
  String get documentsLoading;

  /// What a screen reader announces for a document row, which opens its preview (D.1). Not shown on screen. name is the file's name, always shown left to right (the app isolates it inside a sentence); keep {name} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String documentsOpenLabel(String name);

  /// What a screen reader announces for the trash button of a document row (D.1). Not shown on screen. name is the file's name, always shown left to right (the app isolates it inside a sentence); keep {name} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String documentsDeleteLabel(String name);

  /// What a screen reader announces for the cancel (X) button of an upload in progress (D.4). Not shown on screen. name is the file's name, always shown left to right (the app isolates it inside a sentence); keep {name} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Cancel uploading {name}'**
  String documentsCancelUploadLabel(String name);

  /// What a screen reader announces for an upload in progress (D.4). Not shown on screen. name is the file's name, always shown left to right (the app isolates it inside a sentence); keep {name} unchanged. percent is a whole number from 0 to 100; keep {percent} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'Uploading {name}, {percent} percent'**
  String documentsUploadingLabel(String name, int percent);

  /// What a screen reader announces for the Retry button of a failed upload (D.5). Not shown on screen. name is the file's name, always shown left to right (the app isolates it inside a sentence); keep {name} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Retry uploading {name}'**
  String documentsRetryLabel(String name);

  /// What a screen reader announces for the close (X) button of a failed upload row (D.5). Not shown on screen. name is the file's name, always shown left to right (the app isolates it inside a sentence); keep {name} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Dismiss the failed upload of {name}'**
  String documentsCloseFailedLabel(String name);

  /// What a screen reader announces for the close (X) button of the preview (D.15-D.19). Not shown on screen.
  ///
  /// In en, this message translates to:
  /// **'Close preview'**
  String get documentsClosePreview;

  /// What a screen reader announces for the trash button of the preview (D.15-D.18). Not shown on screen.
  ///
  /// In en, this message translates to:
  /// **'Delete this document'**
  String get documentsPreviewDeleteLabel;

  /// What a screen reader announces for the image in an image preview (D.15). Not shown on screen. name is the file's name, always shown left to right (the app isolates it inside a sentence); keep {name} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Preview of {name}'**
  String documentsPreviewImageLabel(String name);

  /// What a screen reader announces for the icon of a PDF in a document row (D.1). Not shown on screen. Keep 'PDF' in Latin script.
  ///
  /// In en, this message translates to:
  /// **'PDF document'**
  String get documentsKindPdf;

  /// What a screen reader announces for the icon of a JPG or PNG in a document row (D.1). Not shown on screen.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get documentsKindImage;

  /// What a screen reader announces for the icon of a file of an unknown kind in a document row (D.1). Not shown on screen.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get documentsKindUnknown;

  /// Title of the notice on Review when the student has uploaded neither document (US10); Send stays off until both are uploaded.
  ///
  /// In en, this message translates to:
  /// **'Upload your passport and an attachment first'**
  String get applyDocumentsMissingBoth;

  /// Title of the same notice when only the passport is missing (US10).
  ///
  /// In en, this message translates to:
  /// **'Upload your passport first'**
  String get applyDocumentsMissingPassport;

  /// Title of the same notice when only the attachment is missing (US10).
  ///
  /// In en, this message translates to:
  /// **'Upload an attachment first'**
  String get applyDocumentsMissingAttachment;

  /// Button of the same notice (US10): opens My documents. 'My documents' is the name of the screen documentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Go to My documents'**
  String get applyDocumentsGo;

  /// Label of the group of unread notifications at the top of the Notifications list (N.2).
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get notificationsGroupNew;

  /// Label of the group of notifications the student has already read, under the unread ones in the Notifications list (N.2).
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get notificationsGroupEarlier;

  /// Time at the end of a notification's title line in the list (N.2) when it was sent less than a minute ago. Older ones show minutes, hours or a date.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get notificationsTimeNow;

  /// Time at the end of a notification's title line in the list (N.2) when it was sent between 1 and 59 minutes ago, for example '5m'. count is the number of minutes; keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count}m'**
  String notificationsTimeMinutes(int count);

  /// Time at the end of a notification's title line in the list (N.2) when it was sent between 1 and 23 hours ago, for example '3h'. count is the number of hours; keep {count} unchanged, it is shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count}h'**
  String notificationsTimeHours(int count);

  /// Title of the Notifications screen when the student has no notifications (N.4).
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notificationsEmptyTitle;

  /// Body of the Notifications empty state (N.4), under the title. The button under it is 'Back to Explore'.
  ///
  /// In en, this message translates to:
  /// **'When a university replies, a document is needed, or there’s news about your applications, you’ll see it here.'**
  String get notificationsEmptyBody;

  /// Body of the Notifications error state (N.11), under the title 'Something went wrong' and above the Try again button.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t load your notifications. Try again in a moment.'**
  String get notificationsLoadErrorBody;

  /// Title of the Notifications screen with no connection (N.12), under the offline banner.
  ///
  /// In en, this message translates to:
  /// **'Connect to see your notifications'**
  String get notificationsOfflineTitle;

  /// Body of the Notifications offline state (N.12), under the title and above the Try again button.
  ///
  /// In en, this message translates to:
  /// **'Your notifications are kept in your account, so they need a connection to load.'**
  String get notificationsOfflineBody;

  /// Message of the snackbar when the server refused to mark a notification as read; the notification goes back to unread (N.13). 'It' is the notification the student tapped.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t mark it as read. Try again.'**
  String get notificationsMarkReadFailed;

  /// Message of the same snackbar (N.13) when the phone had no connection, so the notification went back to unread. No frame draws it; written in the frame's tone.
  ///
  /// In en, this message translates to:
  /// **'You’re offline. Try again when you’re connected.'**
  String get notificationsMarkReadOffline;

  /// Action at the end of the snackbar of N.13: marks the same notification as read again. Short, because it shares one line with the message.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get notificationsMarkReadRetry;

  /// Title of the banner at the top of the Notifications list while the phone doesn't let the app send notifications (N.7).
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get notificationsOffTitle;

  /// Body of N.7's banner, under its title.
  ///
  /// In en, this message translates to:
  /// **'You’ll only see updates when you open the app.'**
  String get notificationsOffBody;

  /// Link at the bottom of N.7's banner. It asks for permission again, or opens the phone's settings when the system won't ask a second time.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get notificationsOffAction;

  /// Title of the sheet that asks the student, once after the first sign-in, whether to allow notifications (N.6). It comes before the system's own question.
  ///
  /// In en, this message translates to:
  /// **'Get told when something moves?'**
  String get notificationsPromptTitle;

  /// Body of N.6's sheet, under its title; the three short lines below it say what the student will be told about.
  ///
  /// In en, this message translates to:
  /// **'Applications take weeks. We’ll notify you when a university replies, a document is needed, or your counsellor has news, so you don’t have to keep checking.'**
  String get notificationsPromptBody;

  /// First short line of N.6's sheet, next to a university icon: what the student will be told about.
  ///
  /// In en, this message translates to:
  /// **'University replies'**
  String get notificationsPromptReplies;

  /// Second short line of N.6's sheet, next to a document icon.
  ///
  /// In en, this message translates to:
  /// **'Documents you need to send'**
  String get notificationsPromptDocuments;

  /// Third short line of N.6's sheet, next to a chat icon.
  ///
  /// In en, this message translates to:
  /// **'News from your counsellor'**
  String get notificationsPromptCounsellor;

  /// Main button of N.6's sheet. It opens the system's question about notifications.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications'**
  String get notificationsPromptAllow;

  /// Second button of N.6's sheet. It closes the sheet without asking the system.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notificationsPromptLater;

  /// Accessibility label read by screen readers for the banner that drops from the top while the app is open and a notification arrives (N.8). title is the notification's title exactly as the server sent it, in either language; keep {title} unchanged.
  ///
  /// In en, this message translates to:
  /// **'New notification: {title}'**
  String notificationsBannerLabel(String title);

  /// Name of the app's notification channel in the Android system settings (Settings, Apps, Notifications). It is created at start, so it is a separate key from the screen's title.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsChannelName;

  /// Label of the Google and Apple sign-in buttons on Welcome, Sign in, the sign-in refused and offline screens, and of the re-verify button when deleting an account. provider is the brand name, 'Google' or 'Apple', always in Latin letters; keep {provider} unchanged. Follows each provider's approved button titles.
  ///
  /// In en, this message translates to:
  /// **'Continue with {provider}'**
  String socialContinueWith(String provider);

  /// Label of the Google and Apple buttons on Create account (A.3). provider is the brand name, 'Google' or 'Apple', always in Latin letters; keep {provider} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Sign up with {provider}'**
  String socialSignUpWith(String provider);

  /// Accessibility label read by screen readers for the spinner on a provider button while the provider's own sign-in is open (A.16). provider is 'Google' or 'Apple'; keep {provider} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Signing in with {provider}'**
  String socialSigningIn(String provider);

  /// Banner at the top of Sign in (and Create account) when the provider sign-in worked but the server refused it, or when no reply came. provider is 'Google' or 'Apple'; keep {provider} unchanged.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t sign you in with {provider}. Try again, or sign in with your email.'**
  String socialFailed(String provider);

  /// Banner at the top of Sign in, Welcome and Create account while the phone has no connection; the provider buttons are disabled.
  ///
  /// In en, this message translates to:
  /// **'You’re offline. Connect to sign in.'**
  String get socialOffline;

  /// Banner on Sign in when the server says the email belongs to a staff or agent account, which cannot use a provider sign-in. Google and Apple are brand names, always in Latin letters.
  ///
  /// In en, this message translates to:
  /// **'Google and Apple sign-in is only for student accounts. Use your email and password instead.'**
  String get socialStudentsOnly;

  /// Banner when the provider refuses a second provider because the same email already uses the other one and this phone knows which. method is 'Google' or 'Apple', always in Latin letters; keep {method} unchanged.
  ///
  /// In en, this message translates to:
  /// **'This email already signs in with {method}. Continue with {method} instead.'**
  String socialOtherMethod(String method);

  /// Banner for the same refusal as socialOtherMethod when this phone doesn't know which method was used before.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account with another sign-in method. Continue with the method you used before.'**
  String get socialOtherMethodUnknown;

  /// Message on Complete your account, Link account and the delete-account re-verify screens when the provider's sign-in has expired (about an hour, or 5 minutes for deleting) and the student must ask the provider again. provider is 'Google' or 'Apple'; keep {provider} unchanged.
  ///
  /// In en, this message translates to:
  /// **'That took too long. Continue with {provider} again. What you typed is kept.'**
  String socialExpired(String provider);

  /// Message when the Apple account the student chose is already linked to another ApplyUni account. Shown on Link account, Link your existing account and Connected accounts. Nothing is changed. Apple ID is Apple's own name and stays in Latin letters.
  ///
  /// In en, this message translates to:
  /// **'This Apple ID is already used by another ApplyUni account, so it can’t be connected here.'**
  String get socialLinkedElsewhereApple;

  /// Same message as socialLinkedElsewhereApple, for a Google account. Google is a brand name and stays in Latin letters.
  ///
  /// In en, this message translates to:
  /// **'This Google account is already used by another ApplyUni account, so it can’t be connected here.'**
  String get socialLinkedElsewhereGoogle;

  /// Small label above the title of Complete your account. provider is 'Google' or 'Apple'; keep {provider} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Signed in with {provider}'**
  String completeAccountSignedInWith(String provider);

  /// Title of the screen a new student sees after their first Google or Apple sign-in.
  ///
  /// In en, this message translates to:
  /// **'Complete your account'**
  String get completeAccountTitle;

  /// Line under the title of Complete your account, explaining why the phone number is asked.
  ///
  /// In en, this message translates to:
  /// **'One more step. Your counsellor uses your phone number to follow up on your applications.'**
  String get completeAccountBody;

  /// Note under the locked email field of Complete your account. provider is 'Google' or 'Apple'; keep {provider} unchanged.
  ///
  /// In en, this message translates to:
  /// **'From your {provider} account. You can’t change it here.'**
  String completeAccountEmailNote(String provider);

  /// Note under the locked email field when Apple shared a private relay address (an address like x7k2q9@privaterelay.appleid.com). Apple and Apple ID stay in Latin letters.
  ///
  /// In en, this message translates to:
  /// **'Apple’s private relay address. Emails we send reach your Apple ID inbox.'**
  String get completeAccountRelayNote;

  /// Button that creates the account from the provider sign-in on Complete your account.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get completeAccountContinue;

  /// Consent line near the Continue button of Complete your account. terms is the tappable signUpConsentTerms link and privacy the tappable signUpConsentPrivacy link; keep {terms} and {privacy} unchanged.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to our {terms} and {privacy}.'**
  String completeAccountConsent(String terms, String privacy);

  /// First part of the link under Complete your account; followed by completeAccountUseAnother, which is the tappable part.
  ///
  /// In en, this message translates to:
  /// **'Not you?'**
  String get completeAccountNotYou;

  /// Tappable part of the link under Complete your account. It signs out of the provider and opens its account chooser again.
  ///
  /// In en, this message translates to:
  /// **'Use another account'**
  String get completeAccountUseAnother;

  /// Message under the phone field of Complete your account when the server says another account already uses the number. Followed by the completeAccountLinkInstead link.
  ///
  /// In en, this message translates to:
  /// **'This number is already used by an ApplyUni account. Is it yours?'**
  String get completeAccountPhoneTaken;

  /// Tappable link under the phone message, and at the bottom of Complete your account after completeAccountHaveAccount. It opens Link your existing account.
  ///
  /// In en, this message translates to:
  /// **'Link it instead'**
  String get completeAccountLinkInstead;

  /// Question above the completeAccountLinkInstead link at the bottom of Complete your account.
  ///
  /// In en, this message translates to:
  /// **'Already have an ApplyUni account?'**
  String get completeAccountHaveAccount;

  /// Title of Link account, shown when the provider's email already belongs to a password account.
  ///
  /// In en, this message translates to:
  /// **'You already have an account'**
  String get linkAccountTitle;

  /// Explanation under the title of Link account. provider is 'Google' or 'Apple'; keep {provider} unchanged. 'Continue with Google' is the provider button's title.
  ///
  /// In en, this message translates to:
  /// **'An ApplyUni account already uses this email. Enter its password once to link {provider} to it. After that, Continue with {provider} signs you straight in.'**
  String linkAccountBody(String provider);

  /// Accessibility label read by screen readers for the pair of logos at the top of Link account. provider is 'Google' or 'Apple'; keep {provider} unchanged.
  ///
  /// In en, this message translates to:
  /// **'{provider} and ApplyUni'**
  String linkAccountLogosLabel(String provider);

  /// Message under the password field of Link account after a wrong password.
  ///
  /// In en, this message translates to:
  /// **'That password isn’t right. Try again or reset it.'**
  String get linkAccountWrongPassword;

  /// Main button of Link account and Link your existing account.
  ///
  /// In en, this message translates to:
  /// **'Link and sign in'**
  String get linkAccountButton;

  /// Banner on Link account and Link your existing account when the link failed for any reason other than a wrong password or an account used elsewhere.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t link your account. Please try again.'**
  String get linkAccountGeneralError;

  /// Title of the screen opened by 'Link it instead' on Complete your account.
  ///
  /// In en, this message translates to:
  /// **'Link your existing account'**
  String get linkExistingTitle;

  /// Explanation under the title of Link your existing account. provider is 'Google' or 'Apple'; keep {provider} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Enter the email and password of the ApplyUni account you already have. We’ll link this {provider} sign-in to it, so either one opens the same account.'**
  String linkExistingBody(String provider);

  /// Accessibility label read by screen readers for the profile card at the top of the Profile tab. name and email are the student's own; keep {name} and {email} unchanged.
  ///
  /// In en, this message translates to:
  /// **'{name}, {email}. Opens your profile details.'**
  String profileCardLabel(String name, String email);

  /// Accessibility label read by screen readers for the round picture with the student's initials on the Profile tab. name is the student's own; keep {name} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Profile picture of {name}'**
  String profileAvatarLabel(String name);

  /// Banner on the Profile tab and Profile details while the phone has no connection. The details are kept on the phone, so they still show.
  ///
  /// In en, this message translates to:
  /// **'You’re offline. Showing your saved details.'**
  String get profileOfflineBanner;

  /// Title of the view-only profile details screen.
  ///
  /// In en, this message translates to:
  /// **'Profile details'**
  String get profileDetailsTitle;

  /// Label of the name row in Profile details.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileDetailsName;

  /// Label of the row in Profile details that lists the methods this phone knows open the account (Password, Google, Apple).
  ///
  /// In en, this message translates to:
  /// **'Sign-in methods'**
  String get profileDetailsMethods;

  /// Note under the details in Profile details. Details can't be edited in the app.
  ///
  /// In en, this message translates to:
  /// **'To change your name, email or phone, contact us and we’ll update them for you.'**
  String get profileDetailsChangeNote;

  /// Button under the note in Profile details that opens Contact us.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get profileDetailsContactButton;

  /// Shown in place of the phone number when this phone doesn't have it (a session saved by an older version of the app). It is a dash in every language.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get profileDetailsPhoneUnknown;

  /// Heading of the Account section on the Profile tab (My documents, Connected accounts, Change password).
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsSectionAccount;

  /// Heading of the Preferences section on the Profile tab (Language, Notifications).
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsSectionPreferences;

  /// Heading of the section with Contact us, WhatsApp, Call us and Email us on the Profile tab.
  ///
  /// In en, this message translates to:
  /// **'Reach us'**
  String get settingsSectionReachUs;

  /// Heading of the Legal section (Privacy policy, Terms of use) on the Profile tab.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get settingsSectionLegal;

  /// Heading of the About section (Rate, Version) on the Profile tab.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsSectionAbout;

  /// Second line of the Contact us row on the Profile tab.
  ///
  /// In en, this message translates to:
  /// **'Leave a message and we’ll call you back'**
  String get settingsContactSubtitle;

  /// Row on the Profile tab that opens the privacy policy in the in-app browser.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacyPolicy;

  /// Row on the Profile tab that opens the terms of use in the in-app browser.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get settingsTermsOfUse;

  /// Row on the Profile tab that opens the app's store page. Hidden until the store page is set up. ApplyUni is the brand name and stays in Latin letters.
  ///
  /// In en, this message translates to:
  /// **'Rate ApplyUni'**
  String get settingsRateApp;

  /// Label of the row on the Profile tab that shows the app's version and build, for example '1.0.0 (12)'. The row does nothing when tapped.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// Value of the Notifications row on the Profile tab when the phone allows this app's notifications.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsNotificationsOn;

  /// Value of the Notifications row when the phone doesn't allow this app's notifications. Shown in the accent colour.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsNotificationsOff;

  /// Second line of the Notifications row while the notifications are off. Tapping the row opens the phone's settings for the app.
  ///
  /// In en, this message translates to:
  /// **'Turn them on in your phone’s Settings'**
  String get settingsNotificationsOffHint;

  /// Note at the bottom of the language sheet opened from the Language row on the Profile tab.
  ///
  /// In en, this message translates to:
  /// **'The app restarts its screens in the new language. Programme and university names stay as the universities write them.'**
  String get settingsLanguageSheetNote;

  /// Second line of the Arabic card in the language sheet (ST.3): the English name of the language, shown under its own name whatever the current language is. The English card's second line is languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get languageArabicEnglishName;

  /// Accessibility hint read by screen readers for the rows that leave the app (WhatsApp, Call us, Email us, Privacy policy, Terms of use, Rate ApplyUni).
  ///
  /// In en, this message translates to:
  /// **'Opens outside the app'**
  String get settingsExternalLinkLabel;

  /// Title of the Connected accounts screen, and label of its row in the Account section of the Profile tab.
  ///
  /// In en, this message translates to:
  /// **'Connected accounts'**
  String get connectedTitle;

  /// Line under the title of Connected accounts.
  ///
  /// In en, this message translates to:
  /// **'Sign in to ApplyUni with any of these. Each one opens the same account.'**
  String get connectedIntro;

  /// Name of the email-and-password row in Connected accounts.
  ///
  /// In en, this message translates to:
  /// **'Email and password'**
  String get connectedEmailPassword;

  /// Value shown on a Connected accounts row whose sign-in method opens this account.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connectedStatus;

  /// Button on a Connected accounts row, and the confirm button of the connect-password sheet.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connectedConnect;

  /// Second line of the Apple row in Connected accounts while Apple isn't connected. Apple ID stays in Latin letters.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your Apple ID'**
  String get connectedHintApple;

  /// Second line of the Google row in Connected accounts while Google isn't connected. Google stays in Latin letters.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your Google account'**
  String get connectedHintGoogle;

  /// Note at the bottom of Connected accounts. Disconnecting a method isn't offered in the app.
  ///
  /// In en, this message translates to:
  /// **'Connected sign-in methods can’t be removed in the app. Contact us if you need one removed.'**
  String get connectedRemoveNote;

  /// Note under the other provider's row in Connected accounts for an account created with Google or Apple, which has no password, so the Connect button isn't offered.
  ///
  /// In en, this message translates to:
  /// **'Connecting another sign-in method needs an ApplyUni password, and this account doesn’t have one.'**
  String get connectedProviderOnlyNote;

  /// Title of the sheet that asks for the ApplyUni password before linking a provider. provider is 'Google' or 'Apple'; keep {provider} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Connect {provider}'**
  String connectedSheetTitle(String provider);

  /// Text of the connect-password sheet when linking Apple.
  ///
  /// In en, this message translates to:
  /// **'Enter your ApplyUni password once to connect this Apple ID. You won’t be asked again.'**
  String get connectedSheetBodyApple;

  /// Text of the connect-password sheet when linking Google.
  ///
  /// In en, this message translates to:
  /// **'Enter your ApplyUni password once to connect this Google account. You won’t be asked again.'**
  String get connectedSheetBodyGoogle;

  /// Message under the password field of the connect-password sheet after a wrong password. The sheet stays open.
  ///
  /// In en, this message translates to:
  /// **'That password isn’t right. Try again.'**
  String get connectedWrongPassword;

  /// Toast after a provider was connected. provider is 'Google' or 'Apple'; keep {provider} unchanged.
  ///
  /// In en, this message translates to:
  /// **'{provider} is now connected to your account.'**
  String connectedDone(String provider);

  /// Banner at the top of Connected accounts while the phone has no connection. The Connect buttons are disabled.
  ///
  /// In en, this message translates to:
  /// **'You’re offline. Connect to link an account.'**
  String get connectedOffline;

  /// Banner on Connected accounts when linking failed for any reason other than a wrong password or an account used elsewhere. provider is 'Google' or 'Apple'; keep {provider} unchanged.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t connect {provider}. Please try again.'**
  String connectedFailed(String provider);

  /// Name of WhatsApp in the Reach us rows, the contact buttons and the 'couldn't open' toast. The Arabic uses WhatsApp's Arabic name.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get reachUsWhatsApp;

  /// Row on the Profile tab and title of the sheet that lists the phone numbers to call.
  ///
  /// In en, this message translates to:
  /// **'Call us'**
  String get reachUsCallUs;

  /// Row on the Profile tab that opens the mail app with a new message to the support address.
  ///
  /// In en, this message translates to:
  /// **'Email us'**
  String get reachUsEmailUs;

  /// Title of the sheet that lists the WhatsApp contacts by country. 'WhatsApp us' is used as a verb: a request to message the team on WhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp us'**
  String get reachUsWhatsAppSheetTitle;

  /// Line under the title of the WhatsApp contacts sheet.
  ///
  /// In en, this message translates to:
  /// **'Pick a number to open a WhatsApp chat.'**
  String get reachUsWhatsAppSheetBody;

  /// Line under the title of the call numbers sheet. Nothing is dialled until the student taps call in the phone app.
  ///
  /// In en, this message translates to:
  /// **'Pick a number to open your dialler.'**
  String get reachUsCallSheetBody;

  /// Label of the first entry in the call numbers sheet, the main number, before the country offices.
  ///
  /// In en, this message translates to:
  /// **'Main office'**
  String get reachUsMainOffice;

  /// Accessibility label read by screen readers for an entry in the WhatsApp and call sheets. country is the country's name in the app's language; number is the phone number, read left to right; keep {country} and {number} unchanged.
  ///
  /// In en, this message translates to:
  /// **'{country}, {number}'**
  String reachUsEntryLabel(String country, String number);

  /// Name of the phone (dialler) app, inserted in reachUsCouldNotOpen as {app}.
  ///
  /// In en, this message translates to:
  /// **'the phone app'**
  String get reachUsAppPhone;

  /// Name of the mail app, inserted in reachUsCouldNotOpen as {app}.
  ///
  /// In en, this message translates to:
  /// **'your mail app'**
  String get reachUsAppMail;

  /// Toast when WhatsApp, the dialler or the mail app can't be opened. app is the app's name (reachUsWhatsApp, reachUsAppPhone or reachUsAppMail); keep {app} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open {app}. Is it installed?'**
  String reachUsCouldNotOpen(String app);

  /// Toast when Rate ApplyUni can't open the app's store page.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open the store page. Try again.'**
  String get reachUsStoreCouldNotOpen;

  /// Title of the Contact us screen, and label of its row on the Profile tab.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get contactTitle;

  /// Line under the title of the contact form.
  ///
  /// In en, this message translates to:
  /// **'Leave a message and a counsellor will call you back, usually within one working day.'**
  String get contactIntro;

  /// Note above the form for a signed-in student, whose name and phone are prefilled and editable.
  ///
  /// In en, this message translates to:
  /// **'We filled in your name and phone from your profile.'**
  String get contactPrefilledNote;

  /// Label of the name field of the contact form.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get contactNameLabel;

  /// Label of the message field of the contact form.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get contactMessageLabel;

  /// Placeholder text inside the empty message field.
  ///
  /// In en, this message translates to:
  /// **'How can we help?'**
  String get contactMessageHint;

  /// Character counter under the message field. count is the characters typed and max the limit (500); keep both unchanged, shown with Western digits (0-9) in every language.
  ///
  /// In en, this message translates to:
  /// **'{count}/{max}'**
  String contactCounter(int count, int max);

  /// Button that sends the contact form.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get contactSend;

  /// Accessibility label read by screen readers for the spinner in the Send button while the message is sent.
  ///
  /// In en, this message translates to:
  /// **'Sending your message'**
  String get contactSending;

  /// Message under the phone field of the contact form when the number is too short or invalid for its country.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get contactErrorPhoneInvalid;

  /// Message under the message field of the contact form when it is empty or blank.
  ///
  /// In en, this message translates to:
  /// **'Write a message'**
  String get contactErrorMessageEmpty;

  /// Message under the name field of the contact form when the name is longer than 100 characters.
  ///
  /// In en, this message translates to:
  /// **'Use at most 100 characters.'**
  String get contactErrorNameTooLong;

  /// Message under the message field of the contact form when a pasted text is longer than 500 characters.
  ///
  /// In en, this message translates to:
  /// **'Use at most 500 characters.'**
  String get contactErrorMessageTooLong;

  /// Banner at the top of the contact form when sending failed. The typed text is kept.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t send your message. Your text is still here. Try again.'**
  String get contactFailed;

  /// Banner at the top of the contact form while the phone has no connection. Send is disabled and the text is kept.
  ///
  /// In en, this message translates to:
  /// **'You’re offline. Your message is kept; send it when you’re back online.'**
  String get contactOffline;

  /// Heading above the WhatsApp, Call and Email buttons at the bottom of the contact form.
  ///
  /// In en, this message translates to:
  /// **'Or reach us directly'**
  String get contactReachDirectly;

  /// Short label of the call button under 'Or reach us directly'.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get contactDirectCall;

  /// Short label of the email button under 'Or reach us directly'.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get contactDirectEmail;

  /// Title of the screen that replaces the form after a message was sent.
  ///
  /// In en, this message translates to:
  /// **'Message sent'**
  String get contactSentTitle;

  /// Text of the sent screen. name is the first name the student typed; phone is their number with the country code, shown left to right (in bold); keep {name} and {phone} unchanged.
  ///
  /// In en, this message translates to:
  /// **'Thanks, {name}. A counsellor will call you on {phone}, usually within one working day.'**
  String contactSentBody(String name, String phone);

  /// Button on the sent screen that closes Contact us.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get contactDone;

  /// Banner at the top of the contact form for a guest whose message the server refused because it needs an account. The typed text is kept.
  ///
  /// In en, this message translates to:
  /// **'For now, a message can only be sent from an account. Your text is kept here.'**
  String get contactNeedsAccountBanner;

  /// Title of the card that replaces the Send button on the contact form after a guest's message was refused. The card holds the Sign in and Create an account buttons.
  ///
  /// In en, this message translates to:
  /// **'Sign in to send your message'**
  String get contactNeedsAccountTitle;

  /// Title of the delete-account screens, and label of the Delete account row at the bottom of the Profile tab.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountTitle;

  /// Heading of the first delete-account screen.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountHeading;

  /// Line under the heading of the first delete-account screen.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your ApplyUni account. You can’t undo it.'**
  String get deleteAccountIntro;

  /// Heading of the list of what deleting the account removes. The list is a placeholder until the backend confirms what is removed.
  ///
  /// In en, this message translates to:
  /// **'What gets deleted'**
  String get deleteAccountListTitle;

  /// First item of the list of what gets deleted (PLACEHOLDER until the backend confirms).
  ///
  /// In en, this message translates to:
  /// **'Your profile and contact details'**
  String get deleteAccountItemProfile;

  /// Item of the list of what gets deleted (PLACEHOLDER until the backend confirms).
  ///
  /// In en, this message translates to:
  /// **'Your applications and their history'**
  String get deleteAccountItemApplications;

  /// Item of the list of what gets deleted (PLACEHOLDER until the backend confirms).
  ///
  /// In en, this message translates to:
  /// **'Saved programmes'**
  String get deleteAccountItemSaved;

  /// Item of the list of what gets deleted (PLACEHOLDER until the backend confirms).
  ///
  /// In en, this message translates to:
  /// **'Uploaded documents'**
  String get deleteAccountItemDocuments;

  /// Item of the list of what gets deleted (PLACEHOLDER until the backend confirms).
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get deleteAccountItemNotifications;

  /// Note under the list of what gets deleted (PLACEHOLDER until the backend confirms what happens to applications already sent).
  ///
  /// In en, this message translates to:
  /// **'Applications already sent to universities can’t be withdrawn by deleting your account. Contact us first if you want to cancel one.'**
  String get deleteAccountSentNote;

  /// Main button of the first delete-account screen; it opens the confirmation sheet.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get deleteAccountContinue;

  /// Second button of the first delete-account screen; it goes back and deletes nothing.
  ///
  /// In en, this message translates to:
  /// **'Keep my account'**
  String get deleteAccountKeep;

  /// Title of the confirmation sheet.
  ///
  /// In en, this message translates to:
  /// **'Delete your account permanently?'**
  String get deleteAccountSheetTitle;

  /// Text of the confirmation sheet.
  ///
  /// In en, this message translates to:
  /// **'Next, confirm it’s you. Once deleted, your account, applications and documents are gone for good.'**
  String get deleteAccountSheetBody;

  /// Main button of the confirmation sheet; it goes on to confirming the student's identity.
  ///
  /// In en, this message translates to:
  /// **'Yes, delete my account'**
  String get deleteAccountSheetConfirm;

  /// Title of the screens that ask for the password or a provider sign-in before deleting.
  ///
  /// In en, this message translates to:
  /// **'Confirm it’s you'**
  String get deleteAccountConfirmTitle;

  /// Line under the title when the account has a password.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to delete your account.'**
  String get deleteAccountPasswordBody;

  /// Message under the password field after a wrong password. Nothing is deleted.
  ///
  /// In en, this message translates to:
  /// **'That password isn’t right. Try again.'**
  String get deleteAccountWrongPassword;

  /// Button that deletes the account after the password is entered.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccountButton;

  /// Label of the button while the deletion is running; the screen is locked.
  ///
  /// In en, this message translates to:
  /// **'Deleting…'**
  String get deleteAccountDeleting;

  /// Line under the title for an account that has no password. provider is 'Google' or 'Apple'; keep {provider} unchanged. The button below is socialContinueWith.
  ///
  /// In en, this message translates to:
  /// **'You signed up with {provider}. Sign in with {provider} again to delete your account.'**
  String deleteAccountProviderBody(String provider);

  /// Title shown after the password when this phone knows the account is linked to Apple.
  ///
  /// In en, this message translates to:
  /// **'One more step'**
  String get deleteAccountAppleStepTitle;

  /// Text under deleteAccountAppleStepTitle. Apple stays in Latin letters. The button below is socialContinueWith.
  ///
  /// In en, this message translates to:
  /// **'Your password is right. This account is also linked to Apple, so continue with Apple once more and we’ll withdraw Apple’s access from ApplyUni. Then your account is deleted.'**
  String get deleteAccountAppleStepBody;

  /// Note under the Continue with Apple button on the One more step screen.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been deleted yet. If you cancel, your account stays as it is.'**
  String get deleteAccountAppleStepNote;

  /// Banner when the student signs in with another Google or Apple account than the one this account uses. provider is 'Google' or 'Apple'; keep {provider} unchanged.
  ///
  /// In en, this message translates to:
  /// **'That isn’t the {provider} account you use here. Nothing was deleted. Sign in with the right one.'**
  String deleteAccountWrongProvider(String provider);

  /// Banner when the deletion failed (server error or no reply). The student stays signed in.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t delete your account. Nothing has changed. Try again.'**
  String get deleteAccountFailed;

  /// Banner at the top of the delete-account screens while the phone has no connection. The buttons are disabled.
  ///
  /// In en, this message translates to:
  /// **'You’re offline. Connect to delete your account.'**
  String get deleteAccountOffline;

  /// Toast on Welcome after the account was deleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get deleteAccountDone;

  /// Generic Cancel button, used by the link, connect and delete-account sheets and screens.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;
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
