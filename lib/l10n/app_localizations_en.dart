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

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authEmailHint => 'you@example.com';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authContinueAsGuest => 'Continue as guest';

  @override
  String get authOrDivider => 'or';

  @override
  String stepCounter(int step, int total) {
    return '$step / $total';
  }

  @override
  String get errorNameEmpty => 'Enter a name.';

  @override
  String get errorNameTooLong => 'Use at most 50 characters.';

  @override
  String get errorEmailEmpty => 'Enter your email.';

  @override
  String get errorEmailInvalid => 'Enter a valid email address.';

  @override
  String get errorEmailTooLong => 'Use at most 254 characters.';

  @override
  String get errorPhoneEmpty => 'Enter your phone number.';

  @override
  String get errorPhoneInvalid => 'Enter a valid number for this country code.';

  @override
  String get errorPhoneTooLong =>
      'Use at most 15 digits, including the country code.';

  @override
  String get errorPasswordEmpty => 'Enter your password.';

  @override
  String get errorPasswordTooShort => 'Use at least 6 characters.';

  @override
  String get errorPasswordTooLong => 'Use at most 100 characters.';

  @override
  String get errorFieldRejected => 'Check this and try again.';

  @override
  String get signInTitle => 'Welcome back';

  @override
  String get signInSubtitle => 'Your shortlist and applications are waiting.';

  @override
  String get signInButton => 'Sign in';

  @override
  String get signInForgotPassword => 'Forgot password?';

  @override
  String get signInCreateAccountLink => 'Create an account';

  @override
  String get signInInvalidCredentials => 'The email or password is incorrect.';

  @override
  String get signInTooManyAttempts =>
      'Too many attempts. Please try again later.';

  @override
  String signInWaitCountdown(int seconds) {
    return 'Try again in $seconds s';
  }

  @override
  String get signInExpiredBannerTitle => 'Your session has expired.';

  @override
  String get signInExpiredBannerBody => 'Please sign in again.';

  @override
  String get signInAccountCreatedBanner =>
      'Your account was created. Sign in to continue.';

  @override
  String get signUpTitle => 'Create your account';

  @override
  String get signUpSubtitle =>
      'Free. Your shortlist and documents stay in one place.';

  @override
  String get signUpFirstNameLabel => 'First name';

  @override
  String get signUpLastNameLabel => 'Last name';

  @override
  String get signUpPhoneLabel => 'Phone';

  @override
  String get signUpPhoneHint => '10 1234 5678';

  @override
  String get passwordRuleLength => 'At least 6 characters';

  @override
  String get passwordRuleUpperCase => 'A capital letter (A–Z)';

  @override
  String get passwordRuleLowerCase => 'A small letter (a–z)';

  @override
  String get passwordRuleDigit => 'A number (0–9)';

  @override
  String get passwordRuleSymbol => 'A symbol, such as _ or !';

  @override
  String get checklistItemMet => 'done';

  @override
  String get checklistItemNotMet => 'not yet';

  @override
  String get errorPasswordWeak => 'Add what’s missing from the list below.';

  @override
  String get signUpButton => 'Create account';

  @override
  String signUpConsent(String terms, String privacy) {
    return 'By creating an account you agree to our $terms and $privacy.';
  }

  @override
  String get signUpConsentTerms => 'Terms';

  @override
  String get signUpConsentPrivacy => 'Privacy Policy';

  @override
  String get signUpNotReady => 'Not ready?';

  @override
  String get signUpHaveAccount => 'Already have an account?';

  @override
  String get signUpSignInLink => 'Sign in';

  @override
  String get signUpEmailTaken => 'This email already has an account.';

  @override
  String get signUpEmailTakenAction => 'Sign in instead';

  @override
  String get signUpGeneralError =>
      'We couldn’t create your account. Please try again.';

  @override
  String get linkOpenFailed => 'We couldn’t open the page. Please try again.';

  @override
  String get countrySheetTitle => 'Country code';

  @override
  String get countrySheetSearchHint => 'Search country or code';

  @override
  String get countrySheetSelected => 'Selected';

  @override
  String get countrySheetAll => 'All countries';

  @override
  String get countrySheetNoResultsTitle => 'No matches';

  @override
  String get countrySheetNoResults => 'No countries match your search.';

  @override
  String accountCreatedTitle(String firstName) {
    return 'You’re in, $firstName';
  }

  @override
  String get accountCreatedBody =>
      'Your account is ready. Save programmes, compare them and apply with one form.';

  @override
  String accountCreatedSignedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get accountCreatedSaveTitle => 'Save to your shortlist';

  @override
  String get accountCreatedSaveBody => 'Synced across your devices';

  @override
  String get accountCreatedApplyTitle => 'Apply to several universities';

  @override
  String get accountCreatedApplyBody => 'One form for all of them';

  @override
  String get accountCreatedTrackTitle => 'Track every application';

  @override
  String get accountCreatedTrackBody => 'We’ll tell you when anything changes';

  @override
  String get accountCreatedStart => 'Start exploring';

  @override
  String get welcomeLocation => 'Kuala Lumpur · Malaysia';

  @override
  String get welcomeTitle =>
      '2,565 programmes in Malaysia. We’ll help you pick one.';

  @override
  String get welcomeBody =>
      '28 universities, one application form, and a counsellor who follows up for you.';

  @override
  String get welcomeStart => 'Start exploring';

  @override
  String get welcomeHaveAccount => 'I already have an account';

  @override
  String get howItWorksTitle => 'How it works';

  @override
  String get howItWorksSubtitle =>
      'Four steps. You do the first three; we take it from there.';

  @override
  String get howItWorksStep1Title => 'Discover programmes & fields';

  @override
  String get howItWorksStep1Body => 'Browse by field and level';

  @override
  String get howItWorksStep2Title => 'Choose programme & university';

  @override
  String get howItWorksStep2Body => 'Shortlist, then apply to one or several';

  @override
  String get howItWorksStep3Title => 'Documents & application';

  @override
  String get howItWorksStep3Body =>
      'Your details, passport and supporting files';

  @override
  String get howItWorksStep4Title => 'Submit your application';

  @override
  String get howItWorksStep4Body => 'You authorise; we submit and follow up';

  @override
  String get howItWorksFootnote =>
      'After you submit, follow each university in Applications. A counsellor confirms what’s needed.';

  @override
  String get howItWorksContinue => 'Continue';

  @override
  String get profileComingSoon => 'Full account settings are coming soon.';

  @override
  String get profileSignedInAs => 'Signed in as';

  @override
  String get profileSignOut => 'Sign out';

  @override
  String get signOutSheetTitle => 'Sign out?';

  @override
  String get signOutSheetBody =>
      'You’ll need your email and password to sign in again. Your applications stay safe in your account.';

  @override
  String get signOutConfirm => 'Sign out';

  @override
  String get signOutCancel => 'Cancel';

  @override
  String get guestPromptTitle => 'You’re browsing as a guest';

  @override
  String get guestPromptSavedBody =>
      'Sign in or create an account to save universities and programmes.';

  @override
  String get guestPromptApplicationsBody =>
      'Sign in or create an account to apply and follow your applications.';

  @override
  String get guestPromptProfileBody =>
      'Sign in or create an account to see your profile.';

  @override
  String get guestPromptSignIn => 'Sign in';

  @override
  String get guestPromptCreateAccount => 'Create account';

  @override
  String get forgotPasswordTitle => 'Reset your password';

  @override
  String get forgotPasswordPlaceholderBody =>
      'Resetting your password from the app is coming soon.';

  @override
  String get resetEmailBody =>
      'Enter your account email and we’ll send you a 6-digit code.';

  @override
  String get resetSendCode => 'Send code';

  @override
  String get resetSendingHint => 'Sending can take up to a minute.';

  @override
  String get resetRememberedIt => 'Remembered it?';

  @override
  String get resetSignInLink => 'Sign in';

  @override
  String get resetCodeTitle => 'Enter the code';

  @override
  String resetCodeSentTo(String email) {
    return 'If $email has an account, we’ve sent it a code.';
  }

  @override
  String get resetCodeSpamHint => 'Didn’t get it? Check your spam folder.';

  @override
  String resetResendIn(String time) {
    return 'Resend in $time';
  }

  @override
  String get resetResendCode => 'Resend code';

  @override
  String get resetResendUnavailable => 'Resend code, not available yet';

  @override
  String get resetResendAvailable => 'You can request a new code now.';

  @override
  String get resetNewCodeSent => 'New code requested. Check your email.';

  @override
  String get resetCodeChecking => 'Checking the code…';

  @override
  String get resetCodeWrong =>
      'That code didn’t work. Check it, or request a new one.';

  @override
  String get resetCodeExpired => 'This code has expired. Request a new one.';

  @override
  String get resetCodeTooMany => 'Too many wrong codes. Request a new code.';

  @override
  String get otpFieldLabel => 'Code';

  @override
  String otpDigitOf(int position, int total) {
    return 'digit $position of $total';
  }

  @override
  String get resetNewPasswordTitle => 'Choose a new password';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get confirmNewPasswordLabel => 'Confirm new password';

  @override
  String get passwordsMatch => 'Passwords match';

  @override
  String get errorPasswordsDontMatch => 'Passwords don’t match.';

  @override
  String get errorConfirmEmpty => 'Enter the new password again.';

  @override
  String get resetSaveAndSignIn => 'Save and sign in';

  @override
  String get passwordUpdatedTitle => 'Password updated';

  @override
  String get passwordUpdatedBody =>
      'You’re signed in with your new password. Use it next time you sign in on another device.';

  @override
  String passwordUpdatedSignedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get passwordUpdatedContinue => 'Continue';

  @override
  String get signInPasswordUpdatedBanner =>
      'Password updated. Sign in with your new password.';

  @override
  String get profileChangePassword => 'Change password';

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String get changePasswordStaySignedIn =>
      'You’ll stay signed in on this device.';

  @override
  String get currentPasswordLabel => 'Current password';

  @override
  String get changePasswordForgotCurrent => 'Forgot your current password?';

  @override
  String get changePasswordButton => 'Update password';

  @override
  String changePasswordWaitCountdown(int seconds) {
    return 'Try again in $seconds s';
  }

  @override
  String get errorCurrentPasswordWrong => 'Your current password is incorrect.';

  @override
  String get errorPasswordSameAsCurrent =>
      'Choose a password different from your current one.';

  @override
  String get passwordUpdatedSnackbar => 'Password updated';
}
