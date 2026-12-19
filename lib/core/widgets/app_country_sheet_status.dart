import 'package:flutter/foundation.dart';

/// What an `AppCountryCodeSheet` shows in place of its list.
enum AppCountrySheetPhase {
  /// The list is there: the selected country, then every country.
  ready,

  /// The list is on its way: shimmer rows.
  loading,

  /// The list could not be loaded: an error with a retry action.
  error,

  /// The device is offline: the offline state with a retry action.
  offline,
}

/// The state of a country sheet's list, chosen by the caller and changeable
/// while the sheet is open (the list of the application form arrives after
/// the sheet opens).
///
/// The texts are shown as passed; they come from the caller's l10n.
@immutable
class AppCountrySheetStatus {
  /// The list is shown.
  const AppCountrySheetStatus.ready()
    : phase = AppCountrySheetPhase.ready,
      title = null,
      body = null,
      retryLabel = null,
      onRetry = null;

  /// The list is loading.
  const AppCountrySheetStatus.loading()
    : phase = AppCountrySheetPhase.loading,
      title = null,
      body = null,
      retryLabel = null,
      onRetry = null;

  /// The list failed to load; [onRetry] loads it again.
  const AppCountrySheetStatus.error({
    required String this.title,
    required String this.body,
    required String this.retryLabel,
    required VoidCallback this.onRetry,
  }) : phase = AppCountrySheetPhase.error;

  /// The device is offline; [onRetry] loads the list again.
  const AppCountrySheetStatus.offline({
    required String this.title,
    required String this.body,
    required String this.retryLabel,
    required VoidCallback this.onRetry,
  }) : phase = AppCountrySheetPhase.offline;

  /// Which state this is.
  final AppCountrySheetPhase phase;

  /// The error or offline headline; null for the other phases.
  final String? title;

  /// The error or offline line; null for the other phases.
  final String? body;

  /// The retry action's label; null for the other phases.
  final String? retryLabel;

  /// Called by the retry action; null for the other phases.
  final VoidCallback? onRetry;
}
