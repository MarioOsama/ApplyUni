import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/reveal_above_keyboard.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_cubit.dart';
import 'package:apply_uni_app/features/contact/presentation/widgets/contact_field_controls.dart';
import 'package:apply_uni_app/features/contact/presentation/widgets/contact_fields.dart';
import 'package:apply_uni_app/features/contact/presentation/widgets/contact_needs_account_card.dart';
import 'package:apply_uni_app/features/contact/presentation/widgets/contact_reach_directly.dart';
import 'package:apply_uni_app/features/contact/presentation/widgets/contact_sent_view.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Contact us (CT.1 to CT.7 and CT.9; spec 009 US7): name, phone and a
/// message of up to 500 characters, sent once.
///
/// It reads [ContactCubit] and `ConnectivityCubit` from its route. A
/// student's name and phone are filled in (CT.1) and a guest types them
/// (CT.2). A guest whose send is refused sees CT.9, with the text kept.
///
/// Navigation is passed in by the route, so the page depends on neither the
/// router nor the platform: [onClose] leaves the page (back, or Done after a
/// send); [onSignIn] and [onCreateAccount] open those screens so that they
/// return here. "Or reach us directly" shows only when [onWhatsApp],
/// [onCall] and [onEmail] are all given.
class ContactPage extends StatefulWidget {
  /// Creates the page.
  const ContactPage({
    required this.onClose,
    required this.onSignIn,
    required this.onCreateAccount,
    this.onWhatsApp,
    this.onCall,
    this.onEmail,
    super.key,
  });

  /// Leaves the page.
  final VoidCallback onClose;

  /// Opens Sign in, coming back to this page.
  final VoidCallback onSignIn;

  /// Opens Create account, coming back to this page.
  final VoidCallback onCreateAccount;

  /// Opens WhatsApp, or null while it isn't wired.
  final VoidCallback? onWhatsApp;

  /// Opens the phone app, or null while it isn't wired.
  final VoidCallback? onCall;

  /// Opens the mail app, or null while it isn't wired.
  final VoidCallback? onEmail;

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> with WidgetsBindingObserver {
  final ContactFieldControls _controls = ContactFieldControls();
  // On Send, or on the sign-in card that takes its place.
  final GlobalKey _actionKey = GlobalKey();

  ContactCubit get _cubit => context.read<ContactCubit>();

  @override
  void initState() {
    super.initState();
    _controls.sync(_cubit.state);
    for (final MapEntry(key: field, value: node) in _controls.focus.entries) {
      node.addListener(() {
        if (node.hasFocus) {
          _reveal();
        } else {
          _cubit.fieldLeft(field);
        }
      });
    }
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controls.dispose();
    super.dispose();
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
      final action = _actionKey.currentContext;
      final field = _controls.keys[focused?.key]?.currentContext;
      final input = focused?.value.context;
      if (action == null || field == null || input == null) return;
      revealAboveKeyboard(action: action, field: field, input: input);
    });
  }

  void _submit() {
    unawaited(_cubit.submit());
    // The send marks every field touched before its first await, so the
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final online =
        context.watch<ConnectivityCubit>().state.status ==
        ConnectivityStatus.online;
    return BlocListener<ContactCubit, ContactState>(
      // Fills the fields again when the profile filled them (after sign-in).
      listener: (_, state) => _controls.sync(state),
      child: BlocBuilder<ContactCubit, ContactState>(
        builder: (context, state) {
          final sent = state.sent;
          return AppScaffold(
            navBar: AppAppBar.modal(
              title: l10n.contactTitle,
              close: sent != null,
              onBack: widget.onClose,
            ),
            top: sent != null ? null : _banner(l10n, state, online: online),
            body: sent != null
                ? ContactSentView(sent: sent, onDone: widget.onClose)
                : _form(context, state, online: online),
          );
        },
      ),
    );
  }

  // The offline bar first (CT.7); then the failed send (CT.6); then the
  // guest's refusal (CT.9). A refusal and a failure can't both be shown:
  // a send that fails clears the refusal's card only by signing in.
  Widget? _banner(
    AppLocalizations l10n,
    ContactState state, {
    required bool online,
  }) {
    if (!online) return AppBanner.offline(body: l10n.contactOffline);
    if (state.failed) return AppBanner.error(body: l10n.contactFailed);
    if (state.needsAccount) {
      return AppBanner.info(body: l10n.contactNeedsAccountBanner);
    }
    return null;
  }

  Widget _form(
    BuildContext context,
    ContactState state, {
    required bool online,
  }) {
    final l10n = context.l10n;
    final reach = _reach();
    return Padding(
      padding: EdgeInsetsDirectional.only(
        top: AppSpacing.s12,
        bottom: AppSpacing.sectionGap,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          Text(
            l10n.contactIntro,
            style: context.appText.body.copyWith(
              color: context.appColors.textPrimary,
            ),
          ),
          if (state.prefilled) _PrefilledNote(text: l10n.contactPrefilledNote),
          ContactFields(
            state: state,
            controls: _controls,
            onCountryCode: state.catalog == null
                ? null
                : () => unawaited(_pickCountry()),
          ),
          if (state.needsAccount)
            ContactNeedsAccountCard(
              key: _actionKey,
              onSignIn: widget.onSignIn,
              onCreateAccount: widget.onCreateAccount,
            )
          else
            AppButton.primary(
              key: _actionKey,
              label: l10n.contactSend,
              icon: AppIcons.send,
              isLoading: state.isBusy,
              busyLabel: l10n.contactSend,
              // Offline, or until all three fields hold something
              // (FR-050): nothing to send.
              onPressed: state.isFilled && online ? _submit : null,
            ),
          ?reach,
        ],
      ),
    );
  }

  Widget? _reach() {
    final whatsApp = widget.onWhatsApp;
    final call = widget.onCall;
    final email = widget.onEmail;
    if (whatsApp == null || call == null || email == null) return null;
    return ContactReachDirectly(
      onWhatsApp: whatsApp,
      onCall: call,
      onEmail: email,
    );
  }
}

/// CT.1's line under the intro: where the filled-in values came from.
class _PrefilledNote extends StatelessWidget {
  const _PrefilledNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      spacing: AppSpacing.s8,
      children: [
        ExcludeSemantics(
          child: Icon(
            AppIcons.userCheck,
            size: AppIconSizes.inline,
            color: colors.textSecondary,
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: context.appText.bodySmall.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
