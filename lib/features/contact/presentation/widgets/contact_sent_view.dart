import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_state.dart';
import 'package:flutter/widgets.dart';

/// CT.5, which replaces the form once the server took the message: a check,
/// "Message sent", who will call and on which number, and Done.
class ContactSentView extends StatelessWidget {
  /// Creates the view for [sent]; [onDone] runs on Done.
  const ContactSentView({required this.sent, required this.onDone, super.key});

  /// Who the message was from and the number given.
  final ContactSent sent;

  /// Called by Done.
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsetsDirectional.only(top: AppSpacing.sectionGap * 2),
      child: AppEmptyState(
        icon: AppIcons.circleCheck,
        tone: AppEmptyTone.success,
        title: l10n.contactSentTitle,
        // The number reads left to
        // right in Arabic too.
        body: l10n.contactSentBody(sent.firstName, ltr(sent.phone)),
        primaryLabel: l10n.contactDone,
        onPrimary: onDone,
      ),
    );
  }
}
