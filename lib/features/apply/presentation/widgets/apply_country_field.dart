import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_state.dart';
import 'package:flutter/widgets.dart';

/// The application form's Country field (AP.7 / AP.8, spec 006 FR-012a): the
/// label, the country's name in the shown language and a chevron, opening
/// the country sheet when tapped.
///
/// No Claude Design frame draws it: it is the form's field row from the
/// design tokens (Maro, 2026-11-22; plan Complexity Tracking). It shows the
/// effective country's name from the app's catalogue at once, and stays
/// empty when there is none to show. Its message, once the form shows its
/// errors, is "Choose your country" (empty, or not in the server's list) or
/// "Choose your country again" (the server rejected it).
class ApplyCountryField extends StatelessWidget {
  /// Creates the field for [state]; [onTap] opens the sheet.
  const ApplyCountryField({
    required this.state,
    required this.onTap,
    this.focusNode,
    super.key,
  });

  /// The form's state.
  final ApplyFormState state;

  /// Opens the country sheet.
  final VoidCallback onTap;

  /// The node the form focuses to bring the field into view.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final message = state.countryError != null
        ? l10n.applyErrorCountry
        : state.isRejected(ApplyField.country)
        ? l10n.applyErrorCountryRejected
        : null;
    return AppSelectField(
      label: l10n.applyCountry,
      value: state.homeCountry?.name(locale),
      errorText: message,
      focusNode: focusNode,
      onTap: onTap,
    );
  }
}
