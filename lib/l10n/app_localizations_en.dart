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
  String get guestPromptSignIn => 'Sign in';

  @override
  String get forgotPasswordTitle => 'Reset your password';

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
  String get resetCodeTooMany => 'Too many wrong codes. Try again later.';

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

  @override
  String get exploreTitle => 'Find your programme';

  @override
  String get exploreSubtitle => 'Pick a field, then a level.';

  @override
  String get exploreLanguageToggle => 'EN · ع';

  @override
  String get universitySearchHint => 'Search universities by name';

  @override
  String get exploreBrowseByField => 'Browse by field';

  @override
  String programmeCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText programmes',
      one: '$countText programme',
    );
    return '$_temp0';
  }

  @override
  String get universitiesTitle => 'Universities';

  @override
  String exploreSeeAll(int count) {
    return 'See all $count';
  }

  @override
  String exploreSeeAllUniversitiesLabel(int count) {
    return 'See all $count universities';
  }

  @override
  String exploreSeeAllFieldsLabel(int count) {
    return 'See all $count fields';
  }

  @override
  String fieldsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fields',
      one: '1 field',
    );
    return '$_temp0';
  }

  @override
  String allFieldsSummary(String fields, String programmes) {
    return '$fields · $programmes';
  }

  @override
  String get allFieldsEmptyTitle => 'No fields yet';

  @override
  String universitiesCountIn(int count, String country) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count universities in $country',
      one: '1 university in $country',
    );
    return '$_temp0';
  }

  @override
  String universitiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count universities',
      one: '1 university',
    );
    return '$_temp0';
  }

  @override
  String searchResultCount(int count, String query) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results for “$query”',
      one: '1 result for “$query”',
    );
    return '$_temp0';
  }

  @override
  String get searchOtherUniversities => 'Other universities';

  @override
  String searchNoResultsTitle(String query) {
    return 'No universities match “$query”';
  }

  @override
  String get searchNoResultsBody =>
      'Check the spelling, or try the name in English or Arabic. You can also browse by field.';

  @override
  String get searchClear => 'Clear search';

  @override
  String get universitiesEmptyTitle => 'No universities yet';

  @override
  String get universitiesEmptyBody =>
      'The catalogue is being updated. Pull down to refresh, or check back soon.';

  @override
  String get universitiesEmptyRefresh => 'Refresh';

  @override
  String universityFromFee(String fee) {
    return 'from $fee / year';
  }

  @override
  String universityLogoLabel(String university) {
    return '$university logo';
  }

  @override
  String universityPhotoLabel(String university) {
    return 'Photo of $university';
  }

  @override
  String get universityLabel => 'University';

  @override
  String get universityFeesFrom => 'Fees from';

  @override
  String get universityStudents => 'Students';

  @override
  String get programmesLabel => 'Programmes';

  @override
  String get catalogueReadMore => 'Read more';

  @override
  String get seeEveryProgramme => 'See every programme at this university';

  @override
  String levelSelectorLabel(String level) {
    return 'Programme level: $level';
  }

  @override
  String get levelSheetTitle => 'Level';

  @override
  String get levelAll => 'All levels';

  @override
  String get universityNotFoundTitle => 'We can’t find this university';

  @override
  String get catalogueNotFoundBody =>
      'It may have left the catalogue, or the link is out of date.';

  @override
  String get catalogueBrowseUniversities => 'Browse universities';

  @override
  String get catalogueBackToExplore => 'Back to Explore';

  @override
  String get catalogueTryAgain => 'Try again';

  @override
  String get catalogueErrorTitle => 'Something went wrong';

  @override
  String get exploreLoadErrorTitle => 'We couldn’t load programmes';

  @override
  String get exploreLoadErrorBody =>
      'Check your connection and try again. If you’re online, the catalogue may be busy.';

  @override
  String get universitiesLoadErrorTitle => 'We couldn’t load universities';

  @override
  String get fieldLoadErrorBody =>
      'We couldn’t load programmes in this field. Try again in a moment.';

  @override
  String get universityLoadErrorBody =>
      'We couldn’t load this university. Try again in a moment.';

  @override
  String get programmesLoadErrorBody =>
      'We couldn’t load this university’s programmes. Try again in a moment.';

  @override
  String get programmeLoadErrorBody =>
      'We couldn’t load this programme. Try again in a moment.';

  @override
  String get catalogueOfflineTitle => 'Connect to see this';

  @override
  String get fieldOfflineBody => 'This field needs a connection.';

  @override
  String get universityOfflineBody => 'This university needs a connection.';

  @override
  String get programmesOfflineBody => 'This list needs a connection.';

  @override
  String get programmeOfflineBody => 'This programme needs a connection.';

  @override
  String get programmesLoadMoreFailed => 'Couldn’t load more programmes.';

  @override
  String fieldOfferLevel(int count, String level) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'offer a $level in this field',
      one: 'offers a $level in this field',
    );
    return '$_temp0';
  }

  @override
  String fieldOfferAny(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'offer programmes in this field',
      one: 'offers programmes in this field',
    );
    return '$_temp0';
  }

  @override
  String fieldMoreAtLevel(int count, String level) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count more $level programmes',
      one: '+ 1 more $level programme',
    );
    return '$_temp0';
  }

  @override
  String fieldMoreAny(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count more programmes',
      one: '+ 1 more programme',
    );
    return '$_temp0';
  }

  @override
  String fieldNoResultsTitle(String level) {
    return 'No $level programmes in this field';
  }

  @override
  String get fieldNoResultsBody =>
      'This pairing has no matches yet. This field has programmes at other levels.';

  @override
  String fieldShowAll(String field) {
    return 'Show all $field programmes';
  }

  @override
  String fieldKeepLevel(String level) {
    return 'Keep $level, change field';
  }

  @override
  String fieldEmptyTitle(String field) {
    return 'No $field programmes yet';
  }

  @override
  String get fieldEmptyBody => 'Try another field.';

  @override
  String get fieldChangeField => 'Change field';

  @override
  String programmesAtLevelCount(int count, String level) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count $level programmes',
      one: '1 $level programme',
    );
    return '$_temp0';
  }

  @override
  String get programmesAtThisUniversity => 'at this university';

  @override
  String get programmesFeesNote =>
      'Fees are shown as the university publishes them. Your counsellor confirms the currency.';

  @override
  String programmesNoneAtLevelTitle(String level) {
    return 'No $level programmes here yet';
  }

  @override
  String programmesNoneAtLevelBody(String level) {
    return 'This university doesn’t list $level programmes right now. Try another level.';
  }

  @override
  String get programmesShowAll => 'Show all programmes';

  @override
  String get programmeLabel => 'Programme';

  @override
  String get programmeNotFoundTitle => 'We can’t find this programme';

  @override
  String get programmeTuitionPerYear => 'Tuition per year';

  @override
  String get programmeFeeNote =>
      'As published by the university. Your counsellor confirms the currency and full breakdown.';

  @override
  String programmeScholarshipPercent(String percentage) {
    return '$percentage% scholarship';
  }

  @override
  String get programmeDuration => 'Duration';

  @override
  String get programmeStudyMode => 'Study mode';

  @override
  String get programmeIntakes => 'Intakes';

  @override
  String durationYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String durationYearsDecimal(String years) {
    return '$years years';
  }

  @override
  String get programmeAbout => 'About this programme';

  @override
  String get programmeCounsellorTitle => 'Your counsellor confirms';

  @override
  String get programmeCounsellorBody =>
      'entry requirements, English rules and scholarships within two working days.';

  @override
  String get programmeApply => 'Apply for this programme';

  @override
  String get programmeApplyHint => 'Free · about 3 minutes';

  @override
  String programmeImageLabel(String programme) {
    return 'Image of $programme';
  }

  @override
  String get applyTitle => 'Apply';

  @override
  String get applySoonTitle => 'Applications open soon';

  @override
  String get applySoonBody =>
      'The application form is on its way. When it’s ready you’ll start right here, with this programme already picked.';

  @override
  String get applyChoiceKept => 'Your choice is kept';

  @override
  String get applyChoiceSelected => 'Selected';

  @override
  String get applyBackToProgramme => 'Back to programme';

  @override
  String get applyPromptTitle => 'Sign in to apply';

  @override
  String applyPromptMessage(String programme, String university) {
    return 'Create a free account or sign in to send your application. We’ll bring you straight back to $programme at $university.';
  }

  @override
  String get accountPromptCreateAccount => 'Create an account';

  @override
  String get accountPromptStay => 'Stay as a guest';

  @override
  String get guestSavedEyebrow => 'Your shortlist';

  @override
  String get guestSavedTitle => 'Sign in to keep a shortlist';

  @override
  String get guestSavedBody =>
      'Save programmes and universities, then compare up to 3 side by side. Your shortlist stays with your account on any phone.';

  @override
  String get guestApplicationsEyebrow => 'Your applications';

  @override
  String get guestApplicationsTitle => 'Sign in to see your applications';

  @override
  String get guestApplicationsBody =>
      'Track every application from sent to enrolled, and get a note when a university replies.';

  @override
  String get guestNotificationsTitle => 'Sign in to get updates';

  @override
  String get guestNotificationsBody =>
      'We’ll tell you when a university replies or when we need a document from you.';

  @override
  String get guestProfileCardTitle => 'Sign in or create an account';

  @override
  String get guestProfileCardBody =>
      'Apply, keep a shortlist and track your applications.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageRowLabel => 'Language';

  @override
  String get languageSheetBody =>
      'The app switches right away. Programme and field names stay in English until the catalogue has Arabic.';

  @override
  String get notificationsSoonTitle => 'Notifications are on their way';

  @override
  String get notificationsSoonBody =>
      'Soon you’ll see replies from universities and notes from your counsellor here.';

  @override
  String programmeFeePerYear(String fee) {
    return '$fee / year';
  }
}
