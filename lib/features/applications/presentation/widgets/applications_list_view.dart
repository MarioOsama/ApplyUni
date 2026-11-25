import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/application_card.dart';
import 'package:flutter/widgets.dart';

/// MA.1's list: one [ApplicationCard] per application, in the order given
/// (newest first, as the server sends them).
///
/// It always scrolls, even when the cards fit, so a pull to refresh reaches
/// it.
class ApplicationsListView extends StatelessWidget {
  /// Creates the list.
  const ApplicationsListView({
    required this.items,
    required this.labels,
    required this.onOpen,
    super.key,
  });

  /// The applications to list.
  final List<ApplicationSummary> items;

  /// Each application's field and level by its id; a card with no entry yet
  /// shows without them.
  final Map<int, ApplicationLabels> labels;

  /// Called with an application's id when its card is tapped.
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) => ListView.separated(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: EdgeInsetsDirectional.symmetric(
      horizontal: AppSpacing.screenMargin,
      vertical: AppSpacing.s16,
    ),
    itemCount: items.length,
    separatorBuilder: (_, _) => SizedBox(height: AppSpacing.s12),
    itemBuilder: (context, index) {
      final item = items[index];
      return ApplicationCard(
        key: ValueKey(item.id),
        application: item,
        labels: labels[item.id] ?? ApplicationLabels.none,
        onTap: () => onOpen(item.id),
      );
    },
  );
}
