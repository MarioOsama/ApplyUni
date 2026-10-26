import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// A temporary page for an auth route whose screen isn't built yet
/// (spec 003, T031). Each story replaces its route's stub with the real
/// page.
///
/// The dev build also shows its "Dev tools" entry here: signed out, the
/// guard keeps the student on Sign in, and the stub would otherwise hide
/// the gallery.
class AuthStubPage extends StatelessWidget {
  /// Creates a stub showing [icon], [title] and [body].
  const AuthStubPage({
    required this.icon,
    required this.title,
    required this.body,
    this.devEntry,
    super.key,
  });

  /// The icon of the empty state.
  final IconData icon;

  /// The screen's title, from l10n.
  final String title;

  /// A line saying the screen is coming, from l10n.
  final String body;

  /// The dev build's "Dev tools" entry; null in prod.
  final WidgetBuilder? devEntry;

  @override
  Widget build(BuildContext context) {
    final devEntry = this.devEntry;
    return AppScaffold(
      scrollable: false,
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          // At least the visible height, so the content is centred when it
          // fits and scrolls at large text scales.
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  vertical: AppSpacing.sectionGap,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppEmptyState(icon: icon, title: title, body: body),
                    if (devEntry != null) ...[
                      SizedBox(height: AppSpacing.sectionGap),
                      devEntry(context),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
