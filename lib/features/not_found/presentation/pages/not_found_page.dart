import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The screen for a location with no route, such as an outdated deep link.
///
/// The router shows it from its error builder, and its button takes the
/// user back to home.
class NotFoundPage extends StatelessWidget {
  /// Creates a [NotFoundPage].
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppScaffold(
      appBar: AppBar(title: Text(l10n.notFoundTitle)),
      // Scrollable so large text scales never overflow on small screens.
      body: ListView(
        padding: EdgeInsetsDirectional.symmetric(vertical: AppSpacing.s24),
        children: [
          Text(
            l10n.notFoundMessage,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          SizedBox(height: AppSpacing.s24),
          Align(
            alignment: AlignmentDirectional.centerStart,
            // The button's text is its semantic label.
            child: FilledButton(
              // Padded explicitly: the theme default shrink-wraps on
              // desktop, and every target must stay at least 48 x 48
              // (CLAUDE.md §8). Not sized with ScreenUtil, which would
              // shrink it below 48 on narrow phones.
              style: FilledButton.styleFrom(
                tapTargetSize: MaterialTapTargetSize.padded,
              ),
              onPressed: () => context.go(AppRoutes.homePath),
              child: Text(l10n.goHome),
            ),
          ),
        ],
      ),
    );
  }
}
