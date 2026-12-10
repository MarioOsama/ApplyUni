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
  String get listSeparator => '، ';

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
  String get signInNewHere => 'جديد على ApplyUni؟';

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
  String programmeImageLabel(String programme) {
    return 'صورة $programme';
  }

  @override
  String get applyPromptTitle => 'سجّل الدخول للتقديم';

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
  String programmeFeePerYear(String fee) {
    return '$fee / سنة';
  }

  @override
  String get applyNextHint => 'التالي: اختر حتى 5 جامعات تقدّمه';

  @override
  String applySwitchTitle(String programme) {
    return 'التبديل إلى $programme؟';
  }

  @override
  String applySwitchCurrent(int count, String current) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'طلبك لبرنامج $current في $count جامعة.',
      many: 'طلبك لبرنامج $current في $count جامعة.',
      few: 'طلبك لبرنامج $current في $count جامعات.',
      two: 'طلبك لبرنامج $current في جامعتين.',
      one: 'طلبك لبرنامج $current في جامعة واحدة.',
    );
    return '$_temp0';
  }

  @override
  String applySwitchRemoved(int count, String programme) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منها لا تقدّم $programme وستُحذف.',
      many: '$count منها لا تقدّم $programme وستُحذف.',
      few: '$count منها لا تقدّم $programme وستُحذف.',
      two: 'جامعتان منها لا تقدّمان $programme وستُحذفان.',
      one: 'جامعة واحدة منها لا تقدّم $programme وستُحذف.',
      zero: 'كلها تقدّم $programme، لذا ستبقى جميعها.',
    );
    return '$_temp0';
  }

  @override
  String get applySwitchKept => 'يبقى';

  @override
  String get applySwitchRemovedTag => 'يُحذف';

  @override
  String get applySwitchConfirm => 'تبديل البرنامج';

  @override
  String applySwitchKeep(String programme) {
    return 'إبقاء $programme';
  }

  @override
  String applySwitchedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تبديل البرنامج. حُذفت $count جامعة.',
      many: 'تم تبديل البرنامج. حُذفت $count جامعة.',
      few: 'تم تبديل البرنامج. حُذفت $count جامعات.',
      two: 'تم تبديل البرنامج. حُذفت جامعتان.',
      one: 'تم تبديل البرنامج. حُذفت جامعة واحدة.',
      zero: 'تم تبديل البرنامج.',
    );
    return '$_temp0';
  }

  @override
  String get applyPickTitle => 'اختر الجامعات';

  @override
  String applyOfferCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تقدّمه $count جامعة.',
      many: 'تقدّمه $count جامعة.',
      few: 'تقدّمه $count جامعات.',
      two: 'تقدّمه جامعتان.',
      one: 'تقدّمه جامعة واحدة.',
    );
    return '$_temp0';
  }

  @override
  String get applyPickHint =>
      'اختر حتى 5: يصل نموذج واحد إلى كل جامعة تختارها.';

  @override
  String get applyPickHintShort => 'اختر حتى 5.';

  @override
  String get applyYourPick => 'اختيارك';

  @override
  String applyOfferingLine(String place, String fee) {
    return '$place · $fee / سنة';
  }

  @override
  String applyShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عرض $count أخرى',
      many: 'عرض $count أخرى',
      few: 'عرض $count أخرى',
      two: 'عرض جامعتين أخريين',
      one: 'عرض جامعة أخرى',
    );
    return '$_temp0';
  }

  @override
  String applyDoneSelected(int count) {
    return 'تم · $count من 5';
  }

  @override
  String get applyLimitTitle => 'هذه 5 جامعات، الحد الأقصى لطلب واحد.';

  @override
  String get applyLimitBody => 'احذف جامعة لتختار غيرها.';

  @override
  String get applyOfferingsLoading => 'جارٍ البحث عن الجامعات التي تقدّمه';

  @override
  String get applyOfferingsErrorTitle => 'تعذّر العثور على الجامعات';

  @override
  String get applyOfferingsErrorBody =>
      'تعذّر تحميل الجامعات التي تقدّم هذا البرنامج. حاول مجدداً بعد قليل.';

  @override
  String get applyOfferingsOfflineBody =>
      'يحتاج البحث عن الجامعات التي تقدّمه إلى اتصال بالإنترنت.';

  @override
  String get applyNoOtherTitle => 'لا تقدّمه جامعة أخرى';

  @override
  String applyNoOtherBody(String university) {
    return 'ما زال بإمكانك التقديم إلى $university وحدها.';
  }

  @override
  String applyBarCount(int count) {
    return '$count من 5 جامعات';
  }

  @override
  String get applyReview => 'مراجعة';

  @override
  String applyBarLabel(String programme, int count) {
    return 'طلبك: $programme، $count من 5 جامعات';
  }

  @override
  String get applyInApplication => 'ضمن طلبك';

  @override
  String get applyRemove => 'إزالة';

  @override
  String get applyYourApplication => 'طلبك';

  @override
  String get applyChange => 'تغيير';

  @override
  String get applyUniversitiesHeading => 'الجامعات';

  @override
  String applyCountOfFive(int count) {
    return '$count من 5';
  }

  @override
  String applyProgrammeMeta(String field, String level) {
    return '$field · $level';
  }

  @override
  String get applyAddUniversities => 'إضافة جامعات';

  @override
  String applyContinue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'متابعة · $count جامعة',
      many: 'متابعة · $count جامعة',
      few: 'متابعة · $count جامعات',
      two: 'متابعة · جامعتان',
      one: 'متابعة · جامعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String applyRemoveUniversity(String university) {
    return 'إزالة $university';
  }

  @override
  String applySignInMessage(String programme) {
    return 'أنشئ حساباً مجانياً أو سجّل الدخول لإرسال طلبك لبرنامج $programme. تبقى الجامعات التي اخترتها كما هي.';
  }

  @override
  String applySendingTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'إرسال إلى $count جامعة',
      many: 'إرسال إلى $count جامعة',
      few: 'إرسال إلى $count جامعات',
      two: 'إرسال إلى جامعتين',
      one: 'إرسال إلى جامعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get applyYourDetails => 'بياناتك';

  @override
  String get applyFullName => 'الاسم الكامل';

  @override
  String get applyCountry => 'الدولة';

  @override
  String get applyCountrySheetTitle => 'اختر دولتك';

  @override
  String get applyCountrySearchHint => 'ابحث عن دولة';

  @override
  String get applyErrorCountry => 'اختر دولتك';

  @override
  String get applyErrorCountryRejected => 'اختر دولتك مرة أخرى';

  @override
  String get applyCountriesLoadError => 'تعذّر تحميل الدول';

  @override
  String get applyPhone => 'رقم الهاتف';

  @override
  String get applyAccountNote =>
      'مأخوذة من حسابك. التعديلات هنا لهذا الطلب فقط.';

  @override
  String applyFixCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شيء يحتاج إلى تصحيح',
      many: '$count شيئاً يحتاج إلى تصحيح',
      few: '$count أشياء تحتاج إلى تصحيح',
      two: 'شيئان يحتاجان إلى تصحيح',
      one: 'شيء واحد يحتاج إلى تصحيح',
    );
    return '$_temp0';
  }

  @override
  String get applyFixPhoneEmpty => 'أضف رقم هاتفك. كل ما عداه محفوظ.';

  @override
  String get applyFixFields => 'راجع الحقول المحدّدة. كل ما عداها محفوظ.';

  @override
  String get applyErrorNameEmpty => 'أدخل اسمك الكامل.';

  @override
  String get applyErrorNameTooLong => 'استخدم 101 حرف على الأكثر.';

  @override
  String get applyErrorPhoneEmpty =>
      'أدخل رقم هاتف لتتمكّن الجامعات من التواصل معك.';

  @override
  String get applyReviewTitle => 'مراجعة';

  @override
  String get applyProgrammeHeading => 'البرنامج';

  @override
  String get applyEdit => 'تعديل';

  @override
  String applyEditSection(String section) {
    return 'تعديل $section';
  }

  @override
  String applyUniversitiesCount(int count) {
    return 'الجامعات · $count';
  }

  @override
  String get applyNextSteps =>
      'نرسل بياناتك إلى كل جامعة نيابةً عنك. سيتصل بك مستشار خلال يومي عمل.';

  @override
  String applySendTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'إرسال إلى $count جامعة',
      many: 'إرسال إلى $count جامعة',
      few: 'إرسال إلى $count جامعات',
      two: 'إرسال إلى جامعتين',
      one: 'إرسال إلى جامعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get applySendFailedTitle => 'تعذّر إرسال طلبك';

  @override
  String get applySendFailedBody => 'لم يضِع شيء. حاول مجدداً بعد قليل.';

  @override
  String get applyOffline =>
      'أنت غير متصل. اتصل بالإنترنت للإرسال؛ طلبك محفوظ.';

  @override
  String get applyTryAgain => 'حاول مجدداً';

  @override
  String get applyAlreadyAppliedTag => 'قدّمت عليها سابقاً';

  @override
  String applyAlreadyAppliedNotice(int count, String universities) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'سبق أن قدّمت على هذا البرنامج في $universities. احذفها، أو أرسل على أي حال.',
      one:
          'سبق أن قدّمت على هذا البرنامج في $universities. احذفها، أو أرسل على أي حال.',
    );
    return '$_temp0';
  }

  @override
  String applyUniversitiesGone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لم تعد $count جامعة متاحة فأُزيلت. راجع طلبك وأرسله مجدداً.',
      many: 'لم تعد $count جامعة متاحة فأُزيلت. راجع طلبك وأرسله مجدداً.',
      few: 'لم تعد $count جامعات متاحة فأُزيلت. راجع طلبك وأرسله مجدداً.',
      two: 'لم تعد جامعتان متاحتين فأُزيلتا. راجع طلبك وأرسله مجدداً.',
      one: 'لم تعد جامعة واحدة متاحة فأُزيلت. راجع طلبك وأرسله مجدداً.',
    );
    return '$_temp0';
  }

  @override
  String applySentTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُرسل إلى $count جامعة',
      many: 'أُرسل إلى $count جامعة',
      few: 'أُرسل إلى $count جامعات',
      two: 'أُرسل إلى جامعتين',
      one: 'أُرسل إلى جامعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String applySentBody(String programme) {
    return 'طلبك لبرنامج $programme في طريقه. تتحرك كل جامعة بوتيرتها؛ وسيتصل بك مستشار خلال يومي عمل.';
  }

  @override
  String get applyGoToApplications => 'الذهاب إلى الطلبات';

  @override
  String get applyKeepExploring => 'متابعة الاستكشاف';

  @override
  String leftCatalogueNotice(String name) {
    return '$name لم يعد في الكتالوج، لذا أُزيل.';
  }

  @override
  String get savedTitle => 'المحفوظة';

  @override
  String get savedSubtitle => 'برامجك المحفوظة';

  @override
  String savedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count برنامج',
      many: '$count برنامجاً',
      few: '$count برامج',
      two: 'برنامجان',
      one: 'برنامج واحد',
    );
    return '$_temp0';
  }

  @override
  String get savedCompare => 'مقارنة';

  @override
  String get savedAccountNote =>
      'برامجك المحفوظة مرتبطة بحسابك، فتنتقل معك إلى أي هاتف.';

  @override
  String savedSelectedCount(int count, int total) {
    return '$count من $total مختارة';
  }

  @override
  String get savedCancel => 'إلغاء';

  @override
  String get savedPickHint => 'اختر برنامجين أو 3 للمقارنة.';

  @override
  String savedCompareCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قارن $count برنامج',
      many: 'قارن $count برنامجاً',
      few: 'قارن $count برامج',
      two: 'قارن برنامجين',
      one: 'قارن برنامجاً واحداً',
    );
    return '$_temp0';
  }

  @override
  String get savedEmptyTitle => 'لا يوجد شيء محفوظ بعد';

  @override
  String get savedEmptyBody =>
      'اضغط على القلب في أي برنامج لحفظه هنا. وقارن حتى 3 جنباً إلى جنب.';

  @override
  String get savedExploreProgrammes => 'استكشف البرامج';

  @override
  String get savedErrorTitle => 'حدث خطأ ما';

  @override
  String get savedErrorBody =>
      'تعذّر تحميل برامجك المحفوظة. حاول مجدداً بعد قليل.';

  @override
  String get savedOfflineTitle => 'اتصل بالإنترنت لعرض برامجك المحفوظة';

  @override
  String get savedOfflineBody => 'تُحفظ في حسابك، لذا تحتاج إلى اتصال لتظهر.';

  @override
  String get savedTryAgain => 'حاول مجدداً';

  @override
  String get savedAdded => 'حُفظ في برامجك';

  @override
  String get savedView => 'عرض';

  @override
  String get savedSaveFailed => 'تعذّر حفظ هذا البرنامج. حاول مجدداً.';

  @override
  String get savedRemoveFailed => 'تعذّر إزالة هذا البرنامج. حاول مجدداً.';

  @override
  String get savedRetry => 'إعادة';

  @override
  String get savedRemoved => 'أُزيل من المحفوظة';

  @override
  String get savedUndo => 'تراجع';

  @override
  String get savedPromptTitle => 'سجّل الدخول للحفظ';

  @override
  String savedPromptMessage(String programme) {
    return 'أنشئ حساباً مجانياً أو سجّل الدخول، وسنحفظ $programme مباشرةً بعدها. تنتقل برامجك المحفوظة معك إلى أي هاتف.';
  }

  @override
  String get savedPromptNotNow => 'ليس الآن';

  @override
  String savedHeartAdd(String programme) {
    return 'حفظ $programme';
  }

  @override
  String savedHeartRemove(String programme) {
    return 'إزالة $programme من المحفوظة';
  }

  @override
  String compareTitle(int count) {
    return 'مقارنة · $count';
  }

  @override
  String get compareOnlyDifferences => 'إظهار الاختلافات فقط';

  @override
  String get compareRowProgramme => 'البرنامج';

  @override
  String get compareRowFee => 'الرسوم / سنة';

  @override
  String get compareRowDuration => 'المدة';

  @override
  String get compareRowLevel => 'المرحلة';

  @override
  String get compareRowStudyMode => 'نظام الدراسة';

  @override
  String get compareRowIntakes => 'أشهر القبول';

  @override
  String get compareRowScholarship => 'المنحة';

  @override
  String get compareNotListed => 'غير مذكور';

  @override
  String get compareFeesNote =>
      'تظهر الرسوم كما تنشرها كل جامعة. العملات غير مذكورة، فاعتبرها دليلاً. القيم الرمادية متطابقة في الجميع.';

  @override
  String get compareAddProgramme => 'إضافة برنامج';

  @override
  String compareAdded(int count) {
    return 'أُضيف إلى المقارنة · $count من 3';
  }

  @override
  String get compareRemoved => 'أُزيل من المقارنة';

  @override
  String get compareView => 'عرض';

  @override
  String get compareFull => 'يمكنك مقارنة 3 في كل مرة. احذف واحداً أولاً.';

  @override
  String get compareNeedsMoreTitle => 'أضف برنامجاً آخر';

  @override
  String get compareNeedsMoreBody =>
      'تحتاج المقارنة إلى برنامجين أو 3. أضف برنامجاً من صفحته أو من المحفوظة.';

  @override
  String get compareExploreProgrammes => 'استكشف البرامج';

  @override
  String get compareOpenSaved => 'فتح المحفوظة';

  @override
  String compareAdd(String programme) {
    return 'إضافة $programme إلى المقارنة';
  }

  @override
  String compareRemove(String programme, String university) {
    return 'إزالة $programme في $university من المقارنة';
  }

  @override
  String get applicationsSubtitle => 'طلباتك';

  @override
  String applicationsSentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلب مُرسل',
      many: '$count طلباً مُرسلاً',
      few: '$count طلبات مُرسلة',
      two: 'طلبان مُرسلان',
      one: 'طلب واحد مُرسل',
    );
    return '$_temp0';
  }

  @override
  String applicationsUniversityCount(int count) {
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
  String applicationsSentOn(String date) {
    return 'أُرسل $date';
  }

  @override
  String get applicationsDetailTitle => 'الطلب';

  @override
  String applicationsDetailSentOn(String date) {
    return 'أُرسل في $date';
  }

  @override
  String applicationsSentTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُرسل إلى $count جامعة',
      many: 'أُرسل إلى $count جامعة',
      few: 'أُرسل إلى $count جامعات',
      two: 'أُرسل إلى جامعتين',
      one: 'أُرسل إلى جامعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get applicationsNextSteps =>
      'يتصل بك مستشار خلال يومي عمل من الإرسال. تصل مستنداتك إلى كل جامعة من «مستنداتي».';

  @override
  String get applicationsUnavailable => 'غير متاح';

  @override
  String get applicationsEmptyTitle => 'لا توجد طلبات بعد';

  @override
  String get applicationsEmptyBody =>
      'اختر برنامجاً، ثم حتى 5 جامعات تقدّمه، وأرسل طلباً واحداً. سيظهر هنا.';

  @override
  String get applicationsEmptyAction => 'استكشف البرامج';

  @override
  String get applicationsErrorTitle => 'حدث خطأ ما';

  @override
  String get applicationsErrorBody =>
      'تعذّر تحميل طلباتك. حاول مجدداً بعد قليل.';

  @override
  String get applicationsOfflineTitle => 'اتصل بالإنترنت لعرض طلباتك';

  @override
  String get applicationsOfflineBody =>
      'طلباتك محفوظة في حسابك، لذا تحتاج إلى اتصال لتظهر.';

  @override
  String get applicationsTryAgain => 'حاول مجدداً';

  @override
  String get applicationsNotFoundTitle => 'لم نجد هذا الطلب';

  @override
  String get applicationsNotFoundBody =>
      'ربما الرابط قديم، أو أن الطلب يخص حساباً آخر.';

  @override
  String get applicationsGoToApplications => 'الذهاب إلى الطلبات';

  @override
  String get applicationsLoading => 'جارٍ تحميل طلباتك';

  @override
  String get applicationsDetailLoading => 'جارٍ تحميل هذا الطلب';

  @override
  String applicationsOpenUniversity(String university) {
    return 'فتح $university';
  }

  @override
  String get documentsTitle => 'مستنداتي';

  @override
  String get documentsPassport => 'جواز السفر';

  @override
  String get documentsAttachment => 'مرفق';

  @override
  String get documentsAttachmentsGroup => 'المرفقات';

  @override
  String documentsFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ملف',
      many: '$count ملفاً',
      few: '$count ملفات',
      two: 'ملفان',
      one: 'ملف واحد',
      zero: 'لا ملفات',
    );
    return '$_temp0';
  }

  @override
  String documentsGroupCountOf(int count, int max) {
    return '$count من $max';
  }

  @override
  String documentsAttachmentLimitNote(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max مرفق',
      many: '$max مرفقاً',
      few: '$max مرفقات',
      two: 'مرفقين',
      one: 'مرفق واحد',
      zero: 'لا مرفقات',
    );
    return 'يمكنك الاحتفاظ بما يصل إلى $_temp0. احذف مرفقاً لإضافة آخر.';
  }

  @override
  String documentsFailedAttachmentLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max مرفق',
      many: '$max مرفقاً',
      few: '$max مرفقات',
      two: 'مرفقان',
      one: 'مرفق واحد',
      zero: 'لا مرفقات',
    );
    return 'لديك بالفعل $_temp0. احذف مرفقاً لإضافة آخر.';
  }

  @override
  String documentsSummaryPassportAttachments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مرفق',
      many: '$count مرفقاً',
      few: '$count مرفقات',
      two: 'مرفقان',
      one: 'مرفق واحد',
      zero: 'لا مرفقات',
    );
    return 'جواز السفر · $_temp0';
  }

  @override
  String get documentsPrivacyNote =>
      'لا يراها إلا أنت ومستشارك، وتصل إلى الجامعات التي تتقدّم إليها. PDF أو JPG أو PNG، حتى 15 MB لكل ملف.';

  @override
  String get documentsFormatsHint => 'PDF أو JPG أو PNG، حتى 15 MB لكل ملف.';

  @override
  String get documentsUpload => 'رفع مستند';

  @override
  String documentsRowMeta(String kind, String date) {
    return '$kind · $date';
  }

  @override
  String get documentsPickTypeTitle => 'ماذا سترفع؟';

  @override
  String get documentsPassportHint =>
      'صفحة الصورة. جواز واحد فقط؛ الجديد يحل محل القديم.';

  @override
  String get documentsAttachmentHint =>
      'الشهادات وكشوف الدرجات وأي ملف داعم آخر.';

  @override
  String get documentsUploading => 'جارٍ الرفع…';

  @override
  String get documentsAddPassportTitle => 'أضف جواز سفرك';

  @override
  String get documentsAddAttachmentTitle => 'أضف مرفقاً';

  @override
  String get documentsSourceHint =>
      'PDF أو JPG أو PNG، حتى 15 MB. تُصغَّر الصور تلقائياً.';

  @override
  String documentsAttachmentNote(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max مرفق',
      many: '$max مرفقاً',
      few: '$max مرفقات',
      two: 'مرفقين',
      one: 'مرفق واحد',
      zero: 'لا مرفقات',
    );
    return 'أضف ملفاً واحداً في كل مرة. يمكنك الاحتفاظ بما يصل إلى $_temp0.';
  }

  @override
  String get documentsSourceCamera => 'التقاط صورة';

  @override
  String get documentsSourceCameraPassportHint =>
      'ضع صفحة الصورة مسطّحة في إضاءة جيدة.';

  @override
  String get documentsSourceCameraAttachmentHint =>
      'ضع الصفحة مسطّحة في إضاءة جيدة.';

  @override
  String get documentsSourcePhotos => 'اختيار من الصور';

  @override
  String get documentsSourcePhotosHint => 'صورة موجودة على هاتفك.';

  @override
  String get documentsSourceFile => 'اختيار ملف';

  @override
  String get documentsSourceFileHint => 'ملف PDF أو صورة من الملفات.';

  @override
  String documentsProgress(int percent) {
    return '$percent%';
  }

  @override
  String get documentsRetry => 'إعادة';

  @override
  String get documentsFailedNetwork => 'فشل الرفع. تحقّق من اتصالك.';

  @override
  String get documentsFailedTimeout =>
      'فشل الرفع. استغرق وقتاً طويلاً. حاول مجدداً.';

  @override
  String get documentsFailedTooLarge => 'فشل الرفع. هذا الملف كبير جداً.';

  @override
  String get documentsFailedServer =>
      'فشل الرفع. حدث خطأ من جانبنا. حاول مجدداً.';

  @override
  String get documentsRejectedTypeTitle => 'نوع هذا الملف غير مدعوم';

  @override
  String get documentsRejectedTypeBody =>
      'اختر ملف PDF أو JPG أو PNG. لم يُرفع شيء.';

  @override
  String get documentsRejectedBigTitle => 'هذا الملف كبير جداً';

  @override
  String documentsRejectedBigBody(String name, String size) {
    return '$name حجمه $size. اختر ملف PDF أو JPG أو PNG حتى 15 MB. لم يُرفع شيء.';
  }

  @override
  String get documentsRejectedUnusableTitle => 'لا يمكننا استخدام هذا الملف';

  @override
  String get documentsRejectedUnusableBody =>
      'قد يكون فارغاً أو تالفاً، أو أكبر من أن يُصغَّر. اختر ملف PDF أو JPG أو PNG آخر. لم يُرفع شيء.';

  @override
  String get documentsCameraOffTitle => 'الوصول إلى الكاميرا متوقف';

  @override
  String get documentsCameraOffPassportBody =>
      'لتصوير جواز سفرك، اسمح لتطبيق Apply Uni باستخدام الكاميرا من الإعدادات. ويمكنك بدلاً من ذلك اختيار صورة أو ملف.';

  @override
  String get documentsCameraOffAttachmentBody =>
      'لتصوير مستند، اسمح لتطبيق Apply Uni باستخدام الكاميرا من الإعدادات. ويمكنك بدلاً من ذلك اختيار صورة أو ملف.';

  @override
  String get documentsPhotosOffTitle => 'الوصول إلى الصور متوقف';

  @override
  String get documentsPhotosOffPassportBody =>
      'لاختيار صورة لجواز سفرك، اسمح لتطبيق Apply Uni بالوصول إلى الصور من الإعدادات. ويمكنك بدلاً من ذلك التقاط صورة أو اختيار ملف.';

  @override
  String get documentsPhotosOffAttachmentBody =>
      'لاختيار صورة لمستند، اسمح لتطبيق Apply Uni بالوصول إلى الصور من الإعدادات. ويمكنك بدلاً من ذلك التقاط صورة أو اختيار ملف.';

  @override
  String get documentsOpenSettings => 'فتح الإعدادات';

  @override
  String get documentsChooseFileInstead => 'اختيار ملف بدلاً من ذلك';

  @override
  String get documentsNotNow => 'ليس الآن';

  @override
  String get documentsDeleteTitle => 'حذف هذا المستند؟';

  @override
  String get documentsDeleteBody =>
      'لن تصل إلى الجامعات التي تتقدّم إليها من الآن. لا يمكن التراجع عن ذلك.';

  @override
  String get documentsDelete => 'حذف';

  @override
  String get documentsDeleteCancel => 'إلغاء';

  @override
  String get documentsDeleteFailed => 'تعذّر حذف هذا المستند. حاول مجدداً.';

  @override
  String get documentsReplacePassportTitle => 'استبدال جواز السفر؟';

  @override
  String documentsReplacePassportBody(String name) {
    return 'يمكنك الاحتفاظ بجواز واحد. سيحل الجديد محل $name بعد رفعه.';
  }

  @override
  String get documentsReplace => 'استبدال';

  @override
  String get documentsKeepCurrent => 'إبقاء الحالي';

  @override
  String get documentsEmptyTitle => 'لا توجد مستندات بعد';

  @override
  String get documentsEmptyBody =>
      'ارفع جواز سفرك وملفاتك الداعمة مرة واحدة، ونرسلها إلى الجامعات التي تتقدّم إليها.';

  @override
  String get documentsErrorTitle => 'حدث خطأ ما';

  @override
  String get documentsErrorBody =>
      'تعذّر تحميل مستنداتك. حاول مجدداً بعد قليل.';

  @override
  String get documentsOfflineTitle => 'اتصل بالإنترنت لعرض مستنداتك';

  @override
  String get documentsOfflineBody =>
      'لا تُحفظ المستندات على هذا الهاتف، لذا تحتاج إلى اتصال. ينتظر الرفع والحذف حتى تعود متصلاً.';

  @override
  String get documentsTryAgain => 'حاول مجدداً';

  @override
  String get documentsSummaryNoPassport => 'ينقصك جواز السفر';

  @override
  String get documentsSummaryNoAttachment => 'لا توجد مرفقات';

  @override
  String get documentsSummaryNone => 'لم يُرفع شيء بعد';

  @override
  String documentsPreviewPage(int page, int pages) {
    return '$page / $pages';
  }

  @override
  String documentsPreviewFooter(String type, String meta) {
    return '$type · $meta';
  }

  @override
  String get documentsPreviewZoomHint => 'قرّب بإصبعين للتكبير';

  @override
  String get documentsPreviewOpening => 'جارٍ الفتح…';

  @override
  String get documentsPreviewErrorTitle => 'تعذّر فتح هذا المستند';

  @override
  String get documentsPreviewErrorBody =>
      'ما زال محفوظاً في مستنداتك. حاول مجدداً بعد قليل.';

  @override
  String get documentsPreviewCannotShowTitle => 'لا يمكننا عرض هذا الملف هنا';

  @override
  String get documentsPreviewCannotShowBody =>
      'ما زال محفوظاً في مستنداتك، لكن لا يمكن معاينته.';

  @override
  String get documentsPreviewOfflineTitle => 'اتصل بالإنترنت لفتح هذا المستند';

  @override
  String get documentsPreviewOfflineBody =>
      'لا تُحفظ المستندات على هذا الهاتف، لذا يحتاج فتحها إلى اتصال.';

  @override
  String get documentsLoading => 'جارٍ تحميل مستنداتك';

  @override
  String documentsOpenLabel(String name) {
    return 'فتح $name';
  }

  @override
  String documentsDeleteLabel(String name) {
    return 'حذف $name';
  }

  @override
  String documentsCancelUploadLabel(String name) {
    return 'إلغاء رفع $name';
  }

  @override
  String documentsUploadingLabel(String name, int percent) {
    return 'جارٍ رفع $name، $percent بالمئة';
  }

  @override
  String documentsRetryLabel(String name) {
    return 'إعادة رفع $name';
  }

  @override
  String documentsCloseFailedLabel(String name) {
    return 'إغلاق رسالة فشل رفع $name';
  }

  @override
  String get documentsClosePreview => 'إغلاق المعاينة';

  @override
  String get documentsPreviewDeleteLabel => 'حذف هذا المستند';

  @override
  String documentsPreviewImageLabel(String name) {
    return 'معاينة $name';
  }

  @override
  String get documentsKindPdf => 'مستند PDF';

  @override
  String get documentsKindImage => 'صورة';

  @override
  String get documentsKindUnknown => 'ملف';

  @override
  String get applyDocumentsMissingBoth => 'ارفع جواز سفرك ومرفقاً أولاً';

  @override
  String get applyDocumentsMissingPassport => 'ارفع جواز سفرك أولاً';

  @override
  String get applyDocumentsMissingAttachment => 'ارفع مرفقاً أولاً';

  @override
  String get applyDocumentsGo => 'الذهاب إلى مستنداتي';

  @override
  String get notificationsGroupNew => 'جديد';

  @override
  String get notificationsGroupEarlier => 'سابقاً';

  @override
  String get notificationsTimeNow => 'الآن';

  @override
  String notificationsTimeMinutes(int count) {
    return '$count د';
  }

  @override
  String notificationsTimeHours(int count) {
    return '$count س';
  }

  @override
  String get notificationsEmptyTitle => 'لا توجد إشعارات بعد';

  @override
  String get notificationsEmptyBody =>
      'عندما تردّ جامعة أو نحتاج إلى مستند أو يكون هناك جديد بخصوص طلباتك، ستجده هنا.';

  @override
  String get notificationsLoadErrorBody =>
      'تعذّر تحميل إشعاراتك. حاول مجدداً بعد قليل.';

  @override
  String get notificationsOfflineTitle => 'اتصل بالإنترنت لعرض إشعاراتك';

  @override
  String get notificationsOfflineBody =>
      'إشعاراتك محفوظة في حسابك، لذا تحتاج إلى اتصال لتظهر.';

  @override
  String get notificationsMarkReadFailed => 'تعذّر تعليمه كمقروء. حاول مجدداً.';

  @override
  String get notificationsMarkReadOffline =>
      'أنت غير متصل بالإنترنت. حاول مجدداً عند الاتصال.';

  @override
  String get notificationsMarkReadRetry => 'إعادة';

  @override
  String get notificationsOffTitle => 'الإشعارات متوقفة';

  @override
  String get notificationsOffBody => 'لن ترى التحديثات إلا عند فتح التطبيق.';

  @override
  String get notificationsOffAction => 'تفعيل';

  @override
  String get notificationsPromptTitle => 'هل تريد أن نخبرك بكل جديد؟';

  @override
  String get notificationsPromptBody =>
      'تستغرق الطلبات أسابيع. سنخبرك عندما تردّ جامعة أو نحتاج إلى مستند أو يكون لدى مستشارك جديد، فلا تحتاج إلى المتابعة باستمرار.';

  @override
  String get notificationsPromptReplies => 'ردود الجامعات';

  @override
  String get notificationsPromptDocuments => 'المستندات المطلوبة منك';

  @override
  String get notificationsPromptCounsellor => 'أخبار من مستشارك';

  @override
  String get notificationsPromptAllow => 'تفعيل الإشعارات';

  @override
  String get notificationsPromptLater => 'ليس الآن';

  @override
  String notificationsBannerLabel(String title) {
    return 'إشعار جديد: $title';
  }

  @override
  String get notificationsChannelName => 'الإشعارات';

  @override
  String socialContinueWith(String provider) {
    return 'المتابعة باستخدام $provider';
  }

  @override
  String socialSignUpWith(String provider) {
    return 'التسجيل باستخدام $provider';
  }

  @override
  String socialSigningIn(String provider) {
    return 'جارٍ الدخول باستخدام $provider';
  }

  @override
  String socialFailed(String provider) {
    return 'تعذّر تسجيل دخولك باستخدام $provider. حاول مرة أخرى، أو سجّل الدخول ببريدك الإلكتروني.';
  }

  @override
  String get socialOffline => 'أنت غير متصل. اتصل بالإنترنت لتسجيل الدخول.';

  @override
  String get socialStudentsOnly =>
      'تسجيل الدخول باستخدام Google أو Apple متاح لحسابات الطلاب فقط. استخدم بريدك الإلكتروني وكلمة المرور بدلاً من ذلك.';

  @override
  String socialOtherMethod(String method) {
    return 'يسجّل هذا البريد الدخول باستخدام $method بالفعل. تابع باستخدام $method بدلاً من ذلك.';
  }

  @override
  String get socialOtherMethodUnknown =>
      'لهذا البريد حساب بطريقة دخول أخرى. تابع بالطريقة التي استخدمتها سابقاً.';

  @override
  String socialExpired(String provider) {
    return 'استغرق ذلك وقتاً طويلاً. تابع باستخدام $provider مرة أخرى. ما كتبته محفوظ.';
  }

  @override
  String get socialLinkedElsewhereApple =>
      'Apple ID هذا مستخدم في حساب ApplyUni آخر، لذا لا يمكن ربطه هنا.';

  @override
  String get socialLinkedElsewhereGoogle =>
      'حساب Google هذا مستخدم في حساب ApplyUni آخر، لذا لا يمكن ربطه هنا.';

  @override
  String completeAccountSignedInWith(String provider) {
    return 'تم الدخول باستخدام $provider';
  }

  @override
  String get completeAccountTitle => 'أكمل حسابك';

  @override
  String get completeAccountBody =>
      'خطوة أخيرة. يستخدم مستشارك رقم هاتفك لمتابعة طلباتك.';

  @override
  String completeAccountEmailNote(String provider) {
    return 'من حساب $provider. لا يمكنك تغييره هنا.';
  }

  @override
  String get completeAccountRelayNote =>
      'عنوان الترحيل الخاص من Apple. تصل رسائلنا إلى بريد Apple ID.';

  @override
  String get completeAccountContinue => 'متابعة';

  @override
  String completeAccountConsent(String terms, String privacy) {
    return 'بالمتابعة، فإنك توافق على $terms و$privacy.';
  }

  @override
  String get completeAccountNotYou => 'لست أنت؟';

  @override
  String get completeAccountUseAnother => 'استخدم حساباً آخر';

  @override
  String get completeAccountPhoneTaken =>
      'هذا الرقم مستخدم في حساب ApplyUni. هل هو حسابك؟';

  @override
  String get completeAccountLinkInstead => 'اربطه بدلاً من ذلك';

  @override
  String get completeAccountHaveAccount => 'لديك حساب ApplyUni بالفعل؟';

  @override
  String get linkAccountTitle => 'لديك حساب بالفعل';

  @override
  String linkAccountBody(String provider) {
    return 'يوجد حساب ApplyUni بهذا البريد. أدخل كلمة مروره مرة واحدة لربط $provider به. بعدها ستدخل مباشرةً عبر المتابعة باستخدام $provider.';
  }

  @override
  String linkAccountLogosLabel(String provider) {
    return '$provider وApplyUni';
  }

  @override
  String get linkAccountWrongPassword =>
      'كلمة المرور غير صحيحة. حاول مجدداً أو أعد تعيينها.';

  @override
  String get linkAccountButton => 'ربط وتسجيل الدخول';

  @override
  String get linkAccountGeneralError =>
      'تعذّر ربط حسابك. يُرجى المحاولة مرة أخرى.';

  @override
  String get linkExistingTitle => 'ربط حسابك الحالي';

  @override
  String linkExistingBody(String provider) {
    return 'أدخل البريد الإلكتروني وكلمة المرور لحساب ApplyUni الذي لديك بالفعل. سنربط به تسجيل الدخول عبر $provider، فيفتح أيٌّ منهما الحساب نفسه.';
  }

  @override
  String profileCardLabel(String name, String email) {
    return '$name، $email. يفتح بيانات حسابك.';
  }

  @override
  String profileAvatarLabel(String name) {
    return 'صورة الملف الشخصي لـ $name';
  }

  @override
  String get profileOfflineBanner => 'أنت غير متصل. نعرض بياناتك المحفوظة.';

  @override
  String get profileDetailsTitle => 'بيانات الحساب';

  @override
  String get profileDetailsName => 'الاسم';

  @override
  String get profileDetailsMethods => 'طرق تسجيل الدخول';

  @override
  String get profileDetailsChangeNote =>
      'لتغيير اسمك أو بريدك أو هاتفك، تواصل معنا وسنحدّثها لك.';

  @override
  String get profileDetailsContactButton => 'تواصل معنا';

  @override
  String get profileDetailsPhoneUnknown => '—';

  @override
  String get settingsSectionAccount => 'الحساب';

  @override
  String get settingsSectionPreferences => 'التفضيلات';

  @override
  String get settingsSectionReachUs => 'تواصل معنا';

  @override
  String get settingsSectionLegal => 'الشروط والسياسات';

  @override
  String get settingsSectionAbout => 'حول التطبيق';

  @override
  String get settingsContactSubtitle => 'اترك رسالة وسنتصل بك';

  @override
  String get settingsPrivacyPolicy => 'سياسة الخصوصية';

  @override
  String get settingsTermsOfUse => 'شروط الاستخدام';

  @override
  String get settingsRateApp => 'قيّم ApplyUni';

  @override
  String get settingsVersion => 'الإصدار';

  @override
  String get settingsNotificationsOn => 'مفعّلة';

  @override
  String get settingsNotificationsOff => 'متوقفة';

  @override
  String get settingsNotificationsOffHint => 'فعّلها من إعدادات هاتفك';

  @override
  String get settingsLanguageSheetNote =>
      'يُعاد عرض الشاشات باللغة الجديدة. تبقى أسماء البرامج والجامعات كما تكتبها الجامعات.';

  @override
  String get languageArabicEnglishName => 'Arabic';

  @override
  String get settingsExternalLinkLabel => 'يفتح خارج التطبيق';

  @override
  String get connectedTitle => 'الحسابات المرتبطة';

  @override
  String get connectedIntro =>
      'سجّل الدخول إلى ApplyUni بأيٍّ منها. كلها تفتح الحساب نفسه.';

  @override
  String get connectedEmailPassword => 'البريد وكلمة المرور';

  @override
  String get connectedStatus => 'مرتبط';

  @override
  String get connectedConnect => 'ربط';

  @override
  String get connectedHintApple => 'سجّل الدخول بحساب Apple ID';

  @override
  String get connectedHintGoogle => 'سجّل الدخول بحساب Google';

  @override
  String get connectedRemoveNote =>
      'لا يمكن إزالة طريقة دخول مرتبطة من التطبيق. تواصل معنا إذا أردت إزالتها.';

  @override
  String get connectedProviderOnlyNote =>
      'يحتاج ربط طريقة دخول أخرى إلى كلمة مرور ApplyUni، وهذا الحساب لا يملك واحدة.';

  @override
  String connectedSheetTitle(String provider) {
    return 'ربط $provider';
  }

  @override
  String get connectedSheetBodyApple =>
      'أدخل كلمة مرور ApplyUni مرة واحدة لربط Apple ID هذا. لن نطلبها مرة أخرى.';

  @override
  String get connectedSheetBodyGoogle =>
      'أدخل كلمة مرور ApplyUni مرة واحدة لربط حساب Google هذا. لن نطلبها مرة أخرى.';

  @override
  String get connectedWrongPassword => 'كلمة المرور غير صحيحة. حاول مجدداً.';

  @override
  String connectedDone(String provider) {
    return 'تم ربط $provider بحسابك.';
  }

  @override
  String get connectedOffline => 'أنت غير متصل. اتصل بالإنترنت لربط حساب.';

  @override
  String connectedFailed(String provider) {
    return 'تعذّر ربط $provider. يُرجى المحاولة مرة أخرى.';
  }

  @override
  String get reachUsWhatsApp => 'واتساب';

  @override
  String get reachUsCallUs => 'اتصل بنا';

  @override
  String get reachUsEmailUs => 'راسلنا بالبريد';

  @override
  String get reachUsWhatsAppSheetTitle => 'راسلنا على واتساب';

  @override
  String get reachUsWhatsAppSheetBody => 'اختر رقماً لفتح محادثة واتساب.';

  @override
  String get reachUsCallSheetBody => 'اختر رقماً لفتح تطبيق الاتصال.';

  @override
  String get reachUsMainOffice => 'المكتب الرئيسي';

  @override
  String reachUsEntryLabel(String country, String number) {
    return '$country، $number';
  }

  @override
  String get reachUsAppPhone => 'تطبيق الهاتف';

  @override
  String get reachUsAppMail => 'تطبيق البريد لديك';

  @override
  String reachUsCouldNotOpen(String app) {
    return 'تعذّر فتح $app. هل هو مثبّت؟';
  }

  @override
  String get reachUsStoreCouldNotOpen => 'تعذّر فتح صفحة المتجر. حاول مجدداً.';

  @override
  String get contactTitle => 'راسلنا';

  @override
  String get contactIntro => 'اترك رسالة وسيتصل بك مستشار، عادةً خلال يوم عمل.';

  @override
  String get contactPrefilledNote => 'أضفنا اسمك وهاتفك من حسابك.';

  @override
  String get contactNameLabel => 'اسمك';

  @override
  String get contactMessageLabel => 'رسالتك';

  @override
  String get contactMessageHint => 'كيف يمكننا مساعدتك؟';

  @override
  String contactCounter(int count, int max) {
    return '$count/$max';
  }

  @override
  String get contactSend => 'إرسال الرسالة';

  @override
  String get contactSending => 'جارٍ إرسال رسالتك';

  @override
  String get contactErrorPhoneInvalid => 'أدخل رقم هاتف صحيحاً';

  @override
  String get contactErrorMessageEmpty => 'اكتب رسالتك';

  @override
  String get contactErrorNameTooLong => 'استخدم 100 حرف على الأكثر.';

  @override
  String get contactErrorMessageTooLong => 'استخدم 500 حرف على الأكثر.';

  @override
  String get contactFailed =>
      'تعذّر إرسال رسالتك. نصّك ما زال هنا. حاول مرة أخرى.';

  @override
  String get contactOffline =>
      'أنت غير متصل. رسالتك محفوظة؛ أرسلها عند عودة الاتصال.';

  @override
  String get contactReachDirectly => 'أو تواصل معنا مباشرة';

  @override
  String get contactDirectCall => 'اتصال';

  @override
  String get contactDirectEmail => 'بريد';

  @override
  String get contactSentTitle => 'تم إرسال رسالتك';

  @override
  String contactSentBody(String name, String phone) {
    return 'شكراً يا $name. سيتصل بك مستشار على $phone، عادةً خلال يوم عمل.';
  }

  @override
  String get contactDone => 'تم';

  @override
  String get contactNeedsAccountBanner =>
      'حالياً، لا يمكن إرسال رسالة إلا من حساب. نصّك محفوظ.';

  @override
  String get contactNeedsAccountTitle => 'سجّل الدخول لإرسال رسالتك';

  @override
  String get deleteAccountTitle => 'حذف الحساب';

  @override
  String get deleteAccountHeading => 'حذف حسابك؟';

  @override
  String get deleteAccountIntro =>
      'سيُحذف حساب ApplyUni نهائياً. لا يمكن التراجع عن ذلك.';

  @override
  String get deleteAccountListTitle => 'ما الذي سيُحذف';

  @override
  String get deleteAccountItemProfile => 'حسابك وبيانات التواصل';

  @override
  String get deleteAccountItemApplications => 'طلباتك وسجلّها';

  @override
  String get deleteAccountItemSaved => 'البرامج المحفوظة';

  @override
  String get deleteAccountItemDocuments => 'المستندات المرفوعة';

  @override
  String get deleteAccountItemNotifications => 'الإشعارات';

  @override
  String get deleteAccountSentNote =>
      'لا يؤدي حذف الحساب إلى سحب الطلبات المرسلة إلى الجامعات. تواصل معنا أولاً إذا أردت إلغاء طلب.';

  @override
  String get deleteAccountContinue => 'متابعة';

  @override
  String get deleteAccountKeep => 'الاحتفاظ بحسابي';

  @override
  String get deleteAccountSheetTitle => 'حذف حسابك نهائياً؟';

  @override
  String get deleteAccountSheetBody =>
      'بعد ذلك أكّد هويتك. بمجرد الحذف تختفي بيانات حسابك وطلباتك ومستنداتك نهائياً.';

  @override
  String get deleteAccountSheetConfirm => 'نعم، احذف حسابي';

  @override
  String get deleteAccountConfirmTitle => 'أكّد هويتك';

  @override
  String get deleteAccountPasswordBody => 'أدخل كلمة المرور لحذف حسابك.';

  @override
  String get deleteAccountWrongPassword =>
      'كلمة المرور غير صحيحة. حاول مجدداً.';

  @override
  String get deleteAccountButton => 'احذف حسابي';

  @override
  String get deleteAccountDeleting => 'جارٍ الحذف…';

  @override
  String deleteAccountProviderBody(String provider) {
    return 'أنشأت حسابك باستخدام $provider. سجّل الدخول باستخدام $provider مجدداً لحذف حسابك.';
  }

  @override
  String get deleteAccountAppleStepTitle => 'خطوة أخيرة';

  @override
  String get deleteAccountAppleStepBody =>
      'كلمة المرور صحيحة. ولأن هذا الحساب مرتبط أيضاً بحساب Apple، تابع باستخدام Apple مرة أخرى لنسحب إذن Apple من ApplyUni. بعدها يُحذف حسابك.';

  @override
  String get deleteAccountAppleStepNote =>
      'لم يُحذف شيء بعد. إذا ألغيت، يبقى حسابك كما هو.';

  @override
  String deleteAccountWrongProvider(String provider) {
    return 'هذا ليس حساب $provider الذي تستخدمه هنا. لم يُحذف شيء. سجّل الدخول بالحساب الصحيح.';
  }

  @override
  String get deleteAccountFailed =>
      'تعذّر حذف حسابك. لم يتغيّر شيء. حاول مرة أخرى.';

  @override
  String get deleteAccountOffline => 'أنت غير متصل. اتصل بالإنترنت لحذف حسابك.';

  @override
  String get deleteAccountDone => 'تم حذف حسابك.';

  @override
  String get actionCancel => 'إلغاء';
}
