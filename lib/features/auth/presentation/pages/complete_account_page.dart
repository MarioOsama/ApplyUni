import 'dart:async';

import 'package:apply_uni_app/core/auth/social_provider_name.dart';
import 'package:apply_uni_app/core/config/app_links.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/utils/reveal_above_keyboard.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/complete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_fill_scroll.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_title.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_top_bar.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/complete_account_fields.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/complete_account_footer.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/complete_account_submit.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/consent_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';

/// Complete your account (A.17, A.18): what a student with no ApplyUni
/// account adds after their first Google or Apple sign-in, the names and a
/// phone number (spec 009, US2).
///
/// It reads [CompleteAccountCubit] and `ConnectivityCubit` from its route,
/// and [AuthBloc] from above the router. A created account is reported to
/// [AuthBloc] as a new one, and the guard opens Account created and then the
/// return location; a student who turns out to have an account already is
/// reported as signed in.
///
/// Navigation and opening web pages are passed in by the route, so the page
/// depends on neither the router nor the platform. Back and the system back
/// both sign out of the provider and close the page, and are ignored while a
/// request or the provider's sheet is open.
class CompleteAccountPage extends StatefulWidget {
  /// Creates the page.
  const CompleteAccountPage({
    required this.onClose,
    required this.onLink,
    required this.onLinkExisting,
    required this.openLink,
    super.key,
  });

  /// Closes the page: back, signed out of the provider.
  final VoidCallback onClose;

  /// Opens Link account (A.19), replacing this page: the email has an
  /// account.
  final VoidCallback onLink;

  /// Opens Link your existing account (A.23), replacing this page.
  final VoidCallback onLinkExisting;

  /// Opens a web page in an in-app browser view; false or a throw means it
  /// couldn't be opened.
  final Future<bool> Function(Uri url) openLink;

  @override
  State<CompleteAccountPage> createState() => _CompleteAccountPageState();
}

