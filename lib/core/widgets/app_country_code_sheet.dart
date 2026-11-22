import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/widgets/app_country_sheet_status.dart';
import 'package:apply_uni_app/core/widgets/app_empty_state.dart';
import 'package:apply_uni_app/core/widgets/app_error_state.dart';
import 'package:apply_uni_app/core/widgets/app_offline_state.dart';
import 'package:apply_uni_app/core/widgets/app_sheet_handle.dart';
import 'package:apply_uni_app/core/widgets/src/country_row.dart';
import 'package:apply_uni_app/core/widgets/src/country_row_skeleton.dart';
import 'package:apply_uni_app/core/widgets/src/country_search_field.dart';
import 'package:apply_uni_app/core/widgets/src/country_sheet_entry.dart';
import 'package:apply_uni_app/core/widgets/src/nav_leading_button.dart';
import 'package:flutter/material.dart';

/// One country in an [AppCountryCodeSheet]: what picking it returns, its
/// name and, when the sheet is for phone numbers, its dialling code.
class AppCountryItem<T> {
  /// Creates an item that returns [value] when picked.
  const AppCountryItem({
    required this.value,
    required this.name,
    this.dialCode,
  });

  /// What [showAppCountryCodeSheet] returns when this item is picked.
  final T value;

  /// The country's name in the shown language.
  final String name;

  /// The dialling code as shown, such as `+20`, always laid out left to
  /// right. Null for a sheet of names only: the row shows no code and
  /// leaves no empty column.
  final String? dialCode;
}

/// Opens an [AppCountryCodeSheet] and returns the picked item's value, or
/// null when the sheet is closed without a pick.
///
/// The texts are shown as passed; they usually come from `context.l10n`.
/// See [AppCountryCodeSheet] for the others. A sheet whose list or status
/// changes while it is open (the list arrives after it opens) is opened
/// with [showAppCountrySheetBuilt] instead.
Future<T?> showAppCountryCodeSheet<T>(
  BuildContext context, {
  required String title,
  required String searchHint,
  required String selectedLabel,
  required String allLabel,
  required String noResultsTitle,
  required String noResultsBody,
  required List<AppCountryItem<T>> items,
  required T? selected,
  required List<AppCountryItem<T>> Function(String query) search,
  AppCountrySheetStatus status = const AppCountrySheetStatus.ready(),
}) => showAppCountrySheetBuilt<T>(
  context,
  builder: (_) => AppCountryCodeSheet<T>(
    title: title,
    searchHint: searchHint,
    selectedLabel: selectedLabel,
    allLabel: allLabel,
    noResultsTitle: noResultsTitle,
    noResultsBody: noResultsBody,
    items: items,
    selected: selected,
    search: search,
    status: status,
  ),
);

/// Opens the sheet [builder] returns, in the country sheet's modal frame,
/// and returns the picked value or null.
///
/// For a sheet that must follow something while it is open: [builder]
/// can return a `BlocBuilder` (or any listener) that rebuilds an
/// [AppCountryCodeSheet] with a new list or [AppCountrySheetStatus]. The
/// sheet keeps its search text across such a rebuild.
Future<T?> showAppCountrySheetBuilt<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: AppColors.white,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: AppRadii.sheet),
  ),
  clipBehavior: Clip.antiAlias,
  builder: builder,
);

/// The country-code picker (A.13, spec 003 shared-components): a tall
/// sheet with a title, a close X, a search field, the selected country,
/// then every country.
///
/// Typing replaces the list with [search]'s results; when there are none
/// it shows an empty state. Picking a row pops the sheet with its value;
/// the X pops it with null. Dialling codes read left to right in Arabic
/// too. The rows are built as they scroll in, so a full country list
/// stays cheap.
///
/// [status] replaces the list with shimmer rows, an error or the offline
/// state; the caller can change it while the sheet is open. A sheet of
/// names only leaves [AppCountryItem.dialCode] null.
///
/// The component knows nothing about phone rules: the caller passes the
/// list, already sorted, and the search.
class AppCountryCodeSheet<T> extends StatefulWidget {
  /// Creates the sheet's content. Open it with [showAppCountryCodeSheet].
  const AppCountryCodeSheet({
    required this.title,
    required this.searchHint,
    required this.selectedLabel,
    required this.allLabel,
    required this.noResultsTitle,
    required this.noResultsBody,
    required this.items,
    required this.selected,
    required this.search,
    this.status = const AppCountrySheetStatus.ready(),
    super.key,
  });

  /// The heading, such as "Country code".
  final String title;

  /// The search field's placeholder and screen-reader label.
  final String searchHint;

  /// The heading above the selected country.
  final String selectedLabel;

  /// The heading above the full list.
  final String allLabel;

  /// The empty state's title when nothing matches.
  final String noResultsTitle;

  /// The empty state's line when nothing matches.
  final String noResultsBody;

  /// Every country, in the order shown.
  final List<AppCountryItem<T>> items;

  /// The value of the current country, shown first with a check; null when
  /// none is chosen yet.
  final T? selected;

