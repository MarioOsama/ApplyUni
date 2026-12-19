import 'package:apply_uni_app/app/router/saved_compare_handoff.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/saved_cubit.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/saved_compare_bar.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The shell's bottom slot while the Saved tab is current (spec 006 US8,
/// F.2): the "Compare {n} programmes" bar in place of the tab bar while
/// Saved is picking, and [tabBar] otherwise.
///
/// F.2 draws no tab bar. Hosting the bar in the shell's own bottom slot,
/// not in the page, lets the shell's scaffold lay a snackbar out above it.
/// The tab bar is gone for as long as the bar is there, so the student
/// cannot leave the tab with ticks half made; Cancel, back or a finished
/// hand-off bring it back.
///
/// Only a signed-in student has a `SavedCubit`, so a guest is shown [tabBar]
/// without the cubit being read (it is created on first read, and creating
/// it loads the list, which answers 401 to a guest). Signing out puts the
/// tab bar back while the tab is still on screen.
class SavedPickBottom extends StatelessWidget {
  /// Creates the slot around [tabBar], the shell's default bottom.
  const SavedPickBottom({required this.tabBar, super.key});

  /// What the slot shows when nothing is being picked.
  final Widget tabBar;

  /// The shell's `bottomBuilder` for the Saved tab.
  static Widget builder(BuildContext context, Widget defaultBottom) =>
      SavedPickBottom(tabBar: defaultBottom);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (before, after) => before.isSignedIn != after.isSignedIn,
      builder: (context, auth) {
        if (!auth.isSignedIn) return tabBar;
        return BlocSelector<SavedCubit, SavedListState, bool>(
          selector: (state) => state.picking,
          builder: (context, picking) => picking
              ? SavedCompareBar(
                  onCompare: (picked) => handOffToCompare(context, picked),
                )
              : tabBar,
        );
      },
    );
  }
}
