// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'ApplyUni';

  @override
  String get languageSwitchLabel => 'لغة التطبيق';

  @override
  String get testErrorButtonLabel => 'إرسال خطأ تجريبي';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get errorNetwork =>
      'لا يوجد اتصال بالإنترنت. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get errorTimeout =>
      'يستغرق الخادم وقتًا طويلًا للاستجابة. يُرجى المحاولة مرة أخرى.';

  @override
  String get errorUnauthorized =>
      'انتهت صلاحية جلستك. يُرجى تسجيل الدخول مرة أخرى.';

  @override
  String get errorRequestRejected =>
      'تعذّر إكمال طلبك. يُرجى المحاولة مرة أخرى.';

  @override
  String get errorServer => 'حدث خطأ من جهتنا. يُرجى المحاولة لاحقًا.';

  @override
  String get errorValidation =>
      'بعض المعلومات ناقصة أو غير صحيحة. يُرجى التحقق والمحاولة مرة أخرى.';

  @override
  String get errorStorage =>
      'تعذّر الوصول إلى البيانات المحفوظة على هذا الجهاز.';

  @override
  String get errorUnknown => 'حدث خطأ غير متوقع. يُرجى المحاولة مرة أخرى.';

  @override
  String get notFoundTitle => 'الصفحة غير موجودة';

  @override
  String get notFoundMessage => 'هذه الصفحة غير موجودة أو لم تعد متاحة.';

  @override
  String get goHome => 'العودة إلى الرئيسية';

  @override
  String get offlineBanner => 'أنت غير متصل بالإنترنت';

  @override
  String get tabExplore => 'استكشاف';

  @override
  String get tabSaved => 'المحفوظة';

  @override
  String get tabApplications => 'الطلبات';

  @override
  String get tabProfile => 'حسابي';

  @override
  String get actionRetry => 'إعادة المحاولة';

  @override
  String get actionBack => 'رجوع';

  @override
  String get actionClose => 'إغلاق';

  @override
  String get actionSave => 'حفظ';

  @override
  String get actionShare => 'مشاركة';

  @override
  String get notificationsLabel => 'الإشعارات';

  @override
  String get notificationsUnreadLabel => 'الإشعارات، توجد إشعارات جديدة';

  @override
  String notificationsUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إشعار غير مقروء',
      many: '$count إشعارًا غير مقروء',
      few: '$count إشعارات غير مقروءة',
      two: 'إشعاران غير مقروءين',
      one: 'إشعار واحد غير مقروء',
    );
    return '$_temp0';
  }

  @override
  String get switchLanguageLabel => 'تغيير اللغة';

  @override
  String get loadingLabel => 'جارٍ التحميل';

  @override
  String get validLabel => 'صحيح';

  @override
  String stepOfTotal(int step, int total) {
    return '$step من $total';
  }

  @override
  String get selectCountryCodeLabel => 'اختيار رمز الدولة';

  @override
  String get notificationUnreadLabel => 'غير مقروء';

  @override
  String universityFeeLine(String fee) {
    return 'ابتداءً من $fee سنويًا';
  }

  @override
  String timelineStepDoneLabel(String step) {
    return '$step، مكتملة';
  }

  @override
  String timelineStepCurrentLabel(String step) {
    return '$step، الخطوة الحالية';
  }

  @override
  String timelineStepUpcomingLabel(String step) {
    return '$step، قادمة';
  }

  @override
  String get placeholderComingSoon => 'قريبًا';

  @override
  String get placeholderExploreBody => 'ستجد الجامعات والبرامج هنا.';

  @override
  String get placeholderSavedBody => 'ستظهر هنا الجامعات والبرامج التي تحفظها.';

  @override
  String get placeholderApplicationsBody => 'ستظهر هنا طلباتك وحالتها.';

  @override
  String get placeholderProfileBody => 'سيظهر هنا ملفك الشخصي وإعداداتك.';

  @override
  String get devToolsLabel => 'أدوات المطوّر';

  @override
  String get authEmailLabel => 'البريد الإلكتروني';

  @override
  String get authEmailHint => 'you@example.com';

  @override
  String get authPasswordLabel => 'كلمة المرور';

  @override
  String get authShowPassword => 'إظهار كلمة المرور';

  @override
  String get authHidePassword => 'إخفاء كلمة المرور';

  @override
  String get authContinueAsGuest => 'المتابعة كضيف';

  @override
  String get authOrDivider => 'أو';

  @override
  String stepCounter(int step, int total) {
    return '$step / $total';
  }

  @override
  String get errorNameEmpty => 'أدخل الاسم.';

  @override
  String get errorNameTooLong => 'استخدم 50 حرفًا على الأكثر.';

  @override
  String get errorEmailEmpty => 'أدخل بريدك الإلكتروني.';

  @override
  String get errorEmailInvalid => 'أدخل بريدًا إلكترونيًا صحيحًا.';

  @override
  String get errorEmailTooLong => 'استخدم 254 حرفًا على الأكثر.';

  @override
  String get errorPhoneEmpty => 'أدخل رقم هاتفك.';

  @override
  String get errorPhoneInvalid => 'أدخل رقمًا صحيحًا لرمز الدولة المحدّد.';

  @override
  String get errorPhoneTooLong => 'استخدم 15 رقمًا على الأكثر، مع رمز الدولة.';

  @override
  String get errorPasswordEmpty => 'أدخل كلمة المرور.';

  @override
  String get errorPasswordTooShort => 'استخدم 6 أحرف على الأقل.';

  @override
  String get errorPasswordTooLong => 'استخدم 100 حرف على الأكثر.';

  @override
  String get errorFieldRejected => 'تحقّق من هذه المعلومة وحاول مرة أخرى.';

  @override
  String get signInTitle => 'مرحباً بعودتك';

  @override
  String get signInSubtitle => 'قائمتك وطلباتك بانتظارك.';

  @override
  String get signInButton => 'تسجيل الدخول';

  @override
  String get signInForgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get signInCreateAccountLink => 'إنشاء حساب';

  @override
  String get signInInvalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get signInTooManyAttempts =>
      'محاولات كثيرة جدًا. يُرجى المحاولة لاحقًا.';

  @override
  String signInWaitCountdown(int seconds) {
    return 'حاول مجددًا بعد $seconds ث';
  }

  @override
  String get signInExpiredBannerTitle => 'انتهت جلستك.';

  @override
  String get signInExpiredBannerBody => 'يُرجى تسجيل الدخول مرة أخرى.';

  @override
  String get signInAccountCreatedBanner =>
      'تم إنشاء حسابك. سجّل الدخول للمتابعة.';

  @override
  String get signUpTitle => 'أنشئ حسابك';

  @override
  String get signUpSubtitle => 'مجاني. قائمتك ومستنداتك في مكان واحد.';

  @override
  String get signUpFirstNameLabel => 'الاسم الأول';

  @override
  String get signUpLastNameLabel => 'اسم العائلة';

  @override
  String get signUpPhoneLabel => 'رقم الهاتف';

  @override
  String get signUpPhoneHint => '10 1234 5678';

  @override
  String get passwordRuleLength => '6 أحرف على الأقل';

  @override
  String get passwordRuleUpperCase => 'حرف إنجليزي كبير (A–Z)';

  @override
  String get passwordRuleLowerCase => 'حرف إنجليزي صغير (a–z)';

  @override
  String get passwordRuleDigit => 'رقم (0–9)';

  @override
  String get passwordRuleSymbol => 'رمز، مثل _ أو !';

  @override
  String get checklistItemMet => 'مكتمل';

  @override
  String get checklistItemNotMet => 'غير مكتمل';

  @override
  String get errorPasswordWeak => 'أضف ما ينقص من القائمة أدناه.';

  @override
  String get signUpButton => 'إنشاء حساب';

  @override
  String signUpConsent(String terms, String privacy) {
    return 'بإنشاء حساب، فإنك توافق على $terms و$privacy.';
  }

  @override
  String get signUpConsentTerms => 'الشروط';

  @override
  String get signUpConsentPrivacy => 'سياسة الخصوصية';

  @override
  String get signUpNotReady => 'لست مستعداً؟';

  @override
  String get signUpHaveAccount => 'لديك حساب؟';

  @override
  String get signUpSignInLink => 'تسجيل الدخول';

  @override
  String get signUpEmailTaken => 'يوجد حساب بهذا البريد الإلكتروني بالفعل.';

  @override
  String get signUpEmailTakenAction => 'سجّل الدخول بدلاً من ذلك';

  @override
  String get signUpGeneralError =>
      'تعذّر إنشاء حسابك. يُرجى المحاولة مرة أخرى.';

  @override
  String get linkOpenFailed => 'تعذّر فتح الصفحة. يُرجى المحاولة مرة أخرى.';

  @override
  String get countrySheetTitle => 'رمز الدولة';

  @override
  String get countrySheetSearchHint => 'ابحث عن دولة أو رمز';

  @override
  String get countrySheetSelected => 'المحدّدة';

  @override
  String get countrySheetAll => 'كل الدول';

  @override
  String get countrySheetNoResultsTitle => 'لا نتائج';

  @override
  String get countrySheetNoResults => 'لا توجد دول مطابقة لبحثك.';

  @override
  String accountCreatedTitle(String firstName) {
    return 'أهلاً بك يا $firstName';
  }

  @override
  String get accountCreatedBody =>
      'حسابك جاهز. احفظ البرامج وقارن بينها وقدّم بنموذج واحد.';

  @override
  String accountCreatedSignedInAs(String email) {
    return 'مسجّل الدخول باسم $email';
  }

  @override
  String get accountCreatedSaveTitle => 'احفظ في قائمتك';

  @override
  String get accountCreatedSaveBody => 'متاحة على كل أجهزتك';

  @override
  String get accountCreatedApplyTitle => 'قدّم لعدة جامعات';

  @override
  String get accountCreatedApplyBody => 'نموذج واحد لجميعها';

  @override
  String get accountCreatedTrackTitle => 'تابع كل طلب';

  @override
  String get accountCreatedTrackBody => 'نُعلمك عند أي تحديث';

  @override
  String get accountCreatedStart => 'ابدأ الاستكشاف';

  @override
  String get welcomeLocation => 'كوالالمبور · ماليزيا';

  @override
  String get welcomeTitle =>
      '2,565 برنامجاً في ماليزيا. سنساعدك على اختيار واحد.';

  @override
  String get welcomeBody => '28 جامعة، ونموذج طلب واحد، ومستشار يتابع عنك.';

  @override
  String get welcomeStart => 'ابدأ الاستكشاف';

  @override
  String get welcomeHaveAccount => 'لديّ حساب بالفعل';

  @override
  String get howItWorksTitle => 'كيف يعمل';

  @override
  String get howItWorksSubtitle =>
      'أربع خطوات. أنت تنجز الثلاث الأولى، ونحن نتولى الباقي.';

  @override
  String get howItWorksStep1Title => 'اكتشف البرامج والتخصصات';

  @override
  String get howItWorksStep1Body => 'تصفّح حسب التخصص والمستوى';

  @override
  String get howItWorksStep2Title => 'اختر البرنامج والجامعة';

  @override
  String get howItWorksStep2Body => 'أضفها إلى قائمتك، ثم قدّم لواحدة أو أكثر';

  @override
  String get howItWorksStep3Title => 'المستندات والطلب';

  @override
  String get howItWorksStep3Body => 'بياناتك وجواز سفرك والملفات الداعمة';

  @override
  String get howItWorksStep4Title => 'أرسل طلبك';

  @override
  String get howItWorksStep4Body => 'توافق أنت، ونرسله نحن ونتابع معك';

  @override
  String get howItWorksFootnote =>
      'بعد الإرسال، تابع كل جامعة في «طلباتي». يؤكد لك المستشار ما هو مطلوب.';

  @override
  String get howItWorksContinue => 'متابعة';

  @override
  String get profileComingSoon => 'إعدادات الحساب الكاملة قادمة قريباً.';

  @override
  String get profileSignedInAs => 'مسجّل الدخول باسم';

  @override
  String get profileSignOut => 'تسجيل الخروج';

  @override
  String get signOutSheetTitle => 'تسجيل الخروج؟';

  @override
  String get signOutSheetBody =>
      'ستحتاج إلى بريدك الإلكتروني وكلمة المرور للدخول مجدداً. طلباتك تبقى محفوظة في حسابك.';

  @override
  String get signOutConfirm => 'تسجيل الخروج';

  @override
  String get signOutCancel => 'إلغاء';

  @override
  String get guestPromptTitle => 'أنت تتصفّح كضيف';

  @override
  String get guestPromptSignIn => 'تسجيل الدخول';

  @override
  String get forgotPasswordTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get resetEmailBody => 'أدخل بريد حسابك وسنرسل إليك رمزًا من 6 أرقام.';

  @override
  String get resetSendCode => 'إرسال الرمز';

  @override
  String get resetSendingHint => 'قد يستغرق الإرسال حتى دقيقة.';

  @override
  String get resetRememberedIt => 'تذكّرتها؟';

  @override
  String get resetSignInLink => 'تسجيل الدخول';

  @override
  String get resetCodeTitle => 'أدخل الرمز';

  @override
  String resetCodeSentTo(String email) {
    return 'إذا كان لدى $email حساب، فقد أرسلنا إليه رمزًا.';
  }

  @override
  String get resetCodeSpamHint => 'لم يصلك؟ تحقّق من البريد غير المرغوب.';

  @override
  String resetResendIn(String time) {
    return 'إعادة الإرسال بعد $time';
  }

  @override
  String get resetResendCode => 'إعادة إرسال الرمز';

  @override
  String get resetResendUnavailable => 'إعادة إرسال الرمز، غير متاح بعد';

  @override
  String get resetResendAvailable => 'يمكنك طلب رمز جديد الآن.';

  @override
  String get resetNewCodeSent => 'تم طلب رمز جديد. تحقّق من بريدك.';

  @override
  String get resetCodeChecking => 'جارٍ التحقق من الرمز…';

  @override
  String get resetCodeWrong =>
      'الرمز غير صحيح. تحقّق منه أو اطلب رمزًا جديدًا.';

  @override
  String get resetCodeExpired => 'انتهت صلاحية هذا الرمز. اطلب رمزًا جديدًا.';

  @override
  String get resetCodeTooMany => 'محاولات خاطئة كثيرة. أعد المحاولة لاحقًا.';

  @override
  String get otpFieldLabel => 'الرمز';

  @override
  String otpDigitOf(int position, int total) {
    return 'الرقم $position من $total';
  }

  @override
  String get resetNewPasswordTitle => 'اختر كلمة مرور جديدة';

  @override
  String get newPasswordLabel => 'كلمة المرور الجديدة';

  @override
  String get confirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get confirmNewPasswordLabel => 'تأكيد كلمة المرور الجديدة';

  @override
  String get passwordsMatch => 'كلمتا المرور متطابقتان';

  @override
  String get errorPasswordsDontMatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get errorConfirmEmpty => 'أدخل كلمة المرور الجديدة مرة أخرى.';

  @override
  String get resetSaveAndSignIn => 'حفظ وتسجيل الدخول';

  @override
  String get passwordUpdatedTitle => 'تم تحديث كلمة المرور';

  @override
  String get passwordUpdatedBody =>
      'سجّلت الدخول بكلمة المرور الجديدة. استخدمها عند الدخول من أي جهاز آخر.';

  @override
  String passwordUpdatedSignedInAs(String email) {
    return 'مسجّل الدخول باسم $email';
  }

  @override
  String get passwordUpdatedContinue => 'متابعة';

  @override
  String get signInPasswordUpdatedBanner =>
      'تم تحديث كلمة المرور. سجّل الدخول بكلمة المرور الجديدة.';

  @override
  String get profileChangePassword => 'تغيير كلمة المرور';

  @override
  String get changePasswordTitle => 'تغيير كلمة المرور';

  @override
  String get changePasswordStaySignedIn =>
      'ستبقى مسجّلًا الدخول على هذا الجهاز.';

  @override
  String get currentPasswordLabel => 'كلمة المرور الحالية';

  @override
  String get changePasswordForgotCurrent => 'نسيت كلمة المرور الحالية؟';

  @override
  String get changePasswordButton => 'تحديث كلمة المرور';

  @override
  String changePasswordWaitCountdown(int seconds) {
    return 'حاول مجددًا بعد $seconds ث';
  }

  @override
  String get errorCurrentPasswordWrong => 'كلمة المرور الحالية غير صحيحة.';

  @override
  String get errorPasswordSameAsCurrent =>
      'اختر كلمة مرور مختلفة عن كلمة المرور الحالية.';

  @override
  String get passwordUpdatedSnackbar => 'تم تحديث كلمة المرور';

  @override
  String get exploreTitle => 'ابحث عن برنامجك';

  @override
  String get exploreSubtitle => 'اختر مجالاً، ثم المرحلة.';

  @override
  String get exploreLanguageToggle => 'EN · ع';

  @override
  String get universitySearchHint => 'ابحث عن جامعة بالاسم';

  @override
  String get exploreBrowseByField => 'تصفح حسب المجال';

  @override
  String programmeCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText برنامج',
      many: '$countText برنامجاً',
      few: '$countText برامج',
      two: 'برنامجان',
      one: 'برنامج واحد',
    );
    return '$_temp0';
  }

  @override
  String get universitiesTitle => 'الجامعات';

  @override
  String exploreSeeAll(int count) {
    return 'عرض الكل $count';
  }

  @override
  String exploreSeeAllUniversitiesLabel(int count) {
    return 'عرض كل الجامعات ($count)';
  }

  @override
  String exploreSeeAllFieldsLabel(int count) {
    return 'عرض كل المجالات ($count)';
  }

  @override
  String fieldsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مجال',
      many: '$count مجالاً',
      few: '$count مجالات',
      two: 'مجالان',
      one: 'مجال واحد',
    );
    return '$_temp0';
  }

  @override
  String allFieldsSummary(String fields, String programmes) {
    return '$fields · $programmes';
  }

  @override
  String get allFieldsEmptyTitle => 'لا توجد مجالات بعد';

  @override
  String universitiesCountIn(int count, String country) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جامعة في $country',
      many: '$count جامعة في $country',
      few: '$count جامعات في $country',
      two: 'جامعتان في $country',
      one: 'جامعة واحدة في $country',
    );
    return '$_temp0';
  }

  @override
  String universitiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جامعة',
      many: '$count جامعة',
      few: '$count جامعات',
      two: 'جامعتان',
      one: 'جامعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String searchResultCount(int count, String query) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة لـ «$query»',
      many: '$count نتيجة لـ «$query»',
      few: '$count نتائج لـ «$query»',
      two: 'نتيجتان لـ «$query»',
      one: 'نتيجة واحدة لـ «$query»',
    );
    return '$_temp0';
  }

  @override
  String get searchOtherUniversities => 'جامعات أخرى';

  @override
  String searchNoResultsTitle(String query) {
    return 'لا توجد جامعة باسم «$query»';
  }

  @override
  String get searchNoResultsBody =>
      'تحقّق من الكتابة، أو جرّب الاسم بالعربية أو الإنجليزية. ويمكنك أيضاً التصفح حسب المجال.';

  @override
  String get searchClear => 'مسح البحث';

  @override
  String get universitiesEmptyTitle => 'لا توجد جامعات بعد';

  @override
  String get universitiesEmptyBody =>
      'يجري تحديث الكتالوج. اسحب للأسفل للتحديث، أو عُد لاحقاً.';

  @override
  String get universitiesEmptyRefresh => 'تحديث';

  @override
  String universityFromFee(String fee) {
    return 'تبدأ من $fee / سنة';
  }

  @override
  String universityLogoLabel(String university) {
    return 'شعار $university';
  }

  @override
  String universityPhotoLabel(String university) {
    return 'صورة $university';
  }

  @override
  String get universityLabel => 'الجامعة';

  @override
  String get universityFeesFrom => 'الرسوم تبدأ من';

  @override
  String get universityStudents => 'الطلاب';

  @override
  String get programmesLabel => 'البرامج';

  @override
  String get catalogueReadMore => 'اقرأ المزيد';

  @override
  String get seeEveryProgramme => 'كل برامج هذه الجامعة';

  @override
  String levelSelectorLabel(String level) {
    return 'مرحلة البرامج: $level';
  }

  @override
  String get levelSheetTitle => 'المرحلة';

  @override
  String get levelAll => 'كل المراحل';

  @override
  String get universityNotFoundTitle => 'لم نجد هذه الجامعة';

  @override
  String get catalogueNotFoundBody =>
      'ربما أُزيلت من الكتالوج، أو أن الرابط قديم.';

  @override
  String get catalogueBrowseUniversities => 'تصفح الجامعات';

  @override
  String get catalogueBackToExplore => 'العودة إلى الاستكشاف';

  @override
  String get catalogueTryAgain => 'حاول مجدداً';

  @override
  String get catalogueErrorTitle => 'حدث خطأ ما';

  @override
  String get exploreLoadErrorTitle => 'تعذّر تحميل البرامج';

  @override
  String get exploreLoadErrorBody =>
      'تحقّق من اتصالك وحاول مجدداً. إن كنت متصلاً، فقد يكون الكتالوج مشغولاً.';

  @override
  String get universitiesLoadErrorTitle => 'تعذّر تحميل الجامعات';

  @override
  String get fieldLoadErrorBody =>
      'تعذّر تحميل برامج هذا المجال. حاول مجدداً بعد قليل.';

  @override
  String get universityLoadErrorBody =>
      'تعذّر تحميل هذه الجامعة. حاول مجدداً بعد قليل.';

  @override
  String get programmesLoadErrorBody =>
      'تعذّر تحميل برامج هذه الجامعة. حاول مجدداً بعد قليل.';

  @override
  String get programmeLoadErrorBody =>
      'تعذّر تحميل هذا البرنامج. حاول مجدداً بعد قليل.';

  @override
  String get catalogueOfflineTitle => 'اتصل بالإنترنت لعرض هذا';

  @override
  String get fieldOfflineBody => 'يحتاج عرض هذا المجال إلى اتصال.';

  @override
  String get universityOfflineBody => 'يحتاج عرض هذه الجامعة إلى اتصال.';

  @override
  String get programmesOfflineBody => 'يحتاج عرض هذه القائمة إلى اتصال.';

  @override
  String get programmeOfflineBody => 'يحتاج عرض هذا البرنامج إلى اتصال.';

  @override
  String get programmesLoadMoreFailed => 'تعذّر تحميل المزيد من البرامج.';

  @override
  String fieldOfferLevel(int count, String level) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تقدّم $level في هذا المجال',
      one: 'تقدّم $level في هذا المجال',
    );
    return '$_temp0';
  }

  @override
  String fieldOfferAny(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تقدّم برامج في هذا المجال',
      one: 'تقدّم برامج في هذا المجال',
    );
    return '$_temp0';
  }

  @override
  String fieldMoreAtLevel(int count, String level) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count من برامج $level الأخرى',
      many: '+ $count من برامج $level الأخرى',
      few: '+ $count برامج $level أخرى',
      two: '+ برنامجا $level آخران',
      one: '+ برنامج $level آخر',
    );
    return '$_temp0';
  }

  @override
  String fieldMoreAny(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count برنامج آخر',
      many: '+ $count برنامجاً آخر',
      few: '+ $count برامج أخرى',
      two: '+ برنامجان آخران',
      one: '+ برنامج آخر',
    );
    return '$_temp0';
  }

  @override
  String fieldNoResultsTitle(String level) {
    return 'لا توجد برامج $level في هذا المجال';
  }

  @override
  String get fieldNoResultsBody =>
      'لا نتائج لهذا الاختيار بعد. لهذا المجال برامج في مراحل أخرى.';

  @override
  String fieldShowAll(String field) {
    return 'عرض كل برامج $field';
  }

  @override
  String fieldKeepLevel(String level) {
    return 'إبقاء $level وتغيير المجال';
  }

  @override
  String fieldEmptyTitle(String field) {
    return 'لا توجد برامج في $field بعد';
  }

  @override
  String get fieldEmptyBody => 'جرّب مجالاً آخر.';

  @override
  String get fieldChangeField => 'تغيير المجال';

  @override
  String programmesAtLevelCount(int count, String level) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count من برامج $level',
      many: '$count من برامج $level',
      few: '$count برامج $level',
      two: 'برنامجا $level',
      one: 'برنامج $level واحد',
    );
    return '$_temp0';
  }

  @override
  String get programmesAtThisUniversity => 'في هذه الجامعة';

  @override
  String get programmesFeesNote =>
      'تظهر الرسوم كما تنشرها الجامعة. يؤكّد لك المستشار العملة.';

  @override
  String programmesNoneAtLevelTitle(String level) {
    return 'لا توجد برامج $level هنا بعد';
  }

  @override
  String programmesNoneAtLevelBody(String level) {
    return 'لا تعرض هذه الجامعة برامج $level حالياً. جرّب مرحلة أخرى.';
  }

  @override
  String get programmesShowAll => 'عرض كل البرامج';

  @override
  String get programmeLabel => 'البرنامج';

  @override
  String get programmeNotFoundTitle => 'لم نجد هذا البرنامج';

  @override
  String get programmeTuitionPerYear => 'الرسوم السنوية';

  @override
  String get programmeFeeNote =>
      'كما تنشرها الجامعة. يؤكّد لك المستشار العملة وتفصيل الرسوم.';

  @override
  String programmeScholarshipPercent(String percentage) {
    return 'منحة $percentage%';
  }

  @override
  String get programmeDuration => 'المدة';

  @override
  String get programmeStudyMode => 'نظام الدراسة';

  @override
  String get programmeIntakes => 'أشهر القبول';

  @override
  String durationYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سنة',
      many: '$count سنة',
      few: '$count سنوات',
      two: 'سنتان',
      one: 'سنة واحدة',
    );
    return '$_temp0';
  }

  @override
  String durationYearsDecimal(String years) {
    return '$years سنة';
  }

  @override
  String get programmeAbout => 'عن البرنامج';

  @override
  String get programmeCounsellorTitle => 'يؤكّد لك المستشار';

  @override
  String get programmeCounsellorBody =>
      'شروط القبول ومتطلبات اللغة الإنجليزية والمنح خلال يومي عمل.';

  @override
  String get programmeApply => 'قدّم على هذا البرنامج';

  @override
  String get programmeApplyHint => 'مجاناً · 3 دقائق تقريباً';

  @override
  String programmeImageLabel(String programme) {
    return 'صورة $programme';
  }

  @override
  String get applyTitle => 'التقديم';

  @override
  String get applySoonTitle => 'التقديم متاح قريباً';

  @override
  String get applySoonBody =>
      'نموذج التقديم قيد الإعداد. عندما يجهز ستبدأ من هنا، وهذا البرنامج مختار مسبقاً.';

  @override
  String get applyChoiceKept => 'اختيارك محفوظ';

  @override
  String get applyChoiceSelected => 'محدّد';

  @override
  String get applyBackToProgramme => 'العودة إلى البرنامج';

  @override
  String get applyPromptTitle => 'سجّل الدخول للتقديم';

  @override
  String applyPromptMessage(String programme, String university) {
    return 'أنشئ حساباً مجانياً أو سجّل الدخول لإرسال طلبك. سنعيدك بعدها مباشرةً إلى $programme في $university.';
  }

  @override
  String get accountPromptCreateAccount => 'إنشاء حساب';

  @override
  String get accountPromptStay => 'المتابعة كضيف';

  @override
  String get guestSavedEyebrow => 'قائمتك المختصرة';

  @override
  String get guestSavedTitle => 'سجّل الدخول لحفظ قائمتك';

  @override
  String get guestSavedBody =>
      'احفظ البرامج والجامعات، ثم قارن حتى 3 منها جنباً إلى جنب. تبقى قائمتك مع حسابك على أي هاتف.';

  @override
  String get guestApplicationsEyebrow => 'طلباتك';

  @override
  String get guestApplicationsTitle => 'سجّل الدخول لرؤية طلباتك';

  @override
  String get guestApplicationsBody =>
      'تابع كل طلب من الإرسال حتى التسجيل، وتصلك رسالة عندما تردّ الجامعة.';

  @override
  String get guestNotificationsTitle => 'سجّل الدخول لتصلك التحديثات';

  @override
  String get guestNotificationsBody =>
      'سنخبرك عندما تردّ جامعة أو عندما نحتاج إلى مستند منك.';

  @override
  String get guestProfileCardTitle => 'سجّل الدخول أو أنشئ حساباً';

  @override
  String get guestProfileCardBody =>
      'قدّم على البرامج واحفظ قائمتك وتابع طلباتك.';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get languageRowLabel => 'اللغة';

  @override
  String get languageSheetBody =>
      'يتغيّر التطبيق فوراً. تبقى أسماء البرامج والمجالات بالإنجليزية إلى أن يوفّر الكتالوج ترجمتها.';

  @override
  String get notificationsSoonTitle => 'الإشعارات قادمة قريباً';

  @override
  String get notificationsSoonBody =>
      'قريباً سترى هنا ردود الجامعات وملاحظات مستشارك.';

  @override
  String programmeFeePerYear(String fee) {
    return '$fee / سنة';
  }
}
