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
  String get guestPromptSavedBody =>
      'سجّل الدخول أو أنشئ حسابًا لحفظ الجامعات والبرامج.';

  @override
  String get guestPromptApplicationsBody =>
      'سجّل الدخول أو أنشئ حسابًا لتقديم طلباتك ومتابعتها.';

  @override
  String get guestPromptProfileBody =>
      'سجّل الدخول أو أنشئ حسابًا لعرض ملفك الشخصي.';

  @override
  String get guestPromptSignIn => 'تسجيل الدخول';

  @override
  String get guestPromptCreateAccount => 'إنشاء حساب';

  @override
  String get forgotPasswordTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get forgotPasswordPlaceholderBody =>
      'إعادة تعيين كلمة المرور من التطبيق قادمة قريبًا.';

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
  String get resetCodeTooMany => 'محاولات خاطئة كثيرة. اطلب رمزًا جديدًا.';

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
}
