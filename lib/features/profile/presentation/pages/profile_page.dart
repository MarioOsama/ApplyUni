import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:apply_uni_app/features/profile/presentation/widgets/profile_card.dart';
import 'package:apply_uni_app/features/profile/presentation/widgets/profile_offline_banner.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Builds the settings sections that follow the profile card: Account,
/// Preferences, Reach us, Legal, About, then Sign out and Delete account.
///
/// The app layer passes it, so `profile` doesn't import `settings`
/// (CLAUDE.md §4). It gets the student and what is known of how they sign
/// in, which decide the Account section's rows.
typedef ProfileSectionsBuilder =
    List<Widget> Function(
      BuildContext context,
      Student student,
      SignInMethods methods,
    );

/// The Profile tab for a signed-in student (PR.1, PR.2, ST.1; FR-033): the
/// view-only profile card, then the settings sections.
///
/// It reads [ProfileCubit] from its route. The details are on the phone, so
/// there is no loading skeleton or error state (PR.5 and PR.6 are not used,
/// FR-033): until the cubit has read them the page shows only its title.
/// Offline it shows PR.7's banner. Spec 001's [TestErrorButton] ends the
/// page on prod debug builds only, so it stays reachable (FR-038).
class ProfilePage extends StatelessWidget {
  /// Creates the page.
  ///
  /// [isRelease] defaults to [kReleaseMode]; tests pass it to cover both
  /// build modes, since `flutter test` always runs in debug.
  const ProfilePage({
    required this.flavor,
    required this.errorReporter,
    required this.onOpenDetails,
    required this.sectionsBuilder,
    this.isRelease = kReleaseMode,
    super.key,
  });

  /// The running flavor, passed in so no widget reads the service locator.
  final Flavor flavor;

  /// Where [TestErrorButton] sends its fake errors.
  final ErrorReporter errorReporter;

  /// Opens Profile details.
  final VoidCallback onOpenDetails;

  /// Builds the sections after the card.
  final ProfileSectionsBuilder sectionsBuilder;

  /// Whether this is a release build.
  final bool isRelease;

  // Only prod sends to Sentry, so only there is the button useful; release
  // builds never show it, so it never reaches the stores.
  bool get _showsTestErrorButton => flavor == Flavor.prod && !isRelease;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProfileCubit>().state;
    return AppScaffold(
      navBar: AppAppBar.large(title: context.l10n.tabProfile),
      top: state is ProfileReady && state.offline
          ? const ProfileOfflineBanner()
          : null,
      body: switch (state) {
        ProfileReady(:final student, :final methods) => Padding(
          padding: EdgeInsetsDirectional.symmetric(vertical: AppSpacing.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sectionGap,
            children: [
              ProfileCard(
                student: student,
                methods: methods,
                onTap: onOpenDetails,
              ),
              ...sectionsBuilder(context, student, methods),
              if (_showsTestErrorButton)
                Center(child: TestErrorButton(reporter: errorReporter)),
            ],
          ),
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}
