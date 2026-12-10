import 'package:apply_uni_app/core/config/app_contacts.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/reach_us_groups.dart';
import 'package:flutter/material.dart';

/// Which list a [ReachUsSheet] shows.
enum ReachUsKind {
  /// ST.9: WhatsApp numbers.
  whatsApp,

  /// ST.10: numbers to call.
  call,
}

/// Opens the WhatsApp or Call sheet over the current screen and returns the
/// point the student picked, or null when the sheet is dismissed (the X, a
/// tap on the dimmed page, a drag down or back).
///
/// [countryName] gives a country's name in the active language from its ISO
/// code; the caller resolves it before opening, so the sheet itself waits for
/// nothing. The caller opens WhatsApp or the dialler after the sheet has
/// closed, so a "couldn't open" toast shows on the screen and not behind the
/// sheet's barrier.
Future<ContactPoint?> showReachUsSheet(
  BuildContext context, {
  required ReachUsKind kind,
  required List<ContactPoint> points,
  required String Function(String iso) countryName,
}) {
  final l10n = context.l10n;
  final groups = groupContactPoints(
    points,
    mainOfficeLabel: l10n.reachUsMainOffice,
    countryName: countryName,
  );
  return showModalBottomSheet<ContactPoint>(
    context: context,
    // Over the whole screen, tab bar included, as ST.9 and ST.10 draw it.
    useRootNavigator: true,
    // The list scrolls inside the sheet at a large text scale.
    isScrollControlled: true,
    useSafeArea: true,
    // Leaves a full tap target of the dimmed page above a tall sheet, which
    // the barrier label announces (as `showAppPickerSheet` does).
    constraints: BoxConstraints(
      maxHeight:
          MediaQuery.sizeOf(context).height -
          MediaQuery.paddingOf(context).top -
          AppSizes.minTapTarget,
    ),
    backgroundColor: AppColors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: AppRadii.sheet),
    ),
    clipBehavior: Clip.antiAlias,
    barrierLabel: l10n.actionClose,
    builder: (_) => ReachUsSheet(kind: kind, groups: groups),
  );
}

/// The WhatsApp (ST.9) or Call (ST.10) sheet: a grabber, the title and a line
/// under it with the close X at the end, then one card per [groups] entry
/// headed by its country, one row per number (spec 009, FR-054).
///
/// Tapping a row pops the sheet with its [ContactPoint]. The header stays
/// while the groups scroll, so the X is always in reach. Open it with
/// [showReachUsSheet].
class ReachUsSheet extends StatelessWidget {
  /// Creates the sheet's content.
  const ReachUsSheet({required this.kind, required this.groups, super.key});

  /// Whether this lists WhatsApp numbers or numbers to call.
  final ReachUsKind kind;

  /// The headings and their points, top to bottom.
  final List<ReachUsGroup> groups;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.appText;
    final colors = context.appColors;
    final (title, body) = switch (kind) {
      ReachUsKind.whatsApp => (
        l10n.reachUsWhatsAppSheetTitle,
        l10n.reachUsWhatsAppSheetBody,
      ),
      ReachUsKind.call => (l10n.reachUsCallUs, l10n.reachUsCallSheetBody),
    };
    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(bottom: AppSpacing.s20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppSheetHandle(),
          Padding(
            padding: EdgeInsetsDirectional.only(
              top: AppSpacing.s12,
              start: AppSpacing.screenMargin + AppSpacing.s4,
              end: AppSpacing.screenMargin,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        container: true,
                        header: true,
                        child: Text(
                          title,
                          style: text.title.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      SizedBox(height: AppSpacing.s6),
                      Text(
                        body,
                        style: text.bodyNote.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.s12),
                const _CloseButton(),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsetsDirectional.only(
                top: AppSpacing.s12,
                start: AppSpacing.screenMargin,
                end: AppSpacing.screenMargin,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s16,
                children: [
                  for (final group in groups)
                    _GroupCard(kind: kind, group: group),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The X at the end of the header: a Ghost circle over a 48 tap target.
class _CloseButton extends StatelessWidget {
  const _CloseButton();

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: AppSizes.minTapTarget,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.ghost,
        ),
        child: AppBareIconButton(
          icon: AppIcons.x,
          color: AppColors.navy,
          label: context.l10n.actionClose,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.kind, required this.group});

  final ReachUsKind kind;
  final ReachUsGroup group;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final icon = switch (kind) {
      ReachUsKind.whatsApp => AppIcons.messageCircle,
      ReachUsKind.call => AppIcons.phone,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s8,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.s4),
          child: Semantics(
            header: true,
            child: Text(
              group.label,
              style: context.appText.label.copyWith(
                fontWeight: AppFontWeights.bold,
                color: context.appColors.textSecondary,
              ),
            ),
          ),
        ),
        AppListCard(
          rows: [
            for (final point in group.points)
              AppListRow(
                title: contactNumberLabel(point),
                semanticLabel: l10n.reachUsEntryLabel(
                  group.label,
                  contactNumberLabel(point),
                ),
                leading: AppRowLeading.icon(icon),
                trailing: AppRowTrailing.external,
                onTap: () => Navigator.of(context).pop(point),
              ),
          ],
        ),
      ],
    );
  }
}
