import 'package:apply_uni_app/core/widgets/app_search_field.dart';
import 'package:flutter/widgets.dart';

/// The country sheet's search field (A.13): [AppSearchField] without a
/// border or a × button, as the sheet draws it.
///
/// Spec 005 promoted the field to [AppSearchField]; this keeps the country
/// sheet's look and its call site unchanged.
class CountrySearchField extends StatelessWidget {
  /// Creates the field, calling [onChanged] on every edit.
  const CountrySearchField({
    required this.hint,
    required this.onChanged,
    super.key,
  });

  /// The placeholder, such as "Search country or code".
  final String hint;

  /// Called with the text on every edit.
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) =>
      AppSearchField(hint: hint, onChanged: onChanged, outlined: false);
}
