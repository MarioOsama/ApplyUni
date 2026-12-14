import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/config/app_contacts.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/utils/load_countries_usecase.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/settings/domain/entities/contact_target.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/open_contact_point_usecase.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/reach_us_sheet.dart';
import 'package:flutter/widgets.dart';

/// What WhatsApp, Call us and Email us do, shared by the signed-in and guest
/// Profile tabs and by Contact us' "Or reach us directly" (spec 009 US8,
/// FR-054 to FR-056).
///
/// WhatsApp and Call open their sheet (ST.9, ST.10) and, once the student
/// picks a number, the app; Email opens the mail app at once. When the app
/// can't open, the CT.8 toast shows and the student stays where they were.
///
/// The use cases come from get_it at the tap, not when a page builds, so a
/// page that shows these rows needs nothing registered until one is tapped.
/// Like `pickAppLanguage`, this belongs to the app layer, which composes the
/// features.
abstract final class ReachUs {
  /// Opens the WhatsApp sheet (ST.9), then a chat with the picked number.
  static Future<void> whatsApp(BuildContext context) =>
      _pickAndOpen(context, ReachUsKind.whatsApp);

  /// Opens the Call sheet (ST.10), then the dialler with the picked number.
  static Future<void> call(BuildContext context) =>
      _pickAndOpen(context, ReachUsKind.call);

  /// Opens the mail app on a new message to the support address.
  static Future<void> email(BuildContext context) => _open(
    context,
    ContactTarget.email(sl<AppContacts>().supportEmail),
  );

  static Future<void> _pickAndOpen(
    BuildContext context,
    ReachUsKind kind,
  ) async {
    final contacts = sl<AppContacts>();
    final countryNames = await _countryNames(context);
    if (!context.mounted) return;
    final picked = await showReachUsSheet(
      context,
      kind: kind,
      points: switch (kind) {
        ReachUsKind.whatsApp => contacts.whatsApp,
        ReachUsKind.call => contacts.phones,
      },
      countryName: countryNames,
    );
    if (picked == null || !context.mounted) return;
    await _open(
      context,
      switch (kind) {
        ReachUsKind.whatsApp => ContactTarget.whatsApp(picked.e164),
        ReachUsKind.call => ContactTarget.call(picked.e164),
      },
    );
  }

  /// Opens [target], or shows CT.8's toast saying which app couldn't open.
  static Future<void> _open(BuildContext context, ContactTarget target) async {
    final l10n = context.l10n;
    final outcome = await sl<OpenContactPointUseCase>()(target);
    if (outcome is! ContactCouldNotOpen || !context.mounted) return;
    // One whole sentence per target: a template would force Arabic to fit
    // every app name into one grammatical frame.
    final message = switch (target.channel) {
      ContactChannel.whatsApp => l10n.reachUsCouldNotOpenWhatsApp,
      ContactChannel.call => l10n.reachUsCouldNotOpenPhone,
      ContactChannel.email => l10n.reachUsCouldNotOpenMail,
    };
    showAppSnackbar(
      context,
      message: message,
      tone: AppSnackbarTone.failed,
    );
  }

  /// A country's name in the active language from its ISO code. The names
  /// come from 003's bundled asset, which loads once; if it can't be read, the
  /// ISO code stands in, so the sheet still lists every number.
  static Future<String Function(String)> _countryNames(
    BuildContext context,
  ) async {
    final locale = Localizations.localeOf(context);
    final result = await sl<LoadCountriesUseCase>()(const NoParams());
    final catalog = result.fold<CountryCatalog?>((_) => null, (c) => c);
    return (String iso) => catalog?.byIso(iso)?.name(locale) ?? iso;
  }
}