class _CompleteAccountPageState extends State<CompleteAccountPage>
    with WidgetsBindingObserver {
  final CompleteAccountFieldControls _controls = CompleteAccountFieldControls();
  final GlobalKey _submitKey = GlobalKey();
  bool _linkFailed = false;

  CompleteAccountCubit get _cubit => context.read<CompleteAccountCubit>();

  @override
  void initState() {
    super.initState();
    _controls.sync(_cubit.state);
    for (final MapEntry(key: field, value: node) in _controls.focus.entries) {
      node.addListener(() => _onFocusChanged(node, field));
    }
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controls.dispose();
    super.dispose();
  }

  void _onFocusChanged(FocusNode node, CompleteAccountField field) {
    if (node.hasFocus) {
      _reveal();
    } else {
      _cubit.fieldLeft(field);
    }
  }

  // The keyboard opening shrinks the page; keep the button in view too.
  @override
  void didChangeMetrics() => _reveal();

  void _reveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final focused = _controls.focus.entries
          .where((entry) => entry.value.hasFocus)
          .firstOrNull;
      final action = _submitKey.currentContext;
      final field = _controls.keys[focused?.key]?.currentContext;
      final input = focused?.value.context;
      if (action == null || field == null || input == null) return;
      revealAboveKeyboard(action: action, field: field, input: input);
    });
  }

  void _submit() {
    unawaited(_cubit.submit());
    // The submit marks every field touched before its first await, so the
    // state already says which field to fix.
    final state = _cubit.state;
    if (state.isFormValid) {
      FocusScope.of(context).unfocus();
    } else {
      _controls.focus[state.firstInvalidField]?.requestFocus();
    }
  }

  Future<void> _pickCountry() async {
    final state = _cubit.state;
    final catalog = state.catalog;
    if (catalog == null) return;
    final country = await pickCountryCode(
      context,
      catalog: catalog,
      selected: state.country,
    );
    if (mounted && country != null) _cubit.selectCountry(country);
  }

  Future<void> _open(Uri url) async {
    bool opened;
    try {
      opened = await widget.openLink(url);
    } on Object {
      opened = false;
    }
    // The form keeps its values either way: the page isn't left.
    if (mounted) setState(() => _linkFailed = !opened);
  }

  // A refused number or field gets the focus (FR-013).
  void _onFailed(BuildContext context, CompleteAccountState state) {
    final field = state.firstInvalidField;
    if (field != null) _controls.focus[field]?.requestFocus();
  }

  void _onExit(BuildContext context, CompleteAccountState state) {
    final auth = context.read<AuthBloc>();
    switch (state.exit) {
      case CompleteAccountExit.created:
        if (state.session case final session?) {
          // The guard then opens Account created.
          auth.add(AuthEvent.accountCreated(session));
        }
      case CompleteAccountExit.signedIn:
        if (state.session case final session?) {
          auth.add(AuthEvent.signedIn(session));
        }
      case CompleteAccountExit.link:
        widget.onLink();
      case CompleteAccountExit.linkExisting:
        widget.onLinkExisting();
      case CompleteAccountExit.left:
        widget.onClose();
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final online =
        context.watch<ConnectivityCubit>().state.status ==
        ConnectivityStatus.online;
    return MultiBlocListener(
      listeners: [
        // Fills the fields again when the form took another account's names.
        BlocListener<CompleteAccountCubit, CompleteAccountState>(
          listener: (_, state) => _controls.sync(state),
        ),
        BlocListener<CompleteAccountCubit, CompleteAccountState>(
          listenWhen: (previous, current) =>
              previous.status != current.status && current.status.isFailure,
          listener: _onFailed,
        ),
        BlocListener<CompleteAccountCubit, CompleteAccountState>(
          listenWhen: (previous, current) =>
              previous.exit != current.exit && current.exit != null,
          listener: _onExit,
        ),
      ],
      child: BlocBuilder<CompleteAccountCubit, CompleteAccountState>(
        builder: (context, state) {
          final busy = state.isBusy;
          final done = state.exit != null;
          // After a result, controls stay off while the page hands over.
          final idle = !busy && !done;
          return PopScope(
            // Back signs out of the provider first (FR-016); a request in
            // flight must finish.
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop && idle) unawaited(_cubit.leave());
            },
            child: AppScaffold(
              background: AppColors.white,
              navBar: AuthTopBar.back(
                onBack: () {
                  if (idle) unawaited(_cubit.leave());
                },
              ),
              top: online ? null : const OfflineBanner(),
              scrollable: false,
              body: AuthFillScroll(
                padding: EdgeInsetsDirectional.only(
                  start: AppSpacing.s4,
                  end: AppSpacing.s4,
                  top: AppSpacing.s20,
                  bottom: AppSpacing.sectionGap,
                ),
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.s12,
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: AppProviderPill(
                          provider: state.provider,
                          label: l10n.completeAccountSignedInWith(
                            state.provider.brandName,
                          ),
                        ),
                      ),
                      AuthTitle(
                        title: l10n.completeAccountTitle,
                        subtitle: l10n.completeAccountBody,
                      ),
                      CompleteAccountFields(
                        state: state,
                        controls: _controls,
                        onCountryCode: state.catalog == null
                            ? null
                            : () => unawaited(_pickCountry()),
                        onLinkInstead: _cubit.linkInstead,
                      ),
                      CompleteAccountSubmit(
                        key: _submitKey,
                        state: state,
                        // A phone with no network can't send it (A.22's
                        // rule): the bar above says so.
                        onSubmit: idle && online ? _submit : null,
                        onContinueWithProvider: idle && online
                            ? () => unawaited(_cubit.continueWithProvider())
                            : null,
                      ),
                      ConsentLine(
                        whenContinuing: true,
                        onTerms: () => unawaited(_open(AppLinks.terms)),
                        onPrivacy: () =>
                            unawaited(_open(AppLinks.privacyPolicy)),
                        linkFailed: _linkFailed,
                      ),
                      const Spacer(),
                      CompleteAccountFooter(
                        onLinkInstead: idle ? _cubit.linkInstead : null,
                        onUseAnother: idle && online
                            ? () => unawaited(_cubit.useAnotherAccount())
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
