import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/config/app_links.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/settings/domain/entities/link_target.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/open_link_usecase.dart';
import 'package:flutter/widgets.dart';

/// What Privacy policy, Terms of use and Rate ApplyUni do, shared by the
/// signed-in and the guest Profile tabs (spec 009 US10, FR-047 to FR-049).
///
/// Privacy and Terms open in the in-app browser, like Create account's
/// consent line (003); Rate opens the store page outside the app. A page
/// that can't open shows a toast and the student stays where they were.
///
/// The use case comes from get_it at the tap, not when a page builds, as in
/// `ReachUs`; this belongs to the app layer, which composes the features.
abstract final class SettingsLinks {
  /// Opens the privacy policy in the in-app browser.
  static Future<void> privacyPolicy(BuildContext context) => _open(
    context,
    LinkTarget.inApp(AppLinks.privacyPolicy),
    failedMessage: context.l10n.linkOpenFailed,
  );

  /// Opens the terms of use in the in-app browser.
  static Future<void> terms(BuildContext context) => _open(
    context,
    LinkTarget.inApp(AppLinks.terms),
    failedMessage: context.l10n.linkOpenFailed,
  );

  /// Opens the app's store [page] outside the app.
  static Future<void> rate(BuildContext context, Uri page) => _open(
    context,
    LinkTarget.external(page),
    failedMessage: context.l10n.reachUsStoreCouldNotOpen,
  );

  static Future<void> _open(
    BuildContext context,
    LinkTarget target, {
    required String failedMessage,
  }) async {
    final opened = await sl<OpenLinkUseCase>()(target);
    if (opened || !context.mounted) return;
    showAppSnackbar(
      context,
      message: failedMessage,
      tone: AppSnackbarTone.failed,
    );
  }
}
