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
  String get listSeparator => ', ';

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
  String get signInNewHere => 'New to ApplyUni?';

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
  String programmeImageLabel(String programme) {
    return 'Image of $programme';
  }

  @override
  String get applyPromptTitle => 'Sign in to apply';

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
  String programmeFeePerYear(String fee) {
    return '$fee / year';
  }

  @override
  String get applyNextHint => 'Next: pick up to 5 universities that offer it';

  @override
  String applySwitchTitle(String programme) {
    return 'Switch to $programme?';
  }

  @override
  String applySwitchCurrent(int count, String current) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Your application is for $current at $count universities.',
      one: 'Your application is for $current at 1 university.',
    );
    return '$_temp0';
  }

  @override
  String applySwitchRemoved(int count, String programme) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of them don’t offer $programme and will be removed.',
      one: '1 of them doesn’t offer $programme and will be removed.',
      zero: 'All of them offer $programme, so they all stay.',
    );
    return '$_temp0';
  }

  @override
  String get applySwitchKept => 'Kept';

  @override
  String get applySwitchRemovedTag => 'Removed';

  @override
  String get applySwitchConfirm => 'Switch programme';

  @override
  String applySwitchKeep(String programme) {
    return 'Keep $programme';
  }

  @override
  String applySwitchedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Programme switched. $count universities were removed.',
      one: 'Programme switched. 1 university was removed.',
      zero: 'Programme switched.',
    );
    return '$_temp0';
  }

  @override
  String get applyPickTitle => 'Pick universities';

  @override
  String applyOfferCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count universities offer it.',
      one: '1 university offers it.',
    );
    return '$_temp0';
  }

  @override
  String get applyPickHint =>
      'Pick up to 5: one form goes to each one you pick.';

  @override
  String get applyPickHintShort => 'Pick up to 5.';

  @override
  String get applyYourPick => 'Your pick';

  @override
  String applyOfferingLine(String place, String fee) {
    return '$place · $fee / year';
  }

  @override
  String applyShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count more',
      one: 'Show 1 more',
    );
    return '$_temp0';
  }

  @override
  String applyDoneSelected(int count) {
    return 'Done · $count of 5 selected';
  }

  @override
  String get applyLimitTitle => 'That’s 5, the most for one application.';

  @override
  String get applyLimitBody => 'Remove one to pick another.';

  @override
  String get applyOfferingsLoading => 'Finding the universities that offer it';

  @override
  String get applyOfferingsErrorTitle => 'We couldn’t find the universities';

  @override
  String get applyOfferingsErrorBody =>
      'We couldn’t load the universities that offer this programme. Try again in a moment.';

  @override
  String get applyOfferingsOfflineBody =>
      'Finding the universities that offer it needs a connection.';

  @override
  String get applyNoOtherTitle => 'No other university offers it';

  @override
  String applyNoOtherBody(String university) {
    return 'You can still apply to $university on its own.';
  }

  @override
  String applyBarCount(int count) {
    return '$count of 5 universities';
  }

  @override
  String get applyReview => 'Review';

  @override
  String applyBarLabel(String programme, int count) {
    return 'Your application: $programme, $count of 5 universities';
  }

  @override
  String get applyInApplication => 'In your application';

  @override
  String get applyRemove => 'Remove';

  @override
  String get applyYourApplication => 'Your application';

  @override
  String get applyChange => 'Change';

  @override
  String get applyUniversitiesHeading => 'Universities';

  @override
  String applyCountOfFive(int count) {
    return '$count of 5';
  }

  @override
  String applyProgrammeMeta(String field, String level) {
    return '$field · $level';
  }

  @override
  String get applyAddUniversities => 'Add universities';

  @override
  String applyContinue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Continue · $count universities',
      one: 'Continue · 1 university',
    );
    return '$_temp0';
  }

  @override
  String applyRemoveUniversity(String university) {
    return 'Remove $university';
  }

  @override
  String applySignInMessage(String programme) {
    return 'Create a free account or sign in to send your application for $programme. The universities you picked stay picked.';
  }

  @override
  String applySendingTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sending to $count universities',
      one: 'Sending to 1 university',
    );
    return '$_temp0';
  }

  @override
  String get applyYourDetails => 'Your details';

  @override
  String get applyFullName => 'Full name';

  @override
  String get applyCountry => 'Country';

  @override
  String get applyCountrySheetTitle => 'Choose your country';

  @override
  String get applyCountrySearchHint => 'Search countries';

  @override
  String get applyErrorCountry => 'Choose your country';

  @override
  String get applyErrorCountryRejected => 'Choose your country again';

  @override
  String get applyCountriesLoadError => 'Couldn’t load the countries';

  @override
  String get applyPhone => 'Phone';

  @override
  String get applyAccountNote =>
      'Filled in from your account. Changes here are for this application only.';

  @override
  String applyFixCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things to fix',
      one: '1 thing to fix',
    );
    return '$_temp0';
  }

  @override
  String get applyFixPhoneEmpty =>
      'Add your phone number. Everything else is kept.';

  @override
  String get applyFixFields =>
      'Check the marked fields. Everything else is kept.';

  @override
  String get applyErrorNameEmpty => 'Enter your full name.';

  @override
  String get applyErrorNameTooLong => 'Use at most 101 characters.';

  @override
  String get applyErrorPhoneEmpty =>
      'Enter a phone number so the universities can reach you.';

  @override
  String get applyReviewTitle => 'Review';

  @override
  String get applyProgrammeHeading => 'Programme';

  @override
  String get applyEdit => 'Edit';

  @override
  String applyEditSection(String section) {
    return 'Edit $section';
  }

  @override
  String applyUniversitiesCount(int count) {
    return 'Universities · $count';
  }

  @override
  String get applyNextSteps =>
      'We send your details to each university on your behalf. A counsellor will call you within two working days.';

  @override
  String applySendTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Send to $count universities',
      one: 'Send to 1 university',
    );
    return '$_temp0';
  }

  @override
  String get applySendFailedTitle => 'We couldn’t send your application';

  @override
  String get applySendFailedBody => 'Nothing was lost. Try again in a moment.';

  @override
  String get applyOffline =>
      'You’re offline. Connect to send; your application is kept.';

  @override
  String get applyTryAgain => 'Try again';

  @override
  String get applyAlreadyAppliedTag => 'Already applied';

  @override
  String applyAlreadyAppliedNotice(int count, String universities) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'You already applied to $universities for this programme. Remove them, or send anyway.',
      one:
          'You already applied to $universities for this programme. Remove it, or send anyway.',
    );
    return '$_temp0';
  }

  @override
  String applyUniversitiesGone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count universities are no longer available and were removed. Check and send again.',
      one:
          '1 university is no longer available and was removed. Check and send again.',
    );
    return '$_temp0';
  }

  @override
  String applySentTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sent to $count universities',
      one: 'Sent to 1 university',
    );
    return '$_temp0';
  }

  @override
  String applySentBody(String programme) {
    return 'Your application for $programme is on its way. Each university moves at its own pace; a counsellor will call you within two working days.';
  }

  @override
  String get applyGoToApplications => 'Go to Applications';

  @override
  String get applyKeepExploring => 'Keep exploring';

  @override
  String leftCatalogueNotice(String name) {
    return '$name is no longer in the catalogue, so it was removed.';
  }

  @override
  String get savedTitle => 'Saved';

  @override
  String get savedSubtitle => 'Your saved programmes';

  @override
  String savedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programmes',
      one: '1 programme',
    );
    return '$_temp0';
  }

  @override
  String get savedCompare => 'Compare';

  @override
  String get savedAccountNote =>
      'Your saved programmes live in your account, so they follow you to a new phone.';

  @override
  String savedSelectedCount(int count, int total) {
    return '$count of $total selected';
  }

  @override
  String get savedCancel => 'Cancel';

  @override
  String get savedPickHint => 'Pick 2 or 3 programmes to compare.';

  @override
  String savedCompareCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Compare $count programmes',
      one: 'Compare 1 programme',
    );
    return '$_temp0';
  }

  @override
  String get savedEmptyTitle => 'Nothing saved yet';

  @override
  String get savedEmptyBody =>
      'Tap the heart on a programme to keep it here. Compare up to 3 side by side.';

  @override
  String get savedExploreProgrammes => 'Explore programmes';

  @override
  String get savedErrorTitle => 'Something went wrong';

  @override
  String get savedErrorBody =>
      'We couldn’t load your saved programmes. Try again in a moment.';

  @override
  String get savedOfflineTitle => 'Connect to see your saved programmes';

  @override
  String get savedOfflineBody =>
      'They’re kept in your account, so they need a connection to load.';

  @override
  String get savedTryAgain => 'Try again';

  @override
  String get savedAdded => 'Saved to your programmes';

  @override
  String get savedView => 'View';

  @override
  String get savedSaveFailed => 'Couldn’t save this programme. Try again.';

  @override
  String get savedRemoveFailed => 'Couldn’t remove this programme. Try again.';

  @override
  String get savedRetry => 'Retry';

  @override
  String get savedRemoved => 'Removed from Saved';

  @override
  String get savedUndo => 'Undo';

  @override
  String get savedPromptTitle => 'Sign in to save';

  @override
  String savedPromptMessage(String programme) {
    return 'Create a free account or sign in, and we’ll save $programme right after. Your saved programmes follow you to any phone.';
  }

  @override
  String get savedPromptNotNow => 'Not now';

  @override
  String savedHeartAdd(String programme) {
    return 'Save $programme';
  }

  @override
  String savedHeartRemove(String programme) {
    return 'Remove $programme from Saved';
  }

  @override
  String compareTitle(int count) {
    return 'Compare · $count';
  }

  @override
  String get compareOnlyDifferences => 'Only show differences';

  @override
  String get compareRowProgramme => 'Programme';

  @override
  String get compareRowFee => 'Fee / year';

  @override
  String get compareRowDuration => 'Duration';

  @override
  String get compareRowLevel => 'Level';

  @override
  String get compareRowStudyMode => 'Study mode';

  @override
  String get compareRowIntakes => 'Intakes';

  @override
  String get compareRowScholarship => 'Scholarship';

  @override
  String get compareNotListed => 'Not listed';

  @override
  String get compareFeesNote =>
      'Fees are shown as each university publishes them. Currencies aren’t stated, so treat them as a guide. Grey values are the same for all.';

  @override
  String get compareAddProgramme => 'Add a programme';

  @override
  String compareAdded(int count) {
    return 'Added to compare · $count of 3';
  }

  @override
  String get compareRemoved => 'Removed from compare';

  @override
  String get compareView => 'View';

  @override
  String get compareFull => 'You can compare 3 at a time. Remove one first.';

  @override
  String get compareNeedsMoreTitle => 'Add another programme';

  @override
  String get compareNeedsMoreBody =>
      'Compare needs 2 or 3 programmes. Add one from a programme’s page or from Saved.';

  @override
  String get compareExploreProgrammes => 'Explore programmes';

  @override
  String get compareOpenSaved => 'Open Saved';

  @override
  String compareAdd(String programme) {
    return 'Add $programme to compare';
  }

  @override
  String compareRemove(String programme, String university) {
    return 'Remove $programme at $university from compare';
  }

  @override
  String get applicationsSubtitle => 'Your applications';

  @override
  String applicationsSentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sent',
      one: '1 sent',
    );
    return '$_temp0';
  }

  @override
  String applicationsUniversityCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count universities',
      one: '1 university',
    );
    return '$_temp0';
  }

  @override
  String applicationsSentOn(String date) {
    return 'Sent $date';
  }

  @override
  String get applicationsDetailTitle => 'Application';

  @override
  String applicationsDetailSentOn(String date) {
    return 'Sent on $date';
  }

  @override
  String applicationsSentTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sent to $count universities',
      one: 'Sent to 1 university',
    );
    return '$_temp0';
  }

  @override
  String get applicationsNextSteps =>
      'A counsellor calls you within two working days of sending. Your documents go to each university from My documents.';

  @override
  String get applicationsUnavailable => 'Unavailable';

  @override
  String get applicationsEmptyTitle => 'No applications yet';

  @override
  String get applicationsEmptyBody =>
      'Pick a programme, choose up to 5 universities that offer it, and send one application. It shows up here.';

  @override
  String get applicationsEmptyAction => 'Explore programmes';

  @override
  String get applicationsErrorTitle => 'Something went wrong';

  @override
  String get applicationsErrorBody =>
      'We couldn’t load your applications. Try again in a moment.';

  @override
  String get applicationsOfflineTitle => 'Connect to see your applications';

  @override
  String get applicationsOfflineBody =>
      'Your applications are kept in your account, so they need a connection to load.';

  @override
  String get applicationsTryAgain => 'Try again';

  @override
  String get applicationsNotFoundTitle => 'We can’t find this application';

  @override
  String get applicationsNotFoundBody =>
      'The link may be out of date, or the application belongs to another account.';

  @override
  String get applicationsGoToApplications => 'Go to Applications';

  @override
  String get applicationsLoading => 'Loading your applications';

  @override
  String get applicationsDetailLoading => 'Loading this application';

  @override
  String applicationsOpenUniversity(String university) {
    return 'Open $university';
  }

  @override
  String get documentsTitle => 'My documents';

  @override
  String get documentsPassport => 'Passport';

  @override
  String get documentsAttachment => 'Attachment';

  @override
  String get documentsAttachmentsGroup => 'Attachments';

  @override
  String documentsFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String documentsGroupCountOf(int count, int max) {
    return '$count of $max';
  }

  @override
  String documentsAttachmentLimitNote(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max attachments',
      one: '1 attachment',
    );
    return 'You can keep up to $_temp0. Delete one to add another.';
  }

  @override
  String documentsFailedAttachmentLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max attachments',
      one: '1 attachment',
    );
    return 'You already have $_temp0. Delete one to add another.';
  }

  @override
  String documentsSummaryPassportAttachments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attachments',
      one: '1 attachment',
    );
    return 'Passport · $_temp0';
  }

  @override
  String get documentsPrivacyNote =>
      'Only you and your counsellor see these. They go to the universities you apply to. PDF, JPG or PNG, up to 15 MB each.';

  @override
  String get documentsFormatsHint => 'PDF, JPG or PNG, up to 15 MB each.';

  @override
  String get documentsUpload => 'Upload a document';

  @override
  String documentsRowMeta(String kind, String date) {
    return '$kind · $date';
  }

  @override
  String get documentsPickTypeTitle => 'What are you uploading?';

  @override
  String get documentsPassportHint =>
      'The photo page. You can have one; a new one replaces it.';

  @override
  String get documentsAttachmentHint =>
      'Certificates, transcripts and any other supporting file.';

  @override
  String get documentsUploading => 'Uploading…';

  @override
  String get documentsAddPassportTitle => 'Add your passport';

  @override
  String get documentsAddAttachmentTitle => 'Add an attachment';

  @override
  String get documentsSourceHint =>
      'PDF, JPG or PNG, up to 15 MB. Photos are made smaller automatically.';

  @override
  String documentsAttachmentNote(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max attachments',
      one: '1 attachment',
    );
    return 'Add one file at a time. You can keep up to $_temp0.';
  }

  @override
  String get documentsSourceCamera => 'Take a photo';

  @override
  String get documentsSourceCameraPassportHint =>
      'Lay the photo page flat in good light.';

  @override
  String get documentsSourceCameraAttachmentHint =>
      'Lay the page flat in good light.';

  @override
  String get documentsSourcePhotos => 'Choose from photos';

  @override
  String get documentsSourcePhotosHint => 'A photo already on your phone.';

  @override
  String get documentsSourceFile => 'Choose a file';

  @override
  String get documentsSourceFileHint => 'A PDF or image from Files.';

  @override
  String documentsProgress(int percent) {
    return '$percent%';
  }

  @override
  String get documentsRetry => 'Retry';

  @override
  String get documentsFailedNetwork => 'Upload failed. Check your connection.';

  @override
  String get documentsFailedTimeout =>
      'Upload failed. It took too long. Try again.';

  @override
  String get documentsFailedTooLarge => 'Upload failed. This file is too big.';

  @override
  String get documentsFailedServer =>
      'Upload failed. Something went wrong on our side. Try again.';

  @override
  String get documentsRejectedTypeTitle => 'That file type isn’t supported';

  @override
  String get documentsRejectedTypeBody =>
      'Choose a PDF, JPG or PNG. Nothing was uploaded.';

  @override
  String get documentsRejectedBigTitle => 'That file is too big';

  @override
  String documentsRejectedBigBody(String name, String size) {
    return '$name is $size. Choose a PDF, JPG or PNG up to 15 MB. Nothing was uploaded.';
  }

  @override
  String get documentsRejectedUnusableTitle => 'We can’t use this file';

  @override
  String get documentsRejectedUnusableBody =>
      'It may be empty or damaged, or too large to make smaller. Choose another PDF, JPG or PNG. Nothing was uploaded.';

  @override
  String get documentsCameraOffTitle => 'Camera access is off';

  @override
  String get documentsCameraOffPassportBody =>
      'To photograph your passport, allow camera access for Apply Uni in Settings. You can also choose a photo or a file instead.';

  @override
  String get documentsCameraOffAttachmentBody =>
      'To photograph a document, allow camera access for Apply Uni in Settings. You can also choose a photo or a file instead.';

  @override
  String get documentsPhotosOffTitle => 'Photos access is off';

  @override
  String get documentsPhotosOffPassportBody =>
      'To choose a photo of your passport, allow photos access for Apply Uni in Settings. You can also take a photo or choose a file instead.';

  @override
  String get documentsPhotosOffAttachmentBody =>
      'To choose a photo of a document, allow photos access for Apply Uni in Settings. You can also take a photo or choose a file instead.';

  @override
  String get documentsOpenSettings => 'Open Settings';

  @override
  String get documentsChooseFileInstead => 'Choose a file instead';

  @override
  String get documentsNotNow => 'Not now';

  @override
  String get documentsDeleteTitle => 'Delete this document?';

  @override
  String get documentsDeleteBody =>
      'Universities you apply to from now on won’t receive it. This can’t be undone.';

  @override
  String get documentsDelete => 'Delete';

  @override
  String get documentsDeleteCancel => 'Cancel';

  @override
  String get documentsDeleteFailed =>
      'Couldn’t delete this document. Try again.';

  @override
  String get documentsReplacePassportTitle => 'Replace your passport?';

  @override
  String documentsReplacePassportBody(String name) {
    return 'You can keep one passport. The new one replaces $name once it’s uploaded.';
  }

  @override
  String get documentsReplace => 'Replace';

  @override
  String get documentsKeepCurrent => 'Keep the current one';

  @override
  String get documentsEmptyTitle => 'No documents yet';

  @override
  String get documentsEmptyBody =>
      'Upload your passport and supporting files once. We send them to the universities you apply to.';

  @override
  String get documentsErrorTitle => 'Something went wrong';

  @override
  String get documentsErrorBody =>
      'We couldn’t load your documents. Try again in a moment.';

  @override
  String get documentsOfflineTitle => 'Connect to see your documents';

  @override
  String get documentsOfflineBody =>
      'Documents aren’t kept on this phone, so they need a connection. Uploading and deleting wait until you’re back online.';

  @override
  String get documentsTryAgain => 'Try again';

  @override
  String get documentsSummaryNoPassport => 'Passport missing';

  @override
  String get documentsSummaryNoAttachment => 'No attachments';

  @override
  String get documentsSummaryNone => 'Nothing uploaded yet';

  @override
  String documentsPreviewPage(int page, int pages) {
    return '$page / $pages';
  }

  @override
  String documentsPreviewFooter(String type, String meta) {
    return '$type · $meta';
  }

  @override
  String get documentsPreviewZoomHint => 'Pinch to zoom';

  @override
  String get documentsPreviewOpening => 'Opening…';

  @override
  String get documentsPreviewErrorTitle => 'We couldn’t open this document';

  @override
  String get documentsPreviewErrorBody =>
      'It’s still saved in your documents. Try again in a moment.';

  @override
  String get documentsPreviewCannotShowTitle => 'We can’t show this file here';

  @override
  String get documentsPreviewCannotShowBody =>
      'It’s still saved in your documents. It just can’t be previewed.';

  @override
  String get documentsPreviewOfflineTitle => 'Connect to open this document';

  @override
  String get documentsPreviewOfflineBody =>
      'Documents aren’t kept on this phone, so opening one needs a connection.';

  @override
  String get documentsLoading => 'Loading your documents';

  @override
  String documentsOpenLabel(String name) {
    return 'Open $name';
  }

  @override
  String documentsDeleteLabel(String name) {
    return 'Delete $name';
  }

  @override
  String documentsCancelUploadLabel(String name) {
    return 'Cancel uploading $name';
  }

  @override
  String documentsUploadingLabel(String name, int percent) {
    return 'Uploading $name, $percent percent';
  }

  @override
  String documentsRetryLabel(String name) {
    return 'Retry uploading $name';
  }

  @override
  String documentsCloseFailedLabel(String name) {
    return 'Dismiss the failed upload of $name';
  }

  @override
  String get documentsClosePreview => 'Close preview';

  @override
  String get documentsPreviewDeleteLabel => 'Delete this document';

  @override
  String documentsPreviewImageLabel(String name) {
    return 'Preview of $name';
  }

  @override
  String get documentsKindPdf => 'PDF document';

  @override
  String get documentsKindImage => 'Image';

  @override
  String get documentsKindUnknown => 'File';

  @override
  String get applyDocumentsMissingBoth =>
      'Upload your passport and an attachment first';

  @override
  String get applyDocumentsMissingPassport => 'Upload your passport first';

  @override
  String get applyDocumentsMissingAttachment => 'Upload an attachment first';

  @override
  String get applyDocumentsGo => 'Go to My documents';

  @override
  String get notificationsGroupNew => 'New';

  @override
  String get notificationsGroupEarlier => 'Earlier';

  @override
  String get notificationsTimeNow => 'Now';

  @override
  String notificationsTimeMinutes(int count) {
    return '${count}m';
  }

  @override
  String notificationsTimeHours(int count) {
    return '${count}h';
  }

  @override
  String get notificationsEmptyTitle => 'No notifications yet';

  @override
  String get notificationsEmptyBody =>
      'When a university replies, a document is needed, or there’s news about your applications, you’ll see it here.';

  @override
  String get notificationsLoadErrorBody =>
      'We couldn’t load your notifications. Try again in a moment.';

  @override
  String get notificationsOfflineTitle => 'Connect to see your notifications';

  @override
  String get notificationsOfflineBody =>
      'Your notifications are kept in your account, so they need a connection to load.';

  @override
  String get notificationsMarkReadFailed =>
      'Couldn’t mark it as read. Try again.';

  @override
  String get notificationsMarkReadOffline =>
      'You’re offline. Try again when you’re connected.';

  @override
  String get notificationsMarkReadRetry => 'Retry';

  @override
  String get notificationsOffTitle => 'Notifications are off';

  @override
  String get notificationsOffBody =>
      'You’ll only see updates when you open the app.';

  @override
  String get notificationsOffAction => 'Turn on';

  @override
  String get notificationsPromptTitle => 'Get told when something moves?';

  @override
  String get notificationsPromptBody =>
      'Applications take weeks. We’ll notify you when a university replies, a document is needed, or your counsellor has news, so you don’t have to keep checking.';

  @override
  String get notificationsPromptReplies => 'University replies';

  @override
  String get notificationsPromptDocuments => 'Documents you need to send';

  @override
  String get notificationsPromptCounsellor => 'News from your counsellor';

  @override
  String get notificationsPromptAllow => 'Turn on notifications';

  @override
  String get notificationsPromptLater => 'Not now';

  @override
  String notificationsBannerLabel(String title) {
    return 'New notification: $title';
  }

  @override
  String get notificationsChannelName => 'Notifications';

  @override
  String socialContinueWith(String provider) {
    return 'Continue with $provider';
  }

  @override
  String socialSignUpWith(String provider) {
    return 'Sign up with $provider';
  }

  @override
  String socialSigningIn(String provider) {
    return 'Signing in with $provider';
  }

  @override
  String socialFailed(String provider) {
    return 'We couldn’t sign you in with $provider. Try again, or sign in with your email.';
  }

  @override
  String get socialOffline => 'You’re offline. Connect to sign in.';

  @override
  String get socialStudentsOnly =>
      'Google and Apple sign-in is only for student accounts. Use your email and password instead.';

  @override
  String socialOtherMethod(String method) {
    return 'This email already signs in with $method. Continue with $method instead.';
  }

  @override
  String get socialOtherMethodUnknown =>
      'This email already has an account with another sign-in method. Continue with the method you used before.';

  @override
  String socialExpired(String provider) {
    return 'That took too long. Continue with $provider again. What you typed is kept.';
  }

  @override
  String get socialLinkedElsewhereApple =>
      'This Apple ID is already used by another ApplyUni account, so it can’t be connected here.';

  @override
  String get socialLinkedElsewhereGoogle =>
      'This Google account is already used by another ApplyUni account, so it can’t be connected here.';

  @override
  String completeAccountSignedInWith(String provider) {
    return 'Signed in with $provider';
  }

  @override
  String get completeAccountTitle => 'Complete your account';

  @override
  String get completeAccountBody =>
      'One more step. Your counsellor uses your phone number to follow up on your applications.';

  @override
  String completeAccountEmailNote(String provider) {
    return 'From your $provider account. You can’t change it here.';
  }

  @override
  String get completeAccountRelayNote =>
      'Apple’s private relay address. Emails we send reach your Apple ID inbox.';

  @override
  String get completeAccountContinue => 'Continue';

  @override
  String completeAccountConsent(String terms, String privacy) {
    return 'By continuing you agree to our $terms and $privacy.';
  }

  @override
  String get completeAccountNotYou => 'Not you?';

  @override
  String get completeAccountUseAnother => 'Use another account';

  @override
  String get completeAccountPhoneTaken =>
      'This number is already used by an ApplyUni account. Is it yours?';

  @override
  String get completeAccountLinkInstead => 'Link it instead';

  @override
  String get completeAccountHaveAccount => 'Already have an ApplyUni account?';

  @override
  String get linkAccountTitle => 'You already have an account';

  @override
  String linkAccountBody(String provider) {
    return 'An ApplyUni account already uses this email. Enter its password once to link $provider to it. After that, Continue with $provider signs you straight in.';
  }

  @override
  String linkAccountLogosLabel(String provider) {
    return '$provider and ApplyUni';
  }

  @override
  String get linkAccountWrongPassword =>
      'That password isn’t right. Try again or reset it.';

  @override
  String get linkAccountButton => 'Link and sign in';

  @override
  String get linkAccountGeneralError =>
      'We couldn’t link your account. Please try again.';

  @override
  String get linkExistingTitle => 'Link your existing account';

  @override
  String linkExistingBody(String provider) {
    return 'Enter the email and password of the ApplyUni account you already have. We’ll link this $provider sign-in to it, so either one opens the same account.';
  }

  @override
  String profileCardLabel(String name, String email) {
    return '$name, $email. Opens your profile details.';
  }

  @override
  String profileAvatarLabel(String name) {
    return 'Profile picture of $name';
  }

  @override
  String get profileOfflineBanner =>
      'You’re offline. Showing your saved details.';

  @override
  String get profileDetailsTitle => 'Profile details';

  @override
  String get profileDetailsName => 'Name';

  @override
  String get profileDetailsMethods => 'Sign-in methods';

  @override
  String get profileDetailsChangeNote =>
      'To change your name, email or phone, contact us and we’ll update them for you.';

  @override
  String get profileDetailsContactButton => 'Contact us';

  @override
  String get profileDetailsPhoneUnknown => '—';

  @override
  String get settingsSectionAccount => 'Account';

  @override
  String get settingsSectionPreferences => 'Preferences';

  @override
  String get settingsSectionReachUs => 'Reach us';

  @override
  String get settingsSectionLegal => 'Legal';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String get settingsContactSubtitle =>
      'Leave a message and we’ll call you back';

  @override
  String get settingsPrivacyPolicy => 'Privacy policy';

  @override
  String get settingsTermsOfUse => 'Terms of use';

  @override
  String get settingsRateApp => 'Rate ApplyUni';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsNotificationsOn => 'On';

  @override
  String get settingsNotificationsOff => 'Off';

  @override
  String get settingsNotificationsOffHint =>
      'Turn them on in your phone’s Settings';

  @override
  String get settingsLanguageSheetNote =>
      'The app restarts its screens in the new language. Programme and university names stay as the universities write them.';

  @override
  String get languageArabicEnglishName => 'Arabic';

  @override
  String get settingsExternalLinkLabel => 'Opens outside the app';

  @override
  String get connectedTitle => 'Connected accounts';

  @override
  String get connectedIntro =>
      'Sign in to ApplyUni with any of these. Each one opens the same account.';

  @override
  String get connectedEmailPassword => 'Email and password';

  @override
  String get connectedStatus => 'Connected';

  @override
  String get connectedConnect => 'Connect';

  @override
  String get connectedHintApple => 'Sign in with your Apple ID';

  @override
  String get connectedHintGoogle => 'Sign in with your Google account';

  @override
  String get connectedRemoveNote =>
      'Connected sign-in methods can’t be removed in the app. Contact us if you need one removed.';

  @override
  String get connectedProviderOnlyNote =>
      'Connecting another sign-in method needs an ApplyUni password, and this account doesn’t have one.';

  @override
  String connectedSheetTitle(String provider) {
    return 'Connect $provider';
  }

  @override
  String get connectedSheetBodyApple =>
      'Enter your ApplyUni password once to connect this Apple ID. You won’t be asked again.';

  @override
  String get connectedSheetBodyGoogle =>
      'Enter your ApplyUni password once to connect this Google account. You won’t be asked again.';

  @override
  String get connectedWrongPassword => 'That password isn’t right. Try again.';

  @override
  String connectedDone(String provider) {
    return '$provider is now connected to your account.';
  }

  @override
  String get connectedOffline => 'You’re offline. Connect to link an account.';

  @override
  String connectedFailed(String provider) {
    return 'We couldn’t connect $provider. Please try again.';
  }

  @override
  String get reachUsWhatsApp => 'WhatsApp';

  @override
  String get reachUsCallUs => 'Call us';

  @override
  String get reachUsEmailUs => 'Email us';

  @override
  String get reachUsWhatsAppSheetTitle => 'WhatsApp us';

  @override
  String get reachUsWhatsAppSheetBody =>
      'Pick a number to open a WhatsApp chat.';

  @override
  String get reachUsCallSheetBody => 'Pick a number to open your dialler.';

  @override
  String get reachUsMainOffice => 'Main office';

  @override
  String reachUsEntryLabel(String country, String number) {
    return '$country, $number';
  }

  @override
  String get reachUsAppPhone => 'the phone app';

  @override
  String get reachUsAppMail => 'your mail app';

  @override
  String reachUsCouldNotOpen(String app) {
    return 'Couldn’t open $app. Is it installed?';
  }

  @override
  String get reachUsStoreCouldNotOpen =>
      'Couldn’t open the store page. Try again.';

  @override
  String get contactTitle => 'Contact us';

  @override
  String get contactIntro =>
      'Leave a message and a counsellor will call you back, usually within one working day.';

  @override
  String get contactPrefilledNote =>
      'We filled in your name and phone from your profile.';

  @override
  String get contactNameLabel => 'Your name';

  @override
  String get contactMessageLabel => 'Message';

  @override
  String get contactMessageHint => 'How can we help?';

  @override
  String contactCounter(int count, int max) {
    return '$count/$max';
  }

  @override
  String get contactSend => 'Send message';

  @override
  String get contactSending => 'Sending your message';

  @override
  String get contactErrorPhoneInvalid => 'Enter a valid phone number';

  @override
  String get contactErrorMessageEmpty => 'Write a message';

  @override
  String get contactErrorNameTooLong => 'Use at most 100 characters.';

  @override
  String get contactErrorMessageTooLong => 'Use at most 500 characters.';

  @override
  String get contactFailed =>
      'We couldn’t send your message. Your text is still here. Try again.';

  @override
  String get contactOffline =>
      'You’re offline. Your message is kept; send it when you’re back online.';

  @override
  String get contactReachDirectly => 'Or reach us directly';

  @override
  String get contactDirectCall => 'Call';

  @override
  String get contactDirectEmail => 'Email';

  @override
  String get contactSentTitle => 'Message sent';

  @override
  String contactSentBody(String name, String phone) {
    return 'Thanks, $name. A counsellor will call you on $phone, usually within one working day.';
  }

  @override
  String get contactDone => 'Done';

  @override
  String get contactNeedsAccountBanner =>
      'For now, a message can only be sent from an account. Your text is kept here.';

  @override
  String get contactNeedsAccountTitle => 'Sign in to send your message';

  @override
  String get deleteAccountTitle => 'Delete account';

  @override
  String get deleteAccountHeading => 'Delete your account?';

  @override
  String get deleteAccountIntro =>
      'This permanently deletes your ApplyUni account. You can’t undo it.';

  @override
  String get deleteAccountListTitle => 'What gets deleted';

  @override
  String get deleteAccountItemProfile => 'Your profile and contact details';

  @override
  String get deleteAccountItemApplications =>
      'Your applications and their history';

  @override
  String get deleteAccountItemSaved => 'Saved programmes';

  @override
  String get deleteAccountItemDocuments => 'Uploaded documents';

  @override
  String get deleteAccountItemNotifications => 'Notifications';

  @override
  String get deleteAccountSentNote =>
      'Applications already sent to universities can’t be withdrawn by deleting your account. Contact us first if you want to cancel one.';

  @override
  String get deleteAccountContinue => 'Continue';

  @override
  String get deleteAccountKeep => 'Keep my account';

  @override
  String get deleteAccountSheetTitle => 'Delete your account permanently?';

  @override
  String get deleteAccountSheetBody =>
      'Next, confirm it’s you. Once deleted, your account, applications and documents are gone for good.';

  @override
  String get deleteAccountSheetConfirm => 'Yes, delete my account';

  @override
  String get deleteAccountConfirmTitle => 'Confirm it’s you';

  @override
  String get deleteAccountPasswordBody =>
      'Enter your password to delete your account.';

  @override
  String get deleteAccountWrongPassword =>
      'That password isn’t right. Try again.';

  @override
  String get deleteAccountButton => 'Delete my account';

  @override
  String get deleteAccountDeleting => 'Deleting…';

  @override
  String deleteAccountProviderBody(String provider) {
    return 'You signed up with $provider. Sign in with $provider again to delete your account.';
  }

  @override
  String get deleteAccountAppleStepTitle => 'One more step';

  @override
  String get deleteAccountAppleStepBody =>
      'Your password is right. This account is also linked to Apple, so continue with Apple once more and we’ll withdraw Apple’s access from ApplyUni. Then your account is deleted.';

  @override
  String get deleteAccountAppleStepNote =>
      'Nothing has been deleted yet. If you cancel, your account stays as it is.';

  @override
  String deleteAccountWrongProvider(String provider) {
    return 'That isn’t the $provider account you use here. Nothing was deleted. Sign in with the right one.';
  }

  @override
  String get deleteAccountFailed =>
      'We couldn’t delete your account. Nothing has changed. Try again.';

  @override
  String get deleteAccountOffline =>
      'You’re offline. Connect to delete your account.';

  @override
  String get deleteAccountDone => 'Your account has been deleted.';

  @override
  String get actionCancel => 'Cancel';
}
