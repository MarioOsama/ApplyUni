import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/tab_placeholder_page.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/profile_sign_out_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The root page of a tab, until the tab's own spec replaces it: the
/// [TabPlaceholderPage], except on Profile while signed in, which is
/// [ProfileSignOutPage] until spec 010 (contracts/auth-routing.md).
///
/// A sign-out doesn't rebuild Profile: the guard is already leaving the
/// shell, so the page under the transition stays the one the student
/// confirmed on.
class TabRootPage extends StatelessWidget {
  /// Creates the root of [tab] in the running [flavor].
  const TabRootPage({
    required this.tab,
    required this.flavor,
    required this.errorReporter,
    this.devEntry,
    super.key,
  });

  /// The tab this page is the root of.
  final AppTab tab;

  /// The running flavor, for the Profile page's test error button.
  final Flavor flavor;

  /// Where the Profile page's test error button reports.
  final ErrorReporter errorReporter;

  /// Builds the placeholder's "Dev tools" entry, or null for none (prod).
  final WidgetBuilder? devEntry;

  @override
  Widget build(BuildContext context) {
    final placeholder = TabPlaceholderPage(tab: tab, devEntry: devEntry);
    if (tab != AppTab.profile) return placeholder;
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (_, next) => next is! Unauthenticated,
      builder: (_, state) => switch (state) {
        Authenticated(:final student) => ProfileSignOutPage(
          student: student,
          flavor: flavor,
          errorReporter: errorReporter,
        ),
        _ => placeholder,
      },
    );
  }
}
