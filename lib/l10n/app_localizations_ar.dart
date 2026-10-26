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
}