  /// The items matching a non-empty query, in the order shown.
  final List<AppCountryItem<T>> Function(String query) search;

  /// What the list area shows: the list, shimmer rows, an error or the
  /// offline state.
  final AppCountrySheetStatus status;

  @override
  State<AppCountryCodeSheet<T>> createState() => _AppCountryCodeSheetState<T>();
}

class _AppCountryCodeSheetState<T> extends State<AppCountryCodeSheet<T>> {
  // The sheet covers this much of the screen, leaving the page's top in
  // view (A.13: 96 of 874).
  static const double _heightFactor = 0.9;

  String _query = '';
  List<AppCountryItem<T>>? _results;

  void _onQueryChanged(String value) {
    final query = value.trim();
    setState(() {
      _query = query;
      _results = query.isEmpty ? null : widget.search(query);
    });
  }

  @override
  void didUpdateWidget(AppCountryCodeSheet<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The list can arrive while a query is typed: its results follow.
    if (_query.isNotEmpty && oldWidget.items != widget.items) {
      _results = widget.search(_query);
    }
  }

  void _pick(T value) => Navigator.of(context).pop(value);

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * _heightFactor;
    return SizedBox(
      height: height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppSheetHandle(),
          Padding(
            padding: EdgeInsetsDirectional.only(
              top: AppSpacing.s6,
              start: AppSpacing.screenMargin,
              end: AppSpacing.s12,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      widget.title,
                      style: context.appText.heading.copyWith(
                        fontWeight: AppFontWeights.extraBold,
                        color: context.appColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                NavLeadingButton(
                  icon: AppIcons.x,
                  semanticLabel: context.l10n.actionClose,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(
              top: AppSpacing.s10,
              start: AppSpacing.screenMargin,
              end: AppSpacing.screenMargin,
            ),
            child: CountrySearchField(
              hint: widget.searchHint,
              onChanged: _onQueryChanged,
            ),
          ),
          Expanded(child: _list(context)),
        ],
      ),
    );
  }

  Widget _list(BuildContext context) {
    final status = widget.status;
    switch (status.phase) {
      case AppCountrySheetPhase.loading:
        return const CountryRowSkeletons();
      case AppCountrySheetPhase.error:
        return _stateView(
          AppErrorState(
            // The constructor guarantees the texts for this phase.
            title: status.title ?? '',
            body: status.body ?? '',
            retryLabel: status.retryLabel,
            onRetry: status.onRetry ?? () {},
          ),
        );
      case AppCountrySheetPhase.offline:
        return _stateView(
          AppOfflineState(
            title: status.title ?? '',
            body: status.body ?? '',
            retryLabel: status.retryLabel,
            onRetry: status.onRetry,
          ),
        );
      case AppCountrySheetPhase.ready:
        break;
    }
    final results = _results;
    if (results != null && results.isEmpty) {
      return SingleChildScrollView(
        key: ValueKey('no-results-$_query'),
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.screenMargin,
          vertical: AppSpacing.sectionGap,
        ),
        child: AppEmptyState(
          icon: AppIcons.searchX,
          title: widget.noResultsTitle,
          body: widget.noResultsBody,
        ),
      );
    }

    final selected = [
      for (final item in widget.items)
        if (item.value == widget.selected) item,
    ];
    // While searching, the results are the whole list (contract).
    final entries = <CountrySheetEntry<AppCountryItem<T>>>[
      if (results == null && selected.isNotEmpty) ...[
        CountrySheetEntry.heading(widget.selectedLabel),
        CountrySheetEntry.row(selected.first, CountryRowPosition.only),
        CountrySheetEntry.heading(widget.allLabel),
      ],
      ...rowEntries(results ?? widget.items),
    ];
    return ListView.builder(
      // A new list per query, so the results start at the top.
      key: ValueKey('list-$_query'),
      padding: EdgeInsetsDirectional.only(
        start: AppSpacing.screenMargin,
        end: AppSpacing.screenMargin,
        bottom: AppSpacing.sectionGap,
      ),
      itemCount: entries.length,
      itemBuilder: (context, index) => switch (entries[index]) {
        CountrySheetHeading(:final label) => CountrySheetHeadingView(label),
        CountrySheetRow(:final item, :final position) => CountryRow(
          name: item.name,
          dialCode: item.dialCode,
          position: position,
          selected: item.value == widget.selected,
          onTap: () => _pick(item.value),
        ),
      },
    );
  }

  Widget _stateView(Widget state) => SingleChildScrollView(
    padding: EdgeInsetsDirectional.symmetric(
      horizontal: AppSpacing.screenMargin,
      vertical: AppSpacing.sectionGap,
    ),
    child: state,
  );

  static Iterable<CountrySheetEntry<AppCountryItem<V>>> rowEntries<V>(
    List<AppCountryItem<V>> items,
  ) sync* {
    for (var i = 0; i < items.length; i++) {
      yield CountrySheetEntry.row(
        items[i],
        CountryRowPosition.of(i, items.length),
      );
    }
  }
}
