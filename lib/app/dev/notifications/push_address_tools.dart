import 'dart:async';

import 'package:apply_uni_app/app/router/dev_routes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The Notifications part of Dev tools (spec 008, T052, research R20): what a
/// reviewer needs to check pushes on a dev build.
///
/// - "Address sent": whether the last sign-in carried the push address (the
///   "address in use" flag, R7); tap to read it again.
/// - "Copy push address": puts the address on the clipboard, for the `gcloud`
///   test pushes of R21.
/// - "Show N.6 again": forgets that the pre-prompt was shown.
///
/// The push address is personal data. It goes from [services] to the
/// clipboard and nowhere else: it is not shown, not logged, and not part of
/// any message this page shows. English labels, because Dev tools is never
/// user-facing (R15 of spec 002). Dev builds only.
class PushAddressTools extends StatefulWidget {
  /// Creates the tools over [services].
  const PushAddressTools({required this.services, super.key});

  /// The push service, from bootstrap.
  final DevPushServices services;

  @override
  State<PushAddressTools> createState() => _PushAddressToolsState();
}

class _PushAddressToolsState extends State<PushAddressTools> {
  // Null while the flag is being read.
  bool? _sent;

  @override
  void initState() {
    super.initState();
    unawaited(_readSent());
  }

  Future<void> _readSent() async {
    final sent = await widget.services.addressSent();
    if (mounted) setState(() => _sent = sent);
  }

  Future<void> _copy() async {
    final address = await widget.services.address();
    if (!mounted) return;
    if (address == null || address.isEmpty) {
      showAppSnackbar(
        context,
        message: 'No push address on this phone yet',
        tone: AppSnackbarTone.failed,
      );
      return;
    }
    await Clipboard.setData(ClipboardData(text: address));
    if (!mounted) return;
    // The note never repeats the address.
    showAppSnackbar(
      context,
      message: 'Push address copied',
      tone: AppSnackbarTone.done,
    );
  }

  Future<void> _showPrePromptAgain() async {
    await widget.services.showPrePromptAgain();
    if (!mounted) return;
    showAppSnackbar(
      context,
      message:
          'N.6 is due again: it opens on Explore after the next sign-in or '
          'app start, while notifications are off',
      tone: AppSnackbarTone.neutral,
    );
  }

  @override
  Widget build(BuildContext context) => AppListCard(
    rows: [
      AppListRow(
        title: 'Address sent',
        subtitle: switch (_sent) {
          null => 'Reading…',
          true => 'Yes: the last sign-in sent the push address',
          false => 'No: no push address is registered; tap to read again',
        },
        leading: const AppRowLeading.icon(AppIcons.send),
        trailing: AppRowTrailing.none,
        onTap: () => unawaited(_readSent()),
      ),
      AppListRow(
        title: 'Copy push address',
        subtitle: 'To the clipboard, for a gcloud test push; never shown',
        leading: const AppRowLeading.icon(AppIcons.keyRound),
        trailing: AppRowTrailing.none,
        onTap: () => unawaited(_copy()),
      ),
      AppListRow(
        title: 'Show N.6 again',
        subtitle: 'Clears the "shown" flag; takes effect at the next sign-in',
        leading: const AppRowLeading.icon(AppIcons.refreshCw),
        trailing: AppRowTrailing.none,
        onTap: () => unawaited(_showPrePromptAgain()),
      ),
    ],
  );
}
