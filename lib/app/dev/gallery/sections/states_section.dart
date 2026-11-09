import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// The gallery's "States" section.
class StatesSection extends StatelessWidget {
  /// Creates the section.
  const StatesSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'States';

  static Widget _empty(AppEmptyTone tone, int actions) {
    return AppEmptyState(
      icon: AppIcons.searchX,
      title: 'Nothing here yet',
      body: 'Items you add will show up in this list.',
      tone: tone,
      primaryLabel: actions >= 1 ? 'Explore universities' : null,
      onPrimary: actions >= 1 ? () {} : null,
      secondaryLabel: actions >= 2 ? 'Clear filters' : null,
      onSecondary: actions >= 2 ? () {} : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GallerySection(
      title: sectionTitle,
      children: [
        for (final tone in AppEmptyTone.values)
          for (var actions = 0; actions <= 2; actions++)
            GallerySpecimen(
              label: 'AppEmptyState ${tone.name}, $actions actions',
              child: _empty(tone, actions),
            ),
        GallerySpecimen(
          label: 'AppErrorState',
          child: AppErrorState(
            title: 'Something went wrong',
            body: 'We could not load this. Please try again.',
            onRetry: () {},
          ),
        ),
        GallerySpecimen(
          label: 'AppErrorState, secondary action',
          child: AppErrorState(
            title: 'Something went wrong',
            body: 'We could not load this. Please try again.',
            onRetry: () {},
            secondaryLabel: 'Contact us',
            onSecondary: () {},
          ),
        ),
        GallerySpecimen(
          label: 'AppOfflineState',
          child: AppOfflineState(
            title: 'You are offline',
            body: 'Check your connection and try again.',
            onRetry: () {},
          ),
        ),
        // The catalogue's frames say "Try again" (spec 005, retryLabel).
        GallerySpecimen(
          label: 'AppErrorState, retryLabel',
          child: AppErrorState(
            title: 'Something went wrong',
            body: 'We could not load this. Please try again.',
            onRetry: () {},
            retryLabel: context.l10n.catalogueTryAgain,
          ),
        ),
        GallerySpecimen(
          label: 'AppOfflineState, retryLabel',
          child: AppOfflineState(
            title: 'Connect to see this',
            body: 'This university needs a connection.',
            onRetry: () {},
            retryLabel: context.l10n.catalogueTryAgain,
          ),
        ),
        const GallerySpecimen(
          label: 'AppOfflineState, no retry',
          child: AppOfflineState(
            title: 'You are offline',
            body: 'Check your connection and try again.',
          ),
        ),
        for (
          var rows = AppSkeletonCard.minRows;
          rows <= AppSkeletonCard.maxRows;
          rows++
        )
          GallerySpecimen(
            label: 'AppSkeletonCard, $rows rows',
            child: AppSkeletonCard(rows: rows),
          ),
      ],
    );
  }
}
