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
  String get homeTitle => 'الرئيسية';

  @override
  String get homeFoundationReady => 'أساس التطبيق جاهز.';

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
}
